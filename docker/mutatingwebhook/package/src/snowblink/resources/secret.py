from pydantic import BaseModel, Field
from typing import Literal, Optional
from snowblink.resources.base import ObjectMeta


SecretType = Literal[
  "Opaque",
  "kubernetes.io/service-account-token",
  "kubernetes.io/dockercfg",
  "kubernetes.io/dockerconfigjson",
  "kubernetes.io/basic-auth",
  "kubernetes.io/ssh-auth",
  "kubernetes.io/tls",
  "bootstrap.kubernetes.io/token"
]


class Secret(BaseModel):
  apiVersion: Literal["v1"] = "v1"
  kind: Literal["Secret"] = "Secret"
  metadata: ObjectMeta
  type: SecretType = Field(default = "Opaque")
  data: Optional[dict[str, str]] = None
  stringData: Optional[dict[str, str]] = None
