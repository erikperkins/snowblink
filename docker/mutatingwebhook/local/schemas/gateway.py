from pydantic import BaseModel
from typing import Literal, Optional
from schemas.base import ObjectMeta


class SecretObjectReference(BaseModel):
  group: str
  kind: str
  name: str


class ListenerTLSConfig(BaseModel):
  certificateRefs: list[SecretObjectReference]


class Listener(BaseModel):
  hostname: Optional[str] = None
  tls: Optional[ListenerTLSConfig] = None


class GatewaySpec(BaseModel):
  listeners: list[Listener] = []


class Gateway(BaseModel):
  apiVersion: Literal["gateway.networking.k8s.io/v1"] = "gateway.networking.k8s.io/v1"
  kind: Literal["Gateway"] = "Gateway"
  metadata: ObjectMeta
  spec: GatewaySpec
