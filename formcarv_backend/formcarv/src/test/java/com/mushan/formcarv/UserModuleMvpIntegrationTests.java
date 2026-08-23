package com.mushan.formcarv;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mushan.formcarv.auth.delivery.EmailCodeSender;
import com.mushan.formcarv.auth.verification.VerificationChannel;
import com.mushan.formcarv.auth.verification.VerificationCodeService;
import com.mushan.formcarv.auth.verification.VerificationPurpose;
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
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.request.RequestPostProcessor;

import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = "formcarv.sms.enabled=false")
@AutoConfigureMockMvc
@Import(UserModuleMvpIntegrationTests.DeliveryConfig.class)
class UserModuleMvpIntegrationTests {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private CapturingEmailCodeSender emailSender;

    @Autowired
    private AppUserMapper appUserMapper;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private VerificationCodeService verificationCodeService;

    @Test
    void registersWithVerifiedEmailAndLogsInByEmail() throws Exception {
        String username = unique("member");
        String email = username + "@example.com";

        requestRegistrationCode(email.toUpperCase());
        String token = register(username, email.toUpperCase(), emailSender.codeFor(email));

        mockMvc.perform(get("/api/auth/me").with(bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value(email))
                .andExpect(jsonPath("$.emailVerified").value(true));

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"identifier":"%s","password":"secret123"}
                                """.formatted(email.toUpperCase())))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.tokenValue", not("")));
    }

    @Test
    void updatesFitnessProfile() throws Exception {
        String username = unique("profile");
        String email = username + "@example.com";
        requestRegistrationCode(email);
        String token = register(username, email, emailSender.codeFor(email));

        mockMvc.perform(patch("/api/users/me")
                        .with(bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "displayName":"山峰",
                                  "goal":"MUSCLE_GAIN",
                                  "gender":"UNSPECIFIED",
                                  "birthYear":1995,
                                  "heightCm":178,
                                  "trainingExperience":"INTERMEDIATE",
                                  "weeklyTrainingDays":4
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.displayName").value("山峰"))
                .andExpect(jsonPath("$.goal").value("MUSCLE_GAIN"))
                .andExpect(jsonPath("$.profileCompleted").value(true));
    }

    @Test
    void resetsPasswordAndInvalidatesExistingToken() throws Exception {
        String username = unique("reset");
        String email = username + "@example.com";
        requestRegistrationCode(email);
        String oldToken = register(username, email, emailSender.codeFor(email));

        mockMvc.perform(post("/api/auth/password-reset/code")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"identifier":"%s","channel":"EMAIL"}
                                """.formatted(email)))
                .andExpect(status().isNoContent());

        mockMvc.perform(post("/api/auth/password-reset")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "identifier":"%s",
                                  "channel":"EMAIL",
                                  "code":"%s",
                                  "newPassword":"newSecret123"
                                }
                                """.formatted(email, emailSender.codeFor(email))))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/auth/me").with(bearer(oldToken)))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"identifier":"%s","password":"newSecret123"}
                                """.formatted(email)))
                .andExpect(status().isOk());
    }

    @Test
    void reportsSmsAsDisabled() throws Exception {
        mockMvc.perform(get("/api/auth/capabilities"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.smsVerificationEnabled").value(false));

        mockMvc.perform(post("/api/auth/password-reset/code")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"identifier":"nobody","channel":"PHONE"}
                                """))
                .andExpect(status().isServiceUnavailable());
    }

    @Test
    void locksCodeAfterFiveFailedAttemptsAndRateLimitsResend() throws Exception {
        String username = unique("attempts");
        String email = username + "@example.com";
        requestRegistrationCode(email);
        String correctCode = emailSender.codeFor(email);
        String wrongCode = correctCode.equals("000000") ? "111111" : "000000";

        mockMvc.perform(post("/api/auth/register/email-code")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email":"%s"}
                                """.formatted(email)))
                .andExpect(status().isTooManyRequests());

        for (int attempt = 0; attempt < 5; attempt++) {
            mockMvc.perform(post("/api/auth/register")
                            .contentType(MediaType.APPLICATION_JSON)
                            .content("""
                                    {
                                      "username":"%s",
                                      "email":"%s",
                                      "emailCode":"%s",
                                      "password":"secret123"
                                    }
                                    """.formatted(username, email, wrongCode)))
                    .andExpect(status().isBadRequest());
        }

        mockMvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "username":"%s",
                                  "email":"%s",
                                  "emailCode":"%s",
                                  "password":"secret123"
                                }
                                """.formatted(username, email, correctCode)))
                .andExpect(status().isBadRequest());
    }

    @Test
    void legacyUserCanLoginAndBindEmail() throws Exception {
        String username = unique("legacy");
        AppUser legacy = new AppUser();
        legacy.setUsername(username);
        legacy.setDisplayName(username);
        legacy.setPasswordHash(passwordEncoder.encode("secret123"));
        appUserMapper.insert(legacy);

        MvcResult login = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"identifier":"%s","password":"secret123"}
                                """.formatted(username)))
                .andExpect(status().isOk())
                .andReturn();
        String token = objectMapper.readTree(login.getResponse().getContentAsString()).get("tokenValue").asText();
        String email = username + "@example.com";

        mockMvc.perform(post("/api/users/me/email-code")
                        .with(bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email":"%s"}
                                """.formatted(email)))
                .andExpect(status().isNoContent());

        mockMvc.perform(put("/api/users/me/email")
                        .with(bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "email":"%s",
                                  "code":"%s",
                                  "currentPassword":"secret123"
                                }
                                """.formatted(email, emailSender.codeFor(email))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.emailVerified").value(true));

        appUserMapper.deleteById(legacy.getId());
        mockMvc.perform(get("/api/auth/me").with(bearer(token)))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void concurrentRequestsCannotResendOrConsumeOneCodeTwice() throws Exception {
        String email = unique("concurrent") + "@example.com";
        verificationCodeService.issue(null, VerificationChannel.EMAIL,
                VerificationPurpose.REGISTER_EMAIL, email);
        String code = emailSender.codeFor(email);

        ExecutorService executor = Executors.newFixedThreadPool(2);
        try {
            CountDownLatch consumeStart = new CountDownLatch(1);
            Future<Boolean> firstConsume = executor.submit(
                    () -> consumeCode(consumeStart, email, code));
            Future<Boolean> secondConsume = executor.submit(
                    () -> consumeCode(consumeStart, email, code));
            consumeStart.countDown();
            assertThatBooleansHaveOneSuccess(firstConsume, secondConsume);

            String nextEmail = unique("parallel_send") + "@example.com";
            CountDownLatch issueStart = new CountDownLatch(1);
            Future<Boolean> firstIssue = executor.submit(
                    () -> issueCode(issueStart, nextEmail));
            Future<Boolean> secondIssue = executor.submit(
                    () -> issueCode(issueStart, nextEmail));
            issueStart.countDown();
            assertThatBooleansHaveOneSuccess(firstIssue, secondIssue);
        } finally {
            executor.shutdownNow();
        }
    }

    private boolean consumeCode(CountDownLatch start, String email, String code) throws Exception {
        start.await();
        try {
            verificationCodeService.consume(null, VerificationChannel.EMAIL,
                    VerificationPurpose.REGISTER_EMAIL, email, code);
            return true;
        } catch (IllegalArgumentException ignored) {
            return false;
        }
    }

    private boolean issueCode(CountDownLatch start, String email) throws Exception {
        start.await();
        try {
            verificationCodeService.issue(null, VerificationChannel.EMAIL,
                    VerificationPurpose.REGISTER_EMAIL, email);
            return true;
        } catch (RuntimeException ignored) {
            return false;
        }
    }

    private void assertThatBooleansHaveOneSuccess(Future<Boolean> first,
                                                   Future<Boolean> second) throws Exception {
        org.assertj.core.api.Assertions.assertThat(
                (first.get() ? 1 : 0) + (second.get() ? 1 : 0)).isEqualTo(1);
    }

    private void requestRegistrationCode(String email) throws Exception {
        mockMvc.perform(post("/api/auth/register/email-code")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email":"%s"}
                                """.formatted(email)))
                .andExpect(status().isNoContent());
    }

    private String register(String username, String email, String code) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "username":"%s",
                                  "email":"%s",
                                  "emailCode":"%s",
                                  "password":"secret123",
                                  "displayName":"%s"
                                }
                                """.formatted(username, email, code, username)))
                .andExpect(status().isCreated())
                .andReturn();
        JsonNode root = objectMapper.readTree(result.getResponse().getContentAsString());
        return root.get("tokenValue").asText();
    }

    private RequestPostProcessor bearer(String token) {
        return request -> {
            request.addHeader("Authorization", "Bearer " + token);
            return request;
        };
    }

    private String unique(String prefix) {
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
