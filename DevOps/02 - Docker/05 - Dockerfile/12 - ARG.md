# ARG

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-arg

Nakul worked on the platform team of a payments startup in Hyderabad. The company kept its shared code, such as a UPI client and a logging library, as private npm packages, and 14 services needed them during `npm ci`. Nakul's solution, written in a hurry two years earlier, was simple: pass the npm token into the build with `--build-arg NPM_TOKEN=...`. ARG values do not end up in the image, Nakul reasoned, so this felt safe.

Then a routine security scan of the company's container registry flagged a live npm token in the history of 212 images. The registry was readable by about 60 developers and two outside vendor teams, and the token could also publish packages. Rotating it, rebuilding every service and checking that nothing malicious had been published took a full working day for three engineers. ARG had done exactly what the documentation says. Nakul had simply never read that part. This lesson is that part.

![Map of this topic. At the top is a black header node, ARG. It points to six parts. What it is, build time variables. Scope rules, before and after FROM. Passing values, CLI, Compose and CI. ARG and ENV, cache and promotion. ARG at work, Nakul's leaked token. And interview questions, what they really ask.](../images/docker-arg/1796022941386-920444555.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ARG Actually Does

> 💡 **In one line**
> 
> ARG declares a variable that exists only while the image is being built, with an optional default that you can override with docker build --build-arg, and it is not saved as an environment variable in the finished image.

The syntax is `ARG NAME` or `ARG NAME=default`. Later instructions in the same stage read it with `$NAME` or `${NAME}`, just like ENV. The difference is lifetime: ENV is stored in the image and reaches every container, while ARG disappears once the build finishes.

```dockerfile
ARG NODE_VERSION=22
FROM node:${NODE_VERSION}-slim
ARG APP_VERSION=dev
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
LABEL org.opencontainers.image.version=$APP_VERSION
CMD ["node", "server.js"]
```

*NODE_VERSION picks the base image. APP_VERSION is stamped into a label, which is a common, safe use of a build argument.*

```bash
docker build --build-arg NODE_VERSION=20 --build-arg APP_VERSION=3.2.0 -t payments-api:3.2.0 .
docker inspect --format '{{index .Config.Labels "org.opencontainers.image.version"}}' payments-api:3.2.0
docker run --rm payments-api:3.2.0 printenv APP_VERSION; echo "exit code $?"
```

*The label keeps the value. The running container has no APP_VERSION variable, so printenv finds nothing.*

After a successful build on a laptop, the last two commands print this:

```plaintext
3.2.0
exit code 1
```

---

## 2. Scope Rules: Before and After FROM

ARG scope is the rule that trips up almost everyone once. An ARG declared *before* the first FROM is in global scope, and it can only be used in FROM lines. Each FROM starts a new stage, and inside a stage the global ARG is out of scope until you declare it again without a value.

```dockerfile
ARG NODE_VERSION=22
FROM node:${NODE_VERSION}-slim
RUN echo "Node major version: ${NODE_VERSION}"
```

*The FROM line works. The RUN line sees an empty value.*

```plaintext
#5 [2/2] RUN echo "Node major version: ${NODE_VERSION}"
#5 0.187 Node major version: 
#5 DONE 0.2s
```

Add one line after FROM and the value comes back, including any value passed with `--build-arg`:

```dockerfile
ARG NODE_VERSION=22
FROM node:${NODE_VERSION}-slim
ARG NODE_VERSION
RUN echo "Node major version: ${NODE_VERSION}"
```

```plaintext
#5 [2/2] RUN echo "Node major version: ${NODE_VERSION}"
#5 0.192 Node major version: 22
#5 DONE 0.2s
```

![Flow from top to bottom. ARG before FROM, in global scope. Then used in the FROM line, where it picks the base image. Then a new stage starts and the value is out of scope, shown in grey. Then ARG NAME again brings the value back, shown in yellow. At the bottom, in black, the stage ends and there is no ARG in the image environment.](../images/docker-arg/1796022942365-229495938.png)

*A global ARG feeds FROM. Inside a stage you must declare it again to use it.*

The same rule applies per stage in a multi stage build. An ARG declared in the builder stage is not visible in the final stage. Declare it in every stage that needs it.

---

## 3. Passing Values: CLI, Compose and CI

On the command line, use one `--build-arg NAME=value` per variable. If you write `--build-arg NAME` with no value, Docker takes the value from your shell environment.

In Docker Compose, the same values go under `build.args`. In GitHub Actions, the official `docker/build-push-action` takes a `build-args` list and, separately, a `secrets` list. Keep them separate.

```yaml
name: build
on:
  push:
    branches: [main]
jobs:
  image:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: false
          tags: payments-api:${{ github.sha }}
          build-args: |
            NODE_VERSION=22
            APP_VERSION=${{ github.sha }}
          secrets: |
            npmrc=${{ secrets.NPMRC }}
```

*Non secret build values go in build-args. The npm credentials go in secrets, which the Dockerfile reads with a secret mount, covered in section 6.*

---

## 4. Predefined and Automatic ARGs

Some ARGs exist without you declaring them. Proxy variables can be passed with `--build-arg` without an ARG line, and they are left out of `docker history`. Platform variables are set automatically by BuildKit, but you must declare them with `ARG` inside a stage before you use them there.

| ARG | Where it comes from | Typical use |
|---|---|---|
| HTTP_PROXY, HTTPS_PROXY, NO_PROXY (and lowercase forms) | Predefined, pass with --build-arg | Builds behind a corporate proxy |
| FTP_PROXY, ALL_PROXY (and lowercase forms) | Predefined, pass with --build-arg | Rare proxy setups |
| TARGETPLATFORM, TARGETOS, TARGETARCH | Set by BuildKit for each target platform | Download the right binary for amd64 or arm64 |
| BUILDPLATFORM, BUILDOS, BUILDARCH | Set by BuildKit for the machine doing the build | Cross compiling, for example Go builds |
| Your own, such as APP_VERSION | Declared with ARG, value from --build-arg or the default | Versions, feature flags, base image tags |

```dockerfile
FROM alpine:3.20
ARG TARGETARCH
RUN echo "Building for ${TARGETARCH}"
```

*Build with `docker buildx build --platform linux/amd64,linux/arm64 .` to see one value per platform.*

On a recent Docker Desktop, the trimmed build output shows both platforms:

```plaintext
#7 [linux/amd64 2/2] RUN echo "Building for ${TARGETARCH}"
#7 0.104 Building for amd64
#8 [linux/arm64 2/2] RUN echo "Building for ${TARGETARCH}"
#8 0.391 Building for arm64
```

---

## 5. ARG With ENV and the Build Cache

When a build value should also reach the running app, promote it to ENV. This is the standard pattern for stamping a version that the app can report on its health endpoint.

```dockerfile
FROM python:3.12-slim
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
WORKDIR /opt/payments
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "main.py"]
```

*--build-arg APP_VERSION=3.2.0 now sets a value the app can read at runtime.*

- **ENV wins:** if an ENV and an ARG have the same name, the ENV value overrides the ARG for every instruction after the ENV line.
- **Cache misses happen at first use:** changing a build arg value does not break the cache at the ARG line. It breaks at the first instruction that uses it.
- **RUN uses ARGs implicitly:** every RUN after an ARG sees it as an environment variable, so a changed value can miss the cache on every RUN that follows. Declare fast changing ARGs like APP_VERSION as late as possible.

---

## 6. Why ARG Is Not for Secrets

ARG values are not saved as environment variables, but they are not hidden either. When a RUN instruction runs with build args in scope, those values are recorded in the image history. They can also appear in provenance attestations created in max mode. This is the command the security scanner effectively ran on Nakul's images:

```bash
docker history --no-trunc --format '{{.CreatedBy}}' payments-api:3.1.4 | grep NPM_TOKEN
```

```plaintext
RUN |1 NPM_TOKEN=npm_k2P9xQ7vL3mT8rW1sZ4yB6nC0dF5gH2jK9aE /bin/sh -c npm ci --omit=dev # buildkit
```

Recent Docker versions also warn at build time with `SecretsUsedInArgOrEnv` when an ARG name looks like a secret. The right tool is a **secret mount**: the secret is mounted as a file for one RUN instruction and is never written into a layer, the history or the image config.

```dockerfile
FROM node:22-slim
WORKDIR /usr/src/app
COPY package*.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci --omit=dev
COPY . .
USER node
CMD ["node", "server.js"]
```

*npm reads /root/.npmrc only while npm ci runs. After that instruction the file is gone.*

```bash
docker build --secret id=npmrc,src=$HOME/.npmrc -t payments-api:3.2.0 .
```

*The id in --secret must match the id in the Dockerfile mount.*

> **Note**
> 
> Add .npmrc to your .dockerignore. Otherwise COPY . . can still copy a token file from your laptop straight into the image, and the secret mount will not save you.

![Decision diagram. A black header node asks: who needs this value? It branches three ways. Only the build, so use ARG. The running app, so use ENV. A token or password, so use a secret mount, highlighted in yellow.](../images/docker-arg/1796022943068-680714428.png)

*Pick the tool by asking who needs the value and how sensitive it is.*

---

## 7. Nakul's Fix, Done Properly

Nakul worked through the cleanup in order, starting with the part that mattered most.

1. **Revoke and rotate:** revoke the leaked npm token at once and issue a new read only token for builds.
2. **Remove the ARG:** delete `ARG NPM_TOKEN` from all 14 Dockerfiles.
3. **Switch to a secret mount:** use `RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci` and pass the file in CI through the build action's `secrets` input.
4. **Block the copy path:** add `.npmrc` to every `.dockerignore`.
5. **Rebuild and purge:** rebuild all services and delete the old tags that held the token from the registry.
6. **Verify:** run `docker history --no-trunc` on a new image and confirm no token appears.

The rebuilt images held no trace of the token, and the next registry scan came back clean. The build stayed just as fast, because the secret mount does not affect layer caching.

> 💡 **What changed**
> 
> Nakul stopped asking whether a value ends up in the image environment and started asking whether it ends up anywhere in the image at all. ARG answers the first question with no. Only a secret mount answers the second with no.

---

## 8. Common Myths

**✅ Pros**

- Reality: build arg values used by RUN steps are recorded in docker history.
- Reality: a global ARG is only usable in FROM lines until you declare it again inside the stage.
- Reality: a changed build arg breaks the cache at its first use, not at the ARG line.
- Reality: an ENV with the same name overrides the ARG after the ENV line.

**❌ Cons**

- Myth: ARG values vanish after the build, so tokens are safe there.
- Myth: an ARG at the top of the Dockerfile is visible everywhere.
- Myth: changing a build arg rebuilds everything from the ARG line down.
- Myth: ARG and ENV with the same name merge into one value.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing tokens with --build-arg | The token shows up in docker history | Use RUN --mount=type=secret |
| Using a global ARG inside a stage | The value is empty and nothing fails loudly | Declare ARG NAME again after FROM |
| Expecting ARG at runtime | The app reads an empty variable | Promote it with ENV NAME=${NAME} |
| ARG APP_VERSION near the top | Every RUN after it misses the cache on each release | Declare fast changing ARGs as late as possible |
| ARG with no default | A plain docker build uses an empty value | Give a safe default or fail in a RUN check |

---

## 10. Interview Questions on This Topic

ARG questions are a favourite way to test whether a candidate understands the difference between build time and runtime.

| Question | What a strong answer includes |
|---|---|
| ARG vs ENV? | ARG exists only during the build; ENV is saved in the image and reaches containers |
| Why is my ARG empty inside the stage? | It was declared before FROM; declare it again after FROM |
| How do you pass build arguments in CI? | --build-arg, Compose build.args, build-args input in docker/build-push-action |
| Can you pass a token with ARG? | No; it appears in docker history and provenance; use a secret mount |
| What is TARGETARCH? | An automatic BuildKit ARG for the target platform, declared in the stage before use |

#### A weak answer and a strong one

> ARG is like ENV but only for the build, so it is good for passing passwords that the build needs.

> ARG declares a build time variable with an optional default that docker build --build-arg can override. It is not saved in the image environment, but its values used by RUN steps are recorded in docker history, so it is never for secrets; for those I use RUN --mount=type=secret. A global ARG before FROM only feeds FROM lines, so I redeclare it inside each stage. I once cleaned up a leaked npm token that had been passed as a build arg into more than 200 images.

The weak answer gets the purpose right and then recommends the exact mistake that leaks credentials. The strong answer covers scope, the history leak, the correct alternative and a real story.

---

## 11. Try This Today

This takes about 20 minutes with Docker Desktop, Docker Engine on Linux or a free Play with Docker session.

- **Scope test:** build the two Dockerfiles from section 2 with `--progress=plain --no-cache` and see the empty value, then the fixed one.
- **Override:** build with `--build-arg NODE_VERSION=20` and check the base image with `docker run --rm IMAGE node --version`.
- **See the leak:** add `ARG DEMO_TOKEN` and a RUN line, build with `--build-arg DEMO_TOKEN=abc123`, then find it with `docker history --no-trunc`.
- **Do it safely:** create a file `token.txt`, build with `--secret id=demo,src=token.txt` and `RUN --mount=type=secret,id=demo cat /run/secrets/demo`, then confirm history shows no value.
- **Platforms:** run the TARGETARCH example with `docker buildx build --platform linux/amd64,linux/arm64 .`.

---

## 12. Key Takeaways

- ARG declares a build time variable with an optional default that --build-arg can override.
- A global ARG before FROM only works in FROM lines; declare it again inside each stage that needs it.
- ARG is not saved in the image environment; promote it with ENV when the app needs it at runtime.
- Build arg values used by RUN appear in docker history, so never pass secrets that way; use RUN --mount=type=secret.
- A changed build arg breaks the cache at its first use, so declare fast changing ARGs late.
- Next up is **EXPOSE**, which documents the ports a container listens on and how that differs from publishing them.
