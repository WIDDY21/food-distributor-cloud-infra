# Unit 7 Readiness Review: fd-dev Release Candidate v1.0.0-rc1

Date: 2026-12-29
Repository: WIDDY21/food-distributor-cloud-infra
Region: us-east-2
Candidate: tag `v1.0.0-rc1` on commit `da1539b` (pipeline run #5 passed in 57 s)

## Decision

**Conditional GO** for the dev environment (fd-dev) as the release candidate. **NO-GO for production use of the database** until the restore validation is repeated with real application data (see open item 1).

## Evidence

| Area | Result | Evidence |
|------|--------|----------|
| CI validation on pull requests | Pass: cfn-lint and syntax checks | PR #9, PR #10 checks |
| Automated deployment from `main` | Pass after two defects fixed | Run #4 (re-run green, 35 s) |
| Automated deployment from release tag | Pass | Run #5, tag `v1.0.0-rc1` (57 s) |
| Authentication | GitHub OIDC to role `fd-github-deploy`, no stored AWS keys | `bootstrap/cicd-oidc.yaml`, run #4 credentials step |
| Smoke test | Stack status and ALB HTTP 200 check in pipeline | `tests/smoke.sh`, run #5 |
| Documentation | Runbook, as-built diagram, cost estimate, defect log committed | `docs/` (merged) |

## Defects

| ID | Summary | Status |
|----|---------|--------|
| 1 | OIDC role assumption denied: trust policy lacked GitHub immutable subject | Closed (PR #10) |
| 2 | Deploy failed: `ALERT_EMAIL` secret missing | Closed |
| 3 | Node.js 20 deprecation warning in Actions | Open, low |
| 4 | Restore validation limitation: `fooddist` had zero user tables | Open, known limitation |
| 5 | Release candidate tag run | No defect |

Full detail: `docs/defect-log.md`.

## Open items and risks

1. Restore proof: rerun a point-in-time restore with a marker table or real data and confirm the data returns. Owner: project lead. Required before production.
2. OIDC trust changes must be deployed manually, since the pipeline role cannot edit its own trust policy. Documented in the runbook, section 6.
3. Node.js 20 deprecation: bump action versions when newer majors are available.
4. Cost: estimated about $124 per month, mostly fixed hourly charges (NAT gateway, Multi-AZ RDS, ALB, EC2). Assumptions are listed in `docs/cost-estimate.md`. Dev can be scheduled off-hours to reduce this.
5. WAF billing model changes on 2027-02-01. Re-check the cost line then.

## Go/no-go criteria

| Criterion | Met? |
|-----------|------|
| Pipeline deploys from GitHub without manual steps | Yes |
| Release candidate deployed and smoke-tested | Yes |
| Defects logged with root cause and fix | Yes |
| Handoff package (runbook, diagram, cost) delivered | Yes |
| Backup and restore proven with real data | No (open item 1) |

## Sign-off

Prepared by: Toryn Wilson
Decision: Conditional GO (dev); restore validation required before production.
