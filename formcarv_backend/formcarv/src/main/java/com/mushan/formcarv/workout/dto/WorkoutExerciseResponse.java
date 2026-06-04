package com.mushan.formcarv.workout.dto;

import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class WorkoutExerciseResponse {
    private Long id;
    private Long exerciseId;
    private String exerciseName;
    private Integer orderIndex;
    private List<WorkoutSetResponse> sets = new ArrayList<>();
}
