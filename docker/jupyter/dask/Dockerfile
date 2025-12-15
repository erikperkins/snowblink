FROM quay.io/jupyter/scipy-notebook:python-3.13.11

RUN mamba install --yes \
    'jupyter-server-proxy' && \
    mamba clean --all -f -y && \
    fix-permissions "${CONDA_DIR}" && \
    fix-permissions "/home/${NB_USER}"

RUN apt update && apt install -y graphviz; \
    pip install \
      dask[complete]==2025.7.0 \
      dask-kubernetes==2025.7.0 \
      s3fs==2025.7.0 \
      graphviz==0.21
