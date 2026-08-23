package com.mushan.formcarv.user.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class UpdateUserProfileRequest {
    @Size(min = 1, max = 64)
    private String displayName;
    @Pattern(regexp = "MUSCLE_GAIN|FAT_LOSS")
    private String goal;
    @Pattern(regexp = "MALE|FEMALE|UNSPECIFIED")
    private String gender;
    @Min(1900)
    @Max(2100)
    private Integer birthYear;
    @Min(100)
    @Max(250)
    private Integer heightCm;
    @Pattern(regexp = "BEGINNER|INTERMEDIATE|ADVANCED")
    private String trainingExperience;
    @Min(1)
    @Max(7)
    private Integer weeklyTrainingDays;
}
