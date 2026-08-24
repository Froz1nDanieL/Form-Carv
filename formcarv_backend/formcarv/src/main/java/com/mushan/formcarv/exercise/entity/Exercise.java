package com.mushan.formcarv.exercise.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("exercise")
public class Exercise {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String sourceId;
    private String nameZh;
    private String nameEn;
    private String bodyPart;
    private String primaryMuscle;
    private String secondaryMuscles;
    private String equipment;
    private String instructions;
}
