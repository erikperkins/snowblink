from pydantic import BaseModel
from typing import Any, Optional


class ObjectMeta(BaseModel):
  name: Optional[str] = None
  generateName: Optional[str] = None
  namespace: Optional[str] = None
  labels: Optional[dict[str, str]] = None
  annotations: Optional[dict[str, str]] = None
