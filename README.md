# Initech — AWS Terraform Journey

Same app ([initech](initech/)), three infrastructure stages, each more
production-like than the last.

| Stage | Compute | Entry point | Notes |
| --- | --- | --- | --- |
| [startup](startup/) | Single EC2 instance  | Public IP | Default VPC, RDS, S3. Fastest path to "it's on AWS". |
| [scale](scale/) | ECS on Fargate | CloudFront → internal ALB | Reusable modules, Tailscale bastion, ECR builds. |
| [enterprise](enterprise/) | EKS  | CloudFront → internal ALB | Private subnets, pod identity, Gateway API. |

```
startup      one box, default VPC
scale        containers on ECS with reusable modules
enterprise   managed Kubernetes (EKS) on a real VPC
```

The app is a SvelteKit expense tracker: Postgres for data, S3 for receipt
photos.

## Layout

- `startup/` — standalone root module (EC2 + RDS + S3).
- `scale/` — composable modules (`network`, `cluster`, `database`, `ecr`,
  `service`) plus an `environment` that wires them together.
- `enterprise/` — EKS stack; reuses `scale/network`, `scale/ecr`,
  `scale/database`.
- `vpn/` — standalone Tailscale bastion (used by `scale`). See
  [vpn/README.md](vpn/README.md).
- `initech/` — the application. See [initech/README.md](initech/README.md).

## Using a stage

Each stage is an independent Terraform root. Pick one:

```sh
cd startup        # or scale / enterprise
terraform init
terraform plan
terraform apply
```

Each stage README lists what it creates, required variables, and outputs.
