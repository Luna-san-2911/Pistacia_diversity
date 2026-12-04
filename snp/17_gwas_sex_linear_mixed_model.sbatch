#!/bin/bash -l
#SBATCH -J snp_gwas_LMM_withPCA
#SBATCH --output=snp_gwas_LMM_withPCA-%j.output
#SBATCH --error=snp_gwas_LMM_withPCA-%j.error
#SBATCH -t 120:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=128G

set -euo pipefail

echo "Running on host: $(hostname)"
echo "Starting at: $(date)"

B=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input/filtered_vcftools_155Pistacia
P=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/snp_gwas/input/phenotype_155Pistacia.txt
K=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/output/ibs_filtered_vcftools_155Pistacia.mibs
C=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/output/pc1-3_filtered_vcftools_155Pistacia.eigenvec

gemma -bfile $B \
      -p $P \
      -n 3 \
      -k $K \
      -c $C \
      -lmm 1 \
      -o LMM_with_ibs_and_pc1-3_gwas_sex_155Pistacia

echo "snp_gwas_LMM finished at: $(date)"
