#!/bin/bash -l
#SBATCH -J smc_01
#SBATCH --output=smc_01-%j.output
#SBATCH --error=smc_01-%j.error
#SBATCH -t 240:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=256G

set -euo pipefail

echo "Running on host: $(hostname)"
echo "Starting at: $(date)"

#FIRST
#Activate the smc++ environment with smc++ and bcftools installed

# Script: smc_vcf2smc_all.sh
# Purpose: Run smc++ vcf2smc for all chromosomes & 5 populations

# Paths
VCF=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/filtered_vcftools_155Pistacia.fixed.all.vcf.gz
OUT_DIR=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/smc++/01_smc

# Define populations

POPS=(
"chinensis:DPIS183,DPIS121,DPIS186,PI29476,DPIS185,PI121776,DPIS129,DPIS122"
"integerrima:PI246338,DPIS353,DPIS352,DPIS351"
"atlantica:DPIS21,DPIS22,DPIS23,PI86816,DPIS57,DPIS8,DPIS58,DPIS64,DPIS7,DPIS63"
"vera:PI151345,DPIS175,DPIS257,DPIS245,DPIS346,DPIS264,DPIS142,DPIS137,DPIS252,DPIS159"
"texana:DPIS295,DPIS292,DPIS293,DPIS350,DPIS296,DPIS297_1"
)

# Extract chromosome names directly from the VCF header
CHROMOS=$(printf "chr%s " {1..15})


# Loop over chromosomes & populations

for CHR in $CHROMOS; do
    for POP in "${POPS[@]}"; do
        OUT_FILE=${OUT_DIR}/${CHR}_$(echo $POP | cut -d':' -f1).smc.gz

        echo "Processing chromosome $CHR, population $(echo $POP | cut -d':' -f1)"

        smc++ vcf2smc \
            ${VCF} \
            ${OUT_FILE} \
            ${CHR} \
            ${POP}
    done
done

echo "smc finished at: $(date)"
