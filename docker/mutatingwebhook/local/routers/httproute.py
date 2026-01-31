from fastapi import APIRouter
from schemas.admissionreview import *
from schemas.httproute import HTTPRoute
from routers.utils import admission_response
import logging


logger = logging.getLogger("uvicorn.info")
router = APIRouter(prefix = "/httproute")


@router.post("/kserve/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest) -> AdmissionReview:
  """
  Override hostname with development cluster hostname.
  """
  patches = []
  httproute = HTTPRoute(**admission_review_request.request["object"])

  for i, hostname in enumerate(httproute.spec.hostnames):
    if "snowb.link" in hostname:
      path = f"/spec/hostnames/{i}"
      value = hostname.replace("snowb.link", "k8s.local")
      
      patches.append({
        "op": "replace",
        "path": path,
        "value": value
      })

  return admission_response(admission_review_request, patches)