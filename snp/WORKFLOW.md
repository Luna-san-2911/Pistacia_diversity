# Pistacia SNP population-analysis workflow

This directory contains 22 numbered, non-k-mer SLURM scripts for SNP-based
population analyses. The sequence numbers describe a practical grouping of
the analyses based on their declared inputs and outputs; they do not prove the
historical submission order. Several analyses are independent branches.

The scripts use cluster-specific absolute paths. Confirm that inputs,
directories, sample lists, and phenotype files exist on the cluster before
submitting jobs.

## At a glance

| Stage | Script | Purpose |
|---|---|---|
| VCF preparation and QC | `01_filter_155_sample_vcf.sbatch` | Filter the merged 155-sample VCF and produce VCFtools QC summaries. |
| VCF preparation and QC | `02_summarize_site_depth_all_samples.sbatch` | Calculate site mean depth across the original sample set. |
| VCF preparation and QC | `03_summarize_integerrima_site_depth.sbatch` | Calculate site mean depth for the Integerrima sample subset. |
| Genotype foundation | `04_convert_filtered_vcf_to_plink_and_calculate_structure.sbatch` | Convert filtered SNPs to PLINK and compute KING kinship, PCA, and IBS. |
| Population structure | `05_estimate_admixture_population_structure.sbatch` | Run ADMIXTURE for K=1–15 on the 155-sample PLINK dataset. |
| Linkage disequilibrium | `06_estimate_ld_shared_variant_subset.sbatch` | Estimate per-population LD using a shared thinned SNP set. |
| Linkage disequilibrium | `07_estimate_population_specific_ld_revised_groups.sbatch` | Estimate LD using a thinned SNP set for each revised population group. |
| Population differentiation | `08_calculate_pairwise_fst_original_groups.sbatch` | Calculate pairwise FST using the original population lists. |
| Population differentiation | `09_calculate_pairwise_fst_revised_groups.sbatch` | Calculate pairwise FST using the revised population lists. |
| Inbreeding | `10_calculate_population_variant_inbreeding.sbatch` | Calculate per-variant inbreeding coefficients by revised population. |
| Inbreeding | `11_summarize_inbreeding_in_100kb_windows.sbatch` | Summarize per-variant inbreeding coefficients in 100-kb windows. |
| Genotype summaries | `12_calculate_sample_heterozygosity.sbatch` | Calculate per-sample heterozygosity from the PLINK dataset. |
| Nucleotide diversity | `13_calculate_population_diversity_pi_theta_tajimad_original_groups.sbatch` | Calculate windowed pi, Watterson's theta, and Tajima's D. |
| Nucleotide diversity | `14_calculate_population_diversity_pi_tajimad_revised_groups.sbatch` | Calculate windowed pi and Tajima's D for revised population lists. |
| Nucleotide diversity | `15_calculate_population_diversity_pi_tajimad_revised_groups_v2.sbatch` | Repeat pi and Tajima's D using the second revised classification. |
| Association | `16_gwas_sex_linear_model.sbatch` | Run GEMMA linear-model association for phenotype column 3. |
| Association | `17_gwas_sex_linear_mixed_model.sbatch` | Run GEMMA mixed-model association with IBS and PC covariates. |
| Phylogeny | `18_infer_maximum_likelihood_phylogeny_iqtree.sbatch` | Infer a maximum-likelihood tree with IQ-TREE from a prepared PHYLIP alignment. |
| Demographic history | `19_prepare_smc_vcf_chromosome_names.sbatch` | Normalize chromosome labels and create an indexed VCF for SMC++. |
| Demographic history | `20_generate_smc_inputs.sbatch` | Convert the normalized VCF into per-chromosome, per-population SMC files. |
| Demographic history | `21_estimate_demographic_history_smc.sbatch` | Estimate demographic histories for five populations. |
| Demographic history | `22_plot_smc_demographic_history.sbatch` | Plot the estimated population histories. |

## Recommended run order and dependencies

### 1. Filter and inspect the source VCF

Start with `all_155samples_merged.vcf.gz`.

1. Run `01_filter_155_sample_vcf.sbatch`. It requests MAF ≥ 0.05, maximum
   missingness 0.2, minimum site quality 20, and minimum genotype quality 20.
   It also requests depth, site-mean-depth, missingness, kept/removed-site,
   and recoded-VCF outputs.
2. `02_summarize_site_depth_all_samples.sbatch` is a separate site-mean-depth
   QC run on the original VCF using the same filter parameters.
3. `03_summarize_integerrima_site_depth.sbatch` is an optional,
   population-specific depth summary, using
   `filtered/integerrimas_samples.txt`.

The later analyses refer to
`filtered/filtered_vcftools_155Pistacia.vcf`. VCFtools normally names the
recode output from prefix `filtered/filtered` as `filtered.recode.vcf`.
Check which filename was produced and make the downstream input path agree
with it before proceeding; these scripts do not rename the recoded VCF.

### 2. Create the shared PLINK genotype dataset

Run `04_convert_filtered_vcf_to_plink_and_calculate_structure.sbatch` after
the filtered VCF is available. It converts the filtered VCF to BED/BIM/FAM,
then calculates KING kinship, 20 principal components, and a square IBS
distance matrix.

The resulting PLINK dataset is used by ADMIXTURE, LD, FST, inbreeding,
heterozygosity, and GWAS scripts. The LMM also needs its IBS matrix and PC
covariates.

### 3. Independent population-analysis branches

These analyses can be run after the PLINK files exist. Select the population
classification appropriate for the question; original and revised group
definitions are alternatives, not successive versions of the same run.

**Population structure**

- `05_estimate_admixture_population_structure.sbatch` runs ADMIXTURE for
  K=1–15. Its input is the BED file from stage 4.

**Linkage disequilibrium**

- `06_estimate_ld_shared_variant_subset.sbatch` selects one SNP subset and
  reuses it across the species lists in `ld/input`.
- `07_estimate_population_specific_ld_revised_groups.sbatch` instead thins
  variants for each population list in `ld_new_classification/input`.

**Pairwise population differentiation**

- `08_calculate_pairwise_fst_original_groups.sbatch` compares every pair of
  populations listed in `ld/input`.
- `09_calculate_pairwise_fst_revised_groups.sbatch` does the same with
  `ld_new_classification/input`.

**Per-variant inbreeding**

1. `10_calculate_population_variant_inbreeding.sbatch` uses the
   `species_samples_file_new_classification2` lists to run PLINK Hardy-Weinberg
   calculations and derive per-variant F values.
2. `11_summarize_inbreeding_in_100kb_windows.sbatch` aggregates those values
   into 100-kb windows. Run it after stage 10.

**Other genotype summaries**

- `12_calculate_sample_heterozygosity.sbatch` calculates PLINK per-sample
  heterozygosity from the shared genotype dataset.

**Nucleotide diversity**

- `13_calculate_population_diversity_pi_theta_tajimad_original_groups.sbatch`
  uses `species_samples_file` and calculates windowed pi, theta, and Tajima's
  D.
- `14_calculate_population_diversity_pi_tajimad_revised_groups.sbatch` uses
  `species_samples_file_new_classification` and calculates pi and Tajima's D.
- `15_calculate_population_diversity_pi_tajimad_revised_groups_v2.sbatch` uses
  `species_samples_file_new_classification2` and calculates pi and Tajima's D.

Each diversity script uses 100-kb windows. These scripts use the filtered VCF
directly and do not depend on the PLINK conversion.

### 4. GWAS

Both GWAS scripts use the 155-sample PLINK dataset and
`snp_gwas/input/phenotype_155Pistacia.txt`.

- `16_gwas_sex_linear_model.sbatch` runs GEMMA's uncorrected linear model for
  phenotype column 3.
- `17_gwas_sex_linear_mixed_model.sbatch` runs GEMMA's mixed model for the same
  phenotype column, using the IBS matrix and PC covariates from stage 4.

Check that phenotype IDs and ordering match the genotype data. The LMM
requires the referenced IBS and PC-covariate files to exist.

### 5. Phylogeny

`18_infer_maximum_likelihood_phylogeny_iqtree.sbatch` runs IQ-TREE with a
GTR+G model, 1,000 ultrafast bootstrap replicates, and 1,000 SH-aLRT
replicates. Its input is the pre-existing
`fasttree/filtered_155Pistacia.phy`; no active script in this directory
creates that alignment.

### 6. SMC++ demographic inference

Run the SMC++ scripts in order:

1. `19_prepare_smc_vcf_chromosome_names.sbatch` changes chromosome labels from
   `Chr01`–`Chr15` to `chr1`–`chr15`, bgzip-compresses the VCF, and indexes it.
2. `20_generate_smc_inputs.sbatch` uses the fixed VCF and hard-coded sample
   lists to create SMC files for 15 chromosomes and five populations.
3. `21_estimate_demographic_history_smc.sbatch` estimates a model for each
   population using mutation rate `1e-8` and polarization error `0.5`.
4. `22_plot_smc_demographic_history.sbatch` plots the five final model JSON
   files, using generation time 10.

## Inputs that must be supplied separately

The scripts rely on files and directories not created in this workflow:

- The merged and filtered VCFs, plus the filtered VCF filename expected by
  downstream scripts.
- Population sample lists under `ld/input`,
  `ld_new_classification/input`, and
  `filtered/species_samples_file*`.
- The Integerrima sample list, phenotype file, and GEMMA covariate files.
- The PHYLIP alignment for IQ-TREE.
- Cluster software environments containing VCFtools, PLINK/PLINK2, ADMIXTURE,
  GEMMA, IQ-TREE, and SMC++ tools.

Some output directories are assumed to exist before the scripts run. Confirm
those directories and the hard-coded cluster paths on the execution system.

## Archived and out-of-scope scripts

- K-mer scripts are kept in the sibling [`../kmeria/`](../kmeria/) directory
  and are not part of this SNP workflow.
- `archive/legacy_plink2_phylip_export.sbatch.save` is a distinct saved
  alternative that attempts VCF-to-PHYLIP conversion. It is not identical to
  the active IQ-TREE script and is not included in the numbered run sequence.
