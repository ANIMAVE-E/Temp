# GCP

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/gcp

AWS and Azure the previous two topics both mapped their managed services onto this course's existing concepts. GCP covers Google's cloud platform and completes that comparison. It also introduces Cloud Run in depth. Cloud Run is Google's serverless container service and the best known example of a container that scales down to zero when idle. Azure Container Apps from the previous topic can do this too but Cloud Run made the model popular.

Google also offers its Gemini models and the Vertex AI platform on the same cloud. Teams that already call Gemini often keep their LangGraph service on GCP so the agent and the model live under one account and one bill.

![GCP runs the containerized graph on managed infrastructure GKE or Cloud Run plus supporting services](../images/gcp/1786092798123-658200766.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's internal LangGraph tool was used only now and then during the day. It still ran as several always on replicas on Kubernetes from earlier in this module and cost real money even while it sat idle overnight. Moving it to Cloud Run let it scale down to zero when nobody was using it and start again within seconds on the next request. For this low traffic service the infrastructure bill dropped sharply.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An always on deployment on Kubernetes or a fixed set of cloud instances wastes money for a service with low or bursty traffic that does not need constant capacity.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> GCP offers GKE for full Kubernetes needs matching AWS EKS and Azure AKS. It also offers Cloud Run which scales a container to zero when idle and is a strong option for lower traffic services.

---

## 2. Core Concepts

### 2.1 GKE for full Kubernetes needs

GKE (Google Kubernetes Engine) is Google's managed Kubernetes. It runs the Deployment and Service objects from earlier in this module and mirrors AWS EKS and Azure AKS from the previous two topics. Its Autopilot mode also manages the nodes so you pay for the pods you request rather than for whole machines.

### 2.2 Cloud Run scales to zero

Cloud Run runs the same Docker image without any Kubernetes setup. It scales down to zero instances when there is no traffic and adds instances as requests arrive. Each instance can serve many requests at the same time (80 by default) which suits an async FastAPI service well. A request can run for 5 minutes by default and up to 60 minutes when you raise the timeout. That matters for a long agent run.

### 2.3 Cloud SQL and Memorystore

Cloud SQL for PostgreSQL and Memorystore play the same role as AWS RDS and ElastiCache or Azure's equivalents. They host Module 22's storage technologies as managed services. Memorystore offers Redis and Valkey engines. Cloud Run connects to Cloud SQL through a built in connector and reaches Memorystore over the VPC using Direct VPC egress.

### 2.4 Choosing Cloud Run over GKE

Cloud Run suits a service with bursty or low traffic that benefits from scaling to zero. GKE remains the right choice for a service that needs Kubernetes' full feature set and constant capacity. One more point decides many cases. By default Cloud Run gives an instance CPU only while a request is being handled. Background work that continues after the response is sent gets throttled unless you switch to instance based billing.

| GCP Service | Best Fit |
|---|---|
| GKE | Full Kubernetes needs matching EKS and AKS from the previous two topics |
| Cloud Run | Bursty or low traffic services that scale to zero when idle |
| Artifact Registry | Storing the Docker image like ECR and ACR |
| Cloud SQL and Memorystore | Module 22's PostgreSQL and Redis as managed services |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying a graph to Cloud Run**
> 
> - Create an Artifact Registry repository and push the Docker image from earlier in this module to it.
> - Deploy it to Cloud Run with no Kubernetes cluster to manage.
> - Cloud Run scales instances up under load and down to zero when idle.
> - Attach the Cloud SQL instance and Secret Manager secrets for Module 22's persistence needs.

![A Docker image deployed to Cloud Run scaling to zero when idle and scaling up automatically under load](../images/gcp/1786092802350-79447416.png)

---

## 4. Architecture & System Design

### 4.1 Serverless containers versus full orchestration

Cloud Run removes the whole orchestration layer that Kubernetes needs. Google runs the load balancer the HTTPS certificate and the autoscaler. You trade some control for simplicity and lower cost on low traffic services.

---

## 5. Examples

### 5.1 A simple example

Deploying the graph's Docker image to Cloud Run with a single command. Only the service name image and region are required.

```bash
gcloud run deploy langgraph-api \
  --image asia-south1-docker.pkg.dev/my-project/langgraph-repo/langgraph-api:latest \
  --region asia-south1
```

### 5.2 A slightly bigger example

Connecting that Cloud Run service to Cloud SQL for Module 22's business data. The --add-cloudsql-instances flag mounts a Unix socket at /cloudsql inside the container and --set-secrets pulls the connection string from Secret Manager.

```bash
printf '%s' "postgresql://agent:$PG_PASSWORD@/agent_data?host=/cloudsql/my-project:asia-south1:agent-data-db" | \
  gcloud secrets create agent-db-url --data-file=-

gcloud run services update langgraph-api \
  --region asia-south1 \
  --add-cloudsql-instances my-project:asia-south1:agent-data-db \
  --set-secrets DATABASE_URL=agent-db-url:latest
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common split looks like this. An internal documentation assistant built on LangGraph runs on Cloud Run because its usage is concentrated in office hours. It scales to zero overnight and on weekends. The customer facing agent with constant traffic runs on GKE where the team gets full control and predictable capacity.

---

## 6. Code Implementation

A gcloud command deploying the graph's Docker image to Cloud Run with a Cloud SQL connection and the connection string read from Secret Manager.

```bash
gcloud run deploy langgraph-api \
  --image asia-south1-docker.pkg.dev/my-project/langgraph-repo/langgraph-api:latest \
  --region asia-south1 \
  --port 8000 \
  --allow-unauthenticated \
  --add-cloudsql-instances my-project:asia-south1:agent-data-db \
  --set-secrets DATABASE_URL=agent-db-url:latest \
  --min-instances 0 \
  --max-instances 10 \
  --timeout 900
```

---

## 7. Libraries & Ecosystem

- The gcloud CLI for deploying and managing GCP resources including Cloud Run and GKE.
- Cloud SQL and Memorystore hosting Module 22's PostgreSQL and Redis as managed services.
- Artifact Registry storing the Docker image built earlier in this module like ECR and ACR from the previous two topics. The older Container Registry at gcr.io has been shut down so use Artifact Registry paths.
- Secret Manager for the provider API key and database URL which the Security module covers in detail.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Cloud Run scales to zero and saves real money for bursty or low traffic services which is exactly this topic's real-life example.
- No Kubernetes cluster to manage for services on Cloud Run which is a much simpler operating model.
- GKE remains available for services that need full Kubernetes control like EKS and AKS from the previous two topics.

### 8.2 Limitations

- Scale to zero means a cold start on the first request after idle time. A Python image that imports LangGraph and LangChain can take a few seconds to start.
- CPU is throttled outside requests by default so background tasks after a response need instance based billing.
- Less control than a full Kubernetes deployment for services with very specific orchestration needs.

### 8.3 Alternatives to consider

For a service with constant traffic where cold starts are unacceptable GKE or the managed Kubernetes from AWS or Azure is the better fit. Cloud Run with a minimum instance count above zero is a middle path.

---

## 9. Best Practices

- Choose Cloud Run for bursty or low traffic services and GKE for constant high traffic ones.
- Set --min-instances to 1 or more if a service cannot tolerate a cold start.
- Turn on --cpu-boost so the container gets extra CPU while it starts which shortens cold starts for heavy Python imports.
- Use Cloud SQL and Memorystore for Module 22's persistence needs rather than running your own PostgreSQL or Redis on virtual machines.

---

## 10. Real Company Usage

Teams with bursty or low traffic internal tools often choose Cloud Run for the savings from scaling to zero which is exactly this topic's real-life example.

Companies with constant high traffic customer facing agents usually pick GKE instead or keep Cloud Run instances warm with a minimum count.

Running different services on Cloud Run and GKE within the same company based on each service's traffic pattern is sound architectural practice.

---

## 11. Hands-on Project

Here is a working gcloud script that creates an Artifact Registry repository in the Mumbai region (asia-south1). It pushes the graph's Docker image and runs it on Cloud Run with scaling based on actual traffic.

```bash
#!/bin/bash
set -e

gcloud artifacts repositories create langgraph-repo \
  --repository-format=docker \
  --location=asia-south1

gcloud auth configure-docker asia-south1-docker.pkg.dev

docker tag langgraph-service:latest asia-south1-docker.pkg.dev/my-project/langgraph-repo/langgraph-api:latest
docker push asia-south1-docker.pkg.dev/my-project/langgraph-repo/langgraph-api:latest

gcloud run deploy langgraph-api \
  --image asia-south1-docker.pkg.dev/my-project/langgraph-repo/langgraph-api:latest \
  --region asia-south1 \
  --allow-unauthenticated \
  --min-instances 0 \
  --max-instances 10 \
  --cpu-boost \
  --port 8000

echo "Service deployed and will scale to zero when idle"
```

After the deploy gcloud prints the service URL. Call it once and Cloud Run starts an instance. Leave it idle for a while and the instance count in the console drops back to zero. That is the cost saving behaviour from this topic's real-life example with no scaling configuration beyond the min and max flags. The --allow-unauthenticated flag makes the URL public so keep Module 23's authentication in the app or use --no-allow-unauthenticated for an internal tool.

---

## 12. Production Tips & Debugging

- Set --min-instances above zero for any service that cannot tolerate a cold start on its first request.
- Raise --timeout for agent runs that can take several minutes. The default of 5 minutes cuts off long graphs.
- Use Cloud Logging and Cloud Monitoring to track Cloud Run latency instance count and errors in line with Module 21's observability principles.
- Build the image for linux/amd64 when you work on an Apple Silicon Mac or the container fails to start.
- Choose GKE instead of Cloud Run when a service needs constant predictable capacity rather than bursty scaling.

> **Common mistake**
> 
> Deploying a latency sensitive service that is used all the time to Cloud Run with --min-instances left at zero. Every quiet period is followed by a noticeable cold start for the next user.

---

## 13. Summary

GCP offers GKE for full Kubernetes needs matching AWS EKS and Azure AKS. It also offers Cloud Run which scales a container to zero when idle and is a strong option for lower traffic services.

- Cloud Run trades some control for simplicity and real cost savings on bursty or low traffic services.
- Cloud SQL and Memorystore host Module 22's PostgreSQL and Redis needs as managed services like the previous two topics' equivalents.
- The next three topics Railway Render and Fly.io cover even simpler managed platforms for teams that do not need a full major cloud provider.

