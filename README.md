Wacker-Watch
=============

Elevator pitch
---------------

Wacker-Watch is a compact systems observability tool that leverages eBPF to detect and surface scheduler "jitter" (off-CPU latency) with nanosecond precision, exporting rich Prometheus metrics for lightweight, production-friendly monitoring. It's a conversation-ready project that demonstrates kernel-level instrumentation, safe userland integration, and end-to-end observability.

Why this project stands out
-------------------------

- **Systems depth, approachable stack:** Combines kernel-space eBPF probes with a crisp Python userland using BCC.
- **Practical observability:** Exposes Prometheus metrics and includes Grafana-ready assets for visualization.
- **Security & safety minded:** Designed to run with minimal privileges in containers and prioritized non-root and restricted UIDs in deployment artifacts.

Technical highlights
--------------------

- **eBPF via BCC:** The eBPF program is embedded and loaded from `cmd/wacker_watch.py` using the BCC framework, attaching a tracepoint to `sched_switch` to measure off-CPU duration.
- **Efficient eventing:** Uses a perf buffer to stream significant jitter events to userland only when thresholds are exceeded, minimizing kernel-to-user overhead.
- **Prometheus instrumentation:** A custom `Histogram` with exponential buckets captures jitter in nanoseconds, ready for high-resolution alerting and SLOs.
- **Dockerized observability stack:** Includes `deployments/docker-compose.yml` to run Prometheus and Grafana for fast demos and playback.

Quick architecture
------------------

1. Kernel tracepoint (`sched_switch`) records timestamps and submits latency events via a perf buffer.
2. Python userland (BCC) receives events, labels them by process name, and records them into Prometheus metrics.
3. Prometheus scrapes the metrics; Grafana dashboards visualize patterns and outliers.

Key files
---------

- [cmd/wacker_watch.py](cmd/wacker_watch.py)
- [bpf/wacker_watch.bpf.c](bpf/wacker_watch.bpf.c) (placeholder — core eBPF is embedded in `cmd/wacker_watch.py`)
- [deployments/docker-compose.yml](deployments/docker-compose.yml)
- [deployments/prometheus-grafana/grafana-dashboard.json](deployments/prometheus-grafana/grafana-dashboard.json)


Quick start (dev)
------------------

These steps assume a native Linux host or VM (eBPF requires a real Linux kernel).

Install dependencies (Debian/Ubuntu example):

```bash
# Use the Makefile helper to install required packages
sudo make deps

# Or install manually:
sudo apt-get update
sudo apt-get install -y bpfcc-tools llvm clang python3-pip linux-headers-$(uname -r)
pip3 install bcc prometheus_client
```

Run the collector (needs privileges to load eBPF):

```bash
# Preferred: use the Makefile wrapper
sudo make run

# Or run directly
sudo python3 cmd/wacker_watch.py

# Metrics endpoint: http://localhost:8000/metrics
```

Notes:
- The Python loader reads `bpf/wacker_watch.bpf.c` from disk; edit that file to change the probe logic.
- You can run the collector inside a container, but the container must be started with the right capabilities (e.g. `--cap-add=CAP_BPF --cap-add=CAP_PERFMON`) and access to kernel headers/modules.
- If you prefer avoiding full root, grant the binary `CAP_BPF`/`CAP_PERFMON` where your distro supports it, or run under a privileged debug VM.


Quick start (demo with Prometheus + Grafana)
------------------------------------------

```bash
# Start the observability stack
docker-compose -f deployments/docker-compose.yml up -d

# Run the collector on the host (or in a container started with the needed capabilities)
sudo python3 cmd/wacker_watch.py

# Grafana: http://localhost:3000  (admin/admin)
# Prometheus: http://localhost:9090
```

What to look for in the dashboard
---------------------------------

- Spikes in `wacker_watch_sched_jitter_ns` grouped by process name.
- Persistent outliers indicating processes frequently starved off-CPU.
- Correlate jitter spikes with system load, I/O bursts, or scheduling policies.

Interview talking points (conversation starters)
----------------------------------------------

- Design choices: why embed the eBPF program in Python vs. compiling a standalone BPF object.
- Performance trade-offs: perf buffer throughput, sampling vs. full coverage, and thresholding decisions.
- Safety: how to avoid costly operations in kernel probes and why we limit perf submissions.
- Observability: histogram bucket strategy (nanosecond buckets), cardinality management, and Alert Rule ideas.
- Portability & ops: permissions required for eBPF, running in containers, and how to harden deployment for production.
- Testing: ideas for unit testing userland parsing, integration testing with a CI-friendly eBPF harness, and chaos experiments to validate signals.

Possible extensions to discuss
------------------------------

- Offloading heavy processing: move aggregation into a lightweight aggregator or use ring buffers for backpressure.
- SLOs & alerting: concrete alerting rules for sustained jitter above thresholds per critical services.
- Cross-node aggregation: ship metrics to a central long-term store and implement distributed correlation.

How to run locally for an interview demo
---------------------------------------

- Bring a prepared Grafana view from `deployments/prometheus-grafana/grafana-dashboard.json` and a short synthetic load generator to trigger jitter.
- Start the collector, open Grafana, and walk through: metric definition → live events → query/alert rationale.

Contribution & contact
----------------------

- Want me to add a non-root container image for the collector, more polished dashboards, or CI tests for the eBPF logic? Open a PR or contact me.

License
-------

This repository is MIT-licensed. (Update as appropriate.)

Thanks for looking — this project showcases low-level systems engineering, pragmatic observability, and production-minded tradeoffs. It makes for a compact, compelling demo during interviews.

