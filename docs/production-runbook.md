# Production Runbook

## Service Health

- Backend readiness: `/actuator/health/readiness`
- Backend liveness: `/actuator/health/liveness`
- Frontend health: `/healthz`

## Common Incidents

### Deployment stuck

1. `kubectl get pods -n <env>`
2. `kubectl describe pod <pod> -n <env>`
3. `kubectl logs <pod> -n <env>`
4. Roll back:
   - `kubectl rollout undo deployment/devsecops-backend -n <env>`
   - `kubectl rollout undo deployment/devsecops-frontend -n <env>`

### ALB returns 5xx

1. Confirm target health in AWS target group.
2. Check k3s node security group allows NodePort `30080`.
3. Verify ingress controller is running.

### High vulnerability findings

1. Review Trivy/OWASP reports in Jenkins artifacts.
2. Patch dependency versions.
3. Re-run pipeline and verify gate passes.
