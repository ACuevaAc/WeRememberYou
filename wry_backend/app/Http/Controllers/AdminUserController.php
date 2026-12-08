<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;

class AdminUserController extends Controller
{
    public function index()
    {
        return response()->json(
            User::where('role', '!=', 'a')->get(),
            200
        );
    }

    public function toggleActive($id)
    {
        $user = $this->findUser($id);
        $user->is_active = !$user->is_active;
        $user->save();

        return response()->json([
            'message' => $user->is_active
                ? 'Usuario activado.'
                : 'Usuario desactivado.',
            'user' => $user,
        ], 200);
    }

    public function update(Request $request, $id)
    {
        $user = $this->findUser($id);

        $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'email' => 'sometimes|required|email|unique:users,email,'.$user->id,
            'phone' => 'nullable|string|max:20',
            'role' => 'sometimes|in:u,p',
        ]);

        $user->update($request->only(['name', 'email', 'phone', 'role']));

        return response()->json([
            'message' => 'Usuario actualizado.',
            'user' => $user,
        ], 200);
    }

    public function destroy($id)
    {
        $user = $this->findUser($id);
        $user->delete();

        return response()->json(['message' => 'Usuario eliminado.'], 200);
    }

    private function findUser($id): User
    {
        $user = User::findOrFail($id);

        abort_if(
            $user->role === 'a',
            403,
            'No se puede modificar una cuenta de administrador.'
        );

        return $user;
    }
}
