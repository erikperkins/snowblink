from pydantic import BaseModel, model_validator
from typing import Literal, Optional
from typing_extensions import Self
from schemas.base import ObjectMeta
import re


class HTTPRouteSpec(BaseModel):
  hostnames: list[str]

  @model_validator(mode = "after")
  def check_hostname(self) -> Self:
    pattern = "^(\*\.)?[a-z0-9]([-a-z0-9]*[a-z0-9])?(\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$"

    for hostname in self.hostnames:
      if not bool(re.match(pattern, hostname)):
        raise ValueError(f"Hostname {hostname} does not match a valid pattern.")

      if not 1 <= len(hostname) <= 253:
        raise ValueError(f"Hostname {hostname} length must be between 1 and 253.")

    return self


class HTTPRoute(BaseModel):
  apiVersion: Literal["gateway.networking.k8s.io/v1"] = "gateway.networking.k8s.io/v1"
  kind: Literal["HTTPRoute"] = "HTTPRoute"
  metadata: Optional[ObjectMeta] = None
  spec: HTTPRouteSpec