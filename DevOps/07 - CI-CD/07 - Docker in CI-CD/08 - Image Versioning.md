# Image Versioning

*CI/CD › Docker in CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-image-versioning

Charvi was a platform engineer at a healthtech startup in Chennai whose app let patients book OPD slots at 9 partner hospitals. The `slot-service` image was tagged two ways: `latest` on every build, and `prod` when someone deployed. On a Thursday at 6:40 PM a release went out that double booked slots, and the hospitals started calling within minutes.

Rolling back should have taken two minutes. It took 52. The `prod` tag had already been moved to the bad image, so nobody knew which image had been running before. Charvi scrolled through 3,100 untagged images in Amazon ECR, matched push times against Slack messages, and finally found the right digest. That same week the finance team asked why the ECR bill showed 410 GB of storage for one service. Charvi realised the team did not have a versioning problem. It had no versioning at all.

![Map of this topic. In the centre is Image Versioning. Around it are six parts: kinds of tags, such as semver, SHA and latest. Tags versus digests, movable versus fixed. A working scheme using metadata-action in CI. Build once and promote, retag and never rebuild. Labels and cleanup, with OCI labels and lifecycle rules. And interview questions, what they really ask.](../images/ci-cd-image-versioning/1796034137688-117654486.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Versioning Means

> 💡 **In one line**
> 
> Image versioning is a deliberate scheme for naming every image you push, usually a commit SHA tag for every build and a semantic version tag for every release, backed by tag immutability, labels and cleanup rules, so you can always say exactly what is running and roll back to exactly what ran before.

Earlier topics in this module covered how to tag, push and pull. This topic is about policy: which tags you create, which ones may move, which ones a deploy is allowed to use, and how long you keep each image. It closes the Docker in CI/CD module because every deployment topic that follows depends on it.

> If you cannot answer "which image was running at 6 PM yesterday?" in one minute, your images are not versioned.

---

## 2. The Kinds of Tags You Will Meet

| Tag style | Example | Moves later? | Good for |
|---|---|---|---|
| Commit SHA | sha-3f9a1c2 | No, one per commit | Every build; traceability to source |
| Semantic version | 2.7.1 | No, if the repo is immutable | Releases humans talk about |
| Minor or major | 2.7 or 2 | Yes, follows the newest patch | Public images other teams consume |
| Branch or PR | main, pr-482 | Yes, every push | Preview environments only |
| Build number | main-1287 | No | Ordering builds when SHAs are not sortable |
| Calendar | 2026.11.26 | Depends on scheme | Apps released on a fixed rhythm |
| latest | latest | Yes, constantly | Local trials; never production |

Semantic versioning means MAJOR.MINOR.PATCH. Bump PATCH for a fix, MINOR for a new feature that does not break callers, and MAJOR for a breaking change. A commit SHA tag answers a different question: which exact source produced this image. Good schemes use both.

Pick a scheme by asking who reads the tag. Machines that deploy need something unique and fixed, so the SHA tag or the digest. Humans who approve releases, write changelogs and talk to support teams need a readable version like 2.7.1. Preview environments for pull requests can use moving branch tags, because nobody rolls back a preview.

---

## 3. Tags Move, Digests Do Not

A tag is a pointer that can be moved to a new manifest by any later push. A digest is the sha256 hash of the manifest itself, so it cannot change. You can protect tags in two ways.

- **Tag immutability:** the registry refuses to overwrite an existing tag. In ECR you turn it on per repository.
- **Deploy by digest:** the deploy step uses `slot-service@sha256:...`, so even a moved tag cannot change what runs.

```bash
aws ecr put-image-tag-mutability \
  --repository-name slot-service \
  --image-tag-mutability IMMUTABLE \
  --region ap-south-1
```

*Turns on tag immutability for the repository. Any push to an existing tag now fails.*

```plaintext
{
    "registryId": "123456789012",
    "repositoryName": "slot-service",
    "imageTagMutability": "IMMUTABLE"
}
```

> **Note**
> 
> Floating tags like latest, 2.7 or prod cannot live in an immutable repository, because they must move. For internal services, simply drop them and let the deploy config say which version runs.

Even when a deployment names a tag, Kubernetes records the digest each pod actually pulled. This is the fastest way to answer the question that cost Charvi 52 minutes: what exactly is running right now?

```bash
kubectl get pods -n booking -l app=slot-service \
  -o jsonpath='{range .items[*]}{.metadata.name}{"  "}{.status.containerStatuses[0].imageID}{"\n"}{end}'
```

*Prints each pod name with the digest of the image it is running.*

```plaintext
slot-service-6c8d9f7b4-2kq9x  123456789012.dkr.ecr.ap-south-1.amazonaws.com/slot-service@sha256:a17c4e92d0b8f53e6c21d7a094b8e3f15c6d2a9078e4b1c3f5d8e2a6b9c07d14
slot-service-6c8d9f7b4-7tmnp  123456789012.dkr.ecr.ap-south-1.amazonaws.com/slot-service@sha256:a17c4e92d0b8f53e6c21d7a094b8e3f15c6d2a9078e4b1c3f5d8e2a6b9c07d14
```

If two pods of the same Deployment show different digests, a mutable tag moved between their pulls. That is a sign your versioning still has a hole in it, and it is worth fixing before the next incident finds it for you.

---

## 4. A Working Scheme in GitHub Actions

The `docker/metadata-action` turns Git information into tags and OCI labels, so nobody hand writes tag strings in YAML. Charvi's build workflow runs on every merge to main and creates exactly one tag per commit.

```yaml
name: image
on:
  push:
    branches: [main]
permissions:
  id-token: write
  contents: read
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-ecr-push
          aws-region: ap-south-1
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - id: meta
        uses: docker/metadata-action@v5
        with:
          images: ${{ steps.ecr.outputs.registry }}/slot-service
          tags: |
            type=sha,prefix=sha-
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
```

*.github/workflows/image.yml*

- **type=sha,prefix=sha-:** creates a tag from the short commit SHA, for example `sha-3f9a1c2`.
- **labels:** adds OCI labels such as `org.opencontainers.image.revision` and `org.opencontainers.image.source`, so the image itself records where it came from.
- **no latest:** the workflow never creates a floating tag, which suits an immutable repository.

Anyone can read those labels from the image later. On a laptop with the image pulled, the output looks like this; values will differ:

```bash
docker image inspect --format '{{json .Config.Labels}}' 123456789012.dkr.ecr.ap-south-1.amazonaws.com/slot-service:sha-3f9a1c2 | jq
```

```plaintext
{
  "org.opencontainers.image.created": "2026-11-26T09:41:12.418Z",
  "org.opencontainers.image.description": "OPD slot booking service",
  "org.opencontainers.image.licenses": "",
  "org.opencontainers.image.revision": "3f9a1c2e8b7d40a6c5f19e2d3b8a7c6f0e1d4b92",
  "org.opencontainers.image.source": "https://github.com/acme-health/slot-service",
  "org.opencontainers.image.title": "slot-service",
  "org.opencontainers.image.url": "https://github.com/acme-health/slot-service",
  "org.opencontainers.image.version": "sha-3f9a1c2"
}
```

---

## 5. Build Once, Promote by Retagging

A common mistake is to rebuild the image when a release is tagged. The new build gets fresh layers, a new digest and possibly newer base packages, so production runs something staging never tested. The safer pattern is to build once on main and add the release tag to the image that already passed staging.

![Release flow in two rows. Top row: merge to main with commit 3f9a1c2, then build once and push sha-3f9a1c2, then staging, tested by digest. Bottom row: git tag v2.7.1 when the release is approved, then retag, highlighted in yellow, adding 2.7.1 to the same digest, then production runs the tested bytes, shown as the final outcome.](../images/ci-cd-image-versioning/1796034138590-616200846.png)

*The release tag is added to an image that already exists. Nothing is rebuilt.*

```bash
#!/usr/bin/env bash
set -euo pipefail

REPO="123456789012.dkr.ecr.ap-south-1.amazonaws.com/slot-service"
VERSION="${GITHUB_REF_NAME#v}"
SOURCE="${REPO}:sha-${GITHUB_SHA:0:7}"

if ! [[ "${VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "not a release tag: ${GITHUB_REF_NAME}" >&2
  exit 1
fi

docker buildx imagetools create --tag "${REPO}:${VERSION}" "${SOURCE}"
docker buildx imagetools inspect "${REPO}:${VERSION}"
```

*scripts/promote.sh. It strips the v from the Git tag, refuses anything that is not MAJOR.MINOR.PATCH, and adds the version tag to the existing image inside the registry without pulling it.*

```yaml
name: release
on:
  push:
    tags: ['v*.*.*']
permissions:
  id-token: write
  contents: read
jobs:
  promote:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-ecr-push
          aws-region: ap-south-1
      - uses: aws-actions/amazon-ecr-login@v2
      - uses: docker/setup-buildx-action@v3
      - run: ./scripts/promote.sh
```

*.github/workflows/release.yml. The IAM role's trust policy must also allow refs/tags/v* for this to work.*

The inspect output shows the same digest that staging tested. The second entry is the build attestation that BuildKit attaches by default, which is why it shows `unknown/unknown`.

```plaintext
Name:      123456789012.dkr.ecr.ap-south-1.amazonaws.com/slot-service:2.7.1
MediaType: application/vnd.oci.image.index.v1+json
Digest:    sha256:a17c4e92d0b8f53e6c21d7a094b8e3f15c6d2a9078e4b1c3f5d8e2a6b9c07d14

Manifests:
  Name:        123456789012.dkr.ecr.ap-south-1.amazonaws.com/slot-service:2.7.1@sha256:6e02b9f4c1d8a75e3b20f6c9d184a7e5b3c0f2d9186a4e7c5b2d0f3a9e8c61b5
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    linux/amd64

  Name:        123456789012.dkr.ecr.ap-south-1.amazonaws.com/slot-service:2.7.1@sha256:0c9d3e5a7b1f48c2e6d0a9b3f7c51e8d2a4b6f0c3e9d1a5b7c8e2f4a6d0b9c3e
  MediaType:   application/vnd.oci.image.manifest.v1+json
  Platform:    unknown/unknown
  Annotations:
    vnd.docker.reference.digest: sha256:6e02b9f4c1d8a75e3b20f6c9d184a7e5b3c0f2d9186a4e7c5b2d0f3a9e8c61b5
    vnd.docker.reference.type:   attestation-manifest
```

---

## 6. Cleaning Up Old Images Safely

Every commit adds an image, so a busy repository grows fast. ECR lifecycle policies expire images by rules, checked in priority order. An image matched by a higher priority rule can never be expired by a lower one, and Charvi used that to protect releases.

![ECR lifecycle evaluation in two rows. Top row: the ECR lifecycle run reads rules in priority order, then rule 1, highlighted in yellow, protects release tags, then rule 2 expires untagged images older than 7 days. Bottom row: rule 3 expires sha tagged images beyond the newest 100, then the result is a small repository with every release kept, shown as the final outcome.](../images/ci-cd-image-versioning/1796034139300-180663904.png)

*Rule order matters. The release rule comes first so later rules cannot touch release images.*

```json
{
  "rules": [
    {
      "rulePriority": 1,
      "description": "Protect release images",
      "selection": {
        "tagStatus": "tagged",
        "tagPatternList": ["*.*.*"],
        "countType": "imageCountMoreThan",
        "countNumber": 500
      },
      "action": { "type": "expire" }
    },
    {
      "rulePriority": 2,
      "description": "Expire untagged images after 7 days",
      "selection": {
        "tagStatus": "untagged",
        "countType": "sinceImagePushed",
        "countUnit": "days",
        "countNumber": 7
      },
      "action": { "type": "expire" }
    },
    {
      "rulePriority": 3,
      "description": "Keep the last 100 commit images",
      "selection": {
        "tagStatus": "tagged",
        "tagPrefixList": ["sha-"],
        "countType": "imageCountMoreThan",
        "countNumber": 100
      },
      "action": { "type": "expire" }
    }
  ]
}
```

*lifecycle.json, applied with aws ecr put-lifecycle-policy --repository-name slot-service --lifecycle-policy-text file://lifecycle.json*

A released image carries both `sha-3f9a1c2` and `2.7.1`. Without rule 1 it would also match rule 3 and could be deleted once 100 newer commits arrive. Use the ECR console's lifecycle preview, or `aws ecr start-lifecycle-policy-preview`, before you apply rules to a real repository.

---

## 7. Charvi's Next Rollback

Six weeks later a release broke the hospital admin report. This time the team was ready.

1. **See what runs:** `kubectl get deploy slot-service -o jsonpath='{.spec.template.spec.containers[0].image}'` printed the 2.8.0 digest.
2. **Find the last good version:** the release list on GitHub showed 2.7.1 as the previous release.
3. **Roll back by version:** `kubectl set image deployment/slot-service slot-service=123456789012.dkr.ecr.ap-south-1.amazonaws.com/slot-service:2.7.1`.
4. **Verify:** `kubectl rollout status deployment/slot-service` reported success in under three minutes.
5. **Trace the bug:** the revision label on 2.8.0 pointed to the exact commit range to review.

> 💡 **What changed**
> 
> Same cluster, same registry, same people. The difference was that every image now had one tag that could never move, every release pointed at an image staging had tested, and old images were cleaned by rules instead of piling up. The ECR storage for the service fell from 410 GB to 38 GB.

---

## 8. Common Myths

**✅ Pros**

- Reality: semver says what changed, the SHA says where it came from; good schemes use both.
- Reality: rebuilding on release creates a new, untested image; retag the tested one.
- Reality: only an immutable tag or a digest guarantees what will run.
- Reality: lifecycle rules with a protected release rule keep costs low and history safe.

**❌ Cons**

- Myth: a version number alone is enough to trace an image.
- Myth: building again from the release tag gives the same image.
- Myth: a prod tag tells you what is running in production.
- Myth: deleting old images is too risky, so keep everything.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying latest or prod | Rollback target is unknown after the tag moves | Deploy a unique tag or a digest |
| Rebuilding for each environment | Staging and production run different bytes | Build once, promote by retag |
| Mutable repositories | A tag silently points at a new image | Turn on tag immutability |
| Version only in the tag | No link back to the commit | Add OCI revision and source labels |
| Cleanup by prefix only | Release images expire with old commit images | Protect releases with a higher priority rule |
| No cleanup at all | Storage bills grow every month | Lifecycle policy with a preview first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you version Docker images? | SHA tag per build, semver per release, immutability, labels |
| Why not use latest in production? | It moves, defaults Kubernetes to Always, makes rollback guesswork |
| How do you promote an image to production? | Retag the tested digest, never rebuild |
| How do you know what is running? | Digest from the deployment or pod status, then labels to the commit |
| How do you control registry cost? | Lifecycle rules for untagged and old builds, with releases protected |

#### A weak answer and a strong one

> We tag images with the version number and also push latest so the deployment always gets the newest one.

> Every merge to main builds once and pushes a sha tag into an immutable ECR repository. When a release is approved we add a semver tag to that same digest with imagetools, so production runs exactly what staging tested. OCI labels link each image to its commit, and a lifecycle policy protects release tags while expiring untagged images after 7 days.

The strong answer covers naming, immutability, promotion, traceability and cost, which are exactly the things that hurt when they are missing.

---

## 11. Try This Today

Free, about 30 minutes, using a local registry and Docker on your laptop.

- **Start a registry:** `docker run -d -p 5000:5000 --name registry registry:3`
- **Build with labels:** `docker build -t localhost:5000/lab/app:sha-$(git rev-parse --short HEAD) --label org.opencontainers.image.revision=$(git rev-parse HEAD) .` in any small repo, then push it.
- **Promote without rebuilding:** `docker buildx imagetools create --tag localhost:5000/lab/app:1.0.0 localhost:5000/lab/app:sha-...` and compare both digests with `imagetools inspect`.
- **Read the label back:** `docker image inspect --format '{{json .Config.Labels}}'` on the pulled image.
- **Write a policy:** draft an ECR lifecycle policy for your own project on paper, with releases protected first.

---

## 12. Key Takeaways

- Give every build a unique, immutable tag such as sha-3f9a1c2, and every release a semver tag.
- Tags can move; digests cannot. Production deploys should name a digest or an immutable tag.
- Build once and promote by retagging, so production runs the bytes staging tested.
- OCI labels record the commit and source inside the image itself.
- Lifecycle rules keep the registry small; protect releases with the highest priority rule.
- Next up is **Deployment Pipeline**, which opens the next module and takes these versioned images through environments to production in a controlled way.
