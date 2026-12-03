#!/usr/bin/env bash
# Smoke test of a deployed UI: the page, its script bundle, a deep route, the runtime
# configuration and the version. It reads only.
set -euo pipefail

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

: "${APP_URL:?APP_URL is empty: set this variable in the GitHub environment}"
: "${EXPECTED_SHA:?EXPECTED_SHA is empty}"
base=${APP_URL%/}
request_timeout=${REQUEST_TIMEOUT_SECONDS:-90}

# get PATH: requires HTTP 200 and sets the variables "body" and "content_type".
get() {
  local response status meta
  response=$(curl --silent --show-error --max-time "$request_timeout" \
    --write-out '\n%{http_code} %{content_type}' "$base$1") || fail "GET $1: no answer"
  meta=${response##*$'\n'}
  body=${response%$'\n'*}
  status=${meta%% *}
  content_type=${meta#* }
  [ "$status" = 200 ] || fail "GET $1 answered HTTP $status, expected 200"
}

echo "Smoke test of $base, expected commit $EXPECTED_SHA"

get /
[[ $body == *'id="app"'* ]] || fail "GET / is not the application page"
[[ $body == *'/config.js'* ]] || fail "GET / does not load /config.js"
page=$body
echo "ok: GET / returns the application page"

# A missing bundle would leave a blank page although GET / succeeds.
bundle_pattern='src="(/assets/[^"]+\.js)"'
[[ $page =~ $bundle_pattern ]] || fail "GET / does not reference a script under /assets/"
bundle=${BASH_REMATCH[1]}
get "$bundle"
[[ $content_type == *javascript* ]] || fail "GET $bundle is not JavaScript but '$content_type'"
echo "ok: GET $bundle returns the script bundle"

# A reload on a client-side route must serve the same page, not 404.
for route in /login /wishlists/1 /smoke-test/deep/route; do
  get "$route"
  [ "$body" = "$page" ] || fail "GET $route differs from the page at /"
  echo "ok: GET $route returns the application page"
done

get /config.js
pattern="apiBase[\"']?[[:space:]]*:[[:space:]]*[\"']([^\"']*)[\"']"
[[ $body == *window.APP_CONFIG* && $body =~ $pattern ]] ||
  fail "GET /config.js does not set window.APP_CONFIG.apiBase, got: ${body:0:300}"
api_base=${BASH_REMATCH[1]}
[ -n "$api_base" ] || fail "apiBase in /config.js is empty"
# An https page cannot call an http API. This also catches an unset API_BASE (http://localhost).
if [[ $base == https://* && $api_base != https://* ]]; then
  fail "apiBase is '$api_base', but a UI served over https needs an https API: check API_BASE"
fi
echo "ok: /config.js points the UI to $api_base"

get /version
sha=$(jq -r '.sha? // empty' <<<"$body" 2>/dev/null) || sha=''
[ "$sha" = "$EXPECTED_SHA" ] || fail "GET /version reports '${sha:0:64}', expected $EXPECTED_SHA"
echo "ok: GET /version reports $sha"

echo "Smoke test passed"
