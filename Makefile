# Wacker-Watch Automation Interface
PYTHON_SCRIPT := cmd/wacker_watch.py

.PHONY: help run stress clean deps smoke

help:
	@echo "======================================================================="
	@echo " ⏱️  WACKER-WATCH: Low-Latency Kernel-Level Jitter Monitor"
	@echo "======================================================================="
	@echo "Available commands:"
	@echo "  make deps      - Install Linux kernel headers and BCC tooling dependencies"
	@echo "  make run       - Execute Wacker-Watch with required sudo permissions"
	@echo "  make stress    - Simulate an HFT micro-burst scenario using stress-ng"
	@echo "  make clean     - Clean up python cache files"
	@echo "======================================================================="

deps:
	@echo "📦 Installing eBPF and BCC tooling dependencies..."
	sudo apt update
	sudo apt install -y bpfcc-tools libbpfcc-dev linux-tools-common linux-tools-generic \
		llvm clang python3-pip stress-ng
	sudo pip3 install bcc prometheus_client

run:
	@echo "🚀 Launching Wacker-Watch into the Linux Kernel..."
	sudo python3 $(PYTHON_SCRIPT)

stress:
	@echo "💥 Simulating a 10-second micro-burst (CPU scheduler thrashing)..."
	stress-ng --schedmix 4 --timeout 10s --metrics-brief

smoke:
	@echo "🔎 Running Wacker-Watch smoke tests..."
	bash scripts/smoke_test.sh

clean:
	@echo "🧹 Cleaning up workspace artifacts..."
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete
