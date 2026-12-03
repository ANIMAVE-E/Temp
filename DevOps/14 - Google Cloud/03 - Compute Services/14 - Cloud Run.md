# Cloud Run

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-run

Imagine your team already has a containerized API packaged neatly with Docker. Managing a Kubernetes cluster just to run that one container feels like heavy machinery for a simple job while Cloud Functions cannot run an arbitrary container image at all.

Cloud Run runs exactly that container directly scaling it automatically from zero to many instances based on real traffic without a cluster to manage or a single server to patch.

This topic covers how Cloud Run works how it differs from both Cloud Functions and GKE and when it becomes the natural fit for a containerized workload.

![A container image gets deployed to Cloud Run and scales automatically to handle each incoming request](../images/gcp-cloud-run/1786804337671-834679107.png)

*A container image gets deployed to Cloud Run and scales automatically to handle each incoming request*

---

## 1. Core Concepts

A handful of core ideas explain how Cloud Run runs containers without requiring cluster management.

### 1.1 What Cloud Run really runs

Cloud Run runs any container image that listens on a port for HTTP requests giving a team full flexibility over the runtime and dependencies inside that container unlike the fixed language runtimes in Cloud Functions.

### 1.2 Cloud Run services versus Cloud Run jobs

A Cloud Run service handles ongoing request traffic while a Cloud Run job runs a container to completion for a batch style task letting the same platform cover both request driven and run to completion workloads.

### 1.3 Revisions as the unit of deployment

Every deployment to Cloud Run creates a new immutable revision and traffic can be split or shifted between revisions giving a team precise control over exactly how a new version rolls out.

### 1.4 True scale to zero when there is no traffic

A Cloud Run service can scale all the way down to zero instances when it receives no traffic meaning a low traffic service costs nothing at all during the quiet periods between requests.

### 1.5 Handling many concurrent requests per instance

A single Cloud Run instance can handle many concurrent requests up to a configurable limit letting one instance serve far more traffic than a strictly one request per instance model ever could.

### 1.6 The managed platform versus Anthos deployment

Cloud Run offers a fully managed platform handling everything automatically as well as an option to run on Anthos giving a team a path toward more control if their needs eventually grow beyond the fully managed offering.

### 1.7 Configuring a request timeout

A service can configure how long it waits before timing out a request which matters for a workload doing longer processing work directly within a single HTTP request cycle.

### 1.8 How this differs from App Engine

App Engine covered in the next topic offers a similar fully managed serverless experience but through a more opinionated platform specific model while Cloud Run's container based approach gives more flexibility over the runtime.

### 1.9 Support for WebSockets and gRPC beyond plain HTTP

Cloud Run supports WebSocket connections and gRPC in addition to standard HTTP requests letting a broader range of real time and streaming application types run on the platform.

| Concept | Purpose |
|---|---|
| Service | Handles ongoing HTTP request traffic |
| Job | Runs a container to completion for a batch task |
| Revision | An immutable snapshot created on every deployment |

---

## 2. How It Works

Deploying a container to Cloud Run follows a repeatable straightforward process.

> 💡 **Deploying a container to Cloud Run**
> 
> Build a container image following Cloud Run's requirement to listen on a port.Push the image to Artifact Registry covered later in this course.Deploy the image to Cloud Run specifying memory CPU and concurrency settings.Test the new revision and gradually shift traffic to it if needed.Monitor request latency and error rate once the revision is fully live.

### 2.1 Rolling out a new revision gradually

Splitting traffic between an old and new revision by percentage lets a team validate a risky change on a small slice of real traffic before fully committing to the new version.

### 2.2 Rolling back to a previous revision instantly

Because every revision is immutable and kept around rolling back simply means shifting traffic back to the previous revision instantly with no rebuild or redeploy needed at all.

### 2.3 Using revision tags for canary style testing

A revision can carry a tag giving it its own dedicated URL letting a team share a specific new version with internal testers before it ever receives a percentage of real production traffic.

---

## 3. Architecture

Cloud Run fits naturally as the compute layer behind an HTTPS load balancer or as a target invoked directly by other GCP services.

![A load balancer routes through a serverless network endpoint group to a Cloud Run service which then reaches a database](../images/gcp-cloud-run/1786804338233-531870513.png)

*A load balancer routes through a serverless network endpoint group to a Cloud Run service which then reaches a database*

### 3.1 Connecting Cloud Run to a Cloud SQL database

Cloud Run offers a direct built in Cloud SQL connection option letting a service reach a database securely without needing a separate serverless VPC connector for that specific connection.

### 3.2 Triggering Cloud Run from an Eventarc event

A Cloud Run service can be invoked directly by an Eventarc trigger covered later in this course letting an event driven architecture use full containers instead of being limited to Cloud Functions.

### 3.3 Running several microservices each as its own Cloud Run service

A microservices architecture can deploy each service as its own independent Cloud Run deployment letting every service scale and deploy on its own schedule without affecting the others.

### 3.4 Integrating Cloud Run into a CI/CD pipeline

A CI/CD pipeline built with Cloud Build covered in a later module typically builds a container image and deploys it directly to Cloud Run as the final step of every merge to the main branch.

### 3.5 Running a sidecar container alongside the main service

Cloud Run supports deploying multiple containers together in one service where a sidecar container handles a supporting responsibility like a proxy alongside the main application container.

---

## 4. Key Features

- Runs any container image rather than being limited to a fixed set of language runtimes
- True scale to zero means zero cost during idle periods
- Revision based deployment with built in traffic splitting for safe rollouts
- Supports both request driven services and run to completion jobs

### 4.1 CPU allocation always on versus only during requests

A service can allocate CPU only while actively handling a request or keep it allocated continuously which matters for a workload doing background work between requests that would otherwise get throttled.

### 4.2 Startup and liveness probes for finer health control

Cloud Run supports startup and liveness probes similar to what a Kubernetes deployment offers giving a team fine grained control over exactly when an instance is considered ready to serve traffic.

### 4.3 Mapping a custom domain directly to a service

A Cloud Run service can have a custom domain mapped directly to it with automatic TLS certificate management letting a team serve traffic from their own domain without setting up a separate load balancer.

---

## 5. Hands-on / CLI

Deploying and managing a Cloud Run service from the CLI follows a short consistent set of commands.

### 5.1 Deploying a container image as a service

```bash
# Deploys a container image from Artifact Registry as a Cloud Run service
gcloud run deploy api-service \
  --image=us-central1-docker.pkg.dev/my-project-id/repo/api:latest \
  --region=us-central1 \
  --platform=managed
```

### 5.2 Splitting traffic between two revisions

```bash
# Splits traffic ninety-ten between the latest and previous revision
gcloud run services update-traffic api-service \
  --region=us-central1 \
  --to-revisions=LATEST=10,api-service-00042=90
```

### 5.3 Creating a Cloud Run job for a batch task

```bash
# Creates a job that runs a container to completion rather than serving requests
gcloud run jobs create nightly-batch \
  --image=us-central1-docker.pkg.dev/my-project-id/repo/batch:latest \
  --region=us-central1
```

### 5.4 Viewing logs from a running service

```bash
# Streams recent logs from a Cloud Run service
gcloud run services logs read api-service --region=us-central1 --limit=50
```

### 5.5 Executing a Cloud Run job on demand

```bash
# Triggers an on demand execution of an existing Cloud Run job
gcloud run jobs execute nightly-batch --region=us-central1
```

### 5.6 Setting concurrency and instance bounds

```bash
# Configures concurrency and minimum instance count for a service
gcloud run services update api-service \
  --region=us-central1 \
  --concurrency=80 \
  --min-instances=1
```

---

## 6. IAM & Security

A Cloud Run service's identity and invocation permissions determine its real security posture.

### 6.1 Scoping a service's identity narrowly

A Cloud Run service should run under a service account scoped only to what that specific workload needs following the same least privilege principle covered earlier in this course.

### 6.2 Requiring authenticated invocation

A service can require every caller to authenticate rather than allowing unauthenticated public access which matters for any internal service that should never be reachable directly from the open internet.

- Default to requiring authentication unless a service is truly meant to be public
- Review each service's IAM invoker bindings during a regular access review

### 6.3 Mounting secrets directly from Secret Manager

Cloud Run supports mounting a secret from Secret Manager covered later in this course directly as an environment variable or file avoiding the need to embed sensitive values in a container image.

### 6.4 Scanning container images for known vulnerabilities

A container image deployed to Cloud Run can be scanned for known vulnerabilities before deployment using the same scanning tooling covered in a later security module for container based workloads generally.

---

## 7. Networking

Cloud Run can be configured for either public reachability or fully private internal access.

### 7.1 Controlling ingress with internal only settings

A service can be restricted to only accept traffic from inside the VPC or through a load balancer removing direct public internet reachability even though the service technically has an HTTPS endpoint.

### 7.2 Reaching private VPC resources through a connector

A serverless VPC connector or direct VPC egress lets a Cloud Run service reach private resources inside a VPC such as an internal API that has no public endpoint.

---

## 8. Scaling & Availability

Cloud Run handles scaling automatically with configuration options controlling exactly how aggressively it scales.

### 8.1 Setting minimum and maximum instance bounds

A minimum instance count keeps some instances warm avoiding cold starts while a maximum instance count protects against runaway scaling during an unexpected traffic surge.

### 8.2 Deploying to multiple regions for resilience

A critical service can be deployed to more than one region with a global load balancer routing traffic giving Cloud Run the same regional fault tolerance pattern covered earlier for VM based workloads.

### 8.3 Scaling a job's parallel task count

A Cloud Run job can run many parallel tasks at once processing a large batch far faster than a single sequential run would allowing a team to tune parallelism against the batch size and time budget.

---

## 9. Pricing & Cost Optimization

Cloud Run bills based on CPU memory and request count consumed only while actively serving traffic making it extremely cost efficient for variable workloads.

### 9.1 How higher concurrency reduces cost per request

Allowing more concurrent requests per instance means fewer total instances are needed to serve the same traffic which directly lowers overall cost as long as the application can safely handle that concurrency.

### 9.2 The cost tradeoff between the two CPU allocation modes

Allocating CPU only during requests costs less but throttles background work while keeping CPU always allocated costs more but supports workloads doing real processing between requests.

---

## 10. Monitoring & Troubleshooting

Cloud Run integrates directly with Cloud Logging and Cloud Monitoring giving a team visibility into request latency error rate and instance count out of the box.

### 10.1 Debugging a revision that fails to start

A revision failing to start almost always traces back to the container not listening correctly on the expected port which shows up clearly in the revision's startup logs.

- Check revision logs immediately after a deployment that fails health checks
- Watch for a spike in cold starts signaling minimum instances may need adjusting

> **Common beginner mistake**
> 
> Forgetting that a container must listen on the port GCP provides through an environment variable is a common early mistake that causes every new revision to fail immediately.

### 10.2 Tracing a slow request through Cloud Trace

Cloud Trace covered later in this course integrates with Cloud Run letting a team see exactly where time is spent within a slow request rather than guessing at the bottleneck.

---

## 11. Real-World Use Cases

Companies migrating an existing containerized application to serverless commonly choose Cloud Run since it runs the exact same container with no code changes required at all.

API teams building microservices favor Cloud Run for the combination of full container flexibility and true scale to zero cost efficiency during low traffic periods.

Data teams running nightly batch jobs use Cloud Run jobs to run a containerized task to completion without needing to manage a scheduler on top of a persistent VM.

Startups launching a new product often start directly on Cloud Run since it lets a small team ship a full containerized application without ever setting up a Kubernetes cluster.

Media companies running image or video processing pipelines use Cloud Run jobs for the processing steps since each job scales to exactly the batch size needed and costs nothing once the batch finishes.

---

## 12. Common Mistakes

A few mistakes repeat often when teams first deploy to Cloud Run.

- Forgetting the container must listen on the port provided through the environment variable
- Leaving a service publicly invokable when it should have required authentication
- Never adjusting concurrency settings away from the default for a specific workload's needs
- Choosing Cloud Run for a workload that truly needed the deeper control GKE provides instead
- Deploying a new revision straight to full traffic instead of splitting traffic gradually

Cloud Run gives a team the flexibility of a full container with the operational simplicity of serverless and understanding when that combination fits best rounds out the compute options covered across this module.

The next topic on GKE covers the deepest level of control among all the compute options in this module for teams whose needs eventually outgrow what a fully managed serverless platform can offer.
