#!/bin/bash -l
#SBATCH -J phylogeny
#SBATCH --output=phylogeny-%j.output
#SBATCH --error=phylogeny-%j.error
#SBATCH -t 240:00:00
#SBATCH --partition=bmh
#SBATCH --mail-type=ALL
#SBATCH --mail-user=plunarodriguez@ucdavis.edu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=128
#SBATCH --mem=400G

set -euo pipefail

echo "Running on host: $(hostname)"
echo "Starting at: $(date)"

#FIRST
#Create a .phy file using plink

iqtree \
  -s /group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/fasttree/filtered_155Pistacia.phy \
  -m GTR+G \
  -B 1000 \
  --alrt 1000 \
  -nt 128

echo "Phylogeny finished at: $(date)"
