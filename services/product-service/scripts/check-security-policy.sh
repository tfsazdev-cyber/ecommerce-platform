
#!/usr/bin/env bash
set -euo pipefail

REPORT="${1:-}"

if [[ -z "$REPORT" || ! -f "$REPORT" ]]; then
    echo "ERROR: Provide a valid Trivy JSON report."
    echo "Usage: $0 security/reports/report.json"
    exit 2
fi

CRITICAL=$(python3 - "$REPORT" <<'PY'
import json
import sys

with open(sys.argv[1]) as f:
    report = json.load(f)

count = sum(
    1
    for result in report.get("Results", [])
    for vuln in (result.get("Vulnerabilities") or [])
    if vuln.get("Severity") == "CRITICAL"
)

print(count)
PY
)

echo "Critical vulnerabilities: $CRITICAL"

if (( CRITICAL > 0 )); then
    echo "SECURITY GATE FAILED: Critical vulnerabilities detected."
    exit 1
fi

echo "SECURITY GATE PASSED: No Critical vulnerabilities."
echo "High and Medium findings still require review."
