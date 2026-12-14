
### 1. Install AWS CRDs.
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v3.5.0/config/crd/gateway/gateway-crds.yaml
```

### 2. Install Gateway API CRDs
```bash
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml
```

### 3. ArgoCD Installation 
https://artifacthub.io/packages/helm/quench-argocd/argocd
```bash
helm upgrade --install argocd oci://ghcr.io/quenchworks/charts/argocd \
  --version 1.3.2026121403 \
  -n default \
  --set redis.primary.persistence.enabled=false
```
![ArgoCDArch](argocd.png)

Redis is only Argo CD's disposable cache, so persistence is disabled. Leaving it on creates a PVC with no storage class, which keeps `argocd-redis` Pending and makes every app fail with `failed to list refs: dial tcp <redis-ip>:6379: connect: connection refused`.


### 4. Tailscale Operator

```bash
 helm repo add tailscale https://pkgs.tailscale.com/helmcharts
helm repo update

helm upgrade --install tailscale-operator tailscale/tailscale-operator \
  --namespace tailscale --create-namespace \
  --set-string oauth.clientId="<oauth_client-id>" \
  --set-string oauth.clientSecret="<oauth_client-secret>" \
  --set operatorConfig.hostname=initech-staging-operator \
  --wait
```