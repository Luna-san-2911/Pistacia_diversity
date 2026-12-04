#!/bin/bash -l
#SBATCH -J snp_gwas_LM
#SBATCH --output=snp_gwas_LM-%j.output
#SBATCH --error=snp_gwas_LM-%j.error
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

#B is the path to your .bed .bim .fam files, however you don't have to specify the .bed
#P is your phenotype file, it should have the samples in the same order ans same ID as your .fam file
# with -n you select the column of the phenotype you want to analyze in your phenotype file
# with -lm you are running a linear model, 1 is for the pwald method, it is the standard
# -o behaved kinda weird caus it created an output/ directory in the directory that you submit this job ans inside it creates 2 files with the prefix I specified after -o . The .assoc file is the one you need for later plotting a manhattan plot

B=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input/filtered_vcftools_155Pistacia
P=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/snp_gwas/input/phenotype_155Pistacia.txt

#-n selects the column of phenotype to analyze
gemma -bfile $B \
      -p $P \
      -n 3 \
      -lm 1 \
      -o LM_gwas_sex_filtered_155Pistacia


echo "snp_gwas_LMM finished at: $(date)"
