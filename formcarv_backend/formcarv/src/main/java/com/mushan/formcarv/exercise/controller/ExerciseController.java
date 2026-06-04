package com.mushan.formcarv.exercise.controller;

import com.mushan.formcarv.exercise.entity.Exercise;
import com.mushan.formcarv.exercise.service.ExerciseService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/exercises")
@RequiredArgsConstructor
public class ExerciseController {
    private final ExerciseService exerciseService;

    @GetMapping
    public List<Exercise> list(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String category
    ) {
        return exerciseService.list(keyword, category);
    }

    @GetMapping("/{id}")
    public Exercise getById(@PathVariable Long id) {
        return exerciseService.getById(id);
    }
}
