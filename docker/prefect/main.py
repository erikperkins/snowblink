from prefect.server.schemas.core import BlockDocument, Flow
from prefect.client.schemas.filters import DeploymentFilter, DeploymentFilterName
from prefect.deployments.schedules import create_deployment_schedule_create
from prefect.client.orchestration import get_client
from prefect.exceptions import ObjectAlreadyExists
from typing import Any
import asyncio
import logging
import yaml
import os


logger = logging.getLogger(__name__)


async def create_github_token():
  async with get_client() as client:
    schemas = await client.read_block_schemas()
    schema, *_  = [schema for schema in schemas if schema.block_type.slug == "github-credentials"]

    data = {"token": os.getenv("GITHUB_TOKEN")}

    block_document = BlockDocument(
      name = "snowblink",
      data = data,
      block_schema_id = schema.id,
      block_type_id = schema.block_type.id
    )

    try:
      await client.create_block_document(block_document)
    except ObjectAlreadyExists:
      logger.warning("GitHub credential already exists.")


async def create_deployments(config: dict[str, Any]):
  async with get_client() as client:
    for deployment in config.get("deployments", []):
      flow = await client.create_flow(Flow(name = deployment["flow_name"]))
      name = deployment.get("name")
      schedules = [create_deployment_schedule_create(schedule) for schedule in deployment.get("schedule", [])]

      deployment = await client.create_deployment(
        flow,
        name,
        schedules = schedules,
        parameters = deployment.get("parameters"),
        description = deployment.get("description"),
        work_pool_name = deployment.get("work_pool", {}).get("name"),
        tags = deployment.get("tags"),
        entrypoint = deployment.get("entrypoint"),
        pull_steps = config.get("pull"),
        job_variables = deployment.get("work_pool", {}).get("job_variables"),
      )

      deployment_filter = DeploymentFilter(name = DeploymentFilterName(like_ = name))
      runs = await client.read_flow_runs(deployment_filter = deployment_filter)

      if not any(run.state.type == "COMPLETED" for run in runs):
        await client.create_flow_run_from_deployment(deployment)
      else:
        logger.warning(f"Deployment {name} has completed runs - skipping.")


async def main():
  await create_github_token()

  with open("prefect.yaml") as f:
      config = yaml.safe_load(f)

  await create_deployments(config)


if __name__ == "__main__":
  asyncio.run(main())