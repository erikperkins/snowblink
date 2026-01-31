FROM debian:bookworm-slim AS bookworm
FROM ghcr.io/astral-sh/uv:0.9.26 AS uv

FROM bookworm AS builder

COPY --from=uv /uv /bin/uv
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy
RUN mkdir /opt/app
WORKDIR /opt/app

SHELL ["/bin/bash", "-c"]

RUN uv init --python=3.13.11
RUN uv add prefect

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-install-project --no-dev
COPY . /opt/app
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-dev

FROM bookworm
COPY --from=builder /root/.local/share/uv/python/cpython-3.13.11-linux-x86_64-gnu \
    /root/.local/share/uv/python/cpython-3.13.11-linux-x86_64-gnu
COPY --from=builder /opt/app /opt/app
ENV PATH=/opt/app/.venv/bin:$PATH
WORKDIR /opt/app

CMD ["python", "main.py"]