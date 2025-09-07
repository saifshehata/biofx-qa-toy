# SOP: Germline Toy Pipeline

## 1. Scope
Educational QA demo (not for clinical use).

## 2. Procedure
1. Align with BWA-MEM2
2. Sort/index with samtools
3. Call variants with bcftools
4. Publish to results/

## 3. QC Gates
- VCF + index present
- `##reference=` header
- SNP count between 1–200
