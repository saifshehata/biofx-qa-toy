run:
	nextflow run nf/main.nf -profile docker -resume

test:
	pytest -q
	bats tests/bash
	./nf-test test tests/nf

clean:
	rm -rf .nextflow* work results/*
