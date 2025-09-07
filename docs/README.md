# Bioinformatics QA Toy Pipeline

**Goal:** FASTQ → BAM → VCF with tests, CI/CD, containers, and docs.

## Quick start
```bash
docker build -t toyqa -f docker/Dockerfile .
docker run --rm -v "$PWD":/work -w /work toyqa bash -lc "nextflow run nf/main.nf -profile docker -resume"
