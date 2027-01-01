
# BIKI mock release service
Read the assessment PDF first. Copy these files into your repository.
In a Python 3.12 virtual environment run from this directory:

    python -m pip install -r requirements.txt
    python -m uvicorn main:app --host 127.0.0.1 --port 8080

GET /health reports status and RELEASE (default local).
GET /ready returns 200 by default. Restart with DEMO_FAIL=1 to simulate
503 on /ready while /health continues to return 200.
No database, real student data, cloud account or API keys are needed.
Keep these behaviours intact. Provide your own tests and delivery automation.

