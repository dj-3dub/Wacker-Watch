# Wacker-Watch

## Executive Summary

Wacker-Watch is a Linux performance observability project I built to better understand scheduler latency, CPU contention, and system jitter in environments where low-latency performance matters.

As I continue developing skills relevant to platform engineering and performance-sensitive infrastructure, I wanted to move beyond traditional monitoring and gain visibility into how Linux behaves at the kernel level. Rather than relying solely on application metrics, I wanted to understand the scheduling delays that can impact real-world performance.

This project uses eBPF and BCC to collect scheduler latency data directly from the Linux kernel, exports those metrics to Prometheus, and visualizes them through Grafana dashboards. The result is a lightweight observability platform capable of identifying scheduling delays before they become application-level problems.

Through this project I gained hands-on experience with:

- Linux kernel observability
- eBPF/BCC development
- Prometheus instrumentation
- Grafana dashboard design
- Docker-based deployment
- Performance troubleshooting and analysis

While Wacker-Watch is a homelab project, it reflects the same engineering mindset used in production environments: measure first, understand the system, and use data to drive decisions.

---

## Elevator Pitch

Wacker-Watch is a compact systems observability tool that leverages eBPF to detect and surface scheduler "jitter" (off-CPU latency) with nanosecond precision, exporting rich Prometheus metrics for lightweight, production-friendly monitoring.

It is a conversation-ready project that demonstrates kernel-level instrumentation, safe userland integration, and end-to-end observability.

---

## Why This Project Stands Out

- **Systems depth, approachable stack:** Combines kernel-space eBPF probes with a clean Python userland using BCC.
- **Practical observability:** Exposes Prometheus metrics and includes Grafana-ready assets for visualization.
- **Security and safety minded:** Designed to run with minimal privileges in containers and prioritizes non-root deployment patterns.
- **Production-focused thinking:** Emphasizes operational visibility, performance analysis, and measurable system behavior.
- **Portfolio relevance:** Demonstrates Linux internals, observability engineering, automation, and troubleshooting skills commonly required in platform engineering and SRE roles.

---

## What This Project Demonstrates

This project was intentionally designed to explore Linux performance observability while demonstrating skills that are directly applicable to platform engineering, site reliability engineering (SRE), and performance-focused infrastructure roles.

### Linux Internals

Leveraged eBPF and Linux scheduler tracepoints to collect kernel-level telemetry, providing visibility into off-CPU latency and scheduler behavior without modifying applications or impacting workloads.

### Observability Engineering

Built an end-to-end observability pipeline that transforms low-level kernel events into actionable metrics using Prometheus and Grafana, enabling visibility into system performance trends and anomalies.

### Performance Analysis

Created tooling capable of identifying scheduler latency, CPU contention, and system jitter that can affect application responsiveness and overall system performance.

### Automation and Operations

Implemented automated deployment, validation workflows, smoke testing, and operational documentation to support repeatable and maintainable deployments.

### Engineering Documentation

Produced architecture diagrams, performance documentation, troubleshooting guides, and operational runbooks that mirror the standards typically found in production infrastructure environments.

---

## Technical Highlights

- **eBPF via BCC:** Uses Linux scheduler tracepoints to measure off-CPU latency.
- **Efficient eventing:** Streams jitter events to userland only when thresholds are exceeded.
- **Prometheus instrumentation:** Custom histogram metrics capture scheduler jitter in nanoseconds.
- **Dockerized observability stack:** Includes Prometheus and Grafana for rapid deployment and visualization.

---

## Quick Architecture

1. Kernel tracepoint (`sched_switch`) records timestamps and submits latency events through a perf buffer.
2. Python userland receives events and converts them into Prometheus metrics.
3. Prometheus scrapes exported metrics.
4. Grafana visualizes scheduler latency patterns and performance outliers.

---

## Key Files

- `cmd/wacker_watch.py`
- `bpf/wacker_watch.bpf.c`
- `deployments/docker-compose.yml`
- `deployments/prometheus-grafana/grafana-dashboard.json`

---

## Why I Built This

This project started as a way to learn more about Linux scheduler behavior and kernel instrumentation.

As my career interests have increasingly shifted toward platform engineering and low-latency infrastructure, I wanted a project that would help me move beyond systems administration and gain deeper visibility into how operating systems behave under load.

Many high-performance environments depend on understanding latency, scheduling behavior, and resource contention. Building Wacker-Watch gave me practical experience with eBPF, observability engineering, and performance analysis while reinforcing the importance of measuring systems before attempting to optimize them.

This project represents the type of work I enjoy most: Linux, automation, observability, performance engineering, and solving problems by understanding systems from the inside out.

---

## Quick Start (Development)

These steps assume a native Linux host or VM.

```bash
sudo make deps
sudo make run
```

Metrics endpoint:

```text
http://localhost:8000/metrics
```

---

## Quick Start (Prometheus + Grafana Demo)

```bash
docker compose -f deployments/docker-compose.yml up -d
sudo make run
```

Grafana:

```text
http://localhost:3000
```

Prometheus:

```text
http://localhost:9090
```

---

## What To Look For

- Spikes in scheduler jitter metrics
- Processes frequently experiencing off-CPU delays
- Correlations between load, I/O activity, and scheduling latency
- Potential performance bottlenecks before they become application-level issues

---

## Interview Talking Points

- Why eBPF was chosen instead of application-level instrumentation
- Tradeoffs between sampling, thresholds, and full event capture
- Perf buffer design and kernel-to-user communication
- Prometheus histogram design and bucket strategy
- Container security and required Linux capabilities
- Operational considerations for running eBPF workloads in production
- Potential alerting strategies for latency-sensitive services

---

## Future Enhancements

- Ring buffer support for higher event throughput
- Distributed metric aggregation
- Advanced alerting and SLO-based monitoring
- Historical trend analysis
- Additional Linux scheduler instrumentation

---

## License

MIT License

---

Thank you for taking the time to review this project.

Wacker-Watch represents my continued exploration of Linux internals, observability engineering, and performance analysis. It combines kernel-level instrumentation with practical operational tooling and reflects the type of infrastructure engineering work I enjoy most.
