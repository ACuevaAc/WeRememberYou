<?php

use App\Http\Controllers\AdminUserController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\FamilyGroupController;
use App\Http\Controllers\TaskController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');
Route::post('/patient/link', [FamilyGroupController::class, 'linkPatientDevice'])->middleware('throttle:10,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::post('/groups/create-patient', [FamilyGroupController::class, 'createPatientAndGroup']);
    Route::post('/groups/join', [FamilyGroupController::class, 'joinGroup']);
    Route::get('/groups/my-groups', [FamilyGroupController::class, 'myGroups']);

    Route::get('/task-templates', [TaskController::class, 'templates']);
    Route::get('/groups/{group}/patients/{patient}/tasks', [TaskController::class, 'index']);
    Route::post('/groups/{group}/patients/{patient}/tasks', [TaskController::class, 'store']);
    Route::delete('/tasks/{task}', [TaskController::class, 'destroy']);
    Route::get('/patient/tasks', [TaskController::class, 'patientTasks']);
    Route::post('/tasks/{task}/executions', [TaskController::class, 'execute']);

    Route::middleware('admin')->prefix('admin/users')->group(function () {
        Route::get('/', [AdminUserController::class, 'index']);
        Route::patch('/{id}/toggle-active', [AdminUserController::class, 'toggleActive']);
        Route::put('/{id}', [AdminUserController::class, 'update']);
        Route::delete('/{id}', [AdminUserController::class, 'destroy']);
    });
});
