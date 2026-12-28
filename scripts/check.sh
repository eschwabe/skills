#!/usr/bin/env bash
# Check the skills and the install script. CI runs this on every pull request.
# Needs shellcheck and yq (https://github.com/mikefarah/yq).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

failed=0
fail() {
  echo "FAIL: $*" >&2
  failed=1
}

echo "Shell scripts"
git ls-files -z '*.sh' | xargs -0 shellcheck || fail "shellcheck found problems"

echo "Skill headers"
count=0
for dir in skills/*/; do
  name=$(basename "$dir")
  file="${dir}SKILL.md"
  count=$((count + 1))
  if [ ! -f "$file" ]; then
    fail "$dir has no SKILL.md"
    continue
  fi
  if [ "$(head -n 1 "$file")" != "---" ] ||
    ! tail -n +2 "$file" | grep -qx -- '---' ||
    ! header=$(yq --front-matter=extract '.' "$file"); then
    fail "$file has no valid header"
    continue
  fi
  [ "$(yq '.name' <<<"$header")" = "$name" ] || fail "$file: name must be $name"
  [ -n "$(yq '.description // ""' <<<"$header")" ] || fail "$file: description is missing"
  grep -qF "($file)" README.md || fail "$name is not in the README's skill list"
done
[ "$count" -gt 0 ] || fail "no skills found"

echo "Install script"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
HOME="$tmp" ./install.sh >/dev/null || fail "install.sh failed in an empty home folder"
for target in "$tmp/.claude/skills" "$tmp/.agents/skills"; do
  for dir in skills/*/; do
    name=$(basename "$dir")
    [ "$target/$name/SKILL.md" -ef "${dir}SKILL.md" ] || fail "install.sh did not link $name into $target"
  done
done
if ! output=$(HOME="$tmp" ./install.sh 2>&1) || [ -n "$output" ]; then
  fail "install.sh did not leave its own links alone on a second run"
fi

# A skill that is already there must be left alone and reported.
mkdir -p "$tmp/other/$name"
echo mine >"$tmp/other/$name/SKILL.md"
if ./install.sh "$tmp/other" >/dev/null 2>&1; then
  fail "install.sh did not report the skill it skipped"
fi
[ "$(cat "$tmp/other/$name/SKILL.md")" = mine ] || fail "install.sh replaced an existing skill"

[ "$failed" -eq 0 ] && echo "All checks passed for $count skills"
exit "$failed"
