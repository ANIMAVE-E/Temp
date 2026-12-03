# Tag Image

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-tag-image

Harsh was the only DevOps engineer at a cloud kitchen startup in Pune that ran 40 kitchens across Maharashtra. Every order went through one service, `payments-api`, running as Docker containers on six EC2 servers. The deploy process was simple: build the image, tag it `latest`, push it, then run `docker pull` and restart on each server one by one.

One Friday evening a developer pushed a build with a broken UPI callback. Harsh rolled it out, and within ten minutes orders started failing. The obvious fix was to go back to the previous image. But the previous image had also been called `latest`, and that name now pointed at the broken build. Nobody knew which image ID was the good one. Two servers had already pulled the new image and four had not, so the fleet was running two different versions under one name. It took 50 minutes to dig out the old image ID from a server that had not been updated. In that time about 1,200 orders failed, worth roughly ₹4.8 lakh.

The real problem was not the bug. It was that every image had the same name. This topic is about `docker tag`, the small command that gives images useful names, and how Harsh used it to make the next rollback take two minutes.

![Map of this topic. A black header node reads Tag Image and points to a dashed box with six parts in two rows. Top row: what a tag is, a name, not a copy. Image references, registry, repo and tag. docker tag hands on, tag, list, untag, push. Bottom row: tag strategies, semver, git SHA, latest. Tags vs digests, moving names, fixed content. Interview questions, what they really ask.](../images/docker-tag-image/1796022478016-437886329.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Tagging Actually Does

> 💡 **In one line**
> 
> `docker tag` gives an existing image an extra name, made of a repository and a tag, without copying a single byte of the image itself.

Every image already has an **image ID**, a SHA256 hash of its configuration. That ID is exact, but nobody wants to type `3f9c2a7d1b84` in a deploy script. A tag is a human friendly label that points at that ID, like a contact name pointing at a phone number.

The full syntax is `docker tag SOURCE_IMAGE[:TAG] TARGET_IMAGE[:TAG]`. The newer form `docker image tag` does exactly the same thing. The source can be a name or an image ID. The target is the new name you want to add.

Two facts matter more than anything else in this topic. First, a tag is only a pointer, so one image can have many tags. Second, a tag is *mutable*: you can move it to a different image at any time, and Docker will not warn you. Harsh's Friday was caused by the second fact.

---

## 2. Anatomy of an Image Reference

When you type `nginx`, Docker quietly expands it into a full reference. Knowing the parts tells you exactly where an image will be pushed and pulled.

| You type | Docker reads it as | Parts |
|---|---|---|
| nginx | docker.io/library/nginx:latest | Default registry, official namespace, default tag |
| harshdev/payments-api:1.4.2 | docker.io/harshdev/payments-api:1.4.2 | Docker Hub user namespace, repo, tag |
| ghcr.io/kitchenco/payments-api:1.4.2 | same | GitHub Container Registry, org, repo, tag |
| 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.2 | same | Amazon ECR registry host, repo, tag |
| registry.local:5000/payments-api | registry.local:5000/payments-api:latest | Private registry with a port, default tag |

- **Registry host:** the part before the first slash, if it contains a dot or a colon or is `localhost`. Without one, Docker assumes `docker.io`.
- **Repository:** the path, such as `harshdev/payments-api`. It must be lowercase. Letters, digits and separators like `.`, `_`, `__` and `-` are allowed between components.
- **Tag:** the part after the colon. Up to 128 characters of letters, digits, underscores, periods and dashes, and it cannot start with a period or a dash. Tags can use capital letters, repositories cannot.
- **Default tag:** if you leave the tag out, Docker uses `latest`. It is just a default name, not a promise that the image is the newest.

---

## 3. docker tag Hands On

Harsh started by building the release and adding two more names to it. The outputs below are from Docker Engine 27 on an Ubuntu 24.04 laptop; your IDs, dates and sizes will differ.

```bash
docker build -t payments-api:1.4.2 .
docker tag payments-api:1.4.2 payments-api:latest
docker image tag payments-api:1.4.2 payments-api:1.4
```

*Build once with a version tag, then add `latest` and `1.4` as extra names.*

```bash
docker image ls payments-api --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}'
```

*A fixed format keeps the columns the same across Docker versions.*

```plaintext
REPOSITORY     TAG       IMAGE ID       SIZE
payments-api   1.4       3f9c2a7d1b84   186MB
payments-api   1.4.2     3f9c2a7d1b84   186MB
payments-api   latest    3f9c2a7d1b84   186MB
payments-api   1.4.1     7c1e4b9a2d03   185MB
```

Three rows show the same IMAGE ID. That is one image with three names, not three images of 186 MB each. Adding up SIZE overestimates disk usage; `docker system df` gives the real number.

![Three tag nodes, payments-api:1.4.2 the local release tag, payments-api:latest the convenience tag, and the ECR name ending in payments-api:1.4.2, all point down to one yellow node, the image ID 3f9c2a7d1b84. That node points to a black node, layers on disk, stored only once.](../images/docker-tag-image/1796022478688-991559354.png)

*Many names, one image. Tags are pointers, so adding one costs nothing.*

#### You can build with several tags at once

```bash
docker build -t payments-api:1.4.2 -t payments-api:latest .
```

*Repeat `-t` as many times as you need. This saves a separate tag step.*

#### Removing a tag is not removing the image

```bash
docker rmi payments-api:1.4
```

```plaintext
Untagged: payments-api:1.4
```

Docker only removed the name. Because `1.4.2` and `latest` still point at `3f9c2a7d1b84`, no layers were deleted. You only see `Deleted:` lines when the last name pointing at an image goes away.

#### Invalid names fail loudly

```bash
docker tag payments-api:1.4.2 Payments-API:1.4.2
```

```plaintext
Error parsing reference: "Payments-API:1.4.2" is not a valid repository/tag: invalid reference format: repository name (library/Payments-API) must be lowercase
```

---

## 4. Tagging for a Registry and Pushing

`docker push` does not take a destination argument. The destination is written inside the image name. So to push to a registry, you first tag the image with that registry's full name.

```bash
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin 123456789012.dkr.ecr.ap-south-1.amazonaws.com
docker tag payments-api:1.4.2 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.2
docker push 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.2
```

*Log in to ECR in Mumbai, add the full ECR name, then push. The ECR repository must already exist.*

The push output looks roughly like this. Layer IDs and the digest will differ for your image.

```plaintext
The push refers to repository [123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api]
5f70bf18a086: Pushed
c4d2e81b9f30: Pushed
1a7b3e6d0c52: Pushed
8e2f41a9b7d6: Pushed
1.4.2: digest: sha256:8d2325a82c4dad6bcbbcf450002d5bac3176d85a1c8abe4febe51daabd74a699 size: 1782
```

The last line is important. The registry gives back a **digest**, a hash of the manifest it stored. Harsh started saving this value in the release notes, and section 6 shows why.

If you push a second tag of the same image, the layers say `Layer already exists` and nothing is uploaded again. To push every local tag of one repository in one go, use `docker push --all-tags` (or `-a`) with the repository name and no tag.

```bash
docker push --all-tags 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api
```

---

## 5. Tag Strategies Teams Use

Docker does not care what your tags mean. Teams pick a convention because each style answers a different question during an incident.

| Tag style | Example | Answers | Moves over time? |
|---|---|---|---|
| latest | payments-api:latest | What did someone push most recently | Yes, on every push |
| Full semantic version | payments-api:1.4.2 | Which exact release is this | Should never move |
| Minor or major version | payments-api:1.4 | Newest patch of the 1.4 line | Yes, on each patch |
| Git short SHA | payments-api:sha-3f9c2a7 | Which commit built this | Never |
| Environment | payments-api:staging | What is running in staging | Yes, on each promotion |
| Date and build number | payments-api:2026.11.28-57 | When and which CI run built it | Never |

Official images layer tags the same way. On release day `nginx:1.27.3`, `nginx:1.27` and `nginx:1` can point at one image. When 1.27.4 ships, `1.27` and `1` move and `1.27.3` stays.

> 💡 **A rule that saves weekends**
> 
> Deploy only with tags that never move, such as a full version or a git SHA. Use moving tags like latest or staging only for humans browsing a registry, never as the thing a server pulls in production.

---

## 6. Tags Move, Digests Do Not

A tag is a pointer, and pointers can be repointed. Here is what happens when Harsh builds the next release and moves `latest`.

![Top row from left to right: build 1.4.3 with a new ID starting 9a41e0c3. Then docker tag 1.4.3 as latest, in yellow. Then latest moves to 9a41e0c3, in yellow. An arrow goes down to the second row: 1.4.2 stays put, still on the ID starting 3f9c2a7d. Then the final black node, safe rollback, deploy 1.4.2 or its digest.](../images/docker-tag-image/1796022479531-699368744.png)

*Moving latest does not touch 1.4.2. That old fixed name is what makes a rollback fast.*

If a server only knows `latest`, it has no way back once the tag moves. If it knows `1.4.2`, it can go back as long as nobody overwrites that tag. Most registries let anyone with push rights overwrite a tag, so a careless `docker push` can silently replace `1.4.2` too.

Two protections exist. Some registries can lock release tags. On Amazon ECR you turn on **tag immutability** for the repository, and a push that tries to overwrite an existing tag is rejected. The second protection is the digest, which cannot be faked or moved at all.

```bash
docker image inspect payments-api:1.4.2 --format '{{json .RepoDigests}}'
docker pull 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api@sha256:8d2325a82c4dad6bcbbcf450002d5bac3176d85a1c8abe4febe51daabd74a699
```

*Read the digest Docker recorded after the push, then pull by digest. A pull by digest always gets the same bytes.*

```plaintext
["123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api@sha256:8d2325a82c4dad6bcbbcf450002d5bac3176d85a1c8abe4febe51daabd74a699"]
```

> **Note**
> 
> RepoDigests stays empty for an image that was only built locally. A digest appears after you push to, or pull from, a registry, because it is the hash of the manifest the registry stores.

---

## 7. Harsh's Pipeline, Tagged Properly

After that Friday, Harsh changed two things: CI now tags every image with a version and a git SHA, and servers deploy only by version. The team also moved image builds to GitHub Actions and GitHub Container Registry, and the six servers now pull from `ghcr.io`. This is the workflow.

```yaml
name: build-and-push
on:
  push:
    branches: [main]
    tags: ["v*.*.*"]
permissions:
  contents: read
  packages: write
jobs:
  image:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - id: meta
        uses: docker/metadata-action@v5
        with:
          images: ghcr.io/${{ github.repository_owner }}/payments-api
          tags: |
            type=semver,pattern={{version}}
            type=semver,pattern={{major}}.{{minor}}
            type=sha,format=short
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
```

*.github/workflows/image.yml. metadata-action turns the git ref into a list of tags, and build-push-action applies all of them in one build.*

When Harsh pushes the git tag `v1.4.2`, this workflow produces `1.4.2`, `1.4`, `sha-3f9c2a7` and, by default for a version tag, `latest`. A plain push to main gets only the SHA tag, so test builds never pretend to be releases.

For rare hotfixes built on a laptop, Harsh kept a small release script that follows the same naming rules.

```bash
#!/usr/bin/env bash
set -euo pipefail
REGISTRY="ghcr.io/kitchenco"
REPO="payments-api"
VERSION="${1:?usage: release.sh <version>}"
SHA="$(git rev-parse --short HEAD)"
docker build -t "${REPO}:${VERSION}" .
for t in "${VERSION}" "sha-${SHA}"; do
  docker tag "${REPO}:${VERSION}" "${REGISTRY}/${REPO}:${t}"
  docker push "${REGISTRY}/${REPO}:${t}"
done
```

*release.sh: one build, two fixed tags, both pushed to GHCR. Run it as `./release.sh 1.4.3`.*

#### The next bad release

Three weeks later another release broke the coupon flow. This time the rollback went like this:

1. **Spot it:** error rate jumps two minutes after `1.4.3` reaches the first two servers.
2. **Stop the rollout:** the remaining four servers are left on `1.4.2`.
3. **Roll back:** on the two updated servers, change the image in the compose file back to `ghcr.io/kitchenco/payments-api:1.4.2` and run `docker compose up -d`.
4. **Verify:** `docker ps --format '{{.Image}}'` shows `1.4.2` on all six servers and orders recover.
5. **Record it:** note the bad version and its git SHA tag so the developer can reproduce the exact build.

Total time from alert to recovery: under two minutes, and about 30 failed orders instead of 1,200. Same servers, same Docker, just better names.

---

## 8. Common Myths

**✅ Pros**

- Reality: tagging only adds a name. The image ID and layers are shared.
- Reality: latest is just the default tag name and can point at any image, even a very old one.
- Reality: docker rmi on one tag only untags while other tags still point at the image.
- Reality: tags can be overwritten unless the registry enforces immutability. Digests cannot.

**❌ Cons**

- Myth: docker tag makes a copy of the image and doubles disk usage.
- Myth: latest always means the newest build.
- Myth: removing a tag always deletes the image.
- Myth: a version tag like 1.4.2 is guaranteed to be the same image forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying latest to production | Servers run different builds and rollback has no target | Deploy a full version or git SHA tag |
| Pushing without the registry in the name | The image goes to Docker Hub or the push is denied | Tag with the full registry host first |
| Overwriting a release tag with a new build | Two different images share one version over time | Bump the version and turn on tag immutability |
| Using capital letters in the repository | invalid reference format error | Keep repository names lowercase |
| Adding up the SIZE column | Disk usage looks several times bigger than it is | Check IMAGE ID and use docker system df |

---

## 10. Interview Questions on This Topic

Tagging questions usually come up while talking about CI/CD and rollbacks.

| Question | What a strong answer includes |
|---|---|
| What does docker tag do? | Adds a name pointing at an existing image ID, no data copied |
| What is the full form of an image reference? | Registry host, repository path, tag, default docker.io and latest |
| Why avoid latest in production? | It moves on every push, so servers drift and rollback is unclear |
| Tag vs digest? | Tag is a mutable pointer; digest is a content hash that never changes |
| How do you tag images in CI? | Semantic version plus git SHA, applied in the pipeline, release tags protected |

#### A weak answer and a strong one

> docker tag is used to rename an image before pushing it to Docker Hub.

> docker tag adds another name to an existing image ID without copying layers. The name includes the registry, so tagging is how you choose where a push goes. In production I deploy by a full version or git SHA, never latest, and I record the digest from the push so we can pin or roll back exactly. At my last job we turned on ECR tag immutability after someone overwrote a release tag.

The second answer corrects "rename" and shows real thinking about rollbacks and tag safety.

---

## 11. Try This Today

This takes about 15 minutes with Docker installed locally and a free Docker Hub account.

- **Pull and tag:** `docker pull alpine:3.20`, then `docker tag alpine:3.20 mylab/alpine:v1` and `docker tag alpine:3.20 mylab/alpine:latest`.
- **Prove it is one image:** run `docker image ls` and confirm all three rows share one IMAGE ID.
- **Untag:** `docker rmi mylab/alpine:v1` and note that it only prints `Untagged`.
- **Push for real:** tag it as `YOURUSER/alpine-lab:v1`, run `docker login` and `docker push YOURUSER/alpine-lab:v1`, and copy the digest from the last line.
- **Pull by digest:** delete the local tag, then run `docker pull YOURUSER/alpine-lab@sha256:...` with your digest.

---

## 12. Key Takeaways

- docker tag adds a name to an existing image; it never copies data.
- A full reference is registry, repository and tag, with docker.io and latest as defaults.
- The registry is part of the name, so you tag before you push.
- Tags can move; deploy with fixed version or git SHA tags and protect release tags.
- Digests are content hashes that never change, so they are the safest way to pin an image.
- Next up is **Image History**, which shows how to read the layers inside an image and find what made it big.
