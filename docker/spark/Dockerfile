FROM spark:4.0.0-scala2.13-java21-ubuntu AS base
FROM ghcr.io/astral-sh/uv:0.8.14 AS uv

FROM base AS maven

USER spark
WORKDIR /opt/spark

RUN wget https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-aws/3.4.1/hadoop-aws-3.4.1.jar -O jars/hadoop-aws-3.4.1.jar; \
    wget https://repo1.maven.org/maven2/software/amazon/awssdk/bundle/2.24.6/bundle-2.24.6.jar -O jars/bundle-2.24.6.jar; \
    mkdir conf && chown spark:spark conf

FROM base AS pypi

USER root

COPY --from=uv /uv /bin/uv
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy
RUN mkdir /home/spark && chown spark:spark /home/spark

USER spark
WORKDIR /opt/spark

RUN uv init --python=3.13.5; \
    uv add \
        memory-profiler==0.61.0 \
        numpy==2.2.6 \
        pandas==2.2.3 \
        pyarrow==21.0.0 \
        faker==37.11.0; \
    uv lock
RUN --mount=type=cache,target=/home/spark/.cache/uv \
    uv sync --frozen --no-install-project --no-dev --cache-dir /home/spark/.cache

FROM base

USER spark
WORKDIR /opt/spark

COPY --chown=spark:spark --from=maven /opt/spark /opt/spark
COPY --chown=spark:spark --from=pypi /home/spark /home/spark
COPY --chown=spark:spark --from=pypi /opt/spark/.venv /opt/spark/.venv
COPY --chown=spark:spark cmd.sh /opt
COPY --chown=spark:spark conf /opt/spark/conf

ENV PATH=/opt/spark/.venv/bin:$PATH; \
    PYSPARK_PYTHON=/opt/spark/.venv/bin/python3

ENTRYPOINT ["/opt/entrypoint.sh"]
CMD ["/opt/cmd.sh"]