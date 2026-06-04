package com.mushan.formcarv.workout.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("workout_exercise")
public class WorkoutExercise {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long workoutId;
    private Long exerciseId;
    private String exerciseName;
    private Integer orderIndex;
}
