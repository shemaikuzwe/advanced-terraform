# Scale

![Architecture](architecture.png)

Containers on ECS Fargate behind CloudFront, built from small reusable modules.
This is the layout the [`../enterprise`](../enterprise) stack reuses.

## Modules

| Module | Creates |
| --- | --- |
| `network` | VPC + subnet calculator: public, private, database subnets across 2 AZs, NAT, security groups |
| `cluster` | ECS Fargate cluster (Fargate + Fargate Spot), internal ALB, CloudFront VPC origin |
| `database` | RDS Postgres 17 in the database subnets |
| `ecr` | Image repository with a 30-image lifecycle policy |
| `service` | Target group, listener rule, and the ECS service / task definition |
| `environment` | Wires the above together, plus S3 receipts bucket and bastion |

## Deploy

1. Create a Tailscale auth key at <https://console.tailscale.com/admin/settings/keys>.
2. Set `ts_key` in a tfvars file:

```hcl
ts_key = "tskey-auth-..."
```

```sh
terraform init
terraform apply -var-file example.tfvars
```

3. Build and push the app image to the ECR repo:

```sh
aws ecr get-login-password | docker login --username AWS --password-stdin "$(terraform output -raw repository_url)"
docker build -t "$(terraform output -raw repository_url):latest" ../initech
docker push "$(terraform output -raw repository_url):latest"
```

4. Restart the service to pull the new image (ECS uses `:latest`).

The app is reachable at `terraform output lb_dns_name` (via CloudFront:
`cf_domain_name`).

## Bastion

A private EC2 instance runs Tailscale as a subnet router, so devs can reach the
private subnets. Its SSH key is stored in SSM at
`/<name>/bastion/private-key`. See [`../vpn`](../vpn) for the manual walkthrough.

## Variables

| Name | Purpose |
| --- | --- |
| `ts_key` | Tailscale auth key for the bastion |
| `db_port` | Database port (default 5432) |

The environment name comes from `main.tf` (`initech-staging`).

## Outputs

`cf_domain_name`, `vpc_id`, `cluster_arn`, `repository_url`, `lb_dns_name`,
`bucket_name`, `bucket_endpoint`

## Reference

- [ECS Fargate example](https://github.com/terraform-aws-modules/terraform-aws-ecs/blob/master/examples/fargate/main.tf)
