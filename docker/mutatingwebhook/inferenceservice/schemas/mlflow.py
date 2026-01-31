from pydantic import BaseModel


class ModelVersion(BaseModel):
  name: str
  version: str
