#!/usr/bin/env bash
# Breaks the code on purpose to show what each tool catches, then puts it back.
#
#   demos/run.sh            every demo
#   demos/run.sh nullaway   one demo, named after its patch
#
# Exits 1 if a demo isn't caught, or is caught for another reason.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

# demo | task that catches it | what its output must contain
demos='formatting|stlFmtCheck|BookRepository.java
error-prone|stlLint|[DeadException]
nullaway|stlLint|[NullAway]
null-marking|stlLint|[RequireExplicitNullMarking]
spotbugs|stlBugs|[SpotBugs:RV_RETURN_VALUE_IGNORED_BAD_PRACTICE]
coverage|stlCov|[JaCoCo:INSTRUCTION]'

applied=""
restore() {
  [[ -z "$applied" ]] || git apply -R "$applied"
  applied=""
}
trap restore EXIT
trap 'exit 130' INT TERM

failed=0 ran=0
while IFS='|' read -r name task expected; do
  [[ $# -eq 0 || "$1" == "$name" ]] || continue
  ran=1
  patch="demos/$name.patch"
  echo "== $name: ./gradlew $task"
  git apply "$patch" || exit 2
  applied=$patch
  if output="$(./gradlew "$task" --console=plain 2>&1 </dev/null)"; then
    echo "NOT CAUGHT: $task passed"
    failed=1
  elif grep -qF -- "$expected" <<<"$output"; then
    grep -F -m 1 -- "$expected" <<<"$output"
    echo "caught"
  else
    echo "NOT CAUGHT: $task failed without $expected"
    tail -30 <<<"$output"
    failed=1
  fi
  restore
done <<<"$demos"

((ran)) || { echo "No demo named '$1'." >&2; exit 2; }
exit "$failed"
