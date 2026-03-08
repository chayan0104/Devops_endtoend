# Platform Add-ons

## 1. Nexus (Internal Artifact Repository)

1. Start tooling stack:
   - `docker compose -f docker/docker-compose.tools.yml up -d`
2. Open Nexus:
   - `http://localhost:8082`
3. Get initial password:
   - `docker exec nexus cat /nexus-data/admin.password`
4. Bootstrap repositories:
   - `bash scripts/bootstrap_nexus_repos.sh http://localhost:8082 admin <admin-password>`
5. Jenkins uses:
   - `cicd/maven-settings.xml`
   - `nexus-creds` Jenkins credential

## 2. Prometheus + Grafana (Observability)

Local mode:

- `docker compose -f docker/docker-compose.observability.yml up -d`
- Prometheus: `http://localhost:9090`
- Grafana: `http://localhost:3001` (admin / admin123)

Kubernetes mode:

- `kubectl apply -k k8s/addons/observability`
- `kubectl -n monitoring port-forward svc/grafana 3001:3000`

## 3. Falco (Runtime Threat Detection)

- `bash scripts/install_falco.sh`
- Verify:
  - `kubectl get pods -n falco`
  - `kubectl logs -n falco -l app.kubernetes.io/name=falco --tail=50`

Values file:

- `k8s/addons/falco/falco-values.yaml`

## 4. Argo CD (GitOps)

1. Install Argo CD:
   - `bash scripts/install_argocd.sh`
2. Apply project/apps:
   - `kubectl apply -k k8s/addons/argocd`
3. Update repo URL in application files:
   - `k8s/addons/argocd/application-dev.yaml`
   - `k8s/addons/argocd/application-prod.yaml`

## 5. ChatOps (Slack + Teams)

Add Jenkins credentials:

- `slack-webhook-url` (Secret Text)
- `teams-webhook-url` (Secret Text)

Pipeline sends notifications in `post` block for success/failure when `CHATOPS_ENABLED=true`.
