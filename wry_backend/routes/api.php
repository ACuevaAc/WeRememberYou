<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\AdminUserController;
use App\Http\Controllers\FamilyGroupController;

// Rutas Públicas (limitadas por IP para frenar fuerza bruta)
Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');
Route::post('/patient/link', [FamilyGroupController::class, 'linkPatientDevice'])->middleware('throttle:10,1'); // Login del paciente por QR/PIN

// Rutas Protegidas (Requieren Bearer Token)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    // Rutas de Cuidadores y Grupos Familiares (RGPD)
    Route::post('/groups/create-patient', [FamilyGroupController::class, 'createPatientAndGroup']);
    Route::post('/groups/join', [FamilyGroupController::class, 'joinGroup']);
    Route::get('/groups/my-groups', [FamilyGroupController::class, 'myGroups']);

    // Rutas del Administrador (requieren rol 'a')
    Route::middleware('admin')->prefix('admin/users')->group(function () {
        Route::get('/', [AdminUserController::class, 'index']);
        Route::patch('/{id}/toggle-active', [AdminUserController::class, 'toggleActive']);
        Route::put('/{id}', [AdminUserController::class, 'update']);
        Route::delete('/{id}', [AdminUserController::class, 'destroy']);
    });
});