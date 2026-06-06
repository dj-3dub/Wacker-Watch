#!/usr/bin/env python3
import time
from pathlib import Path
from bcc import BPF
from prometheus_client import start_http_server, Histogram

# 1. Initialize Prometheus Metrics
# We use custom exponential buckets tailored for microsecond/nanosecond tracking
LATENCY_BUCKETS = (
    50000, 75000, 100000, 250000, 500000, 750000, 
    1000000, 2500000, 5000000, 10000000, 50000000, 
    float("inf")
)

WACKER_JITTER_HIST = Histogram(
    'wacker_watch_sched_jitter_ns',
    'Linux scheduler context-switch jitter tracking off-cpu duration in nanoseconds',
    ['process_name'],
    buckets=LATENCY_BUCKETS
)

# 2. The Kernel-Space eBPF C Code
# Load the eBPF program from the bpf source file so it can be maintained separately.
bpf_path = Path(__file__).resolve().parent.parent / 'bpf' / 'wacker_watch.bpf.c'
try:
    ebpf_program = bpf_path.read_text()
except Exception as e:
    print(f"Failed to read BPF program from {bpf_path}: {e}")
    raise

# 3. Callback to handle incoming perf events from kernel space
def process_kernel_event(cpu, data, size):
    event = b.event_t(data)
    proc_name = event.comm.decode('utf-8', errors='ignore')
    
    # Observe the event duration inside our Prometheus Histogram
    WACKER_JITTER_HIST.labels(process_name=proc_name).observe(event.off_cpu_ns)

if __name__ == '__main__':
    print("🚀 Wacker-Watch: Loading eBPF program into kernel...")
    b = BPF(text=ebpf_program)
    b["latency_events"].open_perf_buffer(process_kernel_event)

    # Start Prometheus HTTP metrics server on port 8000
    metrics_port = 8000
    start_http_server(metrics_port)
    print(f"📊 Prometheus Metrics Server active at http://localhost:{metrics_port}/metrics")
    print("Monitoring kernel jitter silently. Press Ctrl+C to terminate.")

    # Main engine execution loop
    try:
        while True:
            b.perf_buffer_poll()
    except KeyboardInterrupt:
        print("\nStopping Wacker-Watch.")
