from fastapi import FastAPI
from routers import inferenceservice
import uvicorn
import os


app = FastAPI(title = "inferenceservice")
app.include_router(inferenceservice.router)


if __name__ == "__main__":
  certfile = os.getenv("TLS_CERT_FILE", "certs/tls.crt")
  keyfile = os.getenv("TLS_KEY_FILE", "certs/tls.key")

  uvicorn.run(app, host = "0.0.0.0", port = 8443, ssl_keyfile = keyfile, ssl_certfile = certfile)