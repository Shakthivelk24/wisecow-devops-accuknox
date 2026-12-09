# Wisecow – AccuKnox DevOps Trainee Practical Assessment

Containerization and Kubernetes deployment of the Wisecow application, with Docker Hub image publishing, GitHub Actions CI/CD, NGINX Ingress, and TLS.

## Architecture

1. GitHub repository stores the application and deployment configuration.
2. GitHub Actions builds the Docker image on an Ubuntu-hosted runner.
3. GitHub Actions pushes commit-SHA and `latest` tags to Docker Hub.
4. A Windows self-hosted GitHub Actions runner updates the local Docker Desktop Kubernetes deployment.
5. Kubernetes performs a rolling update of the Wisecow pods.
6. NGINX Ingress terminates HTTPS and forwards traffic to `wisecow-service` on port 4499.

## Prerequisites

- Docker Desktop with Kubernetes enabled.
- `kubectl` configured for the intended Docker Desktop cluster.
- Docker Hub repository: `shakthivelk24/wisecow-devops-accuknox`.
- Public GitHub repository.
- NGINX Ingress Controller installed and reachable.
- Windows self-hosted GitHub Actions runner for deployment to local Kubernetes.

## Application source

Keep the original `wisecow.sh` from the upstream Wisecow repository in the repository root. This project configuration expects the script to listen on TCP port 4499.

Ensure shell files use LF line endings. `.gitattributes` enforces LF for `.sh` files.

## Build and run locally

```powershell
docker build -t wisecow-app:local .
docker run --rm -p 4499:4499 wisecow-app:local
```

Open `http://localhost:4499`.

## Kubernetes deployment

The manifests are in `k8s/`.

```powershell
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/wisecow-deployment
kubectl get pods -l app=wisecow
kubectl get svc wisecow-service
```

The initial Deployment image is `shakthivelk24/wisecow-devops-accuknox:v2`. The CI workflow subsequently deploys immutable commit-SHA tags.

## TLS certificate and Secret

The Ingress expects a Secret named `wisecow-tls` in the `default` namespace.

From the repository root in PowerShell:

```powershell
.\scripts\create-tls-secret.ps1
```

This creates local `tls.crt` and `tls.key` files and creates/updates the Kubernetes TLS Secret. These files are ignored by Git. Never commit the private key.

The included certificate is self-signed and intended for local testing. Browsers will warn until the certificate is explicitly trusted. For production, use a certificate from a trusted CA and manage renewal.

## Ingress and local hostname

Apply the Ingress:

```powershell
kubectl apply -f k8s/ingress.yaml
kubectl get ingress wisecow-ingress
kubectl describe ingress wisecow-ingress
```

The Ingress routes `wisecow.local` to `wisecow-service:4499`.

For local hostname resolution, add this line to the Windows hosts file only after confirming the NGINX controller is exposed on localhost ports 80 and 443:

```text
127.0.0.1 wisecow.local
```

Hosts file: `C:\Windows\System32\drivers\etc\hosts`

The exact address/port mapping depends on how the installed NGINX Ingress Controller is exposed by the local Kubernetes distribution. Verify its Service and port mappings before assuming localhost works.

## GitHub Actions secrets

In GitHub: Settings → Secrets and variables → Actions → Repository secrets.

Create:

- `DOCKERHUB_USERNAME` = `shakthivelk24`
- `DOCKERHUB_TOKEN` = Docker Hub access token with Read & Write permissions

Do not store credentials in YAML or commit them.

## CI/CD workflow

`.github/workflows/ci-cd.yaml`:

- Runs on pushes to `main` and manual workflow dispatch.
- Builds the Docker image on `ubuntu-latest`.
- Pushes both the commit-SHA tag and `latest` to Docker Hub.
- Deploys the commit-SHA image to local Kubernetes using a Windows self-hosted runner.
- Waits for the Deployment rollout.

### Self-hosted runner requirement

GitHub-hosted runners cannot directly reach a Kubernetes cluster running only on your Windows machine. Register a Windows x64 self-hosted runner on the machine that can access the Docker Desktop Kubernetes context.

The runner must have `kubectl` installed and configured for the correct cluster. Keep the runner service running.

Security: this workflow is intended for trusted pushes to `main`. Do not run untrusted pull-request code on a self-hosted runner. Restrict repository write access and runner group access. A public repository's self-hosted runner should not be exposed to arbitrary contributor workflows.

## Validation checklist

```powershell
kubectl get deployment wisecow-deployment
kubectl get pods -l app=wisecow
kubectl get svc wisecow-service
kubectl get ingress wisecow-ingress
kubectl get secret wisecow-tls
kubectl rollout status deployment/wisecow-deployment
```

Check the GitHub Actions run and confirm that both jobs succeed. Verify that the new commit-SHA image tag exists in Docker Hub.

## Important limitations

- A self-signed certificate provides encryption but is not automatically trusted by browsers.
- Local HTTPS requires the Ingress controller to expose HTTP/HTTPS ports to the Windows host and the hostname to resolve to the correct address.
- Local-cluster deployment depends on the Windows self-hosted runner being online and having access to the intended Kubernetes context.
- The application source `wisecow.sh` is not recreated in this configuration bundle. Retain the original upstream application script.
