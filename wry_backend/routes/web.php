<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'name' => 'WeRememberYou API',
        'status' => 'ok',
    ]);
});
