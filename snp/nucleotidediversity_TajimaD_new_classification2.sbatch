#!/bin/bash -l
#SBATCH -J diversity_parameters
#SBATCH --output=diversity_parameters-%j.output
#SBATCH --error=diversity_parameters-%j.error
#SBATCH -t 120:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=128G

set -euo pipefail
echo "Starting at: $(date)"

VCF="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/filtered_vcftools_155Pistacia.vcf"
SAMPLEDIR="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/species_samples_file_new_classification2"
OUTDIR="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/nucleotidedivertisy_TajimaD_new_classification2"
WIN=100000   # 100 kb windows

for s in "${SAMPLEDIR}"/*.txt; do
  sp=$(basename "$s" .txt)
  prefix="${OUTDIR}/${sp}"

  echo "==> Processing ${sp}"

  # nucleotide diversity (pi)
  vcftools --vcf "$VCF" --keep "$s" \
    --window-pi $WIN --out "${prefix}.pi"

  # Tajima’s D
  vcftools --vcf "$VCF" --keep "$s" \
    --TajimaD $WIN --out "${prefix}.tajimaD"
done

echo "Diversity parameters finished at: $(date)"
