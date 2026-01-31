from pydantic import BaseModel
from typing import Optional, Literal
from base import ObjectMeta


class IngressRoute(BaseModel):
  apiVersion: Literal["traefik.io/v1alpha1"] = "traefik.io/v1alpha1"
  kind: Literal["IngressRoute"] = "IngressRoute"
  metadata: ObjectMeta
  spec: Optional[dict]