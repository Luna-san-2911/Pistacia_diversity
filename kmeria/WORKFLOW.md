# Pistacia k-mer analysis workflow

This directory contains 39 numbered SLURM scripts. They cover a main
Kmeria-based k-mer association workflow, several parallel filtering and trait
branches, mapping of associated k-mers to a linear reference, and downstream
population-structure summaries.

The order below is reconstructed from script inputs and outputs, not job
submission history. Many numbered scripts are thin launchers for helper
scripts that live at fixed paths on the cluster and are not included here.
Renaming the launchers does not make the workflow portable or package those
external dependencies.

## Pipeline overview

| Step | Script | What it does |
|---|---|---|
| Alternative end-to-end run | `01_run_kmeria_end_to_end_workflow.sbatch` | Calls the Perl Kmeria wrapper with `--step all`, k=31, abundance 5–1000, diploid ploidy, KMC, BIMBAM tools, and a flower phenotype. This is a separate wrapper-driven run, not the same directory sequence as steps 2–32. |
| 1. Count k-mers | `02_submit_kmer_count_jobs.sbatch` | Runs the generated `count_batch_*.sh` scripts. |
| 2. Build matrices | `03_build_kmer_count_matrices.sbatch` | Runs `kctm_job.sh` to build k-mer count matrices. |
| 3. Filter matrices | `04_filter_kmer_matrices_standard.sbatch` | Filters matrices with maximum abundance `-c 1000`. |
| 3. Filter matrices | `05_filter_kmer_matrices_strict.sbatch` | Filters matrices with maximum abundance `-c 250`. |
| 3. Filter matrices | `06_filter_kmer_matrices_strict25.sbatch` | Filters matrices with maximum abundance `-c 25`. |
| 4. Format genotypes | `07_convert_standard_kmer_matrix_to_bimbam.sbatch` | Converts standard matrices to BIMBAM format. |
| 4. Format genotypes | `08_convert_strict_kmer_matrix_to_bimbam.sbatch` | Converts strict matrices to BIMBAM format. |
| 4. Format genotypes | `09_convert_strict25_kmer_matrix_to_bimbam.sbatch` | Converts strict25 matrices to BIMBAM format. |
| 4. Format genotypes | `10_convert_strict25_bimbam_to_vcf.sbatch` | Runs the strict25 `vcf2.sh` helper to create a VCF/PLINK-ready branch. |
| 5. Association | `11_associate_kmers_flower_standard.sbatch` | Runs the standard flower association helper. |
| 5. Association | `12_associate_kmers_flower_strict.sbatch` | Runs the strict flower association helper. |
| 5. Association | `13_associate_kmers_flower_strict25.sbatch` | Runs the strict25 flower association helper. |
| 5. Association | `14_associate_kmers_leaf.sbatch` | Runs the leaf association helper. |
| 5. Association | `15_associate_kmers_sex.sbatch` | Runs the sex association helper. |
| 5. Association | `16_associate_kmers_sex_linear_model.sbatch` | Runs a GEMMA linear model for sex using the strict25 BIMBAM-converted genotype set. |
| 6. Merge results | `17_merge_flower_association_chunks.sbatch` | Extracts k-mer and p-value columns from flower association chunks. |
| 6. Merge results | `18_merge_leaf_association_chunks.sbatch` | Merges the leaf association chunks in the same format. |
| 6. Merge results | `19_merge_sex_association_chunks.sbatch` | Merges the sex association chunks in the same format. |
| 7. Threshold calculation | `20_calculate_flower_kmer_gwas_threshold.sbatch` | Calls the shared R threshold calculator for flower results. |
| 7. Threshold calculation | `21_calculate_leaf_kmer_gwas_threshold.sbatch` | Calls the threshold calculator for leaf results. |
| 7. Threshold calculation | `22_calculate_sex_kmer_gwas_threshold.sbatch` | Calls the threshold calculator for sex results. |
| 8. Significant-k-mer filtering | `23_filter_flower_kmer_associations.sbatch` | Filters flower results using the supplied threshold-calculator output. |
| 8. Significant-k-mer filtering | `24_filter_leaf_kmer_associations.sbatch` | Filters leaf results using the supplied threshold-calculator output. |
| 8. Significant-k-mer filtering | `25_filter_sex_kmer_associations_bonferroni.sbatch` | Filters sex results with threshold 1.03e-10. |
| 8. Significant-k-mer filtering | `26_filter_sex_kmer_associations_strict_threshold.sbatch` | Filters sex results with the more stringent threshold 1e-30. |
| 8. Significant-k-mer filtering | `27_filter_sex_linear_model_associations.sbatch` | Keeps GEMMA association rows whose column 11 is <=1e-20. |
| 9. Map associated k-mers | `28_map_flower_associated_kmers.sbatch` | Finds reads containing significant flower k-mers, combines reads, then aligns them to the P. vera linear reference. |
| 9. Map associated k-mers | `29_map_leaf_associated_kmers.sbatch` | Performs the same read extraction and alignment for leaf k-mers. |
| 9. Map associated k-mers | `30_map_sex_associated_kmers.sbatch` | Performs the same read extraction and alignment for sex-associated k-mers. |
| 9. Map associated k-mers | `31_map_strict_threshold_sex_associated_kmers.sbatch` | Maps sex k-mers from the strict-threshold result set. |
| 9. Map associated k-mers | `32_map_sex_linear_model_associated_kmers.sbatch` | Maps sex k-mers selected from the GEMMA linear-model results. |
| Mapping summary | `33_summarize_sex_kmer_mapping_by_chromosome.sbatch` | Counts sex-association alignments by reference chromosome using PAF column 6. |
| Population summaries | `34_calculate_kmer_principal_components.sbatch` | Calculates 20 PLINK PCs for a separate, older Kmeria result location. |
| Population summaries | `35_estimate_admixture_strict25_kmer_genotypes.sbatch` | Runs ADMIXTURE K=11–20 on the strict25 dataset. |
| Population summaries | `36_calculate_strict25_kmer_pca_and_ibs.sbatch` | Calculates 20 PCs and an IBS distance matrix for the strict25 merged dataset. |
| Population summaries | `37_calculate_standard_kmer_ibs.sbatch` | Calculates IBS for the standard BIMBAM genotype set. |
| Population summaries | `38_calculate_strict_kmer_ibs.sbatch` | Calculates IBS for the strict BIMBAM genotype set. |
| Population summaries | `39_calculate_strict25_kmer_ibs.sbatch` | Calculates IBS for the strict25 BIMBAM genotype set. |

## How to run the staged workflow

### A. Generate and prepare k-mer genotypes

The manually staged route is:

1. `02_submit_kmer_count_jobs.sbatch` runs count batch scripts already present
   under `01_kmer_counts`.
2. `03_build_kmer_count_matrices.sbatch` builds matrices from those counts.
3. Choose one or more filtering branches: standard (step 4), strict (step 5),
   or strict25 (step 6). These labels distinguish the maximum k-mer abundance
   passed to Kmeria's `filter` command:

   | Branch | `kmeria filter -c` | Meaning |
   |---|---:|---|
   | Standard | 1000 | Maximum abundance threshold of 1,000 |
   | Strict | 250 | Maximum abundance threshold of 250 |
   | Strict25 | 25 | Maximum abundance threshold of 25 |

   In Kmeria, `-c`/`--max-abund` is the maximum k-mer abundance, not a minimum
   count or a percentage of samples. Thus `strict25` means a maximum abundance
   of 25; it does not mean a 25% sample-prevalence cutoff. The names are local
   labels for these three settings, not formal Kmeria filter modes.

   All three filter helpers otherwise use the same settings: input matrices
   from `02_kmer_matrices`, 32 threads, diploid ploidy (`-p 2`), missing-ratio
   threshold `-s 0.6`, compressed output, and the same depth file
   `filtered/depth_155Pistacia.tsv`. Each helper also compares the count-step
   and matrix-step sample-order files when both exist; a mismatch is reported
   as a warning, but the helper continues.

4. Convert the chosen matrix using the matching standard, strict, or strict25
   BIMBAM script (steps 7–9). The strict25 VCF conversion (step 10) is an
   additional branch for PLINK population summaries.

These are parallel sensitivity branches from the same unfiltered matrices;
they are not sequential passes over one another. Keep the matching
filter/format/association branch together when comparing results. The
Kmeria wrapper's `--min-abund` option used during counting is a separate
count-generation setting and should not be confused with the `-c` maximum
abundance filter described above.

### B. Association analyses

The standard, strict, and strict25 flower association scripts (steps 11–13)
use the corresponding BIMBAM datasets through their external `asso_job.sh`
helpers. Leaf and sex association scripts (steps 14–15) use separate
trait-specific helper directories. Step 16 is a distinct GEMMA linear model
for sex, not a Kmeria chunked-association run.

The three merge scripts (steps 17–19) combine the `.ps` output chunks for
flower, leaf, and sex into variant/p-value tables. The threshold scripts
(steps 20–22) call the shared R script
`01_Pvera/calc_gwas_threshold_new.R` with the parameters recorded in each
launcher.

### C. Filter significant associations and map them

Steps 23–26 call
`01_Pvera/filter_pvalues_on_a_threshold.R` to filter the flower, leaf, or sex
merged result tables. The sex scripts use 1.03e-10 and 1e-30 cutoffs.
Step 27 instead filters the GEMMA linear-model result directly with `awk`.
Its actual comparison is column 11 <=1e-20; the original comment in that
script mentions 1e-10, so the code and comment disagree.

Steps 28–32 convert significant-k-mer tables to FASTA, use `kmeria fkr` to
extract reads from paired raw FASTQs, concatenate the extracted read files,
and align them to `Pvera_Kerman_RefGen_v1.fasta` with minimap2. Step 33
summarizes the sex PAF alignments by chromosome.

### D. Population summaries

Steps 35–39 analyze k-mer-derived genotype datasets:

- Step 35 estimates ADMIXTURE proportions for K=11–20 on strict25 data.
- Step 36 calculates PCA and IBS from a strict25 merged dataset.
- Steps 37–39 calculate IBS for standard, strict, and strict25 datasets.

Step 34 is a separate PCA job pointing to an older `gwas/kmeria_gwas` output
location. Confirm that this dataset still exists and is the intended input
before using it.

## Alternative wrapper

`01_run_kmeria_end_to_end_workflow.sbatch` invokes the installed
`/home/plunarod/KMERIA/scripts/kmeria_wrapper.pl` with `--step all`. It requests
all Kmeria stages at once, uses k=31 and abundance 5–1000, and supplies sample,
depth, and flower-phenotype files. Treat this as a separate execution route:
do not assume it creates the same intermediate paths used by steps 2–39.

## External dependencies and assumptions

The staged launchers call cluster files that are not in this directory,
including:

- Generated `count_batch_*.sh`, `kctm_job.sh`, matrix `filter_job.sh`,
  BIMBAM `convert_job.sh`, `vcf2.sh`, and association `asso_job.sh` helpers.
- `01_Pvera/calc_gwas_threshold_new.R` and
  `01_Pvera/filter_pvalues_on_a_threshold.R`.
- Kmeria, PLINK/PLINK2, GEMMA, ADMIXTURE, minimap2, Perl, and R environments.
- Raw paired FASTQs, sample lists, phenotype/depth files, and the P. vera
  reference FASTA.

Paths are hard-coded to the original cluster filesystem. Many output folders
are expected to exist before submission. Verify the input and output paths on
the target system.

## Archived files

- `archive/admixture_strict25_resource_alternative.sbatch.save` is not an
  identical duplicate: it requests 120 hours, 128 CPUs, and 256 GB, while the
  active step 35 requests 240 hours, 64 CPUs, and 64 GB. It is retained as a
  historical resource configuration, not as a second workflow step.
- `archive/logs/plink_failed_attempt.log` records a PLINK run that exited with
  `--vcf only accepts 1 parameter`; it is preserved as a log, not an executable
  workflow step.
- The Beagle-imputed GBS script previously misplaced in this folder was
  removed at the user's request; it was unrelated to k-mer analysis.
