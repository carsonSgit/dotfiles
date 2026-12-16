#!/usr/bin/env bash
# Builds ~/.claude/settings.json from role layers and merges MCP servers into ~/.claude.json.
#
#   claudeconfig.sh [--role home|work] [--dry-run]
#
# Merge order: roles/base.jsonc, then roles/<role>.jsonc (default home), then the
# optional gitignored overlay ~/.claude/roles/work.local.jsonc.
# Objects deep-merge. permissions allow/deny/ask arrays and hook lists are appended
# and de-duplicated; other arrays are replaced by the later layer.
# A top-level "mcpServers" object in any layer goes to ~/.claude.json, not settings.json.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROLE="home"
DRY_RUN=0

usage() {
  echo "Usage: claudeconfig.sh [--role home|work] [--dry-run]"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --role)
      [ $# -ge 2 ] || { echo "Error: --role needs a value" >&2; exit 2; }
      ROLE="$2"
      shift 2
      ;;
    --role=*)
      ROLE="${1#--role=}"
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "$ROLE" in
  home | work) ;;
  *)
    echo "Error: --role must be home or work, got: $ROLE" >&2
    exit 2
    ;;
esac

command -v jq >/dev/null 2>&1 || { echo "Error: jq is required" >&2; exit 1; }
command -v perl >/dev/null 2>&1 || { echo "Error: perl is required" >&2; exit 1; }

# Strip // and /* */ comments outside strings, and trailing commas.
strip_jsonc() {
  perl -0777 -pe '
    my $s = $_;
    my $out = "";
    my $i = 0;
    my $n = length $s;
    while ($i < $n) {
      my $c = substr($s, $i, 1);
      if ($c eq "\"") {
        my $j = $i + 1;
        while ($j < $n) {
          my $d = substr($s, $j, 1);
          if ($d eq "\\") { $j += 2; next; }
          $j++;
          last if $d eq "\"";
        }
        $out .= substr($s, $i, $j - $i);
        $i = $j;
      } elsif ($c eq "/" && substr($s, $i + 1, 1) eq "/") {
        my $j = index($s, "\n", $i);
        $i = $j < 0 ? $n : $j;
      } elsif ($c eq "/" && substr($s, $i + 1, 1) eq "*") {
        my $j = index($s, "*/", $i + 2);
        $i = $j < 0 ? $n : $j + 2;
      } else {
        $out .= $c;
        $i++;
      }
    }
    $out =~ s/,(\s*[}\]])/$1/g;
    $_ = $out;
  ' "$1"
}

read_jsonc() {
  local parsed
  if ! parsed="$(strip_jsonc "$1" | jq -c .)"; then
    echo "Error: $1 is not valid JSONC" >&2
    exit 1
  fi
  printf '%s' "$parsed"
}

# shellcheck disable=SC2016  # $b is a jq variable
MERGE_DEFS='
def is_append_path($p):
  ($p == ["permissions", "allow"]) or ($p == ["permissions", "deny"]) or ($p == ["permissions", "ask"])
  or (($p | length) == 2 and $p[0] == "hooks");
def stable_uniq: reduce .[] as $x ([]; if any(.[]; . == $x) then . else . + [$x] end);
def merge($b; $p):
  . as $a
  | if ($a | type) == "object" and ($b | type) == "object" then
      reduce (($b | keys_unsorted)[]) as $k ($a;
        .[$k] = (if ($a | has($k)) then ($a[$k] | merge($b[$k]; $p + [$k])) else $b[$k] end))
    elif ($a | type) == "array" and ($b | type) == "array" and is_append_path($p) then
      ($a + $b | stable_uniq)
    else $b end;
'

merge_layer() {
  jq -c --argjson b "$2" "$MERGE_DEFS"' . | merge($b; [])' <<<"$1"
}

BASE="$DIR/roles/base.jsonc"
ROLE_FILE="$DIR/roles/$ROLE.jsonc"
OVERLAY="$HOME/.claude/roles/work.local.jsonc"
MCP_FILE="$DIR/mcp-servers.jsonc"
SETTINGS="$HOME/.claude/settings.json"
CLAUDE_JSON="$HOME/.claude.json"

[ -f "$BASE" ] || { echo "Error: missing $BASE" >&2; exit 1; }

merged='{}'
mcp='{}'

apply_file() {
  local file="$1" json
  json="$(read_jsonc "$file")"
  mcp="$(jq -c --argjson b "$(jq -c '.mcpServers // {}' <<<"$json")" '. + $b' <<<"$mcp")"
  merged="$(merge_layer "$merged" "$(jq -c 'del(.mcpServers)' <<<"$json")")"
  echo "  + $file"
}

echo "Configuring Claude Code for role: $ROLE"
apply_file "$BASE"
if [ -f "$ROLE_FILE" ]; then
  apply_file "$ROLE_FILE"
elif [ "$ROLE" != "work" ]; then
  echo "Error: missing $ROLE_FILE" >&2
  exit 1
fi
if [ -f "$OVERLAY" ]; then
  apply_file "$OVERLAY"
fi
if [ -f "$MCP_FILE" ]; then
  mcp_layer="$(read_jsonc "$MCP_FILE")"
  mcp="$(jq -c --argjson b "$(jq -c '.mcpServers // .' <<<"$mcp_layer")" '. + $b' <<<"$mcp")"
  echo "  + $MCP_FILE"
fi

# Expand a leading ~/ to $HOME. MCP clients and some hook runners do not expand ~.
# shellcheck disable=SC2016  # $home is a jq variable
expand_home='walk(if type == "string" and startswith("~/") then $home + .[1:] else . end)'
merged="$(jq -c --arg home "$HOME" "$expand_home" <<<"$merged")"
mcp="$(jq -c --arg home "$HOME" "$expand_home" <<<"$mcp")"

jq -e 'type == "object"' <<<"$merged" >/dev/null

if [ "$DRY_RUN" -eq 1 ]; then
  echo "Dry run: merged settings.json"
  jq . <<<"$merged"
  echo "Dry run: mcpServers to merge"
  jq . <<<"$mcp"
  exit 0
fi

mkdir -p "$HOME/.claude"
stamp="$(date +%Y%m%d-%H%M%S)"

if [ -f "$SETTINGS" ]; then
  cp -p "$SETTINGS" "$SETTINGS.bak-$stamp"
  echo "  backed up $SETTINGS to $SETTINGS.bak-$stamp"
fi
tmp="$(mktemp "$HOME/.claude/.settings.json.XXXXXX")"
jq . <<<"$merged" >"$tmp"
mv "$tmp" "$SETTINGS"
echo "  wrote $SETTINGS"

if [ "$(jq 'length' <<<"$mcp")" -gt 0 ]; then
  if [ -f "$CLAUDE_JSON" ]; then
    cp -p "$CLAUDE_JSON" "$CLAUDE_JSON.bak-$stamp"
    echo "  backed up $CLAUDE_JSON to $CLAUDE_JSON.bak-$stamp"
    existing="$(cat "$CLAUDE_JSON")"
  else
    existing='{}'
  fi
  tmp="$(mktemp "$HOME/.claude.json.XXXXXX")"
  jq --argjson m "$mcp" '.mcpServers = ((.mcpServers // {}) + $m)' <<<"$existing" >"$tmp"
  if [ -f "$CLAUDE_JSON" ]; then
    if mode="$(stat -f '%Lp' "$CLAUDE_JSON" 2>/dev/null)" && [ "$(uname)" = "Darwin" ]; then
      :
    else
      mode="$(stat -c '%a' "$CLAUDE_JSON")"
    fi
    chmod "$mode" "$tmp"
  else
    chmod 600 "$tmp"
  fi
  mv "$tmp" "$CLAUDE_JSON"
  echo "  merged $(jq 'length' <<<"$mcp") MCP servers into $CLAUDE_JSON"
fi
