# Food Distributor E-Commerce: Cloud Infrastructure

Cloud infrastructure workstream for a medium-sized food distributor's direct-to-customer ordering and logistics platform. This repository holds the infrastructure code, design documents, and test evidence for the IT473 team project.

## Team

| Name | Role |
|---|---|
| [Toryn] | Infrastructure lead |
| [Toryn] | Project manager |
| [Toryn] | Application lead |
| [Toryn] | Database lead |
| [Toryn] | Security and DevOps lead |
| [Toryn] | Test lead |

## Architecture Summary

- Provider: AWS, Region us-west-2
- One VPC (10.0.0.0/16) across two Availability Zones
- Public subnets: Application Load Balancer and NAT Gateway
- Private app subnets: EC2 Auto Scaling group
- Private database subnets: Amazon RDS PostgreSQL (Multi-AZ)
- Supporting services: S3, CloudFront, IAM, Secrets Manager, CloudWatch
- Infrastructure is defined as code with AWS CloudFormation

## Repository Structure

| Folder | Contents |
|---|---|
| `templates/` | CloudFormation templates |
| `docs/` | Design documents, IP plan, diagrams, and evidence by unit |
| `tests/` | Test plans and results |

## Documents

- [IP address plan](docs/unit3/ip-plan.md)
- Architecture diagram: `docs/unit3/architecture.png`

## How to Deploy (Unit 3 network stack)

> **Status:** The template is ready in `templates/network.yaml` and passes cfn-lint. Do not deploy until the team confirms the AWS account, region (us-west-2), and budget. The NAT Gateway costs money while it exists, so delete the stack when finished.

1. Configure the AWS CLI with credentials for the team account.
2. Validate the template:
   `aws cloudformation validate-template --template-body file://templates/network.yaml`
3. Create the stack:
   `aws cloudformation create-stack --stack-name fd-dev-network --template-body file://templates/network.yaml`
4. Delete the stack when finished to avoid charges:
   `aws cloudformation delete-stack --stack-name fd-dev-network`

## Working Agreements

- Changes go through a branch and a pull request with at least one review.
- Never commit secrets, keys, or credentials.
- Use the naming convention `fd-<env>-<resource>`, for example `fd-dev-vpc`.

## Course

IT473, Cloud Infrastructure project.