#!/bin/bash -l
#SBATCH -J variant_depth_integerrimas
#SBATCH --output=variant_depth_integerrimas-%j.output
#SBATCH --error=variant_depth_integerrimas-%j.error
#SBATCH -t 120:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=32G

set -euo pipefail

echo "Running on host: $(hostname)"
echo "Starting at: $(date)"

VCF=/group/gmonroegrp2/chaehee/Pablo/pistachio/vcf/all_155samples_merged.vcf.gz
OUT=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/filtered_integerrimas
PARAMS="--gzvcf $VCF --out $OUT --maf 0.05 --max-missing 0.2 --minQ 20 --minGQ 20"

vcftools $PARAMS --site-mean-depth \
                 --keep /group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/integerrimas_samples.txt


echo "Finished at: $(date)"

