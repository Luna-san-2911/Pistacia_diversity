#!/bin/bash -l
#SBATCH -J kmeria_ibs
#SBATCH --output=kmeria_ibs-%j.output
#SBATCH --error=kmeria_ibs-%j.error
#SBATCH -t 120:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=64G

set -euo pipefail

echo "Running on host: $(hostname)"
echo "Starting at: $(date)"

OO=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/04_bimbam_strict25/sampling
OOO=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/kmeria/05_association_strict25/kinship

plink --bfile $OO \
       --distance square ibs \
       --out $OOO/ibs_kmeria25threshold_155Pistacia

echo "kmeria-ibs finished at: $(date)"
