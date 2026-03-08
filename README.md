# DevOps Engineer Learning Project (Hands-On, End-to-End)

This repository is a complete practice platform to learn and implement real DevOps workflows by yourself.

You will build and operate:

- Java backend + React frontend
- MySQL database
- Dockerized local stack
- Jenkins CI/CD
- SonarQube, OWASP, Trivy, Gitleaks, Hadolint, Checkov
- Nexus artifact repository
- Terraform + Ansible on AWS
- Kubernetes deployment (dev/prod overlays)
- Argo CD GitOps
- Prometheus + Grafana observability
- Falco runtime threat detection
- Slack/Teams ChatOps notifications

## 1. What You Will Become After This Project

If you complete all phases, you will practice the core daily responsibilities of a DevOps Engineer:

1. Build and test automation
2. Secure CI/CD with quality gates
3. Container build and image scanning
4. Infrastructure provisioning as code
5. Kubernetes deployment and operations
6. GitOps and release promotion
7. Monitoring, alerting, and runtime security
8. Incident handling and rollback

## 2. Architecture

```mermaid
flowchart LR
  Dev[Developer] --> Git[GitHub]
  Git --> Jenkins[Jenkins Pipeline]
  Jenkins --> Test[Build + Test]
  Jenkins --> Sec[OWASP + Trivy + Gitleaks + Hadolint + Checkov]
  Jenkins --> Sonar[SonarQube]
  Jenkins --> Nexus[Nexus]
  Jenkins --> Img[Docker Registry]
  Jenkins --> TF[Terraform]
  Jenkins --> Ansible[Ansible]
  Jenkins --> GitOps[Manifest Update]
  GitOps --> Argo[Argo CD]
  Argo --> K8s[Kubernetes]
  K8s --> MySQL[(MySQL)]
  K8s --> App[Backend + Frontend]
  K8s --> Obs[Prometheus + Grafana]
  K8s --> Falco[Falco]
  Jenkins --> ChatOps[Slack / Teams]
  TF --> AWS[AWS VPC + EC2 + S3 + ALB]
```

## 3. Prerequisites

Install:

- Java 21+
- Maven 3.9+
- Node.js 20+ and npm
- Docker and Docker Compose
- Terraform 1.6+
- Ansible
- kubectl
- Helm
- Python 3

Note:

- Gitleaks, Hadolint, Checkov, k6 are run through Docker images in this repo, so direct local install is optional.

## 4. Project Structure

```text
.
|-- app/
|   |-- backend/                          # Spring Boot + JPA + MySQL/H2
|   `-- frontend/                         # React app
|-- cicd/
|   |-- Jenkinsfile
|   |-- maven-settings.xml
|   `-- sonar-project.properties
|-- docker/
|   |-- docker-compose.tools.yml          # Jenkins, SonarQube, Nexus
|   |-- docker-compose.app.yml            # MySQL, phpMyAdmin, backend, frontend
|   |-- docker-compose.observability.yml  # Prometheus + Grafana
|   `-- prometheus/prometheus.yml
|-- infra/
|   |-- terraform/
|   `-- ansible/
|-- k8s/
|   |-- base/                             # includes MySQL + app manifests
|   |-- overlays/dev
|   |-- overlays/prod
|   `-- addons/                           # argocd, observability, falco
|-- scripts/                              # automation and scans
|-- docs/
|-- Makefile
`-- Jenkinsfile
```

## 5. Learning Roadmap (Do This Order)

### Phase 1: Run Full App Locally (Docker + MySQL)

1. Start app stack:
```bash
docker compose -f docker/docker-compose.app.yml up --build -d
```
2. Verify:
```bash
curl http://localhost:8080/api/v1/health
curl http://localhost:8080/api/v1/products
```
3. Open:
- Frontend: `http://localhost:3000`
- phpMyAdmin: `http://localhost:8084` (server `mysql`, user `devops`, pass `devops123`)

What you learn:
- Multi-container app setup
- App-to-database connectivity
- Containerized developer workflow

### Phase 2: Start DevOps Toolchain (Jenkins + Sonar + Nexus)

1. Start tools:
```bash
docker compose -f docker/docker-compose.tools.yml up -d
```
2. Open:
- Jenkins: `http://localhost:8081`
- SonarQube: `http://localhost:9000`
- Nexus: `http://localhost:8082`
3. Get Nexus first-time password:
```bash
docker exec nexus cat /nexus-data/admin.password
```
4. Create Nexus repositories:
```bash
bash scripts/bootstrap_nexus_repos.sh http://localhost:8082 admin <password>
```

What you learn:
- CI server + quality server + artifact server integration

### Phase 3: Run Security & Quality Scans

Run manually first:

```bash
bash scripts/trivy_scan.sh
bash scripts/gitleaks_scan.sh
bash scripts/hadolint_scan.sh
bash scripts/checkov_scan.sh soft
```

What you learn:
- Vulnerability scanning
- Secret leakage detection
- Dockerfile linting
- Terraform security checks

### Phase 4: Run Jenkins Pipeline

1. Use `Jenkinsfile` from repo root.
2. Configure Jenkins credentials:
- `sonar-token`
- `dockerhub-creds`
- `nexus-creds`
- `gitops-creds`
- `slack-webhook-url`
- `teams-webhook-url`
- AWS credentials for Terraform/Ansible
3. Run pipeline on `main`.

What pipeline does:

1. Build/test backend and frontend
2. Sonar quality gate
3. OWASP + Trivy + Gitleaks + Hadolint + Checkov
4. Publish Maven artifact to Nexus
5. Build/scan/push Docker images
6. Infra plan/apply (optional)
7. Deploy (Direct or GitOps mode)
8. Smoke test + optional load test (k6)
9. ChatOps notifications

### Phase 5: Provision AWS (Cost-Efficient)

1. Configure tfvars:
```bash
cd infra/terraform/envs/dev
cp terraform.tfvars.example terraform.tfvars
```
2. Apply:
```bash
terraform init
terraform plan -out tfplan
terraform apply tfplan
```
3. Configure hosts:
```bash
ansible-playbook -i infra/ansible/inventory/dev.ini infra/ansible/playbooks/site.yml
```

What you learn:
- IaC modules, repeatable infra, post-provision config

### Phase 6: Deploy to Kubernetes

Direct deploy:

```bash
kubectl apply -k k8s/overlays/dev
kubectl get pods -n dev
```

In this repo, Kubernetes base includes:

- MySQL StatefulSet + Service + Secret
- Backend deployment using MySQL profile
- Frontend deployment + ingress

What you learn:
- Running app + database in K8s
- Health probes and rollout checks

### Phase 7: GitOps with Argo CD

1. Install Argo CD:
```bash
bash scripts/install_argocd.sh
```
2. Apply Argo resources:
```bash
kubectl apply -k k8s/addons/argocd
```
3. Update repo URL in:
- `k8s/addons/argocd/application-dev.yaml`
- `k8s/addons/argocd/application-prod.yaml`

What you learn:
- Pull-based deployment model
- Drift correction and self-healing

### Phase 8: Observability

Local observability stack:

```bash
docker compose -f docker/docker-compose.observability.yml up -d
```

Kubernetes observability:

```bash
kubectl apply -k k8s/addons/observability
kubectl -n monitoring port-forward svc/grafana 3001:3000
```

What you learn:
- Metrics collection
- Dashboard-driven operations

### Phase 9: Runtime Security + SRE Practice

1. Install Falco:
```bash
bash scripts/install_falco.sh
```
2. Run smoke test:
```bash
python3 scripts/smoke_test.py --base-url http://<your-url>
```
3. Optional load test:
```bash
docker run --rm -e BASE_URL=http://localhost:8080 -v "$PWD:/scripts" grafana/k6:0.54.0 run /scripts/scripts/load_test.js
```

What you learn:
- Runtime threat detection
- Post-deploy validation
- Baseline performance testing

## 6. MySQL Details

### Docker mode

- Service name: `mysql`
- DB: `devsecops`
- User: `devops`
- Password: `devops123`

### Kubernetes mode

- Secret: `mysql-secret`
- Service: `mysql`
- StatefulSet: `mysql`
- Backend profile: `mysql`

## 7. Useful Commands

```bash
make tools-up
make app-up
make obs-up
make backend-test
make frontend-test
make scan
make scan-secrets
make scan-dockerfiles
make scan-iac
make k8s-dev
make load-test
```

## 8. How to Practice Like a Real DevOps Engineer

Every week, do this cycle:

1. Add one feature in backend/frontend
2. Break something intentionally (bad Dockerfile, vulnerable package, invalid Terraform)
3. See which pipeline stage catches it
4. Fix and redeploy
5. Record incident + fix in your own runbook

## 9. Graduation Checklist

You are ready for junior/mid DevOps interviews when you can do these without copy-paste:

1. Build a CI/CD pipeline from scratch
2. Explain each security gate and failure condition
3. Provision infra on AWS with Terraform modules
4. Configure servers with Ansible
5. Deploy app + DB on Kubernetes
6. Operate Argo CD GitOps flow
7. Read metrics in Grafana and troubleshoot incidents
8. Explain Falco findings and runtime security response

## 10. Next Upgrades (Optional)

1. Replace in-cluster MySQL with AWS RDS for production
2. Add cert-manager and HTTPS ingress
3. Add Loki + Alertmanager + PagerDuty
4. Add policy-as-code (OPA Gatekeeper / Kyverno)
5. Add blue/green or canary deployment strategy
