# notifs: read the notification log written by notify-log.
#   notifs            whole log, grouped by day, paged from the newest end
#   notifs <regex>    only entries whose app/summary/body match (case-insensitive)
#   notifs -f [regex] follow new notifications live

log="${XDG_STATE_HOME:-$HOME/.local/state}/notifications.jsonl"

follow=0
if [ "${1:-}" = "-f" ]; then follow=1; shift; fi
query=${1:-}

if [ ! -s "$log" ]; then
  echo "no notifications logged yet ($log)" >&2
  exit 0
fi

# shellcheck disable=SC2016 # jq program, not shell
lib='
def c($code): "\u001b[\($code)m";
def pad($n): (. + "                    ")[0:$n];
def matches: $q == "" or ("\(.app) \(.summary) \(.body // "")" | test($q; "i"));
def entry:
  (if .urgency == 2 then c("1;31") else c(33) end) + .ts[11:16] + c(0) + "  "
  + c(36) + (.app // "?" | pad(12)) + c(0) + " "
  + c(1) + (.summary // "") + c(0)
  + (.body // "" | if . == "" then "" else
      "\n" + (split("\n") | map("                     " + c(2) + . + c(0)) | join("\n"))
    end);
def day: .ts[0:10] + "T00:00:00Z" | fromdate | strftime("%a %d %b %Y");
'

if [ "$follow" = 1 ]; then
  # -F survives the logger swapping the file in on trim.
  tail -n 0 -F "$log" 2>/dev/null \
    | jq --unbuffered -r --arg q "$query" "$lib"'select(matches) | (.ts[0:10]) + " " + entry'
  exit
fi

render() {
  jq -rs --arg q "$query" "$lib"'
    reduce (.[] | select(matches)) as $e ({d: null, out: []};
      if ($e.ts[0:10]) != .d
      then .out += ["", c("1;35") + "── " + ($e | day) + " " + ("─" * 40) + c(0)] | .d = ($e.ts[0:10])
      else . end
      | .out += [$e | entry])
    | .out[]' "$log"
}

if [ -t 1 ]; then
  render | less -R +G
else
  render
fi
