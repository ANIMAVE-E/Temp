# Tag Docker Images

*CI/CD › Docker in CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-tag-docker-images

Samar ran the platform team at an edtech startup in Noida that hosted board exam results for coaching institutes. The `results-api` service ran on an Amazon EKS cluster, and its CI job pushed every build to Amazon ECR with exactly one tag: `prod`. The Deployment in Kubernetes pointed at `results-api:prod`. Simple, everyone agreed.

On result day, traffic jumped from 2,000 to 40,000 requests a minute, and the cluster autoscaler added five fresh nodes. The three old nodes already had an older `prod` image cached and kept running it. The five new nodes pulled the latest `prod`, which had a new response format. For 50 minutes about 18% of students saw an error page, depending on which pod answered. Nobody could even say which code was running, because every pod reported the same image name. Samar realised the problem was not Kubernetes or ECR. It was one word doing the job of a version.

![Map of this topic. In the centre is Tag Docker Images. Around it are six parts: what a tag is, a movable name. Image references, made of registry, repository and tag. Tag commands, docker tag and build with -t. Tagging strategy using SHA, SemVer and branch tags. Tags in CI with docker metadata-action. And interview questions, what they really ask.](../images/ci-cd-tag-docker-images/1796034539779-30218548.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Tag Really Is

> 💡 **In one line**
> 
> A Docker image tag is a human readable name inside a repository that points to one image manifest digest; the name can be moved to a different image later, so tags are labels you choose, while the digest is the image's true identity.

In the last topic you built an image. Building gives you a local image ID. Tagging gives it names that people and pipelines can use, such as `results-api:1.8.0`. One image can carry many tags, and tags cost nothing, because they are only pointers.

The catch is that most registries let you move a tag. Push a new image as `prod` and the old image loses that name. Anything that cached the old one, like Samar's three nodes, has no idea. That is why this topic is really about choosing tags that tell the truth.

> A tag is a promise you make about an image. Make promises you can keep.

---

## 2. Anatomy of an Image Reference

Every image reference has up to five parts. Docker fills in defaults for the parts you leave out, which surprises many beginners.

![Parts of an image reference in two rows. Top row: the registry host, ECR in ap-south-1, then the repository results-api, then the tag 1.8.0, a movable name, shown in yellow. The tag points down to the second row: the manifest digest sha256:3030b29a, shown in black, which points to the layers and config, the actual bytes.](../images/ci-cd-tag-docker-images/1796034540501-628902514.png)

*The tag is a pointer. The digest is what actually gets pulled.*

| Part | Example | If you leave it out |
|---|---|---|
| Registry host | 123456789012.dkr.ecr.ap-south-1.amazonaws.com | Docker Hub, docker.io |
| Namespace | library, or a team name on Docker Hub | library for official Docker Hub images |
| Repository | results-api | Required |
| Tag | :1.8.0 | latest |
| Digest | @sha256:3030b29a... | Resolved from the tag at pull time |

So `docker pull nginx` really means `docker.io/library/nginx:latest`. Tags may use letters, digits, underscores, periods and dashes, up to 128 characters, and cannot start with a period or dash. Repository names must be lowercase.

---

## 3. The Tagging Commands

#### Give several tags at build time

```bash
docker build -t results-api:ci -t results-api:sha-4e1d9a2 .
```

*Every -t adds another name to the same image. No extra build happens.*

#### Add a registry tag to an existing image

```bash
docker tag results-api:sha-4e1d9a2 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:sha-4e1d9a2
docker image ls --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}' | grep results-api
```

*`docker tag SOURCE TARGET` creates a new name. It never copies layers.*

```plaintext
123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api   sha-4e1d9a2   daa0ff010342
results-api                                                 ci            daa0ff010342
results-api                                                 sha-4e1d9a2   daa0ff010342
```

*Output on a CI runner with Docker Engine; your IDs will differ. Same IMAGE ID on every line: three names, one image.*

#### What an invalid tag looks like

```bash
docker tag results-api:ci results-api:1.8.0+4e1d9a2
```

```plaintext
Error parsing reference: "results-api:1.8.0+4e1d9a2" is not a valid repository/tag: invalid reference format
```

*The plus sign from SemVer build metadata is not allowed in a tag. Use 1.8.0-4e1d9a2 or a separate sha tag.*

> **Note**
> 
> Removing a tag with `docker rmi results-api:ci` only deletes that name while other tags still point at the image. The layers go away only when the last tag is gone and no container uses them.

---

## 4. Choosing a Tagging Strategy

Most teams give each image two kinds of tag: one that **never moves**, used for deploying, and a few that **do move**, used by humans to find things.

| Tag | Example | Moves? | Use it for |
|---|---|---|---|
| Commit SHA | sha-4e1d9a2 | Never | Deploys, rollbacks, tracing to code |
| Full SemVer | 1.8.0 | Never, once released | Releases other teams consume |
| Minor or major SemVer | 1.8 or 1 | Yes, to the newest patch | Users who accept patches automatically |
| Branch name | main | Yes, every merge | Dev and preview environments |
| latest | latest | Yes | Local experiments only |
| Environment name | prod, staging | Yes | Avoid; this was Samar's bug |

![One image with several tags. Three tags sit in a row: sha-4e1d9a2, which never moves, in yellow. 1.8.0, the release tag, locked. And 1.8, which will move to 1.8.1 later. All three arrows point to one image digest, sha256:3030b29a, shown in black.](../images/ci-cd-tag-docker-images/1796034541165-459300377.png)

*Three names, one image. Only the floating tag will ever point somewhere else.*

Environment tags like `prod` feel natural but are the most dangerous. They hide which version is running, and with the default `imagePullPolicy: IfNotPresent` for non latest tags, Kubernetes nodes happily keep an old cached copy.

---

## 5. Tagging Images in CI With metadata-action

Writing tag logic in shell gets messy fast. Docker's official `docker/metadata-action` computes tags and OCI labels from the Git event. Here is the workflow Samar's team adopted.

```yaml
name: image
on:
  push:
    branches: [main]
    tags: ["v*.*.*"]

jobs:
  image:
    runs-on: ubuntu-24.04
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-ecr-push
          aws-region: ap-south-1
      - uses: aws-actions/amazon-ecr-login@v2
      - uses: docker/setup-buildx-action@v3
      - id: meta
        uses: docker/metadata-action@v5
        with:
          images: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api
          flavor: latest=false
          tags: |
            type=sha,prefix=sha-,format=short
            type=ref,event=branch
            type=semver,pattern={{version}}
            type=semver,pattern={{major}}.{{minor}}
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
```

*.github/workflows/image.yml. The login steps are covered properly in the next topic.*

- **type=sha:** always adds `sha-4e1d9a2`, the short commit SHA. This is the tag deploys use.
- **type=ref,event=branch:** adds `main` on pushes to main.
- **type=semver:** only fires on a Git tag like `v1.8.0`, producing `1.8.0` and `1.8`.
- **flavor: latest=false:** stops the action adding `latest` automatically on release tags.
- **labels:** adds OCI labels such as `org.opencontainers.image.revision` and `org.opencontainers.image.version`, so the image itself records where it came from.

For a push to main at commit `4e1d9a2`, the action outputs these tags:

```plaintext
123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:sha-4e1d9a2
123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:main
```

*From the log of the metadata-action step.*

---

## 6. Retagging Without Rebuilding, and Locking Tags

Building again for a release creates new bytes, even from the same commit. The safer habit is to promote the image you already tested by adding a release tag to it. `crane`, a small open source registry CLI from Google's go-containerregistry project, does this inside the registry without pulling any layers. It reuses your `docker login` credentials.

```bash
REPO=123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api
crane tag "$REPO:sha-4e1d9a2" 1.8.0
crane digest "$REPO:sha-4e1d9a2"
crane digest "$REPO:1.8.0"
```

*Point 1.8.0 at the exact image that passed staging, then confirm its digest.*

```plaintext
sha256:3030b29a16bb5887c1041015d166271fc2ee0ae356fcaa300e1c3c7d524f6b76
sha256:3030b29a16bb5887c1041015d166271fc2ee0ae356fcaa300e1c3c7d524f6b76
```

*Both tags print the same digest, proving no rebuild happened. Your digest will differ.*

Then make release tags impossible to move. In Amazon ECR, set the repository's tag mutability to immutable with `aws ecr put-image-tag-mutability --repository-name results-api --image-tag-mutability IMMUTABLE`. Pushing an existing tag then fails instead of silently replacing it. ECR can also exclude chosen tag patterns from that rule if you still want a floating tag like `main`. Artifact Registry and Harbor offer similar immutable tag settings.

Finally, deploy only with a tag that never moves:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 8
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      containers:
        - name: results-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:1.8.0
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
```

*With an immutable tag, IfNotPresent is safe: a cached 1.8.0 is always the real 1.8.0.*

---

## 7. Samar's Result Day, Replayed Properly

1. **Every build gets a SHA tag:** CI pushes `sha-4e1d9a2` and `main`. The `prod` tag is deleted from the pipeline for good.
2. **Staging tests the SHA image:** staging deploys `sha-4e1d9a2` and runs smoke tests.
3. **Promote, do not rebuild:** `crane tag` adds `1.8.0` to that exact image.
4. **ECR blocks reuse:** the repository is immutable, so `1.8.0` can never point anywhere else.
5. **Deploy the version:** the Deployment says `results-api:1.8.0`; old and new nodes pull the same digest.
6. **Check what runs:** `kubectl get pods -n exams -o jsonpath='{.items[*].status.containerStatuses[*].imageID}'` shows one digest for all pods.

On the next result day the autoscaler added seven nodes. Every pod ran the same digest, error rates stayed under 0.2%, and when a bug did show up later, rolling back was a one line change from `1.8.1` to `1.8.0`.

> 💡 **What changed**
> 
> The registry, the cluster and the Dockerfile stayed the same. Samar stopped using one moving word as a version, gave every image a tag that never moves, promoted tested images instead of rebuilding them, and let ECR enforce the rule.

---

## 8. Common Myths

**✅ Pros**

- Reality: latest is just the default tag name; it is not automatically the newest image.
- Reality: tags in most registries can be overwritten unless you enable immutability.
- Reality: adding a tag is a pointer change and costs no storage.
- Reality: two images built from one commit can differ; promote the tested digest instead.

**❌ Cons**

- Myth: latest always means the most recent build.
- Myth: once pushed, a tag always points to the same image.
- Myth: every extra tag stores another copy of the image.
- Myth: rebuilding the same commit for production gives the same image.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying with prod or latest | Nodes run different cached images | Deploy a SHA or full SemVer tag |
| Rebuilding for each environment | Production runs bytes nobody tested | Retag the tested image with crane tag |
| Using + in a tag | invalid reference format error | Use a dash or a separate sha tag |
| Leaving tags mutable | A push silently replaces a release | Turn on tag immutability for release repos |
| Forgetting the registry host | docker push tries Docker Hub | Tag with the full registry path |
| Uppercase repository names | Docker rejects the reference | Keep repository names lowercase |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Tag versus digest? | Tag is a movable name; digest is the content hash and never changes |
| Why avoid latest in production? | Not ordered, mutable, hides the running version, pull policy surprises |
| What tags does your CI create? | SHA tag always, branch tag, SemVer tags on release, no latest |
| How do you promote an image? | Retag the tested digest with crane or a registry API instead of rebuilding |
| How do you stop tags being overwritten? | Registry tag immutability, such as ECR IMMUTABLE |

#### A weak answer and a strong one

> We tag our images with latest and the environment name, so prod always gets the newest image.

> Every build gets a sha tag from metadata-action, and main gets a branch tag. When the sha image passes staging, we add the SemVer tag with crane tag, so production runs the same digest we tested. ECR is set to immutable, and Deployments use the full version tag. After we dropped our prod tag, mixed versions after autoscaling stopped completely.

---

## 11. Try This Today

Everything here runs on a laptop with Docker Desktop or Docker Engine, plus a free Docker Hub account for the last step.

- **Pull and inspect:** `docker pull alpine:3.20`, then `docker image ls alpine` and note the image ID.
- **Add tags:** `docker tag alpine:3.20 mylab/alpine:test` and `docker tag alpine:3.20 mylab/alpine:sha-demo`. List again and see one ID with three names.
- **Break it:** try `docker tag alpine:3.20 mylab/alpine:1.0+abc` and read the error.
- **Remove a name:** `docker rmi mylab/alpine:test` and confirm the other tags survive.
- **Registry side:** log in to Docker Hub, push `YOURNAME/alpine:sha-demo`, install crane, then run `crane tag YOURNAME/alpine:sha-demo 1.0.0` and compare both tags with `crane digest`.

---

## 12. Key Takeaways

- A tag is a movable name that points to a manifest digest; the digest is the real identity.
- Missing parts of a reference default to docker.io, library and latest.
- Give every image a tag that never moves, such as a SHA or full SemVer, and deploy with that.
- Use metadata-action in CI and promote tested images by retagging, not rebuilding.
- Turn on tag immutability so a release tag can never be overwritten.
- Next up is **Push Images**, which covers logging in to registries safely and sending your tagged images to them from CI.
