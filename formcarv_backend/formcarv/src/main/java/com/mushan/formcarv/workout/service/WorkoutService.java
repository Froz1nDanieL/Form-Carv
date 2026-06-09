package com.mushan.formcarv.workout.service;

import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.mushan.formcarv.workout.dto.CreateWorkoutRequest;
import com.mushan.formcarv.workout.dto.WorkoutExerciseRequest;
import com.mushan.formcarv.workout.dto.WorkoutExerciseResponse;
import com.mushan.formcarv.workout.dto.WorkoutResponse;
import com.mushan.formcarv.workout.dto.WorkoutSetRequest;
import com.mushan.formcarv.workout.dto.WorkoutSetResponse;
import com.mushan.formcarv.workout.entity.Workout;
import com.mushan.formcarv.workout.entity.WorkoutExercise;
import com.mushan.formcarv.workout.entity.WorkoutSet;
import com.mushan.formcarv.workout.mapper.WorkoutExerciseMapper;
import com.mushan.formcarv.workout.mapper.WorkoutMapper;
import com.mushan.formcarv.workout.mapper.WorkoutSetMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class WorkoutService {
    private final WorkoutMapper workoutMapper;
    private final WorkoutExerciseMapper workoutExerciseMapper;
    private final WorkoutSetMapper workoutSetMapper;

    @Transactional
    public WorkoutResponse create(CreateWorkoutRequest request) {
        Workout workout = new Workout();
        workout.setUserId(currentUserId());
        workout.setTitle(request.getTitle());
        workout.setWorkoutDate(request.getWorkoutDate());
        workout.setDurationMinutes(request.getDurationMinutes());
        workout.setNotes(request.getNotes());
        workout.setCreatedAt(LocalDateTime.now());
        workoutMapper.insert(workout);

        int exerciseIndex = 1;
        for (WorkoutExerciseRequest exerciseRequest : request.getExercises()) {
            WorkoutExercise workoutExercise = new WorkoutExercise();
            workoutExercise.setWorkoutId(workout.getId());
            workoutExercise.setExerciseId(exerciseRequest.getExerciseId());
            workoutExercise.setExerciseName(exerciseRequest.getExerciseName());
            workoutExercise.setOrderIndex(exerciseRequest.getOrderIndex() == null ? exerciseIndex : exerciseRequest.getOrderIndex());
            workoutExerciseMapper.insert(workoutExercise);

            int setIndex = 1;
            for (WorkoutSetRequest setRequest : exerciseRequest.getSets()) {
                WorkoutSet workoutSet = new WorkoutSet();
                workoutSet.setWorkoutExerciseId(workoutExercise.getId());
                workoutSet.setSetIndex(setRequest.getSetIndex() == null ? setIndex : setRequest.getSetIndex());
                workoutSet.setWeight(setRequest.getWeight());
                workoutSet.setReps(setRequest.getReps());
                workoutSet.setRpe(setRequest.getRpe());
                workoutSet.setIsWarmup(Boolean.TRUE.equals(setRequest.getIsWarmup()));
                workoutSetMapper.insert(workoutSet);
                setIndex++;
            }
            exerciseIndex++;
        }

        return getById(workout.getId());
    }

    public List<WorkoutResponse> list() {
        return workoutMapper.selectList(new LambdaQueryWrapper<Workout>()
                        .eq(Workout::getUserId, currentUserId())
                        .orderByDesc(Workout::getWorkoutDate)
                        .orderByDesc(Workout::getCreatedAt))
                .stream()
                .map(this::toSummaryResponse)
                .toList();
    }

    public WorkoutResponse getById(Long id) {
        Workout workout = workoutMapper.selectOne(new LambdaQueryWrapper<Workout>()
                .eq(Workout::getId, id)
                .eq(Workout::getUserId, currentUserId()));
        if (workout == null) {
            throw new IllegalArgumentException("训练记录不存在");
        }

        List<WorkoutExercise> exercises = workoutExerciseMapper.selectList(new LambdaQueryWrapper<WorkoutExercise>()
                .eq(WorkoutExercise::getWorkoutId, id)
                .orderByAsc(WorkoutExercise::getOrderIndex)
                .orderByAsc(WorkoutExercise::getId));

        List<Long> workoutExerciseIds = exercises.stream().map(WorkoutExercise::getId).toList();
        Map<Long, List<WorkoutSet>> setsByExerciseId = workoutExerciseIds.isEmpty()
                ? Map.of()
                : workoutSetMapper.selectList(new LambdaQueryWrapper<WorkoutSet>()
                        .in(WorkoutSet::getWorkoutExerciseId, workoutExerciseIds)
                        .orderByAsc(WorkoutSet::getSetIndex)
                        .orderByAsc(WorkoutSet::getId))
                .stream()
                .collect(Collectors.groupingBy(WorkoutSet::getWorkoutExerciseId));

        WorkoutResponse response = toSummaryResponse(workout);
        response.setExercises(exercises.stream()
                .map(exercise -> toExerciseResponse(exercise, setsByExerciseId.getOrDefault(exercise.getId(), List.of())))
                .toList());
        return response;
    }

    @Transactional
    public void delete(Long id) {
        Workout workout = workoutMapper.selectOne(new LambdaQueryWrapper<Workout>()
                .eq(Workout::getId, id)
                .eq(Workout::getUserId, currentUserId()));
        if (workout == null) {
            throw new IllegalArgumentException("训练记录不存在");
        }

        List<WorkoutExercise> exercises = workoutExerciseMapper.selectList(new LambdaQueryWrapper<WorkoutExercise>()
                .eq(WorkoutExercise::getWorkoutId, id));
        List<Long> workoutExerciseIds = exercises.stream().map(WorkoutExercise::getId).toList();
        if (!workoutExerciseIds.isEmpty()) {
            workoutSetMapper.delete(new LambdaQueryWrapper<WorkoutSet>()
                    .in(WorkoutSet::getWorkoutExerciseId, workoutExerciseIds));
        }
        workoutExerciseMapper.delete(new LambdaQueryWrapper<WorkoutExercise>()
                .eq(WorkoutExercise::getWorkoutId, id));
        workoutMapper.deleteById(id);
    }

    private WorkoutResponse toSummaryResponse(Workout workout) {
        WorkoutResponse response = new WorkoutResponse();
        response.setId(workout.getId());
        response.setTitle(workout.getTitle());
        response.setWorkoutDate(workout.getWorkoutDate());
        response.setDurationMinutes(workout.getDurationMinutes());
        response.setNotes(workout.getNotes());
        response.setCreatedAt(workout.getCreatedAt());
        return response;
    }

    private WorkoutExerciseResponse toExerciseResponse(WorkoutExercise exercise, List<WorkoutSet> sets) {
        WorkoutExerciseResponse response = new WorkoutExerciseResponse();
        response.setId(exercise.getId());
        response.setExerciseId(exercise.getExerciseId());
        response.setExerciseName(exercise.getExerciseName());
        response.setOrderIndex(exercise.getOrderIndex());
        response.setSets(sets.stream().map(this::toSetResponse).toList());
        return response;
    }

    private WorkoutSetResponse toSetResponse(WorkoutSet set) {
        WorkoutSetResponse response = new WorkoutSetResponse();
        response.setId(set.getId());
        response.setSetIndex(set.getSetIndex());
        response.setWeight(set.getWeight());
        response.setReps(set.getReps());
        response.setRpe(set.getRpe());
        response.setIsWarmup(set.getIsWarmup());
        return response;
    }

    private long currentUserId() {
        return StpUtil.getLoginIdAsLong();
    }
}
