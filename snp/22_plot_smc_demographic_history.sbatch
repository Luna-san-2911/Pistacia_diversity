#!/bin/bash -l
#SBATCH -J smc_03
#SBATCH --output=smc_03-%j.output
#SBATCH --error=smc_03-%j.error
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

SMC_DIR="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/smc++/02_estimate"
OUT_DIR="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/smc++/03_plot"

smc++ plot $OUT_DIR/smc++_plot.pdf \
           $SMC_DIR/atlantica/model.final.json \
           $SMC_DIR/chinensis/model.final.json \
           $SMC_DIR/integerrima/model.final.json \
           $SMC_DIR/texana/model.final.json \
           $SMC_DIR/vera/model.final.json \
           -g 10 \
           -c

echo "smc estimate finished at: $(date)"
