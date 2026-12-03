# Docker builds

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-docker-builds

Laksh was the only DevOps engineer at a payments startup in Gurugram. The payouts API, a Python FastAPI service, was being moved from two virtual machines to the company's new OpenShift cluster. Until then, a developer built the image on a laptop with `docker build` and pushed it to a registry by hand. It had worked for a year.

Then a new developer joined with an Apple silicon MacBook and pushed an image built for arm64. The x86 nodes refused to start it with `exec format error`, and 3,800 merchants saw delayed payouts for 45 minutes on a Friday evening. A week later the first OpenShift deployment of the same service went into CrashLoopBackOff with a permission error that never happened on the VMs. Laksh had two clear goals: no image should ever be built on a laptop again, and the Dockerfile had to work the OpenShift way.

![Map of this topic. A black header node reads Docker builds and points to six parts. What it is, your Dockerfile in the cluster. How it runs, a build pod with Buildah. OpenShift ready images, random UID and group 0. First build, oc new-build and start-build. dockerStrategy fields, from, buildArgs and noCache. And interview questions, what they really ask.](../images/openshift-docker-builds/1796026339949-632286112.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Docker Build Is in OpenShift

> 💡 **In one line**
> 
> A Docker build is an OpenShift build strategy that takes a Dockerfile from your source, builds it inside the cluster in a build pod, and pushes the resulting image to an image stream, so images are built the same way every time and never on someone's laptop.

In a BuildConfig it is `type: Docker` with a `dockerStrategy` block. Despite the name, OpenShift 4 does not run a Docker daemon. The build pod uses **Buildah**, which understands the same Dockerfile instructions (some tools call it a Containerfile).

Where S2I says "give me code and I will decide how to build it", the Docker strategy says "you decide, I will run your Dockerfile". You get full control over every layer, and you also own every line, including the base image.

---

## 2. How a Docker Build Runs Inside the Cluster

![Flow of a Docker strategy build in three rows of two. First the BuildConfig with strategy type Docker, then the build pod that clones the repo or receives an upload. Next Buildah reads the Dockerfile and swaps the FROM image if a from is set, then the layers are built from COPY, RUN and buildArgs, both highlighted in yellow. Last the image is pushed to the internal registry, then the image stream tag updates and the Deployment rolls out, shown in black.](../images/openshift-docker-builds/1796026341417-34686486.png)

*The Dockerfile is yours. The machine that runs it is the cluster.*

- **Input:** a Git repository, a Dockerfile written inline in the BuildConfig, or a local folder uploaded with `oc start-build --from-dir` (a binary build).
- **Build pod:** runs on a cluster node, so the image matches the node architecture, usually amd64.
- **Extra metadata:** OpenShift appends environment variables such as `OPENSHIFT_BUILD_NAME` and labels with the commit and source URL to the image.
- **Output:** pushed to `image-registry.openshift-image-registry.svc:5000/<project>/<name>` and recorded in an image stream tag.

---

## 3. Writing a Dockerfile That Runs on OpenShift

This was the payouts Dockerfile copied from an old blog post. It works with Docker on a laptop:

```dockerfile
FROM python:3.12
WORKDIR /app
COPY . .
RUN pip install -r requirements.txt
RUN mkdir -p /app/logs
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*The before version. Shown as a bad example, not something to copy.*

On OpenShift the pod crashed. `oc logs deploy/payouts-api` showed the last lines of the Python traceback:

```plaintext
  File "/app/app/logging_setup.py", line 12, in configure
    handler = logging.FileHandler("/app/logs/app.log")
PermissionError: [Errno 13] Permission denied: '/app/logs/app.log'
```

The reason is the default `restricted-v2` security context constraint. OpenShift starts the container with a random high user ID, something like 1000680000, that is a member of group 0 (root group) but is not root. `/app/logs` was created by root during the build with no group write permission, so the app cannot write there.

Laksh rewrote the Dockerfile on a Red Hat Universal Base Image and fixed the permissions:

```dockerfile
FROM registry.access.redhat.com/ubi9/python-312:1

WORKDIR /opt/app-root/src

COPY --chown=1001:0 requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY --chown=1001:0 . .
RUN mkdir -p logs && chmod -R g=u logs

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION} \
    PORT=8080

USER 1001
EXPOSE 8080
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
```

*The after version, checked with hadolint.*

- **UBI base:** freely redistributable, patched by Red Hat, and built to run as a non root user.
- **requirements.txt first:** dependencies sit in their own layer, so a code change does not reinstall every package.
- **--chown=1001:0 and chmod g=u:** files belong to group 0 with the same rights as the owner, so the random user ID can write logs.
- **USER 1001 and port 8080:** a numeric non root user, and a port above 1024 that needs no special privileges.
- **ARG APP_VERSION:** a build argument the BuildConfig can set, recorded in the image as an environment variable.

---

## 4. Your First Docker Strategy Build

If your Git repository has a Dockerfile at the root, `oc new-app https://github.com/you/repo.git` notices it and creates a Docker strategy build on its own. Laksh wanted something even quicker for testing: a binary build that uploads the current folder.

```bash
oc new-build --strategy=docker --binary --name=payouts-api
oc start-build payouts-api --from-dir=. --follow
```

*The first command creates an image stream and a BuildConfig with no source. The second uploads the folder and streams the log.*

On an OpenShift 4.16 cluster the build log looks like this (trimmed); IDs will differ:

```plaintext
Uploading directory "." as binary input for the build ...
Uploading finished
build.build.openshift.io/payouts-api-1 started
Receiving source from STDIN as archive ...
STEP 1/13: FROM registry.access.redhat.com/ubi9/python-312:1
STEP 2/13: WORKDIR /opt/app-root/src
STEP 3/13: COPY --chown=1001:0 requirements.txt ./
STEP 4/13: RUN pip install --no-cache-dir -r requirements.txt
Successfully installed fastapi-0.115.6 uvicorn-0.32.1 ...
...
COMMIT temp.builder.openshift.io/payments/payouts-api-1:3b7c9d21
Pushing image image-registry.openshift-image-registry.svc:5000/payments/payouts-api:latest ...
Push successful
```

There are 11 instructions in the Dockerfile but 13 steps in the log, because OpenShift adds its own ENV and LABEL steps at the end with build details. Check what was built with `oc get builds` and `oc describe istag payouts-api:latest`.

---

## 5. The dockerStrategy Block

Binary builds are great for experiments. For the real pipeline Laksh kept a BuildConfig in Git that builds from the monorepo:

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: payouts-api
  namespace: payments
spec:
  source:
    type: Git
    git:
      uri: https://github.com/example-fin/payouts.git
      ref: main
    contextDir: services/payouts-api
  strategy:
    type: Docker
    dockerStrategy:
      dockerfilePath: Dockerfile
      from:
        kind: ImageStreamTag
        namespace: builders
        name: python:3.12-ubi9
      buildArgs:
        - name: APP_VERSION
          value: "2.4.1"
      noCache: false
  output:
    to:
      kind: ImageStreamTag
      name: payouts-api:latest
  triggers:
    - type: ConfigChange
    - type: ImageChange
      imageChange: {}
  resources:
    limits:
      cpu: "2"
      memory: 2Gi
```

*Checked with kubeconform and yamllint.*

| Field | What it does | When to use it |
|---|---|---|
| dockerfilePath | Path to the Dockerfile, relative to contextDir | Dockerfile is not at the root, or has another name |
| from | Replaces the image in the FROM line, the last FROM in a multi stage file | Let the platform team control and patch the base |
| buildArgs | Sets values for ARG instructions | Versions, feature flags, mirror URLs |
| noCache | true builds every layer from scratch | Suspected stale layers or a security rebuild |
| env | Environment variables during the build | Proxy settings, build modes |
| volumes | Mounts a Secret or ConfigMap only while building | Private package tokens that must not stay in a layer |
| source.dockerfile | A Dockerfile written inline in the BuildConfig | Tiny images such as a tools image |

> **Note**
> 
> The `from` field plus the ImageChange trigger gives Docker builds the same automatic base image patching that S2I builds get. When `builders/python:3.12-ubi9` moves, payouts-api rebuilds on its own.

---

## 6. Docker or S2I: Picking the Strategy

![Decision flow for choosing a build strategy. A black node says new app to build on OpenShift. First check: does it need system packages or a multi stage build? If yes, use the Docker strategy with a UBI base. If no, second check: does a builder image exist for your language? If yes, use S2I with no Dockerfile to own. If no, use the Docker strategy or write a builder. All three outcomes are yellow.](../images/openshift-docker-builds/1796026346537-331587313.png)

*Start from what the app needs, not from habit.*

|  | Docker strategy | S2I |
|---|---|---|
| You maintain | The whole Dockerfile | Only your code and optional .s2i scripts |
| Multi stage builds | Yes | Not directly |
| System packages with dnf | Yes, in RUN lines | Needs a custom builder image |
| Base image patching | Automatic if from and ImageChange are set | Automatic with ImageChange |
| Typical users | Platform teams, unusual stacks | Application teams with standard apps |

> 💡 **Why this matters**
> 
> The Docker strategy runs instructions you wrote inside the cluster, and the build pod needs more privileges than a normal app pod to do it. That is why many companies let every project use S2I but allow the Docker strategy only where it is needed. Admins do this by removing the system:build-strategy-docker cluster role from all authenticated users and granting it to chosen service accounts or groups.

---

## 7. Laksh's Fix, Step by Step

1. **Rewrite the Dockerfile** on `ubi9/python-312` with group 0 permissions, port 8080 and `USER 1001`.
2. **Test locally** with `podman build` and `podman run --user 1000680000:0` to imitate the random user ID.
3. **Create a builders image stream** so the base image tag is shared and patched in one place.
4. **Write the BuildConfig** with `type: Docker`, the `from` override, `APP_VERSION` as a build argument and the ImageChange trigger.
5. **Remove registry push rights** from developer laptops so the cluster is the only place images come from.
6. **Point the Deployment** at the image stream tag with an image trigger so new builds roll out.

The next release went out from a Git push. The image was built on an x86 node in 3 minutes 10 seconds, the pod ran as a random user ID and wrote logs without complaint, and no laptop was involved. When the UBI Python image got a security update a month later, payouts-api rebuilt and rolled out by itself.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: OpenShift 4 builds Dockerfiles with Buildah; no Docker daemon is needed or present.
- Reality: a Dockerfile that runs as root usually needs small changes to run under restricted-v2.
- Reality: with from and an ImageChange trigger, Docker builds also rebuild on base updates.
- Reality: the same Dockerfile can still be built locally with Podman for testing.

**❌ Cons**

- Myth: Docker builds need Docker installed on the cluster nodes.
- Myth: any image from Docker Hub runs on OpenShift unchanged.
- Myth: only S2I builds get automatic base image patching.
- Myth: once you use the Docker strategy you cannot build the image anywhere else.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Directories owned by root only | Permission denied under the random user ID | chown 1001:0 and chmod g=u on writable paths |
| Listening on port 80 | Binding can fail without extra privileges | Use 8080 or another port above 1024 |
| COPY . . before installing dependencies | Every code change reinstalls all packages | Copy the dependency file first, then the code |
| Passing tokens as buildArgs | Values can be read from the image history | Use build volumes or build secrets |
| Building on laptops and pushing | Wrong architecture and untraceable images | Build in the cluster from Git |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does OpenShift build a Dockerfile? | Docker strategy BuildConfig, build pod with Buildah, push to image stream |
| Why does my Docker Hub image fail on OpenShift? | restricted-v2 SCC, random UID in group 0, root owned paths, low ports |
| What does dockerStrategy.from do? | Overrides the FROM image, the last one in multi stage files |
| Docker strategy or S2I? | Control and system packages versus standard apps with less to maintain |
| How do you restrict the Docker strategy? | Remove system:build-strategy-docker from all users, grant it selectively |

#### A weak answer and a strong one

> OpenShift can build Docker images using a Dockerfile, like docker build.

> A Docker strategy BuildConfig runs my Dockerfile in a build pod with Buildah and pushes the result to an image stream. I write the Dockerfile for the restricted-v2 SCC: UBI base, files owned by group 0 with g=u, port 8080, numeric USER. I set dockerStrategy.from to a shared base image stream with an ImageChange trigger, so base patches rebuild the app. At my last company that ended laptop builds, including one arm64 image that had broken payouts.

The strong answer covers the mechanism, the security model and a real failure it prevented. That mix is what interviewers listen for.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 30 minutes.

- **Break it:** build a small Python app with the root style Dockerfile from section 3 using `oc new-build --strategy=docker --binary`, deploy it with `oc new-app payouts-api` and read the permission error in `oc logs`.
- **Fix it:** switch to the UBI Dockerfile, run `oc start-build payouts-api --from-dir=. --follow` again and watch the pod start.
- **Count the steps:** compare your Dockerfile's instruction count with the STEP numbers in the log and find the extra steps OpenShift added.
- **Try buildArgs:** `oc start-build payouts-api --from-dir=. --build-arg=APP_VERSION=1.0.1 --follow`, then check the value with `oc rsh deploy/payouts-api env`.

---

## 11. Key Takeaways

- The Docker strategy builds your own Dockerfile inside the cluster with Buildah and pushes to an image stream.
- Dockerfiles for OpenShift should use group 0 permissions, a numeric non root USER and a port above 1024.
- `dockerStrategy.from` overrides the base image, and with an ImageChange trigger it brings automatic patching.
- buildArgs fill ARG values; use build volumes or secrets for anything sensitive.
- Pick Docker for control and system packages, S2I for standard apps with less to maintain.
- Next up is **Custom builds**, which shows how to run your own builder image with full control over the build process when neither S2I nor Docker fits.
