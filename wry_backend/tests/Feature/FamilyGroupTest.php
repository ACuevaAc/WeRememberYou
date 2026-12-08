<?php

namespace Tests\Feature;

use App\Models\FamilyGroup;
use App\Models\GroupMember;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class FamilyGroupTest extends TestCase
{
    use RefreshDatabase;

    private function caregiver(): User
    {
        return User::factory()->create(['role' => 'u']);
    }

    private function patient(array $attributes = []): User
    {
        return User::factory()->create(array_merge(['role' => 'p'], $attributes));
    }

    private function group(User $patient, string $code = 'ABC123'): FamilyGroup
    {
        return FamilyGroup::create([
            'group_name' => 'Grupo de '.$patient->name,
            'patient_id' => $patient->id,
            'invite_code' => $code,
            'patient_phone' => '600111222',
            'medical_notes' => 'Toma medicación por la mañana',
        ]);
    }

    public function test_guest_cannot_access_group_routes(): void
    {
        $this->getJson('/api/groups/my-groups')->assertStatus(401);
        $this->postJson('/api/groups/create-patient')->assertStatus(401);
        $this->postJson('/api/groups/join')->assertStatus(401);
    }

    public function test_patient_cannot_create_patient(): void
    {
        Sanctum::actingAs($this->patient());

        $this->postJson('/api/groups/create-patient', [
            'patient_name' => 'Nuevo Paciente',
        ])->assertStatus(403);
    }

    public function test_caregiver_creates_patient_and_becomes_owner(): void
    {
        $caregiver = $this->caregiver();
        Sanctum::actingAs($caregiver);

        $response = $this->postJson('/api/groups/create-patient', [
            'patient_name' => 'María',
        ])->assertStatus(201)
            ->assertJsonStructure(['invite_code', 'group', 'patient']);

        $this->assertDatabaseHas('users', [
            'id' => $response->json('patient.id'),
            'role' => 'p',
            'name' => 'María',
        ]);

        $this->assertDatabaseHas('group_members', [
            'family_group_id' => $response->json('group.id'),
            'user_id' => $caregiver->id,
            'is_owner' => true,
        ]);

        $this->assertNotEmpty($response->json('invite_code'));
    }

    public function test_caregiver_joins_group_as_guest(): void
    {
        $patient = $this->patient();
        $group = $this->group($patient);
        $caregiver = $this->caregiver();
        Sanctum::actingAs($caregiver);

        $this->postJson('/api/groups/join', ['invite_code' => $group->invite_code])
            ->assertStatus(200);

        $this->assertDatabaseHas('group_members', [
            'family_group_id' => $group->id,
            'user_id' => $caregiver->id,
            'is_owner' => false,
        ]);
    }

    public function test_caregiver_cannot_join_twice(): void
    {
        $patient = $this->patient();
        $group = $this->group($patient);
        $caregiver = $this->caregiver();
        GroupMember::create([
            'family_group_id' => $group->id,
            'user_id' => $caregiver->id,
            'is_owner' => false,
        ]);
        Sanctum::actingAs($caregiver);

        $this->postJson('/api/groups/join', ['invite_code' => $group->invite_code])
            ->assertStatus(400);
    }

    public function test_join_with_invalid_code_fails(): void
    {
        Sanctum::actingAs($this->caregiver());

        $this->postJson('/api/groups/join', ['invite_code' => 'NOEXISTE'])
            ->assertStatus(422);
    }

    public function test_admin_cannot_join_group(): void
    {
        $patient = $this->patient();
        $group = $this->group($patient);
        Sanctum::actingAs(User::factory()->create(['role' => 'a']));

        $this->postJson('/api/groups/join', ['invite_code' => $group->invite_code])
            ->assertStatus(403);
    }

    public function test_owner_reads_sensitive_data_and_guest_does_not(): void
    {
        $patient = $this->patient();
        $group = $this->group($patient);
        $owner = $this->caregiver();
        $guest = $this->caregiver();
        GroupMember::create([
            'family_group_id' => $group->id,
            'user_id' => $owner->id,
            'is_owner' => true,
        ]);
        GroupMember::create([
            'family_group_id' => $group->id,
            'user_id' => $guest->id,
            'is_owner' => false,
        ]);

        Sanctum::actingAs($owner);
        $this->getJson('/api/groups/my-groups')
            ->assertStatus(200)
            ->assertJsonFragment(['phone' => '600111222'])
            ->assertJsonFragment(['medical_notes' => 'Toma medicación por la mañana']);

        Sanctum::actingAs($guest);
        $this->getJson('/api/groups/my-groups')
            ->assertStatus(200)
            ->assertJsonFragment(['phone' => null])
            ->assertJsonFragment(['medical_notes' => null]);
    }

    public function test_link_returns_patient_token(): void
    {
        $patient = $this->patient();
        $group = $this->group($patient);

        $response = $this->postJson('/api/patient/link', ['invite_code' => $group->invite_code])
            ->assertStatus(200)
            ->assertJsonStructure(['access_token', 'token_type', 'user']);

        $this->assertSame('p', $response->json('user.role'));
        $this->assertNotEmpty($response->json('access_token'));
    }

    public function test_link_with_invalid_code_fails(): void
    {
        $this->postJson('/api/patient/link', ['invite_code' => 'NOEXISTE'])
            ->assertStatus(422);
    }

    public function test_link_inactive_patient_is_forbidden(): void
    {
        $patient = $this->patient(['is_active' => false]);
        $group = $this->group($patient);

        $this->postJson('/api/patient/link', ['invite_code' => $group->invite_code])
            ->assertStatus(403);
    }
}
