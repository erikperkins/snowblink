from pydantic import BaseModel
from typing import Literal, Optional
from snowblink.resources.base import ObjectMeta


class AdmissionReviewRequest(BaseModel):
  request: dict


class AdmissionReviewResponse(BaseModel):
  uid: str
  allowed: bool
  patchType: str
  patch: str


class AdmissionReview(BaseModel):
  apiVersion: str
  kind: str
  response: AdmissionReviewResponse