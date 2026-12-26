#!/usr/bin/env bash
command -v wlrctl >/dev/null || exit 1

PIDFILE="${XDG_RUNTIME_DIR:-/tmp}/autoscroll.pid"
STEP="${1:-2}"      # pixels per tick (increase for faster, negative = scroll up)
DELAY="${2:-0.08}"  # seconds between ticks (increase for slower)

if [ -f "$PIDFILE" ]; then
  PID="$(cat "$PIDFILE")"
  if kill -0 "$PID" 2>/dev/null; then
    pkill -P "$PID" 2>/dev/null
    kill "$PID" 2>/dev/null
    rm -f "$PIDFILE"
    command -v notify-send >/dev/null && notify-send -t 1000 -h string:x-canonical-private-synchronous:autoscroll "Autoscroll" "Stopped"
    exit 0
  fi
  rm -f "$PIDFILE"
fi

(
  trap 'rm -f "$PIDFILE"' EXIT
  sleep 0.35
  while true; do
    wlrctl pointer scroll "$STEP" 0
    sleep "$DELAY"
  done
) >/dev/null 2>&1 &

echo $! > "$PIDFILE"
command -v notify-send >/dev/null && notify-send -t 1000 -h string:x-canonical-private-synchronous:autoscroll "Autoscroll" "Started"
