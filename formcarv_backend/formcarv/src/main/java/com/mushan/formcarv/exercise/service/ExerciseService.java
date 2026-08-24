package com.mushan.formcarv.exercise.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mushan.formcarv.exercise.dto.ExerciseResponse;
import com.mushan.formcarv.exercise.entity.Exercise;
import com.mushan.formcarv.exercise.mapper.ExerciseMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class ExerciseService {
    private final ExerciseMapper exerciseMapper;
    private final ExerciseTaxonomyService taxonomyService;
    private final ObjectMapper objectMapper;

    public List<ExerciseResponse> list(String keyword, String bodyPart, Long cursor, Integer limit) {
        String normalizedKeyword = keyword == null ? "" : keyword.trim().toLowerCase();
        String normalizedBodyPart = bodyPart == null ? "" : bodyPart.trim();
        LambdaQueryWrapper<Exercise> wrapper = new LambdaQueryWrapper<Exercise>()
                .eq(StringUtils.hasText(normalizedBodyPart), Exercise::getBodyPart, normalizedBodyPart)
                .gt(cursor != null, Exercise::getId, cursor);
        if (StringUtils.hasText(normalizedKeyword)) {
            Set<String> muscleCodes = taxonomyService.muscleCodesMatching(normalizedKeyword);
            wrapper.and(q -> {
                q.like(Exercise::getNameZh, normalizedKeyword)
                        .or().like(Exercise::getNameEn, normalizedKeyword);
                for (String code : muscleCodes) {
                    q.or().eq(Exercise::getPrimaryMuscle, code)
                            .or().like(Exercise::getSecondaryMuscles, "\"" + code + "\"");
                }
            });
        }
        wrapper.orderByAsc(Exercise::getId);
        if (limit != null) {
            wrapper.last("LIMIT " + Math.min(Math.max(limit, 1), 100));
        }
        return exerciseMapper.selectList(wrapper).stream().map(this::toResponse).toList();
    }

    public ExerciseResponse getById(Long id) {
        Exercise exercise = exerciseMapper.selectById(id);
        if (exercise == null) {
            throw new IllegalArgumentException("动作不存在");
        }
        return toResponse(exercise);
    }

    private ExerciseResponse toResponse(Exercise exercise) {
        ExerciseResponse response = new ExerciseResponse();
        response.setId(exercise.getId());
        response.setSourceId(exercise.getSourceId());
        response.setNameZh(exercise.getNameZh());
        response.setNameEn(exercise.getNameEn());
        response.setBodyPart(exercise.getBodyPart());
        response.setPrimaryMuscle(exercise.getPrimaryMuscle());
        response.setSecondaryMuscles(readMuscles(exercise.getSecondaryMuscles()));
        response.setEquipment(exercise.getEquipment());
        response.setInstructions(exercise.getInstructions());
        return response;
    }

    private List<String> readMuscles(String json) {
        try {
            return objectMapper.readValue(json, new TypeReference<>() { });
        } catch (JsonProcessingException ex) {
            throw new IllegalStateException("动作辅助肌群数据损坏", ex);
        }
    }
}
