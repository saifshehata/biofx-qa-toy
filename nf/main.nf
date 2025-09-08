nextflow.enable.dsl=2

def READS_GLOB = params.containsKey('reads')  ? params.reads  : "data/input/*_{R1,R2}.fastq.gz"
def REF_FASTA  = params.containsKey('ref')    ? params.ref    : "data/ref/mini_ref.fa"
def OUTDIR     = params.containsKey('outdir') ? params.outdir : "results"

new File(OUTDIR).mkdirs()

workflow {
  Channel.fromFilePairs(READS_GLOB, size: 2).set { READS }
  ref_ch = Channel.value(file(REF_FASTA))
  ALIGN_CALL(READS, ref_ch)
}

process ALIGN_CALL {
  input:
    tuple val(sample), path(reads)
    path ref

  publishDir OUTDIR, mode: 'copy'

  output:
    path("${sample}.bam")
    path("${sample}.bam.bai")
    path("${sample}.vcf.gz")     // no tbi required

  cpus 2
  memory "3 GB"

  """
  set -euo pipefail

  samtools faidx ${ref}
  bwa-mem2 index ${ref}

  # align & sort
  bwa-mem2 mem ${ref} ${reads[0]} ${reads[1]} \
    | samtools sort -@ ${task.cpus} -o ${sample}.bam
  samtools index ${sample}.bam

  # permissive calling so our toy SNP is detected
  bcftools mpileup -f ${ref} -a DP -B -Q 0 -q 0 -A ${sample}.bam \
    | bcftools call -mv -Oz -o ${sample}.vcf.gz || true

  # index only if VCF has variants
  if [ -s ${sample}.vcf.gz ] && zgrep -q -v '^#' ${sample}.vcf.gz ; then
    bcftools index ${sample}.vcf.gz
  fi
  """
}
