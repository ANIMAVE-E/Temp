# Docker Automation

*Scripting › DevOps Scripting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-docker-automation

Advik ran the platform team of one at a cloud kitchen startup in Hyderabad. The orders API ran as Docker containers on four EC2 servers behind a load balancer. Releases were simple and manual: build the image on a MacBook, tag it `latest`, push it, then SSH into each server and run `docker pull` and `docker run`. It worked for eight months.

Then Advik got a new MacBook with an Apple chip. On a Friday at 7:40 PM, right as dinner orders peaked, the new release went out. Every container on the servers crashed with `exec /usr/local/bin/docker-entrypoint.sh: exec format error`. The image had been built for arm64, and the servers were amd64. Because the tag was `latest`, nobody could tell which image was the last good one. Rolling back took 22 minutes, and the team counted about ₹1.8 lakh in lost orders. The same week, the Jenkins build server stopped with a full 200 GB disk, 160 GB of it old images. Both problems had the same fix: stop doing Docker by hand.

![Map of this topic. A black header node, Docker Automation, points to six parts. CLI for scripts, using format, filter and inspect. Meaningful tags, the git SHA instead of latest. A build and push script with buildx, cache and platform. Run until healthy, wait then roll back. Cleanup on a timer, prune with filters. And interview questions, what they really ask.](../images/scripting-docker-automation/1796034373597-604466847.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Automation Means

> 💡 **In one line**
> 
> Docker automation is scripting the build, tag, push, run, health check and cleanup of containers so every image is built the same way, traced to a commit and deployed with checks instead of hope.

Most Docker work in a team is the same five commands in a slightly different order. Doing them by hand invites small mistakes: the wrong platform, the wrong tag, a forgotten health check. A script removes those choices. You have three main tools for it:

| Tool | Best for | Watch out for |
|---|---|---|
| Bash plus the docker CLI | Build and push scripts, single server deploys, cleanup jobs | Parsing human output instead of using --format |
| Docker Compose | Several containers on one host, local dev, small servers | It is not a multi server orchestrator |
| Python with the docker SDK | Reports and logic across many containers | Another dependency to install and keep updated |

This lesson uses Bash and the CLI, because that is what you will find in most pipelines and servers.

---

## 2. The Docker CLI Features Built for Scripts

The default output of `docker ps` is a table for humans. Scripts should ask Docker for exactly the fields they need with Go templates and filters.

| Option | What it gives you | Example |
|---|---|---|
| --format | Only the fields you pick | docker ps --format '{{.Names}} {{.Status}}' |
| --filter | Only matching objects | docker ps --filter label=app=orders |
| -q | Just the IDs, one per line | docker ps -aq --filter status=exited |
| inspect -f | One value from the full JSON | docker inspect -f '{{.State.Health.Status}}' orders-api |
| --quiet on pull | Prints only the image name | docker pull --quiet repo:tag |

```bash
docker ps --filter "label=app=orders" --format '{{.Names}}\t{{.Image}}\t{{.Status}}'
docker inspect -f '{{.State.Health.Status}}' orders-api
```

*List the orders containers in a stable format, then read one health value.*

On one of Advik's servers running Docker Engine 27 the output looks like this; your names will differ:

```plaintext
orders-api	ghcr.io/example-org/orders-api:9c41e7a	Up 3 hours (healthy)
healthy
```

> **Note**
> 
> Every docker command returns a non zero exit code when it fails, so it works with set -e. The one trap is grep on docker output: no match means exit code 1, which can stop a script that did nothing wrong.

---

## 3. Tags That Mean Something

`latest` is just a default tag name. It does not mean newest, and it moves every time someone pushes. A good automation rule is: every image gets an immutable tag tied to the commit it was built from.

| Tag style | Example | Use it for |
|---|---|---|
| Short git SHA | orders-api:9c41e7a | Every build, always |
| Release version | orders-api:2.14.0 | Releases people talk about |
| Environment pointer | orders-api:prod | Optional, moved only by the deploy script |
| latest | orders-api:latest | Local experiments, never deploys |

The Dockerfile matters too. A `HEALTHCHECK` lets scripts ask Docker whether the app is really serving, not just whether the process started.

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --retries=3 CMD ["node", "-e", "fetch('http://localhost:3000/healthz').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"]
CMD ["node", "dist/server.js"]
```

*A two stage Node.js build. The final image runs as the non root node user and reports health on /healthz using the fetch built into Node 22, so no extra tools are needed in the image.*

---

## 4. A Build and Push Script

This is the script that replaced Advik's laptop builds. It refuses to build uncommitted code, always targets the servers' platform and tags with the git SHA.

```bash
#!/usr/bin/env bash
set -euo pipefail

repo="${REPO:?REPO must be set, for example ghcr.io/example-org/orders-api}"
platform="${PLATFORM:-linux/amd64}"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "working tree has uncommitted changes, refusing to build" >&2
  exit 1
fi

sha="$(git rev-parse --short HEAD)"
created="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

docker buildx build \
  --platform "$platform" \
  --label "org.opencontainers.image.revision=$sha" \
  --label "org.opencontainers.image.created=$created" \
  --cache-from "type=registry,ref=$repo:buildcache" \
  --cache-to "type=registry,ref=$repo:buildcache,mode=max" \
  --tag "$repo:$sha" \
  --push \
  .

echo "pushed $repo:$sha"
```

*scripts/build-push.sh: `--platform` fixes the arm64 versus amd64 problem, and the registry cache makes repeat builds much faster.*

- **--platform linux/amd64:** builds for the servers even on an Apple chip laptop, using emulation when needed.
- **--label:** stamps OCI labels so `docker inspect` can show which commit an image came from.
- **--cache-from and --cache-to:** store build layers in the registry, so a fresh CI runner can reuse them.
- **--push:** pushes straight from BuildKit, so there is no separate docker push step.

Here is the end of a CI run, trimmed. Your step numbers and times will differ:

```plaintext
#12 [stage-1 6/6] COPY --from=build /app/dist ./dist
#12 DONE 0.2s
#13 exporting to image
#13 pushing layers 3.4s done
#13 pushing manifest for ghcr.io/example-org/orders-api:9c41e7a 0.8s done
#13 DONE 5.1s
pushed ghcr.io/example-org/orders-api:9c41e7a
```

> **Note**
> 
> Exporting cache to a registry needs a BuildKit builder that supports it. Create one once with `docker buildx create --name ci --driver docker-container --use`, or use the docker/setup-buildx-action step in GitHub Actions.

![The release flow in two rows. First row from left to right: read the git SHA, from a clean tree only. buildx build for linux/amd64 with cache, highlighted in yellow. Push to the registry with tag 9c41e7a. That leads to the second row: pull on each server, the exact same tag. Wait for healthy, using the HEALTHCHECK status, highlighted in yellow. Then live, or roll back, shown in black.](../images/scripting-docker-automation/1796034379038-258879220.png)

*One tag travels from the commit to every server.*

---

## 5. Run the Container and Wait Until Healthy

`docker run -d` returns as soon as the container starts, even if the app crashes a second later. A deploy script has to wait for the health check and roll back if it never passes.

```bash
#!/usr/bin/env bash
set -euo pipefail

image="${1:?usage: deploy-container.sh IMAGE}"
name="orders-api"
previous="$(docker inspect -f '{{.Config.Image}}' "$name" 2>/dev/null || true)"

start() {
  docker rm -f "$name" >/dev/null 2>&1 || true
  docker run -d --name "$name" --restart unless-stopped \
    -p 3000:3000 --env-file /etc/orders/env "$1" >/dev/null
}

wait_healthy() {
  local status
  for _ in $(seq 1 30); do
    status="$(docker inspect -f '{{.State.Health.Status}}' "$name")"
    if [[ "$status" == "healthy" ]]; then
      return 0
    fi
    sleep 2
  done
  return 1
}

docker pull --quiet "$image"
start "$image"

if wait_healthy; then
  echo "$name is healthy on $image"
  exit 0
fi

echo "$name did not become healthy, last logs:" >&2
docker logs --tail 20 "$name" >&2
if [[ -n "$previous" ]]; then
  start "$previous"
  echo "rolled back to $previous" >&2
fi
exit 1
```

*deploy-container.sh: remembers the running image, starts the new one, waits up to 60 seconds for healthy and puts the old image back if needed.*

![Deploy decision flow from top to bottom. Save the current image with docker inspect. Start the new container with docker run -d. Health status, polled every 2 seconds, highlighted in yellow. If healthy, keep it and exit 0, shown in black. If not healthy after 60 seconds, print the logs, roll back and exit 1, shown in grey.](../images/scripting-docker-automation/1796034379724-175984377.png)

*The script never leaves a broken container running quietly.*

This replaces the container in place, so there are a few seconds of downtime on each server. Advik runs it on one server at a time behind the load balancer. For true zero downtime you need a proxy that switches traffic, or an orchestrator. On a single host with Compose, `docker compose up -d --wait` gives a similar wait for healthy behaviour.

---

## 6. Cleanup on a Timer

Build servers and CI runners collect old images, stopped containers and build cache. Check first with `docker system df`. This is what Advik saw on the Jenkins server:

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          212       9         168.4GB   161.2GB (95%)
Containers      11        9         412MB     38MB (9%)
Local Volumes   6         4         3.1GB     220MB (7%)
Build Cache     1840      0         21.7GB    21.7GB
```

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "before:"
docker system df

docker container prune -f --filter "until=24h"
docker image prune -af --filter "until=168h"
docker builder prune -af --filter "until=168h"

echo "after:"
docker system df
```

*cleanup-docker.sh: removes stopped containers older than a day, unused images and build cache older than a week. Volumes are left alone.*

```plaintext
30 3 * * * /usr/local/bin/cleanup-docker.sh >> /var/log/docker-cleanup.log 2>&1
```

*The line added with `sudo crontab -e`: run it every night at 3:30 AM and keep a log of what was freed.*

Leave volumes out of automated cleanup. Commands like `docker system prune --volumes` can delete data you meant to keep, such as a database volume that happens to be unused for a moment.

---

## 7. Advik's Releases, Fixed Properly

1. **Move builds to CI** and run `build-push.sh` there, never on a laptop.
2. **Tag with the git SHA** and stop deploying `latest`.
3. **Add a HEALTHCHECK** to the Dockerfile so scripts can ask whether the app is serving.
4. **Deploy one server at a time** with `deploy-container.sh`, stopping if any server fails.
5. **Schedule cleanup** on the build server and every Docker host.
6. **Test the rollback** on staging by deploying an image whose health check fails.

A month later a developer pushed a release with a missing environment variable. On the first server the container never became healthy, the script printed the error from the logs, put back `orders-api:7b2d0f1` and stopped. The other three servers were never touched. Total impact: one server out of the load balancer for about 70 seconds, with no lost orders. The Jenkins disk now sits at around 40%.

> 💡 **What changed**
> 
> Docker itself did not change. Advik turned a list of remembered steps into scripts that pin the platform, pin the tag, wait for proof of health and clean up after themselves.

---

## 8. Common Myths

**✅ Pros**

- Reality: latest is only a default name and points at whatever was pushed last.
- Reality: an image built on an Apple chip laptop is arm64 unless you set the platform.
- Reality: a running container can still be failing; only a health check tells you it serves.
- Reality: careful cleanup with filters is safe and saves real disk money.

**❌ Cons**

- Myth: latest always means the newest stable image.
- Myth: Docker images run anywhere, whatever machine built them.
- Myth: if docker run returned, the deploy worked.
- Myth: pruning is dangerous, so it is better never to clean up.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | No way to know or restore the last good image | Tag with the git SHA and deploy that |
| Building on a laptop for servers | arm64 images crash with exec format error on amd64 | Build in CI with --platform |
| Parsing docker ps table output | Scripts break when columns change | Use --format, --filter and inspect -f |
| No wait after docker run | A crashing container counts as deployed | Poll the health status, then roll back |
| Pruning with --volumes | Database data can be deleted | Prune containers, images and cache only |
| No cleanup at all | Build disks fill up and pipelines stop | Nightly prune with an until filter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why not deploy the latest tag? | Mutable, untraceable, makes rollback guesswork; use SHA tags |
| What is exec format error? | Image built for a different CPU architecture; fix with --platform or multi platform builds |
| How do you know a container is really up? | HEALTHCHECK plus polling .State.Health.Status, not just docker run |
| How do you speed up CI image builds? | Layer order, BuildKit cache exported to a registry, small base images |
| How do you keep build servers from filling up? | docker system df, scheduled prune with until filters, no volume pruning |

#### A weak answer and a strong one

> I write a script that runs docker build, docker push and docker run.

> My build script runs in CI, refuses dirty trees, builds with buildx for linux/amd64, labels the image with the commit and pushes a SHA tag with registry cache. The deploy script pulls that exact tag, waits for the Docker health check and rolls back to the previous image if it fails. Once a laptop built arm64 image crashed our servers with exec format error, and pinning the platform in CI fixed it for good.

The strong answer covers tagging, platforms, health and rollback, then backs it with a real failure.

---

## 11. Try This Today

Everything here runs free on Docker Desktop, or on Docker Engine in WSL or a Linux VM.

- **Write a Dockerfile:** for any small web app with a `HEALTHCHECK` on a health URL.
- **Build with a SHA tag:** `docker build -t demo:$(git rev-parse --short HEAD) .` and check it with `docker images --format '{{.Repository}}:{{.Tag}}'`.
- **Run the deploy script:** adapted to your app, and watch it wait for healthy.
- **Break it on purpose:** by pointing the health check at a wrong path, then confirm the script rolls back and exits 1.
- **Check disk use:** with `docker system df`, then run the cleanup script and compare.

---

## 12. Key Takeaways

- Script the build, tag, push, run, health check and cleanup so no step depends on memory.
- Use --format, --filter and inspect -f instead of parsing human tables.
- Tag every image with the git SHA and never deploy latest.
- Build in CI with an explicit --platform, and use registry cache to keep builds fast.
- After docker run, wait for the health check and roll back if it never passes; prune old images on a timer but leave volumes alone.
- Next up is **Kubernetes Automation**, which takes these same ideas to clusters with kubectl, rollouts and in cluster jobs.
