package com.mushan.formcarv.workout.dto;

import lombok.Data;

import java.math.BigDecimal;

@Data
public class WorkoutSetResponse {
    private Long id;
    private Integer setIndex;
    private BigDecimal weight;
    private Integer reps;
    private BigDecimal rpe;
    private Boolean isWarmup;
}
