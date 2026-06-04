package com.mushan.formcarv;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class FormcarvApiIntegrationTests {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void healthReturnsPlainText() throws Exception {
        mockMvc.perform(get("/api/health"))
                .andExpect(status().isOk())
                .andExpect(content().string("FormCarv Server Running"));
    }

    @Test
    void exercisesReturnSeedData() throws Exception {
        mockMvc.perform(get("/api/exercises"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(10)))
                .andExpect(jsonPath("$[0].nameZh").value("杠铃卧推"));
    }

    @Test
    void canCreateAndReadWorkout() throws Exception {
        String payload = """
                {
                  "title": "胸部训练",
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
                """;

        String response = mockMvc.perform(post("/api/workouts")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(payload))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.title").value("胸部训练"))
                .andExpect(jsonPath("$.exercises[0].sets[0].reps").value(8))
                .andReturn()
                .getResponse()
                .getContentAsString();

        String id = response.replaceAll(".*\"id\":(\\d+).*", "$1");

        mockMvc.perform(get("/api/workouts/{id}", id))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("胸部训练"))
                .andExpect(jsonPath("$.exercises[0].exerciseName").value("杠铃卧推"));
    }
}
