# Photo Album project instructions

## Goal

Build a PHP photo album using the latest stable CodeIgniter 4 release compatible
with the production PHP version. Use SQLite and session-based login.

## Architecture

- Use CodeIgniter Shield for authentication.
- Disable public registration. Provide a secure CLI command to create an
  administrator without storing a default password in source code.
- All authenticated users may browse the shared album.
- Only administrators may upload or delete photos.
- Use SQLite for authentication records and photo metadata.
- Store photo files on disk, not as database blobs.
- Keep SQLite, originals, and previews outside the public web directory.
- Serve originals and previews through routes that check authentication and
  authorization on every request.

## Images

- Initially support JPEG and PNG.
- Preserve original uploaded file bytes.
- Generate separate previews fitting inside a 450 by 450 pixel bounding box.
- Preserve aspect ratio; do not crop, stretch, or upscale.
- Apply EXIF orientation to previews when available.
- Validate actual image content, MIME type, file size, and decoded pixel limits.
- Generate random storage filenames; never trust a client-supplied file path.
- Paginate the gallery and lazy-load previews.
- Clicking a preview opens the original through an authorized route.

## Security

- Use framework authentication, password hashing, CSRF protection, and escaped output.
- Apply login throttling and secure session handling.
- Use explicit routes and disable legacy automatic routing.
- Never commit passwords, production .env files, SQLite databases, uploaded
  photos, session files, logs, or deployment credentials.
- Include authorization tests for direct original and preview URLs.

## Development

- Inspect existing repository files and Git changes before editing.
- Preserve existing work and repository history.
- Use Composer locally; never require Composer on the remote server.
- Commit composer.json and composer.lock; ignore vendor/.
- Build production releases locally with production dependencies included.
- Use migrations for all database schema changes.
- Keep PLAN.md updated with completed work, decisions, and the next task.
- Implement one milestone at a time.
- Run relevant tests and report what passed, failed, or could not be checked.
- Do not push or deploy unless explicitly requested.

## Deployment

- Only public/ is the web document root.
- Keep production configuration and persistent data separate from releases.
- Deployment must preserve the database, photos, and other persistent state.
- Document initial setup, migrations, administrator creation, backups, and rollback.
