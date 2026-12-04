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
# Input BED prefix
B=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/pca_and_kinship/input/filtered_vcftools_155Pistacia

# Output directory
O=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/fst_new_classification2

# Species sample files (one column IID)
S=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/species_samples_file_new_classification2

# Working folders
KEEP_DIR=$O/keep_format
HWE_DIR=$O/hwe_files
F_DIR=$O/variant_F_per_species

echo "Step 1: Preparing keep files with FID=0"

for f in $S/*_samples.txt
do
species=$(basename $f _samples.txt)
echo " Processing $species"

# Remove ^M and set FID=0
awk '{gsub(/\r/,""); print 0, $1}' $f > $KEEP_DIR/${species}.keep

n=$(wc -l < $KEEP_DIR/${species}.keep)
echo "    Samples in list: $n"

done

echo "Step 2: Run PLINK Hardy-Weinberg per species"

for keep in $KEEP_DIR/*.keep
do
species=$(basename $keep .keep)
plink --bfile $B \
      --keep $keep \
      --hardy \
      --out $HWE_DIR/${species}

done

echo "Step 3: Calculate per-variant inbreeding coefficient (F)"

# F = 1 - O(HET) / E(HET)

for hwe in $HWE_DIR/*.hwe
do
    species=$(basename $hwe .hwe)
    echo "  Calculating F for $species"

    awk 'BEGIN{OFS="\t"; print "CHR","SNP","F"}
    NR>1 {
        expH = $8 + 0      # force numeric
        obsH = $7 + 0      # force numeric
        if (expH > 0) {
            F = 1 - (obsH / expH)
        } else {
            F = "NA"
        }
        print $1,$2,F
    }' "$hwe" > "$F_DIR/${species}_variantF.txt"
done

echo "Done!"


echo "Fst finished at: $(date)"
