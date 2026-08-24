package com.mushan.formcarv;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HashSet;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class ExerciseDatasetTests {
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Test
    void cleanedDatasetUsesCompleteCanonicalTaxonomy() throws Exception {
        JsonNode exercises = readResource("exercises.json");
        JsonNode taxonomy = readResource("exercise_taxonomy.json");
        Set<String> bodyParts = codes(taxonomy.get("bodyParts"));
        Set<String> equipment = codes(taxonomy.get("equipment"));
        Set<String> muscles = codes(taxonomy.get("muscles"));

        assertThat(exercises).hasSize(1285);
        assertThat(bodyParts).hasSize(10);
        assertThat(equipment).hasSize(28);
        assertThat(muscles).hasSize(42);

        Set<String> sourceIds = new HashSet<>();
        Set<String> englishNames = new HashSet<>();
        for (JsonNode exercise : exercises) {
            assertThat(sourceIds.add(exercise.path("source_id").asText())).isTrue();
            assertThat(englishNames.add(exercise.path("name_en").asText().toLowerCase())).isTrue();
            assertThat(exercise.path("name_zh").asText()).isNotBlank();
            assertThat(exercise.path("name_en").asText())
                    .doesNotContain("в°")
                    .doesNotMatch("(?i).*\\((male|female|back pov|side pov|front pov)\\).*")
                    .doesNotMatch("(?i).*\\s+v\\.?\\s*\\d+$");
            assertThat(bodyParts).contains(exercise.path("body_part").asText());
            assertThat(equipment).contains(exercise.path("equipment").asText());
            assertThat(muscles).contains(exercise.path("primary_muscle").asText());
            for (JsonNode muscle : exercise.path("secondary_muscles")) {
                assertThat(muscles).contains(muscle.asText());
            }
            assertThat(exercise.path("steps").path("en")).isNotEmpty();
            assertThat(exercise.path("steps").path("zh")).isNotEmpty();
            assertThat(exercise.has("difficulty")).isFalse();
            assertThat(exercise.has("common_mistakes")).isFalse();
        }
    }

    private JsonNode readResource(String name) throws Exception {
        return objectMapper.readTree(Files.readString(Path.of("src/main/resources", name)));
    }

    private Set<String> codes(JsonNode entries) {
        Set<String> result = new HashSet<>();
        for (JsonNode entry : entries) {
            assertThat(entry.path("nameZh").asText()).isNotBlank();
            assertThat(result.add(entry.path("code").asText())).isTrue();
        }
        return result;
    }
}
