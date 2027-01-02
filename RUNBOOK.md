Service Handover Runbook

1. Project Overview

This project demonstrates a safe application deployment with failure detection and rollback.

The deployment process uses two application releases:

Release A: Current working version.

Release B: New version to be deployed.

Application Ports

Both containers run the application internally on port 8080. They use different host ports so both releases can run at the same time.

Release

Container name

Host port

Container port

Local URL

A

release-a

8081

8080

http://localhost:8081

B

release-b

8082

8080

http://localhost:8082

Note: Port 8080 is the application port inside each container. Ports 8081 and 8082 are used to access the containers from the local machine.

Before promoting Release B, the deployment script checks:

/health – confirms that the application is running.

/ready – confirms that the application is ready to receive traffic.

Release ID – confirms that the correct version is running.

If the checks fail, the deployment is stopped and the previous release remains active.

If a bad release is promoted, the rollback script can restore the previous release.

2. Build and Runtime Permissions

Build and runtime permissions should be separate.

Build permissions:

The build service account needs permission to:

Build the Docker image.

Push the image to Artifact Registry.

Deploy a new Cloud Run revision.

Attach the runtime service account.

Runtime permissions:

The runtime service account needs permission to:

Run the application.

Access only the cloud resources required by the application.

Read application secrets if required.

The runtime account should not have unnecessary deployment or administrative permissions.

3. Secret Management

The current demonstration application does not use passwords, API keys or external secrets.

If secrets are needed in the future:

Store them in Google Cloud Secret Manager.

Give the Cloud Run runtime service account permission to access the required secret.

Configure Cloud Run to provide the secret to the application.

Do not store passwords, API keys or service account JSON keys in GitHub.

Secret Manager integration is not configured in the current demonstration.

4. Monitoring and Alerts

HTTP 503 means that the application is currently unavailable or not ready to handle requests.

Use the following query in Google Cloud Logs Explorer to find HTTP 503 responses:

resource.type="cloud_run_revision"
resource.labels.service_name="demo-service"
httpRequest.status=503

Example alert configuration:

Condition: More than 5 HTTP 503 responses.

Time period: 5 minutes.

Action: Send an alert to the operations team.

This helps the team identify repeated application failures.

5. Deployment and Rollback

Deployment procedure:

Build the application Docker image.

Deploy the new candidate release.

Check the /health endpoint.

Verify the release ID.

Check the /ready endpoint.

Promote the candidate only when all checks pass.

If verification fails, keep the previous release active.

If a bad release is promoted, use the rollback procedure to restore the previous healthy release.

For the local demonstration:

./deploy-local.sh http://localhost:8082 B

Rollback example:

bash scripts/rollback.sh A

The active-url.txt file is used to simulate traffic selection locally. It is not a real load balancer.

6. Cleanup

After the demonstration:

Stop local containers:

docker stop release-a release-b

Remove local containers:

docker rm release-a release-b

Remove the demo image if no longer needed:

docker rmi biki_v1:latest

If GCP resources were created for testing, remove unused demo resources such as Cloud Run services, Artifact Registry images, secrets, monitoring alerts and unnecessary IAM permissions.

Only delete resources created for the demonstration. Do not remove shared or production resources.

7. Handover Notes

Keep build and runtime permissions separate.

Never store credentials or private keys in GitHub.

Use Secret Manager if the application requires secrets.

Monitor repeated HTTP 503 responses.

Always verify a candidate before promoting it.

Keep the rollback script available.

The local deployment and rollback demonstration was tested using Docker.

GCP configuration examples are provided for reference and have not been tested against a live GCP environment.