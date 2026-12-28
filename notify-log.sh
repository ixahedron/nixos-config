# notify-log <id>: append mako notification <id> to the rolling notification log.
# - run from mako's on-notify hook
# - log is JSONL; once it passes MAX lines it is trimmed back to KEEP, newest kept

MAX=5000
KEEP=4000

id=${1:?usage: notify-log <mako-notification-id>}
log="${XDG_STATE_HOME:-$HOME/.local/state}/notifications.jsonl"
mkdir -p "$(dirname "$log")"

entry=$(makoctl list -j | jq -c --argjson id "$id" --arg ts "$(date -Iseconds)" '
  .[] | select(.id == $id)
      | {ts: $ts, app: .app_name, summary, body, urgency}')
[ -n "$entry" ] || exit 0

# Notifications can arrive in bursts; serialise append + trim.
exec 9>>"$log.lock"
flock 9

printf '%s\n' "$entry" >> "$log"
if [ "$(wc -l < "$log")" -gt "$MAX" ]; then
  tail -n "$KEEP" "$log" > "$log.tmp"
  mv "$log.tmp" "$log"
fi
