#!/usr/bin/env bash
set -euo pipefail
archive=${1:?Archive Docker requise}
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
mkdir -p reports
scan() {
  docker run --rm -v "$PWD:/src:ro" -v "$archive:/image.tar:ro" -v "$out:/out" aquasec/trivy:0.77.0 "$@"
}
scan fs --scanners secret --format json --output /out/secrets.json /src
jq '[.Results[]?.Secrets[]?] | length' "$out/secrets.json" > reports/nombre-secrets.txt
scan config --severity HIGH,CRITICAL --format json --output /out/config.json /src
scan image --input /image.tar --scanners vuln --format json --output /out/image.json
cp "$out/config.json" "$out/image.json" reports/
{
  echo '## Contrôles Trivy'
  echo "Secrets détectés : $(cat reports/nombre-secrets.txt)"
  jq -r '[.Results[]?.Misconfigurations[]? | select(.Status=="FAIL")] | "Configurations à corriger : \(length)"' reports/config.json
  jq -r '[.Results[]?.Vulnerabilities[]? | select(.Severity=="CRITICAL" or (.Severity=="HIGH" and ((.FixedVersion // "") != "")))] | "Vulnérabilités bloquantes : \(length)", (.[] | "- \(.VulnerabilityID) / \(.PkgName) / \(.Severity)")' reports/image.json
} | tee -a "$GITHUB_STEP_SUMMARY"
test "$(cat reports/nombre-secrets.txt)" = 0
jq -e 'all(.Results[]?.Misconfigurations[]?; .Status!="FAIL")' reports/config.json
jq -e 'all(.Results[]?.Vulnerabilities[]?; .Severity!="CRITICAL" and (.Severity!="HIGH" or ((.FixedVersion // "")=="")))' reports/image.json
