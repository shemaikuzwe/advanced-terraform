# Enterprise

![Architecture](architecture.png)

EKS on a private VPC, served through CloudFront. Reuses the network, ECR, and
database modules from [`../scale`](../scale).

## What it creates

- **VPC** (2 AZs, single NAT) with private, public, and database subnets.
- **EKS** 1.33 in Auto mode (`general-purpose` pool); pods run on Fargate.
- **CloudFront** → VPC origin → internal ALB (Gateway API `Gateway`/`HTTPRoute`).
- **ECR** repository for the app image.
- **RDS** Postgres 17 in the database subnets, restricted to the cluster SG.
- **S3** `initech-staging-receipts`, CORS limited to the CloudFront domain.
- **Pod identity** role for namespace `app` / service account `initech` with
  S3 + Secrets Manager access.

## Deploy

```sh
terraform init
terraform apply
```

Then point kubectl at the cluster and deploy the manifests:

```sh
$(terraform output -raw connect_kubectl)
$(terraform output -raw use_context)

# one-time CRDs, see k8s/README.md
kubectl apply -f k8s/gatewayClass.yaml
kubectl apply -f k8s/gateway.yaml
kubectl apply -f k8s/serviceAccount.yaml
kubectl apply -f k8s/service/
```

Push the app image to the ECR repository from `terraform output repository_url`
before the Deployment will start.

## K8s layout

| File | Purpose |
| --- | --- |
| `k8s/README.md` | Install AWS load balancer + Gateway API CRDs |
| `k8s/gatewayClass.yaml` | ALB GatewayClass |
| `k8s/gateway.yaml` | Internal ALB gateway |
| `k8s/serviceAccount.yaml` | `initech` SA (pod identity) |
| `k8s/service/` | ConfigMap, Deployment, Service, HTTPRoute |

Update `k8s/service/configmap.yaml` after `apply` — it holds the current
CloudFront domain, DB endpoint, secret ARN, and bucket name.

## Outputs

`cluster_endpoint`, `cluster_name`, `vpc_id`, `cf_domain_name`,
`repository_url`, `bucket_name`, `bucket_endpoint`, `db_name`, `db_host`,
`db_secret_arn`, plus `connect_kubectl` / `use_context` helpers.

## Entry point

`main.tf` calls the local `environment` module (`name = "initech-staging"`).
