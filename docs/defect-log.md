# Unit 7 Defect Log

Project: food-distributor-cloud-infra
Region: us-east-2
Release candidate: v1.0.0-rc1 (tagged on `main`, commit da1539b)

| ID | Found in | Severity | Symptom | Root cause | Fix | Status |
|----|----------|----------|---------|------------|-----|--------|
| 1 | Actions run #2 (push to `main`, af56c84) | High | `configure-aws-credentials` failed; OIDC role assumption denied on first deploy. No stacks were changed. | The IAM trust policy for `fd-github-deploy` allowed only the name-based subject. GitHub sent the immutable subject (`repo:WIDDY21@84620596/food-distributor-cloud-infra@1478685382:ref:refs/heads/main`). CloudTrail showed the denied `AssumeRoleWithWebIdentity` call. | PR #10 updated `bootstrap/cicd-oidc.yaml` to accept immutable subjects for `main` and `v*` tags, alongside the name-based subjects. Bootstrap stack `fd-bootstrap-cicd` was redeployed manually first, because the pipeline role cannot edit its own trust policy. | Closed (run #4 passed credentials step) |
| 2 | Actions run #4, attempt 1 (da1539b) | Medium | `Deploy stacks` failed in 5 s: `scripts/deploy.sh: line 6: ALERT_EMAIL: set ALERT_EMAIL`. Smoke test skipped. | The `ALERT_EMAIL` repository secret had never been created, so the workflow passed an empty value and the script's required-variable check stopped it. | Added the `ALERT_EMAIL` repository secret and used "Re-run failed jobs" on the same commit. | Closed (run #4 attempt 2: validate 16 s, deploy 25 s, success) |
| 3 | Actions run #4 annotations | Low | Warning: Node.js 20 is deprecated; `actions/checkout@v4` and `aws-actions/configure-aws-credentials@v4` are being forced to run on Node.js 24. | GitHub runner deprecation of the Node.js 20 runtime for JavaScript actions. | None yet. Plan: bump to newer action major versions when available. | Open (accepted risk) |
| 4 | Earlier restore validation (Unit 6) | Low | The `fooddist` database had zero user tables, so the restore test could not confirm real application data. | No application schema was loaded before the test. | Carry forward as a known limitation. Re-run the restore test with a marker table before production use. | Open (known limitation) |
| 5 | Run #5 (tag `v1.0.0-rc1`, da1539b) | None | No defect. The tag-triggered run assumed the role, deployed and passed the smoke test in 57 s. | n/a | n/a | Passed |

## Evidence

- Run #2: failed (credentials step), screenshot saved under `docs/evidence/`
- Run #3: PR #10 validation passed
- Run #4: failed on first attempt, passed on re-run (screenshots under `docs/evidence/`)
- Run #5: v1.0.0-rc1 tag run passed in 57 s (screenshot `docs/evidence/unit7-rc1-tag-run-green.png`)

## Notes

- Owner and repo IDs in defect 1 are from the CloudTrail event; replace the placeholders with the values you recorded.
- Secrets and tokens are never recorded in this log.
