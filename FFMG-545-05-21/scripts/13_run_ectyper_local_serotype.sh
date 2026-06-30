#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
REPO_DIR="$(cd "${PROJECT_DIR}/.." && pwd)"
PROJECT_NAME="$(basename "${PROJECT_DIR}")"

ASSEMBLY="${PROJECT_DIR}/data/assembly/FFMG_545-05-21.1.fna"
REF_DIR="${PROJECT_DIR}/data/reference_species"
OUT_DIR="${PROJECT_DIR}/results/typing/ectyper_local/rerun"
PANEL_DIR="${PROJECT_DIR}/results/typing/ectyper_local"
PANEL="${PANEL_DIR}/local_species_panel.msh"
PANEL_TXT="${PANEL}.txt"

require_tool() {
  if ! command -v "$1" >/dev/null 2>&1; then
    printf 'ERROR: %s is not on PATH. Activate envs/biom567-ectyper.yml first.\n' "$1" >&2
    exit 1
  fi
}

download_file() {
  local url="$1"
  local output="$2"

  mkdir -p "$(dirname "${output}")"
  if command -v curl >/dev/null 2>&1; then
    curl -L --fail --retry 3 --output "${output}" "${url}"
  elif command -v wget >/dev/null 2>&1; then
    wget -O "${output}" "${url}"
  else
    printf 'ERROR: missing %s and neither curl nor wget is available to download it.\n' "${output}" >&2
    exit 1
  fi
}

require_tool ectyper
require_tool mash

if [[ ! -s "${ASSEMBLY}" ]]; then
  printf 'ERROR: missing assembly FASTA: %s\n' "${ASSEMBLY}" >&2
  printf 'Run scripts/01_download_data.sh first or place the public assembly at that path.\n' >&2
  exit 1
fi

mkdir -p "${OUT_DIR}" "${PANEL_DIR}"

refs=(
  "GCF_000005845.2_ASM584v2_E_coli_K12_MG1655_genomic.fna.gz|s__Escherichia coli|https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/005/845/GCF_000005845.2_ASM584v2/GCF_000005845.2_ASM584v2_genomic.fna.gz"
  "GCF_000006925.2_ASM692v2_Shigella_flexneri_2a_301_genomic.fna.gz|s__Shigella flexneri|https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/006/925/GCF_000006925.2_ASM692v2/GCF_000006925.2_ASM692v2_genomic.fna.gz"
  "GCF_000026225.1_ASM2622v1_Escherichia_fergusonii_ATCC35469_genomic.fna.gz|s__Escherichia fergusonii|https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/026/225/GCF_000026225.1_ASM2622v1/GCF_000026225.1_ASM2622v1_genomic.fna.gz"
  "GCF_000006945.2_ASM694v2_Salmonella_enterica_LT2_genomic.fna.gz|s__Salmonella enterica|https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/006/945/GCF_000006945.2_ASM694v2/GCF_000006945.2_ASM694v2_genomic.fna.gz"
  "GCF_000016305.1_ASM1630v1_Klebsiella_pneumoniae_MGH78578_genomic.fna.gz|s__Klebsiella pneumoniae|https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/016/305/GCF_000016305.1_ASM1630v1/GCF_000016305.1_ASM1630v1_genomic.fna.gz"
)

ref_paths=()
for entry in "${refs[@]}"; do
  filename="${entry%%|*}"
  rest="${entry#*|}"
  species="${rest%%|*}"
  url="${entry##*|}"
  ref_path="${REF_DIR}/${filename}"
  if [[ ! -s "${ref_path}" ]]; then
    printf 'Downloading small species-panel reference: %s\n' "${species}" >&2
    download_file "${url}" "${ref_path}"
  fi
  ref_paths+=("${PROJECT_NAME}/data/reference_species/${filename}")
done

cd "${REPO_DIR}"

if [[ ! -s "${PANEL}" || ! -s "${PANEL_TXT}" ]]; then
  mash sketch -s 1000 -k 21 -o "${PANEL%.msh}" "${ref_paths[@]}"
  : > "${PANEL_TXT}"
  for entry in "${refs[@]}"; do
    filename="${entry%%|*}"
    rest="${entry#*|}"
    species="${rest%%|*}"
    printf '%s\trefseq\tlocal\t%s\n' "${PROJECT_NAME}/data/reference_species/${filename}" "${species}" >> "${PANEL_TXT}"
  done
fi

ectyper \
  -i "${ASSEMBLY}" \
  -o "${OUT_DIR}" \
  -r "${PANEL}" \
  --debug

printf 'ECTyper output: %s\n' "${OUT_DIR}/output.tsv"
