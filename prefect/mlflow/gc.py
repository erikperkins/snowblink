from prefect_shell import ShellOperation
from prefect import flow
import os


@flow
def main():
  commands = [f"mlflow gc --tracking-uri={os.getenv('MLFLOW_TRACKING_URI')} --backend-store-uri={os.getenv('MLFLOW_BACKEND_STORE')}",]
  ShellOperation(commands = commands).run()


if __name__ == "__main__":
  main()
