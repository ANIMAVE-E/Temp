# docker build

*Docker › Docker Build*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-build

Aarav was a backend engineer at an insurtech company in Pune, and the claims API served about 60,000 policy holders. Releases went out every Thursday from a shell script on a build VM. The script had one important line, `docker build -t claims-api:latest .`, followed by a push to Amazon ECR. It worked for months, so nobody looked at it closely.

Then two things went wrong in the same month. A teammate tidied the script and dropped the `-f Dockerfile.prod` flag, so the release was built from the development Dockerfile: a 1.1 GB image with nodemon and every dev dependency. Error rates jumped, and rolling back took 50 minutes because the only tag was `latest` and the previous image had been overwritten. Two weeks later a partner bank's security review ran `docker history` on the image and found the company's private npm token in plain text. The token had to be rotated across 14 repositories, and the review was held up for two days. Both problems came down to how one command was used.

![Map of this topic. A black header node reads docker build and points to a dashed box with six parts in two rows. Top row: what it does, context in and image out, in yellow. Tags and -f, name it and pick the file. Args and secrets, never bake in tokens. Bottom row: flags you use, pull, target and platform, in yellow. Aarav's releases, wrong file and leaked token. Interview questions, what they really ask, in grey.](../images/docker-docker-build/1796028266056-398245242.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker build Actually Does

> 💡 **In one line**
> 
> `docker build` sends a build context and a Dockerfile to the builder, runs the instructions, and produces an image with the names, labels and output you ask for through its flags.

The earlier lesson on the build process covered what happens inside BuildKit. This lesson is about the command itself: the flags a working engineer types every day and the ones that prevent incidents. On current Docker versions, `docker build` is an alias for `docker buildx build`, and BuildKit is the default builder on Docker Desktop and on Docker Engine since version 23.

![Two rows read left to right. Top row: docker build, the CLI reads your flags. Then context and Dockerfile are sent to BuildKit. Then, in yellow, BuildKit runs the steps using the cache, build args and secrets. An arrow drops to the bottom row: image created, layers plus config. Then, in yellow, tags attached, claims-api:4f2a9c1. Then a black node, output to the local image store or a registry.](../images/docker-docker-build/1796028266875-814544446.png)

*Flags shape every stage: what goes in, how steps run, and what comes out.*

---

## 2. The Shape of the Command

```plaintext
docker build [OPTIONS] PATH | URL | -
```

*The general form. The last argument is the build context.*

The context is the only required argument. It can be a local folder such as `.`, a Git URL, or `-` to read from standard input. A typical release build looks like this.

```bash
docker build -f Dockerfile.prod -t claims-api:4f2a9c1 .
```

*-f picks the Dockerfile, -t names the image and the final dot is the context.*

When the terminal is interactive, BuildKit shows a live summary. This is from Aarav's build VM, an Ubuntu 24.04 server; your times and sizes will differ.

```plaintext
[+] Building 47.9s (10/10) FINISHED                                  docker:default
 => [internal] load build definition from Dockerfile.prod                   0.0s
 => => transferring dockerfile: 312B                                        0.0s
 => [internal] load metadata for docker.io/library/node:22-bookworm-slim   1.3s
 => [internal] load .dockerignore                                           0.0s
 => => transferring context: 96B                                            0.0s
 => [1/5] FROM docker.io/library/node:22-bookworm-slim@sha256:3f1c...       4.2s
 => [internal] load build context                                           0.2s
 => => transferring context: 1.84MB                                         0.2s
 => [2/5] WORKDIR /app                                                      0.1s
 => [3/5] COPY package.json package-lock.json ./                            0.0s
 => [4/5] RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci     38.6s
 => [5/5] COPY . .                                                          0.1s
 => exporting to image                                                      2.4s
 => => exporting layers                                                     2.3s
 => => writing image sha256:7d0e5b1c9a42f3e8d6b7c1a05e9f4d2c8b3a6e1f0d9c7b5a4e3f2d1c0b9a8e7d   0.0s
 => => naming to docker.io/library/claims-api:4f2a9c1                       0.0s
```

Only `FROM`, `WORKDIR`, `COPY` and `RUN` appear as numbered steps. `ENV`, `USER`, `EXPOSE` and `CMD` only change the image config, so they do not show up as separate steps. If a step fails, the build stops there and the command exits with a non zero code, which is what makes a CI job fail.

---

## 3. Naming the Image and Choosing the Dockerfile

#### Tags with -t

`-t` (long form `--tag`) can be repeated, so one build can carry several names. A unique tag per build, usually the short git commit, means every release can be found again later. A moving tag like `latest` is fine as an extra name, never as the only one.

```bash
SHA="$(git rev-parse --short HEAD)"
docker build -f Dockerfile.prod -t "123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api:$SHA" -t "123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api:latest" .
docker image ls 123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api
```

*One build, two tags, the same image ID.*

```plaintext
REPOSITORY                                                TAG       IMAGE ID       CREATED          SIZE
123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api   4f2a9c1   7d0e5b1c9a42   12 seconds ago   243MB
123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api   latest    7d0e5b1c9a42   12 seconds ago   243MB
```

#### The Dockerfile with -f

Without `-f`, Docker looks for a file named `Dockerfile` at the root of the context. Projects with a `Dockerfile.dev` and a `Dockerfile.prod` must always pass `-f`, which is exactly the flag Aarav's teammate removed. The Dockerfile can live outside the context folder; only the files that `COPY` reads have to be inside it.

| You type | Context | Dockerfile used |
|---|---|---|
| docker build . | Current folder | ./Dockerfile |
| docker build -f Dockerfile.prod . | Current folder | ./Dockerfile.prod |
| docker build -f docker/api.Dockerfile services/api | services/api | docker/api.Dockerfile |
| docker build https://github.com/org/repo.git#main | The repo at branch main | Dockerfile at the repo root |
| docker build - < Dockerfile | No files at all | Read from standard input |

---

## 4. Build Args and Secrets

Builds often need values from outside: a version number, a commit SHA, or a token to download private packages. `docker build` has two ways to pass them, and choosing the wrong one is how Aarav's token leaked.

#### --build-arg, for plain values

This was the old Dockerfile. It looks tidy because it removes `.npmrc` in the same step.

```dockerfile
FROM node:22-bookworm-slim
WORKDIR /app
COPY package.json package-lock.json ./
ARG NPM_TOKEN
RUN echo "//registry.npmjs.org/:_authToken=${NPM_TOKEN}" > .npmrc && npm ci --omit=dev && rm .npmrc
COPY . .
CMD ["node", "server.js"]
```

*The leaking version. Deleting the file does not help.*

```bash
docker build --build-arg NPM_TOKEN="$NPM_TOKEN" -t claims-api:latest .
docker history --no-trunc --format '{{.CreatedBy}}' claims-api:latest | grep NPM_TOKEN
```

```plaintext
 1 warning found (use docker --debug to expand):
 - SecretsUsedInArgOrEnv: Do not use ARG or ENV instructions for sensitive data (ARG "NPM_TOKEN") (line 4)
RUN |1 NPM_TOKEN=npm_Q7vX2mT9kL4pR8sW1yB6nC3dF5gH0jZ2aE7u /bin/sh -c echo "//registry.npmjs.org/:_authToken=${NPM_TOKEN}" > .npmrc && npm ci --omit=dev && rm .npmrc # buildkit
```

*The first two lines come from the build, the last from history. The token sits in the image metadata for anyone who pulls it.*

BuildKit even warned about it with the `SecretsUsedInArgOrEnv` build check, but a warning does not fail the build, so nobody noticed. Build args are recorded with the `RUN` steps that use them. They are right for plain values only.

#### --secret, for anything sensitive

A secret is mounted as a file for one `RUN` step and is never written to a layer or to history.

```dockerfile
FROM node:22-bookworm-slim
ENV NODE_ENV=production
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci --omit=dev
COPY . .
USER node
EXPOSE 8080
CMD ["node", "server.js"]
```

*Dockerfile.prod after the fix.*

```bash
docker build -f Dockerfile.prod --secret id=npmrc,src="$HOME/.npmrc" -t claims-api:4f2a9c1 .
```

*The id in --secret must match the id in RUN --mount.*

![Decision flow. A yellow question at the top: the build needs a value, is it a secret? If yes, a yellow node: use --secret with RUN --mount, the file exists for one step only, leading to a black node, nothing left behind, not in layers or history. If no, a white node: use --build-arg with ARG, the value is saved in image history, leading to a black node, fine for plain values such as a version, a commit or a base image tag.](../images/docker-docker-build/1796028267723-910517139.png)

*Plain values go through build args. Anything sensitive goes through secrets.*

> 💡 **A useful habit**
> 
> Run `docker build --check .` before a real build. It runs the Dockerfile build checks, such as SecretsUsedInArgOrEnv, without building anything and lists every warning it finds, so a CI step can catch a leaking Dockerfile before it ever produces an image.

---

## 5. Flags You Will Actually Use

| Flag | What it does | When to reach for it |
|---|---|---|
| -t, --tag | Names the image, can repeat | Every build; add a unique tag such as the commit |
| -f, --file | Picks the Dockerfile | More than one Dockerfile in the project |
| --build-arg | Sets an ARG value | Versions, commit SHA, base image tag |
| --secret | Mounts a secret for RUN steps | Tokens, keys, private registry logins |
| --pull | Always checks the registry for newer base images | Release builds, so security patches arrive |
| --no-cache | Ignores the build cache for every step | Suspected stale cache, rarely in daily use |
| --target | Stops at a named stage | Build only a test or dev stage |
| --platform | Sets the target OS and CPU | linux/amd64 servers from an Apple silicon Mac |
| --label | Adds metadata to the image | Commit, source repo, team owner |
| --progress=plain | Prints the full log of every step | Debugging a failing RUN |
| --load / --push | Sends the result to the local store or a registry | Builders that use the docker-container driver |
| -o, --output | Exports files instead of an image | Pulling test reports or binaries out of a build |
| --iidfile | Writes the image ID to a file | Scripts that need the exact ID afterwards |

> **Note**
> 
> `--no-cache` and `--pull` solve different problems. `--no-cache` reruns every step but can still use the base image already on the machine. `--pull` makes Docker check the registry for a newer base image. Release builds usually want `--pull` and a normal cache.

---

## 6. Reading a Failed Build

The live view hides the output of finished steps. When a step fails, rerun with `--progress=plain` to see every line the step printed.

```bash
docker build --progress=plain -f Dockerfile.prod --secret id=npmrc,src="$HOME/.npmrc" -t claims-api:test .
```

```plaintext
#9 [4/5] RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci --omit=dev
#9 3.912 npm error code E401
#9 3.913 npm error Unable to authenticate, your authentication token seems to be invalid.
#9 ERROR: process "/bin/sh -c npm ci --omit=dev" did not complete successfully: exit code: 1
------
ERROR: failed to solve: process "/bin/sh -c npm ci --omit=dev" did not complete successfully: exit code: 1
```

*The end of the output from the day the old token was rotated, trimmed to the lines that matter. The exact wording of the last line varies a little between Docker versions.*

Read the output from the bottom up. The last line tells you which step failed and its exit code. The lines above it, prefixed with the step number `#9`, show what the command itself said. Here it is a clear `E401`: the token in `~/.npmrc` was the old, rotated one.

---

## 7. Aarav's Releases, Fixed Properly

1. **Moved the token:** rotated it, removed `ARG NPM_TOKEN`, and switched to `--secret` with `RUN --mount`.
2. **Pinned the Dockerfile:** the script always passes `-f Dockerfile.prod`, so nobody can build the dev file by accident.
3. **Tagged every build:** each image gets the short commit SHA, with `latest` only as an extra name.
4. **Added checks:** `docker build --check` runs first, and `--pull` keeps the Node base image patched.
5. **Recorded the commit:** a label stores the SHA, so anyone can trace an image back to its code.

```bash
#!/usr/bin/env bash
set -euo pipefail
IMAGE="123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api"
SHA="$(git rev-parse --short HEAD)"
docker build --check -f Dockerfile.prod .
docker build \
  -f Dockerfile.prod \
  --pull \
  --secret id=npmrc,src="$HOME/.npmrc" \
  --label org.opencontainers.image.revision="$SHA" \
  -t "$IMAGE:$SHA" \
  -t "$IMAGE:latest" \
  --iidfile image-id.txt \
  .
docker push "$IMAGE:$SHA"
docker push "$IMAGE:latest"
echo "Released $IMAGE:$SHA ($(cat image-id.txt))"
```

*release.sh, the new Thursday script.*

```plaintext
Check complete, no warnings found.
...
Released 123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api:4f2a9c1 (sha256:7d0e5b1c9a42f3e8d6b7c1a05e9f4d2c8b3a6e1f0d9c7b5a4e3f2d1c0b9a8e7d)
```

*First and last lines of the script's output; the build and push lines are cut.*

The next release built a 243 MB image instead of 1.1 GB. When a bad change slipped through a month later, rollback meant pointing the deployment at the previous SHA tag, which took 2 minutes instead of 50. The partner bank reran its review, found nothing in `docker history`, and signed off.

---

## 8. Common Myths

**✅ Pros**

- Reality: build args are saved with the RUN steps that use them and show up in docker history.
- Reality: latest is just a tag name; it points wherever the last build put it.
- Reality: --no-cache reruns steps but does not force a fresh base image; --pull does.
- Reality: on current Docker, docker build is buildx and BuildKit runs every build.

**❌ Cons**

- Myth: ARG is safe for tokens because it is not an ENV variable.
- Myth: latest always means the newest, tested release.
- Myth: --no-cache always gets the newest base image.
- Myth: buildx is a separate tool you only need for multi platform builds.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the context argument | docker build exits asking for exactly one argument | End the command with . or a path |
| Building only as latest | No way to roll back to a known image | Add a unique tag such as the commit SHA |
| Passing tokens with --build-arg | Token visible in docker history | Use --secret with RUN --mount |
| Relying on the default Dockerfile name | The wrong Dockerfile gets built | Always pass -f when there are several |
| Using --no-cache on every build | Slow builds that still miss base image patches | Keep the cache and add --pull |
| Ignoring build warnings | Problems like leaked secrets ship quietly | Run docker build --check in CI |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the last argument of docker build? | The build context: a folder, a Git URL or standard input |
| How do you use a Dockerfile with another name? | -f, and the Dockerfile can sit outside the context |
| How do you pass an npm token safely? | --secret plus RUN --mount, never --build-arg |
| --no-cache versus --pull? | Rerun steps versus refresh the base image |
| How do you tag builds for rollback? | Unique commit SHA tag, latest only as an extra |
| A RUN step fails in CI. How do you debug? | --progress=plain, read from the bottom, check the step output |

#### A weak answer and a strong one

> docker build builds an image from a Dockerfile. You use -t to give it a name.

> docker build sends a context and a Dockerfile to BuildKit and produces an image. In CI I always pass -f, tag with the commit SHA so rollback is one redeploy, add --pull so base image patches arrive, and pass tokens with --secret and RUN --mount because build args end up in docker history. We once found an npm token in an image that way, and docker build --check in CI now stops that warning from shipping.

The strong answer goes beyond syntax. It shows why each flag matters in production and mentions a real problem the candidate fixed.

---

## 11. Try This Today

About 20 minutes with Docker Desktop or Docker Engine, both free.

- **Two tags:** build any small image with two `-t` flags and confirm with `docker image ls` that both share one image ID.
- **Watch a leak:** build the leaking Dockerfile above with a fake value such as `--build-arg NPM_TOKEN=fake123`, then find it with `docker history --no-trunc`.
- **Fix it:** switch to `RUN --mount=type=secret` and `--secret`, rebuild, and confirm the value is gone from history.
- **Check first:** run `docker build --check .` on both versions and compare the results.

---

## 12. Key Takeaways

- `docker build` takes a context as its last argument; `-f` picks the Dockerfile and `-t` names the result.
- Give every build a unique tag such as the commit SHA, and treat `latest` as an extra name.
- Build args are visible in image history; tokens and keys belong in `--secret` with `RUN --mount`.
- `--pull`, `--progress=plain`, `--target`, `--platform` and `--check` cover most real needs.
- Read a failed build from the bottom up to find the step and its own error message.
- Next up is **Build Cache**, which shows how BuildKit reuses work between builds and how to keep the cache working in CI.
