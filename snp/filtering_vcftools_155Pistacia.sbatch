#!/bin/bash -l
#SBATCH -J vcffiltering
#SBATCH --output=vcffiltering-%j.output
#SBATCH --error=vcffiltering-%j.error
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

VCF=/group/gmonroegrp2/chaehee/Pablo/pistachio/vcf/all_155samples_merged.vcf.gz
OUT=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/filtered
PARAMS="--gzvcf $VCF --out $OUT --maf 0.05 --max-missing 0.2 --minQ 20 --minGQ 20"

vcftools $PARAMS --depth
vcftools $PARAMS --site-mean-depth
vcftools $PARAMS --missing-indv
vcftools $PARAMS --missing-site
vcftools $PARAMS --kept-sites
vcftools $PARAMS --removed-sites
vcftools $PARAMS --recode

echo "Finished at: $(date)"

