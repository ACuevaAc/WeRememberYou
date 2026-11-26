<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureUserIsAdmin
{
    /**
     * Permite el paso únicamente a usuarios con rol "a" (administrador).
     */
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()?->role !== 'a') {
            return response()->json([
                'message' => 'No autorizado. Se requiere rol de administrador.',
            ], 403);
        }

        return $next($request);
    }
}
