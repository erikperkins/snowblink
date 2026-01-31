from fastapi import APIRouter
from schemas.admissionreview import *
from schemas.pod import Pod
from routers.utils import admission_response
import logging


logger = logging.getLogger("uvicorn.info")
router = APIRouter(prefix = "/pod")


@router.post("/prefect-server/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest) -> AdmissionReview:
  """
  Override pod environment variable PREFECT_UI_API_URL with development cluster API URL.
  """
  patches = []
  pod = Pod(**admission_review_request.request["object"])

  for i, container in enumerate(pod.spec.containers):
    if container.name == "prefect-server":
      for j, env in enumerate(container.env):
        if env.name == "PREFECT_UI_API_URL":
          prefect_ui_api_url = f"/spec/containers/{i}/env/{j}/value"
          patches.append({
            "op": "replace",
            "path": prefect_ui_api_url,
            "value": "https://prefect.k8s.local/api"
          })

  return admission_response(admission_review_request, patches)


@router.post("/vllm/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest) -> AdmissionReview:
  """
  Override vLLM image repository.
  Override pod vllm arguments:
    --dtype bfloat16
    --gpu_memory_utilization <model dependent>
  """
  patches = []
  pod = Pod(**admission_review_request.request["object"])

  for i, container in enumerate(pod.spec.containers):
    if container.name == "vllm":
      path = f"/spec/containers/{i}/image"
      value = "/".join(container.image.split("/")[1:])

      patches.append({
        "op" : "replace",
        "path": path,
        "value": value
      })

      dtype = container.command.index("--dtype")
      path = f"/spec/containers/{i}/command/{dtype + 1}"

      patches.append({
        "op": "replace",
        "path": path,
        "value": "bfloat16"
      })

      match pod.metadata.labels["model"]:
        case "nomic":
          utilization = 0.2
          model_length = 2048
        case "mxbai":
          utilization = 0.2
          model_length = 2048
        case "llama":
          utilization = 0.4
          model_length = 4096
        case _:
          utilization = 1.0
          model_length = 8192

      gpu_utilization = container.command.index("--gpu_memory_utilization")
      path = f"/spec/containers/{i}/command/{gpu_utilization + 1}"

      patches.append({
        "op": "replace",
        "path": path,
        "value": str(utilization)
      })

      max_model_len = container.command.index("--max-model-len")
      path = f"/spec/containers/{i}/command/{max_model_len + 1}"

      patches.append({
        "op": "replace",
        "path": path,
        "value": str(model_length)
      })

  return admission_response(admission_review_request, patches)


@router.post("/vllmrouter/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest) -> AdmissionReview:
  """
  Override vLLM router image repository.
  """
  patches = []
  pod = Pod(**admission_review_request.request["object"])

  for i, container in enumerate(pod.spec.containers):
    if container.name == "router-container":
      path = f"/spec/containers/{i}/image"
      value = "/".join(container.image.split("/")[1:])

      patches.append({
        "op" : "replace",
        "path": path,
        "value": value
      })

  return admission_response(admission_review_request, patches)
