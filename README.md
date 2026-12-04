# Photo Album

A private photo album built with CodeIgniter 4. The framework foundation and
session-based administrator authentication are implemented; photo storage and
the gallery remain future milestones.

## Requirements

- PHP 8.2 or newer
- PHP extensions `intl`, `mbstring`, and `sqlite3`
- PHP CLI for migrations, administrator creation, and local development
- A web-server document root pointed at `public/`

SQLite data is stored in `writable/photo-album.sqlite`, outside the public
directory. Ensure the `writable/` directory is writable by PHP.

## Local development

The pinned CodeIgniter 4.7.6 framework, Shield 1.5.0, and Settings 2.4.0
sources are included. Dependencies were obtained from official source archives;
Composer is not used.

```sh
cp .env.example .env
php spark migrate --all
php spark photoalbum:admin admin@example.com
php spark serve
```

The administrator command prompts for a password and confirmation without
echoing either value. Run it in an interactive terminal. Public registration
is disabled; login is available at `/login`, and authenticated users can log
out using the protected POST form.

Open <http://localhost:8080/>. The database and migration state are created
outside `public/`.

## Authentication smoke test

Run `tests/auth-smoke.sh` to exercise migrations, administrator creation,
CSRF rejection, absent public registration, failed and successful login,
authenticated and unauthenticated access, logout, and login throttling. It
requires PHP with `sqlite3`, plus `curl`, `openssl`, and `script`. The test uses
and removes isolated temporary SQLite and cache storage.

## Dependency maintenance

Because Composer is not used, dependency versions must be updated deliberately
from verified upstream releases; this repository does not contain a Composer
lock file. Framework files are sourced from the official
[CodeIgniter 4 repository](https://github.com/codeigniter4/CodeIgniter4).
Their license is preserved in `LICENSE-CODEIGNITER-FRAMEWORK`; the app starter
license is preserved in `LICENSE-CODEIGNITER-APPSTARTER`.

Production deployment remains blocked on a verified way to run migrations and
create the first administrator because the hosting account currently has no
SSH or PHP CLI access.
