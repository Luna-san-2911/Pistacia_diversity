# Pistacia Diversity

Population-genomic analyses of *Pistacia* using SNP and k-mer variation.

## Workflows

- **SNP analyses** — filtering, population structure, diversity, differentiation,
  association, phylogeny, and demographic inference. See [`snp/WORKFLOW.md`](snp/WORKFLOW.md).
- **K-mer analyses** — k-mer matrix filtering, trait association, significant-k-mer
  mapping, and genotype summaries. See [`kmeria/WORKFLOW.md`](kmeria/WORKFLOW.md).

The k-mer filtering branches use maximum abundance thresholds of **1,000**
(standard), **250** (strict), and **25** (strict25).

## Reproducibility

This repository contains SLURM scripts and workflow notes, not the underlying
genomic data. Scripts reference cluster-specific paths and may depend on helper
scripts, software, sample lists, and phenotype files stored elsewhere. Confirm
those dependencies before running.
