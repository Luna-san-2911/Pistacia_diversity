#!/bin/bash -l
#SBATCH -J het
#SBATCH --output=het-%j.output
#SBATCH --error=het-%j.error
#SBATCH -t 120:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=128G

set -euo pipefail

echo "Running on host: $(hostname)"
echo "Starting at: $(date)"

B=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input/filtered_vcftools_155Pistacia
O=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered

plink --bfile $B \
      --het \
      --out $O/heterozygosity_filtered_155Pistacia


echo "kinship finished at: $(date)"
