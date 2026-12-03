# Finalizers

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-finalizers

Advik joined the platform team of an OTT streaming company in Mumbai. The team ran an in house operator on OpenShift: developers created a `MediaBucket` custom resource, and the operator made an S3 bucket in ap-south-1 for video renditions. In March, during a cleanup, someone uninstalled the operator first and then deleted 14 test namespaces. Every namespace hung in `Terminating`.

A senior engineer found a quick fix on a forum: patch the finalizers away. Within a minute all 14 namespaces disappeared. Eight months later, finance flagged an AWS line nobody could explain: 14 buckets holding 18 TB of test renditions, costing about ₹38,000 a month. The namespaces were gone, but the buckets they owned were never deleted. Advik was asked to find out why, and to make sure it never happened again. The answer is one small field called `finalizers`.

![Map of this topic. A black header node reads Finalizers and points to six parts. What a finalizer is, a hold on deletion. Stuck Terminating, how to debug it. How deletion works, deletionTimestamp first. Removing one by hand, only after cleanup. Writing finalizer logic, add, clean, remove. And interview questions, what they really ask.](../images/openshift-finalizers/1796023618465-820632858.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Finalizer Is

> 💡 **In one line**
> 
> A finalizer is a string in an object's metadata.finalizers list that tells the API server not to remove the object until some controller has finished its cleanup and removed that string.

Without finalizers, deleting an object removes it from etcd right away. That is fine for a ConfigMap. It is a disaster for a custom resource that represents something outside the cluster, such as an S3 bucket, a DNS record or a database user. The controller would never get a chance to clean up, because the object it reads is already gone.

A finalizer turns delete into a two step conversation: the user asks, the controller cleans up and signs off, and only then does the object go away. Here is a MediaBucket after the operator has added its finalizer:

```yaml
apiVersion: media.example.in/v1alpha1
kind: MediaBucket
metadata:
  name: trailers-test
  namespace: media-test
  finalizers:
    - media.example.in/bucket-cleanup
spec:
  bucketName: ott-trailers-test-ap-south-1
  region: ap-south-1
```

*The finalizer name is domain qualified, so it is clear which controller owns it.*

> A finalizer is a promise: someone will clean up before this object disappears. Removing it by hand breaks the promise.

---

## 2. How Deletion Works with Finalizers

![Deletion with a finalizer in two rows. First row: oc delete, the user asks for removal. The API server sets deletionTimestamp and the object stays, shown as Terminating. The controller, highlighted in yellow, notices and runs its cleanup. Second row: external cleanup, the S3 bucket is deleted. The finalizer is removed by patching metadata, highlighted in yellow. Finally, in black, the object is deleted and gone from etcd.](../images/openshift-finalizers/1796023619190-182669042.png)

*The API server only deletes the object once the finalizers list is empty.*

When you delete an object that has finalizers, the API server does not remove it. It sets `metadata.deletionTimestamp` and leaves everything else. The object is now read only for new finalizers but still visible. Its controller sees an update event, runs cleanup, and removes its own string. When the list is empty, the API server deletes the object for real.

```bash
oc delete mediabucket trailers-test -n media-test --wait=false
oc get mediabucket trailers-test -n media-test -o jsonpath='{.metadata.deletionTimestamp} {.metadata.finalizers}{"\n"}'
```

*--wait=false returns at once instead of waiting for the finalizer.*

```plaintext
mediabucket.media.example.in "trailers-test" deleted
2026-11-30T07:21:44Z ["media.example.in/bucket-cleanup"]
```

The word *deleted* in the first line is misleading. It means the API server accepted the request. The second line proves the object still exists, waiting for its controller.

Finalizers also power cascading deletion. `oc delete deployment api --cascade=foreground` adds the `foregroundDeletion` finalizer to the Deployment, so the garbage collector removes its ReplicaSets and pods first and the Deployment last. The default, `--cascade=background`, deletes the owner at once and lets the garbage collector clean children afterwards. `--cascade=orphan` keeps the children running and only strips their ownerReferences, which is handy when you want to recreate an owner without restarting pods.

---

## 3. Finalizers You Already Meet

You see finalizers every week on OpenShift, even if you never wrote one.

| Finalizer | Found on | What it protects |
|---|---|---|
| kubernetes.io/pvc-protection | PersistentVolumeClaims | A PVC is not removed while a pod still uses it |
| kubernetes.io/pv-protection | PersistentVolumes | A PV is not removed while bound to a claim |
| kubernetes (in spec.finalizers) | Namespaces | All content is deleted before the namespace goes |
| foregroundDeletion | Any owner object | Children are deleted before the owner |
| orphan | Any owner object | Children are kept and their ownerReferences removed |
| service.kubernetes.io/load-balancer-cleanup | LoadBalancer Services | The cloud load balancer is deleted first |
| Operator specific names | Custom resources | External resources the operator created |

A PVC stuck in Terminating is the classic case: some pod still mounts it. Delete or scale down that pod and the protection finalizer goes away by itself.

---

## 4. Writing Finalizer Logic in a Controller

Every controller that creates something outside the cluster needs the same three moves: add the finalizer before creating anything, clean up when deletionTimestamp appears, then remove the finalizer. Here is the logic of Advik's MediaBucket controller in Python. In Go, controller-runtime gives you `controllerutil.AddFinalizer` and `RemoveFinalizer` for the same steps.

```python
import boto3

GROUP = "media.example.in"
VERSION = "v1alpha1"
PLURAL = "mediabuckets"
FINALIZER = "media.example.in/bucket-cleanup"

s3 = boto3.resource("s3")


def patch_finalizers(custom, obj, finalizers):
    meta = obj["metadata"]
    body = {"metadata": {"finalizers": finalizers, "resourceVersion": meta["resourceVersion"]}}
    custom.patch_namespaced_custom_object(
        GROUP, VERSION, meta["namespace"], PLURAL, meta["name"], body
    )


def ensure_bucket(name, region):
    if s3.Bucket(name).creation_date is not None:
        return
    s3.create_bucket(Bucket=name, CreateBucketConfiguration={"LocationConstraint": region})


def delete_bucket(name):
    bucket = s3.Bucket(name)
    try:
        bucket.object_versions.all().delete()
        bucket.delete()
    except s3.meta.client.exceptions.NoSuchBucket:
        pass


def reconcile(custom, obj):
    meta = obj["metadata"]
    spec = obj["spec"]
    finalizers = meta.get("finalizers", [])
    if meta.get("deletionTimestamp"):
        if FINALIZER in finalizers:
            delete_bucket(spec["bucketName"])
            patch_finalizers(custom, obj, [f for f in finalizers if f != FINALIZER])
        return
    if FINALIZER not in finalizers:
        patch_finalizers(custom, obj, finalizers + [FINALIZER])
        return
    ensure_bucket(spec["bucketName"], spec.get("region", "ap-south-1"))
```

*mediabucket_reconcile.py: the finalizer is added first, and removed only after the bucket is really gone.*

- **Add first, create second:** if the controller crashed after creating the bucket but before adding the finalizer, a delete would leak the bucket.
- **Cleanup must be idempotent:** a bucket that is already gone counts as success, so a retry after a crash does not get stuck.
- **Send resourceVersion:** the patch fails with a 409 Conflict if the object changed meanwhile, so you never wipe another controller's finalizer.
- **Only remove your own string:** other controllers may have their own entries in the same list.

> **Note**
> 
> Once deletionTimestamp is set, the API server rejects adding new finalizers to that object. You can only remove them. So the finalizer has to be in place long before anyone deletes.

---

## 5. Debugging an Object Stuck in Terminating

Advik reproduced the March cleanup on a staging cluster: operator uninstalled, then the namespace deleted. The namespace status tells you exactly what is blocking it.

```bash
oc get namespace media-test -o jsonpath='{range .status.conditions[*]}{.type}={.status} {.message}{"\n"}{end}'
```

```plaintext
NamespaceDeletionDiscoveryFailure=False All resources successfully discovered
NamespaceDeletionGroupVersionParsingFailure=False All legacy kube types successfully parsed
NamespaceDeletionContentFailure=False All content successfully deleted, may be waiting on finalization
NamespaceContentRemaining=True Some resources are remaining: mediabuckets.media.example.in has 2 resource instances
NamespaceFinalizersRemaining=True Some content in the namespace has finalizers remaining: media.example.in/bucket-cleanup in 2 resource instances
```

Notice the order of the conditions. Discovery, parsing and content deletion all succeeded. Only the last two are True, and they name both the resource type and the finalizer string. That tells you which operator to look for before you run a single extra command.

The namespace is not the problem. Two MediaBuckets inside it are waiting for a controller that no longer exists. When the message is less clear, list everything left in the namespace:

```bash
oc api-resources --verbs=list --namespaced -o name \
  | xargs -n 1 oc get --show-kind --ignore-not-found -n media-test
```

*Asks every namespaced API for leftovers. It is slow on big clusters but finds anything.*

```plaintext
NAME                                         AGE
mediabucket.media.example.in/trailers-test   212d
mediabucket.media.example.in/promos-test     212d
```

![Decision flow for a stuck object in two rows. First row: a black node, stuck Terminating for over 10 minutes. Next, read its finalizers to see who owns this hold. Then a yellow node: is the owning controller running? Second row has two outcomes. Yes: read its logs and fix the real error. No: clean up by hand, then remove the finalizer.](../images/openshift-finalizers/1796023619908-52753441.png)

*A stuck finalizer is a symptom. The fix is almost always about the controller that owns it.*

---

## 6. Removing a Finalizer by Hand, Safely

Sometimes the owning controller is gone for good. Removing the finalizer is then acceptable, but only after you have done the cleanup the controller would have done.

1. **Identify the owner:** the finalizer name usually matches the operator's API group.
2. **Check the controller:** is the operator installed and running? If yes, fix it instead.
3. **Find the external resource:** read the object's spec and status, for example `spec.bucketName`.
4. **Clean it up yourself:** delete the bucket, DNS record or database user, and note it in the ticket.
5. **Then remove the finalizer:** with a targeted patch, not a blanket script across all namespaces.

```bash
aws s3 rb s3://ott-trailers-test-ap-south-1 --force
oc patch mediabucket trailers-test -n media-test --type=json -p '[{"op":"remove","path":"/metadata/finalizers/0"}]'
```

*--force empties the bucket first. If the bucket has versioning on, delete old versions too, or rb fails.*

```plaintext
remove_bucket: ott-trailers-test-ap-south-1
mediabucket.media.example.in/trailers-test patched
```

---

## 7. Advik's Fix: Uninstall in the Right Order

The real root cause was order. The operator was removed while its custom resources still existed, so nothing could honour their finalizers. Advik wrote a runbook and added it to the team's offboarding pipeline.

```bash
oc delete mediabuckets --all -n media-test
oc wait --for=delete mediabuckets --all -n media-test --timeout=300s
oc delete namespace media-test
```

*Delete custom resources while the operator is still running, wait until they are gone, and only then delete namespaces or uninstall the operator.*

```plaintext
mediabucket.media.example.in "promos-test" deleted
mediabucket.media.example.in "trailers-test" deleted
mediabucket.media.example.in/promos-test condition met
mediabucket.media.example.in/trailers-test condition met
namespace "media-test" deleted
```

Advik also cleaned the 14 orphaned buckets by hand after confirming with each team, which cut ₹38,000 from the monthly bill, and added an alert for any custom resource in Terminating for more than 30 minutes.

> 💡 **What changed**
> 
> Nobody removed a finalizer by hand in the new process. The operator stayed installed until its last MediaBucket was gone, so every bucket was cleaned up by the code designed to do it.

---

## 8. Common Myths

**✅ Pros**

- Reality: a stuck finalizer is a signal that cleanup has not happened yet.
- Reality: oc delete printing deleted only means the request was accepted.
- Reality: finalizers are plain strings; any controller, including yours, can use them.
- Reality: removing a finalizer skips cleanup, it does not perform it.

**❌ Cons**

- Myth: a stuck finalizer is a Kubernetes bug you should patch away.
- Myth: once delete returns, the object is gone.
- Myth: finalizers are a special feature only for built in resources.
- Myth: patching finalizers to null cleans up everything properly.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Patching finalizers to null in a loop | Cloud resources leak and keep costing money | Find the owner and clean up first |
| Uninstalling the operator before its CRs | Every CR hangs in Terminating | Delete CRs, wait, then uninstall |
| Adding the finalizer after creating the resource | A crash in between leaks the resource | Add the finalizer first |
| Cleanup that fails if already done | Object stuck forever after a retry | Treat not found as success |
| Using a bare finalizer name | API server warns and owners are unclear | Use a domain qualified name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a finalizer? | A metadata entry that blocks deletion until a controller removes it |
| What happens on delete? | deletionTimestamp is set, object stays until finalizers list is empty |
| Namespace stuck Terminating? | Read status conditions, find resources with finalizers, check their controller |
| When is removing one by hand OK? | Only after the external cleanup is done or confirmed unnecessary |
| Name built in finalizers | pvc-protection, pv-protection, foregroundDeletion, orphan |

#### A weak answer and a strong one

> If a namespace is stuck I patch the finalizers to null and it gets deleted.

> A finalizer blocks deletion until its controller cleans up. For a stuck namespace I read its status conditions, find which resources still have finalizers, and check whether their operator is running. If it is, I fix the operator. If it is gone, I clean up the external resource myself and only then remove the finalizer. We once leaked 14 S3 buckets by skipping that step, so our runbook now deletes custom resources before uninstalling the operator.

The weak answer is exactly the habit that caused Advik's ₹38,000 a month leak. Interviewers listen for whether you understand what the finalizer was protecting.

---

## 11. Try This Today

This needs only a free cluster, such as OpenShift Local or `kind`, and about 15 minutes.

- **Create:** a ConfigMap with `metadata.finalizers: ["example.com/demo"]` in its YAML.
- **Delete it:** with `oc delete configmap demo --wait=false`, then read its deletionTimestamp with jsonpath.
- **Try to add:** a second finalizer with `oc patch` and read the error the API server returns.
- **Release it:** remove the finalizer with the JSON patch from section 6 and confirm the ConfigMap is gone.

---

## 12. Key Takeaways

- A finalizer holds an object in Terminating until its controller removes it.
- Delete sets deletionTimestamp first; the object disappears only when the finalizers list is empty.
- Controllers add the finalizer before creating external resources and remove it after cleanup.
- A stuck finalizer means cleanup is pending; find the owning controller before touching it.
- Delete custom resources before uninstalling their operator.
- Next up is **Custom resources lifecycle**, which ties creation, validation, reconciliation, upgrades and deletion of a custom resource into one picture.
