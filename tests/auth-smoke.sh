#!/usr/bin/env bash

set -euo pipefail

root_dir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root_dir"

for command_name in curl openssl script php; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        printf 'Missing required command: %s\n' "$command_name" >&2
        exit 1
    fi
done

if ! php -r 'exit(extension_loaded("sqlite3") ? 0 : 1);'; then
    printf 'The PHP sqlite3 extension is required.\n' >&2
    exit 1
fi

database_file="$(mktemp /tmp/photo-album-auth-smoke.XXXXXX)"
cache_directory="$(mktemp -d /tmp/photo-album-auth-cache.XXXXXX)"
password_file="$(mktemp /tmp/photo-album-auth-password.XXXXXX)"
admin_log="$(mktemp /tmp/photo-album-auth-admin.XXXXXX)"
cookie_jar="$(mktemp /tmp/photo-album-auth-cookies.XXXXXX)"
response_body="$(mktemp /tmp/photo-album-auth-body.XXXXXX)"
response_headers="$(mktemp /tmp/photo-album-auth-headers.XXXXXX)"
server_log="$(mktemp /tmp/photo-album-auth-server.XXXXXX)"
server_pid=''
test_email='auth-smoke@example.test'
test_port="${AUTH_TEST_PORT:-18085}"
base_url="http://127.0.0.1:${test_port}/"

cleanup() {
    if [[ -n "$server_pid" ]]; then
        kill "$server_pid" 2>/dev/null || true
        wait "$server_pid" 2>/dev/null || true
    fi

    rm -f \
        "$database_file" "$database_file-journal" "$database_file-wal" "$database_file-shm" \
        "$password_file" "$admin_log" "$cookie_jar" "$response_body" "$response_headers" "$server_log"
    find "$cache_directory" -type f -delete
    rmdir "$cache_directory"
}
trap cleanup EXIT

env CI_ENVIRONMENT=development "database.default.database=$database_file" \
    php -d variables_order=EGPCS spark migrate --all >/dev/null
openssl rand -base64 32 | tr -d '\n' > "$password_file"

{
    sleep 1
    cat "$password_file"
    printf '\n'
    sleep 1
    cat "$password_file"
    printf '\n'
} | script -q -e -c \
    "env CI_ENVIRONMENT=development 'database.default.database=$database_file' php -d variables_order=EGPCS spark photoalbum:admin $test_email" \
    /dev/null > "$admin_log" 2>&1

php -r '
$output = file_get_contents($argv[1]);
$password = file_get_contents($argv[2]);
exit(str_contains($output, $password) ? 1 : 0);
' "$admin_log" "$password_file"
grep -q 'Administrator account created' "$admin_log"

env CI_ENVIRONMENT=development "database.default.database=$database_file" \
    "cache.file.storePath=$cache_directory" "app.baseURL=$base_url" \
    php -d variables_order=EGPCS -S "127.0.0.1:$test_port" -t public system/rewrite.php > "$server_log" 2>&1 &
server_pid=$!

for _ in $(seq 1 50); do
    if curl --silent --fail "$base_url" >/dev/null 2>&1; then
        break
    fi
    sleep 0.1
done

request() {
    curl --silent --show-error --max-time 5 \
        --cookie "$cookie_jar" --cookie-jar "$cookie_jar" \
        --dump-header "$response_headers" --output "$response_body" \
        --write-out '%{http_code}' "$@"
}

token_from_response() {
    sed -n 's/.*name="csrf_test_name" value="\([^"]*\)".*/\1/p' "$response_body" | head -n 1
}

assert_location_suffix() {
    local expected="$1"
    local location

    location="$(sed -n 's/^[Ll]ocation: //p' "$response_headers" | tr -d '\r' | head -n 1)"
    if [[ "$location" != *"$expected" ]]; then
        printf 'FAIL redirect location: expected suffix %s, got %s\n' "$expected" "$location" >&2
        exit 1
    fi
}

assert_status() {
    local expected="$1"
    local actual="$2"
    local label="$3"

    if [[ "$actual" != "$expected" ]]; then
        printf 'FAIL %s: expected HTTP %s, got %s\n' "$label" "$expected" "$actual" >&2
        head -c 1000 "$response_body" >&2
        printf '\n' >&2
        exit 1
    fi
    printf 'PASS %s\n' "$label"
}

unauthenticated_status="$(request "$base_url")"
assert_status 302 "$unauthenticated_status" 'unauthenticated home access redirects'
grep -qi '^Location: .*login' "$response_headers"

registration_status="$(request "${base_url}register")"
assert_status 404 "$registration_status" 'public registration route is absent'

login_status="$(request "${base_url}login")"
assert_status 200 "$login_status" 'login page loads'
grep -q 'name="password"' "$response_body"
if grep -q 'name="register"' "$response_body"; then
    printf 'FAIL registration link is present on login page\n' >&2
    exit 1
fi

csrf_status="$(request --request POST --data-urlencode "email=$test_email" --data-urlencode 'password=not-a-valid-login' "${base_url}login")"
assert_status 403 "$csrf_status" 'login rejects missing CSRF token'

login_status="$(request "${base_url}login")"
assert_status 200 "$login_status" 'login form is available after CSRF rejection'
csrf_token="$(token_from_response)"
if [[ -z "$csrf_token" ]]; then
    printf 'FAIL login form did not include a CSRF token\n' >&2
    exit 1
fi

failed_status="$(request --request POST \
    --data-urlencode "csrf_test_name=$csrf_token" \
    --data-urlencode "email=$test_email" \
    --data-urlencode 'password=definitely-not-the-password' \
    "${base_url}login")"
assert_status 303 "$failed_status" 'failed login redirects back to login'
grep -qi '^Location: .*login' "$response_headers"

login_status="$(request "${base_url}login")"
assert_status 200 "$login_status" 'failed-login feedback is displayed'
grep -q 'alert-danger' "$response_body"
csrf_token="$(token_from_response)"

success_status="$(request --request POST \
    --data-urlencode "csrf_test_name=$csrf_token" \
    --data-urlencode "email=$test_email" \
    --data-urlencode "password@$password_file" \
    "${base_url}login")"
assert_status 303 "$success_status" 'successful login redirects to the album'
assert_location_suffix '/'

home_status="$(request "$base_url")"
assert_status 200 "$home_status" 'authenticated home access succeeds'
grep -q "Signed in as $test_email" "$response_body"
csrf_token="$(token_from_response)"

logout_status="$(request --request POST \
    --data-urlencode "csrf_test_name=$csrf_token" \
    "${base_url}logout")"
assert_status 303 "$logout_status" 'logout succeeds'

unauthenticated_status="$(request "$base_url")"
assert_status 302 "$unauthenticated_status" 'home access is denied after logout'
grep -qi '^Location: .*login' "$response_headers"

get_logout_status="$(request "${base_url}logout")"
assert_status 404 "$get_logout_status" 'logout is not exposed as GET'

throttled=false
for _ in $(seq 1 11); do
    throttle_status="$(request "${base_url}login")"
    if [[ "$throttle_status" == 429 ]]; then
        throttled=true
        break
    fi
    assert_status 200 "$throttle_status" 'login remains available below the throttle limit'
done
if [[ "$throttled" != true ]]; then
    printf 'FAIL login throttling did not return HTTP 429\n' >&2
    exit 1
fi
printf 'PASS login throttling returns HTTP 429\n'
