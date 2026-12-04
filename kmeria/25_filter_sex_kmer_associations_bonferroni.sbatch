#!/bin/bash -l
#SBATCH -J kmeria_08_sex
#SBATCH --output=kmeria_08_sex-%j.output
#SBATCH --error=kmeria_08_sex-%j.error
#SBATCH -t 240:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32
#SBATCH --mem=128G

set -euo pipefail

echo "Starting at: $(date)"

Rscript /home/plunarod/pistachio/code/01_Pvera/filter_pvalues_on_a_threshold.R \
 /group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/05_association_sex/all_kmer_chunks_variant_and_pvalue.txt \
 /group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/06_pvalues_thresholds_sex/kmer_gwas_pvalue_filtered_bonferroni_threshold \
 32 \
 1.03e-10

echo "Kmeria 08_sex finished at: $(date)"
