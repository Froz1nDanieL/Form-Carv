package com.mushan.formcarv.exercise.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mushan.formcarv.exercise.entity.Exercise;
import com.mushan.formcarv.exercise.mapper.ExerciseMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Component
@RequiredArgsConstructor
public class ExerciseDataInitializer implements ApplicationRunner {
    private final ExerciseMapper exerciseMapper;
    private final ExerciseTaxonomyService taxonomyService;
    private final ObjectMapper objectMapper;

    @Override
    @Transactional
    public void run(ApplicationArguments args) throws Exception {
        if (exerciseMapper.selectCount(null) != 0) {
            return;
        }
        JsonNode records = objectMapper.readTree(
                new ClassPathResource("exercises.json").getInputStream());
        for (JsonNode record : records) {
            List<String> secondaryMuscles = new ArrayList<>();
            record.path("secondary_muscles").forEach(node -> secondaryMuscles.add(node.asText()));
            taxonomyService.validate(
                    record.path("body_part").asText(),
                    record.path("equipment").asText(),
                    record.path("primary_muscle").asText(),
                    secondaryMuscles);

            Exercise exercise = new Exercise();
            exercise.setSourceId(record.path("source_id").asText());
            exercise.setNameEn(record.path("name_en").asText());
            exercise.setNameZh(record.path("name_zh").asText());
            exercise.setBodyPart(record.path("body_part").asText());
            exercise.setEquipment(record.path("equipment").asText());
            exercise.setPrimaryMuscle(record.path("primary_muscle").asText());
            exercise.setSecondaryMuscles(objectMapper.writeValueAsString(secondaryMuscles));
            exercise.setInstructions(String.join("\n", strings(record.path("steps").path("zh"))));
            exerciseMapper.insert(exercise);
        }
    }

    private List<String> strings(JsonNode array) {
        List<String> result = new ArrayList<>();
        array.forEach(node -> result.add(node.asText()));
        return result;
    }
}
