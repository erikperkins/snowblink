### Terraform
#### Prerequisites
```bash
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
cd terraform/environments/dev
terraform init
terraform apply
```

### Grafana
The default username is `admin`. The password can be obtained by
```bash
kubectl -n prometheus get secret prometheus-grafana -o jsonpath="{.data.admin-password}" | base64 --decode; echo
```

### Prefect
Deploy `prefect` jobs
```bash
uv run prefect deploy
```