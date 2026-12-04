#!/bin/bash -l
#SBATCH -J Fst
#SBATCH --output=Fst-%j.output
#SBATCH --error=Fst-%j.error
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

# =========================
# User paths
# =========================
BFILE="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input/filtered_vcftools_155Pistacia"
SPECIES_DIR="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/ld_new_classification/input"
OUTDIR="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/fst_new_classification"

mkdir -p "$OUTDIR"

# =========================
# Collect species files
# =========================
shopt -s nullglob
species_files=("$SPECIES_DIR"/*.txt)

if [ ${#species_files[@]} -lt 2 ]; then
  echo "ERROR: Found fewer than 2 species files in: $SPECIES_DIR"
  exit 1
fi

echo "Found ${#species_files[@]} species files."

# =========================
# Pairwise FST
# =========================
for ((i=0; i<${#species_files[@]}; i++)); do
  for ((j=i+1; j<${#species_files[@]}; j++)); do

    sp1_file="${species_files[$i]}"
    sp2_file="${species_files[$j]}"

    sp1=$(basename "$sp1_file" .txt)
    sp2=$(basename "$sp2_file" .txt)
    pair="${sp1}_vs_${sp2}"

    echo "============================================================"
    echo "Running: $pair"
    echo "  pop1: $sp1_file"
    echo "  pop2: $sp2_file"

    clus="$OUTDIR/${pair}.clusters"

    # Create cluster file: FID IID SPECIES
    # - strips CR (\r) to remove ^M
    # - ignores blank lines
    # - requires at least 2 fields
    awk -v sp="$sp1" 'BEGIN{OFS="\t"}
      { sub(/\r$/, "", $0) }
      NF>=2 && $1!="" && $2!="" { print $1, $2, sp }
    ' "$sp1_file" > "$clus"

    awk -v sp="$sp2" 'BEGIN{OFS="\t"}
      { sub(/\r$/, "", $0) }
      NF>=2 && $1!="" && $2!="" { print $1, $2, sp }
    ' "$sp2_file" >> "$clus"

    # Validate cluster file: every line must have exactly 3 fields
    if ! awk 'NF!=3{print "BAD LINE:", NR, $0; bad=1} END{exit bad}' "$clus"; then
      echo "ERROR: cluster file malformed: $clus"
      exit 1
    fi

    # Run PLINK FST (NO output redirection)
    plink --bfile "$BFILE" \
          --within "$clus" \
          --fst \
          --out "$OUTDIR/$pair" \
          --allow-extra-chr

  done
done

# =========================
# Summarize results
# =========================
summary="$OUTDIR/fst_summary.tsv"
echo -e "species1\tspecies2\tfst_non_nan_mean" > "$summary"

for f in "$OUTDIR"/*_vs_*.fst; do
  base=$(basename "$f" .fst)
  sp1=${base%%_vs_*}
  sp2=${base##*_vs_}

  fst=$(awk 'NR>1 && $NF!="nan" {sum+=$NF; n++}
             END{if(n>0) printf "%.6f", sum/n; else print "NA"}' "$f")

  echo -e "${sp1}\t${sp2}\t${fst}" >> "$summary"
done


echo "Fst finished at: $(date)"
