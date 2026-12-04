#!/bin/bash -l
#SBATCH -J smc_01
#SBATCH --output=smc_01-%j.output
#SBATCH --error=smc_01-%j.error
#SBATCH -t 240:00:00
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

#FIRST
#Activate the smc++ environment with smc++ and bcftools installed

# Paths
VCF=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/filtered_vcftools_155Pistacia.vcf.gz
FIXED_VCF=/group/gmonroegrp2/chaehee/Pablo/pistachio_pop_analysis/02_Pistacia_all/filtered/filtered_vcftools_155Pistacia.fixed.all.vcf.gz

# Unzip, replace all ChrXX with chrX everywhere, compress
zcat ${VCF} | awk '
BEGIN {
    for(i=1;i<=15;i++){
        old="Chr" sprintf("%02d",i)
        new="chr" i
        map[old]=new
    }
}
{
    line=$0
    for(old in map) gsub(old,map[old],line)
    print line
}
' | bgzip -c > ${FIXED_VCF}

# Index the new VCF
tabix -p vcf ${FIXED_VCF}

echo "Fixed VCF (all occurrences replaced) ready: ${FIXED_VCF}"


echo "smc finished at: $(date)"
