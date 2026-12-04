#!/bin/bash -l
#SBATCH -J kinship_pca_ibs
#SBATCH --output=kinship_pca_ibs-%j.output
#SBATCH --error=kinship_pca_ibs-%j.error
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

V=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/filtered_vcftools_155Pistacia.vcf
O=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input
OO=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input/filtered_vcftools_155Pistacia
OOO=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/output

plink2 --vcf $V \
       --vcf-half-call m \
       --make-bed \
       --max-alleles 2 \
       --threads 32 \
       --out $O/filtered_vcftools_155Pistacia

plink2 --bfile $OO \
      --make-king-table \
      --threads 32 \
      --out $OOO/kinship_filtered_vcftools_155Pistacia

plink2 --bfile $OO \
      --pca 20 \
      --out $OOO/pca_filtered_vcftools_155Pistacia

plink --bfile $OO \
       --distance square ibs \
       --out $OOO/ibs_filtered_vcftools_155Pistacia


echo "kinship-pca-ibs finished at: $(date)"
