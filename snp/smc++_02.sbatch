#!/bin/bash -l
#SBATCH -J smc_02
#SBATCH --output=smc_02-%j.output
#SBATCH --error=smc_02-%j.error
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

SMC_DIR="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/smc++/01_smc"
OUT_DIR="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/smc++/02_estimate"


# List of populations based on your filenames

for pop in atlantica chinensis integerrima texana vera
do
smc++ estimate \
    1e-8 \
    --polarization-error 0.5 \
    ${SMC_DIR}/chr*_${pop}.smc.gz \
    -o ${OUT_DIR}/${pop}

done

echo "smc estimate finished at: $(date)"
