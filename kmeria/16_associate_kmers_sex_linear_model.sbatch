#!/bin/bash -l
#SBATCH -J kmeria_05
#SBATCH --output=kmeria_05-%j.output
#SBATCH --error=kmeria_05-%j.error
#SBATCH -t 240:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=500G

#Remember to run this in the output directory, as it produces a lot of output files where you run it
set -euo pipefail

echo "Starting at: $(date)"

B=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/04_bimbam_strict25/vcf/merged_all
P=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/snp_gwas/input/phenotype_155Pistacia.txt

#-n selects the column of phenotype to analyze
gemma -bfile $B \
      -p $P \
      -n 3 \
      -lm 1 \
      -o LM_kmer_gwas_sex_155Pistacia

echo "kmeria 05 finished at: $(date)"
