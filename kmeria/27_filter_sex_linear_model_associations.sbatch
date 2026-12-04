#!/bin/bash -l
#SBATCH -J kmeria_08
#SBATCH --output=kmeria_08-%j.output
#SBATCH --error=kmeria_08-%j.error
#SBATCH -t 240:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=128G

set -euo pipefail

echo "Starting at: $(date)"
input="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/05_association_linear_model_strict25_sex/output/LM_kmer_gwas_sex_155Pistacia.assoc.txt"
output="${input%.txt}_filtered.txt"

# Filter rows where column 11 <= 1e-10
awk '$11 <= 1e-20' "$input" > "$output"

echo "Filtered file created: $output"
