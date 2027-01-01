import os
from fastapi import FastAPI
from fastapi.responses import JSONResponse

app = FastAPI()

@app.get("/health")
def health():
    return {"status": "ok", "release": os.getenv("RELEASE", "local")}

@app.get("/ready")
def ready():
    failed = os.getenv("DEMO_FAIL") == "1"
    return JSONResponse({"ready": not failed}, status_code=503 if failed else 200)
