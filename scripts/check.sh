#!/usr/bin/env bash
# Check the skills and the plugin files. CI runs this on every pull request.
# Needs shellcheck, yq (https://github.com/mikefarah/yq), jq and node.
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
    ! grep -qx -- '---' <<<"$(tail -n +2 "$file")" ||
    ! header=$(yq --front-matter=extract '.' "$file"); then
    fail "$file has no valid header"
    continue
  fi
  [ "$(yq '.name' <<<"$header")" = "$name" ] || fail "$file: name must be $name"
  [ -n "$(yq '.description // ""' <<<"$header")" ] || fail "$file: description is missing"
  grep -qF "($file)" README.md || fail "$name is not in the README's skill list"
done
[ "$count" -gt 0 ] || fail "no skills found"

echo "Plugin files"
for file in package.json .claude-plugin/plugin.json .claude-plugin/marketplace.json .antigravity-plugin/plugin.json; do
  jq -e '.name' "$file" >/dev/null || fail "$file is not valid JSON with a name"
done
for file in .claude-plugin/plugin.json .antigravity-plugin/plugin.json; do
  [ "$(jq -r '.name' "$file")" = "$(jq -r '.plugins[0].name' .claude-plugin/marketplace.json)" ] ||
    fail "$file: name must match .claude-plugin/marketplace.json"
done
opencode_plugin=./.opencode/plugins/eschwabe-skills.js
[ "$(jq -r '.main' package.json)" = "$opencode_plugin" ] || fail "package.json: main must be $opencode_plugin"
grep -qF "from \"$opencode_plugin\"" index.js || fail "index.js must export $opencode_plugin"
[ "$(jq -r '.pi.skills[0]' package.json)" = ./skills ] || fail "package.json: pi.skills must be ./skills"

# The OpenCode plugin reads the headers without a YAML parser, so compare it with yq.
expected=$(for dir in skills/*/; do
  yq --front-matter=extract -o=json '.' "${dir}SKILL.md"
done | jq -cS '{name, description, autoinvoke: (.["disable-model-invocation"] != true)}' | sort)
actual=$(node --input-type=module -e '
  const { readSkills } = await import(process.cwd() + "/" + process.argv[1])
  for (const skill of readSkills()) console.log(JSON.stringify(skill))
' "$opencode_plugin" | jq -cS '{name, description, autoinvoke}' | sort) || fail "$opencode_plugin could not read the skills"
[ "$actual" = "$expected" ] || fail "$opencode_plugin does not read the same skill headers as yq"

[ "$failed" -eq 0 ] && echo "All checks passed for $count skills"
exit "$failed"
