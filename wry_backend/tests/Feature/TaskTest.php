<?php

namespace Tests\Feature;

use App\Models\FamilyGroup;
use App\Models\GroupMember;
use App\Models\Task;
use App\Models\TaskTemplate;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class TaskTest extends TestCase
{
    use RefreshDatabase;

    private function caregiver(): User
    {
        return User::factory()->create(['role' => 'u']);
    }

    private function patient(): User
    {
        return User::factory()->create(['role' => 'p']);
    }

    private function group(User $patient, User $owner): FamilyGroup
    {
        $group = FamilyGroup::create([
            'group_name' => 'Grupo de '.$patient->name,
            'patient_id' => $patient->id,
            'invite_code' => strtoupper(substr(md5(uniqid('', true)), 0, 6)),
        ]);

        GroupMember::create([
            'family_group_id' => $group->id,
            'user_id' => $owner->id,
            'is_owner' => true,
        ]);

        return $group;
    }

    private function template(): TaskTemplate
    {
        return TaskTemplate::create([
            'title' => 'Nombra tres animales',
            'category' => 'cognitive',
            'instructions' => 'Di tres animales.',
            'duration_minutes' => 2,
        ]);
    }

    private function quizTask(FamilyGroup $group, User $owner, User $patient): Task
    {
        $task = Task::create([
            'group_id' => $group->id,
            'patient_id' => $patient->id,
            'created_by' => $owner->id,
            'title' => '¿Quién es tu hija?',
            'category' => 'orientation',
            'type' => 'quiz',
        ]);

        $task->options()->create([
            'label' => 'María',
            'is_correct' => true,
            'position' => 0,
        ]);
        $task->options()->create([
            'label' => 'Laura',
            'is_correct' => false,
            'position' => 1,
        ]);

        return $task;
    }

    public function test_guest_cannot_access_tasks(): void
    {
        $this->getJson('/api/task-templates')->assertStatus(401);
        $this->getJson('/api/patient/tasks')->assertStatus(401);
    }

    public function test_templates_are_listed(): void
    {
        $this->template();
        Sanctum::actingAs($this->caregiver());

        $this->getJson('/api/task-templates')
            ->assertStatus(200)
            ->assertJsonFragment(['title' => 'Nombra tres animales']);
    }

    public function test_non_member_cannot_list_tasks(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $group = $this->group($patient, $owner);
        Sanctum::actingAs($this->caregiver());

        $this->getJson("/api/groups/{$group->id}/patients/{$patient->id}/tasks")
            ->assertStatus(403);
    }

    public function test_member_creates_task_from_template(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $group = $this->group($patient, $owner);
        $template = $this->template();
        Sanctum::actingAs($owner);

        $this->postJson("/api/groups/{$group->id}/patients/{$patient->id}/tasks", [
            'type' => 'template',
            'template_id' => $template->id,
        ])->assertStatus(201)
            ->assertJsonPath('title', 'Nombra tres animales')
            ->assertJsonPath('type', 'template');
    }

    public function test_member_creates_task_from_inline_template(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $group = $this->group($patient, $owner);
        Sanctum::actingAs($owner);

        $this->postJson("/api/groups/{$group->id}/patients/{$patient->id}/tasks", [
            'type' => 'template',
            'title' => 'Marcha sentado',
            'category' => 'mobility',
            'instructions' => 'Mueve los pies sentado.',
            'duration_minutes' => 1,
        ])->assertStatus(201)
            ->assertJsonPath('title', 'Marcha sentado')
            ->assertJsonPath('category', 'mobility');
    }

    public function test_member_creates_quiz_with_options(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $group = $this->group($patient, $owner);
        Sanctum::actingAs($owner);

        $this->postJson("/api/groups/{$group->id}/patients/{$patient->id}/tasks", [
            'type' => 'quiz',
            'title' => '¿Quién es tu hija?',
            'category' => 'orientation',
            'options' => [
                ['label' => 'María', 'is_correct' => true],
                ['label' => 'Laura', 'is_correct' => false],
            ],
        ])->assertStatus(201)
            ->assertJsonCount(2, 'options');

        $this->assertDatabaseHas('task_options', ['label' => 'María', 'is_correct' => true]);
    }

    public function test_quiz_requires_exactly_one_correct_option(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $group = $this->group($patient, $owner);
        Sanctum::actingAs($owner);

        $this->postJson("/api/groups/{$group->id}/patients/{$patient->id}/tasks", [
            'type' => 'quiz',
            'title' => '¿Quién es?',
            'category' => 'orientation',
            'options' => [
                ['label' => 'A', 'is_correct' => true],
                ['label' => 'B', 'is_correct' => true],
            ],
        ])->assertStatus(422);
    }

    public function test_patient_only_sees_own_tasks(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $other = $this->patient();
        $group = $this->group($patient, $owner);
        $otherGroup = $this->group($other, $owner);

        $this->quizTask($group, $owner, $patient);
        $this->quizTask($otherGroup, $owner, $other);

        Sanctum::actingAs($patient);
        $this->getJson('/api/patient/tasks')
            ->assertStatus(200)
            ->assertJsonCount(1);
    }

    public function test_patient_executes_own_task(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $group = $this->group($patient, $owner);
        $task = $this->quizTask($group, $owner, $patient);
        $option = $task->options()->where('is_correct', true)->firstOrFail();

        Sanctum::actingAs($patient);
        $this->postJson("/api/tasks/{$task->id}/executions", [
            'status' => 'done',
            'answered_option_id' => $option->id,
        ])->assertStatus(201);

        $this->assertDatabaseHas('task_executions', [
            'task_id' => $task->id,
            'patient_id' => $patient->id,
            'status' => 'done',
        ]);
    }

    public function test_patient_cannot_execute_other_task(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $other = $this->patient();
        $group = $this->group($patient, $owner);
        $task = $this->quizTask($group, $owner, $patient);

        Sanctum::actingAs($other);
        $this->postJson("/api/tasks/{$task->id}/executions", [
            'status' => 'skipped',
        ])->assertStatus(403);
    }

    public function test_creator_and_owner_can_delete_but_guest_cannot(): void
    {
        $owner = $this->caregiver();
        $patient = $this->patient();
        $group = $this->group($patient, $owner);
        $task = $this->quizTask($group, $owner, $patient);

        $guest = $this->caregiver();
        GroupMember::create([
            'family_group_id' => $group->id,
            'user_id' => $guest->id,
            'is_owner' => false,
        ]);

        Sanctum::actingAs($guest);
        $this->deleteJson("/api/tasks/{$task->id}")->assertStatus(403);

        Sanctum::actingAs($owner);
        $this->deleteJson("/api/tasks/{$task->id}")->assertStatus(200);
        $this->assertDatabaseMissing('tasks', ['id' => $task->id]);
    }
}
