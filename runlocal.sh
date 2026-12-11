#!/usr/bin/env bash
# Serve the site locally (auto-rebuild + livereload) and open it in the browser.
# Usage: ./runlocal.sh [jekyll serve args]   (PORT=4000 by default)
set -euo pipefail
cd "$(dirname "$0")"
PORT="${PORT:-4000}"
URL="http://localhost:$PORT/"

# Reuse an existing tab on this site (Chrome/Safari on macOS) instead of opening a new one.
open_tab() {
  if [[ "$(uname)" == Darwin ]]; then
    for app in "Google Chrome" "Safari"; do
      pgrep -x "$app" >/dev/null || continue
      if [[ "$app" == Safari ]]; then
        found=$(osascript <<EOF 2>/dev/null || true
tell application "Safari"
  repeat with w in windows
    repeat with t in tabs of w
      if URL of t starts with "http://localhost:$PORT" then
        set current tab of w to t
        set URL of t to URL of t
        set index of w to 1
        activate
        return "yes"
      end if
    end repeat
  end repeat
end tell
return "no"
EOF
)
      else
        found=$(osascript <<EOF 2>/dev/null || true
tell application "$app"
  repeat with w in windows
    set i to 0
    repeat with t in tabs of w
      set i to i + 1
      if URL of t starts with "http://localhost:$PORT" then
        set active tab index of w to i
        reload t
        set index of w to 1
        activate
        return "yes"
      end if
    end repeat
  end repeat
end tell
return "no"
EOF
)
      fi
      [[ "$found" == yes ]] && return
    done
    open "$URL"
  else
    xdg-open "$URL" >/dev/null 2>&1 || true
  fi
}

bundle check >/dev/null 2>&1 || bundle install

# Wait for the server in the background, then open/refresh the tab.
( for _ in $(seq 1 60); do
    curl -s -o /dev/null "$URL" && { open_tab; break; }
    sleep 1
  done ) &

exec bundle exec jekyll serve --livereload --port "$PORT" "$@"
