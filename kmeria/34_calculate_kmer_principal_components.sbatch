#!/bin/bash -l
#SBATCH -J kmeria_20pca
#SBATCH --output=kmeria_20pca-%j.output
#SBATCH --error=kmeria_20pca-%j.error
#SBATCH -t 240:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=64G

set -euo pipefail


plink --bfile /group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/gwas/kmeria_gwas/output/kmeria_results/04_bimbam/sampling \
    --allow-extra-chr \
    --allow-no-sex \
    --pca 20 \
    --out /group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/gwas/kmeria_gwas/output/kmeria_results/05_association_leaf/pca/samplPCA


echo "kmeria 20pca finished at: $(date)"
