package com.mushan.formcarv.workout.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class WorkoutExerciseRequest {
    private Long exerciseId;
    @NotBlank
    private String exerciseName;
    private Integer orderIndex;
    @Valid
    private List<WorkoutSetRequest> sets = new ArrayList<>();
}
