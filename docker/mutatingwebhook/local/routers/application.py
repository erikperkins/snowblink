from fastapi import APIRouter
from schemas.admissionreview import *
from schemas.application import Application, Source, ResourceIgnoreDifferences
from routers.utils import admission_response
import logging


logger = logging.getLogger("uvicorn.info")
router = APIRouter(prefix = "/application")


def exclude(source: Source, patches: list[dict], exclusions: list[str], i: Optional[int] = None) -> list[dict]:
  """
  Exclude child resources in development cluster.
  """
  if source.path and not source.helm:
    path = f"/spec/sources/{i}/directory/exclude" if i else "/spec/source/directory/exclude"

    excluded = source.directory.exclude if source.directory and source.directory.exclude else "{}"
    exclusions.extend(excluded.replace("{", "").replace("}", "").split(","))

    value = f"{{{",".join(set(exclusions))}}}"

    if source.directory:
      patches.append({
        "op": "replace" if source.directory.exclude else "add",
        "path": path,
        "value": value
      })
    else:
      patches.extend([
        {
          "op": "add",
          "path": path.replace("/exclude", ""),
          "value": {}
        },
        {
          "op": "add",
          "path": path,
          "value": value
        }
      ])

  return patches


def ignore_differences(application: Application, ignores: list[ResourceIgnoreDifferences], patches: list[dict]) -> list[dict]:
  """
  Add to list of ignored differences for development resources.
  """
  if application.spec.ignoreDifferences:
    for difference in ignores:
      if difference not in application.spec.ignoreDifferences:
        application.spec.ignoreDifferences.append(difference)
    value = [d.model_dump(exclude_none = True) for d in application.spec.ignoreDifferences]
  else:
    value = [d.model_dump(exclude_none = True) for d in ignores]

  patches.append({
    "op": "replace",
    "path": "/spec/ignoreDifferences",
    "value": value
  })

  return patches


@router.post("/mutate")
async def mutate(admission_review_request: AdmissionReviewRequest) -> AdmissionReview:
  """
  Override application exclusions and ignores.
  """
  patches = []
  application = Application(**admission_review_request.request["object"])


  logger.info(f"Mutating application {application.metadata.name}")


  if application.metadata.name == "cert-manager":
    exclusions = ["externalsecret.clusterissuer.yaml"]

    if source := application.spec.source:
      patches.extend(exclude(source, patches, exclusions))
    elif sources := application.spec.sources:
      for i, source in enumerate(sources):
        patches.extend(exclude(source, patches, exclusions, i))

  if application.metadata.name == "apps":
    # ignores = [
    #   ResourceIgnoreDifferences(
    #     group = "argoproj.io",
    #     kind = "Application",
    #     name = "apps",
    #     jqPathExpressions = [
    #       ".spec.source.directory.exclude",
    #       ".spec.sources[].directory.exclude"
    #     ]
    #   )
    # ]

    # patches.extend(ignore_differences(application, ignores, patches))

    ignores = [
      ResourceIgnoreDifferences(
        group = "argoproj.io",
        kind = "Application",
        name = "jupyterhub",
        jqPathExpressions = [
          ".spec.ignoreDifferences"
        ]
      )
    ]

    patches.extend(ignore_differences(application, ignores, patches))

  if application.metadata.name == "jupyterhub":
    ignores = [
      ResourceIgnoreDifferences(
        group = "external-secrets.io",
        kind = "ExternalSecret",
        name = "oauth",
        jqPathExpressions = [".spec.dataFrom[].extract.key"]
      )
    ]

    patches.extend(ignore_differences(application, ignores, patches))

  return admission_response(admission_review_request, patches)