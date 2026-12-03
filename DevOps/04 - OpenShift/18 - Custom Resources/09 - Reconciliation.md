# Reconciliation

*OpenShift › Custom Resources*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-reconciliation

Navya was an SRE at a payments startup in Hyderabad. The checkout service leaned on a Redis cache called `orders-cache`, run on OpenShift by an in house operator through a custom resource named `CacheCluster`. On the second night of a Diwali sale, an engineer debugging memory scaled the Redis StatefulSet down to 1 pod and forgot to scale it back. The CacheCluster still said `replicas: 3`.

For 25 minutes nobody noticed. p99 latency climbed from 40 ms to 900 ms, and about 12,000 checkouts failed. When Navya opened the operator code the cause was plain: it only acted when a CacheCluster was *created*. Once the StatefulSet existed, the operator never looked at it again. Navya's first rewrite fixed that, then made a new problem: the operator reconciled 1,800 times a minute and pushed API server CPU up by 30%. Getting reconciliation right took one more attempt, and this lesson walks through both mistakes.

![Map of this topic. A black header node reads Reconciliation and points to six parts. Desired versus actual, the core idea. Status and generation, conditions that tell the truth. The Reconcile function, get, compare, apply. Hot loops, when it never stops. Drift and owned objects, fixing manual changes. And interview questions, what they really ask.](../images/openshift-reconciliation/1796023432054-169768442.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Reconciliation Means

> 💡 **In one line**
> 
> Reconciliation is the repeated act of reading the desired state from an object's spec, looking at the actual state of the world, and making whatever changes are needed so the actual state matches, without caring which event triggered the run.

The last topic showed that a controller watches objects. Reconciliation is what it does each time it wakes up. The key word is **level based**. An edge based system reacts to events: "a CacheCluster was created, so create a StatefulSet". A level based system looks at the current level of things: "the spec wants 3 Redis pods, there is 1, so fix it".

Navya's original operator was edge based. It reacted to one event and then forgot. A level based Reconcile would have noticed the StatefulSet at 1 replica within seconds, because the scale change itself is an event that wakes the controller, and the controller then compares against spec instead of trusting history.

|  | Edge based | Level based (reconciliation) |
|---|---|---|
| Reacts to | The type of event | The current state |
| Lost event | Work never happens | Next run or resync fixes it |
| Manual change by a human | Ignored forever | Reverted to spec |
| Controller restart | Old work may be missed | All objects relisted and checked |
| Running twice | Often breaks | Changes nothing the second time |

---

## 2. The Reconcile Function, Step by Step

In controller-runtime, which Operator SDK uses, you get one function: `Reconcile(ctx, req)`. The request carries only a namespace and a name. Everything else you read fresh.

![The Reconcile function in two rows. First row: get the object, and if it is not found, stop. Then compute the desired children such as a StatefulSet and a Service. Then compare and apply, highlighted in yellow, creating missing objects or patching drift. Second row: update status, but only if it changed, then the black final node, return a result: done, error, or RequeueAfter.](../images/openshift-reconciliation/1796023432814-697738814.png)

*Every run follows the same path, no matter which event started it.*

1. **Get the object.** If it was deleted, return quietly; garbage collection removes its children.
2. **Compute desired state.** Build the StatefulSet, Service and ConfigMap the spec implies.
3. **Compare and apply.** Create what is missing, patch what drifted, leave the rest alone.
4. **Update status.** Record what you observed, and skip the write if nothing changed.
5. **Return a result.** Tell the framework whether to stop, retry or check again later.

Here is the same logic in Python with the official client, so you can read it without Go. It returns the number of seconds to wait before checking again, or `None` when everything matches.

```python
from kubernetes import client

GROUP = "cache.example.in"
VERSION = "v1"
PLURAL = "cacheclusters"


def desired_statefulset(cc):
    name = cc["metadata"]["name"]
    labels = {"app": name}
    owner = client.V1OwnerReference(
        api_version=f"{GROUP}/{VERSION}",
        kind="CacheCluster",
        name=name,
        uid=cc["metadata"]["uid"],
        controller=True,
        block_owner_deletion=True,
    )
    redis = client.V1Container(
        name="redis",
        image="registry.redhat.io/rhel9/redis-7",
        ports=[client.V1ContainerPort(container_port=6379)],
    )
    return client.V1StatefulSet(
        metadata=client.V1ObjectMeta(name=name, labels=labels, owner_references=[owner]),
        spec=client.V1StatefulSetSpec(
            replicas=cc["spec"].get("replicas", 3),
            service_name=name,
            selector=client.V1LabelSelector(match_labels=labels),
            template=client.V1PodTemplateSpec(
                metadata=client.V1ObjectMeta(labels=labels),
                spec=client.V1PodSpec(containers=[redis]),
            ),
        ),
    )


def set_status(custom, cc, ready, want):
    meta = cc["metadata"]
    status = {
        "observedGeneration": meta["generation"],
        "readyReplicas": ready,
        "phase": "Ready" if ready == want else "Progressing",
    }
    if cc.get("status") == status:
        return
    body = {"status": status}
    custom.patch_namespaced_custom_object_status(
        GROUP, VERSION, meta["namespace"], PLURAL, meta["name"], body
    )


def reconcile(apps, custom, ns, name):
    try:
        cc = custom.get_namespaced_custom_object(GROUP, VERSION, ns, PLURAL, name)
    except client.ApiException as e:
        if e.status == 404:
            return None
        raise
    want = cc["spec"].get("replicas", 3)
    try:
        sts = apps.read_namespaced_stateful_set(name, ns)
    except client.ApiException as e:
        if e.status != 404:
            raise
        apps.create_namespaced_stateful_set(ns, desired_statefulset(cc))
        return 10
    if sts.spec.replicas != want:
        apps.patch_namespaced_stateful_set(name, ns, {"spec": {"replicas": want}})
    ready = sts.status.ready_replicas or 0
    set_status(custom, cc, ready, want)
    return None if ready == want else 10
```

*reconcile.py: the framework calls reconcile() with a namespace and name every time something relevant changes.*

---

## 3. What Reconcile Returns

The return value is how you talk to the work queue. In Go with controller-runtime these are the cases you will use.

| Return | What the queue does | Use it when |
|---|---|---|
| ctrl.Result{}, nil | Forgets the key until the next event | Everything matches spec |
| ctrl.Result{}, err | Requeues with exponential backoff | A real error, such as an API call failing |
| ctrl.Result{RequeueAfter: 10 * time.Second}, nil | Checks again after the delay | Waiting on pods to become ready |
| ctrl.Result{}, reconcile.TerminalError(err) | Logs it and does not retry | Bad user input that retrying cannot fix |

Backoff starts at a few milliseconds and doubles up to about 1000 seconds, so a broken dependency does not flood the API server. A NotFound error on the main object is not a failure; return without error.

---

## 4. Drift and Owned Objects

Navya's outage came from **drift**: the real StatefulSet no longer matched what the CacheCluster asked for. To catch drift, the controller must also watch the objects it creates. In Go that is one line in `SetupWithManager`: `For(&cachev1.CacheCluster{})` plus `Owns(&appsv1.StatefulSet{})`. Any change to an owned StatefulSet enqueues its owner's key.

Ownership comes from the `ownerReferences` the controller sets when creating the child, as in `desired_statefulset()` above.

```bash
oc get statefulset orders-cache -n payments -o jsonpath='{.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name} controller={.metadata.ownerReferences[0].controller}{"\n"}'
```

```plaintext
CacheCluster/orders-cache controller=true
```

![Drift correction in two rows. First row: someone scales the StatefulSet to 1. That produces an owned object event because the StatefulSet changed. The owner key payments/orders-cache is queued, highlighted in yellow. Second row: reconcile runs, highlighted in yellow, and reads that spec says 3 replicas. It patches the StatefulSet back to replicas 3. Finally status shows Ready, 3 of 3 pods, in black.](../images/openshift-reconciliation/1796023433477-608037949.png)

*A manual change to a child is just another event. Reconcile puts it back to what the spec says.*

You can test this yourself. On Navya's staging cluster the result looked like this; ages will differ.

```bash
oc scale statefulset orders-cache -n payments --replicas=1
oc get statefulset orders-cache -n payments -w
```

```plaintext
statefulset.apps/orders-cache scaled
NAME           READY   AGE
orders-cache   3/1     41d
orders-cache   2/3     41d
orders-cache   3/3     41d
```

> **Note**
> 
> If you really need a different size, change the CacheCluster spec, not the StatefulSet. Editing children by hand fights the operator, and the operator always wins.

---

## 5. Status, Conditions and observedGeneration

Every time a user edits spec, the API server bumps `metadata.generation`. Status edits do not bump it. A good controller copies the generation it just acted on into `status.observedGeneration`, so anyone can tell whether the status is current.

```bash
oc get cachecluster orders-cache -n payments -o jsonpath='{.metadata.generation} {.status.observedGeneration}{"\n"}'
```

```plaintext
5 4
```

Here the user changed spec (generation 5) and the controller has not finished acting on it yet (observed 4). Once the two numbers match and the conditions are true, the change is done. A healthy object looks like this:

```yaml
apiVersion: cache.example.in/v1
kind: CacheCluster
metadata:
  name: orders-cache
  namespace: payments
  generation: 4
spec:
  replicas: 3
  memory: 4Gi
status:
  observedGeneration: 4
  readyReplicas: 3
  conditions:
    - type: Available
      status: "True"
      reason: AllReplicasReady
      message: 3 of 3 Redis pods are ready
      observedGeneration: 4
      lastTransitionTime: "2026-11-30T09:14:02Z"
    - type: Degraded
      status: "False"
      reason: AsExpected
      message: No problems found
      observedGeneration: 4
      lastTransitionTime: "2026-11-28T18:40:51Z"
```

*Conditions follow the standard Kubernetes shape: type, status, reason, message, observedGeneration and lastTransitionTime.*

```bash
oc wait --for=condition=Available cachecluster/orders-cache -n payments --timeout=120s
```

```plaintext
cachecluster.cache.example.in/orders-cache condition met
```

This is why conditions matter for DevOps work: pipelines and Argo CD health checks can wait on them instead of sleeping for a guessed number of seconds.

---

## 6. Hot Loops: When Reconcile Never Stops

Navya's first rewrite wrote `status.lastReconciled` with the current time on every run. Each status write is an update event. Each event triggers Reconcile. Each Reconcile writes a new time. The loop ran about 30 times a second.

controller-runtime exposes a counter for every controller. With user workload monitoring enabled and a ServiceMonitor for the operator, Navya ran this in the OpenShift console under Observe, then Metrics:

```plaintext
sum by (result) (rate(controller_runtime_reconcile_total{controller="cachecluster"}[5m]))
```

*PromQL: reconciles per second for this controller, split by result.*

```plaintext
{result="success"}        30.1
{result="error"}           0
{result="requeue_after"}   0
```

- **Never write timestamps or counters into status on every run:** only write status when something real changed.
- **Compare before you patch:** `set_status()` above returns early when the new status equals the old one.
- **Filter events:** `GenerationChangedPredicate` on the primary object ignores status only updates; remember it also ignores label and annotation changes.
- **Do not fight another controller:** if two controllers set the same field to different values, they will flip it forever.

---

## 7. Navya's Operator, Fixed Properly

The final version shipped a week before the next sale.

1. Reconcile reads the CacheCluster, builds the desired StatefulSet and Service, and patches only fields that drifted.
2. `Owns(&appsv1.StatefulSet{})` wakes the controller when anyone touches the child.
3. Status holds observedGeneration and Available, Progressing and Degraded conditions, with no timestamps outside conditions.
4. While pods are starting, Reconcile returns `RequeueAfter` of 10 seconds instead of an error.
5. An alert fires if the reconcile rate stays above 1 per second for 10 minutes.

In a game day, Navya scaled the StatefulSet to 1 on purpose. The operator restored 3 replicas in under 2 seconds, and the reconcile rate settled at about 0.02 per second.

> 💡 **What changed**
> 
> The first operator remembered what happened. The fixed one only cares about what is true right now and what the spec asks for. That single shift fixed the outage, the drift and the hot loop.

---

## 8. Common Myths

**✅ Pros**

- Reality: Reconcile should not care which event woke it; it reads current state every time.
- Reality: a well built Reconcile can run a thousand times and change nothing after the first.
- Reality: status is a report for humans and tools, written only when it changes.
- Reality: operators revert manual edits to children, so change the custom resource instead.

**❌ Cons**

- Myth: you need separate handlers for create, update and delete.
- Myth: reconciling often is wasteful and dangerous.
- Myth: status should record the time of every run.
- Myth: you can safely hot fix a child object by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Acting only on create | Drift and edits are never fixed | Compare spec with actual state on every run |
| Timestamp in status each run | Endless hot loop, API server load | Write status only when it changes |
| Returning an error while pods start | Noisy logs and long backoff | Return RequeueAfter for normal waiting |
| Not watching owned objects | Manual changes go unnoticed | Set ownerReferences and use Owns() |
| No observedGeneration | Tools cannot tell if status is stale | Copy generation into status and conditions |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is reconciliation? | Compare desired spec with actual state, act, update status, repeat |
| Level based versus edge based? | Act on current state, not on events; lost events heal |
| What does observedGeneration tell you? | Whether status reflects the latest spec change |
| How do you handle waiting on pods? | RequeueAfter, not an error |
| How would you debug a hot loop? | controller_runtime_reconcile_total rate, look for status churn, predicates |

#### A weak answer and a strong one

> Reconciliation is when the operator handles events and updates resources.

> Reconciliation is a level based loop. Each run reads the custom resource, works out the desired children, patches only what drifted and writes status with observedGeneration. It is idempotent, so lost events or restarts do not matter. I once fixed a hot loop caused by a timestamp in status by writing status only on change, and confirmed it with the reconcile_total metric.

The strong answer explains why the design works, shows idempotency and gives a real debugging story with the metric used.

---

## 11. Try This Today

Use the controller you built in the last topic, on OpenShift Local or a free `kind` cluster.

- **Add drift handling:** make your controller own the ConfigMap it creates, then edit the ConfigMap by hand and watch it get restored.
- **Add observedGeneration:** edit spec and compare `metadata.generation` with `status.observedGeneration`.
- **Break it on purpose:** write the current time into status every run, watch `oc get <kind> -w` scroll nonstop, then fix it.
- **Wait properly:** add an Available condition and use `oc wait --for=condition=Available`.

---

## 12. Key Takeaways

- Reconciliation compares desired spec with actual state and acts, no matter which event started it.
- Level based design heals lost events, restarts and manual drift.
- Watch owned objects with ownerReferences so changes to children wake the controller.
- Use observedGeneration and standard conditions so humans and pipelines can trust status.
- Write status only on change and use predicates to avoid hot loops.
- Next up is **Finalizers**, which shows how a controller cleans up external resources before Kubernetes lets an object be deleted.
