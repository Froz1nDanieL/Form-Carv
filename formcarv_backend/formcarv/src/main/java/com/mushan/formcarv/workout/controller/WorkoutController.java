package com.mushan.formcarv.workout.controller;

import com.mushan.formcarv.workout.dto.CreateWorkoutRequest;
import com.mushan.formcarv.workout.dto.WorkoutResponse;
import com.mushan.formcarv.workout.service.WorkoutService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/workouts")
@RequiredArgsConstructor
public class WorkoutController {
    private final WorkoutService workoutService;

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public WorkoutResponse create(@Valid @RequestBody CreateWorkoutRequest request) {
        return workoutService.create(request);
    }

    @GetMapping
    public List<WorkoutResponse> list() {
        return workoutService.list();
    }

    @GetMapping("/{id}")
    public WorkoutResponse getById(@PathVariable Long id) {
        return workoutService.getById(id);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        workoutService.delete(id);
    }
}
