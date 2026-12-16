#!/usr/bin/env bash
# Installs the agents and the /coordinate skill into ~/.claude (or $CLAUDE_HOME) as symlinks to
# this repo, so `git pull` updates them. Never overwrites a file that isn't ours.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
MARKER="# eghed-claude-agents: copy made by install.sh; re-run it to update, it won't follow git pull"

dry=0 uninstall=0 b_model=""
installed=() already=() skipped=() removed=()
sum="Summary:"

usage() {
  cat <<USAGE
Usage: ./install.sh [--reviewer-b-model <model>] [--dry-run] [--uninstall]

  --reviewer-b-model <model>  install reviewer-b as a copy using <model> (e.g. sonnet) instead of
                              fable, for plans without it; the copy won't follow git pull
  --dry-run                   print what would be done, change nothing
  --uninstall                 remove what this script installed (links into this repo, its copies)
  CLAUDE_HOME                 environment variable; install here instead of ~/.claude
USAGE
}

while [ $# -gt 0 ]; do
  case "$1" in
    --reviewer-b-model)
      [ $# -ge 2 ] || { echo "--reviewer-b-model needs a model name" >&2; exit 2; }
      b_model="$2"; shift 2 ;;
    --dry-run) dry=1; shift ;;
    --uninstall) uninstall=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

say() { if [ "$dry" = 1 ]; then echo "would: $*"; else echo "$*"; fi; }
run() { [ "$dry" = 1 ] || "$@"; }

is_our_link() {  # symlink pointing into this repo
  [ -L "$1" ] && case "$(readlink "$1")" in "$REPO"/*) return 0 ;; esac
  return 1
}
is_our_copy() { [ -f "$1" ] && [ ! -L "$1" ] && grep -qF "eghed-claude-agents: copy" "$1"; }

link_item() {  # source target
  local src="$1" tgt="$2" name
  name="$(basename "$tgt")"
  if is_our_link "$tgt"; then
    echo "already installed: $name"; already+=("$name")
  elif is_our_copy "$tgt"; then
    local model
    model="$(sed -n 's/^model: *//p' "$tgt" | head -1)"
    echo "$name is your copy on $model; kept. Remove it to use the link."
    already+=("$name")
  elif [ -e "$tgt" ] || [ -L "$tgt" ]; then
    echo "WARNING: $tgt already exists and isn't ours; left alone" >&2
    skipped+=("$name")
  else
    say "link: $name"
    run ln -s "$src" "$tgt"; installed+=("$name")
  fi
}

copy_reviewer_b() {  # target
  local tgt="$1" name
  name="$(basename "$tgt")"
  if [ -e "$tgt" ] || [ -L "$tgt" ]; then
    if ! is_our_link "$tgt" && ! is_our_copy "$tgt"; then
      echo "WARNING: $tgt already exists and isn't ours; left alone" >&2
      skipped+=("$name"); return
    fi
    run rm "$tgt"
  fi
  say "copy with model $b_model: $name"
  if [ "$dry" = 0 ]; then
    # Replace the model line in the front matter and add the marker (a YAML comment) after it.
    awk -v m="$b_model" -v mark="$MARKER" '
      /^---$/ { fm++; print; next }
      fm == 1 && /^model:/ { print "model: " m; print mark; next }
      { print }' "$REPO/agents/reviewer-b.md" > "$tgt"
  fi
  installed+=("$name (copy)")
}

prune_stale() {  # links into this repo whose target is gone (renamed or removed agents, moved repo)
  local l
  for l in "$CLAUDE_HOME"/agents/* "$CLAUDE_HOME"/skills/*; do
    if is_our_link "$l" && [ ! -e "$l" ]; then
      say "remove stale link: $(basename "$l")"; run rm "$l"; removed+=("$(basename "$l")")
    fi
  done
}

remove_item() {
  local tgt="$1" name
  name="$(basename "$tgt")"
  if is_our_link "$tgt" || is_our_copy "$tgt"; then
    say "remove: $name"; run rm "$tgt"; removed+=("$name")
  elif [ -e "$tgt" ] || [ -L "$tgt" ]; then
    echo "left alone (not ours): $name"; skipped+=("$name")
  fi
}

[ "$dry" = 1 ] && sum="Summary (would have):"

if [ "$uninstall" = 1 ]; then
  prune_stale
  for f in "$REPO"/agents/*.md; do remove_item "$CLAUDE_HOME/agents/$(basename "$f")"; done
  remove_item "$CLAUDE_HOME/skills/coordinate"
  echo
  echo "$sum removed ${#removed[@]}, left alone ${#skipped[@]}."
  exit 0
fi

run mkdir -p "$CLAUDE_HOME/agents" "$CLAUDE_HOME/skills"
prune_stale

for f in "$REPO"/agents/*.md; do
  name="$(basename "$f")"
  if [ "$name" = "reviewer-b.md" ] && [ -n "$b_model" ]; then
    copy_reviewer_b "$CLAUDE_HOME/agents/$name"
  else
    link_item "$f" "$CLAUDE_HOME/agents/$name"
  fi
done
link_item "$REPO/skills/coordinate" "$CLAUDE_HOME/skills/coordinate"

echo
echo "$sum installed ${#installed[@]}, already there ${#already[@]}, skipped ${#skipped[@]}, stale links removed ${#removed[@]}."
if [ -n "$b_model" ]; then
  echo "reviewer-b is a copy using model '$b_model': it won't update with git pull."
  echo "After a pull, run ./install.sh --reviewer-b-model $b_model again to update it."
fi
if [ ${#skipped[@]} -gt 0 ]; then
  echo
  echo "Skipped, because you already have files with these names: ${skipped[*]}"
  echo "To use ours instead: rename or remove yours (in $CLAUDE_HOME/agents or /skills), then run ./install.sh again."
  echo "If you moved this folder, remove the old links (find ~/.claude/agents ~/.claude/skills -maxdepth 1 -type l) and run again."
fi
