# Dockerizing MCP Servers

*AI Engineer › MCP › Production MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/dockerizing-mcp-servers

The previous lesson covered deployment strategies, safely rolling out a new MCP server version. This lesson covers dockerizing MCP servers, the practice of packaging a server and everything it needs into a container so it runs the same way everywhere.

![MCP server code being packaged into a container, and the container running identically anywhere](../images/dockerizing-mcp-servers/1785833424068-431849181.png)

*This is exactly what dockerizing an MCP server does: it packages the server and its dependencies together so it behaves the same no matter where it runs.*

---

## 1. Introduction

### 1.1 What is it?

Dockerizing an MCP server means packaging the server's code and dependencies into a container image that runs consistently anywhere.

### 1.2 Why does it exist?

Dockerizing exists because a server that depends on the exact setup of one machine is fragile and hard to move between environments.

### 1.3 Why should you learn it?

Almost every way of running an MCP server in production, from a single VM to Kubernetes to Cloud Run, expects a container image. Many public MCP servers are also shared as images that a client starts with one docker run command. Packaging a server well, small, secure and reachable on the right port, is the first production skill in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shipping container holds goods in a standard box that any ship, train, or truck can carry, regardless of what is inside. A software container does the same for an application, packaging it so any compatible system can run it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An MCP server that only works because of specific software installed on one developer's machine will fail unpredictably elsewhere. Dockerizing solves this by packaging the server with the exact Python version and libraries it needs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Deployment strategies, covered in the previous lesson, describe how to roll out a new version safely. Dockerizing is what makes that new version a single immutable artifact, so the image you tested in staging is byte for byte the image that goes to production.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dockerfile | A text file describing how to build a container image |
| Container image | A packaged, read only snapshot of an application, its runtime and its dependencies |
| Container | A running instance of an image, isolated from other processes on the host |
| Layer | The result of one Dockerfile instruction; unchanged layers are reused from cache |
| Registry | A store for images, such as Docker Hub, GitHub Container Registry or AWS ECR |
| Port mapping | The -p host:container flag that forwards traffic from the host into the container |
| Tag | A label such as 1.0.0 that names a specific version of an image |

### 3.2 Fundamental principles

A server running directly on a host risks working only on that specific machine, while a server running in a container behaves the same everywhere.

![A server running directly on a host compared with a server running in a container that behaves the same everywhere](../images/dockerizing-mcp-servers/1785833426206-517450874.png)

*This comparison is exactly why dockerizing matters: it removes the it works on my machine problem by packaging everything the server needs together.*

### 3.3 Important components

- The Dockerfile, covered in this lesson as the description of how to build the image.
- The container image, covered here as the packaged, runnable result of that description.
- The container runtime, covered here as what actually runs the image on a given machine.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer writes a Dockerfile describing the server and its dependencies.
> - A container image is built from that Dockerfile.
> - The same image runs in any environment supporting the container runtime.
> - The running container exposes the server's normal MCP interface.

### 4.2 Internal processing

docker build runs each Dockerfile instruction in order and saves the result as a layer. If an instruction and the files it copies have not changed, Docker reuses the cached layer instead of running it again. That is why requirements.txt is copied and installed before the server code: editing server.py then only rebuilds the last few layers, not the slow pip install.

docker run creates a container from the image, starts the CMD process inside it and connects its network. Three details matter for MCP servers. First, a Streamable HTTP server must listen on 0.0.0.0 inside the container, because 127.0.0.1 there means the container itself and the published port will never reach it. Second, a stdio server talks over standard input and output, so the client must start it with docker run -i to keep stdin open. Third, CMD should use the JSON exec form so the Python process is PID 1 and receives the SIGTERM sent on docker stop, letting it shut down cleanly.

![A developer writing a Dockerfile, building a container image, and running the same image in any environment](../images/dockerizing-mcp-servers/1785833427932-615330990.png)

*This flow is exactly the standard dockerizing pattern, turning a server's setup instructions into a single, portable, runnable image.*

### 4.3 Data flow

A container image is built in layers: starting from a base image, adding installed dependencies, then adding the server code itself.

![A base image, dependencies being installed, server code being added, and the final container image](../images/dockerizing-mcp-servers/1785833429693-738652783.png)

*This layered structure is exactly what makes container builds efficient, since unchanged layers can be reused across builds.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A container image runs inside a container runtime, producing a running MCP server container that exposes the same MCP interface as before.

![A container image running inside a container runtime, producing a running MCP server container exposing the same interface](../images/dockerizing-mcp-servers/1785833431394-631720365.png)

*This end-to-end view is exactly how dockerizing fits within the broader production MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers Kubernetes deployment, examining how to run many containers reliably at scale.
- This connects directly to deployment-strategies, covered in the previous lesson, since containers make gradual rollout strategies much easier to implement.
- It also connects to distributed-mcp-architectures, covered in an earlier module, since containers are a natural building block for running many server instances.

### 5.3 Scalability considerations

Container images should stay small and fast to start, since every new replica has to pull the image and boot it. A python:3.12-slim based image with a few libraries is usually a couple of hundred MB, while a full python:3.12 base image is several times larger.

### 5.4 Where it fits in production

Production MCP servers are almost always packaged as containers, providing a consistent, portable unit for deployment and scaling.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful Dockerfile for a Python MCP server needs only a base image, the dependencies, the code and a start command.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY server.py .
CMD ["python", "server.py"]

```

### 6.2 Intermediate example

A multi-stage build installs dependencies into a virtual environment in a builder stage and copies only that environment into a clean final image. Compilers and pip caches used during the build never reach production, and the final image runs as a non root user.

```dockerfile
FROM python:3.12-slim AS builder
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.12-slim
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONUNBUFFERED=1
WORKDIR /app
COPY server.py .
RUN useradd --create-home --uid 10001 appuser
USER appuser
EXPOSE 8000
CMD ["python", "server.py"]

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production MCP server is packaged as a container image, tested in a staging environment using that exact image, and deployed to production using the identical image, ensuring what was tested is exactly what runs.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation has four files: the MCP server, its requirements, the Dockerfile and a smoke test client. The server uses the MCP Python SDK 2.x, where FastMCP from version 1 is now called MCPServer. It exposes one tool over Streamable HTTP and a plain /health route for container health checks.

server.py

```python
import os

from mcp.server import MCPServer
from starlette.requests import Request
from starlette.responses import JSONResponse

mcp = MCPServer("pincode-server")

PINCODES = {"560001": "Bengaluru", "400001": "Mumbai", "110001": "New Delhi"}


@mcp.tool()
def city_for_pincode(pincode: str) -> str:
    """Return the city for an Indian PIN code."""
    return PINCODES.get(pincode, "unknown")


@mcp.custom_route("/health", methods=["GET"])
async def health(request: Request) -> JSONResponse:
    return JSONResponse({"status": "ok"})


if __name__ == "__main__":
    mcp.run(
        "streamable-http",
        host=os.environ.get("HOST", "0.0.0.0"),
        port=int(os.environ.get("PORT", "8000")),
    )

```

requirements.txt

```text
mcp==2.3.0
```

Dockerfile

```dockerfile
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY server.py .

RUN useradd --create-home --uid 10001 appuser
USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health')"

CMD ["python", "server.py"]

```

.dockerignore keeps local junk and secrets out of the build context.

```text
.venv
__pycache__
.git
.env
*.pyc
```

smoke_test.py connects to the running server with the SDK's Client class, lists the tools and calls one.

```python
import asyncio
import sys

from mcp import Client


async def main(url):
    async with Client(url) as client:
        tools = await client.list_tools()
        print([t.name for t in tools.tools])
        result = await client.call_tool("city_for_pincode", {"pincode": "560001"})
        print(result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main(sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000/mcp"))

```

Build, run and test the image:

```bash
docker build -t pincode-mcp:1.0.0 .
docker run --rm -d -p 8000:8000 --name pincode-mcp pincode-mcp:1.0.0

curl http://localhost:8000/health
python smoke_test.py http://localhost:8000/mcp

docker logs pincode-mcp
docker stop pincode-mcp

```

Expected output of the curl and the smoke test:

```text
{"status":"ok"}
['city_for_pincode']
Bengaluru
```

### 7.2 Code explanation

- server.py reads HOST and PORT from environment variables and defaults HOST to 0.0.0.0, so the same file works inside a container and can be pointed at 127.0.0.1 for local runs.
- @mcp.custom_route adds a /health endpoint outside the MCP protocol, which Docker's HEALTHCHECK and later Kubernetes probes can call cheaply.
- requirements.txt pins the exact SDK version so a rebuild next month does not silently pick up a breaking release.
- The Dockerfile copies requirements.txt before server.py for layer caching, creates a non root user and uses the exec form of CMD.
- HEALTHCHECK uses Python's own urllib because slim images do not include curl.
- smoke_test.py is the check you run after every build: if it can list tools and get Bengaluru back, the image is good.

### 7.3 Best coding practices

- Copy dependency files before application code, so dependency installation can be cached across builds.
- Use a slim base image and pin its version, for example python:3.12-slim, rather than latest.
- Pin library versions in requirements.txt.
- Run as a non root user and never bake API keys or .env files into the image; pass secrets at run time.
- Listen on 0.0.0.0 for HTTP servers and log to stdout or stderr, never to files inside the container.
- For stdio servers write logs to stderr only, because stdout carries the JSON-RPC messages.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Docker Engine and Docker Desktop build and run images locally; BuildKit is the build engine behind docker build.
- Podman is a daemonless alternative that accepts the same Dockerfiles and commands.
- Registries such as Docker Hub, GitHub Container Registry, AWS ECR and Google Artifact Registry store and serve built images.
- Docker Compose runs an MCP server next to its dependencies, such as Postgres or Redis, from one YAML file.

### 8.2 Frameworks

CI platforms such as GitHub Actions or GitLab CI typically build the image, run the smoke test against it, scan it and push it to a registry on every merge, tagging it with the version or the Git commit SHA.

### 8.3 Tools

Image scanners such as Trivy, Grype and Docker Scout check an image for known vulnerabilities in the OS packages and Python libraries before it is deployed. docker history and dive show which layers make an image large.

### 8.4 When to use each

Use a straightforward single-stage Dockerfile for simple servers, and a multi-stage build once minimizing final image size matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Containers make a server's behavior consistent across development, testing, and production.
- They make scaling up new instances fast, since a new container starts from the same known-good image.

### 9.2 Drawbacks

- Poorly designed images can grow unnecessarily large, slowing down builds and deployments.
- Container orchestration adds its own layer of complexity on top of the containers themselves.

### 9.3 Trade-offs

Dockerizing trades a small amount of upfront packaging effort for major gains in consistency and deployment speed.

### 9.4 Common mistakes

- Copying application code before installing dependencies, breaking Docker's build layer caching.
- Including unnecessary files or tools in the final image, bloating its size.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses small, minimal base images and structures Dockerfiles to maximize build layer caching.

### 10.2 Optimization techniques

Use multi-stage builds to keep build tools out of the final runtime image, reducing its size and attack surface.

### 10.3 Performance recommendations

Order Dockerfile instructions from least to most frequently changing, maximizing how much of the build can be cached.

---

## 11. Real Company Usage

### 11.1 Docker MCP Catalog

Docker publishes MCP servers as images in its MCP Catalog on Docker Hub, and the MCP Toolkit in Docker Desktop runs them as containers for clients such as Claude Desktop and VS Code.

### 11.2 GitHub MCP server

GitHub's official MCP server is distributed as an image on GitHub Container Registry. Its documentation configures clients to start it with docker run -i --rm and pass the access token as an environment variable, the stdio pattern described in section 4.2.

### 11.3 MCP reference servers

Several reference servers in the modelcontextprotocol servers repository document a Docker option, with images under the mcp namespace on Docker Hub, such as mcp/fetch.

### 11.4 Managed container platforms

Google Cloud Run, AWS ECS with Fargate and Azure Container Apps all run any container image. Google Cloud's documentation includes a guide for hosting remote MCP servers on Cloud Run, so an image built as in this lesson can be deployed there without changes.

### 11.5 Production architecture

A typical production setup builds one image per commit in CI, tags it with the commit SHA, scans it, pushes it to a private registry and deploys that exact tag to staging and then to production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Dockerize a small MCP server, run it, and prove it works from outside the container with a real MCP client.

### 12.2 Step-by-step implementation

1. Write server.py with one tool and a /health route, listening on 0.0.0.0.
2. Write requirements.txt with a pinned mcp version and a .dockerignore.
3. Write the Dockerfile with dependency install before code copy, a non root user and a HEALTHCHECK.
4. Build the image and run it with -p 8000:8000.
5. Run curl on /health and the smoke test client against /mcp.
6. Change one line in server.py, rebuild, and confirm the pip install layer is reported as CACHED.
7. Convert it to a multi-stage build and compare sizes with docker images.

### 12.3 Production-ready approach

A production-ready approach uses a multi-stage build, a minimal final base image, and an automated pipeline to build and scan every image before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a server that starts fine but cannot be reached because it listens on 127.0.0.1 inside the container. Others are a stdio server started without -i, which exits immediately because stdin is closed, and a missing environment variable or secret that existed on the developer's laptop but was never passed to docker run.

### 13.2 Debugging techniques

Check docker logs first. Then open a shell inside the running container with docker exec -it  sh to check files, environment variables and whether the port is listening. docker inspect shows the health status and the last health check output.

### 13.3 Monitoring

Track container start time and resource usage, since a bloated image can slow down scaling under load.

### 13.4 Logging

Ensure container logs are captured centrally, since a crashed or replaced container should not take its logs with it.

### 13.5 Security

Scan images for known vulnerabilities before deployment, run as a non root user, and pass secrets such as API keys at run time through environment variables or a secrets manager rather than copying them into the image. Anything written into a layer can be read by anyone who can pull the image, even if a later layer deletes it.

### 13.6 Cost optimization

Smaller, well-optimized images reduce storage, transfer, and startup costs across many deployed instances.

---

## 14. Summary

### 14.1 Key takeaways

- Dockerizing packages an MCP server and its dependencies into a portable, consistent container image.
- A Dockerfile describes how to build that image, layer by layer.
- Containers make deployment, scaling, and rollback significantly more consistent and reliable.

### 14.2 Important points to remember

- Order Dockerfile instructions to maximise build layer caching.
- Listen on 0.0.0.0 for HTTP servers and use docker run -i for stdio servers.
- Keep images small with slim bases and multi-stage builds, and never bake secrets in.
- The next lesson covers Kubernetes deployment, running many containers reliably at scale.

### 14.3 Quick revision

Dockerizing packages an MCP server into a consistent, portable container image built from a well-structured Dockerfile. The next lesson covers Kubernetes deployment, running many containers reliably at scale.

