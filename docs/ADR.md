### Sync waves
- prometheus in 0th sync wave since heavyweight installation
- charts with daemonsets go in 0th sync wave to ensure daemonset pod scheduling
- sync wave interval set in `controller.sync.wave.delay.seconds` ~ `ARGOCD_SYNC_WAVE_DELAY` 
- `argocd-cm` changed to [make `Application`s respect sync waves](https://argo-cd.readthedocs.io/en/stable/operator-manual/upgrading/1.7-1.8/#health-assessement-of-argoprojioapplication-crd-has-been-removed)
- opentelemetry instrumentation manifest set to slightly later sync wave than opentelemetry operator application so that operator is ready when instrumentation is provisioned

### Mutating webhooks
- dev environment mutates traefik gateway hostname to localhost

### Milvus seed data
- postsync hook on vllm triggers kubernetes job, kubernetes job creates and executes prefect job
- conditional filter on prefect job checks if seed job has run, skips if true
- TODO: conditional filter should check if job has failed

### PodMonitor / ServiceMonitor
- disable in helm charts, enable in prometheus chart since CRDs won't exist at sync time

### Traefik / NLB
- provision loadbalancer in terraform, remainder of traefik is helm
- makes teardown possible, otherwise traefik namespace gets hung

### JupyterHub Oauth authentication
- oauth implemented as pod lifecycle hook instead of in hub config

### ArgoCD bootstrap
- terraform handles argocd installation
- argocd-apps helm chart seeds app-of-apps and project

### GitHub SSH keys
- injected from local machine through terraform

### External secrets
- managed by aws secret manger
- external secret resource is annotated `ServerSideApply=true` to simplify templating

### `fck-nat`
- instead of aws nlb

### Spark / Dask worker images
- custom images to match client / server environments

### EC2 container repository
- ai/ml images are very large; faster pulls from ECR

### vLLM production stack image
- use vllm not lmcache because of performance issues

### Secret reflection
- duplicates github credentials to various namespaces

### Jupyterhub node group
- taints and affinities to localize singleuser and imagepuller pods
- prevents imagepuller pods from taking up resources on other nodes

### Chatbot UI / API
- server sent events from api -> streamlit

### Excluding apps
- app-of-apps manifest `apps.yaml` has `source.directory.exclude` key

### JupyterHub hub-proxy token
- manually set to keep ArgoCD sync from restarting hub pod
- set ArgoCD to ignore diff in token

### KServe gateway
- gateway.infrastructure.labels.serving.kserve.io/gateway does not apply since decoupled loadbalancer
- decoupled loadbalancer must be labeled separately with serving.kserve.io/gateway=traefik-gateway
- in kserve helm chart, set kserve.gateway.ingressGateway.kserveGateway = traefik/traefik-gateway

### Mlflow MinIO credentials
- override AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY with Mlflow MinIO credentials in Jupyter notebook, since both Mlflow client and server need access to object storage
- mount .env in Jupyter notebook from a secret; need to also specify MLFLOW_S3_ENDPOINT_URL and MLFLOW_S3_IGNORE_TLS

### Mlflow versions
- client an server versions of mlflow must match. mlflow performs database migrations; in particular, `mlflow gc` will force a migration. if the mlflow versions do not match between client and server, the migrations will put the database into an inconsistent state

### Mlflow authentication
- basic auth requires username and password to be supplied to jupyterhub singleuser server; mount volume at [~/.mlflow/credentials](https://mlflow.org/docs/latest/self-hosting/security/basic-http-auth/#using-credentials-file)
- prefect `mlflow gc` job needs auth credentials; pass in as environment variables
- jupyter notebook needs full `mlflow` library for authentication, not just `mlflow-skinny`