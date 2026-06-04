package com.mushan.formcarv.workout.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Data
public class CreateWorkoutRequest {
    @NotBlank
    private String title;
    @NotNull
    private LocalDate workoutDate;
    private Integer durationMinutes;
    private String notes;
    @Valid
    private List<WorkoutExerciseRequest> exercises = new ArrayList<>();
}
