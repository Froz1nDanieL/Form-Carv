package com.mushan.formcarv;

import cn.dev33.satoken.stp.StpUtil;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationContext;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.RequestPostProcessor;
import com.mushan.formcarv.exercise.mapper.ExerciseMapper;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class ExerciseLibraryIntegrationTests {
    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ExerciseMapper exerciseMapper;

    @Autowired
    private ApplicationContext applicationContext;

    private final ObjectMapper objectMapper = new ObjectMapper();
    private String token;

    @BeforeEach
    void login() {
        StpUtil.login(1L);
        token = StpUtil.getTokenValue();
    }

    @Test
    void exposesCanonicalTaxonomy() throws Exception {
        mockMvc.perform(get("/api/exercises/taxonomy").with(bearer()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.bodyParts.length()").value(10))
                .andExpect(jsonPath("$.equipment.length()").value(28))
                .andExpect(jsonPath("$.muscles.length()").value(42))
                .andExpect(jsonPath("$.bodyParts[?(@.code == 'chest')].nameZh").value("胸部"));
    }

    @Test
    void filtersByBodyPartAndReturnsMuscleCodesAsArrays() throws Exception {
        String json = mockMvc.perform(get("/api/exercises").param("bodyPart", "chest").with(bearer()))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();

        JsonNode exercises = objectMapper.readTree(json);
        assertThat(exercises).isNotEmpty();
        for (JsonNode exercise : exercises) {
            assertThat(exercise.path("bodyPart").asText()).isEqualTo("chest");
            assertThat(exercise.path("secondaryMuscles").isArray()).isTrue();
            assertThat(exercise.has("difficulty")).isFalse();
            assertThat(exercise.has("commonMistakes")).isFalse();
        }
    }

    @Test
    void searchesMusclesByChineseTaxonomyLabel() throws Exception {
        String json = mockMvc.perform(get("/api/exercises").param("keyword", "肱三头肌").with(bearer()))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();

        assertThat(objectMapper.readTree(json)).isNotEmpty();
    }

    @Test
    void pagesByExerciseIdCursorWithoutOverlap() throws Exception {
        JsonNode firstPage = objectMapper.readTree(mockMvc.perform(get("/api/exercises")
                        .param("limit", "3")
                        .with(bearer()))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString());
        long cursor = firstPage.get(2).path("id").asLong();

        JsonNode secondPage = objectMapper.readTree(mockMvc.perform(get("/api/exercises")
                        .param("cursor", Long.toString(cursor))
                        .param("limit", "3")
                        .with(bearer()))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString());

        assertThat(firstPage).hasSize(3);
        assertThat(secondPage).hasSize(3);
        assertThat(secondPage.get(0).path("id").asLong()).isGreaterThan(cursor);
    }

    @Test
    void seedsTheLibraryOnce() throws Exception {
        assertThat(exerciseMapper.selectCount(null)).isEqualTo(1285);

        applicationContext.getBean("exerciseDataInitializer", ApplicationRunner.class).run(null);

        assertThat(exerciseMapper.selectCount(null)).isEqualTo(1285);
    }

    private RequestPostProcessor bearer() {
        return request -> {
            request.addHeader("Authorization", "Bearer " + token);
            return request;
        };
    }
}
