# Image stream tags

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-stream-tags

Kabir was the only platform engineer at an insurance tech company in Pune. The team ran 14 microservices on an OpenShift 4.16 cluster, and every Deployment pointed straight at an external image such as `quay.io/acme/claims-api:latest`. It looked simple. Developers pushed, pods pulled, and nobody thought about it.

One Friday at 6:40 PM a developer pushed a half finished build to the `latest` tag by mistake. Nothing happened at first. Then at 7:15 PM a worker node was drained for patching, three claims-api pods were rescheduled, and they pulled the new `latest`. The claims portal returned errors for 52 minutes to about 18,000 policyholders. The worst part was the rollback. Nobody knew which image digest production had been running before, so Kabir spent half an hour digging through old CI logs to find it.

On Monday Kabir moved every service to image stream tags. Production would point at a tag that only changes when someone promotes it, and every earlier image would be one command away. This lesson walks through exactly how that works.

![Map of this topic. A black header node reads Image stream tags and points to six parts. What a tag is, a pointer to one digest. Tag history, every past image kept. Creating tags, oc tag and import-image. Promotion, dev to qa to prod. Rollback, Kabir's Friday, fixed. And interview questions, what they really ask.](../images/openshift-image-stream-tags/1796026023974-41277671.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Stream Tag Is

> 💡 **In one line**
> 
> An image stream tag is a named pointer inside an OpenShift ImageStream, such as `claims-api:prod`, that resolves to one exact image digest and keeps a history of every digest it has pointed to before.

You met the **ImageStream** in the previous topic. It is an OpenShift resource in the `image.openshift.io/v1` API group that groups related images under one name. It does not store image layers. The layers stay in a registry such as Quay, the internal OpenShift registry or Amazon ECR. The image stream stores metadata and pointers.

Each named pointer inside the stream is a tag, and OpenShift exposes it as its own object type called **ImageStreamTag**, short name `istag`. The name is always `stream:tag`, for example `claims-api:1.8.0` or `claims-api:prod`.

The key difference from a plain registry tag is control. A registry tag like `latest` moves whenever anyone pushes to it. An image stream tag moves only when OpenShift is told to move it, through `oc tag`, an import or a build. That single property is what would have saved Kabir's Friday.

> A registry tag is a sticky note anyone can move. An image stream tag is a sticky note with a logbook attached.

---

## 2. Anatomy: Spec Tags and Tag History

An ImageStream has two halves. The `spec.tags` list is what you ask for: where each tag should come from and how it behaves. The `status.tags` list is what OpenShift actually resolved, including the full history of digests per tag.

```yaml
apiVersion: image.openshift.io/v1
kind: ImageStream
metadata:
  name: claims-api
  namespace: claims-prod
spec:
  lookupPolicy:
    local: true
  tags:
    - name: "1.8.0"
      from:
        kind: DockerImage
        name: quay.io/acme/claims-api:1.8.0
      importPolicy:
        scheduled: false
      referencePolicy:
        type: Local
    - name: prod
      from:
        kind: ImageStreamImage
        name: claims-api@sha256:7d2e9a41c0b5f3e8d6a2c4b1e9f0a7d3c5b8e1f2a4d6c9b0e3f5a7c1d2e4b6a8
      referencePolicy:
        type: Local
```

*Tag `1.8.0` imports from Quay. Tag `prod` is pinned to one exact image, which is what `oc tag` writes when you promote.*

- **from.kind:** `DockerImage` means an external registry reference, `ImageStreamTag` means follow another tag, and `ImageStreamImage` means one fixed digest.
- **importPolicy.scheduled:** when true, OpenShift re-imports the external tag on a timer, roughly every 15 minutes by default, so the tag follows upstream changes.
- **referencePolicy.type:** `Source` makes pods pull from the original registry. `Local` makes pods pull through the internal registry, which then fetches from the source.
- **lookupPolicy.local:** when true, a plain Deployment in the same project can write `image: claims-api:prod` and OpenShift resolves it to the digest.

![Anatomy of one tag, top to bottom. The ImageStream claims-api, which lives in one project, contains the tag prod, highlighted as the name your Deployment uses. The tag has history item 0, sha256:7d2e, the current image, and history item 1, sha256:41ab, the previous image shown in grey. Both history items point to the image stored in a registry, quay.io/acme/claims-api, shown as the black final node.](../images/openshift-image-stream-tags/1796026024892-506165787.png)

*A tag is a name plus a history. Pods always get the digest at the top of that history.*

You can read the history straight from the cluster. On an OpenShift 4.16 cluster the output looks like this; your digests and times will differ.

```bash
oc get istag -n claims-prod
oc describe is claims-api -n claims-prod
```

```plaintext
NAME               IMAGE REFERENCE                                         UPDATED
claims-api:1.8.0   quay.io/acme/claims-api@sha256:7d2e9a41c0b5...   2 days ago
claims-api:prod    quay.io/acme/claims-api@sha256:7d2e9a41c0b5...   20 minutes ago

Name:             claims-api
Namespace:        claims-prod
Image Repository: image-registry.openshift-image-registry.svc:5000/claims-prod/claims-api
Image Lookup:     local=true
Unique Images:    2
Tags:             2

prod
  tagged from claims-api@sha256:7d2e9a41c0b5...

  * quay.io/acme/claims-api@sha256:7d2e9a41c0b5...
      20 minutes ago
    quay.io/acme/claims-api@sha256:41ab0c9e7f21...
      3 days ago
```

The line with the star is the current image. Every line under it is an older image the tag pointed to. That list is the logbook Kabir did not have on Friday.

---

## 3. Creating Tags With oc import-image and oc tag

There are two everyday commands. `oc import-image` pulls metadata for an external image into a tag. `oc tag` creates or moves a tag from any source.

#### Import an image from an external registry

```bash
oc import-image claims-api:1.8.0 \
  --from=quay.io/acme/claims-api:1.8.0 \
  --confirm -n claims-dev
```

*`--confirm` creates the image stream if it does not exist yet. Only metadata is copied, not the layers.*

```plaintext
imagestream.image.openshift.io/claims-api imported

Name:             claims-api
Namespace:        claims-dev
Unique Images:    1
Tags:             1

1.8.0
  tagged from quay.io/acme/claims-api:1.8.0

  * quay.io/acme/claims-api@sha256:7d2e9a41c0b5...
      Less than a second ago
```

#### Copy one tag to another

```bash
oc tag claims-api:1.8.0 claims-api:prod -n claims-dev
```

*By default the destination is pinned to the digest the source points at right now. Later changes to `1.8.0` do not move `prod`.*

```plaintext
Tag claims-api:prod set to claims-api@sha256:7d2e9a41c0b5f3e8d6a2c4b1e9f0a7d3c5b8e1f2a4d6c9b0e3f5a7c1d2e4b6a8.
```

#### Make a tag follow another tag

```bash
oc tag --alias=true claims-api:1.8.0 claims-api:qa -n claims-dev
```

```plaintext
Tag claims-api:qa set up to track claims-api:1.8.0.
```

#### Other useful flags

```bash
oc tag --source=docker quay.io/acme/claims-api:1.9.0 claims-api:1.9.0
oc tag --scheduled=true quay.io/acme/base-java:21 base-java:21
oc tag --reference-policy=local claims-api:1.8.0 claims-api:stable
oc tag -d claims-api:old-test
```

*`--source=docker` treats the source as an external registry image. `--scheduled` re-imports on a timer. `-d` deletes a tag.*

---

## 4. Copy, Alias, Reference and Scheduled: Which Tag Type to Use

Most confusion with image stream tags comes from mixing these behaviours. Keep this table close.

| Tag type | How you create it | Moves when | Good for |
|---|---|---|---|
| Copy (default) | oc tag src:tag dst:tag | Only when you run oc tag again | Promotion to prod, release pins |
| Alias | oc tag --alias=true | Whenever the source tag moves | A qa tag that always follows the newest build |
| External import | oc import-image or oc tag --source=docker | Only when you import again | Bringing a Quay or ECR image into a project |
| Scheduled import | oc tag --scheduled=true | Every import interval if upstream changed | Base images that receive security patches |
| Reference only | oc tag --reference | Never imports metadata | Pointing at an image without importing it |

> **Note**
> 
> A scheduled import pointed at an external `latest` tag recreates the exact problem Kabir had, only with a 15 minute delay. Use scheduled imports for base images in build pipelines, not for application images that production runs.

---

## 5. Promotion Between Environments

The pattern Kabir settled on has three tags with three jobs. CI pushes a versioned image to Quay. The dev project imports it. A `qa` alias follows the latest version automatically. Production gets a copy, so nothing reaches it unless a person or an approved pipeline step runs `oc tag`.

![Promotion flow in two rows. First row: CI pushes the image to quay.io as claims-api:1.8.0. It is imported into the dev project as tag claims-api:1.8.0. A qa tag, highlighted, is an alias that tracks 1.8.0. Second row: oc tag to prod, highlighted, copies the exact digest. Then the image trigger fires and the Deployment rolls out, shown as the black final node.](../images/openshift-image-stream-tags/1796026025580-673985618.png)

*Aliases follow automatically. Copies to prod only move when someone promotes.*

The prod Deployment watches its tag through an image change trigger. On a Kubernetes Deployment this is an annotation that OpenShift reads. The easiest way to add it is with `oc set triggers`.

```bash
oc set triggers deployment/claims-api \
  --from-image=claims-api:prod -c claims-api -n claims-prod
```

```plaintext
deployment.apps/claims-api triggers updated
```

That command writes the annotation below. Keeping it in Git is better than setting it by hand, because the next `oc apply` would otherwise remove it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims-prod
  annotations:
    image.openshift.io/triggers: >-
      [{"from":{"kind":"ImageStreamTag","name":"claims-api:prod"},
      "fieldPath":"spec.template.spec.containers[?(@.name==\"claims-api\")].image"}]
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: claims-api
          image: claims-api:prod
          ports:
            - containerPort: 8080
```

*When `claims-api:prod` moves, OpenShift writes the new digest into the container image field and the Deployment rolls out.*

Across projects, the prod project needs permission to pull images that live in the dev project. Grant it once to the service account that runs the pods.

```bash
oc policy add-role-to-user system:image-puller \
  system:serviceaccount:claims-prod:default -n claims-dev
oc tag claims-dev/claims-api:1.8.0 claims-prod/claims-api:prod
```

---

## 6. Rollback in One Command

Three weeks after the change, a release of claims-api 1.9.0 started timing out on a partner API. This time the fix took Kabir four minutes.

1. **See the history:** `oc describe is claims-api -n claims-prod` lists the current digest and the one before it.
2. **Pick the last good image:** the second line under `prod` is the 1.8.0 digest that ran for three weeks.
3. **Move the tag back:** `oc tag claims-api@sha256:7d2e9a41c0b5... claims-api:prod`.
4. **Watch the rollout:** the trigger fires and `oc rollout status deployment/claims-api` waits until all three pods are ready.
5. **Confirm the digest:** check that the running pods use the expected image.
6. **Block the bad version:** leave the broken tag out of prod and fix forward in dev.

```bash
oc tag claims-api@sha256:7d2e9a41c0b5f3e8d6a2c4b1e9f0a7d3c5b8e1f2a4d6c9b0e3f5a7c1d2e4b6a8 claims-api:prod -n claims-prod
oc rollout status deployment/claims-api -n claims-prod
oc get pods -l app=claims-api -n claims-prod \
  -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image
```

*Move `prod` back to the old digest, wait for the rollout, then print the image every pod is running.*

```plaintext
Tag claims-api:prod set to claims-api@sha256:7d2e9a41c0b5f3e8d6a2c4b1e9f0a7d3c5b8e1f2a4d6c9b0e3f5a7c1d2e4b6a8.
Waiting for deployment "claims-api" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "claims-api" rollout to finish: 2 of 3 updated replicas are available...
deployment "claims-api" successfully rolled out
NAME                          IMAGE
claims-api-6b9f7c5d8d-2kq7x   image-registry.openshift-image-registry.svc:5000/claims-prod/claims-api@sha256:7d2e9a41c0b5...
claims-api-6b9f7c5d8d-8wzlp   image-registry.openshift-image-registry.svc:5000/claims-prod/claims-api@sha256:7d2e9a41c0b5...
claims-api-6b9f7c5d8d-tx4rn   image-registry.openshift-image-registry.svc:5000/claims-prod/claims-api@sha256:7d2e9a41c0b5...
```

> 💡 **Why the logbook matters**
> 
> The rollback did not depend on anyone remembering anything. The tag history kept the old digest, and because prod was a copy, not an alias or an external latest tag, no stray push could change it in the meantime.

One caution: image pruning trims tag history. With the default pruner keeping three revisions per tag, you can roll back about three steps. If your team needs more, raise `keepTagRevisions` before you need it, not after.

---

## 7. Common Myths

**✅ Pros**

- Reality: an image stream tag stores a pointer and history, while the layers stay in a registry.
- Reality: a copied tag stays on its digest until someone runs oc tag again.
- Reality: plain Kubernetes Deployments can use tags through lookupPolicy or trigger annotations.
- Reality: rollback depth is limited by how many revisions the pruner keeps.

**❌ Cons**

- Myth: an image stream tag is a copy of the image inside OpenShift.
- Myth: every tag follows its source automatically, like latest in a registry.
- Myth: image stream tags only work with the old DeploymentConfig object.
- Myth: tag history is kept forever, so any old version is always available.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Prod tag is an alias of a moving tag | Every new dev build lands in prod without review | Use a plain oc tag copy for prod |
| Scheduled import of an external latest | Upstream pushes roll out silently within minutes | Import versioned tags and promote on purpose |
| Setting triggers by hand only | The next oc apply from Git removes the annotation | Keep the trigger annotation in the YAML in Git |
| Forgetting image-puller across projects | Pods in prod fail with ImagePullBackOff | Grant system:image-puller on the source project |
| Aggressive pruning settings | The digest you want to roll back to is gone | Keep enough tag revisions for your rollback window |

---

## 9. Interview Questions on This Topic

OpenShift interviews often move from ImageStreams straight to tags, because tags are where the real deployment decisions happen.

| Question | What a strong answer includes |
|---|---|
| What is an ImageStreamTag? | A named pointer stream:tag that resolves to a digest and keeps history |
| oc tag versus oc tag --alias? | Copy pins the current digest; alias follows the source tag as it moves |
| How do you promote an image to prod? | oc tag from the tested tag to a prod tag, with an image trigger on the Deployment |
| How do you roll back quickly? | Read history with oc describe is, then oc tag the old digest back onto prod |
| Source versus Local reference policy? | Pull from the original registry, or pull through the internal registry |

#### A weak answer and a strong one

> An image stream tag is like a Docker tag but in OpenShift. You use it to deploy images.

> An ImageStreamTag like claims-api:prod is a pointer in an OpenShift image stream that resolves to one digest and keeps a history of earlier digests. I promote with oc tag, which copies the tested digest to prod, and the Deployment has an image trigger on that tag. When a release broke, I rolled back by tagging the previous digest from oc describe is onto prod, and the rollout finished in about four minutes.

The strong answer separates pointer from storage, names the copy versus alias choice and closes with a real rollback, which is exactly what interviewers want to hear about.

---

## 10. Try This Today

You can practise every command in this lesson for free on the Developer Sandbox for Red Hat OpenShift, which gives you a project after signing up with a free Red Hat account. OpenShift Local on your laptop works too if you have 16 GB of RAM to spare.

- **Import:** `oc import-image hello:v1 --from=quay.io/openshift/origin-hello-openshift:latest --confirm`.
- **Promote:** `oc tag hello:v1 hello:prod`, then check `oc get istag`.
- **Deploy:** `oc create deployment hello --image=hello:prod` after `oc set image-lookup hello`, then add a trigger with `oc set triggers deployment/hello --from-image=hello:prod -c hello`.
- **Roll back:** import a second image as `hello:v2`, promote it, then use `oc describe is hello` to tag the old digest back onto `prod` and watch the pods change.

---

## 11. Key Takeaways

- An image stream tag is a named pointer that resolves to a digest and keeps a history of earlier digests.
- A default `oc tag` copies the current digest; `--alias=true` makes the tag follow its source.
- Production should point at a copied tag that moves only on deliberate promotion.
- An image change trigger on the Deployment rolls out automatically whenever the tag moves.
- Rollback is `oc tag` of an old digest from `oc describe is`, limited only by how much history pruning keeps.
- Next up is **Image registry**, which explains where image layers actually live and how OpenShift nodes pull them from registries.
