from fastapi import APIRouter
from schemas.admissionreview import *
from schemas.ingressroute import IngressRoute
from routers.utils import admission_response
import logging


logger = logging.getLogger("uvicorn.info")
router = APIRouter(prefix = "/ingressroute")


@router.post("/{name}/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest, name: str) -> AdmissionReview:
  """
  Override object.
  """
  patches = []
  return admission_response(admission_review_request, patches)
