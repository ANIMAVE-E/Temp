# Immutable Artifacts

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-immutable-artifacts

Dhruv was a platform engineer at a motor insurance startup in Chennai. Customers photograph a dented car in the app, and the `claims-api` service, running as six pods on Amazon EKS in the Mumbai region, returns a repair estimate in seconds. On Thursday evening, after QA signed off on staging, version 2.8.0 went to production. Everything looked fine.

On Friday at 9 AM a developer found a small rounding issue, fixed it on a laptop, rebuilt the image and pushed it to Amazon ECR with the same tag, `2.8.0`, "because it is the same release". Nobody redeployed. But at 1 PM the cluster autoscaler added two nodes for the lunch rush, and the pods scheduled there pulled `2.8.0` fresh. For the next three hours about one estimate in three came out different, some by up to ₹1,200, and 2,100 customers saw numbers that support could not explain.

It took Dhruv four hours to find the cause, because every dashboard said the same thing: all pods are running 2.8.0. They were. There were just two different 2.8.0s. This lesson is about making that impossible.

![Map of this topic. A black header node says Immutable Artifacts and points to six parts. Never change, what immutable means. Tags vs digests, names move and hashes stay. Promote, not rebuild, same bytes everywhere. Digest pipeline, from build to deploy. Registry rules, block tag overwrites. Dhruv's mixed pods, one tag and two builds.](../images/ci-cd-immutable-artifacts/1796025816223-410551144.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Immutable Artifact Is

> 💡 **In one line**
> 
> An immutable artifact is a build output, such as a container image, JAR or package, that is built once, given an identity that can never point to different content, and then deployed unchanged to every environment; any fix produces a new artifact with a new version.

Three promises come with it:

- **Built once:** CI builds the artifact a single time from a known commit. No environment gets its own rebuild.
- **Never modified:** nobody patches it, retags it over an old one, or edits files inside a running container to "fix" it.
- **Traceable:** from any running pod you can get back to the exact artifact, and from the artifact back to the commit and pipeline run that made it.

If any of these breaks, a version number stops meaning anything. "We tested 2.8.0" and "production runs 2.8.0" might be talking about different code, which is exactly what happened to Dhruv.

---

## 2. Tags vs Digests

A container image tag like `2.8.0` or `latest` is a name that points to an image. By default, most registries let you move that name to a different image with one push. A **digest** is different: it is the SHA-256 hash of the image manifest, so it is calculated from the content itself. Change one byte and the digest changes.

```bash
docker buildx imagetools inspect 111122223333.dkr.ecr.ap-south-1.amazonaws.com/claims-api:2.8.0
```

*Asks the registry what the tag points to right now, without pulling the image.*

Run on Friday afternoon, after the overwrite, the output started like this (output trimmed):

```plaintext
Name:      111122223333.dkr.ecr.ap-south-1.amazonaws.com/claims-api:2.8.0
MediaType: application/vnd.oci.image.index.v1+json
Digest:    sha256:54884da85faa49614bf13694919eaa41fa0f1c649236c5cfdb6da64f22e137e3

Manifests:
  Name:        111122223333.dkr.ecr.ap-south-1.amazonaws.com/claims-api:2.8.0@sha256:1b0e...
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    linux/amd64
```

Thursday's deploy log had recorded a different digest, `sha256:d70bb7da...`. Same tag, two images. And this is why the cluster ran both:

![How an overwritten tag produces mixed pods, from top to bottom. A black node says tag 2.8.0 was overwritten and now points to sha256:5488. It leads to two white nodes side by side: an old node with the image cached keeps running sha256:d70b, and a new node from the autoscaler pulls fresh and gets sha256:5488. Both lead to a yellow node: mixed pods, one tag and two behaviours.](../images/ci-cd-immutable-artifacts/1796025818031-631565612.png)

*With a moved tag, which code a pod runs depends on which node it landed on.*

For any tag other than `latest`, Kubernetes defaults to `imagePullPolicy: IfNotPresent`. A node that already has `claims-api:2.8.0` never asks the registry again, while a brand new node pulls whatever the tag points to now.

|  | Tag | Digest |
|---|---|---|
| Example | claims-api:2.8.0 | claims-api@sha256:d70bb7da... |
| Who sets it | You, at push time | Calculated from the content |
| Can it move? | Yes, unless the registry blocks it | No, different content gives a different digest |
| Good for | Humans reading versions | Deploys, audits and rollbacks |

---

## 3. Build Once, Promote Everywhere

The second half of immutability is about environments. Many teams build a separate image for staging and for production, often with `--build-arg ENV=prod`. Then the image that passed QA is not the image that goes live, even if both came from the same commit. Dependencies resolved a day later, a base image updated overnight, or a build flag differs.

The fix is to build one artifact and keep everything that differs between environments outside it: database URLs, feature flags and log levels come from environment variables, ConfigMaps and a secrets manager at deploy time.

![Build once and promote, from top to bottom. A black node says build once in CI from commit 9e41c2a. A yellow node says push to the registry with digest sha256:f8cb. Then three white nodes in a row: staging runs the same digest, QA signs off on these exact bytes, and production runs the same digest. A final black node says what was tested is what runs.](../images/ci-cd-immutable-artifacts/1796025816978-563886568.png)

*Configuration changes per environment. The artifact never does.*

> **Note**
> 
> Promotion means moving a reference, not rebuilding. You can add a new tag such as `prod-2026-11-28` to an existing digest for humans, but the deploy itself should name the digest.

---

## 4. A Pipeline That Carries the Digest

Here is the GitHub Actions workflow Dhruv ended up with. The build job pushes once, tagged with the commit SHA, and exposes the digest as a job output. Both deploy jobs use that digest, never a tag. Cluster login steps are left out to keep the focus on the artifact.

```yaml
name: release

on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write

env:
  REGISTRY: 111122223333.dkr.ecr.ap-south-1.amazonaws.com
  IMAGE: claims-api

jobs:
  build:
    runs-on: ubuntu-24.04
    outputs:
      digest: ${{ steps.push.outputs.digest }}
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-ecr-push
          aws-region: ap-south-1
      - uses: aws-actions/amazon-ecr-login@v2
      - uses: docker/setup-buildx-action@v3
      - id: push
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ${{ env.REGISTRY }}/${{ env.IMAGE }}:${{ github.sha }}

  deploy-staging:
    needs: build
    runs-on: ubuntu-24.04
    environment: staging
    steps:
      - run: kubectl -n claims set image deployment/claims-api app="$REGISTRY/$IMAGE@$DIGEST"
        env:
          DIGEST: ${{ needs.build.outputs.digest }}

  deploy-production:
    needs: [build, deploy-staging]
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - run: kubectl -n claims set image deployment/claims-api app="$REGISTRY/$IMAGE@$DIGEST"
        env:
          DIGEST: ${{ needs.build.outputs.digest }}
```

*`id-token: write` lets the job get short lived AWS credentials through OIDC. The `production` environment can require a manual approval in GitHub.*

If you keep manifests in Git for GitOps, the same idea applies: the image line holds the digest.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 6
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: app
          image: 111122223333.dkr.ecr.ap-south-1.amazonaws.com/claims-api@sha256:f8cb27430b216d7523b509eccec6d3483a92c53ee03a16347d3af05dff4ae56b
          envFrom:
            - configMapRef:
                name: claims-api-config
          ports:
            - containerPort: 8080
```

*Every node pulls exactly these bytes. Config comes from a ConfigMap, so the same image serves staging and production.*

To check what is really running, ask each pod for its image ID, which includes the digest.

```bash
kubectl -n claims get pods -l app=claims-api \
  -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.containerStatuses[0].imageID}{"\n"}{end}'
```

On the Friday of the incident, this command would have shown the problem in seconds (output shortened):

```plaintext
claims-api-6b7d9f8c5-2xkqp   .../claims-api@sha256:d70bb7dae842c7b2...
claims-api-6b7d9f8c5-8mwzt   .../claims-api@sha256:d70bb7dae842c7b2...
claims-api-6b7d9f8c5-c4rjn   .../claims-api@sha256:d70bb7dae842c7b2...
claims-api-6b7d9f8c5-hq7tv   .../claims-api@sha256:d70bb7dae842c7b2...
claims-api-6b7d9f8c5-p9lzd   .../claims-api@sha256:54884da85faa4961...
claims-api-6b7d9f8c5-w5ngx   .../claims-api@sha256:54884da85faa4961...
```

---

## 5. Make the Registry Enforce It

Discipline fails at 9 AM on a Friday. The registry should refuse to move a tag at all. On Amazon ECR it is one setting per repository.

```bash
aws ecr put-image-tag-mutability \
  --repository-name claims-api \
  --image-tag-mutability IMMUTABLE \
  --region ap-south-1
```

*After this, pushing an existing tag again is rejected.*

The developer's Friday push would then have failed with a message like this from ECR:

```plaintext
tag invalid: The image tag '2.8.0' already exists in the 'claims-api' repository and cannot be overwritten because the repository is immutable.
```

| Artifact store | How to stop overwrites |
|---|---|
| Amazon ECR | Tag immutability set to IMMUTABLE on the repository |
| Google Artifact Registry | Immutable tags option on a Docker repository (--immutable-tags) |
| Azure Container Registry | Lock an image with az acr repository update --write-enabled false |
| Harbor | Tag immutability rules per project |
| npm registry | A published version number can never be reused |
| Maven Central, Nexus or Artifactory release repos | Redeploy of an existing release version is blocked |

Signing makes this stronger. Tools like Cosign from the Sigstore project sign an image by digest, and a Kubernetes admission policy can refuse any image that is not signed by your pipeline. That stops a laptop build from ever reaching the cluster.

---

## 6. Dhruv's Fix

Dhruv rolled production back to the digest recorded in Thursday's deploy log, which stopped the wrong estimates within ten minutes. Then came the real fix, done the following week:

1. **Turned on tag immutability** for every ECR repository with one loop over `aws ecr describe-repositories`.
2. **Removed push rights from humans**: only the CI role can push to ECR now.
3. **Tagged builds with the commit SHA** and added release tags only through the pipeline.
4. **Deployed by digest** in both environments, using the build job's output.
5. **Moved environment settings** into ConfigMaps and AWS Secrets Manager, so one image serves both.
6. **Added the pod digest check** to the on call runbook.

The rounding fix shipped properly as 2.8.1 on Monday, through staging, with its own new digest. When support asked which version a customer had seen, Dhruv could answer with a digest, a commit and a pipeline run.

> 💡 **Why it works**
> 
> Immutability turns a version into a fact. If production and staging show the same digest, they run the same bytes, no matter which node, which day or who asks. Debugging starts from certainty instead of guesswork.

---

## 7. Common Myths

**✅ Pros**

- Reality: a tag is just a pointer, and only a digest guarantees content.
- Reality: rebuilding the same commit can give different bytes because dependencies and base images move.
- Reality: a hotfix is a new version, which takes minutes with a fast pipeline.
- Reality: one image can serve every environment when config is injected at deploy time.

**❌ Cons**

- Myth: a version tag like 2.8.0 always means the same image.
- Myth: building from the same commit always gives the same artifact.
- Myth: overwriting a tag is fine for a tiny urgent fix.
- Myth: production needs its own build with production settings baked in.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying latest | Nobody knows which build is running | Deploy by digest from the pipeline |
| Rebuilding per environment | Tested image is not the live image | Build once, inject config at deploy |
| Mutable tags in the registry | A push silently replaces a release | Turn on tag immutability |
| Humans pushing from laptops | Unreviewed builds reach production | Only the CI role can push |
| Not recording digests | Rollback target is a guess | Log the digest of every deploy |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an immutable artifact? | Built once, never changed, identified by content, fixes become new versions |
| Tag vs digest? | Tag is a movable pointer; digest is a SHA-256 of the manifest and cannot move |
| Why not rebuild for production? | Different bytes from moving dependencies; tested artifact must be the deployed one |
| How do you enforce it? | Registry tag immutability, CI only push rights, deploy by digest, signing |
| Pods show the same tag but behave differently. Why? | Tag overwritten plus IfNotPresent pull policy; check imageID digests |

#### A weak answer and a strong one

> Immutable means we do not change the server after deploying, we just redeploy the image.

> It means the build output is created once and never changes. Our pipeline builds one image per commit, pushes it to ECR with tag immutability on, and deploys the digest from the build job to staging and then production, with config from ConfigMaps and Secrets Manager. I once traced mixed behaviour across pods to an overwritten tag by comparing imageID digests, and that is why we deploy by digest now.

The weak answer confuses immutable artifacts with immutable servers. The strong one covers build once, digests, registry enforcement and a real incident.

---

## 10. Try This Today

Everything here runs locally with Docker and takes about 20 minutes.

- **Start a local registry:** `docker run -d -p 5000:5000 --name registry registry:3`.
- **Push a tag:** build any small image, tag it `localhost:5000/demo:1.0.0`, push it, and note the digest that `docker push` prints.
- **Overwrite it:** change one line, rebuild with the same tag, push again, and compare the new digest with `docker buildx imagetools inspect localhost:5000/demo:1.0.0`.
- **Pull by digest:** run `docker pull localhost:5000/demo@sha256:...` with the first digest and see that the old image is still reachable by its hash.

---

## 11. Key Takeaways

- An immutable artifact is built once, never modified, and every fix becomes a new artifact.
- Tags are movable pointers; digests are content hashes and are what deploys should use.
- Build once and promote the same digest through every environment, with config injected at deploy time.
- Let the registry enforce it with tag immutability, and let only CI push.
- Check running pods with their imageID digest when behaviour does not match the version.
- Next up is **Versioning**, which covers how to name each new immutable artifact so people and tools can tell releases apart.
