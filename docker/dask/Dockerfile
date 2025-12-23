FROM debian:bookworm-slim AS bookworm
FROM ghcr.io/astral-sh/uv:0.9.17 AS uv

FROM bookworm AS builder

COPY --from=uv /uv /bin/uv
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy
RUN mkdir /opt/app
WORKDIR /opt/app

SHELL ["/bin/bash", "-c"]

RUN apt update && apt install -y tini

RUN uv init --python=3.13.11
RUN uv add \
    dask[complete]==2025.7.0 \
    bottleneck==1.5.0 \
    s3fs==2025.7.0 \
    cloudpickle==3.1.2 \
    lz4==4.4.5 \
    msgpack==1.1.2 \
    toolz==1.1.0 \
    cytoolz==1.1.0 \
    tornado==6.5.4 \
    numpy==2.3.5 \
    scikit-learn==1.8.0

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-install-project --no-dev
COPY . /opt/app
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-dev


FROM bookworm
COPY --from=builder /root/.local/share/uv/python/cpython-3.13.11-linux-x86_64-gnu \
    /root/.local/share/uv/python/cpython-3.13.11-linux-x86_64-gnu
COPY --from=builder /opt/app /opt/app
COPY --from=builder /usr/bin/tini /usr/bin/tini
ENV PATH=/opt/app/.venv/bin:$PATH

COPY prepare.sh /usr/bin/prepare.sh
RUN chmod 755  /usr/bin/prepare.sh

ENTRYPOINT ["tini", "-g", "--", "/usr/bin/prepare.sh"]