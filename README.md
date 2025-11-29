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
minikube profile rag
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