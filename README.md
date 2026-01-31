### Snowblink
*Snowblink* is an arctic nautical term for sunlight reflected from snow onto the underside of low clouds. It indicates the presence of land beyond the horizon.


#### Overview
`snowblink` is a fully featured MLOps and LLMOps system, comprised of a number of open source frameworks:
- Kubernetes
- ArgoCD
- vLLM
- Milvus
- DSPy
- KServe
- Streamlit
- FastAPI
- JupyterHub
- Spark
- Dask
- Ray
- Mlflow
- Prefect
- OpenTelemetry
- Grafana
- Prometheus
- Jaeger
- Loki
- MinIO
- PostgreSQL
- Tansu


`snowblink` is deployable via `terraform` as a [local `minikube` cluster](https://argocd.k8s.local) for development, or as a production [AWS EKS cluster](https://argocd.snowb.link).


A RAG-assisted chatbot can be found at the `chat` subdomain. Jupyter notebooks with access to `spark`, `dask`, or `ray` can be spawned in the `jupyterhub` subdomain. Dashboards for individual system components (e.g. `prefect`) can be found at their respective subdomains.