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

dir="/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/fst_new_classification2/variant_F_per_species"

for f in "$dir"/*.txt; do
    base=$(basename "$f" .txt)
    out="$dir/${base}_100kb_windows.txt"

    awk 'BEGIN{OFS="\t"}
    NR==1{next}   # skip header
    {
        if($3=="NA" || $3=="") next

        split($2,a,"_")
        pos=a[2]
        win=int(pos/100000)

        key=$1 FS win
        sum[key]+=$3
        n[key]++
    }
    END{
        print "CHR","WIN_START","WIN_END","MEAN_F","N_SNP"
        for(k in sum){
            split(k,b,FS)
            start=b[2]*100000
            end=start+99999
            mean=sum[k]/n[k]
            printf "%s\t%d\t%d\t%.6f\t%d\n", b[1], start, end, mean, n[k]
        }
    }' "$f" | sort -k1,1n -k2,2n > "$out"

    echo "Done: $out"
done


echo "Fst finished at: $(date)"
