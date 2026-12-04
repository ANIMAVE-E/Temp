# Containerizing Agents with Docker

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-containerizing-agents-with-docker

An agent depends on far more than its own code. It needs a certain Python version and exact library versions and sometimes system tools. A laptop and a server rarely have the same of each. The agent that worked perfectly in development crashes on the server or behaves a little differently. **A container** packs the agent together with everything it needs into one image. Docker builds that image from a recipe file called a Dockerfile. The image gets a version tag and is stored in a registry. Every environment then runs the very same image. What passed in staging is byte for byte what runs in production.

![A Dockerfile is the recipe. It is built layer by layer into an image with a version tag. A registry stores images. The same container runs everywhere](../images/aad-containerizing-agents-with-docker/overview.png)

*Build once and run the same thing everywhere.*

This lesson covers images and containers and layers. It also covers a good Dockerfile for an agent and the habits that keep images safe and small. A Python example then simulates the layer cache to show why the order of steps in a Dockerfile matters.

---

## 1. Understanding Containers

These words describe how Docker packages an agent.

- **Image:** A packaged file system with the code and runtime and libraries.
- **Container:** A running copy of an image.
- **Dockerfile:** The recipe of steps that builds an image.
- **Layer:** The saved result of one step in the recipe.
- **Layer cache:** Reusing layers whose inputs did not change.
- **Registry:** A store for images such as a cloud container registry.

> 💡 **Think of It Like This**
> 
> Think of a fish curry stall in Kundapura that opens a second branch. If the new cook buys his own spices the curry tastes different. So the owner packs a sealed box with the exact masala and the same pan and a written recipe card.
> 
> Every branch opens the same box and the curry tastes the same.
> 
> **The sealed box is the image. Cooking from it at a branch is a running container. That recipe card is the Dockerfile.**

---

## 2. A Real Story: Works on My Laptop

Kundapura is a coastal town in Udupi district of Karnataka. Its harbour lands fish every morning for traders across the coast.

### 2.1 The Setup

A fish traders association in Kundapura used an agent that read catch reports and suggested opening prices for the morning auction. Secretary Narayana Kharvi wanted prices on traders phones before five in the morning. Developer Shwetha Shetty built the agent on her laptop with Python 3.12 and the newest libraries.

### 2.2 What Went Wrong

The server had Python 3.8 and older library versions. Someone installed packages by hand with no versions fixed. On the first morning the agent crashed at startup on a newer language feature. After a quick fix a library update changed how numbers were rounded and prices came out a little different from testing.

Traders opened the auction without suggested prices for two mornings.

![The agent worked on the laptop. The server had older Python and other packages. The agent crashed on startup. The auction morning went without prices](../images/aad-containerizing-agents-with-docker/mismatch.png)

*Laptop and server were never the same.*

### 2.3 One Image Everywhere

Shwetha packaged the agent as a container.

> 💡 **Step by Step**
> 
> - A Dockerfile started from an official Python 3.12 slim image.
> - Every package version was pinned in requirements.txt.
> - Requirements were copied and installed before the agent code.
> - The container ran as a normal user and not as root.
> - Each build got a version tag and went to a registry.
> - Staging and production pulled the same tagged image.

---

## 3. A Dockerfile for an Agent

A small Dockerfile covers most Python agents.

```dockerfile
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1
RUN useradd --create-home agent
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
USER agent
CMD ["python", "agent.py"]
```

![The agent image is built from a Python slim base image and pinned packages and agent code and prompts and a non root user with a start command](../images/aad-containerizing-agents-with-docker/layers.png)

*Slow steps first and fast steps last.*

| Step | Why |
|---|---|
| FROM python:3.12-slim | Known Python version with a small base |
| ENV PYTHONUNBUFFERED=1 | Log lines reach the container logs at once and are not held in a buffer |
| RUN useradd | Creates the normal user early so this layer is almost always cached |
| COPY requirements.txt first | Package layer is reused when only code changes |
| RUN pip install --no-cache-dir | Keeps the image smaller |
| COPY . . | Adds code and prompts last |
| USER agent | A break in does not get root |
| CMD ["python", "agent.py"] | The list form runs Python directly so it receives the stop signal and can shut down cleanly |

> **Golden Rule**
> 
> Copy and install requirements before copying the agent code. Then a code change rebuilds in seconds instead of reinstalling every package.

---

## 4. Keeping Images Safe

An image is shipped to many machines so mistakes spread far.

- **No secrets in the image:** Keys are passed in when the container starts.
- **A .dockerignore file:** Keeps .env files and local data and git history out.
- **Pinned versions:** The same packages on every build.
- **Non root user:** Limits damage if the agent is tricked.
- **Scanned base images:** Rebuild when the base gets security fixes.

A short .dockerignore file next to the Dockerfile keeps private and bulky files out of `COPY . .`.

```text
.env
.env.*
.git
__pycache__/
.venv/
data/
*.log
```

---

## 5. Tags and Registries

Tags tell you exactly which image is running.

| Tag Style | Example | Use |
|---|---|---|
| Version | auction-agent:1.4.0 | Releases |
| Git commit | auction-agent:9f3c2ab | Tracing a build to its code |
| latest | auction-agent:latest | Avoid in production |

Docker uses a few commands to turn this recipe into a running agent. Build the image with a version tag. Run it locally with settings from a file. Then push it to the registry so staging and production can pull it.

```bash
docker build -t auction-agent:1.4.0 .
docker run --rm --env-file .env.staging auction-agent:1.4.0
docker tag auction-agent:1.4.0 registry.example.com/fish/auction-agent:1.4.0
docker push registry.example.com/fish/auction-agent:1.4.0
```

The `--env-file` flag passes settings and keys in when the container starts. They never become part of the image. The registry address here is a placeholder. Each cloud gives its own registry address.

---

## 6. Layer Caching in Python

This example simulates how Docker builds layers. Each step gets a key from the previous layer and the step text and any files it copies. A step with a known key is reused from the cache. Two Dockerfiles build the auction agent and then rebuild after only agent.py changes. A small check also lists packages that are not pinned.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Install times are made up figures.

```python
import hashlib

FILES_V1 = {
    "requirements.txt": "httpx==0.28.1\npydantic==2.12.0\n",
    "agent.py": "print('auction agent v1')\n",
    "prompts/system.txt": "You help fish traders in Kundapura.\n",
}

FILES_V2 = dict(FILES_V1, **{"agent.py": "print('auction agent v2')\n"})

SECONDS = {"FROM": 0, "WORKDIR": 0, "ENV": 0, "COPY": 1, "RUN": 2, "USER": 0, "CMD": 0}
INSTALL_SECONDS = 95

BAD_ORDER = [
    "FROM python:3.12-slim",
    "ENV PYTHONUNBUFFERED=1",
    "RUN useradd --create-home agent",
    "WORKDIR /app",
    "COPY . .",
    "RUN pip install --no-cache-dir -r requirements.txt",
    "USER agent",
    'CMD ["python", "agent.py"]',
]

GOOD_ORDER = [
    "FROM python:3.12-slim",
    "ENV PYTHONUNBUFFERED=1",
    "RUN useradd --create-home agent",
    "WORKDIR /app",
    "COPY requirements.txt .",
    "RUN pip install --no-cache-dir -r requirements.txt",
    "COPY . .",
    "USER agent",
    'CMD ["python", "agent.py"]',
]


def step_seconds(step):
    if "pip install" in step:
        return INSTALL_SECONDS
    return SECONDS[step.split()[0]]


def copied_content(step, files):
    src = step.split()[1]
    if src == ".":
        return "".join(k + v for k, v in sorted(files.items()))
    return src + files[src]


def build(steps, files, cache):
    parent = ""
    total = 0
    lines = []
    for step in steps:
        op = step.split()[0]
        content = copied_content(step, files) if op == "COPY" else ""
        key = hashlib.sha256((parent + step + content).encode()).hexdigest()[:10]
        if key in cache:
            lines.append(f"    CACHED  {step}")
        else:
            cache.add(key)
            total += step_seconds(step)
            lines.append(f"    BUILD   {step}  ({step_seconds(step)} s)")
        parent = key
    return total, lines, parent


def run(name, steps):
    cache = set()
    print(name)
    t1, _, image1 = build(steps, FILES_V1, cache)
    print(f"  first build {t1} s  image {image1}")
    t2, lines, image2 = build(steps, FILES_V2, cache)
    print("  rebuild after editing agent.py")
    for line in lines:
        print(line)
    print(f"  rebuild time {t2} s  image {image2}")
    return t2


def pin_check(requirements):
    loose = [line for line in requirements.splitlines() if line and "==" not in line]
    return loose


def main():
    bad = run("Dockerfile with COPY . . before install", BAD_ORDER)
    print()
    good = run("Dockerfile with requirements copied first", GOOD_ORDER)
    print()
    print(f"Saved per code change: {bad - good} s")
    print("Unpinned packages in v1:", pin_check(FILES_V1["requirements.txt"]) or "none")
    print("Unpinned packages in a loose file:", pin_check("httpx\npydantic>=2\n"))


main()
```

### 6.2 What You Will See

Save the file as layer_cache.py and run `python layer_cache.py`.

```text
Dockerfile with COPY . . before install
  first build 98 s  image 7ef2d940da
  rebuild after editing agent.py
    CACHED  FROM python:3.12-slim
    CACHED  ENV PYTHONUNBUFFERED=1
    CACHED  RUN useradd --create-home agent
    CACHED  WORKDIR /app
    BUILD   COPY . .  (1 s)
    BUILD   RUN pip install --no-cache-dir -r requirements.txt  (95 s)
    BUILD   USER agent  (0 s)
    BUILD   CMD ["python", "agent.py"]  (0 s)
  rebuild time 96 s  image 4dcfc7e9b4

Dockerfile with requirements copied first
  first build 99 s  image 22cbf13225
  rebuild after editing agent.py
    CACHED  FROM python:3.12-slim
    CACHED  ENV PYTHONUNBUFFERED=1
    CACHED  RUN useradd --create-home agent
    CACHED  WORKDIR /app
    CACHED  COPY requirements.txt .
    CACHED  RUN pip install --no-cache-dir -r requirements.txt
    BUILD   COPY . .  (1 s)
    BUILD   USER agent  (0 s)
    BUILD   CMD ["python", "agent.py"]  (0 s)
  rebuild time 1 s  image 2806c17d59

Saved per code change: 95 s
Unpinned packages in v1: none
Unpinned packages in a loose file: ['httpx', 'pydantic>=2']
```

### 6.3 How the Code Works

1. **BAD_ORDER and GOOD_ORDER.** Two recipes that differ only in when code is copied.
2. **copied_content.** Returns the files a COPY step brings in.
3. **build.** Hashes each step with its parent and reuses cached layers.
4. **run.** Builds once and rebuilds after a code change.
5. **pin_check.** Lists requirement lines with no exact version.

Look at the first Dockerfile. Editing agent.py changed the COPY . . layer so the package install ran again and the rebuild took 96 seconds. In the second Dockerfile the install layer came from the cache and the rebuild took 1 second. The loose requirements file shows two packages that could change on the next build.

### 6.4 Try These Changes Yourself

1. Change requirements.txt in version 2 and see which layers rebuild.
2. Edit the system prompt only and compare the two orders.
3. Add a step that copies prompts separately from code.

---

## 7. Common Mistakes

These mistakes make containers slow or unsafe.

### 7.1 Mistakes Teams Make

- Copying all code before installing packages.
- Unpinned package versions.
- Secrets baked into the image.
- Running as root.
- Deploying the latest tag with no version.
- Huge images full of build tools and caches.

> **Golden Rule**
> 
> Never put API keys inside an image. Anyone who can pull the image can read every file in it.

---

## 8. Interview Questions

These questions check whether you understand containers for agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What problem do containers solve? | The same runtime and packages in every environment. |
| What is a layer? | The saved result of one Dockerfile step. |
| Why copy requirements first? | So code changes reuse the package layer. |
| Where do secrets go? | Passed in at start and never in the image. |
| Why avoid the latest tag? | You cannot tell which build is running. |
| Why run as a normal user? | To limit damage if the container is broken into. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Package the agent and its runtime as one image.
- Pin every package version.
- Install packages before copying code.
- Keep secrets out and run as a normal user.
- Tag every image with a version.

### 9.2 What Comes Next

The same image needs different settings in each place. The next lesson **Environment Configuration** covers how to pass them in.

