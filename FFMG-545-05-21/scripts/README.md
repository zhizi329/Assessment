# Script run order

Run from the project directory in WSL2:

```bash
cd "/mnt/c/Users/0329z/Documents/Biom567 Assessment/FFMG-545-05-21"
bash scripts/00_fetch_metadata.sh
bash scripts/01_download_data.sh
bash scripts/02_initial_preprocess_qc.sh
```

## Scripts

| Script | Purpose |
|---|---|
| `00_fetch_metadata.sh` | Fetch ENA run, study, and assembly metadata for `ERR12409481` / `ERZ22166474`. |
| `01_download_data.sh` | Download the paired FASTQ reads and public assembly FASTA, then create download manifest and SHA256 table. |
| `02_initial_preprocess_qc.sh` | Run gzip integrity checks, basic FASTQ statistics, basic assembly statistics, and optional FastQC/MultiQC/QUAST if installed. |
| `basic_fastq_stats.pl` | Compute read count, base count, read-length, GC, N-base, and mean Phred33 statistics from a gzipped FASTQ file. |
| `basic_assembly_stats.pl` | Compute contig count, total length, largest contig, N50/L50, GC, and N-base statistics from an assembly FASTA. |

The scripts are designed to work before installing specialist bioinformatics tools. If `fastqc`, `multiqc`, or `quast.py` are later installed, rerunning `02_initial_preprocess_qc.sh` will use them automatically.
