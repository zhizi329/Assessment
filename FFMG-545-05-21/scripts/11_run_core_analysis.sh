#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
MAMBA_ROOT_PREFIX="${HOME}/.micromamba-biom567"
ENV_PREFIX="${MAMBA_ROOT_PREFIX}/envs/biom567-core"
MAMBA_EXE="${PROJECT_DIR}/tools/micromamba/bin/micromamba"
LOG_DIR="${PROJECT_DIR}/logs"

R1="${PROJECT_DIR}/data/raw/ERR12409481_1.fastq.gz"
R2="${PROJECT_DIR}/data/raw/ERR12409481_2.fastq.gz"
ASSEMBLY="${PROJECT_DIR}/data/assembly/FFMG_545-05-21.1.fna"

QC_DIR="${PROJECT_DIR}/results/qc"
ASSEMBLY_DIR="${PROJECT_DIR}/results/assembly"
TYPING_DIR="${PROJECT_DIR}/results/typing"
AMR_DIR="${PROJECT_DIR}/results/amr"
VIR_DIR="${PROJECT_DIR}/results/virulence"
PLASMID_DIR="${PROJECT_DIR}/results/plasmids"
SPECIES_DIR="${PROJECT_DIR}/results/species"

mkdir -p "${LOG_DIR}" "${QC_DIR}" "${ASSEMBLY_DIR}" "${TYPING_DIR}" "${AMR_DIR}" "${VIR_DIR}" "${PLASMID_DIR}" "${SPECIES_DIR}"
export MAMBA_ROOT_PREFIX

log() {
  printf '[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "${LOG_DIR}/11_run_core_analysis.log"
}

run_env() {
  "${MAMBA_EXE}" run -p "${ENV_PREFIX}" "$@"
}

has_tool() {
  run_env bash -lc "command -v '$1' >/dev/null 2>&1"
}

run_optional() {
  local label="$1"
  shift
  log "Running ${label}"
  if "$@" >> "${LOG_DIR}/11_run_core_analysis.log" 2>&1; then
    log "Completed ${label}"
  else
    log "WARNING: ${label} failed; see log for details"
    printf '%s\t%s\n' "${label}" "failed" >> "${PROJECT_DIR}/results/core_analysis_failures.tsv"
  fi
}

if [[ ! -x "${MAMBA_EXE}" || ! -d "${ENV_PREFIX}" ]]; then
  log "ERROR: environment not found. Run scripts/10_install_bioconda_env.sh first."
  exit 1
fi

for f in "${R1}" "${R2}" "${ASSEMBLY}"; do
  if [[ ! -s "${f}" ]]; then
    log "ERROR: missing input file: ${f}"
    exit 1
  fi
done

printf 'analysis\tstatus\n' > "${PROJECT_DIR}/results/core_analysis_failures.tsv"

log "Capturing tool versions"
{
  printf 'tool\tversion\n'
  for tool in fastqc multiqc quast.py mlst abricate amrfinder seqkit ectyper mash makeblastdb blastn; do
    if has_tool "${tool}"; then
      case "${tool}" in
        fastqc) printf 'fastqc\t%s\n' "$(run_env fastqc --version 2>&1 | head -n 1)" ;;
        multiqc) printf 'multiqc\t%s\n' "$(run_env multiqc --version 2>&1 | head -n 1)" ;;
        quast.py) printf 'quast.py\t%s\n' "$(run_env quast.py --version 2>&1 | head -n 1)" ;;
        mlst) printf 'mlst\t%s\n' "$(run_env mlst --version 2>&1 | head -n 1)" ;;
        abricate) printf 'abricate\t%s\n' "$(run_env abricate --version 2>&1 | head -n 1)" ;;
        amrfinder) printf 'amrfinder\t%s\n' "$(run_env amrfinder --version 2>&1 | head -n 1)" ;;
        seqkit) printf 'seqkit\t%s\n' "$(run_env seqkit version 2>&1 | head -n 1)" ;;
        ectyper) printf 'ectyper\t%s\n' "$(run_env ectyper --version 2>&1 | head -n 1)" ;;
        mash) printf 'mash\t%s\n' "$(run_env mash --version 2>&1 | head -n 1)" ;;
        makeblastdb) printf 'makeblastdb\t%s\n' "$(run_env makeblastdb -version 2>&1 | head -n 1)" ;;
        blastn) printf 'blastn\t%s\n' "$(run_env blastn -version 2>&1 | head -n 1)" ;;
      esac
    else
      printf '%s\tnot installed\n' "${tool}"
    fi
  done
} > "${PROJECT_DIR}/results/software_versions_core.tsv"

if has_tool seqkit; then
  run_optional "seqkit stats" run_env seqkit stats -a "${R1}" "${R2}" "${ASSEMBLY}"
  run_env seqkit stats -a "${R1}" "${R2}" "${ASSEMBLY}" > "${QC_DIR}/seqkit_stats.tsv" 2>> "${LOG_DIR}/11_run_core_analysis.log" || true
fi

if has_tool fastqc; then
  mkdir -p "${QC_DIR}/fastqc"
  run_optional "FastQC" run_env fastqc --threads 2 --outdir "${QC_DIR}/fastqc" "${R1}" "${R2}"
fi

if has_tool multiqc; then
  mkdir -p "${QC_DIR}/multiqc"
  run_optional "MultiQC" run_env multiqc --force --outdir "${QC_DIR}/multiqc" "${QC_DIR}"
fi

if has_tool quast.py; then
  log "Running QUAST public assembly via /tmp because QUAST does not support spaces in paths"
  tmp_quast="$(mktemp -d /tmp/biom567_quast_ffmg_545_05_21_XXXXXX)"
  cp "${ASSEMBLY}" "${tmp_quast}/FFMG_545-05-21.1.fna"
  if run_env quast.py --threads 2 -o "${tmp_quast}/quast_public_assembly" "${tmp_quast}/FFMG_545-05-21.1.fna" >> "${LOG_DIR}/11_run_core_analysis.log" 2>&1; then
    mkdir -p "${ASSEMBLY_DIR}/quast_public_assembly"
    cp -a "${tmp_quast}/quast_public_assembly/." "${ASSEMBLY_DIR}/quast_public_assembly/"
    log "Completed QUAST public assembly"
  else
    log "WARNING: QUAST public assembly failed; see log for details"
    printf '%s\t%s\n' "QUAST public assembly" "failed" >> "${PROJECT_DIR}/results/core_analysis_failures.tsv"
  fi
fi

if has_tool mlst; then
  run_optional "MLST" run_env mlst "${ASSEMBLY}"
  run_env mlst "${ASSEMBLY}" > "${TYPING_DIR}/mlst.tsv" 2>> "${LOG_DIR}/11_run_core_analysis.log" || true
fi

if has_tool ectyper; then
  mkdir -p "${TYPING_DIR}/ectyper"
  run_optional "ECTyper serotype" run_env ectyper -i "${ASSEMBLY}" -o "${TYPING_DIR}/ectyper"
fi

if has_tool clermonTyping.sh; then
  log "Running ClermonTyping via /tmp because BLAST/R steps can fail with spaces in paths"
  tmp_clermont="$(mktemp -d /tmp/biom567_clermont_ffmg_545_05_21_XXXXXX)"
  cp "${ASSEMBLY}" "${tmp_clermont}/assembly.fna"
  if (cd "${tmp_clermont}" && run_env clermonTyping.sh --fasta "${tmp_clermont}/assembly.fna" --name FFMG_545_05_21 --minimal) >> "${LOG_DIR}/11_run_core_analysis.log" 2>&1; then
    mkdir -p "${TYPING_DIR}/clermontyping_tmp_run"
    cp -a "${tmp_clermont}/FFMG_545_05_21/." "${TYPING_DIR}/clermontyping_tmp_run/"
    log "Completed ClermonTyping"
  else
    log "WARNING: ClermonTyping failed; see log for details"
    printf '%s\t%s\n' "ClermonTyping" "failed" >> "${PROJECT_DIR}/results/core_analysis_failures.tsv"
  fi
fi

if has_tool amrfinder; then
  run_optional "AMRFinderPlus database update" run_env amrfinder -u
  log "Running AMRFinderPlus via /tmp because stxtyper can fail with spaces in paths"
  tmp_amr="$(mktemp -d /tmp/biom567_amrfinder_ffmg_545_05_21_XXXXXX)"
  cp "${ASSEMBLY}" "${tmp_amr}/assembly.fna"
  if run_env amrfinder -n "${tmp_amr}/assembly.fna" -O Escherichia --plus -o "${tmp_amr}/amrfinderplus_organism.tsv" >> "${LOG_DIR}/11_run_core_analysis.log" 2>&1; then
    cp "${tmp_amr}/amrfinderplus_organism.tsv" "${AMR_DIR}/amrfinderplus_organism_Escherichia.tsv"
    cp "${tmp_amr}/amrfinderplus_organism.tsv" "${AMR_DIR}/amrfinderplus.tsv"
    log "Completed AMRFinderPlus with Escherichia organism option"
  else
    log "WARNING: AMRFinderPlus with organism option failed; retrying without organism option"
    run_optional "AMRFinderPlus no-organism retry" run_env amrfinder -n "${tmp_amr}/assembly.fna" --plus -o "${AMR_DIR}/amrfinderplus.tsv"
  fi
fi

if has_tool mash; then
  mkdir -p "${SPECIES_DIR}/mash"
  run_optional "Mash sketch assembly" run_env mash sketch -o "${SPECIES_DIR}/mash/FFMG_545-05-21" "${ASSEMBLY}"
  if [[ -s "${SPECIES_DIR}/mash/FFMG_545-05-21.msh" ]]; then
    run_env mash info "${SPECIES_DIR}/mash/FFMG_545-05-21.msh" > "${SPECIES_DIR}/mash/mash_info.txt" 2>> "${LOG_DIR}/11_run_core_analysis.log" || true
  fi
fi

if has_tool abricate; then
  mkdir -p "${AMR_DIR}/abricate" "${VIR_DIR}/abricate" "${PLASMID_DIR}/abricate"
  run_optional "ABRicate setupdb" run_env abricate --setupdb
  run_env abricate --list > "${PROJECT_DIR}/results/abricate_db_list.tsv" 2>> "${LOG_DIR}/11_run_core_analysis.log" || true

  for db in ncbi resfinder card argannot; do
    if grep -q "^${db}" "${PROJECT_DIR}/results/abricate_db_list.tsv" 2>/dev/null; then
      run_env abricate --db "${db}" --minid 80 --mincov 80 "${ASSEMBLY}" > "${AMR_DIR}/abricate/${db}.tsv" 2>> "${LOG_DIR}/11_run_core_analysis.log" || true
    fi
  done

  for db in vfdb ecoli_vf; do
    if grep -q "^${db}" "${PROJECT_DIR}/results/abricate_db_list.tsv" 2>/dev/null; then
      run_env abricate --db "${db}" --minid 80 --mincov 80 "${ASSEMBLY}" > "${VIR_DIR}/abricate/${db}.tsv" 2>> "${LOG_DIR}/11_run_core_analysis.log" || true
    fi
  done

  if grep -q '^plasmidfinder' "${PROJECT_DIR}/results/abricate_db_list.tsv" 2>/dev/null; then
    run_env abricate --db plasmidfinder --minid 80 --mincov 80 "${ASSEMBLY}" > "${PLASMID_DIR}/abricate/plasmidfinder.tsv" 2>> "${LOG_DIR}/11_run_core_analysis.log" || true
  fi

  mapfile -d '' abricate_files < <(find "${AMR_DIR}/abricate" "${VIR_DIR}/abricate" "${PLASMID_DIR}/abricate" -name '*.tsv' -size +0c -print0)
  if [[ ${#abricate_files[@]} -gt 0 ]]; then
    run_env abricate --summary "${abricate_files[@]}" > "${PROJECT_DIR}/results/abricate_summary.tsv" 2>> "${LOG_DIR}/11_run_core_analysis.log" || true
  fi
fi

{
  printf '# Core analysis summary\n\n'
  printf -- '- Inputs: `%s`, `%s`, `%s`\n' "${R1}" "${R2}" "${ASSEMBLY}"
  printf -- '- QC outputs: `%s`\n' "${QC_DIR}"
  printf -- '- Assembly outputs: `%s`\n' "${ASSEMBLY_DIR}"
  printf -- '- Typing outputs: `%s`\n' "${TYPING_DIR}"
  printf -- '- AMR outputs: `%s`\n' "${AMR_DIR}"
  printf -- '- Virulence outputs: `%s`\n' "${VIR_DIR}"
  printf -- '- Plasmid outputs: `%s`\n' "${PLASMID_DIR}"
  printf -- '- Tool versions: `results/software_versions_core.tsv`\n'
  printf -- '- Failures/warnings: `results/core_analysis_failures.tsv` and `logs/11_run_core_analysis.log`\n'
} > "${PROJECT_DIR}/results/core_analysis_summary.md"

log "Core analysis complete"
