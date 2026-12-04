#!/bin/bash -l
#SBATCH -J LD
#SBATCH --output=LD-%j.output
#SBATCH --error=LD-%j.error
#SBATCH -t 23:00:00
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

# Paths
BFILE=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input/filtered_vcftools_155Pistacia
KEEPDIR=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/ld/input
OUTDIR=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/ld/output

# 1) Pick 50,000 SNPs once and save snplist
echo "Selecting 50,000 SNPs for all species..."
plink --bfile ${BFILE} \
      --thin-count 500000 \
      --write-snplist \
      --out ${OUTDIR}/common_500k

SNPLIST=${OUTDIR}/common_500k.snplist

# 2) Run LD per species using the same SNPs
for KEEP in ${KEEPDIR}/*.txt; do
    SPECIES=$(basename ${KEEP} .txt)
    echo "Running LD for ${SPECIES} ..."

    plink --bfile ${BFILE} \
          --keep ${KEEP} \
          --extract ${SNPLIST} \
          --r2 \
          --ld-window-r2 0 \
          --ld-window 99999 \
          --ld-window-kb 100 \
          --out ${OUTDIR}/LD_${SPECIES}
done

echo "Finished at: $(date)"

