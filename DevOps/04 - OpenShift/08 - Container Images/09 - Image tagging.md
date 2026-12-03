# Image tagging

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-tagging

Ishaan was the only platform engineer at a grocery delivery startup in Pune. The checkout service ran on an OpenShift cluster with 6 worker nodes, and every build of it was pushed as `orders:latest`. An image change trigger watched that tag and rolled the new image to production the moment it changed. For a year this felt fast and simple.

Then came the Diwali sale. At 7:40 PM a developer pushed a test build to check a payment fix, tagged it `latest` out of habit, and production picked it up within a minute. Checkout started failing for about 40% of users. It took Ishaan 22 minutes to recover, because nobody could say which image had been running before. The tag had moved, and the old image had no other name. Around 3,100 orders failed, roughly ₹9 lakh of sales. The next Monday Ishaan sat down to design a proper tagging scheme, and this topic follows that work.

![Map of this topic. A black header node reads Image tagging and points to six parts in a dashed box. Tags vs digests, names that move and ids that do not. oc tag in OpenShift, image stream tags. A tagging scheme, git SHA, version and environment. Rollback by tag, history keeps old digests. podman and skopeo, tagging in registries. Ishaan's sale night, 22 minutes of failed orders.](../images/openshift-image-tagging/1796025988110-585909030.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Tag Really Is

> 💡 **In one line**
> 
> An image tag is a human friendly, movable label that points to one exact image manifest, while the digest (sha256:...) is the content based id of that manifest that can never point to anything else.

When you push `quay.io/freshkart/orders:v1.8.3`, the registry stores the image manifest under its **digest**, a SHA256 hash of the manifest content. The tag `v1.8.3` is just a pointer to that digest. Push another image with the same tag and the pointer moves. The old image is still there, but it has lost its name.

In OpenShift you work with one more layer: the **image stream**. An image stream such as `orders` holds **image stream tags** like `orders:prod`. Each image stream tag points to an image by digest and remembers every digest it pointed to before. That history is what saves you during a bad deploy.

> A tag answers "which image should I use". A digest answers "which image is this, exactly".

---

## 2. Tags, Digests and Image Stream Tags Side by Side

One image can carry many tags at the same time. The picture below is the core of every good tagging scheme: several names, one immutable digest underneath.

![Three tags in a top row all point to one image. The first is orders:a91c3e7f20b4, a git SHA tag. The second is orders:v1.8.3, a release tag. The third, highlighted in yellow, is orders:prod, an environment tag. All three arrows lead down to a black node, sha256:31d33b, one image manifest.](../images/openshift-image-tagging/1796025988888-741093857.png)

*Three names, one image. Moving prod later does not change what v1.8.3 or the SHA tag mean.*

| Reference | Example | Can it change? | Best used for |
|---|---|---|---|
| Registry tag | quay.io/freshkart/orders:v1.8.3 | Yes, any push can move it | Humans, release notes, CI output |
| Digest | quay.io/freshkart/orders@sha256:31d33b... | Never | Production manifests, audits, rollbacks |
| Image stream tag | orders:prod | Yes, with oc tag or an import | Triggers and promotion inside OpenShift |
| Image stream image | orders@sha256:31d33b... | Never | Pinning a tag to one exact image |
| latest | orders:latest | Moves on every careless push | Local experiments only |

---

## 3. A Tagging Scheme That Survives a Sale Night

Ishaan wrote the scheme on one page and got the whole team to agree to it. Each build gets several tags, and each tag has one job.

| Tag type | Example | Who sets it | Moves? |
|---|---|---|---|
| Git commit SHA | a91c3e7f20b4 | CI on every build | Never reused |
| Semantic version | v1.8.3 | CI when a git tag is pushed | Never reused |
| Environment | dev, stage, prod | Promotion step or oc tag | Yes, on purpose |
| Branch | feature-upi-retry | CI on feature branches | Yes, dev only |

- **SHA tags:** link any running image straight back to a commit. `git rev-parse --short=12 HEAD` gives a short, unique enough id.
- **Version tags:** are for humans and changelogs. Once v1.8.3 is pushed, it must never be pushed again with different content.
- **Environment tags:** are the only tags allowed to move, and only through a deliberate step, never a developer laptop.
- **No latest in shared registries:** nothing in staging or production should ever read `latest`.

> **Note**
> 
> Docker style tag names can be up to 128 characters, may use letters, digits, underscores, dots and hyphens, and cannot start with a dot or a hyphen. A branch name like feature/upi-retry must have its slash replaced before it becomes a tag.

---

## 4. Tagging in the Registry With podman and skopeo

Builds in Ishaan's CI run on a Linux runner with podman. The script below builds once, adds the version tag to the same image, pushes both, and prints the digest so it lands in the build log.

```bash
#!/usr/bin/env bash
set -euo pipefail

registry="quay.io/freshkart"
app="orders"
sha="$(git rev-parse --short=12 HEAD)"
version="$(git describe --tags --exact-match)"

podman build -t "${registry}/${app}:${sha}" .
podman tag "${registry}/${app}:${sha}" "${registry}/${app}:${version}"
podman push "${registry}/${app}:${sha}"
podman push "${registry}/${app}:${version}"

digest="$(skopeo inspect --format '{{.Digest}}' "docker://${registry}/${app}:${sha}")"
echo "Pushed ${registry}/${app}@${digest} as ${sha} and ${version}"
```

*Build once, tag twice, push, and record the digest. `git describe --tags --exact-match` fails if the commit has no git tag, which stops untagged builds from getting a version.*

On a GitHub Actions Ubuntu runner the last line of the log looks like this; your digest will differ.

```plaintext
Pushed quay.io/freshkart/orders@sha256:31d33bbc4cc0a586572254e9192d26717fdccde95b96009d9301fb6c0302220f as a91c3e7f20b4 and v1.8.3
```

#### Retag without pulling

`podman tag` works on local images. To add a tag to an image that only lives in a registry, `skopeo copy` copies the manifest between references. Within the same repository the layers are already there, so nothing large moves.

```bash
skopeo copy docker://quay.io/freshkart/orders:v1.8.3 docker://quay.io/freshkart/orders:stable
skopeo inspect --format '{{.Digest}}' docker://quay.io/freshkart/orders:stable
```

*Point the stable tag at v1.8.3, then confirm both names resolve to the same digest.*

```plaintext
Getting image source signatures
Copying blob 2f1a9c7d0b3e skipped: already exists
Copying blob 9e4b2d81c6fa skipped: already exists
Copying config 6c0d8e1a42 done
Writing manifest to image destination
sha256:31d33bbc4cc0a586572254e9192d26717fdccde95b96009d9301fb6c0302220f
```

---

## 5. Tagging Inside OpenShift With oc tag

Inside the cluster you tag image stream tags with `oc tag`. By default it resolves the source to its current digest and pins the destination to that digest. Later changes to the source do not move the destination.

```bash
oc tag shop-prod/orders:v1.8.3 shop-prod/orders:prod
```

*Pin prod to whatever v1.8.3 points at right now.*

```plaintext
Tag orders:prod set to shop-prod/orders@sha256:31d33bbc4cc0a586572254e9192d26717fdccde95b96009d9301fb6c0302220f.
```

The other flags you will use regularly:

| Command | What it does |
|---|---|
| oc tag --source=docker quay.io/freshkart/orders:v1.8.3 shop-prod/orders:v1.8.3 | Imports an image from an external registry into a tag |
| oc tag --alias=true orders:v1.8.3 orders:candidate | Makes candidate follow v1.8.3 instead of pinning a digest |
| oc tag --scheduled=true --source=docker quay.io/freshkart/base:9 base:9 | Reimports the external tag on a schedule, every 15 minutes by default |
| oc tag --reference-policy=local ... | Pods pull through the internal registry instead of the source registry |
| oc tag -d shop-prod/orders:old | Deletes the tag (the image stays until pruned) |

To see what a tag points to now and what it pointed to before, list the tags and then describe the stream. On an OpenShift 4.18 cluster the output looks like this; ages and digests will differ.

```bash
oc get istag -n shop-prod
oc describe is orders -n shop-prod
```

```plaintext
NAME            IMAGE REFERENCE                                                                                                                      UPDATED
orders:prod     image-registry.openshift-image-registry.svc:5000/shop-prod/orders@sha256:31d33bbc4cc0a586572254e9192d26717fdccde95b96009d9301fb6c0302220f   2 minutes ago
orders:v1.8.2   image-registry.openshift-image-registry.svc:5000/shop-prod/orders@sha256:fe6fc4ac13246cb249a489812e1161babf569362709906d49bc1e73fe9851743   3 days ago
orders:v1.8.3   image-registry.openshift-image-registry.svc:5000/shop-prod/orders@sha256:31d33bbc4cc0a586572254e9192d26717fdccde95b96009d9301fb6c0302220f   2 minutes ago

Name:             orders
Namespace:        shop-prod
Image Repository: image-registry.openshift-image-registry.svc:5000/shop-prod/orders
Image Lookup:     local=true
Tags:             3

prod
  tagged from orders@sha256:31d33bbc4cc0a586572254e9192d26717fdccde95b96009d9301fb6c0302220f

  * image-registry.openshift-image-registry.svc:5000/shop-prod/orders@sha256:31d33bbc4cc0a586572254e9192d26717fdccde95b96009d9301fb6c0302220f
      2 minutes ago
    image-registry.openshift-image-registry.svc:5000/shop-prod/orders@sha256:fe6fc4ac13246cb249a489812e1161babf569362709906d49bc1e73fe9851743
      3 days ago
```

The line with the star is the current image. The lines below it are the history: the digests prod pointed to before.

---

## 6. Declaring Tags in an ImageStream

Ishaan keeps the image stream in Git so the cluster state is reviewable. The same tags can be declared in YAML.

```yaml
apiVersion: image.openshift.io/v1
kind: ImageStream
metadata:
  name: orders
  namespace: shop-prod
spec:
  lookupPolicy:
    local: true
  tags:
    - name: "v1.8.3"
      from:
        kind: DockerImage
        name: quay.io/freshkart/orders:v1.8.3
      importPolicy:
        scheduled: false
      referencePolicy:
        type: Local
    - name: prod
      from:
        kind: ImageStreamImage
        name: orders@sha256:31d33bbc4cc0a586572254e9192d26717fdccde95b96009d9301fb6c0302220f
      referencePolicy:
        type: Local
```

*v1.8.3 is imported once from Quay. prod is pinned to one exact image by digest. Both pull through the internal registry.*

- **lookupPolicy.local: true:** lets a Deployment in this namespace write `image: orders:prod` and have it resolved from the stream. The command `oc set image-lookup orders` sets the same field.
- **kind: ImageStreamImage:** pins the tag to a digest. Using `kind: ImageStreamTag` instead would make it follow another tag, like `--alias`.
- **importPolicy.scheduled:** false here, because a version tag should never change upstream.
- **referencePolicy.type: Local:** pods pull from the internal registry, which caches the layers and hides the Quay credentials from every namespace.

---

## 7. Rolling Back by Retagging

Because prod moves only through `oc tag` and its history keeps old digests, rollback becomes a single command. The Deployment has an image trigger on `orders:prod`, set once with `oc set triggers deploy/orders --from-image=orders:prod -c orders`.

![Rollback flow in two rows. Top row: find the good digest with oc describe is, then retag prod with oc tag and the old digest, highlighted in yellow, then the trigger fires and the Deployment updates. Bottom row: pods roll back to v1.8.2, then a black node, checkout healthy in under 3 minutes.](../images/openshift-image-tagging/1796025989608-183886412.png)

*Rollback is just moving the environment tag back to a digest from its own history.*

Here is the Diwali incident replayed with the new scheme in place. The bad test build never reaches production, but suppose a real release v1.8.3 had a bug.

1. **Spot it:** the checkout error rate alert fires two minutes after the v1.8.3 rollout.
2. **Find the last good image:** `oc describe is orders -n shop-prod` shows prod's previous digest, `sha256:fe6fc4...`, which is v1.8.2.
3. **Move prod back:** `oc tag shop-prod/orders@sha256:fe6fc4ac13246cb249a489812e1161babf569362709906d49bc1e73fe9851743 shop-prod/orders:prod`.
4. **Watch it roll:** `oc rollout status deploy/orders -n shop-prod` waits until every pod runs the old digest.
5. **Confirm:** `oc get deploy orders -o jsonpath='{.spec.template.spec.containers[0].image}'` prints the v1.8.2 digest.
6. **Fix forward:** the team ships v1.8.4 through CI, and prod moves again only after staging passes.

> 💡 **What changed**
> 
> The cluster, the trigger and the registry stayed the same. What changed was that every image now had a name that never moved, so "what was running before" became a line in the tag history instead of a 22 minute guessing game.

---

## 8. Common Myths

**✅ Pros**

- Reality: a tag is a pointer; only a digest is guaranteed to be the same image tomorrow.
- Reality: latest is just a default name with no special meaning to the registry.
- Reality: oc tag pins a digest by default; only --alias makes a tag follow another.
- Reality: deleting a tag removes a name; the image stays until pruning removes it.

**❌ Cons**

- Myth: once v1.8.3 is pushed it can never change.
- Myth: latest always means the newest stable build.
- Myth: oc tag makes prod follow the source tag forever.
- Myth: deleting a tag frees registry storage right away.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying latest to production | Any push changes production with no review | Deploy a version tag or a digest |
| Reusing a version tag after a fix | Two different images share one name | Bump the version, for example v1.8.4 |
| Pushing environment tags from laptops | Untested images reach staging or prod | Only CI or a promotion job moves env tags |
| Using --alias for prod | prod moves whenever the source tag moves | Use plain oc tag so prod pins a digest |
| Putting slashes in tags | Push fails with an invalid reference error | Replace / with - in branch based tags |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Tag vs digest? | Tag is a movable pointer, digest is a content hash of the manifest that never changes |
| Why avoid latest in production? | No traceability, silent changes, rollback has no old name to return to |
| What does oc tag do by default? | Resolves the source to a digest and pins the destination image stream tag to it |
| How do you roll back with image streams? | Read tag history with oc describe is, oc tag the old digest, the trigger redeploys |
| What is a good tagging scheme? | Immutable SHA and version tags, movable env tags changed only by automation |

#### A weak answer and a strong one

> We tag images with latest and the version number, and OpenShift deploys the latest one.

> Every build gets an immutable git SHA tag and, for releases, a version tag. Only the promotion job moves the dev, stage and prod image stream tags, using oc tag, which pins a digest. Deployments trigger on orders:prod, so rollback is oc tag of the previous digest from the tag history. After a bad sale night we cut recovery from 22 minutes to under 3.

The strong answer separates immutable tags from moving ones, names the exact OpenShift mechanism, and ends with a measured result.

---

## 11. Try This Today

You can do this in about 30 minutes on the free Developer Sandbox for Red Hat OpenShift, which gives you a project without any cluster setup.

- **Import:** `oc tag --source=docker registry.access.redhat.com/ubi9/ubi-minimal:latest demo:v1`, then `oc get istag` and note the digest.
- **Pin:** `oc tag demo:v1 demo:prod` and check that prod shows the same digest as v1.
- **Alias:** `oc tag --alias=true demo:v1 demo:follow`, then reimport v1 later and compare which tag moved.
- **History:** retag prod to another digest and read `oc describe is demo` to see the old entry kept below the star.
- **Clean up:** `oc delete is demo` when you are done.

---

## 12. Key Takeaways

- A tag is a movable pointer; a digest is the fixed, content based id of an image manifest.
- Give every build an immutable git SHA tag, add a version tag for releases, and never deploy latest.
- In OpenShift, oc tag pins the destination to a digest by default; --alias makes it follow another tag.
- Image stream tags keep a history of digests, which turns rollback into one oc tag command.
- Only automation should move environment tags like dev, stage and prod.
- Next up is **Image promotion**, which shows how one tested image moves from dev to stage to prod without ever being rebuilt.
