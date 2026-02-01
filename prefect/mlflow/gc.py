from prefect_shell import ShellOperation
from prefect import flow
import os


@flow
def main():
  commands = ["mlflow gc --tracking-uri=$MLFLOW_TRACKING_URI --backend-store-uri=$MLFLOW_BACKEND_STORE"]
  env = {
    "MLFLOW_TRACKING_URI": os.getenv("MLFLOW_TRACKING_URI"),
    "MLFLOW_BACKEND_STORE": os.getenv("MLFLOW_BACKEND_STORE"),
    "MLFLOW_TRACKING_USERNAME": os.getenv("MLFLOW_TRACKING_USERNAME"),
    "MLFLOW_TRACKING_PASSWORD": os.getenv("MLFLOW_TRACKING_PASSWORD")
  }
  ShellOperation(commands = commands, env = env).run()


if __name__ == "__main__":
  main()
