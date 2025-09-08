# Base image with micromamba for fast, reproducible envs
FROM mambaorg/micromamba:1.5.8

# --- Bio tools via micromamba (bwa-mem2, samtools, bcftools, fastqc, python) ---
# We keep Nextflow out of Conda to avoid solver availability issues.
COPY --chown=$MAMBA_USER:$MAMBA_USER env/environment.yml /tmp/env.yml
RUN micromamba install -y -n base -f /tmp/env.yml && \
    micromamba clean -a -y

# --- System packages we want available *outside* Conda too ---
#  - curl: to fetch Nextflow
#  - openjdk-17-jre-headless: Java runtime on PATH for Nextflow
#  - bats: bash testing framework
USER root
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl openjdk-17-jre-headless bats && \
    rm -rf /var/lib/apt/lists/*

# --- Install Nextflow without running it during build (no Java check) ---
# We just download the launcher and make it executable.
RUN curl -fsSL -o /usr/local/bin/nextflow https://get.nextflow.io && \
    chmod +x /usr/local/bin/nextflow

# --- Install nf-test ---
RUN curl -s https://get.nf-test.com | bash && \
    mv nf-test /usr/local/bin/nf-test && \
    chmod +x /usr/local/bin/nf-test

RUN apt-get update && \
    apt-get install -y --no-install-recommends curl openjdk-17-jre-headless bats procps && \
    rm -rf /var/lib/apt/lists/*


# Working directory when the container runs
WORKDIR /work

# Use bash for RUN/CMD layers
SHELL ["/bin/bash", "-lc"]
