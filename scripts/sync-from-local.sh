#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skill_name="ios-app-engineering-governance"
codex_home="${CODEX_HOME:-${HOME}/.codex}"
source_dir="${codex_home}/skills/${skill_name}"
target_dir="${repo_root}/${skill_name}"

if [[ ! -f "${source_dir}/SKILL.md" ]]; then
  echo "Missing local skill: ${source_dir}/SKILL.md" >&2
  exit 1
fi

rsync -av --delete \
  --exclude '.DS_Store' \
  "${source_dir}/" \
  "${target_dir}/"

echo "Synced ${skill_name} from ${source_dir}"
