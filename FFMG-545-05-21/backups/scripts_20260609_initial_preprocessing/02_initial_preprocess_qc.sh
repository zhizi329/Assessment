#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
RAW_DIR="${PROJECT_DIR}/data/raw"
ASSEMBLY_DIR="${PROJECT_DIR}/data/assembly"
QC_DIR="${PROJECT_DIR}/results/qc"
ASSEMBLY_RESULTS_DIR="${PROJECT_DIR}/results/assembly"
LOG_DIR="${PROJECT_DIR}/logs"

mkdir -p "${QC_DIR}" "${ASSEMBLY_RESULTS_DIR}" "${LOG_DIR}"

RUN_ACCESSION="ERR12409481"
R1="${RAW_DIR}/${RUN_ACCESSION}_1.fastq.gz"
R2="${RAW_DIR}/${RUN_ACCESSION}_2.fastq.gz"
ASSEMBLY_GZ="${ASSEMBLY_DIR}/FFMG_545-05-21.1.fna.gz"
ASSEMBLY_FASTA="${ASSEMBLY_DIR}/FFMG_545-05-21.1.fna"

log() {
  printf '[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "${LOG_DIR}/02_initial_preprocess_qc.log"
}

require_file() {
  local file="$1"
  if [[ ! -s "${file}" ]]; then
    log "ERROR: missing required file: ${file}"
    exit 1
  fi
}

gzip_status() {
  local file="$1"
  local label="$2"
  local size_bytes
  size_bytes="$(wc -c < "${file}")"
  if gzip -t "${file}" >/dev/null 2>&1; then
    printf '%s\t%s\t%s\t%s\n' "${label}" "${file}" "${size_bytes}" "pass"
  else
    printf '%s\t%s\t%s\t%s\n' "${label}" "${file}" "${size_bytes}" "fail"
    return 1
  fi
}

write_versions() {
  local out="${QC_DIR}/software_versions_initial.tsv"
  printf 'tool\tversion_or_path\n' > "${out}"
  for tool in curl wget gzip gunzip awk perl fastqc multiqc quast.py seqkit; do
    if command -v "${tool}" >/dev/null 2>&1; then
      case "${tool}" in
        curl) printf 'curl\t%s\n' "$(curl --version | head -n 1)" >> "${out}" ;;
        wget) printf 'wget\t%s\n' "$(wget --version | head -n 1)" >> "${out}" ;;
        gzip) printf 'gzip\t%s\n' "$(gzip --version | head -n 1)" >> "${out}" ;;
        gunzip) printf 'gunzip\t%s\n' "$(gunzip --version | head -n 1)" >> "${out}" ;;
        awk) printf 'awk\t%s\n' "$(awk -W version 2>&1 | head -n 1)" >> "${out}" ;;
        perl) printf 'perl\t%s\n' "$(perl -v | awk '/This is perl/{print; exit}')" >> "${out}" ;;
        fastqc) printf 'fastqc\t%s\n' "$(fastqc --version 2>&1 | head -n 1)" >> "${out}" ;;
        multiqc) printf 'multiqc\t%s\n' "$(multiqc --version 2>&1 | head -n 1)" >> "${out}" ;;
        quast.py) printf 'quast.py\t%s\n' "$(quast.py --version 2>&1 | head -n 1)" >> "${out}" ;;
        seqkit) printf 'seqkit\t%s\n' "$(seqkit version 2>&1 | head -n 1)" >> "${out}" ;;
      esac
    else
      printf '%s\tnot installed\n' "${tool}" >> "${out}"
    fi
  done
}

require_file "${R1}"
require_file "${R2}"
require_file "${ASSEMBLY_GZ}"

log "Checking gzip integrity"
{
  printf 'label\tfile\tsize_bytes\tgzip_test\n'
  gzip_status "${R1}" "read_1"
  gzip_status "${R2}" "read_2"
  gzip_status "${ASSEMBLY_GZ}" "public_assembly"
} > "${QC_DIR}/gzip_integrity.tsv"

log "Writing software version snapshot"
write_versions

log "Calculating basic FASTQ statistics"
{
  printf 'label\tfile\treads\tbases\tmean_read_length\tmin_read_length\tmax_read_length\tgc_percent\tn_bases\tmean_phred33\n'
  perl "${SCRIPT_DIR}/basic_fastq_stats.pl" "${R1}" "ERR12409481_R1"
  perl "${SCRIPT_DIR}/basic_fastq_stats.pl" "${R2}" "ERR12409481_R2"
} > "${QC_DIR}/fastq_basic_stats.tsv"

log "Preparing uncompressed assembly FASTA for downstream tools"
if [[ ! -s "${ASSEMBLY_FASTA}" ]]; then
  gunzip -c "${ASSEMBLY_GZ}" > "${ASSEMBLY_FASTA}"
fi

log "Calculating basic assembly statistics"
{
  printf 'label\tfile\tcontigs\ttotal_bases\tlargest_contig\tn50\tl50\tgc_percent\tn_bases\tn_percent\n'
  perl "${SCRIPT_DIR}/basic_assembly_stats.pl" "${ASSEMBLY_GZ}" "public_assembly_ERZ22166474"
} > "${ASSEMBLY_RESULTS_DIR}/assembly_basic_stats.tsv"

SKIPPED="${QC_DIR}/skipped_optional_tools.tsv"
printf 'tool\treason\n' > "${SKIPPED}"

if command -v fastqc >/dev/null 2>&1; then
  log "Running FastQC"
  mkdir -p "${QC_DIR}/fastqc"
  fastqc --outdir "${QC_DIR}/fastqc" "${R1}" "${R2}"
else
  printf 'fastqc\tnot installed in current WSL2 environment\n' >> "${SKIPPED}"
fi

if command -v multiqc >/dev/null 2>&1; then
  log "Running MultiQC"
  multiqc --outdir "${QC_DIR}/multiqc" "${QC_DIR}"
else
  printf 'multiqc\tnot installed in current WSL2 environment\n' >> "${SKIPPED}"
fi

if command -v quast.py >/dev/null 2>&1; then
  log "Running QUAST"
  mkdir -p "${ASSEMBLY_RESULTS_DIR}/quast_public_assembly"
  quast.py -o "${ASSEMBLY_RESULTS_DIR}/quast_public_assembly" "${ASSEMBLY_FASTA}"
else
  printf 'quast.py\tnot installed in current WSL2 environment\n' >> "${SKIPPED}"
fi

{
  printf '# Initial preprocessing summary\n\n'
  printf -- '- Project directory: `%s`\n' "${PROJECT_DIR}"
  printf -- '- Raw reads checked: `%s`, `%s`\n' "${R1}" "${R2}"
  printf -- '- Public assembly checked: `%s`\n' "${ASSEMBLY_GZ}"
  printf -- '- Gzip integrity: see `results/qc/gzip_integrity.tsv`\n'
  printf -- '- FASTQ basic statistics: see `results/qc/fastq_basic_stats.tsv`\n'
  printf -- '- Assembly basic statistics: see `results/assembly/assembly_basic_stats.tsv`\n'
  printf -- '- Software availability snapshot: see `results/qc/software_versions_initial.tsv`\n'
  printf -- '- Optional tools skipped or run: see `results/qc/skipped_optional_tools.tsv`\n'
} > "${QC_DIR}/initial_preprocessing_summary.md"

log "Initial preprocessing complete"
