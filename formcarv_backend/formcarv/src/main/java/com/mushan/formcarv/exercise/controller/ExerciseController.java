package com.mushan.formcarv.exercise.controller;

import com.mushan.formcarv.exercise.dto.ExerciseResponse;
import com.mushan.formcarv.exercise.dto.ExerciseTaxonomy;
import com.mushan.formcarv.exercise.service.ExerciseService;
import com.mushan.formcarv.exercise.service.ExerciseTaxonomyService;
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
    private final ExerciseTaxonomyService taxonomyService;

    @GetMapping
    public List<ExerciseResponse> list(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String bodyPart,
            @RequestParam(required = false) Long cursor,
            @RequestParam(required = false) Integer limit
    ) {
        return exerciseService.list(keyword, bodyPart, cursor, limit);
    }

    @GetMapping("/taxonomy")
    public ExerciseTaxonomy taxonomy() {
        return taxonomyService.getTaxonomy();
    }

    @GetMapping("/{id}")
    public ExerciseResponse getById(@PathVariable Long id) {
        return exerciseService.getById(id);
    }
}
