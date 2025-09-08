#!/usr/bin/env bats

# run these from the repo root (where results/ lives)

OUTDIR="${OUTDIR:-results}"

@test "bwa-mem2 is available" {
  run bash -lc "bwa-mem2 version 2>/dev/null | head -n 1 || bwa-mem2 2>&1 | head -n 1"
  [ "$status" -eq 0 ]
}

@test "samtools is available" {
  run bash -lc "samtools --version | head -n 1"
  [ "$status" -eq 0 ]
}

@test "bcftools is available" {
  run bash -lc "bcftools --version | head -n 1"
  [ "$status" -eq 0 ]
}

@test "nextflow is available" {
  run bash -lc "nextflow -version | head -n 5 | tail -n 1"
  [ "$status" -eq 0 ]
}

@test "pipeline produced BAM and index" {
  run bash -lc "ls -1 results/*.bam results/*.bam.bai"
  [ "$status" -eq 0 ]
}

@test "pipeline produced a VCF with at least one variant record" {
  # ensure a .vcf.gz exists
  run bash -lc "ls -1 results/*.vcf.gz"
  [ "$status" -eq 0 ]

  # ensure there is at least one non-header line
  run bash -lc "zgrep -v '^#' results/*.vcf.gz | head -n 1"
  [ "$status" -eq 0 ]
  [ -n "$output" ]
}

@test "known SNP position appears in VCF (chrToy:1475)" {
  run bash -lc "zgrep -w '^chrToy\s\+1475\b' results/*.vcf.gz || zgrep -w '^chrToy\t1475\b' results/*.vcf.gz"
  [ "$status" -eq 0 ]
}
