import gzip, subprocess, pathlib as P
RESULTS = P.Path("results")

def test_vcf_exists():
    vcfs = list(RESULTS.glob("*.vcf.gz"))
    assert vcfs, "No VCF produced"

def test_vcf_index_exists():
    for vcf in RESULTS.glob("*.vcf.gz"):
        idx = RESULTS / (vcf.name + ".tbi")
        assert idx.exists(), f"Missing index for {vcf.name}"

def test_vcf_header_has_reference():
    vcf = sorted(RESULTS.glob("*.vcf.gz"))[0]
    with gzip.open(vcf, "rt") as fh:
        headers = [l.strip() for l in fh if l.startswith("##")]
    assert any(h.startswith("##reference=") for h in headers)

def test_vcf_stats_reasonable():
    vcf = sorted(RESULTS.glob("*.vcf.gz"))[0]
    out = subprocess.check_output(["bcftools","stats",str(vcf)]).decode()
    snps = 0
    for line in out.splitlines():
        if line.startswith("SN") and "\tnumber of SNPs:" in line:
            snps = int(line.split("\t")[-1])
    assert 1 <= snps <= 200
