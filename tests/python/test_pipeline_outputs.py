import gzip
import subprocess
from pathlib import Path

def test_pipeline_outputs_exist():
    """Check that BAM, BAM index, and VCF exist in results/."""
    outdir = Path("results")
    for ext in [".bam", ".bam.bai", ".vcf.gz"]:
        files = list(outdir.glob(f"*{ext}"))
        assert len(files) > 0, f"No {ext} file found in results/"

def test_vcf_not_empty():
    """Ensure VCF has at least one variant line (non-header)."""
    vcf = next(Path("results").glob("*.vcf.gz"))
    with gzip.open(vcf, "rt") as f:
        lines = [l for l in f if not l.startswith("#")]
    assert len(lines) > 0, "VCF has no variants!"

def test_known_snp_present():
    """Check that our synthetic SNP at chrToy:1475 is in the VCF."""
    vcf = next(Path("results").glob("*.vcf.gz"))
    with gzip.open(vcf, "rt") as f:
        content = f.read()
    assert "chrToy\t1475" in content, "Expected SNP at chrToy:1475 not found"
