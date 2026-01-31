from fastapi import APIRouter
from schemas.admissionreview import *
from schemas.gateway import Gateway
from routers.utils import admission_response
import logging


logger = logging.getLogger("uvicorn.info")
router = APIRouter(prefix = "/gateway")


@router.post("/{name}/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest, name: str) -> AdmissionReview:
  """
  Override gateway cluster issuer with self-signed certificate issuer.
  Override gateway hostname with development cluster hostname.
  """
  patches = []
  gateway = Gateway(**admission_review_request.request["object"])

  dev_issuer = "selfsigned"

  if "cert-manager.io/cluster-issuer" in gateway.metadata.annotations.keys():
    cluster_issuer = "/metadata/annotations/cert-manager.io~1cluster-issuer"
    patches.append({
      "op": "replace",
      "path": cluster_issuer,
      "value": dev_issuer
    })

  for i, listener in enumerate(gateway.spec.listeners):
    hostname = f"/spec/listeners/{i}/hostname"
    patches.append({
      "op": "replace" if listener.hostname else "add",
      "path": hostname,
      "value": "*.k8s.local"
    })

    if listener.tls:
      certificate_name = f"/spec/listeners/{i}/tls/certificateRefs/0/name"
      patches.append({
        "op": "replace",
        "path": certificate_name,
        "value": dev_issuer
      })

  return admission_response(admission_review_request, patches)
