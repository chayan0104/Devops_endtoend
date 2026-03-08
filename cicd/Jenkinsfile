def notifyChatOps(String status) {
  def message = "Jenkins ${status}: ${env.JOB_NAME} #${env.BUILD_NUMBER} - ${env.BUILD_URL}"

  catchError(buildResult: 'SUCCESS', stageResult: 'FAILURE') {
    withCredentials([string(credentialsId: 'slack-webhook-url', variable: 'SLACK_WEBHOOK')]) {
      sh """
        curl -sS -X POST -H 'Content-type: application/json' \
          --data '{"text":"${message}"}' \
          "\$SLACK_WEBHOOK" >/dev/null
      """
    }
  }

  catchError(buildResult: 'SUCCESS', stageResult: 'FAILURE') {
    withCredentials([string(credentialsId: 'teams-webhook-url', variable: 'TEAMS_WEBHOOK')]) {
      sh """
        curl -sS -X POST -H 'Content-type: application/json' \
          --data '{"text":"${message}"}' \
          "\$TEAMS_WEBHOOK" >/dev/null
      """
    }
  }
}

pipeline {
  agent any

  options {
    buildDiscarder(logRotator(numToKeepStr: '20'))
    disableConcurrentBuilds()
    timestamps()
  }

  parameters {
    booleanParam(name: 'APPLY_INFRA', defaultValue: false, description: 'Apply Terraform changes')
    booleanParam(name: 'DEPLOY_APP', defaultValue: false, description: 'Deploy application')
    booleanParam(name: 'USE_GITOPS', defaultValue: true, description: 'Use Argo CD GitOps deployment mode')
    booleanParam(name: 'CHATOPS_ENABLED', defaultValue: true, description: 'Send Slack/Teams notifications')
    booleanParam(name: 'RUN_LOAD_TEST', defaultValue: false, description: 'Run k6 load test after deployment')
    choice(name: 'CHECKOV_MODE', choices: ['soft', 'strict'], description: 'IaC scan mode. soft=report only, strict=fail pipeline')
    string(name: 'SMOKE_URL', defaultValue: '', description: 'Base URL for smoke test (e.g., http://alb-dns-name)')
    string(name: 'GITOPS_REPO_URL', defaultValue: '', description: 'HTTPS Git URL for Argo CD repo (same repo or dedicated GitOps repo)')
    string(name: 'GITOPS_BRANCH', defaultValue: 'main', description: 'GitOps branch name')
    choice(name: 'TARGET_OVERLAY', choices: ['dev', 'prod'], description: 'Kubernetes overlay target')
  }

  environment {
    APP_NAME = 'devsecops-store'
    BACKEND_IMAGE = 'devsecops/backend'
    FRONTEND_IMAGE = 'devsecops/frontend'
    IMAGE_TAG = "${env.BUILD_NUMBER}"
    TF_DIR = 'infra/terraform/envs/dev'
    AWS_DEFAULT_REGION = 'ap-south-1'
    NEXUS_RELEASES_URL = 'http://localhost:8082/repository/maven-releases/'
    NEXUS_SNAPSHOTS_URL = 'http://localhost:8082/repository/maven-snapshots/'
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Secrets Scan (Gitleaks)') {
      steps {
        sh 'bash scripts/gitleaks_scan.sh'
      }
    }

    stage('Backend Build + Test') {
      steps {
        sh 'mvn -f app/backend/pom.xml clean verify'
      }
      post {
        always {
          junit 'app/backend/target/surefire-reports/*.xml'
        }
      }
    }

    stage('Frontend Build + Test') {
      steps {
        sh '''
          cd app/frontend
          npm install
          npm run test
          npm run build
        '''
      }
    }

    stage('SonarQube Scan') {
      steps {
        withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
          withSonarQubeEnv('sonarqube-local') {
            sh '''
              mvn -f app/backend/pom.xml sonar:sonar \
                -Dsonar.projectKey=devsecops-backend \
                -Dsonar.projectName=devsecops-backend \
                -Dsonar.token=$SONAR_TOKEN
            '''
          }
        }
      }
    }

    stage('Quality Gate') {
      steps {
        timeout(time: 10, unit: 'MINUTES') {
          waitForQualityGate abortPipeline: true
        }
      }
    }

    stage('OWASP Dependency Check') {
      steps {
        sh '''
          mkdir -p reports/dependency-check
          docker run --rm \
            -v "$PWD:/src" \
            owasp/dependency-check:latest \
            --scan /src \
            --project devsecops-store \
            --format HTML \
            --out /src/reports/dependency-check
        '''
      }
    }

    stage('Trivy Scan') {
      steps {
        sh '''
          trivy fs --severity HIGH,CRITICAL --exit-code 1 .
          trivy config --severity HIGH,CRITICAL --exit-code 1 .
        '''
      }
    }

    stage('Dockerfile Lint (Hadolint)') {
      steps {
        sh 'bash scripts/hadolint_scan.sh'
      }
    }

    stage('Publish Artifact to Nexus') {
      when {
        branch 'main'
      }
      steps {
        withCredentials([usernamePassword(credentialsId: 'nexus-creds', usernameVariable: 'NEXUS_USER', passwordVariable: 'NEXUS_PASS')]) {
          sh '''
            mvn -f app/backend/pom.xml -DskipTests deploy \
              -s cicd/maven-settings.xml \
              -Dnexus.releases.url="${NEXUS_RELEASES_URL}" \
              -Dnexus.snapshots.url="${NEXUS_SNAPSHOTS_URL}"
          '''
        }
      }
    }

    stage('Docker Build') {
      steps {
        sh '''
          docker build -t ${BACKEND_IMAGE}:${IMAGE_TAG} -f docker/backend.Dockerfile .
          docker build -t ${FRONTEND_IMAGE}:${IMAGE_TAG} -f docker/frontend.Dockerfile .
        '''
      }
    }

    stage('Docker Image Scan') {
      steps {
        sh '''
          trivy image --severity HIGH,CRITICAL --exit-code 1 ${BACKEND_IMAGE}:${IMAGE_TAG}
          trivy image --severity HIGH,CRITICAL --exit-code 1 ${FRONTEND_IMAGE}:${IMAGE_TAG}
        '''
      }
    }

    stage('Docker Push') {
      when {
        branch 'main'
      }
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_PASS')]) {
          sh '''
            echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
            docker tag ${BACKEND_IMAGE}:${IMAGE_TAG} $DOCKER_USER/devsecops-backend:${IMAGE_TAG}
            docker tag ${FRONTEND_IMAGE}:${IMAGE_TAG} $DOCKER_USER/devsecops-frontend:${IMAGE_TAG}
            docker push $DOCKER_USER/devsecops-backend:${IMAGE_TAG}
            docker push $DOCKER_USER/devsecops-frontend:${IMAGE_TAG}
          '''
        }
      }
    }

    stage('Update GitOps Manifests') {
      when {
        allOf {
          branch 'main'
          expression { return params.DEPLOY_APP && params.USE_GITOPS }
        }
      }
      steps {
        script {
          if (!params.GITOPS_REPO_URL?.trim()) {
            error('GITOPS_REPO_URL is required when USE_GITOPS=true')
          }
        }
        withCredentials([usernamePassword(credentialsId: 'gitops-creds', usernameVariable: 'GIT_USER', passwordVariable: 'GIT_PASS')]) {
          sh '''
            bash scripts/update_kustomize_tags.sh ${TARGET_OVERLAY} ${IMAGE_TAG} ${IMAGE_TAG}
            git config user.email "jenkins-bot@local"
            git config user.name "jenkins-bot"

            if ! git diff --quiet; then
              git add k8s/overlays/${TARGET_OVERLAY}/kustomization.yaml
              git commit -m "chore(gitops): update ${TARGET_OVERLAY} image tags to ${IMAGE_TAG}"
              CLEAN_URL=$(echo "${GITOPS_REPO_URL}" | sed 's#^https://##')
              git push "https://${GIT_USER}:${GIT_PASS}@${CLEAN_URL}" HEAD:${GITOPS_BRANCH}
            else
              echo "No manifest changes to commit."
            fi
          '''
        }
      }
    }

    stage('Terraform Plan') {
      steps {
        sh 'bash scripts/checkov_scan.sh ${CHECKOV_MODE}'
        dir("${TF_DIR}") {
          sh '''
            terraform init
            terraform validate
            terraform plan -out=tfplan
          '''
        }
      }
    }

    stage('Terraform Apply') {
      when {
        expression { return params.APPLY_INFRA }
      }
      steps {
        dir("${TF_DIR}") {
          sh 'terraform apply -auto-approve tfplan'
        }
      }
    }

    stage('Ansible Configure') {
      when {
        expression { return params.APPLY_INFRA }
      }
      steps {
        sh 'ansible-playbook -i infra/ansible/inventory/dev.ini infra/ansible/playbooks/site.yml'
      }
    }

    stage('Apply Argo CD App Definitions') {
      when {
        expression { return params.DEPLOY_APP && params.USE_GITOPS }
      }
      steps {
        script {
          if (!params.GITOPS_REPO_URL?.trim()) {
            error('GITOPS_REPO_URL is required when USE_GITOPS=true')
          }
        }
        sh '''
          APP_FILE="k8s/addons/argocd/application-${TARGET_OVERLAY}.yaml"
          if [ ! -f "$APP_FILE" ]; then
            echo "Missing Argo CD application file: $APP_FILE"
            exit 1
          fi

          sed "s#https://github.com/your-org/your-repo.git#${GITOPS_REPO_URL}#g" "$APP_FILE" > /tmp/argocd-app.yaml
          kubectl apply -f k8s/addons/argocd/project.yaml
          kubectl apply -f /tmp/argocd-app.yaml
        '''
      }
    }

    stage('Deploy to Kubernetes (Direct)') {
      when {
        expression { return params.DEPLOY_APP && !params.USE_GITOPS }
      }
      steps {
        sh '''
          kubectl apply -k k8s/overlays/${TARGET_OVERLAY}
          kubectl rollout status deploy/devsecops-backend -n ${TARGET_OVERLAY} --timeout=180s
          kubectl rollout status deploy/devsecops-frontend -n ${TARGET_OVERLAY} --timeout=180s
        '''
      }
    }

    stage('Smoke Test') {
      when {
        expression { return params.DEPLOY_APP && params.SMOKE_URL?.trim() }
      }
      steps {
        sh 'python3 scripts/smoke_test.py --base-url "${SMOKE_URL}"'
      }
    }

    stage('Load Test (k6)') {
      when {
        expression { return params.DEPLOY_APP && params.RUN_LOAD_TEST && params.SMOKE_URL?.trim() }
      }
      steps {
        sh '''
          docker run --rm \
            -e BASE_URL="${SMOKE_URL}" \
            -v "$PWD:/scripts" \
            grafana/k6:0.54.0 run /scripts/scripts/load_test.js
        '''
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'reports/**', allowEmptyArchive: true
    }
    success {
      script {
        if (params.CHATOPS_ENABLED) {
          notifyChatOps('SUCCESS')
        }
      }
    }
    failure {
      script {
        if (params.CHATOPS_ENABLED) {
          notifyChatOps('FAILURE')
        }
      }
    }
  }
}
