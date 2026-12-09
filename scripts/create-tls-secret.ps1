# Run this script from the repository root in PowerShell.
# Requires Docker Desktop and kubectl connected to the target cluster.

$ErrorActionPreference = "Stop"

$certPath = Join-Path (Get-Location) "tls.crt"
$keyPath = Join-Path (Get-Location) "tls.key"

Write-Host "Generating a self-signed certificate for wisecow.local..."
docker run --rm -v "${PWD}:/certs" alpine/openssl req `
  -x509 -nodes -days 365 -newkey rsa:2048 `
  -keyout /certs/tls.key `
  -out /certs/tls.crt `
  -subj "/CN=wisecow.local" `
  -addext "subjectAltName=DNS:wisecow.local"

if ($LASTEXITCODE -ne 0) {
    throw "Certificate generation failed."
}

Write-Host "Creating/updating Kubernetes TLS Secret..."
kubectl create secret tls wisecow-tls `
  --cert="$certPath" `
  --key="$keyPath" `
  --dry-run=client -o yaml | kubectl apply -f -

if ($LASTEXITCODE -ne 0) {
    throw "Kubernetes TLS Secret creation failed."
}

Write-Host "TLS Secret status:"
kubectl get secret wisecow-tls

Write-Warning "Do not commit tls.crt or tls.key. The private key must remain secret."
