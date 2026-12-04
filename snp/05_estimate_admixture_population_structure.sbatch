#!/bin/bash -l
#SBATCH -J admixture_155Pistacia
#SBATCH --output=admixture_155Pistacia-%j.output
#SBATCH --error=admixture_155Pistacia-%j.error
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

I=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input/filtered_vcftools_155Pistacia.bed
O=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/admixture

for K in {1..15}; do
    echo "Running ADMIXTURE for K=$K"
    admixture  --cv=$K $I $K -j32 | tee $O/admixture_filtered_155Pistacia__K${K}.out
done

echo "ADMIXTURE finished at: $(date)"

echo "Finished at: $(date)"
