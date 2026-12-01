# IP Address Plan: Food Distributor E-Commerce Cloud Infrastructure

**VPC name:** fd-dev-vpc  
**VPC CIDR:** 10.0.0.0/16  
**Region:** us-west-2  
**Availability Zones:** us-west-2a, us-west-2b

| Subnet name | Tier | AZ | CIDR | Usable IPs | Route to 0.0.0.0/0 | Hosts |
|---|---|---|---|---|---|---|
| fd-dev-public-a | Public | A | 10.0.1.0/24 | 251 | Internet Gateway | ALB, NAT Gateway |
| fd-dev-public-b | Public | B | 10.0.2.0/24 | 251 | Internet Gateway | ALB |
| fd-dev-app-a | Private app | A | 10.0.11.0/24 | 251 | NAT Gateway | EC2 Auto Scaling group |
| fd-dev-app-b | Private app | B | 10.0.12.0/24 | 251 | NAT Gateway | EC2 Auto Scaling group |
| fd-dev-db-a | Private DB | A | 10.0.21.0/24 | 251 | None (local only) | RDS primary |
| fd-dev-db-b | Private DB | B | 10.0.22.0/24 | 251 | None (local only) | RDS standby |

## Security group chain

| Security group | Inbound allowed from | Port |
|---|---|---|
| fd-dev-alb-sg | Internet (0.0.0.0/0) | 443 (and 80 for redirect) |
| fd-dev-app-sg | fd-dev-alb-sg | Application port (for example 8080) |
| fd-dev-db-sg | fd-dev-app-sg | 5432 (PostgreSQL) |

## Notes
- AWS reserves 5 addresses per subnet, leaving 251 usable in each /24.
- Unused ranges (10.0.3.0 onward, and so on) are held for future subnets.
- The database tier has no internet route.
- A single NAT Gateway is used to control cost; this is a documented tradeoff.
