# Docker

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/docker-3

Uvicorn and Gunicorn, from the previous two topics, still assume a server that already has the right Python version and the right packages installed. Docker removes that assumption by packaging the application together with its whole runtime environment.

The result is an image that runs the same way on your laptop, on a teammate's machine, in CI and on a production server. That closes the classic it works on my machine problem.

![A Dockerfile built into an image, then run the same way anywhere](../images/docker-3/1786061669443-998390838.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team spent two days chasing a bug that appeared only on their production server. The cause was a different Python minor version and an unpinned library that had released a new version between two installs. After they packaged the app in a Docker image, with the Python version fixed by the base image and every dependency pinned in requirements.txt, the image tested in CI was byte for byte the image that ran in production.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An application that behaves differently on different machines wastes debugging time and causes confusing production surprises. Manual server setup is also slow to repeat and easy to get wrong.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Docker packages an application with its exact runtime environment, so the same image behaves the same way everywhere it runs, and setting up a new server becomes a single docker run command.

---

## 2. Core Concepts

### 2.1 The Dockerfile

A Dockerfile is a text file of build instructions. FROM picks a base image, such as python:3.12-slim. WORKDIR sets the working folder. COPY brings files in from your project. RUN executes a command at build time, such as pip install. CMD sets the command that runs when a container starts.

### 2.2 Building an image

docker build reads the Dockerfile and produces an image. An image is a read only, versioned package of files and settings. You give it a name and tag with -t, for example docker build -t my-fastapi-app:1.0 . where the final dot is the build context, the folder whose files COPY can see.

### 2.3 Images and containers

docker run starts a container, which is a running instance of an image with its own isolated file system, network and process list. One image can run as many containers at once. -p 8000:8000 publishes container port 8000 on the host, and -e passes environment variables such as a database URL.

### 2.4 Layer caching for faster builds

Every instruction in a Dockerfile creates a layer, and Docker reuses a cached layer when the instruction and its input files have not changed. Once one layer changes, every layer after it is rebuilt. That is why requirements.txt is copied and installed before the rest of the code. Editing main.py then only rebuilds the final COPY layer, and the slow pip install is reused from cache.

| Problem | Docker solution |
|---|---|
| Works on my machine, fails elsewhere | The same image, with the same Python and packages, runs everywhere |
| Manual server setup, error prone | A single, repeatable, versioned Dockerfile |
| Slow rebuilds after every code change | Layer caching, with dependencies installed before code is copied |
| Secrets copied around with the code | Secrets passed at run time as environment variables |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, containerizing a FastAPI app**
> 
> - Write a Dockerfile, starting from an official Python base image such as python:3.12-slim.
> - Copy requirements.txt and install dependencies, then copy the application code, in that order.
> - Add a .dockerignore so local files such as .env, .git and virtual environments never enter the image.
> - Build the image with docker build -t my-fastapi-app .
> - Run it with docker run -p 8000:8000 my-fastapi-app and pass configuration with -e or --env-file.

![Works on my machine meaning a different environment elsewhere, a Docker image meaning the same environment everywhere](../images/docker-3/1786061671488-698057730.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The build steps are ordered from what changes least to what changes most: base image, then dependencies, then application code. Docker can then reuse the unchanged layers at the bottom of the stack and rebuild only the top.

![A base Python image, dependencies installed, application code copied, in that deliberate order](../images/docker-3/1786061673110-747941130.png)

---

## 5. Examples

### 5.1 A simple example

A minimal Dockerfile for a small FastAPI application in main.py, with a requirements.txt next to it, started through the fastapi CLI.

```dockerfile
FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

CMD ["fastapi", "run", "main.py", "--port", "8000"]
```

This version follows the official FastAPI guide. fastapi run starts Uvicorn in production mode on 0.0.0.0, so requirements.txt must list fastapi[standard], which includes the CLI and Uvicorn.

### 5.2 A slightly bigger example

A more production ready Dockerfile. It adds Python settings suited to containers, a non root user, a health check and graceful shutdown, plus a .dockerignore file.

```dockerfile
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN useradd --create-home appuser
USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=3s \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health')"

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "2", "--timeout-graceful-shutdown", "20"]
```

```text
.git
.venv
__pycache__/
*.pyc
.env
tests/
```

PYTHONUNBUFFERED makes logs appear immediately in docker logs. The HEALTHCHECK uses Python itself because the slim image has no curl. The second block is the .dockerignore file, which keeps the local .env file and the virtual environment out of the build context.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team deployed the exact same Docker image across development, staging and production, with only environment variables differing between them, the pattern from the earlier Configuration module. Each image was tagged with the Git commit hash, so a bad release could be rolled back by simply running the previous tag again.

---

## 6. Code Implementation

The same minimal Dockerfile started with Uvicorn directly, followed by the commands that build and run it.

```dockerfile
FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

```bash
docker build -t my-fastapi-app .
docker run -p 8000:8000 --env-file .env my-fastapi-app
```

---

## 7. Libraries & Ecosystem

- Docker Engine and Docker Desktop, the tools that build and run images. Podman is a compatible alternative that runs the same Dockerfiles.
- Docker Hub, the registry hosting the official python images, plus private registries such as Amazon ECR, Google Artifact Registry and GitHub Container Registry for your own images.
- BuildKit, the default build engine, which handles caching and multi stage builds.
- Platforms such as Kubernetes, Amazon ECS, Google Cloud Run, Render and Railway, which all run these same images.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes environment mismatch between development, CI and production.
- A single, versioned Dockerfile replaces manual server setup steps.
- An image tagged per release makes rollback as simple as running the previous tag.
- The same image runs on any platform that supports containers.

### 8.2 Limitations

- Adds a learning curve and extra tooling compared to running Python directly.
- A poorly ordered Dockerfile wastes build time by invalidating cached layers.
- Images grow large when build tools, test data or the whole project folder are copied in without a .dockerignore.
- Containers share the host kernel, so they isolate less strongly than separate virtual machines.

### 8.3 Alternatives to consider

For a small app on a single server, running it directly with a virtual environment and a process manager such as systemd is still a valid and simpler choice. Tools such as uv can also pin the Python version and dependencies without containers, though they do not package system libraries the way an image does.

---

## 9. Best Practices

- Copy dependency files before application code, so layer caching works.
- Pin dependency versions in requirements.txt, so two builds of the same commit produce the same image.
- Use a slim base image and a .dockerignore to keep the image small.
- Run as a non root user, and use the exec form of CMD (a JSON array) so Uvicorn receives SIGTERM directly and can shut down gracefully.
- Never bake secrets into an image. Pass them at run time as environment variables, as covered in the Configuration module.

---

## 10. Real Company Usage

The official FastAPI documentation has a dedicated FastAPI in Containers guide, with a Dockerfile very close to the one in this lesson.

Docker Hub hosts official python images in full, slim and alpine variants, and most Python Dockerfiles start from one of them.

Managed platforms such as Google Cloud Run, AWS App Runner, Render and Railway can build or run a container image directly, which is why the next deployment topics all reuse the image from this lesson.

---

## 11. Hands-on Project

Containerize a small FastAPI application and check that the container is isolated from your machine.

```python
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def read_root():
    return {"message": "Hello from a container"}


@app.get("/health")
def health():
    return {"status": "ok"}
```

Save this as main.py with a requirements.txt containing fastapi and uvicorn, plus the production Dockerfile from section 5.2. Build it with docker build -t my-fastapi-app . and run it with docker run -p 8000:8000 my-fastapi-app. Open localhost:8000, then run docker ps and wait for the STATUS column to show healthy. Finally change the message, rebuild and notice in the build output that the pip install step is reported as CACHED.

---

## 12. Production Tips & Debugging

- If builds are slow, check that dependency installation comes before COPY . . and that a .dockerignore excludes large folders.
- If the app runs in the container but is unreachable, check that Uvicorn binds to 0.0.0.0 and that the port is published with -p.
- If docker stop takes ten seconds and then kills the app, CMD is probably in shell form, so SIGTERM never reaches Uvicorn. Use the JSON array form.
- Never add a secret to an image, even in a layer that a later step deletes. Earlier layers stay inside the image and can be read with docker history or by extracting the layers.
- Behind a load balancer that terminates HTTPS, set --forwarded-allow-ips to the balancer address so the app sees the real client IP and scheme.

> **Common mistake**
> 
> Copying the entire application code before installing dependencies. Every code change then invalidates the dependency layer, and every build reinstalls all packages from scratch.

---

## 13. Summary

Docker packages an application with its exact runtime environment, so the same image behaves identically on every machine and platform that runs it.

- Order Dockerfile steps for caching, add a .dockerignore and run as a non root user.
- Never bake secrets into an image, pass them at run time instead.
- The next topic covers Docker Compose, which runs a FastAPI app together with the services it depends on, such as a database and Redis.

