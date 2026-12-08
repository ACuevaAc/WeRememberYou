<?php

namespace App\Http\Controllers;

use App\Models\FamilyGroup;
use App\Models\GroupMember;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class FamilyGroupController extends Controller
{
    public function createPatientAndGroup(Request $request)
    {
        if ($request->user()->role !== 'u') {
            return response()->json([
                'message' => 'Solo los cuidadores pueden crear pacientes.',
            ], 403);
        }

        $request->validate([
            'patient_name' => 'required|string|max:255',
            'patient_phone' => 'nullable|string|max:20',
            'medical_notes' => 'nullable|string',
        ]);

        $inviteCode = strtoupper(Str::random(6));
        $patientEmail = 'paciente_'.strtolower($inviteCode).'@werememberyou.local';

        [$patient, $group] = DB::transaction(function () use ($request, $inviteCode, $patientEmail) {
            $patient = User::create([
                'name' => $request->patient_name,
                'email' => $patientEmail,
                'phone' => $request->patient_phone,
                'password' => Hash::make($inviteCode),
                'role' => 'p',
                'is_active' => true,
            ]);

            $group = FamilyGroup::create([
                'group_name' => 'Grupo de '.$request->patient_name,
                'patient_id' => $patient->id,
                'invite_code' => $inviteCode,
                'patient_phone' => $request->patient_phone,
                'medical_notes' => $request->medical_notes,
            ]);

            GroupMember::create([
                'family_group_id' => $group->id,
                'user_id' => $request->user()->id,
                'is_owner' => true,
            ]);

            return [$patient, $group];
        });

        return response()->json([
            'message' => 'Paciente y grupo familiar creados.',
            'invite_code' => $inviteCode,
            'group' => $group,
            'patient' => $patient,
        ], 201);
    }

    public function joinGroup(Request $request)
    {
        if ($request->user()->role !== 'u') {
            return response()->json([
                'message' => 'Solo los cuidadores pueden unirse a un grupo.',
            ], 403);
        }

        $request->merge([
            'invite_code' => strtoupper((string) $request->input('invite_code')),
        ]);

        $request->validate([
            'invite_code' => 'required|string|exists:family_groups,invite_code',
        ]);

        $group = FamilyGroup::where(
            'invite_code',
            $request->input('invite_code')
        )->firstOrFail();

        $exists = GroupMember::where('family_group_id', $group->id)
            ->where('user_id', $request->user()->id)
            ->exists();

        if ($exists) {
            return response()->json([
                'message' => 'Ya perteneces a este grupo.',
            ], 400);
        }

        GroupMember::create([
            'family_group_id' => $group->id,
            'user_id' => $request->user()->id,
            'is_owner' => false,
        ]);

        return response()->json([
            'message' => 'Te has unido al grupo.',
            'group_name' => $group->group_name,
        ], 200);
    }

    public function linkPatientDevice(Request $request)
    {
        $request->merge([
            'invite_code' => strtoupper((string) $request->input('invite_code')),
        ]);

        $request->validate([
            'invite_code' => 'required|string|exists:family_groups,invite_code',
        ]);

        $group = FamilyGroup::where(
            'invite_code',
            $request->input('invite_code')
        )->firstOrFail();

        $patient = User::findOrFail($group->patient_id);

        if (! $patient->is_active) {
            return response()->json([
                'message' => 'El paciente está desactivado.',
            ], 403);
        }

        $token = $patient->createToken('patient_device_token')->plainTextToken;

        return response()->json([
            'message' => 'Dispositivo vinculado.',
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $patient,
        ], 200);
    }

    public function myGroups(Request $request)
    {
        $memberships = GroupMember::with(['group.patient'])
            ->where('user_id', $request->user()->id)
            ->get();

        $result = $memberships->map(function ($membership) {
            $group = $membership->group;
            $patient = $group->patient;

            if ($membership->is_owner) {
                return [
                    'group_id' => $group->id,
                    'group_name' => $group->group_name,
                    'invite_code' => $group->invite_code,
                    'role_in_group' => 'Propietario',
                    'patient' => [
                        'id' => $patient->id,
                        'name' => $patient->name,
                        'phone' => $group->patient_phone,
                        'medical_notes' => $group->medical_notes,
                    ],
                ];
            }

            return [
                'group_id' => $group->id,
                'group_name' => $group->group_name,
                'role_in_group' => 'Invitado',
                'patient' => [
                    'id' => $patient->id,
                    'name' => $patient->name,
                    'phone' => null,
                    'medical_notes' => null,
                ],
            ];
        });

        return response()->json($result, 200);
    }
}
