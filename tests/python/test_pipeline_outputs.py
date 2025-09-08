import os
import gzip
from pathlib import Path

OUTDIR = Path(os.getenv("OUTDIR", "results"))  # default local, CI overrides

def test_pipeline_outputs_exist():
    files_expected = [".bam", ".bam.bai", ".vcf.gz"]
    for ext in files_expected:
        files = list(OUTDIR.glob(f"*{ext}"))
        assert files, f"No {ext} in {OUTDIR}"

def test_vcf_not_empty():
    vcf = next(OUTDIR.glob("*.vcf.gz"))
    with gzip.open(vcf, "rt") as f:
        lines = [l for l in f if not l.startswith("#")]
    assert lines, f"VCF has no variants in {vcf}"

def test_known_snp_present():
    vcf = next(OUTDIR.glob("*.vcf.gz"))
    with gzip.open(vcf, "rt") as f:
        content = f.read()
    assert "chrToy\t1475" in content, "Expected SNP at chrToy:1475 not found"
