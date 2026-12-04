# Docker

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/docker-2

Module 23 built several ways to expose a graph over HTTP: FastAPI, Flask, REST, WebSockets and Server-Sent Events. Every one of them still ran directly on a developer's own machine. Docker packages the graph, its FastAPI service from Module 23 and every dependency into one image that runs the same way on a laptop, a test server or a cloud machine.

This is the classic "works on my machine" problem. An agent depends on a particular Python version, exact package versions such as langgraph and langchain-core, and environment variables such as API keys. Docker turns all of that into one versioned artifact you can move from a laptop to a real server.

![Docker, packages the graph and its dependencies, runs identically anywhere](../images/docker-2/1786092513482-248776817.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's FastAPI service from Module 23 worked perfectly on a developer's laptop, then failed on the staging server. The server had a different Python version and an older langchain-core that a fresh pip install had picked up. After they wrapped the same service in a Docker image with pinned versions, they built it once in CI and ran that exact image in staging and production. That whole class of environment mismatch stopped.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A graph and its API service that only run correctly on one machine cannot be deployed reliably. Every new server becomes a manual setup job, and every small difference in versions is a possible outage.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Docker packages the graph, its Module 23 API service and every dependency into one image. Every environment runs the same tested image, so a deployment becomes "run version 1.4" instead of "set up a server and hope".

---

## 2. Core Concepts

### 2.1 Images and containers

An image is a read only package that contains a minimal Linux file system, the Python runtime, your installed packages and your code. A container is a running instance of an image, a normal process isolated with its own file system and network. Containers share the host's Linux kernel, so they start in a second or two and are much lighter than virtual machines.

### 2.2 A Dockerfile describes the image

A Dockerfile lists the steps to build an image. FROM picks a base image, WORKDIR sets the folder, COPY brings files in, RUN executes commands such as pip install, and CMD says what to start when a container runs. Each instruction creates a cached layer, so copy requirements.txt and install packages before copying your code. Then a code change does not reinstall every package.

### 2.3 Building once, running anywhere

docker build turns the Dockerfile into an image, and docker run starts a container from it. Tag images with a version such as langgraph-service:1.0 so you always know what is running. One caveat: images are built for a CPU architecture. An image built on an Apple Silicon Mac is arm64 by default, while most cloud servers are amd64. Use docker build --platform linux/amd64, or a multi architecture build with docker buildx, when they differ.

### 2.4 Environment variables, not baked in secrets

API keys and other secrets are passed into the container at run time with -e or --env-file, never written into the image. Anyone who can pull an image can read every file and ENV value inside it. A .dockerignore file keeps your local .env file, virtual environment and .git folder out of the build so they cannot be copied in by accident.

### 2.5 Ports and 0.0.0.0

Inside the container, uvicorn must listen on 0.0.0.0, not the default 127.0.0.1, or traffic from outside the container never reaches it. EXPOSE only documents the port. The -p 8000:8000 flag on docker run is what actually maps a port on your machine to the container.

| Concept | Role |
|---|---|
| Dockerfile | The recipe that describes how to build the image |
| Image | The built, versioned and portable package |
| Container | A running instance of that image |
| .dockerignore | Files kept out of the build such as .env and .venv |
| Registry | Where images are stored and pulled from |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, containerizing a graph's API service**
> 
> - Pin the graph's dependencies in requirements.txt.
> - Write a Dockerfile that starts from a slim Python base image, installs the dependencies and copies in the code.
> - Add a .dockerignore so secrets and local junk stay out of the image.
> - Build and tag the image with docker build.
> - Run a container with docker run, mapping the port and passing secrets as environment variables.
> - Push the tagged image to a registry so servers can pull the same image.

![A Dockerfile being built into an image with docker build, then started as a running container with docker run](../images/docker-2/1786092517637-544453752.png)

---

## 4. Architecture & System Design

### 4.1 One image, deployed anywhere

The usual flow is: CI builds the image from a commit, tags it with a version or the commit hash, pushes it to a registry such as Docker Hub, Amazon ECR, Azure Container Registry or Google Artifact Registry, and each environment pulls that exact tag. Staging and production differ only in the environment variables they pass in, not in the code or packages.

Containers are disposable. Anything written inside a container is lost when it is replaced, so the InMemorySaver used in demos is fine for testing but not for production. Real deployments keep graph state in an external checkpointer such as Postgres from Module 22, which the next topic runs next to the API with Docker Compose.

---

## 5. Examples

### 5.1 A simple example

The smallest useful Dockerfile runs a single Python script once and exits. This is handy for a batch job that invokes a graph over a list of inputs.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY run_graph.py .
CMD ["python", "run_graph.py"]
```

### 5.2 A slightly bigger example

Section 6 packages a full FastAPI service. On top of the simple version it runs as a non root user, adds a health check that Docker can use to mark the container healthy, and sets PYTHONUNBUFFERED so logs appear immediately in docker logs.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> LangGraph's own deployment tooling works this way. The langgraph CLI has a langgraph build command that turns a project described in langgraph.json into a Docker image, and the self hosted Agent Server runs that image next to Postgres and Redis. Your own FastAPI service follows the same idea with a Dockerfile you control.

---

## 6. Code Implementation

Here is a production minded Dockerfile for the FastAPI service in section 11. The slim base image keeps the image small, and the requirements are installed before the code is copied so rebuilds after a code change are fast.

```dockerfile
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY main.py .

RUN useradd --create-home appuser
USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')"

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

The slim image does not include curl, so the health check uses Python's built in urllib instead. If /health fails three times in a row, docker ps shows the container as unhealthy.

---

## 7. Libraries & Ecosystem

- Docker Desktop on Mac and Windows, or Docker Engine on Linux, for building and running images.
- docker buildx for multi architecture builds, for example amd64 and arm64 in one image.
- requirements.txt with pinned versions, or pyproject.toml with a lock file from a tool such as uv.
- Container registries such as Docker Hub, Amazon ECR, Azure Container Registry and Google Artifact Registry.
- The langgraph CLI's langgraph build and langgraph dockerfile commands if you deploy with LangGraph's Agent Server.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes environment mismatch, exactly the incident from this topic's story.
- Makes a deployment a matter of running a known, tested image tag, and a rollback a matter of running the previous tag.
- Works with almost every hosting option in this module, from Kubernetes to Render and Fly.io.

### 8.2 Limitations

- A single container has no automatic restarts across machines and no scaling. Kubernetes, later in this module, addresses that.
- Images are tied to a CPU architecture, so Apple Silicon builds may need --platform for amd64 servers.
- Large dependencies such as torch can push images past several gigabytes, which slows builds and deploys.
- Writing and maintaining Dockerfiles is a small but real ongoing job.

### 8.3 Alternatives to consider

To run the service locally alongside supporting containers such as Postgres or Redis, Docker Compose, the next topic, coordinates several containers together. Platforms such as Render and Railway can also build from source without a Dockerfile, at the cost of less control.

---

## 9. Best Practices

- Never bake API keys into the image. Pass them at run time and keep .env in .dockerignore.
- Use a slim base image and pin dependency versions so builds are small and reproducible.
- Copy requirements.txt and install before copying code to make good use of the layer cache.
- Run as a non root user and add a HEALTHCHECK or a /health endpoint for your platform to probe.
- Tag images with a version or commit hash instead of relying only on latest.

---

## 10. Real Company Usage

LangGraph's Agent Server is shipped as a Docker image, and the langgraph build command produces an image from your project for self hosting.

Managed container platforms covered later in this module, such as Amazon ECS on Fargate, Azure Container Apps, Google Cloud Run and Fly.io, all deploy from container images. Learning Docker once unlocks all of them.

Docker's official guidance and every major cloud's security guidance say to keep secrets out of images and inject them at run time from environment variables or a secret manager.

---

## 11. Hands-on Project

Create a folder with four files: main.py, requirements.txt, the Dockerfile from section 6 and a .dockerignore. Here is main.py. It wraps a small LangGraph graph with a checkpointer in FastAPI. Replace the respond node with a real LLM node later; it would read OPENAI_API_KEY or another key from the environment.

```python
import os
from fastapi import FastAPI
from pydantic import BaseModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

SERVICE_NAME = os.environ.get("SERVICE_NAME", "langgraph-service")

def respond(state: MessagesState) -> dict:
    return {"messages": [AIMessage(content=f"You said: {state['messages'][-1].content}")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=InMemorySaver())

app = FastAPI(title=SERVICE_NAME)

class ChatRequest(BaseModel):
    message: str
    thread_id: str = "default"

@app.get("/health")
def health():
    return {"status": "ok", "service": SERVICE_NAME}

@app.post("/chat")
def chat(request: ChatRequest):
    config = {"configurable": {"thread_id": request.thread_id}}
    result = graph.invoke({"messages": [("user", request.message)]}, config=config)
    return {"reply": result["messages"][-1].content, "messages_in_thread": len(result["messages"])}
```

Pin the packages in requirements.txt. These are the versions this lesson was tested with.

```text
fastapi==0.165.0
uvicorn[standard]==0.55.0
langgraph==1.2.24
langchain-core==1.8.5
```

Keep local files and secrets out of the image with .dockerignore.

```text
.env
.venv
__pycache__
*.pyc
.git
```

Build, run and test the container.

```bash
docker build -t langgraph-service:1.0 .
docker run --rm -p 8000:8000 --env-file .env langgraph-service:1.0

curl http://localhost:8000/health
curl -X POST http://localhost:8000/chat -H "Content-Type: application/json" -d '{"message": "hello", "thread_id": "t1"}'
curl -X POST http://localhost:8000/chat -H "Content-Type: application/json" -d '{"message": "again", "thread_id": "t1"}'
```

The three curl calls return the following. The message count grows to 4 on the second call because the checkpointer remembers thread t1. Restart the container and the count starts again from 2, which shows why production needs an external checkpointer.

```text
{"status":"ok","service":"langgraph-service"}
{"reply":"You said: hello","messages_in_thread":2}
{"reply":"You said: again","messages_in_thread":4}
```

---

## 12. Production Tips & Debugging

- Use docker logs  to see uvicorn output and docker exec -it  sh to look around inside a running container.
- If curl cannot connect, check that uvicorn listens on 0.0.0.0 and that you passed -p 8000:8000.
- If the container exits immediately, run it without -d and read the error. A missing package or a missing environment variable is the usual cause.
- "exec format error" means the image was built for a different CPU architecture. Rebuild with --platform linux/amd64.
- Move to Docker Compose, the next topic, once the service needs a database or Redis next to it.

> **Common mistake**
> 
> Writing COPY . . without a .dockerignore, or putting an API key in an ENV line, and then pushing the image to a registry. The .env file or the key is now inside the image layers, and deleting it in a later layer does not remove it. Anyone who can pull the image can read it, so rotate the key at once.

---

## 13. Summary

Docker packages the graph, its Module 23 API service and every dependency into one image that runs the same way on any machine, removing environment mismatch.

- A Dockerfile describes the image, docker build creates it and docker run starts a container from it.
- Pin versions, order layers for caching, run as non root and add a health check.
- Secrets are passed at run time and kept out of the image with .dockerignore.
- Containers are disposable, so real state belongs in an external checkpointer.
- The next topic, Docker Compose, runs this image alongside Postgres and other supporting containers.

