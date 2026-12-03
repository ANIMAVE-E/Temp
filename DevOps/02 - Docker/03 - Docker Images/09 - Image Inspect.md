# Image Inspect

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-inspect

Kartik worked on the platform team of an edtech company in Noida whose quiz app served about 4 lakh students during exam season. The team ran 24 EC2 nodes in an EKS cluster, and finance had a clear ask: move to AWS Graviton instances, which are ARM based and cheaper for the same work, and save around ₹1.5 lakh a month.

The first wave went badly. Kartik added a Graviton node group, and every `quiz-api` pod that landed on it went into `CrashLoopBackOff` with one line in the logs: `exec /usr/local/bin/uvicorn: exec format error`. On top of that, the new hardened namespace refused to start the pod at all with `container has runAsNonRoot and image will run as root`. The team spent three hours reading Dockerfiles, CI logs and Slack threads trying to work out what the image actually was.

The answer was already inside the image. `docker image inspect` would have said "amd64" and "no user set" in about thirty seconds. This topic shows how to read it.

![Map of this topic. A black header node reads Image Inspect and points to a dashed box with six parts in two rows. Top row: what inspect returns, JSON per image. Key fields, Config, platform and layers. One field, format and jq. Bottom row: multi platform, one tag, many CPUs. Graviton move, two crashes, one fix. Interview questions, what they really ask.](../images/docker-image-inspect/1796028028091-432936064.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker image inspect Returns

> 💡 **In one line**
> 
> `docker image inspect` prints the full low level metadata of a local image as JSON: its ID, tags, digests, CPU architecture, default user, environment, entrypoint, ports, labels and layer list.

The output is a JSON array with one object per image you name, so you can inspect several at once. The plain `docker inspect` command works too, but it searches every object type: containers, volumes, networks and images. If a container and an image share a name, add `--type image` or simply use `docker image inspect` to be sure.

Like history, inspect reads only the local image store. It makes no network call. The image must be pulled or built on your machine first.

Where `docker history` tells you how an image was built, `docker image inspect` tells you what the image *is* right now: the final values after every Dockerfile step has run. If a Dockerfile sets `ENV APP_ENV=dev` and later `ENV APP_ENV=production`, history shows both steps, but inspect shows only `production`.

---

## 2. The Fields That Matter

The raw output runs to well over a hundred lines, so Kartik piped it through `jq` and kept only the useful parts. The output below is from Docker Engine 27 on an Ubuntu 24.04 build server; your IDs, dates and sizes will differ, and newer Docker versions add a few extra fields.

```bash
docker image inspect quiz-api:3.2.0 | jq '.[0] | {Id, RepoTags, Created, Os, Architecture, Size, User: .Config.User, WorkingDir: .Config.WorkingDir, Entrypoint: .Config.Entrypoint, ExposedPorts: .Config.ExposedPorts, Labels: .Config.Labels, LayerCount: (.RootFS.Layers | length)}'
```

```json
{
  "Id": "sha256:b3eacc9d073359132ed3976172fdb4f0b268a16a6ba57eb1fa3a1c9899d70aa8",
  "RepoTags": [
    "quiz-api:3.2.0"
  ],
  "Created": "2026-11-27T10:42:18.512930811Z",
  "Os": "linux",
  "Architecture": "amd64",
  "Size": 198734512,
  "User": "",
  "WorkingDir": "/app",
  "Entrypoint": [
    "uvicorn",
    "main:app",
    "--host",
    "0.0.0.0",
    "--port",
    "8000"
  ],
  "ExposedPorts": {
    "8000/tcp": {}
  },
  "Labels": {
    "org.opencontainers.image.revision": "9f3c1e7",
    "org.opencontainers.image.source": "https://github.com/learnhub/quiz-api"
  },
  "LayerCount": 9
}
```

*Two lines explain the whole outage: Architecture is amd64 and User is empty.*

| Field | What it tells you | Why you care |
|---|---|---|
| Id | Hash of the image config | The exact identity behind every tag |
| RepoTags and RepoDigests | Local names and registry digests | Which names and pushed versions point here |
| Os and Architecture | Platform the image was built for | amd64 will not run on arm64 nodes and vice versa |
| Config.User | Default user for containers | Empty means root |
| Config.Env | Final environment variables | Spot wrong settings and leaked secrets |
| Config.Entrypoint and Cmd | What runs when a container starts | Explains surprising start behaviour |
| Config.ExposedPorts | Ports the image documents | EXPOSE does not publish; it only records |
| Config.Labels | Key value metadata | Source repo, git commit, team owner |
| RootFS.Layers | Ordered layer digests | Compare two images layer by layer |
| Size | Total size in bytes | Real disk cost of this one image |

---

## 3. Inspect Compared With Its Neighbours

Four commands look inside images. Each answers a different question, and reaching for the right one first saves time during an incident.

| Command | Reads from | Answers |
|---|---|---|
| docker image ls | Local store | Which images and tags do I have, and how big are they |
| docker history | Local store | Which build steps made this image, and which one is heavy |
| docker image inspect | Local store | What is this image configured to do right now |
| docker buildx imagetools inspect | Registry | Which platforms and digests sit behind a tag |

---

## 4. Pulling Out One Field With --format

Most of the time you want one value, not a page of JSON. The `--format` flag takes a Go template, the same syntax used by `docker ps` and `docker history`.

```bash
docker image inspect --format '{{.Os}}/{{.Architecture}}' quiz-api:3.2.0
docker image inspect --format 'user=[{{.Config.User}}]' quiz-api:3.2.0
docker image inspect --format '{{json .Config.Entrypoint}}' quiz-api:3.2.0
docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' quiz-api:3.2.0
```

*Wrapping User in brackets makes an empty value visible.*

```plaintext
linux/amd64
user=[]
["uvicorn","main:app","--host","0.0.0.0","--port","8000"]
9f3c1e7
```

- **{{.Field}}:** prints a plain value. Nested fields use dots, as in `.Config.User`.
- **{{json .Field}}:** prints lists and maps as JSON instead of Go's own format.
- **{{index .Map "key"}}:** reads a map key that contains dots, which label names usually do.
- **{{range .List}}{{println .}}{{end}}:** prints each item of a list on its own line.

```bash
docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' quiz-api:3.2.0 | grep -E '^(PYTHON_VERSION|APP_ENV)='
```

```plaintext
PYTHON_VERSION=3.12.12
APP_ENV=production
```

---

## 5. Answering Real Questions in Seconds

Here is how the three hour investigation would have gone with inspect. Each question maps to exactly one field.

![Three rows, each going left to right from a question to a field to an answer. Row one: which CPU, Graviton is arm64. The field .Architecture reads amd64, in yellow. Answer in black: wrong build, exec format error. Row two: runs as root, policy says no. The field .Config.User is empty, in yellow. Answer: empty means root, pod is blocked. Row three: which commit, for the bug report. The field .Config.Labels, revision label, in yellow. Answer: commit 9f3c1e7, no guessing.](../images/docker-image-inspect/1796028029032-690994248.png)

*Each question during the outage had a one field answer.*

- **exec format error:** the kernel was asked to run a binary built for another CPU. The image said `amd64`, and Graviton nodes are `arm64`. No code bug, no missing file.
- **runAsNonRoot rejection:** with no `USER` in the Dockerfile, the container starts as root, and the kubelet refuses to start it when the pod sets `runAsNonRoot: true`.
- **Which commit:** the CI pipeline already wrote the git SHA into an OCI label, so Kartik could open the exact commit without asking anyone.

> **Note**
> 
> Inspect checks the image only. A Kubernetes securityContext such as runAsUser, or docker run --user, can still override the user at runtime. That is why the kubelet looks at both the pod spec and the image.

---

## 6. Multi Platform Images and the Registry View

A single tag can hold builds for several CPUs. The registry stores an **image index**, a small list that points to one manifest per platform. When a node pulls the tag, the container runtime picks the manifest that matches its own CPU.

![A tag node, quiz-api:3.2.1, what the Deployment names, points to a yellow image index node, one digest for all platforms. The index points to three nodes in a row: linux/amd64 manifest and layers, linux/arm64 manifest and layers in yellow, and a grey unknown/unknown node for the build attestations. The arm64 node points to a black node: Graviton node pulls only arm64.](../images/docker-image-inspect/1796028029819-886295108.png)

*One tag, one index, one manifest per platform. Each node pulls only what matches its CPU.*

Local `docker image inspect` shows the one platform you have on disk. To see every platform behind a tag, ask the registry.

```bash
docker buildx imagetools inspect 123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1
```

```plaintext
Name:      123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1
MediaType: application/vnd.oci.image.index.v1+json
Digest:    sha256:884b6adfa2e5f4f7978902d5e292019d3eaa4b6131311d8d8ebf5f9604c921d7

Manifests:
  Name:        123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1@sha256:421bfdda70a615cc8cba534a7bd87258609603b136d3b444df5dcbf9ad0a8181
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    linux/amd64

  Name:        123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1@sha256:573bbbd8871310077300750385e40df6cb8479ce06c984ae5da3a043026bbe22
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    linux/arm64

  Name:        123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1@sha256:9c3e2166691686a043923c66f61f91f50137a62324b8d4ae75a18592e62079e6
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    unknown/unknown
  Annotations:
    vnd.docker.reference.digest: sha256:421bfdda70a615cc8cba534a7bd87258609603b136d3b444df5dcbf9ad0a8181
    vnd.docker.reference.type:   attestation-manifest

  Name:        123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1@sha256:019660615175a2389ed5bd9196e77dd10c69beed583829e972aa70e42ea85e45
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    unknown/unknown
  Annotations:
    vnd.docker.reference.digest: sha256:573bbbd8871310077300750385e40df6cb8479ce06c984ae5da3a043026bbe22
    vnd.docker.reference.type:   attestation-manifest
```

*The unknown/unknown entries are build attestations (provenance) that BuildKit attaches by default, one per platform. They are not extra platforms.*

To inspect a specific platform locally, pull it with `docker pull --platform linux/arm64` and then run `docker image inspect` on it.

> 💡 **Check the platform before you change the hardware**
> 
> Any move between CPU types, such as Intel to Graviton on AWS or to Ampere based VMs on Azure and Google Cloud, starts with one question for every image: does its index include linux/arm64? imagetools inspect answers it before a single pod crashes.

---

## 7. Kartik's Fix, Done Properly

With the cause clear, the fix took an afternoon.

1. **Set a numeric user** in the Dockerfile so the kubelet can verify it is not root.
2. **Record the commit** as an OCI label at build time.
3. **Build both platforms** with buildx and push one tag that holds amd64 and arm64.
4. **Check before deploy** with a small inspect script in CI.
5. **Roll out** to the Graviton node group with a nodeSelector, then retire the old nodes.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN useradd --system --uid 10001 --no-create-home app
ARG GIT_SHA=unknown
LABEL org.opencontainers.image.source="https://github.com/learnhub/quiz-api" \
      org.opencontainers.image.revision="${GIT_SHA}"
ENV APP_ENV=production
USER 10001
EXPOSE 8000
ENTRYPOINT ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*USER 10001 is numeric on purpose. A name like app cannot be checked by runAsNonRoot.*

```bash
docker run --privileged --rm tonistiigi/binfmt --install all
docker buildx create --name multi --driver docker-container --use
docker buildx build --platform linux/amd64,linux/arm64 --build-arg GIT_SHA="$(git rev-parse --short HEAD)" -t 123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1 --push .
```

*binfmt installs QEMU emulation so an amd64 build server can run arm64 RUN steps. The docker-container driver can build several platforms in one go.*

```bash
#!/usr/bin/env bash
set -euo pipefail
IMAGE="${1:?usage: check-image.sh <image>}"
WANT_ARCH="${2:-arm64}"
user="$(docker image inspect --format '{{.Config.User}}' "$IMAGE")"
arch="$(docker image inspect --format '{{.Architecture}}' "$IMAGE")"
if [[ -z "$user" || "$user" == "root" || "$user" == "0" ]]; then
  echo "FAIL: $IMAGE runs as root" >&2
  exit 1
fi
if [[ "$arch" != "$WANT_ARCH" ]]; then
  echo "FAIL: $IMAGE is $arch, expected $WANT_ARCH" >&2
  exit 1
fi
echo "OK: $IMAGE runs as user $user on $arch"
```

*check-image.sh: CI pulls the arm64 variant and runs this before any deploy.*

```plaintext
OK: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1 runs as user 10001 on arm64
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quiz-api
  namespace: quiz
spec:
  replicas: 6
  selector:
    matchLabels:
      app: quiz-api
  template:
    metadata:
      labels:
        app: quiz-api
    spec:
      nodeSelector:
        kubernetes.io/arch: arm64
      securityContext:
        runAsNonRoot: true
      containers:
        - name: quiz-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/quiz-api:3.2.1
          ports:
            - containerPort: 8000
```

*The Deployment pins pods to arm64 nodes and keeps the non root rule.*

All six pods came up on Graviton within four minutes. Two weeks later the old Intel nodes were gone and the monthly bill was down by about ₹1.4 lakh. More useful in the long run, every image in the company now passed the same inspect check before deploy.

---

## 8. Common Myths

**✅ Pros**

- Reality: an empty Config.User means the container starts as root.
- Reality: EXPOSE only records a port in the metadata; publishing needs -p or a Service.
- Reality: inspect shows final values after every step; history shows the steps.
- Reality: local inspect shows one platform; imagetools inspect shows every platform behind a tag.

**❌ Cons**

- Myth: if the Dockerfile does not mention a user, the container runs as a safe default user.
- Myth: a port in ExposedPorts is open to the outside world.
- Myth: inspect and history give you the same information.
- Myth: if the image runs on my laptop it will run on every node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using docker inspect on an ambiguous name | You get a container's JSON instead of the image's | Use docker image inspect or --type image |
| Building on a Mac with Apple silicon and deploying to amd64 | exec format error on the servers | Build with --platform or for both platforms |
| Setting USER app by name | runAsNonRoot cannot verify it and the pod fails | Use a numeric UID such as USER 10001 |
| Scrolling the raw JSON by eye | Missing the one field that matters | Use --format or jq to pull exact fields |
| Trusting local inspect for a remote tag | The registry may hold other platforms or a newer image | Run docker buildx imagetools inspect |

---

## 10. Interview Questions on This Topic

Inspect questions often hide inside debugging scenarios, such as a pod that will not start.

| Question | What a strong answer includes |
|---|---|
| What does docker image inspect show? | JSON metadata: ID, tags, digests, platform, Config with user, env, entrypoint, ports, labels, layers |
| How do you get one field? | --format with a Go template, json and index helpers, or jq |
| A pod logs exec format error. What do you check? | Image architecture against node architecture, then multi platform build |
| How do you know if an image runs as root? | Config.User empty, root or 0, and how the pod spec can override it |
| Inspect vs history? | Final configuration versus the steps and layer sizes that produced it |

#### A weak answer and a strong one

> docker inspect shows the details of an image in JSON format.

> docker image inspect returns the image's full metadata as JSON, so I use it to confirm what will actually run: Architecture, Config.User, Entrypoint, Env and labels. When our pods hit exec format error on Graviton, inspect showed amd64, so we switched to a buildx multi platform build and checked the registry with imagetools inspect. We also added a CI check that fails any image whose user is empty or root.

The strong answer names the fields, connects them to a real failure and shows a guardrail the candidate built.

---

## 11. Try This Today

This takes about 15 minutes on any machine with Docker. Nothing here costs money.

- **Inspect an official image:** `docker pull python:3.12-slim`, then print its platform, user and entrypoint with `--format`.
- **Compare with history:** build an image that sets the same ENV twice with different values, and compare `docker history` with `docker image inspect`.
- **See the platforms:** run `docker buildx imagetools inspect nginx:1.27` and count how many platforms the tag holds.
- **Write the guard:** save the check-image.sh script from section 7 and run it against an image with no USER, then against one with USER 10001.

---

## 12. Key Takeaways

- docker image inspect shows what a local image is configured to do, as JSON.
- Architecture, Config.User, Entrypoint, Env, ExposedPorts and Labels answer most debugging questions.
- Use --format with json and index, or jq, to pull exactly the field you need.
- Local inspect sees one platform; docker buildx imagetools inspect shows every platform behind a tag.
- An empty user means root, so set a numeric USER and check it in CI.
- Next up is **Image Caching**, which explains how Docker reuses layers between builds and how to order a Dockerfile so builds stay fast.
