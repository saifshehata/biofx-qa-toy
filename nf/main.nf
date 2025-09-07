/*
  main.nf — Tiny germline pipeline (FASTQ -> BAM -> VCF) with comments.
*/

nextflow.enable.dsl=2  // modern DSL2 syntax

params.reads   = params.reads   ?: "data/input/*_{R1,R2}.fastq.gz"
params.ref     = params.ref     ?: "data/ref/mini_ref.fa"
params.targets = params.targets ?: "data/input/targets.bed"
params.outdir  = params.outdir  ?: "results"

new File(params.outdir).mkdirs()

def sampleFromPair(pair) {
    def r1 = pair[0].name
    return r1.replaceAll(/_R1\.f(ast)?q\.gz$/, '')
}

Channel
    .fromFilePairs(params.reads, size: 2)
    .map { pair -> tuple(sampleFromPair(pair), pair) }
    .set { READS }

process ALIGN {
    input: tuple val(sample), path(reads)
    output: path("${sample}.bam"), emit: bam
    container "biocontainers/bwa-mem2:v2.2.1_cv1"
    cpus 2; memory "3 GB"; time "1h"
    script:
    """
    set -euo pipefail
    bwa-mem2 mem ${params.ref} ${reads[0]} ${reads[1]} \
      | samtools sort -@ ${task.cpus} -o ${sample}.bam
    samtools index ${sample}.bam
    """
}

process CALL {
    input: path bam
    output: path("${bam.baseName}.vcf.gz"), emit: vcf
    container "biocontainers/bcftools:v1.20.0_cv1"
    cpus 2; memory "2 GB"; time "1h"
    script:
    """
    set -euo pipefail
    bcftools mpileup -f ${params.ref} -a DP ${bam} -R ${params.targets} \
      | bcftools call -mv -Oz -o ${bam.baseName}.vcf.gz
    bcftools index ${bam.baseName}.vcf.gz
    """
}

workflow {
    bams = ALIGN(READS)
    vcfs = CALL(bams.bam)
    vcfs.view().subscribe { vcf ->
        def dest = file("${params.outdir}/${vcf.getName()}")
        vcf.copyTo(dest)
        file("${vcf}.tbi").copyTo(file("${params.outdir}/${vcf.getName()}.tbi"))
    }
    emit: vcfs
}
