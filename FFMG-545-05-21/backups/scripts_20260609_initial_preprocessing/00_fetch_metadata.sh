#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUT_DIR="${PROJECT_DIR}/data/metadata"
LOG_DIR="${PROJECT_DIR}/logs"

mkdir -p "${OUT_DIR}" "${LOG_DIR}"

RUN_ACCESSION="ERR12409481"
ANALYSIS_ACCESSION="ERZ22166474"
STUDY_ACCESSION="PRJEB71714"
STRAIN="FFMG-545-05-21"
DATE_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

log() {
  printf '[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "${LOG_DIR}/00_fetch_metadata.log"
}

fetch_tsv() {
  local url="$1"
  local dest="$2"
  log "Fetching ${dest}"
  curl --location --fail --silent --show-error --retry 5 --connect-timeout 30 "${url}" --output "${dest}"
}

RUN_FIELDS="run_accession,experiment_accession,sample_accession,secondary_sample_accession,sample_alias,sample_title,strain,study_accession,secondary_study_accession,scientific_name,instrument_platform,instrument_model,library_layout,library_strategy,library_source,library_selection,read_count,base_count,fastq_ftp,submitted_ftp,collection_date,country,host,isolation_source,first_public"
RUN_QUERY="run_accession%3D%22${RUN_ACCESSION}%22"
RUN_URL="https://www.ebi.ac.uk/ena/portal/api/search?result=read_run&query=${RUN_QUERY}&fields=${RUN_FIELDS}&format=tsv"

ANALYSIS_FIELDS="analysis_accession,analysis_alias,analysis_title,analysis_type,assembly_type,assembly_software,pipeline_name,pipeline_version,run_accession,sample_accession,secondary_sample_accession,sample_alias,sample_title,strain,study_accession,scientific_name,first_public,analysis_description,submitted_ftp"
ANALYSIS_QUERY="analysis_accession%3D%22${ANALYSIS_ACCESSION}%22"
ANALYSIS_URL="https://www.ebi.ac.uk/ena/portal/api/search?result=analysis&query=${ANALYSIS_QUERY}&fields=${ANALYSIS_FIELDS}&format=tsv"

STUDY_FIELDS="study_accession,secondary_study_accession,study_title,center_name,first_public,study_alias,description"
STUDY_QUERY="study_accession%3D%22${STUDY_ACCESSION}%22%20AND%20run_accession%3D%22${RUN_ACCESSION}%22"
STUDY_URL="https://www.ebi.ac.uk/ena/portal/api/search?result=read_study&query=${STUDY_QUERY}&fields=${STUDY_FIELDS}&format=tsv"

fetch_tsv "${RUN_URL}" "${OUT_DIR}/ena_read_run_${RUN_ACCESSION}.tsv"
fetch_tsv "${ANALYSIS_URL}" "${OUT_DIR}/ena_analysis_${ANALYSIS_ACCESSION}.tsv"
fetch_tsv "${STUDY_URL}" "${OUT_DIR}/ena_study_${STUDY_ACCESSION}_${RUN_ACCESSION}.tsv"

{
  printf 'retrieved_utc\t%s\n' "${DATE_UTC}"
  printf 'strain\t%s\n' "${STRAIN}"
  printf 'study_accession\t%s\n' "${STUDY_ACCESSION}"
  printf 'run_accession\t%s\n' "${RUN_ACCESSION}"
  printf 'analysis_accession\t%s\n' "${ANALYSIS_ACCESSION}"
  printf 'run_metadata_url\t%s\n' "${RUN_URL}"
  printf 'analysis_metadata_url\t%s\n' "${ANALYSIS_URL}"
  printf 'study_metadata_url\t%s\n' "${STUDY_URL}"
  printf 'ena_project_url\t%s\n' "https://www.ebi.ac.uk/ena/browser/view/${STUDY_ACCESSION}"
  printf 'ena_run_url\t%s\n' "https://www.ebi.ac.uk/ena/browser/view/${RUN_ACCESSION}"
  printf 'ena_analysis_url\t%s\n' "https://www.ebi.ac.uk/ena/browser/view/${ANALYSIS_ACCESSION}"
  printf 'ncbi_sra_project_search\t%s\n' "https://www.ncbi.nlm.nih.gov/sra/?term=${STUDY_ACCESSION}"
} > "${OUT_DIR}/metadata_sources.tsv"

log "Metadata saved under ${OUT_DIR}"
