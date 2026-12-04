#!/bin/bash -l
#SBATCH -J admixture_kmer_155Pistacia
#SBATCH --output=admixture_kmer_155Pistacia-%j.output
#SBATCH --error=admixture_kmer_155Pistacia-%j.error
#SBATCH -t 240:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=64
#SBATCH --mem=64G

set -euo pipefail

echo "Running on host: $(hostname)"
echo "Starting at: $(date)"

I=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/04_bimbam_strict25/sampling.bed
O=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/admixture_strict25

for K in {11..20}; do
    echo "Running ADMIXTURE for K=$K"
    admixture  --cv=$K $I $K -j128 | tee $O/admixture_kmer_strict25_155Pistacia__K${K}.out
done

echo "ADMIXTURE finished at: $(date)"

echo "Finished at: $(date)"
