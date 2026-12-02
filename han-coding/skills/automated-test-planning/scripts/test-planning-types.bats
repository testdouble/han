#!/usr/bin/env bats
#
# Tests for automated-test-planning's shipped test planning types: the
# agreements that hold the `## Test Planning Types` table in SKILL.md, the
# argument-hint and description, the type files under references/types/, the
# roster table and numbered prompts in Step 2, and the template's type slot
# together. Each agreement spans files and holds only by convention, so it is
# checked here.

setup() {
  SKILL_DIR="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  SKILL="$SKILL_DIR/SKILL.md"
  TYPES_DIR="$SKILL_DIR/references/types"
  TEMPLATE="$SKILL_DIR/references/template.md"
}

# Print the body of the `## Test Planning Types` section of SKILL.md, up to the next `## ` heading.
types_section() {
  awk '/^## Test Planning Types$/{on=1; next} on && /^## /{exit} on' "$SKILL"
}

# Print each shipped token from the `## Test Planning Types` table, one per line, in row order.
table_tokens() {
  types_section | awk -F'|' '/^\| `[a-z0-9-]+`/{gsub(/[ `]/, "", $2); print $2}'
}

# Print the value of a frontmatter key from SKILL.md, joined onto one line (handles folded blocks).
frontmatter_value() { # key
  awk '/^---$/{n++; next} n==1' "$SKILL" |
    awk -v k="$1" '$0 ~ "^"k":"{on=1; sub("^"k":[ ]*>?[ ]*", ""); print; next} on && /^  /{print; next} {on=0}' |
    tr '\n' ' '
}

# Print the body of Step 2 of SKILL.md, up to the next `## ` heading.
step2_section() {
  awk '/^## Step 2: /{on=1; next} on && /^## /{exit} on' "$SKILL"
}

# Print every agent named on a type file's `- Always:` and `- When relevant:` lines, one per line.
roster_agents() { # type-file
  awk '/^## Roster$/{on=1; next} on && /^## /{exit} on' "$1" |
    sed -n -e 's/^- Always: //p' -e 's/^- When relevant: //p' |
    tr ',' '\n' | sed -e 's/^ *//' -e 's/ *$//' | grep -v '^none$' | grep -v '^$'
}

# Print the body of one `##` section of a type file, skipping blank lines.
section_body() { # type-file heading
  awk -v h="## $2" '$0==h{on=1; next} on && /^## /{exit} on && NF' "$1"
}

@test "every shipped type file has a table row and a token in the argument-hint and description, and every row names an existing file" {
  hint="$(frontmatter_value argument-hint)"
  description="$(frontmatter_value description)"
  for f in "$TYPES_DIR"/*.md; do
    token="$(basename "$f" .md)"
    run grep -E "^\| \`$token\` +\| \[references/types/$token\.md\]\(\./references/types/$token\.md\)" <(types_section)
    [ "$status" -eq 0 ] || { echo "no ## Test Planning Types row for $token"; return 1; }
    [[ "$hint" == *"$token"* ]] || { echo "argument-hint lacks $token"; return 1; }
    [[ "$description" == *"\`$token\`"* ]] || { echo "description lacks \`$token\`"; return 1; }
  done
  while read -r token; do
    [ -f "$TYPES_DIR/$token.md" ] || { echo "table row $token names no file"; return 1; }
  done < <(table_tokens)
}

@test "the table's last row is standard, the type a request with no signal gets" {
  [ "$(table_tokens | tail -n 1)" = "standard" ]
}

@test "every shipped type file has its title and the six sections in order, outside any fenced block" {
  expected=$'## Purpose\n## Detection signals\n## Roster\n## Instructions\n## Rules\n## Report section'
  for f in "$TYPES_DIR"/*.md; do
    token="$(basename "$f" .md)"
    [ "$(head -n 1 "$f")" = "# Test planning type: $token" ] || { echo "$f: bad title"; return 1; }
    actual="$(awk '/^```/{fence=!fence; next} !fence && /^## /' "$f")"
    [ "$actual" = "$expected" ] || { echo "$f: sections are"; echo "$actual"; return 1; }
  done
}

@test "every shipped type file has detection signals and an Always line naming at least one agent" {
  for f in "$TYPES_DIR"/*.md; do
    run grep -cE '^- ' <(section_body "$f" "Detection signals")
    [ "$output" -ge 1 ] || { echo "$f: no detection signal bullets"; return 1; }
    run grep -E '^- Always: han-core:[a-z-]+' <(section_body "$f" "Roster")
    [ "$status" -eq 0 ] || { echo "$f: no - Always: agent"; return 1; }
    run grep -E '^- When relevant: ' <(section_body "$f" "Roster")
    [ "$status" -eq 0 ] || { echo "$f: no - When relevant: line"; return 1; }
  done
}

@test "every agent in a shipped roster has a Step 2 roster-table row and a numbered prompt" {
  for f in "$TYPES_DIR"/*.md; do
    while read -r agent; do
      run grep -E "^\| \`$agent\` +\|" <(step2_section)
      [ "$status" -eq 0 ] || { echo "$f: $agent has no roster-table row"; return 1; }
      run grep -E "^[0-9]+\. \`$agent\` — prompt:" <(step2_section)
      [ "$status" -eq 0 ] || { echo "$f: $agent has no numbered prompt"; return 1; }
    done < <(roster_agents "$f")
  done
}

@test "the template carries the type header line and the type-section slot" {
  run grep -F '**Test planning type:** {token}: {Purpose}' "$TEMPLATE"
  [ "$status" -eq 0 ] || { echo "template lacks the type header line"; return 1; }
  run grep -F '<!-- type section:' "$TEMPLATE"
  [ "$status" -eq 0 ] || { echo "template lacks the type-section slot"; return 1; }
}

@test "SKILL.md no longer declares a size argument" {
  run grep -E '^arguments: size' "$SKILL"
  [ "$status" -ne 0 ]
  # shellcheck disable=SC2016 # `$size` is the literal retired binding name, not an expansion
  run grep -F '$size' "$SKILL"
  [ "$status" -ne 0 ]
}
