# Pull Image

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-pull-image

Aryan was a platform engineer at a logistics company in Hyderabad that tracked about 30,000 delivery bikes. The team ran 18 self hosted CI runners in one AWS VPC, and every build started by pulling base images from Docker Hub. One Tuesday, two weeks before the Diwali sale, builds began failing at 11:40 AM with a short, confusing line in the logs.

`toomanyrequests: You have reached your unauthenticated pull rate limit.` By 4 PM, 23 deploys had failed and each retry burned another 9 minutes of a developer's day. Nothing in the code had changed. The problem was that all 18 runners left the VPC through one NAT gateway, so Docker Hub saw one IP address making hundreds of anonymous pulls. Aryan realised the team ran `docker pull` thousands of times a week without knowing what it really did.

![Map of this topic. A black header node reads Pull Image and points to a dashed box with six parts in two rows. Top row: what a pull does, registry to local disk, in yellow; image references, registry, repo, tag and digest; inside a pull, manifests and layers. Bottom row: pull options, platform, digest and quiet, in yellow; rate limits and caches, Aryan's CI outage; interview questions, what they really ask, in grey.](../images/docker-pull-image/1796022597464-740627284.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker pull Actually Does

> 💡 **In one line**
> 
> docker pull downloads an image from a registry, layer by layer, checks every piece against its sha256 digest, and stores it locally so containers can start from it without touching the network again.

A pull does not start anything. When it finishes, the image simply sits in local storage. `docker run`, `docker compose up` and Kubernetes all pull automatically when an image is missing, so most engineers pull far more often than they type the command.

Running the pull on its own is still useful. It warms a machine before a deploy, lets you time downloads separately from startup, and shows you exactly which digest you received.

> Every container you have ever started began with a pull, whether you saw it or not.

---

## 2. Reading an Image Reference

The argument you give to `docker pull` is an image reference. It has up to five parts, and Docker fills in defaults for the ones you skip.

| Part | Example | Default if missing |
|---|---|---|
| Registry | docker.io, quay.io, ghcr.io, 123456789012.dkr.ecr.ap-south-1.amazonaws.com | docker.io |
| Namespace | library, grafana, my-team | library on Docker Hub |
| Repository | nginx, python, payments-api | Always required |
| Tag | 1.28-alpine, 3.13-slim | latest |
| Digest | @sha256:9b2e4c... | None, the tag decides |

```bash
docker pull nginx
docker pull nginx:1.28-alpine
docker pull quay.io/prometheus/prometheus:v3.5.0
docker pull public.ecr.aws/docker/library/redis:7-alpine
```

*Short Docker Hub names, a version tag, Red Hat Quay, and the copy of official images on Amazon ECR Public.*

> **Note**
> 
> If the first part of the name has a dot or a colon, or is localhost, Docker treats it as a registry host. That is how quay.io/prometheus/prometheus goes to Quay and not to Docker Hub.

---

## 3. What Happens Inside a Pull

A pull is a short conversation between the Docker daemon and the registry over HTTPS using the OCI distribution API.

![Flow in three rows of two steps. First row: docker pull, where the CLI asks the daemon, then the daemon gets an auth token, anonymous or logged in. Second row: it fetches the index manifest and picks your platform, highlighted in yellow, then downloads only the missing layers in parallel. Third row: it verifies the sha256 of every blob, highlighted in yellow, then the image is unpacked and tagged, ready for docker run, shown in black.](../images/docker-pull-image/1796022598157-963431754.png)

*A pull only downloads what is missing and verifies everything it receives.*

- **Token:** the daemon asks the registry's auth service for a token, anonymous unless you ran `docker login`.
- **Index manifest:** for a multi platform image, a list of one manifest per CPU type. The daemon picks the one matching your machine, such as linux/amd64.
- **Image manifest:** lists the config file and the layers, each named by its sha256 digest.
- **Layers:** compressed tar files. Any layer already on disk is skipped, which is why the second pull of a related image is fast.
- **Verify:** each download is hashed and compared to its digest. A single changed byte fails the pull.

You can see the layer skipping in action. The official `nginx:alpine` images are built on top of `nginx:alpine-slim`, so pulling slim first and the full alpine tag second reuses most layers. On a laptop with Docker Desktop the second pull looks like this; your layer IDs and digest will differ.

```bash
docker pull nginx:1.28-alpine-slim
docker pull nginx:1.28-alpine
```

```plaintext
1.28-alpine: Pulling from library/nginx
f18232174bc9: Already exists
61ca4f733c80: Already exists
b464cfdf2a63: Already exists
d7e507024086: Already exists
81bd8ed7ec67: Already exists
197eb75867ef: Already exists
34a64644b756: Pull complete
39c2ddfd6010: Pull complete
Digest: sha256:65645c7bb6a0661892a8b03b89d0743208a18dd2f3f17a54ef4b76fb8e2f2a10
Status: Downloaded newer image for nginx:1.28-alpine
docker.io/library/nginx:1.28-alpine
```

---

## 4. Pull Options You Will Actually Use

#### Pin an exact image by digest

```bash
docker pull nginx@sha256:65645c7bb6a0661892a8b03b89d0743208a18dd2f3f17a54ef4b76fb8e2f2a10
```

*A digest pull always returns the same bytes, even if the tag has moved since.*

#### Pull for a different CPU type

```bash
docker pull --platform linux/arm64 python:3.13-slim
docker image inspect python:3.13-slim --format '{{.Os}}/{{.Architecture}}'
```

*Useful on an Intel laptop when the image will run on ARM Graviton servers.*

```plaintext
linux/arm64
```

#### Quiet output for scripts, and checking what you got

```bash
docker pull --quiet redis:7-alpine
docker image ls --digests redis
```

*`--quiet` prints only the final reference. `--digests` adds the digest column.*

```plaintext
docker.io/library/redis:7-alpine
REPOSITORY   TAG        DIGEST                                                                    IMAGE ID       CREATED       SIZE
redis        7-alpine   sha256:bb186d083732f669da90be8b0f975a37812b15e913465bb14d845db72a4e3e08   a3a5b1e2c7f0   2 weeks ago   61.2MB
```

Avoid `docker pull --all-tags` unless you really mean it. On a popular repository it downloads hundreds of images and gigabytes of data.

---

## 5. Pull Policies in run, Compose and Kubernetes

Most pulls happen inside other tools, and each tool has a rule for when to pull again.

| Tool | Setting | Behaviour |
|---|---|---|
| docker run | --pull=missing (default) | Pull only if the image is not local |
| docker run | --pull=always | Check the registry every time |
| docker run | --pull=never | Fail if the image is not already local |
| Docker Compose | pull_policy: always / missing / never | Same idea per service; docker compose pull refreshes all |
| Kubernetes | imagePullPolicy: IfNotPresent / Always / Never | Default is Always for latest or no tag, otherwise IfNotPresent |

Here is a Kubernetes Deployment that pins by digest and pulls from a private registry using a Secret of type `kubernetes.io/dockerconfigjson`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      imagePullSecrets:
        - name: regcred
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/tracking-api@sha256:4c8e2f1a7b9d3e6c0a5f2b8d1e7c4a9f3b6d0e2c8a5f1b7d4e9c3a6f0b2d8e5c
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
```

*With a digest, IfNotPresent is safe: the node can never run a stale image under the same name.*

---

## 6. Rate Limits, Logins and Mirrors

Docker Hub limits how many pulls it serves in a 6 hour window. Anonymous pulls are counted per IP address, and logged in accounts get a higher limit, with paid plans higher still. The exact numbers change, so check Docker's documentation, but you can ask Docker Hub directly how much you have left.

```bash
#!/usr/bin/env bash
set -euo pipefail

TOKEN=$(curl -s "https://auth.docker.io/token?service=registry.docker.io&scope=repository:ratelimitpreview/test:pull" | jq -r .token)

curl -s --head -H "Authorization: Bearer ${TOKEN}" \
  https://registry-1.docker.io/v2/ratelimitpreview/test/manifests/latest \
  | grep -i ratelimit
```

*Docker's documented way to read your remaining anonymous pulls. A HEAD request does not use one up.*

From one of Aryan's runners, after the morning's builds, the output looked like this. `w=21600` is the window in seconds, which is 6 hours.

```plaintext
ratelimit-limit: 100;w=21600
ratelimit-remaining: 0;w=21600
docker-ratelimit-source: 13.234.118.42
```

There are three standard fixes, and big teams use all of them.

- **Log in:** `docker login -u ci-bot` with a personal access token, so pulls count against an account instead of a shared IP.
- **Use a mirror:** set `registry-mirrors` in `/etc/docker/daemon.json`. This only applies to Docker Hub images.
- **Use a pull through cache:** Amazon ECR, Azure Container Registry, Google Artifact Registry remote repositories and Harbor can all cache Docker Hub images inside your cloud.

```json
{
  "registry-mirrors": ["https://mirror.gcr.io"]
}
```

*A daemon.json mirror entry. Restart the Docker daemon after changing it.*

---

## 7. Aryan's Fix, Step by Step

![Top to bottom: a black node, 18 CI runners sharing one NAT IP, sends pulls to a yellow node, ECR pull through cache in ap-south-1. A yellow question asks whether the image is cached already. If yes, it is served from ECR with no Docker Hub pull. If no, it goes to Docker Hub as a logged in pull and is stored. Both paths end at a black node: builds finish with no rate limit errors.](../images/docker-pull-image/1796022598912-598979094.png)

*Most pulls never leave AWS once the cache is warm.*

1. **Confirm the cause:** the rate limit script showed `ratelimit-remaining: 0` and the NAT gateway IP as the source.
2. **Stop the bleeding:** a `docker login` step with a CI bot token went into every pipeline the same afternoon.
3. **Store Docker Hub credentials:** a Secrets Manager secret named with the required `ecr-pullthroughcache/` prefix.
4. **Create the cache rule:** `aws ecr create-pull-through-cache-rule --ecr-repository-prefix docker-hub --upstream-registry-url registry-1.docker.io --credential-arn <secret ARN>`.
5. **Rewrite FROM lines:** `nginx:1.28-alpine` became `<account>.dkr.ecr.ap-south-1.amazonaws.com/docker-hub/library/nginx:1.28-alpine`.
6. **Pin by digest:** production images moved to digests so every runner and node pulled identical bytes.

Failed builds from rate limits dropped to zero, and because layers now came from inside the same AWS region, the average pull fell from 74 seconds to 11. The Diwali sale shipped on time.

> 💡 **What changed**
> 
> Docker Hub did not change and neither did the images. Aryan moved most pulls inside AWS and made the rest authenticated, so one shared IP stopped being a single point of failure.

---

## 8. Common Myths

**✅ Pros**

- Reality: docker run already pulls missing images; an explicit pull is for warming, timing and checking digests.
- Reality: layers already on disk are skipped, so related images download much faster.
- Reality: a tag can point at a new image tomorrow; only a digest is fixed.
- Reality: on a multi platform image the daemon picks your CPU type automatically.

**❌ Cons**

- Myth: you must run docker pull before every docker run.
- Myth: every pull downloads the whole image again.
- Myth: pulling the same tag twice always gives the same image.
- Myth: you need a separate tag for ARM and Intel machines.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Anonymous pulls from shared CI runners | Rate limit errors in the middle of a release | Log in with a bot token and add a pull through cache |
| Using latest with IfNotPresent | Nodes keep running different old images | Use version tags or digests |
| Pulling on an M series Mac and copying the image to Intel servers | exec format error on start | Pull or build with --platform linux/amd64 |
| Running docker pull --all-tags | Gigabytes of images you never use | Pull only the tags you need |
| Assuming a mirror covers ghcr.io or ECR | registry-mirrors applies only to Docker Hub | Use a pull through cache for other registries |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when you run docker pull? | Auth token, index manifest, platform pick, missing layers, sha256 checks |
| Why is the second pull faster? | Layers are content addressed and shared, so existing ones are skipped |
| Tag vs digest when pulling? | Tag is mutable, digest is immutable and reproducible |
| How do you handle Docker Hub rate limits in CI? | Login, mirror or pull through cache, fewer pulls with digests and caching |
| When does Kubernetes pull again? | imagePullPolicy and its defaults for latest and tagged images |

#### A weak answer and a strong one

> docker pull downloads the image from Docker Hub so you can run it.

> docker pull gets a token from the registry, reads the index manifest, picks the manifest for my platform, downloads only the layers I do not already have and verifies each against its sha256 digest. In CI we pull through an ECR cache with a logged in upstream, so a shared NAT IP never hits Docker Hub's anonymous limit again.

The strong answer walks through the mechanism and links it to a real production problem, which is exactly what an interviewer is probing for.

---

## 11. Try This Today

- **Watch layer reuse:** pull `nginx:1.28-alpine-slim`, then `nginx:1.28-alpine`, and count the *Already exists* lines.
- **Pull another platform:** run `docker pull --platform linux/arm64 alpine:3.22` and check it with `docker image inspect`.
- **Pin a digest:** copy the digest from `docker image ls --digests alpine` and pull by it.
- **Check your limit:** save the rate limit script, run `shellcheck` on it, then run it and read your remaining pulls.
- **Clean up:** remove the test images with `docker image rm` when you are done.

---

## 12. Key Takeaways

- docker pull fetches manifests and layers from a registry and verifies each piece by its sha256 digest.
- Missing parts of a reference default to docker.io, library and latest.
- Layers already on disk are skipped, and the daemon picks your CPU platform automatically.
- Pin by digest when you need the exact same bytes everywhere.
- In CI, log in and use a mirror or pull through cache so shared IPs do not hit Docker Hub limits.
- Next up is **Push Image**, which covers the other direction: logging in, tagging for a registry and uploading your own images safely.
