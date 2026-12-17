#!/usr/bin/env bash
# Usage: ./note.sh "text"   writes an untitled note
#        ./note.sh          opens $EDITOR, where you can also set a title
set -euo pipefail
cd "$(dirname "$0")"

base="content/note/$(date +%Y-%m-%d-%H%M)"
file="$base.md"
n=2
while [ -e "$file" ]; do
  file="$base-$n.md"
  n=$((n + 1))
done

template=$(printf '+++\ndate = "%s"\ntitle = ""\n+++\n' "$(date +%Y-%m-%dT%H:%M:%S%:z)")
mkdir -p content/note

if [ $# -gt 0 ]; then
  printf '%s\n\n%s\n' "$template" "$*" > "$file"
else
  printf '%s\n\n' "$template" > "$file"
  ${EDITOR:-vi} "$file"
  if [ "$(cat "$file")" = "$template" ]; then
    rm "$file"
    echo "Nothing written, note discarded."
    exit 0
  fi
fi

echo "Wrote $file"
echo "Publish: git add $file && git commit -m 'Add note' && ./deploy.sh"
