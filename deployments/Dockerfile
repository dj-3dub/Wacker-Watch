# Dockerfile for Wacker-Watch collector
# - Builds a Python-based container on Ubuntu 24.04 with BCC + Prometheus client
# - Designed to run as a non-root user; container must be started with the
#   appropriate kernel capabilities (see run notes below).

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install runtime/build deps (keep minimal)
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
	 python3 python3-pip python3-setuptools python3-venv \
	 bpfcc-tools libbcc-dev llvm clang ca-certificates procps iproute2 \
 && rm -rf /var/lib/apt/lists/*

# Create a non-root user to run the collector
RUN useradd --create-home --shell /bin/bash --uid 1000 wacker

WORKDIR /app

# Copy source into the image
COPY ../cmd ./cmd
COPY ../bpf ./bpf

# Install Python deps (fallback to direct installs if requirements.txt missing)
COPY ../requirements.txt ./requirements.txt
RUN if [ -f requirements.txt ]; then pip3 install --no-cache-dir -r requirements.txt; else pip3 install --no-cache-dir bcc prometheus_client; fi

# Fix permissions
RUN chown -R wacker:wacker /app

USER wacker

ENV PATH="/home/wacker/.local/bin:${PATH}"

# Default command — run the collector. NOTE: Loading eBPF requires privileges
# from the host; run the container with the capabilities shown below.
ENTRYPOINT ["python3", "cmd/wacker_watch.py"]

# Run notes (not enforced by the image):
# IMPORTANT: eBPF requires features provided by a native Linux kernel. WSL
# (Windows Subsystem for Linux) does not provide a full host kernel environment
# for loading eBPF programs from containers — do not rely on WSL for eBPF demos.
# Run this image on a native Linux host (bare-metal or VM) with a compatible
# kernel. To allow the container to load eBPF programs, start it with extra
# caps and mount the host's /sys/fs/bpf when necessary. Example:
#
#    docker build -t wacker-watch:latest deployments/
#    docker run --rm -it \
#      --cap-add=SYS_ADMIN --cap-add=SYS_PTRACE --cap-add=CAP_BPF \
#      --security-opt seccomp=unconfined \
#      -v /sys/fs/bpf:/sys/fs/bpf:rw \
#      -v /lib/modules:/lib/modules:ro \
#      --network host \
#      wacker-watch:latest
#
#  - Alternatively run the collector on the host (recommended for demos) and use
#    this image only for packaging or for environments where the host grants the
#    container necessary capabilities.
