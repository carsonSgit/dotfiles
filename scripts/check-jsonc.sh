#!/usr/bin/env bash
# Confirm JSONC files parse. Comments and trailing commas are stripped first.
set -euo pipefail

if [[ $# -eq 0 ]]; then
  echo "Usage: check-jsonc.sh <file.jsonc>..." >&2
  exit 2
fi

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

command -v jq >/dev/null 2>&1 || { echo "jq is required" >&2; exit 1; }
command -v perl >/dev/null 2>&1 || { echo "perl is required" >&2; exit 1; }

fail=0
for file in "$@"; do
  if strip_jsonc "${file}" | jq -e . >/dev/null; then
    printf 'ok %s\n' "${file}"
  else
    printf 'invalid JSONC: %s\n' "${file}" >&2
    fail=1
  fi
done
exit "${fail}"
