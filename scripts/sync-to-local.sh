#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skill_name="ios-app-engineering-governance"
source_dir="${repo_root}/${skill_name}"
target_dir="${HOME}/.codex/skills/${skill_name}"

if [[ ! -f "${source_dir}/SKILL.md" ]]; then
  echo "Missing skill source: ${source_dir}/SKILL.md" >&2
  exit 1
fi

mkdir -p "$(dirname "${target_dir}")"
rsync -av --delete \
  --exclude '.DS_Store' \
  "${source_dir}/" \
  "${target_dir}/"

echo "Synced ${skill_name} to ${target_dir}"
