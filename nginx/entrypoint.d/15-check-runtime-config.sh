#!/bin/sh
# Runs before 20-envsubst-on-templates.sh. PORT, API_BASE and GIT_SHA are pasted as text into the
# nginx configuration (API_BASE also into a JavaScript string), so a value outside a narrow
# character set stops the container instead of producing broken or injected configuration.
set -eu

fail() {
    echo "$0: $1" >&2
    exit 1
}

case "${PORT:-}" in
    '' | *[!0-9]*) fail "PORT must be a number" ;;
esac

case "${API_BASE:-}" in
    *[!A-Za-z0-9._~:/-]*) fail "API_BASE may contain only letters, digits and . _ ~ : / -" ;;
    http://?* | https://?*) ;;
    *) fail "API_BASE must start with http:// or https://" ;;
esac

case "${GIT_SHA:-}" in
    '' | *[!A-Za-z0-9._-]*) fail "GIT_SHA may contain only letters, digits and . _ -" ;;
esac
