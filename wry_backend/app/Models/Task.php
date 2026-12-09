<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Task extends Model
{
    protected $fillable = [
        'group_id',
        'patient_id',
        'created_by',
        'template_id',
        'title',
        'category',
        'type',
        'instructions',
        'duration_minutes',
        'image_base64',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'duration_minutes' => 'integer',
            'is_active' => 'boolean',
        ];
    }

    public function options()
    {
        return $this->hasMany(TaskOption::class)->orderBy('position');
    }

    public function executions()
    {
        return $this->hasMany(TaskExecution::class);
    }

    public function latestExecution()
    {
        return $this->hasOne(TaskExecution::class)->latestOfMany();
    }

    public function patient()
    {
        return $this->belongsTo(User::class, 'patient_id');
    }

    public function group()
    {
        return $this->belongsTo(FamilyGroup::class, 'group_id');
    }
}
