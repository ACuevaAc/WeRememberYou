<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TaskOption extends Model
{
    protected $fillable = [
        'task_id',
        'label',
        'is_correct',
        'position',
    ];

    protected function casts(): array
    {
        return [
            'is_correct' => 'boolean',
            'position' => 'integer',
        ];
    }
}
