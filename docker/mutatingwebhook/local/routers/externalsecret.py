from fastapi import APIRouter
from schemas.admissionreview import *
from schemas.externalsecret import ExternalSecret
from routers.utils import admission_response
import logging


logger = logging.getLogger("uvicorn.info")
router = APIRouter(prefix = "/externalsecret")


@router.post("/oauth/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest) -> AdmissionReview:
  """
  Override external secret data remote reference.
  """
  patches = []
  external_secret = ExternalSecret(**admission_review_request.request["object"])

  for i, data_from in enumerate(external_secret.spec.dataFrom):
    path = f"/spec/dataFrom/{i}/extract/key"
    if "snowblink" in (key := data_from.extract.key):
      value = key.replace("snowblink", "k8s")
      patches.append({
        "op": "replace",
        "path": path,
        "value": value
      })

  return admission_response(admission_review_request, patches)
