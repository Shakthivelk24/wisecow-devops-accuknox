# Wisecow – AccuKnox DevOps Trainee Practical Assessment

Containerization and Kubernetes deployment of the Wisecow application, Docker Hub image publishing through GitHub Actions, NGINX Ingress with TLS, and Linux monitoring scripts.

## 1. Project Overview

This project demonstrates containerization, Kubernetes deployment, CI/CD automation, application health checking, and system monitoring using DevOps tools.

### Architecture

1. GitHub repository stores the application source code and deployment configuration.
2. GitHub Actions builds the Docker image on an Ubuntu-hosted runner.
3. GitHub Actions pushes commit-SHA and `latest` tags to Docker Hub.
4. Kubernetes runs the Wisecow application using the published Docker image.
5. NGINX Ingress routes incoming HTTPS traffic to the Wisecow Kubernetes Service.
6. TLS provides encrypted communication between clients and the application.
7. Bash scripts monitor Linux system health and application availability.

## 2. Technologies Used

- Docker
- Kubernetes
- Docker Desktop
- Git and GitHub
- GitHub Actions
- Docker Hub
- NGINX Ingress Controller
- TLS/SSL
- Bash scripting
- Linux

## 3. Prerequisites

- Docker Desktop with Kubernetes enabled.
- `kubectl` configured for the intended Docker Desktop cluster.
- Docker Hub account and repository: `shakthivelk24/wisecow-devops-accuknox`.
- Public GitHub repository.
- NGINX Ingress Controller installed and reachable.
- Linux environment or WSL for running the Bash monitoring scripts.

## 4. Application Source

Keep the original `wisecow.sh` from the upstream Wisecow repository in the repository root.

The Docker configuration expects the application to listen on TCP port `4499`.

Ensure shell files use LF line endings. The `.gitattributes` file enforces LF for `.sh` files.

## 5. Docker Containerization

Build the Docker image:

```powershell
docker build -t wisecow-app:local .
```

Run the container:

```powershell
docker run --rm -p 4499:4499 wisecow-app:local
```

Open the application:

```text
http://localhost:4499
```

## 6. Kubernetes Deployment

The Kubernetes manifests are available in the `k8s/` directory.

Apply the Deployment:

```powershell
kubectl apply -f k8s/deployment.yaml
```

Apply the Service:

```powershell
kubectl apply -f k8s/service.yaml
```

Check the Deployment:

```powershell
kubectl rollout status deployment/wisecow-deployment
kubectl get pods -l app=wisecow
kubectl get svc wisecow-service
```

The initial Deployment image is:

```text
shakthivelk24/wisecow-devops-accuknox:v2
```

## 7. GitHub Actions CI/CD

Workflow file:

```text
.github/workflows/ci-cd.yaml
```

The GitHub Actions workflow:

1. Triggers when code is pushed to the `main` branch.
2. Checks out the source code.
3. Sets up Docker Buildx.
4. Authenticates with Docker Hub using GitHub Secrets.
5. Builds the Wisecow Docker image.
6. Pushes the image to Docker Hub using two tags:
   - Commit SHA
   - `latest`

### GitHub Repository Secrets

Navigate to:

`GitHub Repository → Settings → Secrets and variables → Actions`

Create the following secrets:

| Secret | Value |
|---|---|
| `DOCKERHUB_USERNAME` | `shakthivelk24` |
| `DOCKERHUB_TOKEN` | Docker Hub access token with Read & Write permissions |

### Docker Hub Image

```text
shakthivelk24/wisecow-devops-accuknox:latest
```

**Deployment note:** This workflow automates Docker image building and publishing. Kubernetes deployment is performed manually using `kubectl`. Automatic deployment to the local Docker Desktop cluster is not configured because this version does not use a self-hosted runner.

### Manually update the Kubernetes Deployment

After a successful GitHub Actions run, update the Deployment with the newly published image.

For the latest tag:

```powershell
kubectl set image deployment/wisecow-deployment wisecow=shakthivelk24/wisecow-devops-accuknox:latest
```

Verify the rollout:

```powershell
kubectl rollout status deployment/wisecow-deployment
kubectl get pods -l app=wisecow
```

For reproducible deployments, use the commit-SHA image tag shown in the successful GitHub Actions run instead of `latest`.

## 8. TLS Certificate and Kubernetes Secret

The Ingress expects a Kubernetes Secret named `wisecow-tls` in the `default` namespace.

Generate the certificate and create/update the Secret using:

```powershell
.\scripts\create-tls-secret.ps1
```

This script creates local `tls.crt` and `tls.key` files and creates or updates the Kubernetes TLS Secret.

**Security:** Never commit the private key or certificate files to the public GitHub repository.

The included certificate is self-signed and intended for local testing. Browsers may display a certificate trust warning. For production, use a trusted CA certificate and configure renewal.

## 9. NGINX Ingress Configuration

The Ingress manifest is located at:

```text
k8s/ingress.yaml
```

Apply the Ingress:

```powershell
kubectl apply -f k8s/ingress.yaml
```

Verify it:

```powershell
kubectl get ingress wisecow-ingress
kubectl describe ingress wisecow-ingress
```

The Ingress routes requests for:

```text
wisecow.local
```

to:

```text
wisecow-service:4499
```

For local hostname resolution, add the following entry to the Windows hosts file after confirming that the NGINX Ingress Controller exposes ports 80 and 443 on localhost:

```text
127.0.0.1 wisecow.local
```

Hosts file location:

```text
C:\Windows\System32\drivers\etc\hosts
```

The exact address and port mapping depends on how the Ingress Controller is exposed by Docker Desktop Kubernetes.

## 10. Problem Statement 2 – Bash Scripting

Two objectives were selected and implemented using Bash.

### Objective 1: System Health Monitoring Script

File:

```text
scripts/system_health.sh
```

The script monitors Linux system resources and reports threshold violations.

**Features:**

- CPU usage monitoring.
- Memory usage monitoring.
- Disk space monitoring.
- Running process count.
- Top five CPU-consuming processes.
- Threshold-based alerts.
- Log file generation.

**Configured thresholds:**

| Metric | Alert threshold |
|---|---:|
| CPU usage | Above 80% |
| Memory usage | Above 80% |
| Disk usage | Above 80% |

**Execute the script:**

```bash
chmod +x scripts/system_health.sh
./scripts/system_health.sh
```

The script displays the system health report and records alerts in:

```text
system_health.log
```

### Objective 4: Application Health Checker

File:

```text
scripts/application_health.sh
```

The script checks application availability using HTTP status codes.

**Features:**

- Sends HTTP requests using `curl`.
- Checks HTTP response status codes.
- Identifies whether the application is UP or DOWN.
- Uses connection and request timeouts.
- Records health-check results in a log file.

**Execute the script:**

```bash
chmod +x scripts/application_health.sh
```

Check the Wisecow application:

```bash
./scripts/application_health.sh http://localhost:4499
```

**Expected results:**

| HTTP response | Application status |
|---|---|
| 200–399 | UP |
| 400–599 | DOWN |
| Connection failure / timeout | DOWN |

The results are recorded in:

```text
application_health.log
```

Both scripts are designed for Linux and can be tested using a Linux VM or WSL.

## 11. Project Directory Structure

```text
wisecow-devops-accuknox/
│
├── .github/
│   └── workflows/
│       └── ci-cd.yaml
│
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
│
├── scripts/
│   ├── create-tls-secret.ps1
│   ├── system_health.sh
│   └── application_health.sh
│
├── Dockerfile
├── .dockerignore
├── .gitattributes
├── .gitignore
├── wisecow.sh
└── README.md
```

## 12. Validation Checklist

### Docker

```powershell
docker images
docker ps
```

### Kubernetes

```powershell
kubectl get deployment wisecow-deployment
kubectl get pods -l app=wisecow
kubectl get svc wisecow-service
kubectl get ingress wisecow-ingress
kubectl get secret wisecow-tls
kubectl rollout status deployment/wisecow-deployment
```

### GitHub Actions

- Verify that the workflow runs successfully.
- Confirm that the Docker image is pushed to Docker Hub.
- Verify that both `latest` and commit-SHA tags exist.

### Bash Scripts

```bash
./scripts/system_health.sh
./scripts/application_health.sh http://localhost:4499
```

Verify that both scripts produce the expected output and log files.

## 13. Important Limitations

- GitHub Actions currently automates Docker image building and publishing only.
- Kubernetes deployment requires a manual `kubectl` command.
- A self-signed TLS certificate is not automatically trusted by browsers.
- Local HTTPS requires the NGINX Ingress Controller to expose the required ports to the Windows host.
- Bash monitoring scripts require a Linux environment and tools such as `curl`, `awk`, `free`, and `ps`.
- The original upstream `wisecow.sh` application source must be retained in the repository.

## 14. Conclusion

This project demonstrates practical DevOps implementation through Docker containerization, Kubernetes deployment, GitHub Actions-based CI, Docker Hub image publishing, NGINX Ingress, and TLS configuration.

Additionally, two Bash scripting objectives demonstrate Linux system health monitoring and application availability checking.