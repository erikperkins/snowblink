FROM ghcr.io/astral-sh/uv:0.9.18 AS uv
FROM debian:bookworm-slim as bookworm

FROM bookworm

ARG TOKEN
ENV TOKEN $TOKEN
COPY --from=uv /uv /bin/uv
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy
RUN mkdir /opt/app
WORKDIR /opt/app

SHELL ["/bin/sh", "-c"]

RUN apt update && apt install -y git
RUN uv init --python=3.13.11
RUN uv add fastapi==0.128.0 uvicorn==0.40.0 requests==2.32.5
ENV PATH=/opt/app/.venv/bin:$PATH

RUN --mount=type=cache,target=/root/.cache/uv \
  uv sync --frozen --no-install-project --no-dev
COPY . /opt/app
RUN --mount=type=cache,target=/root/.cache/uv \
  uv sync --frozen --no-dev

RUN uv pip install git+https://$TOKEN@github.com/erikperkins/snowblink@master#subdirectory=docker/mutatingwebhook/package

EXPOSE 8000

ENTRYPOINT ["python", "/opt/app/main.py"]