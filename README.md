
BIKI Mock Release Service

Project Overview

This project demonstrates a safe deployment and rollback process using Docker and automation scripts.

It uses two application releases:

Release A: Existing healthy application.

Release B: New candidate application.

The new release is promoted only after passing health, readiness, and release ID checks. If verification fails, the existing release remains active.

Application Endpoints

Endpoint

Purpose

/health

Checks whether the application is running.

/ready

Checks whether the application is ready for traffic.

Run Locally

Create and activate a Python virtual environment:

python3.12 -m venv .venv
source .venv/bin/activate

Install dependencies:

python -m pip install -r requirements.txt

Start the application:

python -m uvicorn main:app --host 127.0.0.1 --port 8080

Test the endpoints:

curl http://127.0.0.1:8080/health
curl http://127.0.0.1:8080/ready

Simulate Failure

Start the application with the failure switch:

DEMO_FAIL=1 python -m uvicorn main:app --host 127.0.0.1 --port 8080

Now /health continues to return HTTP 200, while /ready returns HTTP 503.

Use DEMO_FAIL=0 for normal readiness behaviour.

Deployment and Rollback

Run the local deployment script:

./deploy-local.sh http://localhost:8082 B

Verify the active release:

cat active-url.txt
curl "$(cat active-url.txt)/health"

Restore the previous release:

bash scripts/rollback.sh A

Project Features

Docker-based deployment.

Health and readiness checks.

Release ID verification.

Automated promotion and rollback.

Failure simulation using DEMO_FAIL.

GCP Cloud Build configuration.

Design Trade-off

A file-based traffic selector is used instead of a real load balancer. This keeps the demonstration simple and avoids cloud costs.

Note: Local Docker deployment and recovery are demonstrated. GCP configuration is included as an example and is not tested in a live cloud environment.
