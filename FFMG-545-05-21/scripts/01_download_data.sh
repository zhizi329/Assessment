#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
RAW_DIR="${PROJECT_DIR}/data/raw"
ASSEMBLY_DIR="${PROJECT_DIR}/data/assembly"
LOG_DIR="${PROJECT_DIR}/logs"

mkdir -p "${RAW_DIR}" "${ASSEMBLY_DIR}" "${LOG_DIR}"

RUN_ACCESSION="ERR12409481"
ANALYSIS_ACCESSION="ERZ22166474"

R1_URL="https://ftp.sra.ebi.ac.uk/vol1/fastq/ERR124/081/ERR12409481/ERR12409481_1.fastq.gz"
R2_URL="https://ftp.sra.ebi.ac.uk/vol1/fastq/ERR124/081/ERR12409481/ERR12409481_2.fastq.gz"
ASSEMBLY_URL="https://ftp.sra.ebi.ac.uk/vol1/analysis/ERZ221/ERZ22166474/FFMG_545-05-21.1.fna.gz"

log() {
  printf '[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "${LOG_DIR}/01_download_data.log"
}

gzip_ok() {
  local file="$1"
  [[ -s "${file}" ]] && gzip -t "${file}" >/dev/null 2>&1
}

download_gz() {
  local url="$1"
  local dest="$2"

  if gzip_ok "${dest}"; then
    log "Already present and gzip-valid: ${dest}"
    return 0
  fi

  log "Downloading ${url}"
  curl --location --fail --silent --show-error --retry 5 --connect-timeout 30 --continue-at - \
    --output "${dest}" "${url}"

  if ! gzip_ok "${dest}"; then
    log "ERROR: gzip integrity check failed after download: ${dest}"
    exit 1
  fi
  log "Downloaded and gzip-valid: ${dest}"
}

download_gz "${R1_URL}" "${RAW_DIR}/${RUN_ACCESSION}_1.fastq.gz"
download_gz "${R2_URL}" "${RAW_DIR}/${RUN_ACCESSION}_2.fastq.gz"
download_gz "${ASSEMBLY_URL}" "${ASSEMBLY_DIR}/FFMG_545-05-21.1.fna.gz"

{
  printf 'file\tsha256\n'
  for file in \
    "${RAW_DIR}/${RUN_ACCESSION}_1.fastq.gz" \
    "${RAW_DIR}/${RUN_ACCESSION}_2.fastq.gz" \
    "${ASSEMBLY_DIR}/FFMG_545-05-21.1.fna.gz"; do
    hash="$(sha256sum "${file}" | awk '{print $1}')"
    printf '%s\t%s\n' "${file}" "${hash}"
  done
} > "${PROJECT_DIR}/data/download_sha256.tsv"

{
  printf 'accession\turl\tlocal_path\n'
  printf '%s_R1\t%s\t%s\n' "${RUN_ACCESSION}" "${R1_URL}" "${RAW_DIR}/${RUN_ACCESSION}_1.fastq.gz"
  printf '%s_R2\t%s\t%s\n' "${RUN_ACCESSION}" "${R2_URL}" "${RAW_DIR}/${RUN_ACCESSION}_2.fastq.gz"
  printf '%s\t%s\t%s\n' "${ANALYSIS_ACCESSION}" "${ASSEMBLY_URL}" "${ASSEMBLY_DIR}/FFMG_545-05-21.1.fna.gz"
} > "${PROJECT_DIR}/data/download_manifest.tsv"

log "Download manifest saved under ${PROJECT_DIR}/data"
