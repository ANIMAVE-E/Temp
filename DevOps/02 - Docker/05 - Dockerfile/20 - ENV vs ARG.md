# ENV vs ARG

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-env-vs-arg

Vihaan was a DevOps engineer at an insurtech company in Gurugram. The company sold a policy management API to a private bank, and the bank ran it on its own servers, so every release was shipped as a Docker image. In March the bank's security team scanned the latest image and sent a short, scary email: the image contained a GitHub personal access token in plain text.

Vihaan checked the history. The token had been in 38 image tags over 4 months, and it had write access to 60 private repositories. The cause was two lines someone had added to pull a private npm package: `ARG NPM_TOKEN` and `ENV NPM_TOKEN=${NPM_TOKEN}`. Rotating the token, checking audit logs and rebuilding every tag took two full days and a long call with the bank. Vihaan realised the team used ENV and ARG every day without knowing what each one actually keeps.

![Map of this topic. A black header node reads ENV vs ARG and points to six parts. Two lifetimes, build only versus forever. ARG in builds, --build-arg values. ENV at run time, defaults and -e overrides. Scope rules, FROM, stages and cache. Secrets done right, neither ARG nor ENV. Interview questions, what they really ask.](../images/docker-env-vs-arg/1796022952053-394518738.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Kinds of Variables, Two Lifetimes

> 💡 **In one line**
> 
> ARG is a variable that exists only while the image is being built and can be set with --build-arg, while ENV is an environment variable saved into the image that every later build step and every container started from it can see.

Both instructions create variables, and both can be used in later Dockerfile lines as `$NAME` or `${NAME}`. The difference is how long they live.

![Lifetimes of ARG and ENV. A yellow ARG node, set with --build-arg, and a yellow ENV node, set in the Dockerfile, both point to a white node: build steps, where RUN sees ARG and ENV. That leads to a white finished image node where ENV is saved and ARG is dropped. The last node is black: running container, only ENV, and -e can override it.](../images/docker-env-vs-arg/1796022952749-878120655.png)

*ARG ends when the build ends. ENV travels with the image into every container.*

|  | ARG | ENV |
|---|---|---|
| Available during build | Yes, after it is declared | Yes, after it is set |
| Inside a running container | No | Yes |
| Set from outside with | docker build --build-arg | docker run -e or --env-file |
| Default value | ARG NAME=default | ENV NAME=value |
| Visible in docker history | Yes, on RUN lines that use it | Yes, and in docker inspect |
| Typical use | Versions, build flags, target platform | App config like NODE_ENV and PORT |

---

## 2. ARG: Values for the Build Only

An ARG lets one Dockerfile produce different images without editing it. You declare it, optionally with a default, and pass a value when building.

```dockerfile
FROM python:3.13-slim
ARG PIP_INDEX_URL=https://pypi.org/simple
ARG REQUIREMENTS=requirements.txt
WORKDIR /app
COPY requirements*.txt ./
RUN pip install --no-cache-dir --index-url "$PIP_INDEX_URL" -r "$REQUIREMENTS"
COPY . .
CMD ["python3", "main.py"]
```

*Two build arguments with defaults. A CI job can point pip at an internal mirror or a different requirements file.*

```bash
docker build -t claims-worker:1.4 .
docker build --build-arg REQUIREMENTS=requirements-dev.txt -t claims-worker:1.4-dev .
docker run --rm claims-worker:1.4 printenv REQUIREMENTS; echo "exit code: $?"
```

*The last line proves the ARG is gone at run time.*

```plaintext
exit code: 1
```

`printenv` found nothing and exited with 1. The value shaped the build, then disappeared. If you pass a `--build-arg` that the Dockerfile never declares, the build does not use it, so a typo in the name can go unnoticed. Check the spelling in both places.

---

## 3. ENV: Values That Live in the Image

ENV sets an environment variable for every following instruction and saves it into the image config. Containers start with it already set.

```dockerfile
FROM node:24-alpine
ENV NODE_ENV=production \
    PORT=3000
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY . .
USER node
EXPOSE ${PORT}
CMD ["node", "server.js"]
```

*Always use the KEY=value form. The old ENV KEY value form is deprecated.*

```bash
docker image inspect --format '{{json .Config.Env}}' policy-api:1.9
docker run --rm -e NODE_ENV=staging policy-api:1.9 printenv NODE_ENV
```

On a node:24-alpine based image the output looks like this; the Node version number will differ:

```plaintext
["PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","NODE_VERSION=24.11.1","YARN_VERSION=1.22.22","NODE_ENV=production","PORT=3000"]
staging
```

Notice two things. ENV from the base image (`NODE_VERSION`, `YARN_VERSION`) is inherited. And `-e` at run time wins over the value baked into the image, which is how one image runs in staging and production with different settings. In Compose that is the `environment:` key, and in Kubernetes it is `env` or `envFrom` on the container.

---

## 4. Scope Rules That Trip People Up

#### ARG before FROM

An ARG declared before the first FROM can be used in FROM lines, but it is not visible inside the stage unless you declare it again without a value.

```dockerfile
ARG NODE_MAJOR=24
FROM node:${NODE_MAJOR}-alpine
ARG NODE_MAJOR
RUN echo "Building on Node ${NODE_MAJOR}"
```

*Without the second ARG line, the echo prints an empty value.*

#### Each stage starts fresh

In a multi stage build, an ARG declared in one stage does not exist in the next. ENV is inherited only by stages built `FROM` that earlier stage. Redeclare what you need.

#### ENV beats ARG with the same name

```dockerfile
FROM alpine:3.22
ARG LOG_LEVEL=debug
ENV LOG_LEVEL=info
RUN echo "$LOG_LEVEL"
```

Even with `--build-arg LOG_LEVEL=warn`, the RUN prints `info`. An ENV always overrides an ARG of the same name.

#### ARG values affect the cache

Changing a build argument causes a cache miss at the first instruction that uses it, not where it is declared. Declare an ARG like `GIT_SHA` as late as possible, so changing it on every commit does not rebuild your dependency layers.

---

## 5. Using Both Together

A common pattern is to accept a value at build time and keep it at run time, for example the release version so the app can show it on `/health`.

```dockerfile
FROM node:24-alpine
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
LABEL org.opencontainers.image.version=${APP_VERSION}
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY . .
USER node
CMD ["node", "server.js"]
```

*The ARG brings the value in, the ENV keeps it for the container, and the LABEL records it as image metadata.*

```bash
docker build --build-arg APP_VERSION=1.9.0 -t policy-api:1.9.0 .
```

This pattern is fine for a version number. It is exactly what went wrong with Vihaan's token, because it copies the value into every container and into the image config forever.

---

## 6. Secrets: Neither ARG nor ENV

Build arguments show up in `docker history` on every RUN line that uses them, and ENV values show up in `docker inspect`. Anyone who can pull the image can read both. Here is what the bank's team found on an old tag (token shortened here):

```bash
docker history --no-trunc policy-api:1.7 | grep -o 'NPM_TOKEN=ghp_....' | head -1
docker image inspect --format '{{json .Config.Env}}' policy-api:1.7 | grep -o 'NPM_TOKEN=ghp_....'
```

```plaintext
NPM_TOKEN=ghp_8fK2
NPM_TOKEN=ghp_8fK2
```

Docker's build checks warn about this with `SecretsUsedInArgOrEnv` when an ARG or ENV name looks like a token or password. The fix is a **secret mount**: BuildKit puts the secret in a file for one RUN step only and never writes it into a layer.

![Secret mount flow from top to bottom. A white node: secret on the CI runner, a file or env variable. A yellow node: docker build --secret with id npmrc. A yellow node: secret mount in RUN, the file exists for one step. A white node: layer committed, secret file left out. A black node: image and history, no token anywhere.](../images/docker-env-vs-arg/1796022953493-875894116.png)

*The secret is mounted, used and gone before the layer is saved.*

```dockerfile
FROM node:24-alpine
ARG APP_VERSION=dev
ENV NODE_ENV=production \
    APP_VERSION=${APP_VERSION}
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci --omit=dev
COPY . .
USER node
EXPOSE 3000
CMD ["node", "server.js"]
```

*npm reads the token from /root/.npmrc only during this RUN step.*

```bash
docker build --secret id=npmrc,src="$HOME/.npmrc" --build-arg APP_VERSION=1.9.0 -t policy-api:1.9.0 .
```

The same build in Docker Compose, which keeps build values, run time values and secrets clearly apart:

```yaml
services:
  policy-api:
    build:
      context: .
      args:
        APP_VERSION: "1.9.0"
      secrets:
        - npmrc
    environment:
      NODE_ENV: production
      DB_HOST: db
    ports:
      - "3000:3000"
secrets:
  npmrc:
    file: ~/.npmrc
```

> **Note**
> 
> Run time secrets such as database passwords should not be ENV lines in the Dockerfile either. Inject them when the container starts, from Kubernetes Secrets, AWS Secrets Manager or your platform's secret store.

---

## 7. Vihaan's Leak, Fixed Properly

1. **Contain:** revoke the leaked token in GitHub and create a fine grained token with read only access to the one package registry it needs.
2. **Remove the leak:** delete `ARG NPM_TOKEN` and `ENV NPM_TOKEN`, and stop copying `.npmrc` into the build context.
3. **Mount instead:** use `RUN --mount=type=secret,id=npmrc` and pass the file from the CI secret store with `--secret`.
4. **Rebuild and verify:** grep `docker history --no-trunc` and `docker image inspect` for the token prefix and find nothing.
5. **Guard it:** fail CI when the build prints a `SecretsUsedInArgOrEnv` warning, and scan images with Trivy before shipping.

The next release went to the bank on time. Their scanner reported zero secrets, and the new token could only read one registry, so even a future mistake would do far less damage.

> 💡 **What changed**
> 
> Vihaan stopped treating ARG and ENV as safe places. ARG is for values that shape the build, ENV is for settings the app needs at run time, and a secret is neither: it is mounted for one step and never stored.

---

## 8. Common Myths

**✅ Pros**

- Reality: ARG values used in RUN are visible in docker history.
- Reality: ARG is gone at run time; only ENV reaches the container.
- Reality: docker run -e overrides any ENV baked into the image.
- Reality: an ARG before FROM must be redeclared inside the stage to be used there.

**❌ Cons**

- Myth: ARG is safe for tokens because it is not kept in the image.
- Myth: a build argument becomes an environment variable automatically.
- Myth: ENV values are fixed forever once the image is built.
- Myth: an ARG declared at the top works everywhere in the file.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing tokens with ARG or ENV | Anyone with the image can read them | Use RUN --mount=type=secret |
| Expecting an ARG inside the container | The app reads an empty value | Copy it into ENV if it is needed at run time |
| Using a top level ARG inside a stage | The value is empty in RUN | Redeclare ARG NAME inside the stage |
| Declaring ARG GIT_SHA at the top | Every commit rebuilds dependency layers | Declare it just before the step that uses it |
| Baking environment specific URLs into ENV | One image per environment | Set them at run time with -e or env |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between ARG and ENV? | Build only versus saved in the image and visible to containers |
| How do you pass a token to a build safely? | BuildKit secret mounts with --secret, never ARG or ENV |
| Why is my ARG empty after FROM? | An ARG before FROM must be redeclared inside the stage |
| How do you change an ENV value at run time? | docker run -e, --env-file, Compose environment, Kubernetes env |
| Which wins if ARG and ENV share a name? | ENV always overrides the ARG |

#### A weak answer and a strong one

> ARG is for build and ENV is for run, so I put secrets in ARG because it does not stay in the image.

> ARG exists only during the build and is set with --build-arg; ENV is saved in the image and every container gets it, though docker run -e can override it. Neither is safe for secrets, because ARG values appear in docker history and ENV in docker inspect. For a private npm token I use a BuildKit secret mount, and I once cleaned up a token that had leaked through ENV into 38 image tags.

The weak answer contains a dangerous belief. The strong one corrects it and backs it with real experience.

---

## 11. Try This Today

About 15 minutes on Docker Desktop or any free tier Linux VM with Docker:

- **Build:** write a Dockerfile `FROM alpine:3.22` with `ARG COLOUR=blue`, `ENV SIZE=large` and `RUN echo "$COLOUR $SIZE" > /info.txt`, then build with `--build-arg COLOUR=green`.
- **Compare:** run `docker run --rm yourimage sh -c 'cat /info.txt; env | grep -E "COLOUR|SIZE"'`. COLOUR is in the file but not in the environment.
- **Override:** add `-e SIZE=small` and run again.
- **Spot the leak:** run `docker history --no-trunc yourimage` and find `COLOUR=green` on the RUN line.

---

## 12. Key Takeaways

- ARG lives only during the build; ENV is saved in the image and reaches every container.
- Set ARG with --build-arg and override ENV with docker run -e, Compose environment or Kubernetes env.
- An ARG before FROM must be redeclared inside the stage, and ENV beats an ARG of the same name.
- Neither ARG nor ENV is safe for secrets; use RUN --mount=type=secret.
- Declare frequently changing ARGs late so they do not break the cache.
- Next up is **Dockerfile Best Practices**, which brings layers, caching, users and secrets together into images that are small, fast and safe.
