#!/usr/bin/env bash
# Play a random line for a category in the selected character's voice.
# Usage: play.sh <category>   (hook JSON arrives on stdin)
#        play.sh --turn-start      (records when the user's prompt was sent)
input="$(cat 2>/dev/null)"
cat="${1:-}"
sid="$(printf '%s' "$input" | grep -o '"session_id" *: *"[^"]*"' | head -n1 | sed 's/.*"\([^"]*\)"$/\1/')"
rundir="${XDG_RUNTIME_DIR:-/tmp}/claude-advisor-sounds"
turnfile="$rundir/turn-${sid:-none}"

if [ "$cat" = "--turn-start" ]; then
  mkdir -p "$rundir" && date +%s >"$turnfile"
  exit 0
fi
[ "${ADVISOR_SOUNDS:-on}" = "off" ] && exit 0

# "done" fires after every reply: silent for quick ones, a short acknowledgement
# for medium ones, the task-finished line only for long turns
if [ "$cat" = "done" ] && [ -f "$turnfile" ]; then
  started="$(cat "$turnfile")"
  elapsed=$(( $(date +%s) - ${started:-0} ))
  [ "$elapsed" -lt "${ADVISOR_ACK_TURN:-10}" ] && exit 0
  [ "$elapsed" -lt "${ADVISOR_MIN_TURN:-30}" ] && cat=ack
fi

root="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
sounds="$root/sounds"
state="${XDG_STATE_HOME:-$HOME/.local/state}/claude-advisor-sounds/character"

char="${ADVISOR_CHARACTER:-}"
[ -z "$char" ] && [ -f "$state" ] && char="$(head -n1 "$state")"
char="${char:-advisor}"

if [ "$char" = "random" ]; then
  # one lord per session: hash the session id so every event in it uses the same voice
  lords=()
  for d in "$sounds"/*/; do d="${d%/}"; d="${d##*/}"; [ "$d" != advisor ] && lords+=("$d"); done
  [ ${#lords[@]} -eq 0 ] && exit 0
  if [ -n "$sid" ]; then
    n=$(printf '%s' "$sid" | cksum | cut -d' ' -f1)
  else
    n=$RANDOM
  fi
  char="${lords[n % ${#lords[@]}]}"
fi

shopt -s nullglob
clips=("$sounds/$char/$cat"/*.wav)
# lords don't have every category; the advisor covers the rest
[ ${#clips[@]} -eq 0 ] && clips=("$sounds/advisor/$cat"/*.wav)
[ ${#clips[@]} -eq 0 ] && exit 0
clip="${clips[RANDOM % ${#clips[@]}]}"
vol="${ADVISOR_VOLUME:-1.0}"

pidfile="${XDG_RUNTIME_DIR:-/tmp}/claude-advisor-sounds.pid"
if [ -f "$pidfile" ]; then
  pid="$(cat "$pidfile")"
  kill -- -"$pid" 2>/dev/null || kill "$pid" 2>/dev/null || true
fi

if command -v cygpath >/dev/null && command -v powershell.exe >/dev/null; then
  # Windows (Git Bash): no setsid or CLI player, so let Windows Media decode the ADPCM clip
  winclip="$(cygpath -w "$clip")"
  winclip="${winclip//\'/\'\'}"
  ps="Add-Type -AssemblyName PresentationCore; \$m = New-Object System.Windows.Media.MediaPlayer; \$m.Volume = $vol; \$m.Open([uri]'$winclip'); \$i = 0; while (-not \$m.NaturalDuration.HasTimeSpan -and \$i -lt 40) { Start-Sleep -Milliseconds 50; \$i++ }; \$m.Play(); \$ms = 8000; if (\$m.NaturalDuration.HasTimeSpan) { \$ms = [int]\$m.NaturalDuration.TimeSpan.TotalMilliseconds + 300 }; Start-Sleep -Milliseconds \$ms; \$m.Close()"
  powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -Command "$ps" </dev/null >/dev/null 2>&1 &
  echo $! >"$pidfile"
  exit 0
elif command -v pw-play >/dev/null; then
  cmd=(pw-play --volume "$vol" "$clip")
elif command -v paplay >/dev/null; then
  cmd=(paplay "$clip")
elif command -v afplay >/dev/null; then
  cmd=(afplay -v "$vol" "$clip")
elif command -v ffplay >/dev/null; then
  cmd=(ffplay -nodisp -autoexit -loglevel quiet -volume "$(awk "BEGIN{print int($vol*100)}")" "$clip")
else
  exit 0
fi

setsid "${cmd[@]}" </dev/null >/dev/null 2>&1 &
echo $! >"$pidfile"
exit 0
