#!/usr/bin/env bash
# Commit staged changes and create an annotated semver tag. Nothing is pushed: scripts/push.sh
# records the metrics and pushes everything that piled up.
# Usage: ./scripts/release.sh <X.Y.Z> "<summary>"
# Requires: a "## [X.Y.Z]" CHANGELOG.md section.
# RELEASE_TRAILER (optional) is appended to the commit message, e.g. a Co-Authored-By line.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$(dirname "$SCRIPT_DIR")"

die() {
  echo "release: $*" >&2
  exit 1
}

# release.sh and push.sh share this lock: a release made while a push is benchmarking would go out unmeasured
exec 9>"$(git rev-parse --git-dir)/release.lock"
flock -n 9 || die "another release or push is running"

version="${1:-}"
summary="${2:-}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "version must be X.Y.Z, got '$version'"
[ -n "$summary" ] || die "summary is required"

tag="v$version"
git rev-parse -q --verify "refs/tags/$tag" >/dev/null && die "tag $tag already exists"
[ "$(git symbolic-ref --short HEAD)" = "main" ] || die "releases are made on main"

# An earlier run committed but failed to tag
if [[ "$(git log -1 --format=%s)" == "$tag: "* ]] && git diff --cached --quiet; then
  git tag -a "$tag" -m "$(git log -1 --format=%s)"
  echo "tagged the existing $tag commit"
  exit 0
fi

latest="$(git tag --list 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | head -1)"
if [ -n "$latest" ]; then
  highest="$(printf '%s\n%s\n' "${latest#v}" "$version" | sort -V | tail -1)"
  [ "$highest" = "$version" ] || die "$tag is not newer than $latest"
fi

grep -q "^## \[$version\]" CHANGELOG.md || die "CHANGELOG.md has no '## [$version]' section"
git diff --cached --quiet -- CHANGELOG.md && git diff --quiet HEAD -- CHANGELOG.md &&
  die "CHANGELOG.md is not part of this release"

# A file that was formatted at the last tag, or is new since, must be formatted now. Older files are left alone.
# Mason's stylua can parse LuaJIT's goto; a plain cargo build can't
stylua=(stylua)
mason_stylua="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin/stylua"
[ -x "$mason_stylua" ] && stylua=("$mason_stylua" --syntax LuaJit)
unformatted=()
if [ -n "$latest" ] && command -v "${stylua[0]}" >/dev/null; then
  while IFS= read -r file; do
    if git cat-file -e "$latest:$file" 2>/dev/null &&
      ! git show "$latest:$file" | "${stylua[@]}" --check - >/dev/null 2>&1; then
      continue
    fi
    git show ":$file" | "${stylua[@]}" --check - >/dev/null 2>&1 || unformatted+=("$file")
  done < <(git diff --cached --name-only --diff-filter=d "$latest" -- 'lua/core/*.lua' 'lua/lib/*.lua' 'lua/modules/*.lua' 'tests/*.lua')
fi
[ ${#unformatted[@]} -eq 0 ] || die "run ${stylua[*]} on: ${unformatted[*]}"

# The own Lua files of this release must not use undefined globals or fail to parse
if [ -n "$latest" ] && command -v luacheck >/dev/null; then
  mapfile -t changed < <(git diff --cached --name-only --diff-filter=d "$latest" -- 'lua/core/*.lua' 'lua/lib/*.lua' 'lua/modules/*.lua' 'lua/utils/*.lua' 'lua/configs/*.lua' 'lua/plugins/*.lua')
  if [ ${#changed[@]} -gt 0 ]; then
    luacheck --only 0 111 112 113 --no-color -q "${changed[@]}" >&2 || die "fix the undefined globals above"
  fi
fi

git add CHANGELOG.md
git diff --cached --quiet && die "nothing staged to commit"

commit_args=(-m "$tag: $summary")
[ -n "${RELEASE_TRAILER:-}" ] && commit_args+=(-m "$RELEASE_TRAILER")
git commit "${commit_args[@]}"
git tag -a "$tag" -m "$tag: $summary"
echo "released $tag locally; scripts/push.sh records metrics and pushes it"
