
#!/usr/bin/env bash
set -euo pipefail

echo "Wacker-Watch smoke test"

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "FAIL: smoke test must run on Linux (eBPF requires a native Linux kernel)"
  exit 1
fi

echo "- Checking required files"
test -f bpf/wacker_watch.bpf.c || { echo "FAIL: bpf/wacker_watch.bpf.c missing"; exit 2; }
test -f cmd/wacker_watch.py || { echo "FAIL: cmd/wacker_watch.py missing"; exit 2; }

echo "- Checking python3"
command -v python3 >/dev/null || { echo "FAIL: python3 not found"; exit 3; }

echo "- Verifying python dependencies can be imported"
python3 - <<'PY'
import sys
try:
    import bcc
    import prometheus_client
except Exception as e:
    print("FAIL: missing Python package:", e)
    sys.exit(4)
print("OK: Python dependencies importable")
PY

echo "- Quick BPF source sanity checks"
if ! grep -q "TRACEPOINT_PROBE" bpf/wacker_watch.bpf.c; then
  echo "WARN: bpf/wacker_watch.bpf.c does not contain TRACEPOINT_PROBE; verify probe logic"
fi

if [ "$(id -u)" -ne 0 ]; then
  echo "NOTE: not running as root; actual eBPF load will require privileges (sudo or capabilities)"
else
  echo "OK: running as root (you can load eBPF programs)"
fi

echo "Smoke test completed. If all checks passed, run the collector with 'sudo make run' or 'sudo python3 cmd/wacker_watch.py'"

exit 0
