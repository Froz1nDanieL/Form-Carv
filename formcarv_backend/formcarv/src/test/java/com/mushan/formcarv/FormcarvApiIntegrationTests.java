package com.mushan.formcarv;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mushan.formcarv.auth.delivery.EmailCodeSender;
import com.mushan.formcarv.user.entity.AppUser;
import com.mushan.formcarv.user.mapper.AppUserMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.request.RequestPostProcessor;

import java.util.UUID;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@Import(FormcarvApiIntegrationTests.DeliveryConfig.class)
class FormcarvApiIntegrationTests {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private AppUserMapper appUserMapper;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private CapturingEmailCodeSender emailSender;

    @Test
    void healthReturnsPlainText() throws Exception {
        mockMvc.perform(get("/api/health"))
                .andExpect(status().isOk())
                .andExpect(content().string("FormCarv Server Running"));
    }

    @Test
    void protectedApiRequiresLogin() throws Exception {
        mockMvc.perform(get("/api/exercises"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void corsPreflightDoesNotRequireLogin() throws Exception {
        mockMvc.perform(options("/api/exercises")
                        .header(HttpHeaders.ORIGIN, "http://localhost:6174")
                        .header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "GET")
                        .header(HttpHeaders.ACCESS_CONTROL_REQUEST_HEADERS, "authorization"))
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, "http://localhost:6174"));
    }

    @Test
    void canRegisterLoginAndReadCurrentUser() throws Exception {
        String username = uniqueUsername("auth");
        String token = registerAndToken(username, "secret123");

        AppUser user = appUserMapper.selectById(readLoginId(token));
        org.assertj.core.api.Assertions.assertThat(user.getPasswordHash()).isNotEqualTo("secret123");
        org.assertj.core.api.Assertions.assertThat(passwordEncoder.matches("secret123", user.getPasswordHash())).isTrue();

        mockMvc.perform(get("/api/auth/me").with(bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.username").value(username));

        MvcResult loginResult = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "username": "%s",
                                  "password": "secret123"
                                }
                                """.formatted(username)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.tokenValue", not("")))
                .andReturn();

        String loginToken = objectMapper.readTree(loginResult.getResponse().getContentAsString()).get("tokenValue").asText();
        mockMvc.perform(get("/api/exercises").with(bearer(loginToken)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1285)))
                .andExpect(jsonPath("$[0].nameZh").value("四分之三仰卧起坐"));
    }

    @Test
    void loggedInUserCanCreateAndReadOwnWorkout() throws Exception {
        String token = registerAndToken(uniqueUsername("workout"), "secret123");
        long workoutId = createWorkout(token, "胸部训练");

        mockMvc.perform(get("/api/workouts").with(bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].title").value("胸部训练"));

        mockMvc.perform(get("/api/workouts/{id}", workoutId).with(bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("胸部训练"))
                .andExpect(jsonPath("$.exercises[0].exerciseName").value("杠铃卧推"));
    }

    @Test
    void usersCannotReadEachOthersWorkouts() throws Exception {
        String userAToken = registerAndToken(uniqueUsername("alice"), "secret123");
        String userBToken = registerAndToken(uniqueUsername("bob"), "secret123");
        long workoutId = createWorkout(userAToken, "A 的训练");

        mockMvc.perform(get("/api/workouts").with(bearer(userBToken)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(0)));

        mockMvc.perform(get("/api/workouts/{id}", workoutId).with(bearer(userBToken)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success", is(false)));
    }

    private String registerAndToken(String username, String password) throws Exception {
        String email = username + "@example.com";
        mockMvc.perform(post("/api/auth/register/email-code")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email":"%s"}
                                """.formatted(email)))
                .andExpect(status().isNoContent());
        MvcResult result = mockMvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "username": "%s",
                                  "email": "%s",
                                  "emailCode": "%s",
                                  "password": "%s",
                                  "displayName": "%s"
                                }
                                """.formatted(username, email, emailSender.codeFor(email), password, username)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.tokenValue", not("")))
                .andExpect(jsonPath("$.user.username").value(username))
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).get("tokenValue").asText();
    }

    private long createWorkout(String token, String title) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/workouts")
                        .with(bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "title": "%s",
                                  "workoutDate": "2026-06-04",
                                  "durationMinutes": 60,
                                  "notes": "状态不错",
                                  "exercises": [
                                    {
                                      "exerciseId": 1,
                                      "exerciseName": "杠铃卧推",
                                      "orderIndex": 1,
                                      "sets": [
                                        {
                                          "setIndex": 1,
                                          "weight": 60,
                                          "reps": 8,
                                          "rpe": 8,
                                          "isWarmup": false
                                        }
                                      ]
                                    }
                                  ]
                                }
                                """.formatted(title)))
                .andExpect(status().isCreated())
                .andReturn();
        JsonNode root = objectMapper.readTree(result.getResponse().getContentAsString());
        return root.get("id").asLong();
    }

    private long readLoginId(String token) throws Exception {
        MvcResult result = mockMvc.perform(get("/api/auth/me").with(bearer(token)))
                .andExpect(status().isOk())
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).get("id").asLong();
    }

    private RequestPostProcessor bearer(String token) {
        return request -> {
            request.addHeader("Authorization", "Bearer " + token);
            return request;
        };
    }

    private String uniqueUsername(String prefix) {
        return prefix + "_" + UUID.randomUUID().toString().replace("-", "").substring(0, 10);
    }

    @TestConfiguration
    static class DeliveryConfig {
        @Bean
        @Primary
        CapturingEmailCodeSender capturingEmailCodeSender() {
            return new CapturingEmailCodeSender();
        }
    }

    static class CapturingEmailCodeSender implements EmailCodeSender {
        private final Map<String, String> codes = new ConcurrentHashMap<>();

        @Override
        public void send(String email, String code) {
            codes.put(email, code);
        }

        String codeFor(String email) {
            return codes.get(email.toLowerCase());
        }
    }
}
