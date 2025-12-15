FROM quay.io/jupyter/pyspark-notebook:spark-4.0.0

RUN mamba install --yes \
    'jupyter-server-proxy' && \
    mamba clean --all -f -y && \
    fix-permissions "${CONDA_DIR}" && \
    fix-permissions "/home/${NB_USER}"

RUN pip install sparkmonitor && \
    ipython profile create && \
    echo "c.InteractiveShellApp.extensions.append('sparkmonitor.kernelextension')" >>  $(ipython profile locate default)/ipython_kernel_config.py && \
    jupyter labextension enable sparkmonitor

USER root

RUN wget https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-aws/3.4.1/hadoop-aws-3.4.1.jar -O /usr/local/spark/jars/hadoop-aws-3.4.1.jar; \
    wget https://repo1.maven.org/maven2/software/amazon/awssdk/bundle/2.24.6/bundle-2.24.6.jar -O /usr/local/spark/jars/bundle-2.24.6.jar; \
    wget https://repo1.maven.org/maven2/org/wildfly/openssl/wildfly-openssl/1.1.3.Final/wildfly-openssl-1.1.3.Final.jar -O /usr/local/spark/jars/wildfly-openssl-1.1.3.Final.jar;

USER jovyan