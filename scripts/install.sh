#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: bash scripts/install.sh {codex|claude|both} [--force]"
}
if [[ $# -lt 1 || $# -gt 2 ]]; then usage; exit 2; fi
platform="$1"
force="${2:-}"
if [[ -n "$force" && "$force" != "--force" ]]; then usage; exit 2; fi
case "$platform" in codex|claude|both) ;; *) usage; exit 2;; esac

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source_file="$root/skills/wage-evidence/SKILL.md"
[[ -s "$source_file" ]] || { echo "Bundled skill is missing." >&2; exit 1; }
name="wage-evidence"
targets=()

if [[ "$platform" == codex || "$platform" == both ]]; then
  primary="$HOME/.agents/skills/$name"
  legacy="${CODEX_HOME:-$HOME/.codex}/skills/$name"
  if [[ -f "$primary/SKILL.md" && -f "$legacy/SKILL.md" ]]; then
    echo "Two Codex copies found. Resolve duplicates manually before updating." >&2
    exit 1
  fi
  if [[ -f "$legacy/SKILL.md" ]]; then targets+=("$legacy"); else targets+=("$primary"); fi
fi
if [[ "$platform" == claude || "$platform" == both ]]; then
  targets+=("$HOME/.claude/skills/$name")
fi

# Do not silently install beside a pre-rebrand skill.
old_name="career-worth-assessment"
if [[ "$platform" == codex || "$platform" == both ]]; then
  for old in "$HOME/.agents/skills/$old_name" "${CODEX_HOME:-$HOME/.codex}/skills/$old_name"; do
    if [[ -e "$old/SKILL.md" ]]; then echo "Previous CareerWorth installation: $old. Back up and move the old directory outside active skills folders before installing WageEvidence." >&2; exit 1; fi
  done
fi
if [[ "$platform" == claude || "$platform" == both ]]; then
  old="$HOME/.claude/skills/$old_name"
  if [[ -e "$old/SKILL.md" ]]; then echo "Previous CareerWorth installation: $old. Back up and move the old directory outside active skills folders before installing WageEvidence." >&2; exit 1; fi
fi

# Preflight every destination before writing any.
for target in "${targets[@]}"; do
  if [[ -L "$target" || -L "$target/SKILL.md" ]]; then
    echo "Refusing a symlink destination: $target" >&2; exit 1
  fi
  if [[ -e "$target/SKILL.md" ]] && ! cmp -s "$source_file" "$target/SKILL.md" && [[ "$force" != --force ]]; then
    echo "Existing different version: $target/SKILL.md. Re-run with --force to back up and replace it." >&2
    exit 1
  fi
done

for target in "${targets[@]}"; do
  mkdir -p -- "$target"
  if [[ -f "$target/SKILL.md" ]]; then
    if cmp -s "$source_file" "$target/SKILL.md"; then
      echo "Already installed: $target/SKILL.md"
      continue
    fi
    backup="$(mktemp "$target/SKILL.md.backup.XXXXXX")"
    cp -p -- "$target/SKILL.md" "$backup"
    echo "Backup: $backup"
  fi
  cp -- "$source_file" "$target/SKILL.md"
  cmp -s "$source_file" "$target/SKILL.md"
  echo "Installed: $target/SKILL.md"
done
