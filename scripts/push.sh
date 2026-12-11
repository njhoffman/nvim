#!/usr/bin/env bash
# Record this push in benchmarks/history.tsv and docs/PERFORMANCE.md (plugins, files, lines, sizes,
# memory and benchmark times), commit that and push. Takes 2-3 minutes, or seconds when the machine
# is too busy to measure times. No tests run here: run them with each change. scripts/hooks/pre-push
# refuses a plain `git push` of main whose tip did not come from here (`--no-verify` skips that).
# Usage: ./scripts/push.sh
# RELEASE_TRAILER (optional) is appended to the metrics commit, e.g. a Co-Authored-By line.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$(dirname "$SCRIPT_DIR")"

die() {
  echo "push: $*" >&2
  exit 1
}

# release.sh and push.sh share this lock: a release made while a push is benchmarking would go out unmeasured
exec 9>"$(git rev-parse --git-dir)/release.lock"
flock -n 9 || die "another release or push is running"

# A fresh clone has no hook until this runs
git config core.hooksPath scripts/hooks

branch="$(git symbolic-ref --short HEAD)"
[ "$branch" = "main" ] || die "on '$branch': only main is recorded; push other branches with git push"

git fetch --quiet origin main
[ "$(git rev-list --count HEAD..origin/main)" -eq 0 ] || die "origin/main has commits you don't: pull first"
if [ "$(git rev-list --count origin/main..HEAD)" -eq 0 ]; then
  echo "push: nothing to push"
  exit 0
fi

# A metrics commit at the tip is already recorded; only the push failed last time
if git log -1 --format=%B | grep -q '^Metrics: recorded$'; then
  git push origin HEAD --follow-tags
  exit 0
fi

[ -z "$(git status --porcelain --untracked-files=no)" ] ||
  die "tracked files have uncommitted changes; the metrics must measure what gets pushed"

version="$(git describe --tags --abbrev=0 --match 'v[0-9]*' HEAD)" || die "no version tag: release first"
version="${version#v}"

recorded=(benchmarks/history.tsv docs/PERFORMANCE.md)
head_before="$(git rev-parse HEAD)"
# Both files were clean above, so a run that stops early can put them back
trap 'git checkout --quiet -- "${recorded[@]}"' EXIT
trap 'exit 130' INT TERM

benchmarks/run --release "$version" >/dev/null 9>&- || die "recording failed; nothing pushed"
[ "$(git rev-parse HEAD)" = "$head_before" ] || die "HEAD moved during the benchmark; nothing pushed, run it again"

commit_args=(-m "v$version: metrics" -m "Metrics: recorded")
[ -n "${RELEASE_TRAILER:-}" ] && commit_args+=(-m "$RELEASE_TRAILER")
# --only: changes staged during the benchmark stay out
git commit --quiet --allow-empty "${commit_args[@]}" --only -- "${recorded[@]}"
trap - EXIT
git push origin HEAD --follow-tags
echo "pushed v$version"
