# Docker

*AI Engineer › Deployment & LLMOps › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/docker

Model Endpoints, the last lesson of the Model Serving module, gave a served model a stable address. This lesson starts the Deployment module with Docker, the tool that packages your model server, its Python version, its libraries and often the model file itself into one container image, so it runs the same way on your laptop, a CI runner and a production server.

![An application and all its dependencies packaged together, Docker running that exact package identically anywhere it goes, the same behavior on a laptop a server or in the cloud](../images/docker/1785947197830-481184992.png)

*This is exactly what Docker provides: a packaged application that behaves identically no matter where it actually runs.*

---

## 1. Introduction

### 1.1 What is it?

Docker is a tool for building and running containers. A container is an isolated process that runs from an image, a read-only bundle holding a filesystem with your code, a Python runtime, system libraries and dependencies. Containers share the host machine's operating system kernel, so they start in seconds and are much lighter than virtual machines.

### 1.2 Why does it exist?

Installing Python, CUDA libraries and dozens of pinned packages by hand on every server is slow and error prone, and small differences between machines cause bugs that are hard to trace. Docker exists so you describe the environment once in a Dockerfile, build it into an image, and run that exact image everywhere.

### 1.3 Why should you learn it?

Almost every way of deploying a model expects a container image. Kubernetes in the next lesson runs containers, serverless platforms such as Google Cloud Run and AWS Lambda accept container images, and LLM servers such as vLLM ship as official images. Knowing how to write a small, secure and reproducible Dockerfile is a basic skill for any AI engineer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shipping container holds goods the same way whether it travels by ship, train or truck, so ports can handle it without caring what is inside. A Docker image does the same for software: any machine with Docker can run it without knowing which Python version or libraries the app needs, because they are all inside the image.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Gurugram trained a model on a laptop with scikit-learn 1.5 and deployed it to a server where someone had installed a different version. Loading the saved model gave version warnings and slightly different predictions, and it took two days to notice. Packaging the model, the exact library versions and the server code in one Docker image removed the mismatch, because the laptop test and production now ran the same image.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> An endpoint is only as reliable as the process behind it. Docker makes that process reproducible: the image that passed your tests is byte for byte the image that runs in production, and rolling back means running the previous image tag.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dockerfile | A text file of instructions such as FROM, COPY and RUN that describe how to build an image |
| Image | A read-only, layered package of a filesystem and settings, identified by a name and tag such as review-sentiment:1.0.0 |
| Container | A running instance of an image, isolated from other processes on the host |
| Layer | The result of one Dockerfile instruction; unchanged layers are cached and reused on the next build |
| Registry | A server that stores and distributes images, such as Docker Hub, GitHub Container Registry or Amazon ECR |
| Tag | A label on an image, usually a version; avoid relying on latest in production |
| Volume | Storage mounted into a container that survives after the container stops, often used for large model weights |

### 3.2 Fundamental principles

Treat an image as an immutable build artefact. Build it once per version, give it a unique tag, test it, and promote the same image through staging and production. Configuration that differs between environments, such as API keys or the model version label, goes in environment variables at run time, never baked into the image.

![Manually installing dependencies on every machine being slow inconsistent and easy to get wrong compared with a Docker container being the exact same packaged environment everywhere it runs](../images/docker/1785947200084-264747901.png)

*This comparison shows exactly why Docker replaced manual, per-machine dependency setup for deploying real applications.*

### 3.3 Important components

- The Dockerfile, describing how to build the image step by step.
- The build context and .dockerignore, which decide what files Docker can copy into the image.
- The image, a versioned snapshot of your app, dependencies and often the model file.
- The registry, which stores images so servers and Kubernetes can pull them.
- The container runtime, which starts containers from images and applies limits on CPU, memory and GPU access.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A Dockerfile describes the application and its dependencies.
> - Docker builds a container image from that description.
> - The image is pushed to a registry and pulled wherever needed.
> - A running container behaves identically on any machine that pulls it.

### 4.2 Internal processing

When you run docker build, Docker executes each instruction in the Dockerfile and saves the result as a layer. If an instruction and its inputs have not changed, the cached layer is reused, which is why you copy requirements.txt and install packages before copying your code: editing app.py then only rebuilds the last small layer. docker run creates a container from the image with its own filesystem view and network, and starts the command given in CMD.

![A Dockerfile describing the application and its dependencies, Docker building a container image from that description, the image pushed to a registry and pulled wherever needed, a running container behaving identically on any machine that pulls it](../images/docker/1785947201930-617471653.png)

*This flow is exactly the practical process behind packaging and reliably deploying a model with Docker.*

### 4.3 Data flow

Docker matters for model deployment because the same image behaves the same across development, CI and production, dependencies are installed once at build time instead of on each server, and containers start quickly so they can be scaled up and down. Two caveats: an image built for one CPU architecture, such as arm64 on an Apple Silicon Mac, needs to be built for linux/amd64 to run on most cloud servers, and GPU containers still depend on the host's NVIDIA driver.

![Why Docker matters for reliable model deployment including the same container behaving identically across development and production, dependencies being packaged once removing manual setup errors, and containers starting quickly and being scaled easily on demand](../images/docker/1785947203794-310537287.png)

*Recognizing these benefits together is exactly why Docker became the standard way to package and deploy a model reliably.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model, its server code and its dependencies are built into an image and pushed to a registry with a version tag. Each server or Kubernetes node pulls that tag and runs it, so every replica serves the same model with the same libraries. Large LLM weights are often kept outside the image and mounted from a volume or downloaded at startup, so the image stays small.

![A model and its dependencies packaged into a Docker image, the image stored in a container registry ready to deploy, any server or cloud environment pulling the same image directly, the model running identically regardless of the underlying machine details](../images/docker/1785947205668-437800244.png)

*This end-to-end view is exactly how Docker lets a model run reliably and identically across different deployment environments.*

### 5.2 Component interaction

- The next lesson covers Kubernetes, which runs and scales many containers across a cluster.
- This builds directly on API Serving and Model Endpoints from the previous module, since the image usually contains that API server.
- CI/CD for LLMs, later in this module, automates building, testing and pushing images on every change.
- GPU Deployment, later in this module, covers running containers that need GPUs.

### 5.3 Scalability considerations

A containerised model can be started many times in parallel, which is the basis for horizontal scaling. Keep startup fast: a 10 GB image or a model that loads for two minutes slows every scale-up, so keep images lean and load big weights from fast storage.

### 5.4 Where it fits in production

Nearly every modern deployment path starts with a container image, whether the target is Kubernetes, a managed endpoint such as SageMaker with your own container, or a serverless container platform.

---

## 6. Examples

### 6.1 Beginner example

A first Dockerfile for the FastAPI model server from the API Serving lesson. It installs pinned requirements before copying the code so the dependency layer is cached, and starts uvicorn on port 8000.

```dockerfile
FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .
COPY model/ ./model/

EXPOSE 8000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]

```

### 6.2 Intermediate example

Build the image with a version tag, run it locally, check it, then push it to a registry. The -p 8000:8000 flag maps port 8000 on your machine to port 8000 in the container.

```bash
docker build -t review-sentiment:1.0.0 .

docker run --rm -p 8000:8000 -e MODEL_VERSION=1.0.0 review-sentiment:1.0.0

curl http://localhost:8000/health

docker tag review-sentiment:1.0.0 ghcr.io/your-team/review-sentiment:1.0.0
docker push ghcr.io/your-team/review-sentiment:1.0.0

```

The curl call returns {"status":"ok","model_version":"1.0.0"} once the server is up. On an Apple Silicon Mac add --platform linux/amd64 to docker build, or use docker buildx build --platform linux/amd64,linux/arm64 --push to build for both, otherwise the image may not start on an x86 cloud server.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team packages its model API into an image tagged with the Git commit, such as review-sentiment:3f2a9c1. CI builds and tests that image, pushes it to Amazon ECR, and the same tag is deployed to staging and then production. When a release misbehaves they redeploy the previous tag, which takes a minute because nothing has to be rebuilt.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a production style Dockerfile for the same server. It uses a multi-stage build so the final image contains only the virtual environment and the app, runs as a non-root user, adds a health check and starts uvicorn directly.

```dockerfile
FROM python:3.12-slim AS builder
WORKDIR /build
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.12-slim
RUN useradd --create-home --uid 10001 appuser
WORKDIR /app
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    MODEL_PATH=/app/model/model.joblib
COPY app.py .
COPY model/ ./model/
USER 10001
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=20s --retries=3 \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health', timeout=2)"]
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]

```

### 7.2 Code explanation

- The builder stage creates a virtual environment in /opt/venv and installs the pinned requirements. If a package needs compilers, they stay in this stage and never reach the final image.
- The final stage starts from a fresh slim image and copies only /opt/venv, app.py and the model folder.
- useradd and USER 10001 make the server run as a non-root user, which limits damage if the app is compromised.
- PYTHONUNBUFFERED=1 sends logs straight to standard output so docker logs and Kubernetes can collect them.
- HEALTHCHECK calls /health every 30 seconds with Python's standard library, because slim images do not include curl.
- CMD runs uvicorn in exec form, so it receives stop signals directly and shuts down cleanly.

### 7.3 Best coding practices

- Use a slim, pinned base image such as python:3.12-slim rather than a full or unpinned one.
- Pin every Python dependency to an exact version in requirements.txt.
- Copy requirements and install them before copying code, so code edits reuse the cached dependency layer.
- Add a .dockerignore so datasets, notebooks, .git and .env files never enter the image.
- Run as a non-root user and pass secrets as environment variables or mounted secrets at run time.
- Tag images with a version or commit hash, not just latest.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Docker Compose, run as docker compose, to start several containers together locally, such as a model API, Redis and a vector database.
- Docker Buildx for multi-platform builds and better build caching.
- Registries such as Docker Hub, GitHub Container Registry, Amazon ECR and Google Artifact Registry.
- NVIDIA Container Toolkit, which lets containers use the host's GPUs with docker run --gpus all.

### 8.2 Frameworks

Kubernetes, covered in the next lesson, is the most common platform for running containers at production scale. Simpler options such as Google Cloud Run, AWS App Runner and Azure Container Apps run a single container image with autoscaling and no cluster to manage.

### 8.3 Tools

Image scanners such as Trivy, Grype and Docker Scout check images for known vulnerabilities in system packages and Python libraries. Hadolint lints Dockerfiles and catches common mistakes such as unpinned base images.

### 8.4 When to use each

Use docker run for a quick local test, Docker Compose when your model needs other services locally, a managed container platform for one service with simple scaling, and Kubernetes when you run many services or need fine control over GPUs, rollouts and networking.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The same image behaves the same across development, CI and production.
- Dependencies are installed once at build time, not by hand on each server.
- Rollback is as simple as running the previous image tag.
- Containers start quickly and scale horizontally.

### 9.2 Drawbacks

- Images for deep learning are large, often several gigabytes with PyTorch and CUDA, which slows pushes, pulls and scale-up.
- GPU access needs the NVIDIA driver on the host and the NVIDIA Container Toolkit.
- Images built on Apple Silicon default to arm64 and need a linux/amd64 build for most servers.
- Containers share the host kernel, so they isolate less strongly than virtual machines.

### 9.3 Trade-offs

Docker trades a little build effort and some image storage for reproducible, versioned deployments. For model serving the main tuning decision is whether to bake weights into the image, which is simple and fully versioned, or load them at startup, which keeps images small for multi-gigabyte LLMs.

### 9.4 Common mistakes

- Copying the whole project, including datasets and .git, into the image because there is no .dockerignore.
- Leaving dependency versions unpinned so a rebuild silently changes library versions.
- Baking API keys or .env files into the image where anyone who pulls it can read them.
- Running as root and using the latest tag in production.
- Using python app.py with a development server instead of a proper server command such as uvicorn.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to build one immutable image per version, scan it, store it in a private registry and deploy it by tag or digest. Base images are refreshed regularly to pick up security fixes.

### 10.2 Optimization techniques

Use slim base images and multi-stage builds, install only runtime dependencies, and install CPU-only PyTorch wheels when the model does not need a GPU, which cuts gigabytes from the image.

### 10.3 Performance recommendations

Order Dockerfile instructions from least to most frequently changed so builds reuse the cache, and use BuildKit cache mounts or a CI build cache for pip downloads. Load the model once at startup, not per request, and give the container enough memory for the model plus request overhead.

---

## 11. Real Company Usage

### 11.1 vLLM

vLLM publishes an official vllm/vllm-openai Docker image that starts an OpenAI compatible LLM server, so teams can deploy an open model with a single docker run on a GPU machine.

### 11.2 Hugging Face

Hugging Face ships Text Generation Inference and Text Embeddings Inference as Docker images, and Hugging Face Spaces can run any app from a Dockerfile.

### 11.3 NVIDIA

NVIDIA distributes GPU optimised containers for PyTorch, Triton Inference Server and its NIM inference microservices through its NGC catalogue.

### 11.4 Amazon SageMaker

SageMaker runs every model inside a container, either one of its prebuilt framework images or your own image pushed to Amazon ECR.

### 11.5 Google Cloud Run

Cloud Run deploys any container image that listens on a port and scales it automatically, including to zero when there is no traffic.

### 11.6 Ollama

Ollama publishes an ollama/ollama image for running local LLMs in a container, with model files stored in a mounted volume so they survive container restarts.

### 11.7 Production architecture

A typical production architecture builds an image per commit in CI, scans and tests it, pushes it to a private registry, and deploys that exact tag to Kubernetes or a managed container platform. Large model weights live in object storage or a model registry and are mounted or downloaded at startup.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Containerise a complete review sentiment service: train a small model, write the FastAPI server, pin the requirements, exclude unneeded files, build the multi-stage image from section 7.1 and call it from your machine.

```python
from pathlib import Path
import joblib
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

texts = ["great food and fast delivery", "loved the taste", "very good packing",
         "cold food and late delivery", "terrible taste", "very bad packing"]
labels = ["positive", "positive", "positive", "negative", "negative", "negative"]

model = make_pipeline(TfidfVectorizer(), LogisticRegression()).fit(texts, labels)
Path("model").mkdir(exist_ok=True)
joblib.dump(model, "model/model.joblib")
print("Saved model/model.joblib")

```

```python
import os
from contextlib import asynccontextmanager
import joblib
from fastapi import FastAPI
from pydantic import BaseModel, Field

MODEL_PATH = os.getenv("MODEL_PATH", "model/model.joblib")
MODEL_VERSION = os.getenv("MODEL_VERSION", "dev")
state = {}

@asynccontextmanager
async def lifespan(app: FastAPI):
    state["model"] = joblib.load(MODEL_PATH)
    yield
    state.clear()

app = FastAPI(title="Review Sentiment", lifespan=lifespan)

class PredictRequest(BaseModel):
    texts: list[str] = Field(min_length=1, max_length=32)

@app.get("/health")
def health() -> dict:
    return {"status": "ok", "model_version": MODEL_VERSION}

@app.post("/v1/predict")
def predict(request: PredictRequest) -> dict:
    labels = state["model"].predict(request.texts).tolist()
    return {"model_version": MODEL_VERSION, "labels": labels}

```

```text
fastapi==0.165.0
uvicorn==0.55.0
scikit-learn==1.9.1
joblib==1.6.0

```

```text
.git
.venv
__pycache__/
*.pyc
data/
notebooks/
.env

```

### 12.2 Step-by-step implementation

1. Run train.py to create model/model.joblib.
2. Save the Dockerfile from section 7.1 next to app.py and requirements.txt.
3. Build the image with a version tag and run it in the background.
4. Call /v1/predict with curl and check the labels.
5. Inspect the running container with docker ps and docker logs, then stop it.

```bash
python train.py

docker build -t review-sentiment:1.0.0 .
docker run -d --name sentiment -p 8000:8000 -e MODEL_VERSION=1.0.0 review-sentiment:1.0.0

curl -X POST http://localhost:8000/v1/predict \
  -H "Content-Type: application/json" \
  -d '{"texts": ["fast delivery and great taste", "late and cold"]}'

docker ps
docker logs sentiment
docker image ls review-sentiment
docker stop sentiment

```

The predict call returns {"model_version":"1.0.0","labels":["positive","negative"]}. After about 30 seconds docker ps shows the container as healthy because the HEALTHCHECK passed. The model was saved and loaded with the same pinned scikit-learn version, so there are no version mismatch warnings. Push the image to a registry and any other machine can run the same service with one docker run.

### 12.3 Production-ready approach

A production ready approach adds a CI step that builds the image, runs the API tests inside it, scans it with Trivy and pushes it tagged with the commit hash. Secrets are passed at run time and the container gets explicit memory and CPU limits.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a container that works locally but fails elsewhere because of a missing environment variable, a file excluded by .dockerignore, or an image built for arm64 being run on an amd64 server, which fails with an exec format error.

### 13.2 Debugging techniques

Read docker logs for the container first. If it exits immediately, start a shell in the image with docker run -it --entrypoint sh image:tag and check files and environment variables. docker inspect shows the configured command, environment and health status.

### 13.3 Monitoring

Monitor container CPU and memory with docker stats or your platform's metrics. A model server that is killed and restarted again and again is often hitting its memory limit, which shows up as exit code 137.

### 13.4 Logging

Write logs to standard output and standard error rather than files inside the container, so Docker and Kubernetes can collect them centrally and they are not lost when the container is replaced.

### 13.5 Security

Scan images before deploying, run as a non-root user, keep secrets out of the image and its layers, and rebuild regularly so base image security fixes reach production.

### 13.6 Cost optimization

Keep images small to cut registry storage and transfer time, use CPU-only builds where possible, and delete old image tags with registry lifecycle rules.

---

## 14. Summary

### 14.1 Key takeaways

- Docker packages a model server, its runtime and dependencies into a versioned image.
- Containers from the same image behave the same across environments, apart from CPU architecture and host GPU drivers.
- A Dockerfile, a .dockerignore and a registry together make deployment repeatable.

### 14.2 Important points to remember

- Use slim pinned base images, pinned dependencies, multi-stage builds and a non-root user.
- Keep secrets out of images and tag every image with a version.
- The next lesson covers Kubernetes, which runs and scales these containers across a cluster.

### 14.3 Quick revision

Docker turns a model server into a versioned image that runs the same way on any machine with Docker, replacing error prone manual setup. Build it carefully, keep it small and secure, and promote the same tag through every environment. The next lesson covers Kubernetes, which runs and scales many containers reliably in production.

