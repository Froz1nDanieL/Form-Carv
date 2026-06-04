package com.mushan.formcarv.exercise.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.mushan.formcarv.exercise.entity.Exercise;
import com.mushan.formcarv.exercise.mapper.ExerciseMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
@RequiredArgsConstructor
public class ExerciseService {
    private final ExerciseMapper exerciseMapper;

    public List<Exercise> list(String keyword, String category) {
        LambdaQueryWrapper<Exercise> wrapper = new LambdaQueryWrapper<Exercise>()
                .eq(StringUtils.hasText(category), Exercise::getCategory, category)
                .and(StringUtils.hasText(keyword), q -> q
                        .like(Exercise::getNameZh, keyword)
                        .or()
                        .like(Exercise::getNameEn, keyword)
                        .or()
                        .like(Exercise::getPrimaryMuscle, keyword))
                .orderByAsc(Exercise::getId);
        return exerciseMapper.selectList(wrapper);
    }

    public Exercise getById(Long id) {
        Exercise exercise = exerciseMapper.selectById(id);
        if (exercise == null) {
            throw new IllegalArgumentException("动作不存在");
        }
        return exercise;
    }
}
