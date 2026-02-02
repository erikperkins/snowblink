from fastapi import APIRouter
from snowblink.routers.utils import admission_response
from snowblink.resources.admissionreview import *
from crds.inferenceservice import InferenceService
from schemas.mlflow import ModelVersion
import logging
import requests
import re
import os


MLFLOW_API_BASE = os.getenv("MLFLOW_API_BASE")
MLFLOW_USERNAME = os.getenv("MLFLOW_USERNAME")
MLFLOW_PASSWORD = os.getenv("MLFLOW_PASSWORD")

logger = logging.getLogger("uvicorn")
router = APIRouter(prefix = "/inferenceservice")


def artifact_path(path: str, patches: list[dict]) -> list[dict]:
  """
  Find Mlflow artifact URI from registered model.
  """
  if re.match(r"models:/.+@.+", path):
    name, alias = path.replace("models:/", "").split("@")

    response = requests.get(
      f"{MLFLOW_API_BASE}/registered-models/alias?name={name}&alias={alias}",
      auth = (MLFLOW_USERNAME, MLFLOW_PASSWORD)
    )
    
    version = ModelVersion(**response.json().get("model_version"))

    response = requests.get(
      f"{MLFLOW_API_BASE}/model-versions/get-download-uri?name={version.name}&version={version.version}",
      auth = (MLFLOW_USERNAME, MLFLOW_PASSWORD)
    )
    
    download_uri = response.json().get("artifact_uri")

    json_path = "/spec/predictor/model/storage/path"
    value = download_uri.replace("mlflow-artifacts:/", "")

    patches.append({
      "op": "replace",
      "path": json_path,
      "value": value
    })

  return patches


@router.post("/kserve/mutate")
def mutate(admission_review_request: AdmissionReviewRequest) -> AdmissionReview:
  """
  Determine InferenceService storage path from Mlflow tracking server.
  """
  patches = []
  inferenceservice = InferenceService(**admission_review_request.request["object"])

  if path := inferenceservice.spec.predictor.model.storage.path:
    patches = artifact_path(path, patches)

  return admission_response(admission_review_request, patches)