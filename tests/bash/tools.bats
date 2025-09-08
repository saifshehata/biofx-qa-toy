#!/usr/bin/env bats

# Use OUTDIR from env (CI passes results_ci); default to results locally
OUTDIR="${OUTDIR:-results}"

setup() {
  echo "# Using OUTDIR=${OUTDIR}" >&3
  echo "# Contents of ${OUTDIR}:" >&3
  ls -lah "${OUTDIR}" 2>&1 >&3 || echo "# (no such dir)" >&3
}

@test "bwa-mem2 is available" {
  run bash -lc "bwa-mem2 2>&1 | head -n 1 || bwa-mem2 version 2>&1 | head -n 1"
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
  run bash -lc "nextflow -version | head -n 1"
  [ "$status" -eq 0 ]
}

@test "pipeline produced BAM and index" {
  run bash -lc '
    shopt -s nullglob
    BAMs=( '"${OUTDIR}"'/*.bam )
    BAIs=( '"${OUTDIR}"'/*.bam.bai )
    [[ ${#BAMs[@]} -ge 1 && ${#BAIs[@]} -ge 1 ]] || { echo "Found BAMs: ${BAMs[*]}  BAIs: ${BAIs[*]}"; exit 1; }
  '
  [ "$status" -eq 0 ]
}

@test "pipeline produced a VCF with at least one variant record" {
  run bash -lc '
    shopt -s nullglob
    VCFs=( '"${OUTDIR}"'/*.vcf.gz )
    [[ ${#VCFs[@]} -ge 1 ]] || { echo "No VCFs in '"${OUTDIR}"'"; exit 1; }
    # Non-header line?
    zgrep -v "^#" "${VCFs[0]}" | head -n 1
  '
  [ "$status" -eq 0 ]
  [ -n "$output" ]
}

@test "known SNP position appears in VCF (chrToy:1475)" {
  run bash -lc '
    shopt -s nullglob
    VCFs=( '"${OUTDIR}"'/*.vcf.gz )
    [[ ${#VCFs[@]} -ge 1 ]] || { echo "No VCFs in '"${OUTDIR}"'"; exit 1; }
    zgrep -E "^chrToy[[:space:]]+1475[[:space:]]" "${VCFs[0]}"
  '
  [ "$status" -eq 0 ]
}
