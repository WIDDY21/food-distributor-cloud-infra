# Cost Estimate: fd-dev (us-east-2)

Basis: on-demand pricing, 730 hours per month, resources inferred from the live account on 2026-12-29 (stacks `fd-dev-network`, `fd-dev-data`, `fd-dev-compute`, `fd-dev-monitoring`, `fd-dev-waf`, `fd-dev-budgets`, `fd-bootstrap-cicd`).

Confirmed from the account: 2 x t3.micro instances (`fd-dev-app`), 1 RDS instance `fd-dev-postgres` (db.t4g.micro, PostgreSQL, Multi-AZ, 20 GB), 1 NAT gateway.
Assumed (not confirmed): traffic volumes, EBS size, WAF rule count, alarm count, log volume, and key/secret counts.

| Item | Basis | Monthly (USD) |
|------|-------|---------------|
| EC2 app instances | 2 x t3.micro on-demand @ $0.0104/hr | $15.18 |
| EBS root volumes | 2 x 8 GB gp3 @ $0.08/GB-mo (assumed size) | $1.28 |
| RDS instance | db.t4g.micro PostgreSQL Multi-AZ @ $0.032/hr | $23.36 |
| RDS storage | 20 GB Multi-AZ @ $0.23/GB-mo (assumed gp3) | $4.60 |
| NAT gateway hours | 1 gateway @ $0.045/hr | $32.85 |
| NAT data processing | 10 GB/mo (assumed) @ $0.045/GB | $0.45 |
| Application Load Balancer | $0.0225/hr + ~1 LCU @ $0.008/hr (assumed light traffic) | $22.27 |
| Public IPv4 addresses | 3 in use (2 ALB zones + 1 NAT) @ $0.005/hr (assumed count) | $10.95 |
| AWS WAF | 1 web ACL $5 + 3 rules $3 + ~1M requests $0.60 (assumed) | $8.60 |
| CloudWatch, SNS, logs | ~6 alarms @ $0.10 + ~$2 logs (assumed) | $2.60 |
| KMS and Secrets Manager | 1 key $1 + 1 secret $0.40 (assumed) | $1.40 |
| AWS Budgets / CloudTrail mgmt events | First budgets free; management trail free | $0.00 |
| GitHub Actions / OIDC | Public/free tier minutes; OIDC has no AWS charge | $0.00 |
| **Total** | | **$123.54** |

## Cost drivers

- The NAT gateway (about $33 per month before data) and Multi-AZ RDS (about $23 per month for compute) are the two largest fixed costs after the app instances and ALB.
- Idle cost is close to the full total, because most items bill by the hour whether or not there is traffic.
- Rates used: NAT $0.045/hr + $0.045/GB; ALB $0.0225/hr + $0.008 per LCU-hr; RDS db.t4g.micro $0.016/hr single-AZ and $0.032/hr Multi-AZ; WAF web ACL $5/month, rule $1/month, protected-resource charge $0.01/hr. EC2 t3.micro ($0.0104/hr) and EBS/Multi-AZ storage rates are published AWS list prices not re-checked here.
- AWS WAF moves to per-protected-resource billing from February 1, 2027, so re-check that line then.

## Ways to reduce cost

- Stop or schedule the dev environment outside working hours: EC2 stops cleanly, and RDS can be stopped for up to 7 days at a time.
- Use single-AZ RDS in dev to halve instance and storage cost, at the loss of failover.
- Replace the NAT gateway with VPC endpoints for S3 and other AWS services if outbound internet access is not needed.
- Keep the AWS Budgets alert (`fd-dev-budgets`) in place.
