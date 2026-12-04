#!/bin/bash -l
#SBATCH -J pca_ibs
#SBATCH --output=pca_ibs-%j.output
#SBATCH --error=pca_ibs-%j.error
#SBATCH -t 120:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32
#SBATCH --mem=256G

set -euo pipefail

echo "Running on host: $(hostname)"
echo "Starting at: $(date)"

OO=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/04_bimbam_strict25/vcf/merged_all
OOO=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/04_bimbam_strict25/vcf

plink2 --bfile $OO \
      --pca 20 \
      --out $OOO/pca_merged_all_kmeria_155Pistacia

plink --bfile $OO \
       --distance square ibs \
       --out $OOO/ibs_merged_all_kmeria_155Pistacia


echo "pca-ibs finished at: $(date)"
