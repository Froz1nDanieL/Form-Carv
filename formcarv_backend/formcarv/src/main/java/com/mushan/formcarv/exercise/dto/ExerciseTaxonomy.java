package com.mushan.formcarv.exercise.dto;

import java.util.List;

public record ExerciseTaxonomy(
        List<Item> bodyParts,
        List<Item> equipment,
        List<Item> muscles
) {
    public record Item(String code, String nameZh) {
    }
}
