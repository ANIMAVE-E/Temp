# Docker Images as Artifacts

*CI/CD › Artifact Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-docker-images-as-artifacts

Riya was a DevOps engineer at a healthtech startup in Chennai that ran an appointment booking platform for 300 clinics. The pipeline looked sensible on paper. A merge to `main` built a Docker image and deployed it to staging. A Git tag built the image again from the same commit and deployed that one to production. Same code, same Dockerfile, so surely the same result.

Then came a Thursday release. Staging had passed every test on Monday. The production build ran on Thursday, and in those three days the `python:3.12-slim` base image had been refreshed upstream and an unpinned library in `requirements.txt` had shipped a new minor version. Production got a different image. For 50 minutes, booking confirmations failed for about 2,400 patients while Riya compared two images that had the same version number and completely different contents. The code was fine. The artifact was not the one that had been tested.

![Map of this topic. In the centre is Docker Images as Artifacts. Around it are six parts: the artifact, its layers and digest. Tags versus digests, where names move. Publishing, with labels and push. Build once, then promote one digest. Riya's bug, fixed properly. And interview questions, what they really ask.](../images/ci-cd-docker-images-as-artifacts/1796024432436-928934442.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Makes a Docker Image an Artifact

> 💡 **In one line**
> 
> A Docker image is a build artifact: an immutable, content addressed package of your application plus its runtime, identified by a sha256 digest, stored in a registry and deployed unchanged to every environment.

In earlier topics you treated a JAR, a wheel or a zip file as the output of a build. A container image plays the same role, with one big difference. It carries not just your code but the operating system libraries, the language runtime and every dependency, frozen at build time. That is exactly why it is such a strong artifact. Whatever you tested is byte for byte what you ship, as long as you ship the same image.

Images follow the **OCI image specification**, so the same image works with Docker, containerd, Podman, Kubernetes and every major registry: Docker Hub, GitHub Container Registry (`ghcr.io`), Amazon ECR, Azure Container Registry, Google Artifact Registry, JFrog Artifactory, Harbor and the internal registry in OpenShift.

> A tag is what you call an image. A digest is what the image actually is.

---

## 2. Why Images Beat Rebuilding Per Environment

Riya's pipeline rebuilt the image for each environment. Here is how that compares with treating the image as a single artifact.

| Question | Rebuild per environment | Build once, promote the image |
|---|---|---|
| Is prod running what staging tested? | Only if nothing drifted in between | Yes, the digest proves it |
| Base image updates | Picked up silently at random times | Picked up only in a new build |
| Unpinned dependencies | Can change between builds | Frozen inside the layers |
| Build time per release | Paid once per environment | Paid once in total |
| Rollback | Rebuild an old commit and hope | Deploy the previous digest in seconds |
| Audit question: what ran on 12 March? | Hard to answer | Look up the digest in deploy history |

The rule is short: **build once, deploy many**. The only thing that changes between environments is configuration, supplied through environment variables, ConfigMaps or a secrets manager. The image itself never changes.

---

## 3. Inside the Artifact: Layers, Manifest and Digest

When you push an image, the registry does not store one big file. It stores a small tree of content addressed objects, each named by the sha256 hash of its own bytes.

![Structure of an image in a registry from top to bottom: the tag booking-api:2.7.0 points to an image index with digest sha256:8312e85f, highlighted in yellow. The index lists two manifests, one for linux/amd64 and one for linux/arm64. The amd64 manifest points to a config blob holding env, user, CMD and labels, and to the layer blobs, which are compressed filesystem diffs.](../images/ci-cd-docker-images-as-artifacts/1796024434662-634108444.png)

*A tag is only a pointer. Everything below it is addressed by its own hash.*

- **Layers:** compressed tar archives, one per filesystem changing instruction in the Dockerfile. Layers are shared, so ten images built on the same base store that base only once.
- **Config:** a JSON blob with the environment variables, user, working directory, entrypoint, command and labels.
- **Manifest:** a list of the config and layer digests for one platform, such as `linux/amd64`.
- **Index:** for multi platform images, a list of manifests. Its digest is the one you deploy.
- **Digest:** the sha256 of the manifest or index. Change a single byte anywhere and the digest changes.

You can look at all of this without pulling the image. The output below is for an image pushed by `docker/build-push-action`, which adds a provenance attestation by default; your digests will differ.

```bash
docker buildx imagetools inspect ghcr.io/medislot/booking-api:2.7.0
```

*Reads the index and manifests straight from the registry.*

```plaintext
Name:      ghcr.io/medislot/booking-api:2.7.0
MediaType: application/vnd.oci.image.index.v1+json
Digest:    sha256:8312e85fc8b330f0105f80a8a9b8dac4c8c2e9f4e636d25fe3c9e5f3a9414449

Manifests:
  Name:        ghcr.io/medislot/booking-api:2.7.0@sha256:03d71c6226fd927b8be8924f7b982ae3432f58be78ee9d44060137500b54a7bc
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    linux/amd64

  Name:        ghcr.io/medislot/booking-api:2.7.0@sha256:2af1b6899c55379045907b3fb002d967dc5e695116fee3004c2917c41023391d
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    unknown/unknown
  Annotations:
    vnd.docker.reference.digest: sha256:03d71c6226fd927b8be8924f7b982ae3432f58be78ee9d44060137500b54a7bc
    vnd.docker.reference.type:   attestation-manifest
```

The top level `Digest` is the identity of this artifact. The `unknown/unknown` entry is not a broken platform; it holds the build provenance that records which workflow and commit produced the image.

---

## 4. Tags Move, Digests Do Not

A tag like `2.7.0` or `latest` is a mutable pointer. Anyone with push rights can point it at a different image tomorrow. A digest cannot be moved, because it is computed from the content.

```bash
docker pull ghcr.io/medislot/booking-api:2.7.0
docker image inspect --format '{{json .RepoDigests}}' ghcr.io/medislot/booking-api:2.7.0
```

*Pull by tag, then ask which digest that tag resolved to.*

```plaintext
2.7.0: Pulling from medislot/booking-api
Digest: sha256:8312e85fc8b330f0105f80a8a9b8dac4c8c2e9f4e636d25fe3c9e5f3a9414449
Status: Downloaded newer image for ghcr.io/medislot/booking-api:2.7.0
ghcr.io/medislot/booking-api:2.7.0
["ghcr.io/medislot/booking-api@sha256:8312e85fc8b330f0105f80a8a9b8dac4c8c2e9f4e636d25fe3c9e5f3a9414449"]
```

You can also pull with `ghcr.io/medislot/booking-api@sha256:8312e85f...` using the full digest. That reference will return the same bytes next week, next year, on any machine.

Two habits follow from this. Deploy by digest wherever your tooling allows it, and make release tags immutable in the registry. Amazon ECR has a tag immutability setting on each repository, and Artifactory and Harbor offer similar protections. Then `2.7.0` can never be quietly overwritten.

```bash
aws ecr put-image-tag-mutability --repository-name booking-api --image-tag-mutability IMMUTABLE
```

*Once set, pushing an existing tag again is rejected instead of silently replacing it.*

---

## 5. Publishing the Image From CI

A good artifact carries its own paperwork. OCI labels record where the image came from, so anyone running `docker inspect` in production can find the exact commit. Riya added them to the Dockerfile as build arguments.

```dockerfile
FROM python:3.12-slim
ARG GIT_SHA=unknown
ARG VERSION=dev
LABEL org.opencontainers.image.source="https://github.com/medislot/booking-api" \
      org.opencontainers.image.revision="${GIT_SHA}" \
      org.opencontainers.image.version="${VERSION}"
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app
USER 65534:65534
EXPOSE 8000
CMD ["python", "-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*Labels become part of the image config, so they travel with the artifact.*

The workflow builds and pushes once, on every merge to `main`, and prints the digest so the deploy step can use it. It pushes to GitHub Container Registry using the built in `GITHUB_TOKEN`, so no extra secret is needed.

```yaml
name: image
on:
  push:
    branches: [main]
permissions:
  contents: read
  packages: write
jobs:
  build:
    runs-on: ubuntu-latest
    outputs:
      digest: ${{ steps.push.outputs.digest }}
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - id: push
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ghcr.io/medislot/booking-api:sha-${{ github.sha }}
          build-args: |
            GIT_SHA=${{ github.sha }}
            VERSION=sha-${{ github.sha }}
      - run: echo "Pushed digest ${{ steps.push.outputs.digest }}"
```

*.github/workflows/image.yml*

- **permissions: packages: write:** lets the job token push to ghcr.io.
- **tags:** a commit based tag, so every image maps to exactly one commit. Naming schemes get their own topic in the next module.
- **outputs.digest:** exposes the sha256 digest to later jobs, which is what a deploy job should consume.

> **Note**
> 
> Notice there is no build step anywhere in the deploy jobs. Once the image is in the registry, every later stage only moves a pointer or references a digest.

---

## 6. Promoting One Digest Through Environments

![Promotion flow in two rows. First row: CI builds once on merge to main, then the registry stores digest sha256:8312, highlighted in yellow, then staging deploys that digest. Second row: tests pass and the tag 2.7.0 is added, then production runs the same digest with no rebuild.](../images/ci-cd-docker-images-as-artifacts/1796024435614-892167648.png)

*The image is built once. Only tags and deploy targets change after that.*

Promotion means attaching a new name to an image that already exists. `docker buildx imagetools create` does it inside the registry without pulling or pushing layers, so it takes a second even for a 1 GB image.

```bash
docker buildx imagetools create \
  --tag ghcr.io/medislot/booking-api:2.7.0 \
  ghcr.io/medislot/booking-api@sha256:8312e85fc8b330f0105f80a8a9b8dac4c8c2e9f4e636d25fe3c9e5f3a9414449
```

*Adds the release tag to the tested digest. Tools like crane and skopeo can do the same, and skopeo can also copy between registries.*

Production then references the digest directly, so even if someone later moves a tag, running pods are unaffected and every new pod gets identical bytes.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  labels:
    app: booking-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      containers:
        - name: booking-api
          image: ghcr.io/medislot/booking-api@sha256:8312e85fc8b330f0105f80a8a9b8dac4c8c2e9f4e636d25fe3c9e5f3a9414449
          ports:
            - containerPort: 8000
```

*deployment.yaml in the production overlay. Tools like Kustomize or Argo CD Image Updater can write the digest for you.*

If promotion crosses registries, for example from a shared build registry to a production ECR repository in another AWS account, copy by digest and check that the digest is unchanged on the other side. Copying keeps the digest as long as the manifest bytes are untouched.

---

## 7. Riya's Release, Done Properly

Two weeks after the incident, Riya rebuilt the pipeline around a single artifact. The next release went like this.

1. **Merge:** the PR lands on `main` and the workflow builds `booking-api` once, with labels, and pushes it.
2. **Record:** the job output gives `sha256:8312e85f...`, which is saved with the run.
3. **Staging:** the deploy job sets the staging manifest to that digest. Integration tests run against it.
4. **Promote:** after approval, `imagetools create` adds the `2.7.0` tag to the same digest. ECR style immutability stops anyone overwriting it.
5. **Production:** the production manifest gets the identical digest. No build runs.
6. **Verify:** `kubectl get pods -o jsonpath` on `status.containerStatuses[*].imageID` shows the same sha256 on every pod.

> 💡 **What changed**
> 
> Riya did not add more tests or a slower approval process. The fix was to stop producing two different artifacts for one release. Base image refreshes and library updates now arrive only through a new build that goes through staging first, so production never runs an image nobody tested.

The next base image refresh did break something, a TLS default in a newer OpenSSL. It broke in staging, on a Tuesday afternoon, and no patient noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: two builds of the same commit can differ, because base images and unpinned packages change.
- Reality: a tag is a movable pointer; only the digest identifies the exact image.
- Reality: environment differences belong in config and secrets, never baked into separate images.
- Reality: promotion by retagging is instant and does not copy any layers.

**❌ Cons**

- Myth: same commit and same Dockerfile always give the same image.
- Myth: version tags like 2.7.0 can be trusted to never change.
- Myth: you need one image per environment, such as app-staging and app-prod.
- Myth: moving an image to production means pulling and pushing gigabytes again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding the image for each environment | Production runs an untested artifact | Build once, promote the same digest |
| Deploying latest | Nobody knows which build is running | Deploy a commit tag or, better, a digest |
| Baking secrets or env URLs into the image | Image works in one environment only and leaks secrets | Inject config at runtime |
| No labels on the image | Cannot trace a running container to a commit | Add OCI source, revision and version labels |
| Mutable release tags | Someone overwrites 2.7.0 by accident | Turn on tag immutability in the registry |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check whether you understand build once, deploy many, and whether you know the difference between a tag and a digest.

| Question | What a strong answer includes |
|---|---|
| Why treat a Docker image as an artifact? | Immutable, contains runtime and deps, stored in a registry, promoted unchanged |
| Tag vs digest? | Tag is a mutable name; digest is the sha256 of the manifest and identifies exact content |
| How do you promote an image to prod? | Retag or reference the tested digest; never rebuild; config differs by environment |
| How do you trace a running container to source? | OCI labels, provenance attestations, the deploy record of the digest |
| Why might two builds of one commit differ? | Base image refresh, unpinned packages, build time network fetches |

#### A weak answer and a strong one

> We build a Docker image for each environment with the right tag and push it to the registry, then deploy it.

> We build the image once on merge to main, push it with a commit tag and OCI labels, and record its digest. Staging and production both deploy that digest; only config differs. Promotion just adds a release tag in the registry with imagetools, and tags are immutable. At my last job a per environment rebuild picked up a new base image and broke production, which is why we moved to this.

The strong answer names the digest, says what changes between environments and what does not, and backs it with a real reason. That is what separates someone who has run releases from someone who has read about them.

---

## 11. Try This Today

This takes about 20 minutes and is free with a GitHub account and Docker installed locally.

- **Build and push:** create a two line Dockerfile, log in with `docker login ghcr.io` using a personal access token with `write:packages`, then build and push `ghcr.io/YOUR_USER/hello:one`.
- **Find the digest:** run `docker buildx imagetools inspect` on it and copy the top level digest.
- **Promote:** add a second tag with `docker buildx imagetools create --tag ghcr.io/YOUR_USER/hello:release ghcr.io/YOUR_USER/hello@sha256:...` and confirm both tags show the same digest.
- **Prove drift:** change one character in the Dockerfile, rebuild and push as `:two`, and see that the digest is completely different.

---

## 12. Key Takeaways

- A Docker image is an artifact that freezes your code, runtime and dependencies into immutable layers.
- The digest, a sha256 of the manifest or index, is the true identity of an image; tags are movable names.
- Build once on CI, record the digest, and promote that same digest through every environment.
- Add OCI labels and keep provenance so any running container can be traced to its commit.
- Make release tags immutable and keep environment differences in runtime config.
- Next up is **Artifact Retention**, which covers how long to keep all these images and build outputs, and how to delete old ones without breaking a rollback.
