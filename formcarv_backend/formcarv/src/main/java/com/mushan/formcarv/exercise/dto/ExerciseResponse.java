package com.mushan.formcarv.exercise.dto;

import lombok.Data;

import java.util.List;

@Data
public class ExerciseResponse {
    private Long id;
    private String sourceId;
    private String nameZh;
    private String nameEn;
    private String bodyPart;
    private String primaryMuscle;
    private List<String> secondaryMuscles;
    private String equipment;
    private String instructions;
}
