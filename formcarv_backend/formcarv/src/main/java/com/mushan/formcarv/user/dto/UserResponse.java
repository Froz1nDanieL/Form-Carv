package com.mushan.formcarv.user.dto;

import lombok.Data;

@Data
public class UserResponse {
    private Long id;
    private String username;
    private String displayName;
    private String email;
    private boolean emailVerified;
    private String phoneE164;
    private boolean phoneVerified;
    private String goal;
    private String gender;
    private Integer birthYear;
    private Integer heightCm;
    private String trainingExperience;
    private Integer weeklyTrainingDays;
    private boolean profileCompleted;
}
