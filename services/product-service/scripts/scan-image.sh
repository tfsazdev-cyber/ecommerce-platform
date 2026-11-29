
#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:-tfsazdev/ecommerce-product-service:1.0.7}"
REPORT_DIR="security/reports"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
REPORT="${REPORT_DIR}/trivy-${TIMESTAMP}.json"

mkdir -p "$REPORT_DIR"

echo "======================================"
echo " Trivy Container Vulnerability Scan"
echo "======================================"
echo "Image: $IMAGE"
echo "Report: $REPORT"
echo

if ! command -v trivy >/dev/null 2>&1; then
    echo "ERROR: Trivy is not installed."
    exit 1
fi

echo "Starting vulnerability scan..."

trivy image \
    --scanners vuln \
    --format json \
    --output "$REPORT" \
    "$IMAGE"

echo
echo "===== Vulnerability Summary ====="

python3 - "$REPORT" <<'PY'
import json
import sys
from collections import Counter

with open(sys.argv[1]) as f:
    report = json.load(f)

counts = Counter()

for result in report.get("Results", []):
    for vuln in result.get("Vulnerabilities") or []:
        counts[vuln.get("Severity", "UNKNOWN")] += 1

for severity in ["CRITICAL", "HIGH", "MEDIUM", "LOW", "UNKNOWN"]:
    print(f"{severity:10}: {counts[severity]}")

print(f"{'TOTAL':10}: {sum(counts.values())}")
PY

echo
echo "Scan completed."
echo "Report saved: $REPORT"
