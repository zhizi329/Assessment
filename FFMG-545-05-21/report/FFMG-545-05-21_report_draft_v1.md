# *Escherichia coli* FFMG-545-05-21 is an ST131-B2 urinary isolate with ESBL, multidrug-resistance and ExPEC-associated virulence determinants

## Abstract

Whole-genome sequencing can support interpretation of clinical *Escherichia coli* by combining strain typing, antimicrobial-resistance prediction and virulence-gene screening. This report characterised the allocated urinary isolate *E. coli* FFMG-545-05-21 from public sequence data in study PRJEB71714. The isolate was represented by paired Illumina reads and a public assembly. Assembly quality was adequate for gene-based screening, with a 5.28 Mb genome, 136 contigs >=500 bp and N50 of 172,016 bp. The strain was assigned to ST131, phylogroup B2, and an O16:H5 antigen profile. It carried `blaCTX-M-27`, `blaTEM-1`, `tet(A)`, `sul1`, `sul2`, `dfrA17`, `mph(A)` and aminoglycoside-resistance genes, together with quinolone-associated `gyrA_S83L` and `parE_I529L`. Virulence markers including `fimH`, `pap`, `cnf1`, `hlyA`, yersiniabactin, aerobactin and `kps` genes support an extraintestinal/uropathogenic profile.

## Introduction

*Escherichia coli* includes commensal gut strains and diverse pathogenic lineages. In clinical settings, extraintestinal pathogenic *E. coli* (ExPEC), including uropathogenic *E. coli* (UPEC), is a major cause of urinary tract infection and invasive disease. Whole-genome sequencing (WGS) is increasingly useful because a single genome can provide species confirmation, lineage assignment, virulence-gene detection and antimicrobial-resistance (AMR) prediction. These outputs do not replace phenotypic testing, but they can help identify high-risk clones and likely resistance mechanisms.

The global expansion of *E. coli* sequence type 131 (ST131), commonly associated with phylogroup B2, fluoroquinolone resistance and extended-spectrum beta-lactamases, has made genomic typing particularly relevant for clinical and surveillance microbiology. The O16:H5 ST131 sublineage has been described among extraintestinal isolates and can carry combinations of adhesins, siderophore systems and AMR genes. For urinary isolates, genes such as type 1 fimbrial adhesin `fimH`, P fimbriae (`pap` genes), alpha-haemolysin, cytotoxic necrotizing factor and siderophore systems can support a UPEC-like interpretation, although pathotype assignment should be conservative because marker sets overlap between ExPEC subtypes.

The analysed dataset comes from the public project PRJEB71714, published by Kanje et al. (2024), which characterised pathotype diversity and drug resistance among clinical *E. coli* from Tanzanian regional referral hospitals. The aim of this analysis was to characterise the allocated isolate FFMG-545-05-21 using public genome sequence data. The main questions were: whether the sequence data were of sufficient quality; what lineage the isolate belonged to; which AMR determinants were present; which virulence markers were detected; and what cautious clinical or biological interpretation could be made from genotype-based predictions.

## Results

The public metadata identified FFMG-545-05-21 as an *E. coli* isolate from human urine collected in Tanzania in 2021. The sequence dataset consisted of Illumina NextSeq 550 paired-end WGS reads under run accession `ERR12409481`, with public assembly `ERZ22166474` (Table 1). The two read files contained 1,703,876 reads each, giving approximately 495.3 Mb of raw sequence data. Read GC content was balanced between R1 and R2 (49.87-50.00%). FastQC and MultiQC completed successfully. QUAST showed that the public assembly was 5,276,089 bp in contigs >=500 bp, with 136 contigs, N50 of 172,016 bp, L50 of 11, GC content of 50.62% and no ambiguous bases per 100 kbp. These metrics were consistent with an assembly suitable for gene-based screening.

**Table 1. Dataset and genome-quality summary for *E. coli* FFMG-545-05-21.**

| Feature | Result |
|---|---|
| Study accession | `PRJEB71714` |
| Run accession | `ERR12409481` |
| Assembly accession | `ERZ22166474` |
| Source metadata | Human urine, Tanzania, 2021 |
| Sequencing | Illumina NextSeq 550, paired WGS |
| Read pairs | 1,703,876 |
| Raw bases | ~495.3 Mb |
| Assembly length >=500 bp | 5,276,089 bp |
| Contigs >=500 bp | 136 |
| N50 / L50 | 172,016 bp / 11 |
| GC content | 50.62% |

MLST assigned the isolate to `ecoli_achtman_4` ST131, with allele profile `adk(53)`, `fumC(40)`, `gyrB(47)`, `icd(13)`, `mdh(36)`, `purA(28)` and `recA(29)`. ClermonTyping assigned phylogroup B2. An ABRicate `ecoh` antigen-gene screen detected `wzy-O16` and `wzx-O16` at 100% coverage and 100% identity, and `fliC-H5` at 100% coverage and 99.16% identity, supporting an O16:H5 profile. ECTyper did not complete because its required species-identification sketch download timed out, so this serotype should be considered a strong screen rather than a final dedicated serotype-tool call.

AMR screening detected a multidrug-resistance genotype (Table 2). Acquired beta-lactamase genes included `blaCTX-M-27` and `blaTEM-1`, with 100% coverage and identity in AMRFinderPlus; ABRicate/ResFinder also detected `blaCTX-M-27_1` and `blaTEM-1B_1` at 100% coverage and identity. Additional acquired determinants included `tet(A)`, `sul1`, `sul2`, `dfrA17`, `mph(A)`, `mrx(A)`, `aac(3)-IId`, `aadA5`, `aph(6)-Id` and `aph(3'')-Ib`. AMRFinderPlus organism-specific analysis also detected point or disruption calls including `gyrA_S83L`, `parE_I529L`, `uhpT_E350Q`, `ptsI_V25I` and `cirA_Y98Ter`.

**Table 2. Key antimicrobial-resistance determinants detected in FFMG-545-05-21.**

| Determinant | Predicted class or drug relevance | Evidence |
|---|---|---|
| `blaCTX-M-27` | ESBL; cephalosporins/beta-lactams | AMRFinderPlus, 100% coverage/identity |
| `blaTEM-1` / `blaTEM-1B` | Broad-spectrum beta-lactamase | AMRFinderPlus/ResFinder, 100% coverage/identity |
| `gyrA_S83L`, `parE_I529L` | Quinolone-associated mutations | AMRFinderPlus POINTX calls |
| `tet(A)` | Tetracycline efflux | AMRFinderPlus, 100% coverage/identity |
| `sul1`, `sul2` | Sulfonamide resistance | AMRFinderPlus, 100% coverage/identity |
| `dfrA17` | Trimethoprim resistance | AMRFinderPlus, 100% coverage/identity |
| `mph(A)`, `mrx(A)` | Macrolide resistance | AMRFinderPlus, 100% coverage/identity |
| `aac(3)-IId`, `aadA5`, `aph(6)-Id`, `aph(3'')-Ib` | Aminoglycoside resistance | AMRFinderPlus, 100% coverage/identity |

Virulence screening identified multiple markers associated with extraintestinal pathogenicity (Table 3). Adhesion-related genes included `fimH` and a P-fimbrial cluster containing `papA`, `papC`, `papD`, `papE`, `papF`, `papG`, `papH`, `papJ`, `papK` and `papX`. Toxin-associated genes included `hlyA` and other haemolysin operon components, `cnf1`, `sat` and `senB`. Iron-acquisition loci included the yersiniabactin region (`fyuA`, `irp1`, `irp2`, `ybt` genes), aerobactin genes `iucA-D` and `iutA`, and heme-uptake genes including `chuA`. Capsule-associated `kps` hits were also detected. PlasmidFinder screening identified `IncFIB(AP001918)_1` and `Col156_1` replicons.

**Table 3. Selected virulence and mobile-element features.**

| Feature group | Detected markers | Interpretation |
|---|---|---|
| Lineage/pathotype context | ST131, B2, O16:H5 screen | High-risk extraintestinal lineage profile |
| Adhesins | `fimH`, `papA`, `papC`, `papG` and other `pap` genes | UPEC/ExPEC-associated adhesion |
| Toxins | `hlyA`, `cnf1`, `sat`, `senB` | Supports pathogenic potential |
| Iron acquisition | `fyuA`, `irp1/2`, `ybt`, `iucA-D`, `iutA`, `chuA` | Siderophore/heme uptake systems |
| Capsule-associated genes | `kpsD`, `kpsM` and related hits | Extraintestinal fitness-associated surface structures |
| Plasmid replicons | `IncFIB(AP001918)_1`, `Col156_1` | Plasmid content predicted, structure unresolved |

## Discussion

The strongest conclusion is that FFMG-545-05-21 is a urinary *E. coli* isolate with a genomic profile consistent with ST131 phylogroup B2 and an O16:H5 antigen-gene screen. This is biologically important because ST131/B2 strains are widely recognised as extraintestinal lineages that frequently combine virulence-associated loci with multidrug resistance. The detected `fimH`, P-fimbrial genes, `cnf1`, `hlyA`, siderophore systems and `kps` markers support a UPEC/ExPEC-like interpretation. Because pathotype prediction from WGS depends on marker definitions and databases, the conservative wording is that the strain has an extraintestinal/uropathogenic virulence-gene profile rather than a clinically proven pathotype.

The AMR genotype suggests reduced treatment options. The presence of `blaCTX-M-27` is consistent with an extended-spectrum beta-lactamase phenotype and predicted reduced susceptibility to third-generation cephalosporins such as cefotaxime or ceftriaxone. `blaTEM-1` supports additional beta-lactam resistance, while `tet(A)`, `sul1/sul2`, `dfrA17`, `mph(A)` and aminoglycoside-modifying enzymes indicate a multidrug-resistance genotype. The `gyrA_S83L` and `parE_I529L` calls provide genomic evidence relevant to quinolone resistance, although phenotypic susceptibility would be needed before making treatment decisions. These findings are consistent with Kanje et al. (2024), who reported high predicted resistance to ampicillin, trimethoprim, tetracycline and ciprofloxacin among Tanzanian clinical *E. coli* isolates.

The assembly quality was adequate for this analysis. The genome size and GC content were plausible for *E. coli*, and the N50 was sufficient for gene presence/absence screening. However, the assembly remains fragmented, with 136 contigs >=500 bp. Short-read assemblies cannot reliably reconstruct full plasmids, resolve repeated regions or prove whether specific AMR genes are plasmid-borne. The IncFIB and Col156 replicon calls therefore support plasmid presence but not complete plasmid architecture or gene context.

Several limitations should be stated. First, most outputs are genotype-based predictions and do not replace antimicrobial susceptibility testing or virulence assays. Second, database thresholds influence gene detection, and some broad databases may include redundant or overlapping hits. Third, ECTyper did not complete because a large species-identification database download timed out; therefore O16:H5 is currently supported by `ecoh` gene hits rather than a final ECTyper or CGE SerotypeFinder report. Finally, a formal species-confirmation tool such as KmerFinder or Kraken2 would strengthen the Methods, even though the public metadata, genome size, GC content, MLST scheme assignment and *E. coli*-specific marker results are all internally consistent with *E. coli*.

## Conclusion

FFMG-545-05-21 is best interpreted as an ST131 phylogroup B2 urinary *E. coli* isolate with an O16:H5 antigen-gene profile, extensive ExPEC/UPEC-associated virulence markers and a multidrug-resistance genotype including `blaCTX-M-27`. The findings support concern for pathogenic potential and restricted antibiotic options, but they remain genomic predictions requiring phenotypic confirmation.

## Materials and Methods

Public sequence data were analysed for *E. coli* strain FFMG-545-05-21 from study `PRJEB71714`, associated with Kanje et al. (2024). ENA metadata identified run `ERR12409481`, sample `SAMEA115084421`/`ERS17700394`, experiment `ERX11785839` and public assembly analysis `ERZ22166474`. The isolate metadata recorded human urine as the source, Tanzania as the country, collection year 2021 and Illumina NextSeq 550 paired-end WGS as the sequencing platform. FASTQ reads and the public assembly FASTA were downloaded from ENA and checked using gzip integrity tests and SHA256 checksums.

Analyses were run under WSL2 using a micromamba environment defined in `envs/biom567-core.yml`. Read quality was assessed with FastQC v0.12.1 and summarised with MultiQC v1.35. Additional read and assembly statistics were generated with SeqKit v2.13.0. Assembly quality was assessed with QUAST v5.3.0 using default settings and a minimum contig length of 500 bp. Because QUAST did not accept spaces in output paths, it was run from a temporary `/tmp` path and results were copied back to the project directory.

MLST was performed using `mlst` v2.33.1 and the `ecoli_achtman_4` scheme. Phylogroup assignment used ClermonTyping v24.02, also run from a temporary no-space path to avoid path parsing errors in downstream BLAST/R steps. O/H antigen screening used ABRicate v1.4.0 with the `ecoh` database at minimum 80% identity and 80% coverage. AMR determinants were detected with AMRFinderPlus v4.2.7 using database version 2026-05-15.1 and organism option `Escherichia`; ABRicate/ResFinder was used as supporting acquired-gene evidence. Virulence genes were screened with ABRicate against `ecoli_vf` and VFDB databases, and plasmid replicons were screened with ABRicate/PlasmidFinder. Results were interpreted conservatively as genomic predictions.

## References

Kanje LE, Kumburu H, Kuchaka D, Shayo M, Juma MA, Kimu P, Beti M, van Zwetselaar M, Wadugu B, Mmbaga BT, Mkumbaye SI, Sonda T. Short reads-based characterization of pathotype diversity and drug resistance among *Escherichia coli* isolated from patients attending regional referral hospitals in Tanzania. *BMC Medical Genomics*. 2024;17:110. https://doi.org/10.1186/s12920-024-01882-y

Gurevich A, Saveliev V, Vyahhi N, Tesler G. QUAST: quality assessment tool for genome assemblies. *Bioinformatics*. 2013;29:1072-1075.

Ewels P, Magnusson M, Lundin S, Kaller M. MultiQC: summarize analysis results for multiple tools and samples in a single report. *Bioinformatics*. 2016;32:3047-3048.

Feldgarden M, Brover V, Gonzalez-Escalona N, et al. AMRFinderPlus and the Reference Gene Catalog facilitate examination of the genomic links among antimicrobial resistance, stress response, and virulence. *Scientific Reports*. 2021;11:12728.

Bortolaia V, Kaas RS, Ruppe E, et al. ResFinder 4.0 for predictions of phenotypes from genotypes. *Journal of Antimicrobial Chemotherapy*. 2020;75:3491-3500.

Beghain J, Bridier-Nahmias A, Le Nagard H, Denamur E, Clermont O. ClermonTyping: an easy-to-use and accurate in silico method for *Escherichia* genus strain phylotyping. *Microbial Genomics*. 2018;4:e000192.

Joensen KG, Scheutz F, Lund O, et al. Real-time whole-genome sequencing for routine typing, surveillance, and outbreak detection of verotoxigenic *Escherichia coli*. *Journal of Clinical Microbiology*. 2014;52:1501-1510.

Seemann T. ABRicate: mass screening of contigs for antimicrobial resistance or virulence genes. GitHub repository. https://github.com/tseemann/abricate

Babraham Bioinformatics. FastQC: a quality control tool for high throughput sequence data. https://www.bioinformatics.babraham.ac.uk/projects/fastqc/
