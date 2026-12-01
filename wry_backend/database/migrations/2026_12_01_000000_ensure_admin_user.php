<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

return new class extends Migration
{
    private const ADMIN_EMAIL = 'admin@werememberyou.com';
    private const ADMIN_PASSWORD = 'Admin1234';

    public function up(): void
    {
        $data = [
            'role' => 'a',
            'is_active' => true,
            'password' => Hash::make(self::ADMIN_PASSWORD),
            'updated_at' => now(),
        ];

        if (DB::table('users')->where('email', self::ADMIN_EMAIL)->exists()) {
            DB::table('users')->where('email', self::ADMIN_EMAIL)->update($data);
            return;
        }

        DB::table('users')->insert(array_merge($data, [
            'name' => 'Administrador',
            'email' => self::ADMIN_EMAIL,
            'phone' => null,
            'created_at' => now(),
        ]));
    }

    public function down(): void
    {
    }
};
