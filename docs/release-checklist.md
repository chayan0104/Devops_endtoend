# Release Checklist

## Pre-Release

- [ ] All pipeline stages passed.
- [ ] Sonar quality gate is green.
- [ ] OWASP and Trivy findings reviewed.
- [ ] Terraform plan reviewed and approved.
- [ ] Backup completed to S3.

## Deployment

- [ ] Deploy to `dev` overlay and run smoke tests.
- [ ] Promote image tags for prod.
- [ ] Deploy to `prod` overlay.
- [ ] Verify rollout status and ingress access.

## Post-Release

- [ ] Monitor CPU/memory and error rate for 30 min.
- [ ] Capture release notes and incident observations.
- [ ] If needed, execute rollback and create follow-up issue.
