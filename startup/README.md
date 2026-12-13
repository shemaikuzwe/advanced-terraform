# Startup

![Architecture](architecture.png)

One EC2 box in the **default VPC**, backed by RDS and S3. The smallest setup
that actually runs the app.

## What it creates

- **EC2** `web1` (t3.micro, Ubuntu AMI) — installs nginx via `user_data`, SSH/HTTP
  open to the world. Uses your `~/.ssh/id_ed25519.pub`.
- **RDS** Postgres 17 (`db.t4g.large`, 20 GB, port **4510**) in the default
  subnets. Credentials live in Secrets Manager.
- **S3** bucket `intech` — private, versioned.
- **Docker?** not needed to deploy; the app source is in `../initech`.

## Deploy

Requires an SSH key at `~/.ssh/id_ed25519.pub` and AWS credentials with default
region set.

```sh
terraform init
terraform apply
terraform output publicIp
```

## Variables

| Name | Default | Purpose |
| --- | --- | --- |
| `db_user` | `postgres` | RDS master username |
| `db_name` | `first` | Initial database name |

## Outputs

`publicIp`, `arn`, `db_endpoint`, `db_port`, `bucket_name`, `db_secret_arn`

## Limitations

Shared default VPC/security group, no load balancer, no TLS, single AZ. Good
enough to demo, not to operate.
