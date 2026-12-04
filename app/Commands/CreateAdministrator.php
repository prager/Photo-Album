<?php

namespace App\Commands;

use CodeIgniter\CLI\BaseCommand;
use CodeIgniter\CLI\CLI;
use CodeIgniter\Shield\Entities\User;
use CodeIgniter\Shield\Models\UserModel;
use RuntimeException;

class CreateAdministrator extends BaseCommand
{
    protected $group = 'Photo Album';

    protected $name = 'photoalbum:admin';

    protected $description = 'Create an administrator account interactively.';

    protected $usage = 'photoalbum:admin <email>';

    protected $arguments = [
        'email' => 'Email address for the administrator account.',
    ];

    public function run(array $params): int
    {
        if (count($params) !== 1) {
            CLI::error('Provide exactly one administrator email address.');

            return EXIT_ERROR;
        }

        $email = strtolower(trim($params[0]));
        if (strlen($email) > 254 || filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
            CLI::error('The administrator email address is invalid.');

            return EXIT_ERROR;
        }

        $password        = $this->promptSecret('Password');
        $passwordConfirm = $this->promptSecret('Confirm password');

        if (! hash_equals($password, $passwordConfirm)) {
            CLI::error('The passwords do not match.');

            return EXIT_ERROR;
        }

        if (
            strlen($password) > 255
            || (config('Auth')->hashAlgorithm === PASSWORD_BCRYPT && strlen($password) > 72)
        ) {
            CLI::error('The password is too long for the configured password hash.');

            return EXIT_ERROR;
        }

        $candidate = new User(['email' => $email]);
        $result    = service('passwords')->check($password, $candidate);
        if (! $result->isOK()) {
            CLI::error($result->reason());

            return EXIT_ERROR;
        }

        $users = model(UserModel::class);
        if ($users->findByCredentials(['email' => $email]) !== null) {
            CLI::error('An account already exists for that email address.');

            return EXIT_ERROR;
        }

        $user = new User([
            'email'    => $email,
            'password' => $password,
        ]);

        if (! $users->allowEmptyInserts()->save($user)) {
            $messages = $users->errors();
            CLI::error($messages === [] ? 'Could not create the administrator account.' : implode(' ', $messages));

            return EXIT_ERROR;
        }

        $createdUser = $users->findById($users->getInsertID());
        if ($createdUser === null) {
            throw new RuntimeException('Administrator was created but could not be reloaded.');
        }

        $createdUser->addGroup('admin');

        CLI::write('Administrator account created.', 'green');

        return EXIT_SUCCESS;
    }

    private function promptSecret(string $label): string
    {
        if (
            PHP_OS_FAMILY === 'Windows'
            || ! defined('STDIN')
            || ! function_exists('stream_isatty')
            || ! stream_isatty(STDIN)
            || ! function_exists('exec')
        ) {
            throw new RuntimeException('Run this command from an interactive terminal to enter the password securely.');
        }

        exec('stty -g < /dev/tty 2>/dev/null', $terminalMode, $status);
        if ($status !== 0 || ! isset($terminalMode[0])) {
            throw new RuntimeException('Could not read the terminal settings for hidden password input.');
        }

        exec('stty -echo < /dev/tty 2>/dev/null', $output, $status);
        if ($status !== 0) {
            throw new RuntimeException('Could not disable terminal echo for password input.');
        }

        try {
            fwrite(STDOUT, $label . ': ');
            $password = fgets(STDIN);
        } finally {
            exec('stty ' . escapeshellarg($terminalMode[0]) . ' < /dev/tty 2>/dev/null', $output, $status);
            fwrite(STDOUT, PHP_EOL);

            if ($status !== 0) {
                throw new RuntimeException('Could not restore terminal settings after password input.');
            }
        }

        if ($password === false) {
            throw new RuntimeException('Could not read password input.');
        }

        return rtrim($password, "\r\n");
    }
}
