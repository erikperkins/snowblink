from snowblink.resources.admissionreview import *
import base64
import json


def admission_response(
    admission_review_request: AdmissionReviewRequest,
    patches: list[dict[str, str]]
  ) -> AdmissionReview:
  """
  Apply JSON patch to AdmissionReviewRequest.
  """
  patch_str = json.dumps(patches)
  patch_bytes = patch_str.encode("utf-8")
  patch_base64 = base64.b64encode(patch_bytes).decode("utf8")

  response = AdmissionReviewResponse(
    uid = admission_review_request.request["uid"],
    allowed = True,
    patchType = "JSONPatch",
    patch = patch_base64
  )

  admission_review = AdmissionReview(
    apiVersion = "admission.k8s.io/v1",
    kind = "AdmissionReview",
    response = response
  )

  return admission_review


def base64_replace(b64: str, replace: str, replacement: str) -> str:
  """
  Replace a substring of a base64 encoded string.
  """
  b64_string = base64.b64decode(b64.encode("utf8")).decode("utf8")
  b64_string = b64_string.replace(replace, replacement)
  b64_replaced = base64.b64encode(b64_string.encode("utf8")).decode("utf8")
  return b64_replaced
