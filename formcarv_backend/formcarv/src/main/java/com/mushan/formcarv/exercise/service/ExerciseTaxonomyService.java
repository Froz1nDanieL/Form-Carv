package com.mushan.formcarv.exercise.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.mushan.formcarv.exercise.dto.ExerciseTaxonomy;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class ExerciseTaxonomyService {
    private final ExerciseTaxonomy taxonomy;
    private final Set<String> bodyParts;
    private final Set<String> equipment;
    private final Map<String, String> muscles;

    public ExerciseTaxonomyService(ObjectMapper objectMapper) throws IOException {
        taxonomy = objectMapper.readValue(
                new ClassPathResource("exercise_taxonomy.json").getInputStream(),
                ExerciseTaxonomy.class);
        bodyParts = codes(taxonomy.bodyParts());
        equipment = codes(taxonomy.equipment());
        muscles = taxonomy.muscles().stream().collect(Collectors.toUnmodifiableMap(
                ExerciseTaxonomy.Item::code, ExerciseTaxonomy.Item::nameZh));
    }

    public ExerciseTaxonomy getTaxonomy() {
        return taxonomy;
    }

    public Set<String> muscleCodesMatching(String keyword) {
        return muscles.entrySet().stream()
                .filter(entry -> entry.getKey().contains(keyword) || entry.getValue().contains(keyword))
                .map(Map.Entry::getKey)
                .collect(Collectors.toSet());
    }

    public void validate(String bodyPart, String equipmentCode,
                         String primaryMuscle, List<String> secondaryMuscles) {
        if (!bodyParts.contains(bodyPart)
                || !equipment.contains(equipmentCode)
                || !muscles.containsKey(primaryMuscle)
                || !muscles.keySet().containsAll(secondaryMuscles)) {
            throw new IllegalArgumentException("动作数据包含未知 taxonomy code");
        }
    }

    private Set<String> codes(List<ExerciseTaxonomy.Item> items) {
        return items.stream().map(ExerciseTaxonomy.Item::code).collect(Collectors.toUnmodifiableSet());
    }
}
