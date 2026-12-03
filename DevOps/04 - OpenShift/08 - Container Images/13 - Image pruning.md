# Image pruning

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-pruning

Veer was a site reliability engineer at a logistics company in Gurugram. The company ran its shipment tracking, billing and driver apps on an OpenShift cluster in its own data centre, with about 120 BuildConfigs across 30 projects. The internal registry sat on a 1 TiB persistent volume. One Monday at 9:15 AM the build channel lit up: 38 builds had failed in an hour, all at the push step, all with `no space left on device`. The registry volume was 97% full.

Veer did what felt logical and deleted 60 old image streams with `oc delete is`. Usage did not move by even 1 GiB. Digging further, Veer found the real cause: a year earlier someone had suspended the nightly image pruner after it failed once, and nobody turned it back on. Twelve months of images, roughly 9,000 of them, were still sitting on disk. Developers were blocked and every hour of delay pushed back a release the operations team had promised to 2,000 delivery partners. This lesson is how Veer cleaned it up without breaking a single running app.

![Map of this topic. At the top is Image pruning in a black box. Below it, inside a dashed box, are six parts: soft versus hard prune, API objects or blobs. Prune by hand with oc adm prune images. What gets kept, images in use, recent and newest. Veer's full registry, 97% and failing pushes. The nightly pruner, the ImagePruner resource. And interview questions, what they really ask.](../images/openshift-image-pruning/1796026159416-579034546.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Pruning Actually Is

> 💡 **In one line**
> 
> Image pruning is the OpenShift process that finds images no workload, build or recent tag revision still needs, removes their history from image streams and their Image objects from the API, and deletes the matching layer blobs from the internal registry so the storage is actually freed.

Images on OpenShift live in two places. The API holds metadata: Image objects and image stream tag history. The registry holds the real bytes: layer blobs and manifests. Deleting an image stream only removes metadata pointers. The bytes stay until something walks through both places and cleans them together. That something is the pruner.

Pruning is careful by design. It never removes an image that a running pod, a Deployment, a build or a recent tag revision refers to. That is why it is safe to run every night on a busy production cluster.

---

## 2. Soft Prune and Hard Prune

OpenShift has two kinds of image pruning, and they solve different problems.

|  | Soft prune | Hard prune |
|---|---|---|
| Command | `oc adm prune images` or the ImagePruner job | `/usr/bin/dockerregistry -prune=delete` inside the registry pod |
| What it removes | Unused Image objects, tag history and their blobs | Orphaned blobs that no Image object refers to |
| Who runs it | The nightly CronJob, or an admin by hand | An admin, during a planned window |
| Registry state | Stays fully online | Must be switched to read only first |
| How often | Every night | Rarely, after failed prunes or big cleanups |
| Risk | Low, keep rules protect used images | Low if read only is set, data loss if not |

Soft pruning handles almost everything. Hard pruning is the deep clean for blobs that soft pruning cannot see, which build up when pushes are interrupted, prunes fail halfway, or Image objects are deleted without the registry being cleaned.

![Soft prune flow in two rows. Top row from left to right: start prune, from the job or oc adm. Find images in use, by pods, builds and workloads. Apply keep rules, revisions and age, highlighted in yellow. An arrow goes down to the second row: trim tag history, old entries removed. Delete blobs, the layers in the registry. Delete Images, the API objects are gone, shown in black as the final step.](../images/openshift-image-pruning/1796026161934-241612017.png)

*Soft pruning first decides what must stay, then removes everything else in a safe order.*

---

## 3. What the Pruner Always Keeps

Before deleting anything, the pruner builds a list of images that are still needed. An image is kept if any of these is true:

- **A workload uses it:** it is referenced by a pod, ReplicaSet, Deployment, DeploymentConfig, ReplicationController, StatefulSet, DaemonSet, Job or CronJob.
- **A build uses it:** it is the builder image or output of a Build or BuildConfig.
- **It is among the newest revisions:** it is within the latest N revisions of a tag, set by `keepTagRevisions` or `--keep-tag-revisions`. The default is 3.
- **It is young:** it was created more recently than `keepYoungerThanDuration` or `--keep-younger-than`. The default is 60 minutes.

Everything else is a candidate. With the default settings, if a tag has eight revisions and none of the older five is used by a workload, those five go.

> **Note**
> 
> The age rule protects images that were just pushed but are not yet referenced by a Deployment. Without it, the pruner could delete an image between the end of a build and the start of its rollout.

---

## 4. The Nightly ImagePruner

On OpenShift 4 the Image Registry Operator manages a resource called `ImagePruner`, always named `cluster`. It creates a CronJob called `image-pruner` in the `openshift-image-registry` project. The first thing Veer checked was that CronJob. This output is from an OpenShift 4.16 cluster; your ages will differ.

```bash
oc get cronjob image-pruner -n openshift-image-registry
```

*Shows the schedule and whether the job is suspended.*

```plaintext
NAME           SCHEDULE    TIMEZONE   SUSPEND   ACTIVE   LAST SCHEDULE   AGE
image-pruner   0 0 * * *   <none>     True      0        384d            2y41d
```

`SUSPEND True` and a last run 384 days ago told the whole story. Veer then set the pruner up properly with a policy the team agreed on:

```yaml
apiVersion: imageregistry.operator.openshift.io/v1
kind: ImagePruner
metadata:
  name: cluster
spec:
  schedule: "30 1 * * *"
  suspend: false
  keepTagRevisions: 5
  keepYoungerThanDuration: 72h
  ignoreInvalidImageReferences: true
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 3
  logLevel: Normal
```

*Apply with `oc apply -f imagepruner.yaml`. It runs at 1:30 AM, keeps 5 revisions per tag and anything younger than three days.*

- **schedule:** a standard cron expression. The default is midnight every day.
- **suspend:** pauses the CronJob. Leave it false; fix failures instead of suspending.
- **keepTagRevisions and keepYoungerThanDuration:** the two keep rules from the previous section.
- **ignoreInvalidImageReferences:** lets the job continue when some pod refers to an image name it cannot parse, instead of failing the whole run.
- **successfulJobsHistoryLimit and failedJobsHistoryLimit:** how many finished job pods to keep so you can read their logs.

To test the new policy without waiting for 1:30 AM, start a one off job from the CronJob and follow its logs:

```bash
oc create job prune-now --from=cronjob/image-pruner -n openshift-image-registry
oc logs -f job/prune-now -n openshift-image-registry
```

---

## 5. Running oc adm prune images by Hand

The same logic is available on the command line. It needs a user with the `system:image-pruner` cluster role who logged in with a token, not the installer kubeconfig certificate, because the command also talks to the registry. If you run it from outside the cluster, expose the registry's default route and pass it with `--registry-url`.

```bash
oc adm policy add-cluster-role-to-user system:image-pruner veer
oc login https://api.ocp.example.com:6443 -u veer
oc adm prune images --keep-tag-revisions=5 --keep-younger-than=72h \
  --registry-url=default-route-openshift-image-registry.apps.ocp.example.com
```

*Without `--confirm` this is a dry run. It prints what it would delete and changes nothing.*

This is a trimmed dry run from Veer's cluster. The exact section headings vary a little between `oc` versions.

```plaintext
Dry run enabled - no modifications will be made. Add --confirm to remove images

Deleting references from image streams to images ...
STREAM                    IMAGE                     TAGS
billing/invoice-api       sha256:0a51c3e9f2b4...    latest
tracking/shipment-api     sha256:8d27e1a40c9f...    latest, 4.2.1
...

Deleting registry layer blobs ...
BLOB
sha256:1f7d0b2a6e88...
...

Deleting images from server ...
IMAGE
sha256:0a51c3e9f2b4...
...

Summary: deleted 41237 objects
```

| Flag | What it does | Default |
|---|---|---|
| `--keep-tag-revisions` | Revisions to keep per tag | 3 |
| `--keep-younger-than` | Keep images newer than this duration | 60m |
| `--prune-over-size-limit` | Prune images larger than the project's LimitRange allows; cannot be combined with the two keep flags | off |
| `--confirm` | Actually delete; without it the run is a dry run | off |
| `--registry-url` | Registry address to use when the internal service name is not reachable | auto detected |
| `--prune-registry` | Also delete blobs in the registry; false removes only API objects | true |

When the dry run looks right, run the same command with `--confirm`. On Veer's cluster that freed 417 GiB in about 25 minutes.

---

## 6. Hard Pruning Orphaned Blobs

After the soft prune the volume still held about 290 GiB more than the image streams accounted for. Those were orphaned blobs from a year of interrupted pushes and the deleted image streams. Hard pruning removes them, but the registry must be read only while it runs, otherwise a push in progress could lose a layer.

![Hard prune steps from top to bottom. Set the registry to read only, so pushes pause. Grant the pruner role to the registry service account. Run prune=check to count orphaned blobs, highlighted in yellow. Run prune=delete to remove the orphaned blobs. Make the registry writable again, with the space reclaimed, shown in black.](../images/openshift-image-pruning/1796026162745-941807549.png)

*Hard pruning is a short maintenance window: read only, check, delete, writable.*

```bash
oc patch configs.imageregistry.operator.openshift.io/cluster --type=merge -p '{"spec":{"readOnly":true}}'
sa=$(oc get deploy/image-registry -n openshift-image-registry -o jsonpath='{.spec.template.spec.serviceAccountName}')
oc adm policy add-cluster-role-to-user system:image-pruner -z "$sa" -n openshift-image-registry
oc -n openshift-image-registry exec deploy/image-registry -- /bin/sh -c '/usr/bin/dockerregistry -prune=check'
```

*Switch to read only, give the registry's own service account the pruner role, then do a dry run.*

```plaintext
Would delete 48211 blobs
Would free up 287.412 GiB of disk space
Use -prune=delete to actually delete the data
```

```bash
oc -n openshift-image-registry exec deploy/image-registry -- /bin/sh -c '/usr/bin/dockerregistry -prune=delete'
oc patch configs.imageregistry.operator.openshift.io/cluster --type=merge -p '{"spec":{"readOnly":false}}'
```

*Delete the blobs for real, then make the registry writable again. Do not forget the second command.*

```plaintext
Deleted 48211 blobs
Freed up 287.412 GiB of disk space
config.imageregistry.operator.openshift.io/cluster patched
```

---

## 7. Veer's Registry, Fixed Properly

Here is the full sequence Veer followed that Monday, with builds back by lunch.

1. **Confirm the cause:** `oc get cronjob image-pruner` showed the pruner suspended for 384 days.
2. **Agree the policy:** keep 5 revisions per tag and anything younger than 72 hours.
3. **Dry run:** `oc adm prune images` without `--confirm`, checked that no prod image appeared in the list.
4. **Soft prune:** the same command with `--confirm`, freeing 417 GiB.
5. **Hard prune:** a 20 minute read only window at 1 PM, freeing another 287 GiB.
6. **Turn on the nightly job:** applied the ImagePruner with `suspend: false`.
7. **Alert early:** added an alert at 75% usage on the registry volume.

The volume went from 97% to 28%. The 38 failed builds were rerun and all passed. Over the next month the nightly pruner kept usage between 30% and 35% with no manual work.

> 💡 **Fix the job, do not suspend it**
> 
> The pruner had been suspended because one run failed on a pod with an invalid image reference. Setting `ignoreInvalidImageReferences: true` and reading the job logs would have fixed it in ten minutes. Suspending it cost a year of storage and a morning of blocked builds.

---

## 8. Common Myths

**✅ Pros**

- Reality: `oc delete is` removes metadata only; blobs stay until pruning.
- Reality: the pruner never removes images that running pods or recent revisions use.
- Reality: OpenShift 4 already ships a nightly pruner; you only tune it.
- Reality: hard pruning is safe when the registry is read only during the run.

**❌ Cons**

- Myth: deleting image streams frees registry space immediately.
- Myth: pruning can break running applications at random.
- Myth: you have to write your own cleanup CronJob.
- Myth: hard pruning is too dangerous to ever run.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Suspending the pruner after one failure | Storage grows silently for months | Read the job logs and fix the cause |
| Running with `--confirm` first | No chance to spot a needed image in the list | Always do a dry run first |
| Hard pruning a writable registry | A push in progress can lose layers | Set `readOnly: true` before, false after |
| Setting `keepTagRevisions` to 1 | No old digests left for rollback | Keep at least the last few releases |
| Logging in with the installer kubeconfig | The command cannot authenticate to the registry | Use a user with a token and the pruner role |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does deleting an image stream not free space? | Blobs live in the registry; only pruning removes them |
| Soft prune versus hard prune? | Soft removes unused images and their blobs; hard removes orphaned blobs with the registry read only |
| What does the pruner keep? | Images used by workloads or builds, the newest N revisions, and anything younger than the age limit |
| How is pruning automated on OpenShift 4? | The ImagePruner resource and the image-pruner CronJob, daily at midnight by default |
| Registry is full and pushes fail. What do you do? | Check the pruner, dry run, soft prune, then hard prune in a read only window, then alert on usage |

#### A weak answer and a strong one

> I would delete old image streams and maybe increase the size of the registry volume.

> Deleting image streams only removes metadata, so first I check whether the image-pruner CronJob is running. I dry run oc adm prune images with our keep rules, confirm no production image is listed, and run it with confirm. If space is still missing I set the registry read only and run dockerregistry -prune=check and then delete for orphaned blobs. Last time this took our registry from 97% to 28%, and I added an alert at 75%.

The strong answer shows the candidate knows where the bytes actually live and follows a safe order, dry run before delete.

---

## 11. Try This Today

Use OpenShift Local on your laptop, which is free and gives you cluster admin rights. The Developer Sandbox will not work here because pruning needs a cluster role.

- **Make some images:** `oc new-app nodejs~https://github.com/sclorg/nodejs-ex --name=demo`, then run `oc start-build demo --follow` three more times.
- **See the history:** `oc describe is/demo` and count the revisions behind `latest`.
- **Read the pruner:** `oc get imagepruner cluster -o yaml` and `oc get cronjob image-pruner -n openshift-image-registry`.
- **Dry run:** `oc adm prune images --keep-tag-revisions=1 --keep-younger-than=0s --prune-registry=false` and check which demo images would go and why the running one stays.

---

## 12. Key Takeaways

- Image metadata lives in the API and the bytes live in the registry; pruning cleans both together.
- The pruner keeps images used by workloads or builds, the newest revisions per tag and anything recent.
- OpenShift 4 runs the ImagePruner CronJob every night by default; tune it, never leave it suspended.
- Always dry run `oc adm prune images` before adding `--confirm`.
- Hard pruning removes orphaned blobs and needs the registry in read only mode while it runs.
- Next up is **BuildConfig**, which explains how OpenShift turns source code into images on the cluster itself.
