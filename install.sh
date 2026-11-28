#!/usr/bin/env bash
# install.sh — Install or uninstall the CritBet plugin for Google Antigravity.

set -euo pipefail

REPO_URL="https://github.com/leonsuv/critbet.git"
CONFIG_ROOT="${HOME}/.gemini/config"
PLUGIN_DIR="${CONFIG_ROOT}/plugins/critbet"

DRY_RUN=false
UNINSTALL=false

usage() {
  cat <<'EOF'
Usage: install.sh [OPTIONS]

Install the CritBet plugin (19 skills, 5 Hydrogen agents) into:
  ~/.gemini/config/plugins/critbet

Automatically removes old plugin versions (including legacy neon-* agents)
and any legacy loose CritBet files under ~/.gemini/config/{agents,skills}.

Options:
  --dry-run    Print planned actions without modifying files
  --uninstall  Remove ~/.gemini/config/plugins/critbet and legacy CritBet files
  -h, --help   Show this help message and exit
EOF
}

run_cmd() {
  if [[ "${DRY_RUN}" == "true" ]]; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

cleanup_legacy_files() {
  local legacy_agents=(
    neon-critic.md
    neon-improver.md
    neon-architect.md
    neon-builder.md
    hydrogen-critic.md
    hydrogen-improver.md
    hydrogen-architect.md
    hydrogen-builder.md
    hydrogen-screen.md
  )
  for f in "${legacy_agents[@]}"; do
    local p="${CONFIG_ROOT}/agents/${f}"
    if [[ -e "${p}" || -L "${p}" ]]; then
      echo "Removing legacy loose agent ${p}..."
      run_cmd rm -f "${p}"
    fi
  done

  if [[ -d "${CONFIG_ROOT}/skills" ]]; then
    local p
    for p in "${CONFIG_ROOT}/skills/critbet" "${CONFIG_ROOT}/skills"/critbet-*; do
      if [[ -e "${p}" || -L "${p}" ]]; then
        echo "Removing legacy loose skill ${p}..."
        run_cmd rm -rf "${p}"
      fi
    done
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --uninstall)
      UNINSTALL=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "${UNINSTALL}" == "true" ]]; then
  if [[ -e "${PLUGIN_DIR}" || -L "${PLUGIN_DIR}" ]]; then
    echo "Removing ${PLUGIN_DIR}..."
    run_cmd rm -rf "${PLUGIN_DIR}"
    cleanup_legacy_files
    echo "Done. CritBet uninstalled."
  else
    cleanup_legacy_files
    echo "CritBet is not installed at ${PLUGIN_DIR}."
  fi
  exit 0
fi

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "${SCRIPT_DIR}" && -d "${PLUGIN_DIR}" ]]; then
  CANON_PLUGIN_DIR="$(cd -P "${PLUGIN_DIR}" && pwd)"
  if [[ "${SCRIPT_DIR}" == "${CANON_PLUGIN_DIR}" ]]; then
    echo "CritBet is already installed at ${PLUGIN_DIR}; nothing to do."
    exit 0
  fi
fi

PARENT_DIR="$(dirname "${PLUGIN_DIR}")"
run_cmd mkdir -p "${PARENT_DIR}"

CLEANUP_DIRS=()
cleanup() {
  for d in "${CLEANUP_DIRS[@]+"${CLEANUP_DIRS[@]}"}"; do
    rm -rf "${d}"
  done
}

if [[ "${DRY_RUN}" == "true" ]]; then
  STAGE_DIR="${PARENT_DIR}/.critbet-stage-DRYRUN"
else
  trap cleanup EXIT
  STAGE_DIR="$(mktemp -d "${PARENT_DIR}/.critbet-stage-XXXXXX")"
  CLEANUP_DIRS+=("${STAGE_DIR}")
fi

if [[ -n "${SCRIPT_DIR}" && -f "${SCRIPT_DIR}/plugin.json" && -d "${SCRIPT_DIR}/skills" && -d "${SCRIPT_DIR}/agents" ]]; then
  echo "Installing CritBet from local checkout (${SCRIPT_DIR}) -> ${PLUGIN_DIR}..."
  run_cmd cp "${SCRIPT_DIR}/plugin.json" "${STAGE_DIR}/plugin.json"
  run_cmd cp -R "${SCRIPT_DIR}/agents" "${STAGE_DIR}/agents"
  run_cmd cp -R "${SCRIPT_DIR}/skills" "${STAGE_DIR}/skills"
  run_cmd rm -rf "${PLUGIN_DIR}"
  run_cmd mv "${STAGE_DIR}" "${PLUGIN_DIR}"
else
  if ! command -v git >/dev/null 2>&1; then
    echo "Error: git is required for remote installation." >&2
    exit 1
  fi
  echo "Cloning CritBet into ${PLUGIN_DIR}..."
  if [[ "${DRY_RUN}" == "true" ]]; then
    TMP_DIR="${TMPDIR:-/tmp}/critbet-install-DRYRUN"
  else
    TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/critbet-install-XXXXXX")"
    CLEANUP_DIRS+=("${TMP_DIR}")
  fi
  run_cmd git clone --depth 1 "${REPO_URL}" "${TMP_DIR}/repo"
  run_cmd cp "${TMP_DIR}/repo/plugin.json" "${STAGE_DIR}/plugin.json"
  run_cmd cp -R "${TMP_DIR}/repo/agents" "${STAGE_DIR}/agents"
  run_cmd cp -R "${TMP_DIR}/repo/skills" "${STAGE_DIR}/skills"
  run_cmd rm -rf "${PLUGIN_DIR}"
  run_cmd mv "${STAGE_DIR}" "${PLUGIN_DIR}"
fi

cleanup_legacy_files
echo "Done. Select Gemini 4 Hydrogen in a new Antigravity conversation and run /critbet."
