# Preliminary results summary for FFMG-545-05-21

Generated after WSL2 core analysis on 2026-06-09.

## Analysis environment

- Environment file: `envs/biom567-core.yml`
- Environment prefix: `/home/zhizi/.micromamba-biom567/envs/biom567-core`
- Main tool versions: see `results/software_versions_core.tsv`
- AMRFinderPlus database: 2026-05-15.1, downloaded by `amrfinder -u`
- ABRicate databases were formatted on 2026-06-09; see `results/abricate_db_list.tsv`

## Data and QC

- Run accession: `ERR12409481`
- Public assembly accession: `ERZ22166474`
- Reads: 1,703,876 read pairs; total read bases approximately 495.3 Mb.
- Read GC: R1 49.87%, R2 50.00%.
- FastQC/MultiQC completed; see `results/qc/fastqc/` and `results/qc/multiqc/multiqc_report.html`.
- QUAST completed through `/tmp` because QUAST does not accept spaces in output paths.
- QUAST assembly metrics: 5,276,089 bp in contigs >=500 bp, 136 contigs >=500 bp, largest contig 368,100 bp, N50 172,016 bp, L50 11, GC 50.62%, no Ns per 100 kbp.

## Typing

- MLST scheme: `ecoli_achtman_4`.
- Sequence type: ST131.
- Phylogroup: B2 by ClermonTyping.
- Alleles: adk(53), fumC(40), gyrB(47), icd(13), mdh(36), purA(28), recA(29).
- ABRicate `ecoh` antigen-gene screen supports O16:H5: wzy-O16 and wzx-O16 at 100% coverage/identity; fliC-H5 at 100% coverage and 99.16% identity.
- ECTyper did not complete because it requires a ~900 MB MASH species sketch from Zenodo and the internal download timed out.

## AMR determinants

Primary AMR evidence files:

- `results/amr/amrfinderplus.tsv`
- `results/amr/abricate/resfinder.tsv`

Key acquired AMR genes detected with high coverage/identity include:

- `blaCTX-M-27`: ESBL-associated beta-lactam/cephalosporin resistance determinant.
- `blaTEM-1B`: broad-spectrum beta-lactamase.
- `tet(A)`: tetracycline efflux.
- `sul1` and `sul2`: sulfonamide resistance.
- `dfrA17`: trimethoprim resistance.
- `mph(A)` with `mrx(A)`: macrolide resistance determinants.
- `aac(3)-IId`, `aadA5`, `aph(6)-Id`, `aph(3'')-Ib`: aminoglycoside resistance determinants.

AMRFinderPlus organism-specific mutation search was completed through a `/tmp` no-space working path. Notable point-mutation or disruption calls include `gyrA_S83L` and `parE_I529L` for quinolones, `uhpT_E350Q` and `ptsI_V25I` for fosfomycin, and `cirA_Y98Ter` for cefiderocol. These require cautious interpretation and should be reported as genotype-based predictions.

## Virulence and pathotype-relevant features

Primary virulence evidence files:

- `results/virulence/abricate/ecoli_vf.tsv`
- `results/virulence/abricate/vfdb.tsv`

Notable detected virulence/pathotype markers include:

- UPEC/ExPEC-associated adhesins: `fimH`, P fimbrial genes including `papA`, `papC`, `papD`, `papE`, `papF`, `papG`, `papH`, `papJ`, `papK`, `papX`.
- Toxins: `hlyA`/hemolysin operon genes and `cnf1`; also `sat` and `senB`.
- Iron acquisition/siderophore systems: yersiniabactin cluster including `fyuA`, `irp1`, `irp2`, `ybt` genes; aerobactin genes `iucA-D` and `iutA`; heme uptake genes `chuA` and related `chu` genes.
- Capsule-related genes: `kps` locus hits including `kpsD`, `kpsM`, and related genes.

These markers support an extraintestinal/uropathogenic profile, but pathotype should be stated conservatively unless confirmed with a dedicated pathotype tool or curated marker framework.

## Plasmid replicons

ABRicate/PlasmidFinder detected:

- `IncFIB(AP001918)_1`: 100% coverage, 96.63% identity.
- `Col156_1`: 92.21% coverage, 98.59% identity.

Short-read assemblies cannot establish complete plasmid structure or prove that AMR genes are plasmid-borne without additional context.

## Remaining gaps

- ECTyper or CGE SerotypeFinder should be used if a higher-confidence serotype call is required.
- Species confirmation should be strengthened with KmerFinder, Mash against a reference database, Kraken2, or CGE output.
