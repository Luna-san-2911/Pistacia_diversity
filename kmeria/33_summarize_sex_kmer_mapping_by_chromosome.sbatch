#!/bin/bash -l
#SBATCH -J kmeria_gwas
#SBATCH --output=kmeria_gwas-%j.output
#SBATCH --error=kmeria_gwas-%j.error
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

awk -F'\t' '{count[$6]++} END {for (c in count) print c, count[c]}' /group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/07_map_kmer_to_linear_genome_sex/trait_aln.paf 

echo "kmeria finished at: $(date)"
