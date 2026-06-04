package com.mushan.formcarv.workout.dto;

import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Data
public class WorkoutResponse {
    private Long id;
    private String title;
    private LocalDate workoutDate;
    private Integer durationMinutes;
    private String notes;
    private LocalDateTime createdAt;
    private List<WorkoutExerciseResponse> exercises = new ArrayList<>();
}
