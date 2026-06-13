# FFMG-545-05-21 project guide

## Purpose

This project will characterise the allocated *Escherichia coli* strain `FFMG-545-05-21` for a short research-paper-style assessment report. All bioinformatics work should be treated as WSL2-based and reproducible from commands run under:

`/mnt/c/Users/0329z/Documents/Biom567 Assessment/FFMG-545-05-21`

The final report should explain what can be inferred from public genome sequence data, including strain metadata, sequence quality, species confirmation, sequence type and/or phylogroup, virulence factors, antimicrobial-resistance determinants, plasmid content if useful, and any other defensible strain-level findings.

## Local source files already identified

| Item | Path | Use |
|---|---|---|
| Existing planning notes | `/mnt/d/FFMG-545-05-21_project_notes.md` | Assignment scaffold and early literature notes |
| Local paper PDF | `/mnt/c/Users/0329z/Downloads/s12920-024-01882-y.pdf` | Published study linked to the dataset |

The current workspace initially contained no project files, so this directory was created as the working location for all future analysis.

## Public dataset identifiers

Metadata below was retrieved from ENA/NCBI-linked public records on 2026-05-23 and should be rechecked if exact accessions are used in the final Materials and Methods.

| Field | Value |
|---|---|
| Study / project accession | `PRJEB71714` |
| Secondary study accession | `ERP156498` |
| Study title | Short reads-based characterization of pathotype diversity and drug resistance among *E. coli* isolated from patients attending regional referral hospitals of Tanzania |
| Allocated strain | `FFMG-545-05-21` |
| ENA sample accession | `SAMEA115084421` |
| Secondary sample accession | `ERS17700394` |
| Sample alias | `FFMG_545-05-21` |
| Organism | *Escherichia coli* |
| Run accession | `ERR12409481` |
| Experiment accession | `ERX11785839` |
| Public assembly analysis | `ERZ22166474` |
| Assembly title | Genome assembly: `FFMG_545-05-21.1` |
| Collection date | 2021 |
| Country | Tanzania |
| Host | *Homo sapiens* |
| Isolation source | urine |
| Sequencing platform | Illumina NextSeq 550 |
| Library strategy/source/layout | WGS / genomic / paired |
| Read count | 3,407,752 |
| Base count | 495,307,966 |
| Approximate raw depth | about 95-100x if the genome is around 5.0-5.2 Mb; verify after assembly |

## Download targets

Prefer ENA FASTQ links for direct WSL2 downloads. Keep large files in `data/raw/` and record checksums if possible.

Raw reads:

- `ftp.sra.ebi.ac.uk/vol1/fastq/ERR124/081/ERR12409481/ERR12409481_1.fastq.gz`
- `ftp.sra.ebi.ac.uk/vol1/fastq/ERR124/081/ERR12409481/ERR12409481_2.fastq.gz`

Submitted-read names:

- `ftp.sra.ebi.ac.uk/vol1/run/ERR124/ERR12409481/FFMG_545-05-21_R1.fq.gz`
- `ftp.sra.ebi.ac.uk/vol1/run/ERR124/ERR12409481/FFMG_545-05-21_R2.fq.gz`

Public assembly:

- `ftp.sra.ebi.ac.uk/vol1/analysis/ERZ221/ERZ22166474/FFMG_545-05-21.1.fna.gz`

## Directory layout

| Directory | Intended contents |
|---|---|
| `docs/` | Assignment notes, paper notes, citation records |
| `data/raw/` | Downloaded FASTQ reads |
| `data/metadata/` | ENA/SRA metadata tables and accession lookups |
| `data/assembly/` | Public assembly FASTA and any locally generated assemblies |
| `results/qc/` | FastQC/MultiQC or equivalent read QC outputs |
| `results/assembly/` | QUAST and assembly statistics |
| `results/species/` | Species confirmation outputs |
| `results/typing/` | MLST, serotype, phylogroup outputs |
| `results/amr/` | AMR gene and mutation outputs |
| `results/virulence/` | Virulence-factor and pathotype-marker outputs |
| `results/plasmids/` | Plasmid replicon and mobile-element outputs |
| `figures/` | Final report figures, screenshots, and source files |
| `scripts/` | Reusable commands or workflow scripts |
| `report/` | Draft report, tables, references, final PDF |
| `logs/` | Command logs, software versions, run notes |

## Main analysis questions

1. Does the sequence data support the public species label *E. coli*?
2. What sequence type, phylogroup, serotype, or other lineage labels can be assigned?
3. Which virulence genes are present, and do they support an intestinal, extraintestinal, or hybrid pathotype interpretation?
4. Which AMR genes or resistance-associated point mutations are present?
5. Are the sequence reads and assembly good enough to support those predictions?
6. Are there plasmid replicons, mobile elements, or other genomic features that help explain AMR or virulence?
7. How does this strain compare cautiously with the published aggregate findings from Kanje et al. 2024?

## Evidence standard for the report

Do not report only a database prediction when primary evidence can be shown. For each important claim, keep at least one supporting output:

- metadata accession table for sample source, year, platform, and run identifiers;
- read QC summary for sequence quality and contamination/adapters;
- assembly metrics for genome size, contiguity, GC content, and possible contamination/completeness problems;
- tool output rows for MLST, serotype, phylogroup, AMR, virulence, and plasmid calls;
- identity, coverage, allele, mutation, or database-threshold evidence where the tool provides it;
- screenshots only when they add useful visual evidence, such as a mutation or database hit.

The report should clearly separate genotype-based prediction from confirmed phenotype. For example, a resistance gene supports predicted resistance but does not replace antimicrobial susceptibility testing.

## Candidate WSL2 workflow

Exact tools may change depending on what is available locally, but the report should record versions and parameters for whatever is actually used.

1. Save metadata:
   - ENA run metadata for `ERR12409481`.
   - ENA assembly metadata for `ERZ22166474`.
2. Download data:
   - FASTQ pair into `data/raw/`.
   - Public assembly FASTA into `data/assembly/`.
3. Read QC:
   - FastQC and MultiQC, or an equivalent read-quality summary.
4. Assembly assessment:
   - QUAST on the public assembly and/or locally assembled contigs.
   - Optionally assemble reads with SPAdes if required or useful.
5. Species confirmation:
   - KmerFinder, Kraken2/Bracken, Mash, GTDB-Tk, or another defensible method.
6. Typing:
   - MLST, E. coli serotype, phylogroup.
7. AMR:
   - ResFinder, AMRFinderPlus, or CARD/RGI.
   - Check both acquired genes and chromosomal point mutations when available.
8. Virulence/pathotype:
   - VirulenceFinder, VFDB, ABRicate, or related databases.
   - Interpret pathotype conservatively from marker combinations.
9. Plasmid/mobile elements:
   - PlasmidFinder or MOB-suite if available.
10. Report assembly:
   - Keep no more than six total figures plus tables.
   - Put strongest strain-specific findings in the title, abstract, results, and conclusion.

## Known publication context

The dataset is from Kanje et al. 2024:

Kanje LE, Kumburu H, Kuchaka D, Shayo M, Juma MA, Kimu P, Beti M, van Zwetselaar M, Wadugu B, Mmbaga BT, Mkumbaye SI, Sonda T. Short reads-based characterization of pathotype diversity and drug resistance among *Escherichia coli* isolated from patients attending regional referral hospitals in Tanzania. *BMC Medical Genomics*. 2024;17:110. https://doi.org/10.1186/s12920-024-01882-y

Useful context from the paper:

- 138 archived non-duplicate *E. coli* isolates were collected from Tanzanian regional referral hospitals in 2020-2021.
- Sequencing used Illumina NextSeq 550.
- The paper reports use of FastQC 0.12.0, SPAdes 3.15.5, KmerFinder 3.2, ResFinder 4.1, VirulenceFinder 2.0, and CGE Bacterial Analysis Pipeline 3.3.2.
- The aggregate findings are useful context only; they should not be treated as results for `FFMG-545-05-21` unless reproduced or confirmed for this strain.

## External links

- NCBI SRA project search: https://www.ncbi.nlm.nih.gov/sra/?term=PRJEB71714
- ENA project: https://www.ebi.ac.uk/ena/browser/view/PRJEB71714
- ENA run: https://www.ebi.ac.uk/ena/browser/view/ERR12409481
- ENA sample: https://www.ebi.ac.uk/ena/browser/view/SAMEA115084421
- ENA assembly analysis: https://www.ebi.ac.uk/ena/browser/view/ERZ22166474
- BMC article: https://bmcmedgenomics.biomedcentral.com/articles/10.1186/s12920-024-01882-y

## Immediate next steps

1. Save ENA metadata tables into `data/metadata/`.
2. Decide whether to analyse only the public assembly first or download the raw paired FASTQ files immediately.
3. Check which tools are installed in WSL2 and create an environment plan for missing tools.
4. Generate a compact results table for metadata, QC, typing, AMR, virulence, and limitations.
