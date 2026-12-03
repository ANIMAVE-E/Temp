# Build Arguments

*Docker › Docker Build*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-build-arguments

Kiara was a DevOps engineer at a B2B SaaS company in Ahmedabad that sold billing software to mid sized manufacturers. The team ran 11 Node.js services, and over three years the billing API had collected four Dockerfiles: `Dockerfile`, `Dockerfile.node20`, `Dockerfile.staging` and `Dockerfile.prod`. They differed in about six lines, and nobody remembered which differences were deliberate. A Node.js upgrade that should have taken a day took a week, because each file had drifted on its own.

The real wake up call came from a customer. One large manufacturer in Vadodara ran the billing API on premises, so the company shipped it as an image. The customer's security team ran `docker history --no-trunc` on it and emailed back a screenshot showing a GitHub token in plain text. Someone had passed it with `--build-arg NPM_TOKEN` to install private packages. The token had write access to 60 repositories. Kiara spent the night rotating it, and the next week fixing the real cause: the team did not understand what build arguments are for, and what they are not for.

![Map of this topic. At the top is a black header node, Build Arguments. It points to a dashed box with six parts. ARG and --build-arg, with defaults and overrides. Scope rules, global and per stage. ARG versus ENV, build time or run time. Secrets are not args, use secret mounts instead. Compose and CI, args in YAML pipelines. And Kiara's leaked token, where four Dockerfiles become one.](../images/docker-build-arguments/1796023334663-230140079.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Build Arguments Are

> 💡 **In one line**
> 
> A build argument is a variable declared with ARG in a Dockerfile, optionally with a default, whose value you can set at build time with docker build --build-arg NAME=value, so one Dockerfile can build different versions or variants without being copied and edited.

Build arguments exist only while the image is being built. They let you change things like the base image version, an app version label or a download URL without touching the file. When the build finishes, the variable itself is gone. It is not available to the running container, unless you copy its value into an `ENV` or a file on purpose.

That last sentence matters for both halves of Kiara's story. Build args are the right tool for the four drifting Dockerfiles. They are the wrong tool for a token, because although the variable disappears, the value can still be recorded in the image's metadata.

---

## 2. ARG and --build-arg in Practice

```dockerfile
ARG NODE_MAJOR=22
FROM node:${NODE_MAJOR}-bookworm-slim
```

*A build argument with a default value, used in the FROM line.*

```bash
docker build -t billing-api:node22 .
docker build --build-arg NODE_MAJOR=24 -t billing-api:node24 .
export NODE_MAJOR=24
docker build --build-arg NODE_MAJOR -t billing-api:node24 .
```

*No flag uses the default. NAME=value overrides it. NAME alone takes the value from your shell environment.*

- **Default value:** `ARG NAME=value` is used when no `--build-arg` is passed.
- **No default:** `ARG NAME` on its own is an empty string unless the build supplies a value. Nothing fails automatically, so check it yourself if it matters.
- **Syntax:** use `${NAME}` or `$NAME` in later instructions. `${NAME:-fallback}` also works for a fallback value.
- **Several args:** repeat the flag: `--build-arg A=1 --build-arg B=2`.

---

## 3. Scope: Where an ARG Is Visible

Scope is where most build arg bugs come from. An ARG declared before the first `FROM` is a global arg, but it can only be read by `FROM` lines. Inside a stage, you must declare it again, without a value, to use it. Every ARG stops at the end of the stage where it was declared.

![Flow from top to bottom. In yellow, ARG NODE_MAJOR=22 is declared before the first FROM. FROM node with NODE_MAJOR can read it, because FROM lines can see global args. Inside a stage, the value is empty unless declared again. In yellow, ARG NODE_MAJOR redeclares it with no value needed. In black, it is usable until the stage ends, and the next FROM resets it.](../images/docker-build-arguments/1796023335476-386948116.png)

*Global args feed FROM lines. A stage sees them only after it declares them again.*

```dockerfile
ARG NODE_MAJOR=22
FROM node:${NODE_MAJOR}-bookworm-slim
ARG NODE_MAJOR
RUN echo "Building on Node ${NODE_MAJOR}"
```

*Without the third line, the echo prints an empty version.*

> **Note**
> 
> In a multi-stage build, each stage that needs an arg must declare it. Also watch for names the base image already uses: the official node image sets an ENV called NODE_VERSION, and ENV wins over ARG, which is why this lesson uses NODE_MAJOR.

---

## 4. ARG vs ENV, and the Built In Args

|  | ARG | ENV |
|---|---|---|
| Available during build | Yes, after it is declared in the stage | Yes, from the line it is set |
| Available in the running container | No | Yes, every process sees it |
| Set from the command line | docker build --build-arg | docker run -e (at run time) |
| Typical use | Base image versions, labels, download URLs | Runtime settings like PORT or NODE_ENV |
| Same name in both | ENV wins from the line it is set | ENV wins |

To make a build time value visible at run time, copy it on purpose: `ARG APP_VERSION` then `ENV APP_VERSION=${APP_VERSION}`. Docker also has some predefined args you can use without declaring them in the Dockerfile: the proxy variables `HTTP_PROXY`, `HTTPS_PROXY`, `NO_PROXY` and their lowercase forms, which are left out of the image history by default.

BuildKit adds platform args such as `TARGETOS`, `TARGETARCH` and `BUILDPLATFORM`. They exist in the global scope, so you still declare them inside a stage. This Go example cross compiles for whatever platform you ask for with `docker buildx build --platform linux/arm64`.

```dockerfile
FROM --platform=$BUILDPLATFORM golang:1.24 AS build
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -o /out/app .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/app /app
ENTRYPOINT ["/app"]
```

*The compiler runs on the build machine's platform and produces a binary for the target platform.*

---

## 5. Build Args and the Cache

A changed ARG value does not break the cache where it is declared. It causes a cache miss at the first instruction that uses it, and every instruction after that rebuilds. So place args that change on every build, like a Git commit SHA, as late as possible.

| Where GIT_SHA is first used | Effect on every new commit |
|---|---|
| In a RUN near the top, before npm ci | Dependency install reruns every time, adding minutes |
| In a LABEL at the end of the final stage | Only the label step reruns, which takes milliseconds |

Here is Kiara's final Dockerfile. The changing args sit in the final stage and are used only by `ENV` and `LABEL` near the end.

```dockerfile
ARG NODE_MAJOR=22
FROM node:${NODE_MAJOR}-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci
COPY . .
RUN npm run build && npm prune --omit=dev

FROM node:${NODE_MAJOR}-bookworm-slim
ARG APP_VERSION=dev
ARG GIT_SHA=unknown
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
ENV APP_VERSION=${APP_VERSION}
LABEL org.opencontainers.image.version=${APP_VERSION} \
      org.opencontainers.image.revision=${GIT_SHA}
USER 1000
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

*One Dockerfile replaces four. NODE_MAJOR picks the base, APP_VERSION and GIT_SHA only touch the last steps.*

---

## 6. Why Secrets Never Go in Build Args

This is what the original billing API Dockerfile did.

```dockerfile
FROM node:22-bookworm-slim
ARG NPM_TOKEN
WORKDIR /app
COPY . .
RUN echo "//npm.pkg.github.com/:_authToken=${NPM_TOKEN}" > .npmrc && npm ci && rm .npmrc
```

*Do not copy this. Removing .npmrc does not remove the token from the image metadata.*

When a RUN step uses a build arg, Docker records the arg and its value in that step's history entry. Anyone who can pull the image can read it.

```bash
docker history --no-trunc --format '{{.CreatedBy}}' billing-api:3.2.0 | grep NPM_TOKEN
```

```plaintext
RUN |1 NPM_TOKEN=ghp_EXAMPLEonlyEXAMPLEonlyEXAMPLE0000 /bin/sh -c echo "//npm.pkg.github.com/:_authToken=${NPM_TOKEN}" > .npmrc && npm ci && rm .npmrc # buildkit
```

*Representative output; the token shown here is a fake. The real one was this easy to read.*

Current Docker versions run build checks and warn when an ARG or ENV name looks like a secret, and hadolint flags the same pattern. The fix is a secret mount, which hands the file to one RUN step and never writes it into a layer or the history.

![Two columns. Left column, the wrong way, from top to bottom: --build-arg TOKEN, with a value typed or set by CI, goes into an ARG used by RUN, shown in yellow, which is recorded in image history. Then in grey, anyone who pulls the image can see it with docker history. Right column, the right way, from top to bottom: --secret id=npmrc supplies a file from the build host. a secret mount in RUN, in yellow, makes it present for one step only. In black, the image has no token, with nothing in layers or history.](../images/docker-build-arguments/1796023336237-332501894.png)

*Build args end up in metadata. Secret mounts exist only for the step that needs them.*

```bash
docker build --secret id=npmrc,src=$HOME/.npmrc --build-arg APP_VERSION=3.2.1 --build-arg GIT_SHA="$(git rev-parse --short HEAD)" -t billing-api:3.2.1 .
```

*The secret comes from a file on the build machine. The build args carry only harmless values.*

---

## 7. Build Args in Compose and CI

Docker Compose sets build args under `build.args`, and supports build secrets too.

```yaml
services:
  billing-api:
    build:
      context: .
      args:
        NODE_MAJOR: "22"
        APP_VERSION: "3.2.1"
      secrets:
        - npmrc
    image: billing-api:3.2.1
secrets:
  npmrc:
    file: ~/.npmrc
```

*compose.yaml. Quote numbers so YAML keeps them as strings.*

In GitHub Actions, the official `docker/build-push-action` takes `build-args` and `secrets` as separate inputs, which keeps the line between them clear.

```yaml
name: image
on:
  push:
    branches: [main]
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: false
          tags: billing-api:${{ github.sha }}
          build-args: |
            NODE_MAJOR=22
            APP_VERSION=3.2.1
            GIT_SHA=${{ github.sha }}
          secrets: |
            npmrc=//npm.pkg.github.com/:_authToken=${{ secrets.NPM_TOKEN }}
```

*.github/workflows/image.yml. The token comes from repository secrets and reaches only the secret mount.*

After a build, check what the args produced. On Kiara's laptop the label check looked like this; your values will differ.

```bash
docker image inspect --format '{{json .Config.Labels}}' billing-api:3.2.1
```

```plaintext
{"org.opencontainers.image.revision":"a3f9c2e","org.opencontainers.image.version":"3.2.1"}
```

---

## 8. Kiara's Cleanup

1. **Contain the leak:** revoke the GitHub token and create a new fine grained one with read access to packages only.
2. **Find every use:** search all 11 repos for `ARG` lines with TOKEN, KEY, PASSWORD or SECRET in the name.
3. **Move secrets to mounts:** replace each with `RUN --mount=type=secret` and `--secret` in CI.
4. **Merge the Dockerfiles:** one file per service, with `NODE_MAJOR`, `APP_VERSION` and `GIT_SHA` as args.
5. **Verify:** run `docker history --no-trunc` on the new image and confirm no token appears.
6. **Rebuild old tags:** rebuild and reship the customer image so the leaked version is no longer in use.

The next Node.js upgrade was one pull request changing a single default, `NODE_MAJOR=22` to the new version, across all services. The customer's security team re-ran their scan and closed the finding.

> 💡 **What changed**
> 
> Build args stayed, but only for values that are safe to publish: versions, labels and URLs. Anything that would hurt if a stranger read it moved to a secret mount.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: ARG values used by RUN steps are recorded in image history and can be read later.
- Reality: a global ARG is visible only to FROM lines until a stage declares it again.
- Reality: ARG values are gone at run time; use ENV for settings the app reads.
- Reality: a changed ARG breaks the cache at its first use, not at the ARG line.

**❌ Cons**

- Myth: build args are safe for tokens because they are not in the final container.
- Myth: an ARG at the top of the file is visible everywhere in it.
- Myth: a build arg sets an environment variable inside the running container.
- Myth: declaring any ARG near the top makes the whole build slow.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing tokens with --build-arg | The value is readable with docker history | Use RUN --mount=type=secret and --secret |
| Not redeclaring a global ARG inside the stage | The variable is empty and nothing warns you | Add ARG NAME after the FROM that needs it |
| Using GIT_SHA early in the file | Dependencies reinstall on every commit | Use it only in the last LABEL or ENV |
| Copying a Dockerfile per variant | Files drift apart and upgrades take days | One Dockerfile with args for the differences |
| Expecting ARG at run time | process.env shows nothing | Copy it into ENV or pass -e at docker run |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between ARG and ENV? | ARG is build time only; ENV persists into the container; ENV wins on the same name |
| Why is my ARG empty inside a stage? | Global ARGs serve FROM lines only; redeclare inside the stage |
| How do you pass a private registry token to a build? | Secret mounts with --secret, never --build-arg, and why history leaks it |
| How do build args affect caching? | Cache miss at first use of a changed value, so put changing args late |
| How do you cross compile with Docker? | BuildKit platform args like TARGETARCH with FROM --platform=$BUILDPLATFORM |

#### A weak answer and a strong one

> ARG is used to pass variables to the Dockerfile. You can pass passwords and tokens with --build-arg.

> ARG declares a build time variable with an optional default, and --build-arg overrides it. A global ARG only feeds FROM lines, so I redeclare it inside each stage. I keep values that change every build, like the commit SHA, at the end so the cache survives. I never pass secrets as args, because RUN steps record them in image history; I use RUN --mount=type=secret instead. I once found a GitHub token in a customer image this way and replaced it with a secret mount.

The weak answer contains a real security mistake that interviewers listen for. The strong one covers scope, cache and secrets, with a real story.

---

## 11. Try This Today

About 15 minutes on Docker Desktop, or free on Play with Docker.

- **Scope test:** build the short scope example from section 3 with and without the second `ARG NODE_MAJOR` line, using `--progress=plain`, and compare the echo output.
- **Override:** build again with `--build-arg NODE_MAJOR=20` and check the base with `docker image inspect`.
- **See a leak:** build the bad example in section 6 with a fake value like `--build-arg NPM_TOKEN=fake123`, then find it with `docker history --no-trunc`.
- **Fix it:** switch to a secret mount and confirm the fake value no longer appears anywhere.

---

## 12. Key Takeaways

- ARG declares a build time variable, and --build-arg sets its value for one build.
- A global ARG feeds FROM lines only; redeclare it inside each stage that needs it.
- ARG is gone at run time; copy it into ENV when the app needs the value.
- A changed ARG breaks the cache at its first use, so keep changing values near the end.
- Never put secrets in build args; use RUN --mount=type=secret with --secret.
- Next up is **Image Optimization**, which brings together base images, layers, caching and multi-stage builds to make images smaller, faster and safer.
