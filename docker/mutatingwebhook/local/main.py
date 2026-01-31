from fastapi import FastAPI
from routers import (
  application,
  externalsecret,
  gateway,
  httproute,
  pod,
  secret
)
import uvicorn
import os


app = FastAPI(title = "webhook")
app.include_router(application.router)
app.include_router(externalsecret.router)
app.include_router(gateway.router)
app.include_router(httproute.router)
app.include_router(pod.router)
app.include_router(secret.router)


if __name__ == "__main__":
  certfile = os.getenv("TLS_CERT_FILE", "certs/tls.crt")
  keyfile = os.getenv("TLS_KEY_FILE", "certs/tls.key")

  uvicorn.run(app, host = "0.0.0.0", port = 8000, ssl_keyfile = keyfile, ssl_certfile = certfile)