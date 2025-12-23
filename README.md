### Terraform
Install prerequisites
```bash
sudo apt install expect
sudo snap install kubectl --classic
sudo snap install helm --classic
```

#### Local development environment
Create infrastructure
```bash
cd terraform/environments/dev
terraform init
terraform apply
minikube profile glint
```

### ArgoCD
Get inital admin password
```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 --decode; echo
```

Tunnel to server
```bash
minikube -n argocd service argocd-server --url
```

### Grafana
The default username is `admin`. The password can be obtained by
```bash
kubectl -n prometheus get secret prometheus-grafana -o jsonpath="{.data.admin-password}" | base64 --decode; echo
```

### Local Docker registry
Docker provides a registry image
```bash
docker run -d -p 12345:5000 --name registry --restart=always registry:latest
```
To push to this registry
```bash
docker push localhost:12345/my-image:my-tag
```
To check images available in this registry
```bash
curl http://localhost:12345/v2/_catalog
```

### PersistentVolumeClaim stuck deleting
```bash
kubectl patch pvc mypvc -p '{"metadata":{"finalizers":null}}'
```

### Prefect
To deploy `prefect` jobs, do
```bash
uv run prefect deploy
```