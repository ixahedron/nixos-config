# Output chooser for xdg-desktop-portal-wlr (screencast).
#
# Contract (see xdg-desktop-portal-wlr(5), "OUTPUT CHOOSER"): print exactly one
# line on stdout to pick a source, or nothing to decline. Valid lines are
#   "Monitor: <output-name>"   -> share a whole screen
#   "Window: <toplevel-id>"    -> share one window (ext-foreign-toplevel-list-v1)
# Anything else, or empty output, is treated as "user declined".
#
# Behaviour: build a menu of every screen (first) and every open window, then
# let fuzzel pick. The whole screen is pre-selected, so a single Enter shares
# the screen; type or arrow-down to pick a window instead. If there is only one
# possible source, pick it without prompting.
#
# runtimeInputs (wired up in wayland.nix): sway jq fuzzel lswt.

# Column 1 is the portal token; column 2 is the label shown in the picker.
# The two are tab-separated -- fuzzel displays column 2 but returns column 1.
screens=$(swaymsg -t get_outputs \
  | jq -r '.[] | select(.active)
      | "Monitor: \(.name)\t▣  Whole screen — \(.name)  ·  \(.current_mode.width)×\(.current_mode.height)"') \
  || screens=""

windows=$(lswt --json \
  | jq -r '.toplevels[]
      | "Window: \(.identifier)\t▢  \(."app-id") — \(.title)"') \
  || windows=""

menu=""
if [ -n "$screens" ]; then
  menu="$screens"
fi
if [ -n "$windows" ]; then
  if [ -n "$menu" ]; then
    menu="$menu"$'\n'"$windows"
  else
    menu="$windows"
  fi
fi

# Nothing shareable -> decline.
[ -n "$menu" ] || exit 0

# Exactly one source (e.g. a lone screen with no windows open): take it, no UI.
mapfile -t lines <<< "$menu"
if [ "${#lines[@]}" -eq 1 ]; then
  printf '%s\n' "${menu%%$'\t'*}"
  exit 0
fi

# Otherwise prompt, with the whole screen pre-selected (index 0 == first screen).
# --config points at our OWN fuzzel config (FUZZEL_CHOOSER_CONFIG, injected by
# the Nix wrapper): the user's launcher config rebinds Enter to execute-input
# (return the typed text) and disables execute, which would make Enter here
# return the empty search box instead of the highlighted row. Our config binds
# Enter to execute (accept the selection). --only-match also forbids custom
# entries as a backstop.
choice=$(printf '%s\n' "$menu" \
  | fuzzel --config "$FUZZEL_CHOOSER_CONFIG" \
      --dmenu --only-match --select-index 0 \
      --prompt 'Share (Enter = whole screen): ' \
      --with-nth 2 --accept-nth 1) \
  || choice=""

# Cancelled (Esc) -> decline.
[ -n "$choice" ] || exit 0
printf '%s\n' "$choice"
