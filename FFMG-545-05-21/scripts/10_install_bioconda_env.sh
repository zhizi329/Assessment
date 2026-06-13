#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_DIR}/envs/biom567-core.yml"
TOOLS_DIR="${PROJECT_DIR}/tools"
MAMBA_ROOT_PREFIX="${HOME}/.micromamba-biom567"
ENV_PREFIX="${MAMBA_ROOT_PREFIX}/envs/biom567-core"
LOG_DIR="${PROJECT_DIR}/logs"
MAMBA_EXE="${TOOLS_DIR}/micromamba/bin/micromamba"

mkdir -p "${TOOLS_DIR}" "${MAMBA_ROOT_PREFIX}" "${LOG_DIR}" "${PROJECT_DIR}/envs"
export MAMBA_ROOT_PREFIX

log() {
  printf '[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "${LOG_DIR}/10_install_bioconda_env.log"
}

if [[ ! -x "${MAMBA_EXE}" ]]; then
  log "Downloading micromamba"
  mkdir -p "${TOOLS_DIR}/micromamba"
  curl --location --fail --silent --show-error --retry 5 --connect-timeout 30 \
    "https://micro.mamba.pm/api/micromamba/linux-64/latest" \
    --output "${TOOLS_DIR}/micromamba_latest.tar.bz2"
  tar -xjf "${TOOLS_DIR}/micromamba_latest.tar.bz2" -C "${TOOLS_DIR}/micromamba" bin/micromamba
fi

log "micromamba version: $("${MAMBA_EXE}" --version)"
log "Creating/updating environment at ${ENV_PREFIX}"

if [[ -d "${ENV_PREFIX}" ]]; then
  "${MAMBA_EXE}" env update -y -p "${ENV_PREFIX}" -f "${ENV_FILE}"
else
  "${MAMBA_EXE}" create -y -p "${ENV_PREFIX}" -f "${ENV_FILE}"
fi

log "Capturing installed package list"
"${MAMBA_EXE}" list -p "${ENV_PREFIX}" > "${PROJECT_DIR}/envs/biom567-core.conda-list.tsv"
"${MAMBA_EXE}" env export -p "${ENV_PREFIX}" > "${PROJECT_DIR}/envs/biom567-core.export.yml"

log "Environment ready"
log "Run commands with: ${MAMBA_EXE} run -p ${ENV_PREFIX} <command>"
