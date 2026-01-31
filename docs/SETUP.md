### Terraform
#### Prerequisites
```bash
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube_latest_amd64.deb
sudo dpkg -i minikube_latest_amd64.deb
sudo apt install expect
sudo snap install kubectl --classic
sudo snap install helm --classic
sudo snap install aws-cli --classic
uv sync
```
Configure `aws` with credentials for the `terraform` user
```bash
aws configure --profile terraform
```

#### Local development environment
Create infrastructure
```bash
cd terraform/dev
terraform init
terraform apply
```
ArgoCD dashboard is at `https://argocd.k8s.local`.

#### AWS Production environment
Create infrastructure
```bash
cd terraform/prod
terraform init
terraform apply
```
ArgoCD dashboard is at `https://argocd.snowb.link`.