from pydantic import BaseModel
from typing import Literal, Optional
from schemas.base import ObjectMeta


class ExternalSecretDataRemoteRef(BaseModel):
  key: str


class ExternalSecretDataFromRemoteRef(BaseModel):
  extract: Optional[ExternalSecretDataRemoteRef] = None


class ExternalSecretSpec(BaseModel):
  dataFrom: Optional[list[ExternalSecretDataFromRemoteRef]] = None


class ExternalSecret(BaseModel):
  apiVersion: Literal["external-secrets.io/v1"] = "external-secrets.io/v1"
  kind: Literal["ExternalSecret"] = "ExternalSecret"
  metadata: ObjectMeta
  spec: ExternalSecretSpec