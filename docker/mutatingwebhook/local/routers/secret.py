from fastapi import APIRouter
from schemas.admissionreview import *
from schemas.secret import Secret
from routers.utils import admission_response, base64_replace
import logging


logger = logging.getLogger("uvicorn.info")
router = APIRouter(prefix = "/secret")


@router.post("/singleuser/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest) -> AdmissionReview:
  """
  Override JupyterHub singleuser pod configuration secret.
  """
  patches = []
  secret = Secret(**admission_review_request.request["object"])

  path = f"/data/dask-dashboard-config"
  value = base64_replace(secret.data["dask-dashboard-config"], "snowb.link", "k8s.local")
  patches.append({
    "op": "replace",
    "path": path,
    "value": value
  })

  return admission_response(admission_review_request, patches)
