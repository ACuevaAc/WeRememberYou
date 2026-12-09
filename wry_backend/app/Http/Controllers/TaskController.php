<?php

namespace App\Http\Controllers;

use App\Models\GroupMember;
use App\Models\Task;
use App\Models\TaskExecution;
use App\Models\TaskTemplate;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TaskController extends Controller
{
    public function templates()
    {
        return response()->json(
            TaskTemplate::orderBy('category')->orderBy('title')->get(),
            200
        );
    }

    public function index(Request $request, int $groupId, int $patientId)
    {
        $this->ensureMember($request->user()->id, $groupId);
        $this->ensurePatientInGroup($patientId, $groupId);

        $tasks = Task::with(['options', 'latestExecution'])
            ->where('group_id', $groupId)
            ->where('patient_id', $patientId)
            ->latest()
            ->get();

        return response()->json($tasks->map(fn (Task $task) => $this->serialize($task)));
    }

    public function store(Request $request, int $groupId, int $patientId)
    {
        $this->ensureMember($request->user()->id, $groupId);
        $this->ensurePatientInGroup($patientId, $groupId);

        $request->validate([
            'type' => 'required|in:template,quiz',
        ]);

        $task = $request->input('type') === 'template'
            ? $this->storeFromTemplate($request, $groupId, $patientId)
            : $this->storeQuiz($request, $groupId, $patientId);

        $task->load(['options', 'latestExecution']);

        return response()->json($this->serialize($task), 201);
    }

    public function destroy(Request $request, Task $task)
    {
        $this->ensureMember($request->user()->id, $task->group_id);

        if ($task->created_by !== $request->user()->id) {
            $this->ensureOwner($request->user()->id, $task->group_id);
        }

        $task->delete();

        return response()->json(['message' => 'Tarea eliminada.']);
    }

    public function patientTasks(Request $request)
    {
        $tasks = Task::with(['options', 'latestExecution'])
            ->where('patient_id', $request->user()->id)
            ->where('is_active', true)
            ->latest()
            ->get();

        return response()->json($tasks->map(fn (Task $task) => $this->serialize($task)));
    }

    public function execute(Request $request, Task $task)
    {
        if ($task->patient_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Esta tarea no pertenece al paciente.',
            ], 403);
        }

        $request->validate([
            'status' => 'required|in:done,skipped',
            'answered_option_id' => 'nullable|integer',
        ]);

        if ($task->type === 'quiz' && $request->filled('status') && $request->input('status') === 'done') {
            $request->validate([
                'answered_option_id' => 'required|exists:task_options,id',
            ]);

            $option = $task->options()->find($request->input('answered_option_id'));
            if ($option === null) {
                return response()->json([
                    'message' => 'La respuesta no pertenece a la tarea.',
                ], 422);
            }
        }

        $execution = TaskExecution::create([
            'task_id' => $task->id,
            'patient_id' => $request->user()->id,
            'status' => $request->input('status'),
            'answered_option_id' => $request->input('answered_option_id'),
            'executed_at' => now(),
        ]);

        return response()->json($execution, 201);
    }

    private function storeFromTemplate(Request $request, int $groupId, int $patientId): Task
    {
        $template = null;

        if ($request->filled('template_id')) {
            $request->validate(['template_id' => 'exists:task_templates,id']);
            $template = TaskTemplate::findOrFail($request->input('template_id'));
        } else {
            $request->validate([
                'title' => 'required|string|max:255',
                'category' => 'required|string|max:40',
                'instructions' => 'required|string',
                'duration_minutes' => 'nullable|integer',
            ]);
        }

        return Task::create([
            'group_id' => $groupId,
            'patient_id' => $patientId,
            'created_by' => $request->user()->id,
            'template_id' => $template?->id,
            'title' => $template?->title ?? $request->input('title'),
            'category' => $template?->category ?? $request->input('category'),
            'type' => 'template',
            'instructions' => $template?->instructions ?? $request->input('instructions'),
            'duration_minutes' => $template?->duration_minutes ?? $request->input('duration_minutes'),
        ]);
    }

    private function storeQuiz(Request $request, int $groupId, int $patientId): Task
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'category' => 'required|string|max:40',
            'instructions' => 'nullable|string',
            'image_base64' => 'nullable|string',
            'options' => 'required|array|min:2|max:4',
            'options.*.label' => 'required|string|max:255',
            'options.*.is_correct' => 'required|boolean',
        ]);

        $options = $request->input('options');
        $correct = array_filter($options, fn ($option) => (bool) $option['is_correct']);

        if (count($correct) !== 1) {
            abort(422, 'Debe haber exactamente una respuesta correcta.');
        }

        return DB::transaction(function () use ($request, $groupId, $patientId, $options) {
            $task = Task::create([
                'group_id' => $groupId,
                'patient_id' => $patientId,
                'created_by' => $request->user()->id,
                'title' => $request->input('title'),
                'category' => $request->input('category'),
                'type' => 'quiz',
                'instructions' => $request->input('instructions'),
                'image_base64' => $request->input('image_base64'),
            ]);

            foreach ($options as $index => $option) {
                $task->options()->create([
                    'label' => $option['label'],
                    'is_correct' => (bool) $option['is_correct'],
                    'position' => $index,
                ]);
            }

            return $task;
        });
    }

    private function serialize(Task $task): array
    {
        return [
            'id' => $task->id,
            'group_id' => $task->group_id,
            'patient_id' => $task->patient_id,
            'title' => $task->title,
            'category' => $task->category,
            'type' => $task->type,
            'instructions' => $task->instructions,
            'duration_minutes' => $task->duration_minutes,
            'image_base64' => $task->image_base64,
            'is_active' => $task->is_active,
            'latest_execution' => $task->latestExecution?->only(['status', 'executed_at']),
            'options' => $task->options->map(fn ($option) => [
                'id' => $option->id,
                'label' => $option->label,
                'is_correct' => $option->is_correct,
            ])->values(),
        ];
    }

    private function ensureMember(int $userId, int $groupId): void
    {
        $isMember = GroupMember::where('family_group_id', $groupId)
            ->where('user_id', $userId)
            ->exists();

        abort_unless($isMember, 403, 'No perteneces a este grupo.');
    }

    private function ensureOwner(int $userId, int $groupId): void
    {
        $isOwner = GroupMember::where('family_group_id', $groupId)
            ->where('user_id', $userId)
            ->where('is_owner', true)
            ->exists();

        abort_unless($isOwner, 403, 'Solo el propietario puede gestionar esta tarea.');
    }

    private function ensurePatientInGroup(int $patientId, int $groupId): void
    {
        $belongs = \App\Models\FamilyGroup::where('id', $groupId)
            ->where('patient_id', $patientId)
            ->exists();

        abort_unless($belongs, 404, 'El paciente no pertenece al grupo.');
    }
}
