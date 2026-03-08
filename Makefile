.PHONY: backend-test frontend-test scan scan-secrets scan-dockerfiles scan-iac docker-build app-up k8s-dev k8s-prod tools-up obs-up obs-k8s falco-install argocd-install load-test

backend-test:
	mvn -f app/backend/pom.xml clean test

frontend-test:
	cd app/frontend && npm install && npm run test

scan:
	bash scripts/trivy_scan.sh

scan-secrets:
	bash scripts/gitleaks_scan.sh

scan-dockerfiles:
	bash scripts/hadolint_scan.sh

scan-iac:
	bash scripts/checkov_scan.sh soft

docker-build:
	docker build -t devsecops/backend:latest -f docker/backend.Dockerfile .
	docker build -t devsecops/frontend:latest -f docker/frontend.Dockerfile .

app-up:
	docker compose -f docker/docker-compose.app.yml up --build -d

k8s-dev:
	bash scripts/deploy_k8s.sh dev

k8s-prod:
	bash scripts/deploy_k8s.sh prod

tools-up:
	docker compose -f docker/docker-compose.tools.yml up -d

obs-up:
	docker compose -f docker/docker-compose.observability.yml up -d

obs-k8s:
	kubectl apply -k k8s/addons/observability

falco-install:
	bash scripts/install_falco.sh

argocd-install:
	bash scripts/install_argocd.sh

load-test:
	docker run --rm -e BASE_URL=http://localhost:8080 -v "$$(pwd):/scripts" grafana/k6:0.54.0 run /scripts/scripts/load_test.js
