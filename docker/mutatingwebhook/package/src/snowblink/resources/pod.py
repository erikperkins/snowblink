from pydantic import BaseModel
from typing import Literal, Optional
from snowblink.resources.base import ObjectMeta


class EnvVar(BaseModel):
  name: str
  value: Optional[str] = None
  valueFrom: Optional[dict] = None


class Container(BaseModel):
  name: str
  image: Optional[str] = None
  imagePullPolicy: Optional[Literal["Always", "Never", "IfNotPresent"]] = "Always"
  env: Optional[list[EnvVar]] = None
  command: Optional[list[str]] = None
  args: Optional[list[str]] = None


class PodSpec(BaseModel):
  containers: list[Container]


class Pod(BaseModel):
  apiVersion: Literal["v1"] = "v1"
  kind: Literal["Pod"] = "Pod"
  metadata: Optional[ObjectMeta] = None
  spec: PodSpec
