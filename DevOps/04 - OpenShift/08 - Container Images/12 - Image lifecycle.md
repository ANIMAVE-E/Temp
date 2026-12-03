# Image lifecycle

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-lifecycle

Sara was the platform engineer at a food delivery startup in Hyderabad. The company ran 14 microservices on an OpenShift cluster, and the busiest of them was `order-service`. One Friday at 8:40 PM, release 3.4.0 went out with a bug in coupon calculation. About one order in five failed at checkout, right in the dinner rush. The obvious fix was to roll back to 3.3.2, which had been running fine all week.

That is where things fell apart. Every build pushed to the same `latest` tag, so nobody could say which image had been 3.3.2. A cleanup script written months earlier had deleted image streams older than seven days. Sara had to rebuild 3.3.2 from Git, wait 22 minutes for the build and tests, and redeploy. The outage lasted 70 minutes and the company paid out about ₹4.5 lakh in refunds and goodwill coupons. The same week, the internal registry hit 410 GiB of its 500 GiB volume, full of images nobody could explain. Sara realised the team had no lifecycle for images at all, only a habit of pushing them.

![Map of this topic. At the top is Image lifecycle in a black box. Below it, inside a dashed box, are six parts: six stages, from build to delete. Run and roll back, by moving one tag. Where images live, Image, ImageStream and tag. Retire and delete, by untagging, expiring and pruning. Promote by digest, from dev to prod projects. And interview questions, what they really ask.](../images/openshift-image-lifecycle/1796025998542-512461395.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Image Lifecycle Actually Is

> 💡 **In one line**
> 
> The image lifecycle is the planned path every container image takes from the moment it is built, through storage, promotion and running in production, until it is retired and its storage is reclaimed, with clear rules at each step about who moves it and how long it stays.

On plain Kubernetes, an image is just a string in a Deployment. OpenShift adds API objects that track images, so the lifecycle becomes something you can see and control with `oc`. The internal registry stores the actual layers, while image streams record which digest each tag pointed to and when.

A good lifecycle answers four questions for any image in the cluster: where did it come from, which environments has it reached, what is running it right now, and when can it be deleted. Sara's team could answer none of them that Friday.

---

## 2. The Six Stages

Every image passes through the same six stages, whether you build on the cluster or in an external pipeline.

![Six stages of an image in two rows. Top row from left to right: 1. Build, on the cluster or in CI. 2. Store, in the registry and an image stream. 3. Promote, with oc tag by digest, highlighted in yellow. An arrow goes down to the second row: 4. Run, where pods pull the digest. 5. Retire, where tags are removed or expire. 6. Delete, where the pruner frees space, shown in black as the final step.](../images/openshift-image-lifecycle/1796025999361-117290034.png)

*Promotion moves a digest, not a rebuild. Deletion only happens after an image is retired.*

| Stage | What happens | OpenShift object or command |
|---|---|---|
| Build | Source becomes an image with a unique digest | BuildConfig, `oc start-build`, Tekton |
| Store | Layers go to a registry, metadata to the API | Internal registry, ImageStream, Image |
| Promote | The same digest is tagged for the next environment | `oc tag`, `skopeo copy` |
| Run | Pods pull the digest the tag points to | Deployment with an image trigger |
| Retire | Tags are removed or set to expire | `oc tag -d`, Quay tag expiry |
| Delete | Unreferenced images and blobs are removed | ImagePruner, `oc adm prune images` |

---

## 3. Where an Image Lives on OpenShift

Three API objects describe an image, and mixing them up is the most common source of confusion.

- **Image:** a cluster scoped object, one per unique digest, holding the manifest metadata. You see it with `oc get images`, which needs cluster admin rights.
- **ImageStream:** a namespaced object that groups tags for one application, like a repository view with history.
- **ImageStreamTag:** one tag inside a stream, such as `order-service:3.4.0`, pointing to exactly one Image right now and remembering the ones it pointed to before.

Here is the stream in Sara's dev project after a few builds. This output is from an OpenShift 4.18 cluster; your digests and ages will differ.

```bash
oc describe is/order-service -n orders-dev
```

*Shows every tag in the stream and the history of digests behind each one.*

```plaintext
Name:              order-service
Namespace:         orders-dev
Created:           8 months ago
Labels:            app=order-service
Annotations:       <none>
Image Repository:  image-registry.openshift-image-registry.svc:5000/orders-dev/order-service
Image Lookup:      local=false
Unique Images:     3
Tags:              2

3.4.0
  no spec tag

  * image-registry.openshift-image-registry.svc:5000/orders-dev/order-service@sha256:7c1e4b90d2
      2 hours ago

latest
  no spec tag

  * image-registry.openshift-image-registry.svc:5000/orders-dev/order-service@sha256:7c1e4b90d2
      2 hours ago
    image-registry.openshift-image-registry.svc:5000/orders-dev/order-service@sha256:52ab88f3c1
      3 days ago
    image-registry.openshift-image-registry.svc:5000/orders-dev/order-service@sha256:19fd03ae77
      9 days ago
```

The star marks the current digest. The lines under it are the tag history. That history is what makes a fast rollback possible, and it is also what the pruner uses later to decide which old images are still worth keeping. Digests are shortened here for reading; real ones are 64 hex characters.

---

## 4. Promoting by Digest Across Projects

Sara's new rule was simple: build once in `orders-dev`, then promote the exact same digest to `orders-prod`. No rebuilds per environment, because a rebuild can pull newer base layers and give you an image nobody tested.

```bash
oc policy add-role-to-user system:image-puller \
  system:serviceaccount:orders-prod:default -n orders-dev

oc tag orders-dev/order-service:3.4.0 orders-prod/order-service:3.4.0
oc tag orders-prod/order-service:3.4.0 orders-prod/order-service:prod
```

*First let pods in the prod project pull from the dev project. Then copy the 3.4.0 tag across and point the prod tag at it.*

```plaintext
clusterrole.rbac.authorization.k8s.io/system:image-puller added: "system:serviceaccount:orders-prod:default"
Tag orders-prod/order-service:3.4.0 set to orders-dev/order-service@sha256:7c1e4b90d2.
Tag orders-prod/order-service:prod set to orders-prod/order-service@sha256:7c1e4b90d2.
```

Notice the output: `oc tag` resolved the source tag to its digest. The prod tag now points to that digest and will not change even if someone pushes a new 3.4.0 to dev later. If you want a tag that follows another tag, you have to ask for it with `--alias`, and you rarely want that for production.

#### Images built outside the cluster

Some teams build in GitHub Actions and push to Quay. The image stream can still track those images, so promotion and rollback work the same way.

```yaml
apiVersion: image.openshift.io/v1
kind: ImageStream
metadata:
  name: order-service
  namespace: orders-prod
spec:
  lookupPolicy:
    local: true
  tags:
    - name: "3.3.2"
      from:
        kind: DockerImage
        name: quay.example.com/food/order-service:3.3.2
      importPolicy:
        scheduled: false
      referencePolicy:
        type: Local
```

*`lookupPolicy.local` lets a Deployment use the short name `order-service:prod`. `referencePolicy: Local` makes pods pull through the internal registry, which caches the layers.*

---

## 5. Running and Rolling Back

The Deployment should not hard code a digest that someone edits by hand. Instead, an image trigger watches the `prod` tag and updates the Deployment whenever the tag moves.

```bash
oc set triggers deployment/order-service \
  --from-image=order-service:prod -c order-service -n orders-prod
```

*Adds the `image.openshift.io/triggers` annotation so a tag change rolls out the new digest.*

```plaintext
deployment.apps/order-service triggers updated
```

![Release and rollback flow from top to bottom. A new build is pushed and 3.4.0 gets a new digest. The tag history grows and old digests stay listed. The prod tag moves with oc tag 3.4.0 to prod, highlighted in yellow. The image trigger fires and the Deployment rolls out. If healthy, keep 3.4.0 and older digests age out, shown in black. If broken, roll back with oc tag 3.3.2 to prod, shown in grey.](../images/openshift-image-lifecycle/1796026000009-841993843.png)

*A rollback is just moving the prod tag back to a digest that is still stored.*

With this in place, a rollback is one command, and it works because 3.3.2 still exists in the stream:

```bash
oc tag orders-prod/order-service:3.3.2 orders-prod/order-service:prod
oc rollout status deployment/order-service -n orders-prod
```

```plaintext
Tag orders-prod/order-service:prod set to orders-prod/order-service@sha256:52ab88f3c1.
Waiting for deployment "order-service" rollout to finish: 2 of 6 updated replicas are available...
Waiting for deployment "order-service" rollout to finish: 4 of 6 updated replicas are available...
deployment "order-service" successfully rolled out
```

> **Note**
> 
> A rollback only works if the old image was never deleted. That is why retention rules matter as much as build rules. Keep at least the last few production releases tagged.

---

## 6. Retiring and Deleting Images

Retiring an image means removing the names that point to it. Deleting means freeing the storage. They are two different steps, and OpenShift keeps them separate on purpose.

```bash
oc tag -d orders-dev/order-service:3.1.0
oc adm top imagestreams -n orders-dev
```

*Remove an old tag, then see how much storage each stream uses.*

```plaintext
Deleted tag orders-dev/order-service:3.1.0.
NAME                        STORAGE    IMAGES   LAYERS
orders-dev/order-service    38.42GiB   214      1630
orders-dev/menu-service     11.07GiB   96       802
```

Removing a tag does not free a single byte. The Image object and its layers stay until **pruning** decides nothing needs them. On OpenShift 4 the Image Registry Operator runs an automatic pruner every night by default, keeping the last three revisions of each tag and anything younger than 60 minutes. The next topic covers it in depth.

For images in Quay, PR and test builds can expire on their own. Quay reads the `quay.expires-after` label and removes the tag after that time.

```bash
podman build --label quay.expires-after=2w \
  -t quay.example.com/food/order-service:pr-418 .
podman push quay.example.com/food/order-service:pr-418
```

*PR images expire after two weeks. Release builds skip the label so they stay.*

> 💡 **Retire is a decision, delete is housekeeping**
> 
> Deciding which images to keep is a team policy: keep every production release for 90 days, keep the last 5 builds of each tag, expire PR builds after two weeks. Deleting is what the pruner does once those rules say an image is no longer needed. Sara's old cleanup script mixed the two, and deleted the exact image needed for a rollback.

---

## 7. Sara's Release, Replayed Properly

Three weeks later another release went wrong, this time 3.5.0 with a slow database query. Here is how it went with the new lifecycle.

1. **Build once:** the BuildConfig in `orders-dev` produced 3.5.0 with digest `sha256:a90d...`.
2. **Test that digest:** QA ran against the exact same digest in the staging project.
3. **Promote:** `oc tag` copied 3.5.0 to `orders-prod` and moved the `prod` tag.
4. **Roll out:** the image trigger updated the Deployment and six pods rolled over.
5. **Spot the problem:** p95 latency jumped from 180 ms to 2.1 s within 4 minutes.
6. **Roll back:** `oc tag orders-prod/order-service:3.4.0 orders-prod/order-service:prod`, rollout done in 90 seconds.
7. **Clean up later:** the nightly pruner removed dev images older than the kept revisions, and the registry settled at 180 GiB.

Total customer impact: about six minutes, against 70 minutes the first time. Nothing about the cluster had changed. The difference was that every image now had a name, a history and a retirement plan.

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting a tag only removes a name; storage is freed later by pruning.
- Reality: promoting the same digest is safer than rebuilding per environment.
- Reality: a rollback needs the old image to still exist, so retention is part of release safety.
- Reality: tags move, digests never change; production should track digests.

**❌ Cons**

- Myth: `oc delete is` instantly frees registry space.
- Myth: rebuilding from the same commit gives you the same image.
- Myth: deleting old images aggressively is always good hygiene.
- Myth: a version tag like 3.4.0 is as reliable as a digest.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pushing every build as `latest` | Nobody knows which image is which release | Tag with the version and commit, keep `latest` only for dev |
| Rebuilding for each environment | Prod runs an image QA never tested | Build once, promote the digest with `oc tag` |
| Using `--alias` for prod tags | Prod silently follows changes in dev | Plain `oc tag` so prod pins a digest |
| Custom scripts deleting image streams | Rollback targets vanish, space is not freed | Retire with tags and rules, let the pruner delete |
| Disabling the nightly pruner | Registry volume fills and pushes fail | Tune `keepTagRevisions` instead of turning it off |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an image stream? | Namespaced view of tags with digest history; it stores metadata, not layers |
| How do you promote an image to prod? | Build once, `oc tag` the digest into the prod project, image trigger rolls it out |
| Tag versus digest? | Tags are movable names; a digest is a hash of the manifest and never changes |
| How do you roll back fast? | Move the prod tag to the previous digest that is still in the stream history |
| Why is registry storage growing? | Old revisions and orphaned blobs; removing tags is not enough without pruning |

#### A weak answer and a strong one

> We push the image to the registry and update the Deployment. Old images get deleted when we need space.

> Every image is built once, tagged with its version and commit, and promoted by digest with oc tag from dev to prod. The Deployment has an image trigger on the prod tag, so a rollback is one oc tag back to the previous digest. Retention keeps the last few prod releases, Quay expires PR builds after two weeks, and the nightly ImagePruner reclaims storage. After we set this up our rollback time dropped from 70 minutes to about 90 seconds.

The strong answer walks through the whole lifecycle in order and ties it to a measurable result, which is exactly what an interviewer wants to hear.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local on your laptop. This takes about 20 minutes.

- **Build:** `oc new-app nodejs~https://github.com/sclorg/nodejs-ex --name=demo` and wait for the build.
- **Tag a release:** `oc tag demo:latest demo:1.0.0`, then start a second build with `oc start-build demo --follow`.
- **Look at history:** `oc describe is/demo` and note that `latest` has two digests while 1.0.0 still has one.
- **Roll back:** `oc set triggers deployment/demo --from-image=demo:prod -c demo`, `oc tag demo:1.0.0 demo:prod`, and watch `oc rollout status deployment/demo`.
- **Retire:** `oc tag -d demo:1.0.0` and check that the image still appears in the `latest` history.

---

## 12. Key Takeaways

- An image moves through six stages: build, store, promote, run, retire and delete.
- Image streams record which digest each tag points to and keep the history behind it.
- Build once and promote the same digest with `oc tag`; never rebuild per environment.
- An image trigger on a prod tag turns a rollback into one `oc tag` command.
- Removing tags retires an image; only pruning actually frees registry storage.
- Next up is **Image pruning**, which shows how OpenShift safely removes unused images and blobs and how to tune the nightly pruner.
