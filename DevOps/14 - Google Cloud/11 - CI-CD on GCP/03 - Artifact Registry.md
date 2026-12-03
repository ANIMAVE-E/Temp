# Artifact Registry

*Google Cloud › CI/CD on GCP*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-artifact-registry

Ahana was the platform engineer at an online exam platform in Pune. Every Sunday at 9 AM about 45,000 students sat a national level mock test, and the GKE cluster in Mumbai scaled from 12 nodes to 40 in the first ten minutes. The app images lived in a paid Docker Hub account, and every base image came straight from Docker Hub too. All 40 nodes reached the internet through one Cloud NAT gateway, so to Docker Hub they looked like a single busy client.

One Sunday the scale out hit Docker Hub's pull rate limit. New nodes came up, tried to pull `exam-api` and `node:22-slim`, and got `toomanyrequests`. Twenty two nodes sat with pods in `ImagePullBackOff` for 17 minutes while students stared at a loading spinner. The same week finance asked why the team was paying for 410 GB of image storage when only a handful of versions were ever deployed. Ahana's answer to both problems was one service: Artifact Registry.

![Map of this topic. A black header node, Artifact Registry, points to six parts. Repos and formats, Docker, npm, Maven and Python. Push and pull, the gcloud and docker commands. IAM roles, reader, writer and admin. Remote repos and cleanup, covering caching, cleanup policies and scanning. Ahana's fix, the 9 AM mock test. And interview questions, what they really ask.](../images/gcp-artifact-registry/1796027093643-938722699.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Artifact Registry Is

> 💡 **In one line**
> 
> Artifact Registry is Google Cloud's managed, private store for build outputs such as container images and language packages, organised into regional repositories that you control with IAM and that GKE, Cloud Run and Cloud Build can reach directly.

Every CI/CD pipeline produces something: a Docker image, a JAR, an npm package, a Python wheel, a Debian package. That output is an **artifact**. It has to live somewhere safe between the build and the deploy, with a version, an owner and access rules. Artifact Registry is that place on Google Cloud.

It replaced the older Container Registry, which served images from `gcr.io` and stored them in Cloud Storage buckets. Container Registry has been retired, and Google now serves `gcr.io` addresses from Artifact Registry. If you see `gcr.io` paths in an old pipeline, plan to move them to `pkg.dev` paths in your own repositories.

> Build once, store it in one place, deploy the exact same artifact everywhere.

---

## 2. Formats, Modes and Repository Paths

A **repository** holds one format of artifact in one location. You pick the format when you create it, and you cannot change it later.

| Format | Typical content | Address pattern |
|---|---|---|
| Docker | Container images and Helm charts as OCI artifacts | asia-south1-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG |
| npm | Node.js packages | asia-south1-npm.pkg.dev/PROJECT/REPO/ |
| Maven | Java JARs and POMs | asia-south1-maven.pkg.dev/PROJECT/REPO |
| Python | Wheels and source packages for pip | asia-south1-python.pkg.dev/PROJECT/REPO/ |
| Apt and Yum | Debian and RPM packages for servers | Configured as a package source on the VM |
| Go and Generic | Go modules, or any file such as a zip | Pulled with gcloud or the Go tool |

Each repository also has a **mode**:

- **Standard:** you push your own artifacts here. This is where `exam-api` lives.
- **Remote:** a pull through cache for an upstream such as Docker Hub, Maven Central, npmjs or PyPI. The first pull fetches from upstream; later pulls come from your repository.
- **Virtual:** one address in front of several repositories, with a priority order, so developers configure only one source.

Location matters. Put the repository in the same region as the clusters that pull from it, for example `asia-south1` for Mumbai. Pulls are faster and you avoid cross region transfer charges.

---

## 3. Creating a Repository and Pushing an Image

Ahana started with one Docker repository for production images. The `--immutable-tags` flag stops anyone from pushing a different image over an existing tag such as `2.14.0`.

```bash
gcloud services enable artifactregistry.googleapis.com
gcloud artifacts repositories create exam-images \
  --repository-format=docker \
  --location=asia-south1 \
  --description="Production images for the exam platform" \
  --immutable-tags
gcloud artifacts repositories list --location=asia-south1
```

*Enable the API once per project, create the repository and list it.*

```plaintext
Listing items under project testhub-prod, location asia-south1.

REPOSITORY   FORMAT  MODE                 DESCRIPTION                              LOCATION     ENCRYPTION          SIZE (MB)
exam-images  DOCKER  STANDARD_REPOSITORY  Production images for the exam platform  asia-south1  Google-managed key  0
```

Docker needs credentials for the new hostname. `gcloud auth configure-docker` registers gcloud as a credential helper for that host only, so you never store a long lived password.

```bash
gcloud auth configure-docker asia-south1-docker.pkg.dev
docker build -t asia-south1-docker.pkg.dev/testhub-prod/exam-images/exam-api:2.14.0 .
docker push asia-south1-docker.pkg.dev/testhub-prod/exam-images/exam-api:2.14.0
```

```plaintext
Adding credentials for: asia-south1-docker.pkg.dev
After update, the following will be written to your Docker config file located at [/home/ahana/.docker/config.json]:
 {
  "credHelpers": {
    "asia-south1-docker.pkg.dev": "gcloud"
  }
}
...
2.14.0: digest: sha256:9f1c2e7a4b0d...e41 size: 1789
```

To see what is stored, list the images with their tags. On a real project the output looks like this; your digests and sizes will differ.

```bash
gcloud artifacts docker images list \
  asia-south1-docker.pkg.dev/testhub-prod/exam-images --include-tags
```

```plaintext
IMAGE                                                          DIGEST                   TAGS    CREATE_TIME          UPDATE_TIME          SIZE
asia-south1-docker.pkg.dev/testhub-prod/exam-images/exam-api  sha256:9f1c2e7a4b0d...  2.14.0  2026-11-12T10:21:44  2026-11-12T10:21:44  148203911
asia-south1-docker.pkg.dev/testhub-prod/exam-images/exam-api  sha256:41ab09c3d7e2...  2.13.4  2026-11-05T09:02:17  2026-11-05T09:02:17  147990342
```

> **Note**
> 
> A tag is a label that can move; a digest is the content hash and never changes. Production manifests that pin a digest, or a repository with immutable tags, guarantee that what you tested is what runs.

---

## 4. Who Can Pull and Push: IAM

Access is controlled with IAM roles, granted on the project or, better, on a single repository.

| Role | What it allows | Give it to |
|---|---|---|
| roles/artifactregistry.reader | Pull and list artifacts | GKE node and Cloud Run service accounts, developers |
| roles/artifactregistry.writer | Reader plus push new artifacts | The Cloud Build or CI service account |
| roles/artifactregistry.repoAdmin | Writer plus delete artifacts | The platform team for cleanup |
| roles/artifactregistry.admin | Create repositories and set IAM | A very small admin group |

```bash
gcloud artifacts repositories add-iam-policy-binding exam-images \
  --location=asia-south1 \
  --member="serviceAccount:gke-nodes@testhub-prod.iam.gserviceaccount.com" \
  --role="roles/artifactregistry.reader"
```

*Grant pull access on one repository to the service account the GKE nodes run as.*

![Who talks to the repository. Cloud Build, which builds and pushes with the writer role, and a developer laptop with the reader role, shown in grey, both point to the exam-images repository in asia-south1 with immutable tags, highlighted in yellow. From the repository, GKE nodes pull with the reader role and Cloud Run pulls at deploy time. The GKE nodes lead to the final black node, pods running with same region, fast pulls.](../images/gcp-artifact-registry/1796027094343-748899470.png)

*Only the pipeline can push. Everything that runs workloads can only pull.*

If a pod shows `ImagePullBackOff` with a `403 Forbidden` in `kubectl describe pod`, the node service account is almost always missing the reader role on that repository.

---

## 5. Remote and Virtual Repositories

Ahana's 9 AM outage was caused by base images coming straight from Docker Hub. A remote repository fixes that by caching upstream images inside your project.

```bash
gcloud artifacts repositories create dockerhub-cache \
  --repository-format=docker \
  --location=asia-south1 \
  --mode=remote-repository \
  --remote-docker-repo=DOCKER-HUB \
  --description="Cache of Docker Hub images"
```

Dockerfiles then change one line. Official Docker Hub images need the `library/` prefix in the path:

```dockerfile
FROM asia-south1-docker.pkg.dev/testhub-prod/dockerhub-cache/library/node:22-slim
```

![How a remote repository serves a pull. Top row: a new GKE node needs node:22-slim, it asks dockerhub-cache, the remote repo in Mumbai, which does a cache lookup by image digest. Both the repo and the lookup are yellow. Bottom row: on the first pull only, the image comes from Docker Hub, then it is stored in the repo and kept for reuse, and later pulls, the black final node, are served from asia-south1.](../images/gcp-artifact-registry/1796027094931-986370408.png)

*After the first pull, Docker Hub is out of the hot path.*

A **virtual repository** sits on top. Developers point npm or pip at one virtual address, and it searches your private standard repository first and the remote cache second. That ordering also blocks a classic dependency confusion attack, where someone publishes a public package with the same name as your internal one.

> 💡 **Why caching changes the incident**
> 
> On a big scale out, 40 nodes asking for the same base image now hit a repository in the same region as the cluster. Docker Hub sees one fetch per new digest, not one per node, so a rate limit cannot stop a Sunday exam again.

---

## 6. Cleanup Policies, Scanning and Cost

Storage is billed per GB per month after a small free amount, so 410 GB of forgotten images is real money every month. Cleanup policies delete old versions automatically. Keep rules always win over delete rules.

```json
[
  {
    "name": "delete-untagged-after-7-days",
    "action": {"type": "Delete"},
    "condition": {
      "tagState": "untagged",
      "olderThan": "7d"
    }
  },
  {
    "name": "delete-old-feature-builds",
    "action": {"type": "Delete"},
    "condition": {
      "tagState": "tagged",
      "tagPrefixes": ["pr-", "dev-"],
      "olderThan": "30d"
    }
  },
  {
    "name": "keep-last-15-versions",
    "action": {"type": "Keep"},
    "mostRecentVersions": {
      "keepCount": 15
    }
  }
]
```

*cleanup-policy.json: remove untagged layers after a week and pull request builds after a month, but always keep the 15 newest versions.*

```bash
gcloud artifacts repositories set-cleanup-policies exam-images \
  --location=asia-south1 \
  --policy=cleanup-policy.json \
  --dry-run
```

*Start in dry run mode, check what would be deleted in the audit logs, then run again with --no-dry-run.*

For security, enable the Container Scanning API. Artifact Analysis then scans Docker images when they are pushed and reports known CVEs in OS packages and supported language packages.

```bash
gcloud services enable containerscanning.googleapis.com
gcloud artifacts docker images describe \
  asia-south1-docker.pkg.dev/testhub-prod/exam-images/exam-api:2.14.0 \
  --show-package-vulnerability
```

| Cost lever | What to do |
|---|---|
| Storage | Cleanup policies, small base images, no duplicate tags |
| Network transfer | Keep the repository in the same region as GKE and Cloud Run |
| Scanning | Scan production repositories; skip throwaway test repositories |

---

## 7. Ahana's Fix, Step by Step

1. **Create repositories in Mumbai:** `exam-images` as standard with immutable tags, `dockerhub-cache` as remote.
2. **Update the pipeline:** Cloud Build tags every image with the commit SHA and pushes to `exam-images`.
3. **Switch base images:** every Dockerfile pulls `node:22-slim` through `dockerhub-cache`.
4. **Fix IAM:** reader on both repositories for the GKE node service account, writer only for the Cloud Build service account.
5. **Change manifests:** Deployments point to `asia-south1-docker.pkg.dev` paths.
6. **Turn on cleanup and scanning:** dry run for a week, then enforce.

```yaml
steps:
  - name: gcr.io/cloud-builders/docker
    args:
      - build
      - -t
      - asia-south1-docker.pkg.dev/$PROJECT_ID/exam-images/exam-api:$SHORT_SHA
      - .
images:
  - asia-south1-docker.pkg.dev/$PROJECT_ID/exam-images/exam-api:$SHORT_SHA
options:
  logging: CLOUD_LOGGING_ONLY
```

*cloudbuild.yaml: images listed under images: are pushed by Cloud Build after the steps succeed.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
spec:
  replicas: 6
  selector:
    matchLabels:
      app: exam-api
  template:
    metadata:
      labels:
        app: exam-api
    spec:
      containers:
        - name: exam-api
          image: asia-south1-docker.pkg.dev/testhub-prod/exam-images/exam-api:2.14.0
          ports:
            - containerPort: 8080
```

The next Sunday the cluster scaled from 12 to 41 nodes and every pod was running within four minutes. After the cleanup policy ran, storage dropped from 410 GB to 38 GB, and the team cancelled the paid Docker Hub plan.

---

## 8. Common Myths

**✅ Pros**

- Reality: Artifact Registry stores npm, Maven, Python, Apt, Yum, Go and generic artifacts too.
- Reality: a remote repository caches Docker Hub, so you keep public images without the rate limit pain.
- Reality: the gcloud credential helper gives short lived tokens; no password sits in config files.
- Reality: cleanup policies with a keep rule remove old versions while protecting recent ones.

**❌ Cons**

- Myth: Artifact Registry is only for Docker images.
- Myth: moving to a private registry means giving up public base images.
- Myth: you must store a registry password in every CI system.
- Myth: deleting old images is too risky, so storage just grows forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Repository in us-central1 for a Mumbai cluster | Slow pulls and cross region charges | Create the repository in the cluster's region |
| Deploying the latest tag | Nobody knows which build runs, rollbacks are guesswork | Tag with version or commit SHA, or pin the digest |
| Writer role for GKE nodes | A compromised node could overwrite images | Give runtime identities reader only |
| Cleanup without dry run | A rule deletes images that a rollback needs | Dry run first, always add a keep rule |
| Forgetting library/ for official images | Pulls of the remote repository fail with not found | Use dockerhub-cache/library/node:22-slim |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Artifact Registry vs Container Registry? | Many formats, regional repositories, repository level IAM; Container Registry is retired |
| What are remote and virtual repositories? | Pull through cache for upstreams, one address over several repositories |
| Pod shows ImagePullBackOff with 403. Why? | Node service account lacks artifactregistry.reader on the repository |
| How do you control storage cost? | Cleanup policies with keep rules, dry run, small base images |
| How do you guarantee the tested image runs in prod? | Immutable tags or digest pinning, build once and promote |

#### A weak answer and a strong one

> Artifact Registry is where we store Docker images on Google Cloud.

> Artifact Registry is GCP's private artifact store for images and packages, with regional repositories and IAM per repository. We push from Cloud Build with a writer service account and GKE nodes only get reader. We cache Docker Hub through a remote repository, which ended our pull rate limit failures during scale outs, and a cleanup policy with a keep rule cut our storage from 410 GB to 38 GB.

The strong answer shows least privilege, a real failure it prevented and numbers from actual use.

---

## 11. Try This Today

This fits inside the free tier, because the first 0.5 GB of storage each month is free.

- **Create:** a Docker repository in your nearest region using the Cloud Shell, where Docker and gcloud are already installed.
- **Push:** a tiny image: `docker pull busybox`, retag it to your repository path and push it.
- **Inspect:** run `gcloud artifacts docker images list` and note the digest.
- **Cache:** create a remote repository for Docker Hub and pull `library/alpine` through it.
- **Clean up:** delete both repositories with `gcloud artifacts repositories delete` when you are done.

---

## 12. Key Takeaways

- Artifact Registry is the managed home for images and packages on Google Cloud, replacing Container Registry.
- Repositories have a format, a region and a mode: standard, remote or virtual.
- Runtimes get reader, the pipeline gets writer, and IAM is best set per repository.
- Remote repositories cache Docker Hub and other upstreams and remove rate limit risk.
- Cleanup policies with keep rules and dry runs control storage cost safely.
- Next up is **Cloud Deploy**, which takes the images stored here and promotes them through dev, staging and production with approvals and rollbacks.
