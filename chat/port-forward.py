from contextlib import ExitStack
from subprocess import Popen
import signal


def forward_service(namespace, service, host_port, service_port):
  return ["kubectl", "-n", namespace, "port-forward", f"service/{service}", f"{host_port}:{service_port}"]


def handler(signum, frame):
    exit (0)


if __name__ == "__main__":
  signal.signal(signal.SIGINT, handler)
  with ExitStack() as stack:
    processes = [
      stack.enter_context(Popen(forward_service("opentelemetry", "opentelemetry-collector", "4317", "4317"))),
      stack.enter_context(Popen(forward_service("opentelemetry", "opentelemetry-collector", "4318", "4318"))),
      stack.enter_context(Popen(forward_service("vllm", "vllm-llama-engine-service", "5080", "80"))),
      stack.enter_context(Popen(forward_service("vllm", "vllm-nomic-engine-service", "5081", "80"))),
      stack.enter_context(Popen(forward_service("vllm", "vllm-mxbai-engine-service", "5082", "80"))),
      stack.enter_context(Popen(forward_service("milvus", "milvus", "19530", "19530")))
    ]