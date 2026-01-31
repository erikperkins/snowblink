from pydantic import BaseModel, model_validator
from typing import Optional
from typing_extensions import Self


class ObjectMeta(BaseModel):
  name: Optional[str] = None
  generateName: Optional[str] = None
  namespace: Optional[str] = None
  labels: Optional[dict[str, str]] = None
  annotations: Optional[dict[str, str]] = None

  @model_validator(mode = "before")
  def name(cls, v) -> Self:
    if not (v.get("name") or v.get("generateName")):
      raise ValueError("Either `name` or `generateName` is required.")
    else:
      return v
