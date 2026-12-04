<?php

namespace Config;

use CodeIgniter\Shield\Config\AuthGroups as ShieldAuthGroups;

class AuthGroups extends ShieldAuthGroups
{
    public string $defaultGroup = 'user';

    public array $groups = [
        'admin' => [
            'title'       => 'Administrator',
            'description' => 'Can manage the shared photo album.',
        ],
        'user' => [
            'title'       => 'User',
            'description' => 'Can browse the shared photo album.',
        ],
    ];

    public array $permissions = [
        'admin.access' => 'Can access administrator actions',
    ];

    public array $matrix = [
        'admin' => ['admin.*'],
        'user'  => [],
    ];
}
