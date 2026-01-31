from pydantic import BaseModel
from typing import Literal, Optional
from snowblink.resources.base import ObjectMeta
from snowblink.resources.pod import Container


class Explainer(BaseModel):
  pass


class Transformer(BaseModel):
  pass


class ModelFormat(BaseModel):
  name: str
  version: Optional[str] = None


class StorageSpec(BaseModel):
  path: Optional[str] = None
  schemaPath: Optional[str] = None
  parameters: Optional[dict[str, str]] = None
  key: Optional[str] = None


class PredictorExtensionSpec(Container):
  storageUri: Optional[str] = None
  runtimeVersion: Optional[str] = None
  protocolVersion: Optional[str] = None
  storage: Optional[StorageSpec] = None


class ModelSpec(PredictorExtensionSpec):
  modelFormat: ModelFormat
  runtime: Optional[str] = None


class Predictor(BaseModel):
  serviceAccountName: Optional[str] = None
  model: ModelSpec


class InferenceServiceSpec(BaseModel):
  predictor: Predictor
  explainer: Optional[Explainer] = None
  transformer: Optional[Transformer] = None


class InferenceService(BaseModel):
  apiVersion: Literal["serving.kserve.io/v1beta1"] = "serving.kserve.io/v1beta1"
  kind: Literal["InferenceService"] = "InferenceService"
  metadata: Optional[ObjectMeta] = None
  spec: InferenceServiceSpec