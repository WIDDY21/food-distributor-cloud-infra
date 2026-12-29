# Runbook: food-distributor-cloud-infra (fd-dev, us-east-2)

Repo: `WIDDY21/food-distributor-cloud-infra`
Pipeline: `.github/workflows/deploy.yml`
Deploy role: `arn:aws:iam::524065749535:role/fd-github-deploy` (assumed through GitHub OIDC)
Stacks: `fd-bootstrap-cicd`, `fd-dev-network`, `fd-dev-data`, `fd-dev-compute`, `fd-dev-monitoring`, `fd-dev-waf`, `fd-dev-budgets`

## 1. Normal deployment

1. Create a branch and change templates or scripts.
2. Open a pull request. The `validate` job runs `cfn-lint` and syntax checks. The `deploy` job is skipped on PRs.
3. When `validate` is green, merge to `main`.
4. The push to `main` runs `validate`, then `deploy`: it assumes the deploy role, runs `scripts/deploy.sh` for the stacks, then `tests/smoke.sh`.
5. Confirm the run is green in the Actions tab, and that the smoke test ends with HTTP 200 from the ALB.

## 2. Release

1. On an up-to-date `main`: `git tag -a vX.Y.Z -m "message"` then `git push origin vX.Y.Z`.
2. Tags matching `v*` trigger the same deploy workflow. Release candidate `v1.0.0-rc1` passed in 57 seconds (run #5).

## 3. Re-running a failed deployment

1. Open the failed run in the Actions tab.
2. Click Re-run jobs, then Re-run failed jobs. The run reuses the same commit.
3. If the failure was a missing secret or permission, fix that first, then re-run.

## 4. Rollback

1. Revert the faulty commit on a branch (`git revert <sha>`), open a PR, merge. The pipeline redeploys the previous template state.
2. For a failed stack update, CloudFormation rolls back automatically. Check stack events: `aws cloudformation describe-stack-events --stack-name <name> --region us-east-2`.
3. If a stack is stuck in `UPDATE_ROLLBACK_FAILED`, resolve the blocking resource, then continue the rollback from the CloudFormation console.

## 5. Secrets and configuration

- `ALERT_EMAIL` is a GitHub repository secret (Settings, Secrets and variables, Actions). To change it, update the secret and re-run the pipeline so the alerting stack picks it up. Confirm the new SNS subscription from the email.
- Never put tokens or credentials in the repo or in logs.

## 6. Changing the OIDC trust (manual only)

The pipeline role cannot edit its own trust policy, so changes to `bootstrap/cicd-oidc.yaml` must be deployed by an administrator:

1. Edit the template on a branch and open a PR.
2. Deploy the stack manually with admin credentials: `aws cloudformation deploy --stack-name fd-bootstrap-cicd --template-file bootstrap/cicd-oidc.yaml --capabilities CAPABILITY_NAMED_IAM --region us-east-2` (add any parameters the template requires).
3. Merge the PR so the repo matches the account.
4. The trust policy accepts both name-based and immutable GitHub subjects for `main` and `v*` tags. See defect 1 in `docs/defect-log.md`.

## 7. Database recovery (RDS `fd-dev-postgres`)

- Engine: PostgreSQL on db.t4g.micro, Multi-AZ, 20 GB.
- Point-in-time restore creates a new instance: `aws rds restore-db-instance-to-point-in-time --source-db-instance-identifier fd-dev-postgres --target-db-instance-identifier fd-dev-postgres-restore --use-latest-restorable-time --region us-east-2`.
- Verify the restored instance, repoint the application, then delete the old instance only after sign-off.
- Known limitation: the restore test found zero user tables in `fooddist`, so data integrity after restore has not been proven with application data. Re-run the test with a marker table before production use.

## 8. Troubleshooting

| Symptom | Likely cause | Action |
|---------|--------------|--------|
| Credentials step fails | OIDC subject or audience not allowed by trust policy | Check CloudTrail `AssumeRoleWithWebIdentity` event and the role trust policy (section 6) |
| `set ALERT_EMAIL` error in Deploy stacks | Secret missing | Add `ALERT_EMAIL` repository secret and re-run |
| AccessDenied in Deploy stacks | Deploy role lacks an action | Add the named action to the role in the bootstrap stack and deploy manually |
| Smoke test fails | Stack not in a complete state, or ALB unhealthy | Check stack status, target group health, instance logs |
| Node.js 20 deprecation warning | GitHub runner change | Informational; bump action versions later |

## 9. Cost control

See `docs/cost-estimate.md`. Biggest levers: stop dev outside working hours, single-AZ RDS in dev, and removing the NAT gateway if not needed.
