from pydantic import BaseModel, BeforeValidator
from typing import Annotated, Literal, Optional
from schemas.base import ObjectMeta


def order(items: Optional[list]) -> Optional[list]:
  return None if items is None else sorted(items)


class ResourceIgnoreDifferences(BaseModel):
  group: Optional[str] = None
  kind: str
  name: Optional[str] = None
  namespace: Optional[str] = None
  jqPathExpressions: Optional[Annotated[list[str], BeforeValidator(order)]] = None
  jsonPointers: Optional[Annotated[list[str], BeforeValidator(order)]] = None


class Directory(BaseModel):
  exclude: Optional[str] = None


class Source(BaseModel):
  directory: Optional[Directory] = None
  path: Optional[str] = None
  helm: Optional[dict] = None


class ApplicationSpec(BaseModel):
  source: Optional[Source] = None
  sources: Optional[list[Source]] = None
  ignoreDifferences: Optional[list[ResourceIgnoreDifferences]] = None


class Application(BaseModel):
  apiVersion: Literal["argoproj.io/v1alpha1"] = "argoproj.io/v1alpha1"
  kind: Literal["Application"] = "Application"
  metadata: ObjectMeta = ObjectMeta()
  spec: ApplicationSpec
