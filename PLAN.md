# Photo Album implementation plan

## Repository baseline and preservation

- The repository starts with only `README.md`, `LICENSE`, and `.gitignore`
  tracked; it has no application code or dependencies.
- Preserve the existing repository history and `LICENSE`; update the brief
  existing README to add the requested startup documentation.
- Preserve all pre-existing work, including the untracked `.vscode/` settings.
- Retain useful existing `.gitignore` rules while adding PHP application rules.
- Never commit credentials, production configuration, SQLite data, uploaded
  images, sessions, logs, or generated dependencies.

## Production details and compatibility

- PHP: production was reported as 8.5; PHP 8.3 was also confirmed acceptable.
- Latest stable versions verified from Packagist on 2026-12-03: CodeIgniter 4.7.6
  and Shield 1.5.0. Both require PHP 8.2 or newer; Shield's framework
  constraint permits CodeIgniter 4.7.6.
- Production extensions and Apache/Nginx are unknown. Production upload limits
  were reported as unlimited but still need verification at PHP and web-server
  levels.
- Production `public/` document-root control is available.
- Deployment is SFTP-only; production SSH and PHP CLI are unavailable. This is
  a constraint for migrations and first-administrator setup and must be
  addressed before release.
- Local PHP 8.3.6 and Composer 2.7.1 are available. Local `pdo_sqlite` and
  `sqlite3` are installed; GD, EXIF, intl, mbstring, fileinfo, and session are
  available.

## Milestones

### 1. Framework foundation — complete

- Install the latest stable compatible CodeIgniter 4 app starter without
  overwriting existing repository files. Per user direction, do not invoke
  Composer; use the official app-starter and framework source archives.
- Configure a local development environment using SQLite, provide a safe
  `.env.example`, and ensure generated/private state is ignored.
- Serve an escaped, minimal page through an explicit application route.
- Document startup with `php spark serve`.
- Acceptance: CodeIgniter 4.7.6 source and required framework-bundled runtime
  dependencies are present without Composer; PHP syntax checks pass; the local
  development server returns HTTP 200 with the expected page and stylesheet;
  the explicit `/` route is listed with auto-routing disabled; SQLite is
  configured at `writable/photo-album.sqlite`, outside `public/`; the existing
  license and untracked settings remain preserved.
- SQLite connectivity was subsequently verified as part of milestone 2.

### 2. Authentication — complete

- Install and configure CodeIgniter Shield 1.5.0 with SQLite sessions/login.
- Disable public registration; provide secure administrator creation without
  a source-controlled default password.
- Protect authenticated routes; enable CSRF, secure sessions, and login
  throttling.
- Acceptance: `tests/auth-smoke.sh` passes migrations and interactive
  administrator creation against an isolated SQLite database; verifies absent
  public registration, CSRF rejection, failed and successful login,
  authenticated and unauthenticated route access, logout, POST-only logout,
  and HTTP 429 when login requests exceed the configured throttle.

### 3. Photo storage

- Add photo metadata migrations, administrator-only upload/delete, JPEG/PNG
  content validation, private originals, and previews bounded to 450 × 450.
- Preserve original bytes; orient previews using EXIF when available; reject
  invalid, oversized, and excessive-pixel input.
- Acceptance: tests cover landscape, portrait, square, small, rotated, invalid,
  and oversized images; original file hashes remain unchanged.

### 4. Gallery

- Add a responsive, paginated gallery with lazy-loaded previews and authorized
  original viewing; protect image routes and administrator actions.
- Acceptance: direct preview/original requests are denied while logged out and
  after logout, and accessible while authenticated; pagination and lazy loading
  are verified.

### 5. Production release

- Build repeatable local releases with production vendor dependencies included
  and no Composer requirement on the remote server.
- Document SFTP deployment, migrations, first administrator, backup, restore,
  and rollback while keeping persistent data outside release directories.
- Acceptance: a clean release contains runtime dependencies, can be installed
  without remote Composer, preserves persistent database/photo paths across
  releases, and has verified deployment and recovery steps.

## Next task

Begin milestone 3: private photo storage, image validation, and bounded preview
generation. Before production release, confirm production extensions, web
server, effective upload limits, and how migrations/administrator setup will
be performed without SSH or PHP CLI.
