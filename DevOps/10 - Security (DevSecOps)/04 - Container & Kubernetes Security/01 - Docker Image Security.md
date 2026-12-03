# Docker Image Security

*Security (DevSecOps) › Container & Kubernetes Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-docker-image-security

Aanya was a platform engineer at an edtech company in Hyderabad with about 9 lakh students on its app. The main API ran as a Docker image called `learnhub/api`, built from a Dockerfile someone had written three years earlier and nobody had touched since. It worked, so nobody asked questions. The image was 1.12 GB, ran as root and started from `node:latest`.

Then a school chain asked for a penetration test before signing a ₹65 lakh contract. The testers pulled the image from the company's container registry with a read only token they had been given and sent back a two page report the next morning. Page one: an AWS access key with full S3 access, recovered from an old image layer. Page two: an npm publish token visible in plain text through `docker history`. A scanner also listed 47 critical and high vulnerabilities in packages the API never used. Aanya had five working days to fix it.

Nothing in the application code was wrong. Every problem was in how the image was built. This topic is about building images that carry only what the app needs, and nothing an attacker can use.

![Map of this topic. A black header box reads Docker Image Security and points to six parts. Layers never forget, secrets stay in history. Where risk comes from, base, packages and build. Base image choice, full, slim and distroless. Hardened Dockerfile, multi stage and non root. Pin, sign, describe, with digest, SBOM and cosign. And interview questions, what they really ask.](../images/security-devsecops-docker-image-security/1796024430419-551424895.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Image Security Actually Is

> 💡 **In one line**
> 
> Docker image security is the practice of building container images that contain only what the app needs to run, no secrets, no extra tools and no known vulnerable packages, running as a non root user, and that can be traced and verified back to a trusted build.

A Docker image is a stack of read only **layers** plus some metadata such as the user, environment variables and the start command. Every container you run in staging, production or on a Kubernetes node starts from that image. If the image carries a secret or a vulnerable library, every single copy carries it too.

Image security happens mostly at *build time*: the base image you pick, the instructions in the Dockerfile and what you do after the build. Runtime controls such as read only file systems and dropped Linux capabilities come later in this module and build on top of a clean image.

> You cannot patch a running container. You fix the image and replace the container.

---

## 2. Where Image Risks Come From

| Risk | Example from Aanya's image | What an attacker gains |
|---|---|---|
| Fat base image | `node:latest` with compilers, curl, git and hundreds of OS packages | More known vulnerabilities and more tools to use after a break in |
| Moving tags | `latest` silently jumped across Node major versions between builds | Unreviewed changes reach production without anyone noticing |
| Secrets in layers | `.env` copied in, then deleted in a later layer | Cloud keys and tokens for anyone who can pull the image |
| Build arguments for secrets | `ARG NPM_TOKEN` used in a `RUN` step | The token shows up in image history |
| Running as root | No `USER` line in the Dockerfile | A code execution bug starts as root inside the container |
| Unknown origin | No signature and no list of what is inside | No way to prove the image came from your pipeline |

---

## 3. Layers Never Forget: Secrets in Images

This is the mistake that cost Aanya the most. Each Dockerfile instruction that changes files creates a new layer. Deleting a file in a later layer only adds a marker that hides it. The bytes of the original file are still inside the earlier layer.

![Why deleting a secret does not remove it, in two rows. Top row: a layer from COPY . . adds a .env file with an AWS key. A later layer from RUN rm .env only hides the file. The final image looks clean when run. Bottom row: anyone who pulls it runs docker save, highlighted in yellow, and the key is found in the earlier layer, shown as the black final outcome.](../images/security-devsecops-docker-image-security/1796024431557-332685406.png)

*A later layer can hide a file, but it can never take it out of an earlier layer.*

Build arguments leak in a different way. Docker records the values of build arguments used by `RUN` steps in the image history. Here is the old Dockerfile, with the problems marked by hadolint, a Dockerfile linter:

```dockerfile
FROM node:latest
ARG NPM_TOKEN
WORKDIR /app
COPY . .
RUN echo "//registry.npmjs.org/:_authToken=${NPM_TOKEN}" > .npmrc && npm install
RUN rm .env .npmrc
EXPOSE 3000
CMD ["node", "src/server.js"]
```

*The original Dockerfile. It looks harmless, and it leaks two secrets.*

```bash
hadolint Dockerfile
docker history --no-trunc --format '{{.CreatedBy}}' learnhub/api:2.3.0 | grep NPM_TOKEN
```

With hadolint 2.15 and Docker Engine using BuildKit, the output looks like this (the token is shortened here):

```plaintext
Dockerfile:1 DL3007 warning: Using latest is prone to errors if the image will ever update. Pin the version explicitly to a release tag
Dockerfile:2 DL3064 warning: Potentially sensitive data should not be used in the `ARG` or `ENV` commands
RUN |1 NPM_TOKEN=npm_Q7vX2kLm9aPq... /bin/sh -c echo "//registry.npmjs.org/:_authToken=${NPM_TOKEN}" > .npmrc && npm install # buildkit
```

> **Note**
> 
> Once a secret has been inside an image that left your laptop, treat it as leaked. Rotate it first, then rebuild. Deleting the image tag from the registry does not undo copies already pulled.

---

## 4. Choosing a Base Image

The base image decides most of your vulnerability count before you write a single line. Sizes below are rough and change with each release.

| Base image | Shell and package manager | Rough size | Good for |
|---|---|---|---|
| `node:22` (full Debian) | Yes, plus compilers and many tools | Around 1 GB | Build stages that need native modules |
| `node:22-bookworm-slim` | Yes, minimal packages | Around 200 MB | Runtime when you still need a shell |
| `node:22-alpine` | Yes, apk and musl libc | Smaller than slim | Small images, but check native module support |
| `gcr.io/distroless/nodejs22-debian12` | No shell, no package manager | Similar to slim or smaller | Production runtime with the fewest extras |
| `scratch` | Nothing at all | Only your binary | Static Go or Rust binaries |

Distroless images contain the language runtime, its libraries, CA certificates and timezone data, and very little else. There is no shell for an attacker to drop into, and far fewer packages for a scanner to flag. The trade off is debugging: you cannot `docker exec` into a shell, so you use ephemeral debug containers or the `:debug` variant in non production environments.

Prefer **Docker Official Images** and images from verified publishers, and avoid random community images for anything that reaches production.

---

## 5. Building a Hardened Dockerfile

Here is the Dockerfile Aanya shipped. It uses two stages: a build stage that has npm and a secret, and a runtime stage that has neither.

```dockerfile
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci --omit=dev
COPY src ./src

FROM gcr.io/distroless/nodejs22-debian12:nonroot
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/src ./src
USER 65532:65532
EXPOSE 3000
CMD ["src/server.js"]
```

*Passes hadolint with no warnings. The distroless Node image already uses node as its entrypoint, so CMD only names the script.*

- **Multi stage build:** npm, the npm token and build tools stay in the `build` stage. Only `node_modules` and `src` are copied into the final image.
- **`--mount=type=secret`:** BuildKit mounts `.npmrc` only for that one `RUN` step. It never becomes part of any layer or the history.
- **`npm ci --omit=dev`:** installs exactly what the lock file says and skips dev dependencies such as test frameworks.
- **Copying only what is needed:** `COPY src ./src` instead of `COPY . .`, so `.env`, `.git` and test data never enter the build.
- **`USER 65532:65532`:** the numeric ID of the distroless nonroot user. A numeric ID lets Kubernetes verify the container is not root, and the app files stay owned by root, so the running app cannot rewrite its own code.

#### A .dockerignore as a safety net

```plaintext
.git
.env
.env.*
*.pem
.npmrc
node_modules
coverage
Dockerfile
docker-compose*.yml
```

*Files listed in .dockerignore are never sent to the builder, even if a future COPY . . sneaks back in.*

#### Build and check

```bash
docker buildx build \
  --secret id=npmrc,src="$HOME/.npmrc" \
  -t learnhub/api:2.4.0 --load .

docker image ls learnhub/api
docker inspect --format '{{.Config.User}}' learnhub/api:2.4.0
```

*The secret is passed by file path at build time. The last command confirms the image runs as the non root UID 65532.*

On Aanya's laptop with Docker Desktop, the output looked like this; your sizes will differ:

```plaintext
REPOSITORY     TAG       IMAGE ID       CREATED          SIZE
learnhub/api   2.4.0     3c91e0a7d2f4   12 seconds ago   171MB
learnhub/api   2.3.0     9f02b6c1e8a3   3 years ago      1.12GB
65532:65532
```

---

## 6. Pin, Sign and Describe Your Image

A clean image is only half the job. You also want the build to be repeatable and the result to be provable.

![Secure image build pipeline in two rows. Top row: a pinned slim base image with tag plus digest. A build stage where the secret is mounted, not copied, highlighted in yellow. A runtime stage that is distroless and nonroot, highlighted in yellow. Bottom row: SBOM and provenance attached at build. cosign sign by image digest. Finally the registry holds a small, signed image, shown in black.](../images/security-devsecops-docker-image-security/1796024432862-500826161.png)

*Every step either removes something from the image or adds proof about it.*

- **Pin by digest:** a tag like `node:22-bookworm-slim` can point to a new image tomorrow. Writing `node:22-bookworm-slim@sha256:...` locks the exact bytes. Tools such as Dependabot or Renovate then open pull requests when a newer digest is published, so you still get patches, but on purpose.
- **SBOM:** a Software Bill of Materials lists every package and version in the image. BuildKit can attach one with `--sbom=true`.
- **Provenance:** a signed record of how and where the image was built. BuildKit attaches it with `--provenance=mode=max`.
- **Signing:** `cosign` from the Sigstore project signs the image digest. In CI it can sign keyless, using the pipeline's OIDC identity instead of a long lived private key.

```bash
docker buildx imagetools inspect node:22-bookworm-slim

docker buildx build \
  --secret id=npmrc,src="$HOME/.npmrc" \
  --sbom=true --provenance=mode=max \
  --metadata-file build-meta.json \
  -t registry.example.in/learnhub/api:2.4.0 --push .

DIGEST=$(jq -r '."containerimage.digest"' build-meta.json)
cosign sign --yes "registry.example.in/learnhub/api@${DIGEST}"
```

*imagetools inspect prints the base image's current digest to paste into FROM. The build attaches SBOM and provenance and writes the pushed digest to a metadata file, and cosign signs that exact digest.*

> 💡 **Why sign by digest, not tag**
> 
> A tag is a movable label. If you sign learnhub/api:2.4.0 and someone later pushes a different image with the same tag, the name still looks fine. A signature on the sha256 digest belongs to those exact bytes, so a swapped image fails verification.

---

## 7. Aanya's Fix, Step by Step

1. **Rotate first:** deactivate the leaked AWS access key and revoke the npm token before touching any Dockerfile.
2. **Remove old images:** delete the affected tags from the registry and record which servers had pulled them.
3. **Rewrite the Dockerfile:** two stages, a secret mount for npm, distroless runtime, a numeric non root `USER` and a `.dockerignore`.
4. **Pin the base:** tag plus digest, with Renovate opening a pull request each time the base image is rebuilt upstream.
5. **Lint in CI:** hadolint fails the pipeline on any warning, so `latest` and secret build arguments cannot return.
6. **Sign and attest:** build with SBOM and provenance and sign with cosign keyless in GitHub Actions.

The new image was 171 MB instead of 1.12 GB, and the scanner went from 47 critical and high findings to 2 high ones, both with fixes already scheduled. Pulls on new Kubernetes nodes dropped from about 50 seconds to under 10. The testers re ran their checks the following week, found no secrets in any layer and no root process, and the school chain signed.

---

## 8. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: deleted files remain in the layer where they were added.
- Reality: official images still ship vulnerable packages until you rebuild on a newer version.
- Reality: small images are usually more secure because they contain less to attack.
- Reality: tags move; only a digest names exact bytes.

**❌ Cons**

- Myth: RUN rm removes a secret from the image.
- Myth: official images are always safe to use as is.
- Myth: image size is only about disk space and speed.
- Myth: pinning node:22 means the image never changes.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| `COPY . .` with no .dockerignore | `.env`, keys and `.git` end up in the image | Copy only needed paths and keep a .dockerignore |
| Passing tokens with ARG or ENV | Values appear in image history or metadata | Use BuildKit secret mounts |
| Using `latest` as the base | Builds change without review | Pin a version tag plus digest |
| No `USER` instruction | The app runs as root inside the container | Add a non root user or use a nonroot base |
| Shipping build tools in the final image | Compilers and package managers help attackers | Use a multi stage build |
| Building once and never again | New CVEs pile up in an old base | Rebuild regularly on updated base images |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you secure a Docker image? | Minimal pinned base, multi stage, no secrets, non root, scan, sign |
| Why is deleting a secret in a later layer not enough? | Layers are additive; the file stays in the earlier layer |
| How do you pass a secret during a build? | BuildKit `--mount=type=secret` and `--secret` at build time |
| What is a distroless image? | Runtime only, no shell or package manager, fewer CVEs, harder debugging |
| Tag or digest in FROM? | Digest for repeatability, with automated update pull requests |

#### A weak answer and a strong one

> I use official images and keep them updated so they are secure.

> I start from a pinned slim or distroless base, build in two stages so tools and secrets stay in the build stage, and pass tokens with BuildKit secret mounts, never ARG. The final image runs as a numeric non root user, ships with an SBOM and provenance, and is signed with cosign by digest. On my last project this cut an image from 1.12 GB to 171 MB and removed a leaked key from the layers.

---

## 10. Try This Today

You need only Docker Desktop or Docker Engine on your machine; everything here is free.

- **Leak on purpose:** make a folder with a `.env` containing `FAKE_KEY=abc123`, build `FROM alpine:3.22`, `COPY . .`, then `RUN rm .env`.
- **Find it:** run `docker save` on the image to a tar file, unpack it, and search the layer files for `FAKE_KEY`.
- **Check history:** add `ARG TOKEN` and use it in a `RUN` step, build with `--build-arg TOKEN=demo`, then run `docker history --no-trunc`.
- **Fix it:** switch to a secret mount, add a .dockerignore, rebuild, and confirm both leaks are gone.
- **Lint it:** run `hadolint Dockerfile` on the before and after versions and compare.

---

## 11. Key Takeaways

- Every layer is permanent; a deleted file still lives in the layer that added it.
- Never pass secrets with ARG, ENV or COPY. Use BuildKit secret mounts.
- Multi stage builds keep compilers, package managers and tokens out of the final image.
- Small, pinned bases such as slim or distroless mean fewer vulnerabilities, and a non root USER limits damage.
- SBOM, provenance and a cosign signature on the digest make the image traceable and verifiable.
- Next up is **Image Scanning**, which shows how tools like Trivy and Grype find known vulnerabilities in images and how to fail a pipeline on the ones that matter.
