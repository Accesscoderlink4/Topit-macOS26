#!/bin/zsh
set -euo pipefail

MODE="${1:-run}"
APP_NAME="Topit"
BUNDLE_ID="com.lihaoyun6.Topit"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/build/Topit.app"
BINARY="$APP/Contents/MacOS/Topit"

pkill -x "$APP_NAME" >/dev/null 2>&1 || true
"$ROOT/build.sh"

open_app() {
  /usr/bin/open -n "$APP"
}

case "$MODE" in
  run)
    open_app
    ;;
  --debug|debug)
    /usr/bin/lldb -- "$BINARY"
    ;;
  --logs|logs)
    open_app
    /usr/bin/log stream --info --style compact --predicate "process == \"$APP_NAME\""
    ;;
  --telemetry|telemetry)
    open_app
    /usr/bin/log stream --info --style compact --predicate "subsystem == \"$BUNDLE_ID\""
    ;;
  --verify|verify)
    open_app
    for _ in {1..20}; do
      if pgrep -x "$APP_NAME" >/dev/null; then
        echo "OK: $APP_NAME is running"
        exit 0
      fi
      sleep 0.25
    done
    echo "ERROR: $APP_NAME did not stay running" >&2
    exit 1
    ;;
  *)
    echo "usage: $0 [run|--debug|--logs|--telemetry|--verify]" >&2
    exit 2
    ;;
esac
