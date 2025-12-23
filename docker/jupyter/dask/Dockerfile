FROM quay.io/jupyter/scipy-notebook:python-3.13.11

USER root
RUN apt update && apt install -y graphviz

USER jovyan
RUN mamba install --yes \
    'jupyter-server-proxy' && \
    mamba clean --all -f -y && \
    fix-permissions "${CONDA_DIR}" && \
    fix-permissions "/home/${NB_USER}"

RUN pip install \
      dask[complete]==2025.7.0 \
      dask-kubernetes==2025.7.0 \
      s3fs==2025.7.0 \
      graphviz