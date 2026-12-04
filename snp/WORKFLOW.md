# Pistacia population-analysis workflow

This guide organizes the non-k-mer scripts in this directory by their declared
inputs and outputs. It reconstructs a likely workflow; it is not a record of
the order jobs were actually submitted. Script paths are left unchanged.

## Main workflow: 155-sample VCF

### 1. VCF filtering and depth summaries

Start with `all_155samples_merged.vcf.gz`.

- `filtering_vcftools_155Pistacia.sbatch` runs the VCFtools filters and
  diagnostics, including a recoded filtered VCF. Its output prefix is
  `filtered/filtered`.
- `filtering_variant_depth.sbatch` produces a site-mean-depth summary from the
  original VCF using the same filter parameters. Treat this as a QC/summary
  run, not as a separate downstream filter.
- `calculate_variant_depth_from_integremma.sbatch` produces a site-mean-depth
  summary for the listed Integerrima samples. It is an optional,
  population-specific QC run.

The downstream scripts expect
`filtered/filtered_vcftools_155Pistacia.vcf`. Confirm that the filtered VCF
from step 1 is available under that name before proceeding.

### 2. PLINK conversion and core relatedness results

- `plink_vcf_to_pca_kinship_ibs_155WGS.sbatch` converts the filtered VCF to a
  PLINK bed/bim/fam dataset and calculates KING kinship, 20 PCs, and an IBS
  distance matrix.

This PLINK dataset is the common input for most 155-sample analyses below.
The PCA and IBS outputs are also inputs to the 155-sample LMM GWAS.

### 3. Analyses branching from the 155-sample PLINK dataset

These are independent branches once the PLINK files exist.

**Population structure**

- `admixture_vcftools_filtered_155Pistacia.sbatch` runs ADMIXTURE for K=1–15.

**Linkage disequilibrium**

- `plink_ld_filtered_155Pistacia.sbatch` uses the species lists in
  `ld/input` and a shared set of sampled SNPs.
- `plink_ld_filtered_155Pistacia_new_classification.sbatch` uses the
  alternative species lists in `ld_new_classification/input`.

These are alternative sample-classification runs, not sequential steps.

**Pairwise population differentiation**

- `plink_calculate_Fst_between_species.sbatch` uses the species lists in
  `ld/input`.
- `plink_calculate_Fst_between_species_new_classification.sbatch` uses the
  alternative lists in `ld_new_classification/input`.

Choose the version matching the population classification you intend to use.

**Per-population variant statistics**

- `plink_calculate_Fst_per_variant_new_classification2.sbatch` runs PLINK
  Hardy–Weinberg calculations for each population and calculates per-variant
  inbreeding F values.
- `plink_calculate_Fst_per_variant_new_classification2_tranform_to100kbwindow.sbatch`
  summarizes those per-variant F values into 100-kb windows. Run it after the
  per-variant script.

**Other summaries**

- `plink_calculate_heterozygosity.sbatch` calculates per-sample heterozygosity
  from the core PLINK dataset.
- `nucleotidediversity_thetaw_TajimaD.sbatch` calculates windowed pi,
  Watterson's theta, and Tajima's D using `species_samples_file`.
- `nucleotidediversity_TajimaD_new_classification.sbatch` calculates windowed
  pi and Tajima's D using `species_samples_file_new_classification`.
- `nucleotidediversity_TajimaD_new_classification2.sbatch` does the same with
  `species_samples_file_new_classification2`.

The three diversity scripts are alternatives for different sample
classifications; they are not successive steps.

### 4. 155-sample GWAS

Both scripts use the 155-sample PLINK dataset and phenotype file.

- `snp_gwas_LM_gemma_155Pistacia.sbatch` runs the uncorrected GEMMA linear
  model.
- `snp_gwas_LMM_ibs_PC1-3_gemma_155Pistacia.sbatch` runs the mixed model using
  the IBS matrix and PC covariates from step 2.

Run step 2 before the LMM. The phenotype file and trait column must match the
PLINK sample IDs and the intended trait.

### 5. Phylogeny

- `phylogeny_tree.sbatch` runs IQ-TREE on
  `fasttree/filtered_155Pistacia.phy`.

No active script in this directory creates that PHYLIP input. Prepare or locate
it before running this step. `phylogeny_tree.sbatch.save` is a saved
alternative, not part of the active sequence.

### 6. SMC++ demographic inference

Run these in order:

1. `smc++_00.sbatch` normalizes chromosome labels and creates the fixed,
   bgzipped VCF.
2. `smc++_01.sbatch` converts that VCF into per-chromosome, per-population
   SMC files.
3. `smc++_02.sbatch` estimates a demographic model for each population.
4. `smc++_03.sbatch` plots the final model JSON files.

## Set aside for now

These are excluded from the workflow because they are k-mer-related by name or
input path:

- `admixture_kmer_strict25_155Pistacia.sbatch`
- `plink_bed_to_pca_ibs.sbatch`
- `plink_ibs_kmeria_155Pistacia.sbatch`

`admixture_kmer_strict25_155Pistacia.sbatch.save` is a saved copy and is also
excluded.

## Execution notes

- The order above is based on script paths and declared inputs/outputs, not
  SLURM submission timestamps.
- The scripts use cluster-specific absolute paths. Keep running them from the
  intended cluster environment and verify the referenced inputs are present.
- Population-list directories (`ld/input`, `ld_new_classification/input`,
  `filtered/species_samples_file*`) and phenotype files are required inputs;
  they are not generated by these scripts.
- Files ending in `.save` are retained as reference copies, not active steps.
