# Reconciliation

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-reconciliation

Advik was the only SRE at a B2B SaaS company in Hyderabad that ran payroll software for small businesses. Every customer got its own Kubernetes namespace. To stop one customer from eating the whole cluster, Advik wrote a small Python script: whenever a namespace *created* event arrived, it created a ResourceQuota capping that tenant at 16 vCPU and 32 GiB.

It worked for months. Then during a weekend node upgrade the script's pod was evicted and stayed down for about two hours. Sales onboarded 37 new tenants in that window. None of them got a quota. On Sunday one tenant's month end payroll job scaled out to 96 vCPU, the cluster autoscaler added six nodes, and other customers saw timeouts. Monday's cloud bill had an extra ₹48,000 on it.

It got worse. When Advik restarted the script, it received a *created* event for every existing namespace, tried to create quotas that already existed, hit `AlreadyExists` errors and crashed in a loop. The script reacted to events. What Advik needed was a **reconciler**.

![Map of this topic. At the top is a black header node, Reconciliation, pointing to a dashed box with six parts in two rows. Top row: yellow, the reconcile function, key in and gap closed; white, informer and work queue, cache plus dedup; white, a reconciler in Python, create, patch or wait. Bottom row: yellow, idempotent and retried, backoff and resync; white, Advik's missing quotas, 37 tenants with no limits; grey, interview questions, what they really ask.](../images/kubernetes-reconciliation/1796029472620-294029868.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Reconciliation Means

> 💡 **In one line**
> 
> Reconciliation is the step inside a control loop where a controller takes one object's key, reads that object's desired state and the actual state of everything it owns, and makes only the changes needed to bring the two into agreement, safely and repeatably.

The previous topic described the loop as observe, compare, act. Reconciliation is the compare and act part done properly. The function that does it is usually called `Reconcile` or `syncHandler`, and every built in controller and every operator has one.

The key idea is that reconcile does not ask "what event just happened?" It asks "given how things are right now, what should change?" The event only tells the controller *which* object to look at.

---

## 2. The Machinery Around Reconcile

Real controllers built with client-go or controller-runtime share the same plumbing. It exists so reconcile can stay simple and the API server stays healthy.

![Reconciliation machinery in two rows. Top row from left to right: the API server sends watch events. The informer updates a local cache. A yellow work queue holds one key per object. An arrow goes down to the second row: a worker pops a namespace slash name key. A yellow reconcile step reads the cache and closes the gap. A black result node shows done or requeue.](../images/kubernetes-reconciliation/1796029473398-967197954.png)

*Events only put keys in the queue. Reconcile does the real thinking.*

- **Informer:** opens one list and watch against the API server and keeps an in memory cache of objects. Many controllers share one informer per resource type.
- **Lister:** reads from that cache, so a reconcile that runs thousands of times a minute does not hammer the API server.
- **Work queue:** stores keys like `tenants/acme-retail`, not full events. If an object changes five times before a worker is free, the key sits in the queue once. That deduplication is free batching.
- **Workers:** pull keys and call reconcile. kube-controller-manager runs several per controller; `--concurrent-deployment-syncs` and `--concurrent-replicaset-syncs` both default to 5.

Reads come from the cache. Writes always go to the API server, which validates them and stores them in etcd.

---

## 3. The Contract Every Reconcile Function Keeps

| Rule | What it means | What breaks without it |
|---|---|---|
| Takes a key, not an event | Only namespace and name come in | Logic depends on events that can be lost or merged |
| Reads current state fresh | Looks up the object and its children every time | Acts on stale assumptions |
| Idempotent | Running it 1 time or 50 times gives the same result | Duplicate objects, AlreadyExists crash loops |
| Smallest change | Create what is missing, patch what differs, leave the rest | Needless restarts and API load |
| Handles missing objects | A deleted object is a normal case, not a crash | Errors on every cleanup |
| Returns an error or a requeue | Failures go back to the queue with backoff | Lost work or tight retry loops |

Advik's script broke three of these rules. It reacted to events, it was not idempotent because it always called create, and it treated `AlreadyExists` as fatal.

---

## 4. Watching Reconciliation in Real Controllers

You can see built in reconcilers at work with a few read only commands. The outputs below are from a kind cluster running Kubernetes 1.33; names and numbers will differ on yours.

#### generation and observedGeneration

Every spec change bumps `metadata.generation`. When the Deployment controller finishes reconciling that version, it copies the number into `status.observedGeneration`.

```bash
kubectl set image deployment/checkout app=registry.example.in/checkout:1.9.1
kubectl get deployment checkout -o jsonpath='{.metadata.generation}{" "}{.status.observedGeneration}{"\n"}'
```

*If the two numbers differ, the controller has not processed your latest change yet.*

```plaintext
deployment.apps/checkout image updated
8 8
```

On a healthy cluster the two catch up within milliseconds. If observedGeneration stays behind for minutes, suspect the controller manager itself.

#### Who owns what

```bash
kubectl get rs -l app=checkout -o jsonpath='{range .items[*]}{.metadata.name}{" owned by "}{.metadata.ownerReferences[0].kind}{"/"}{.metadata.ownerReferences[0].name}{"\n"}{end}'
```

```plaintext
checkout-5f6d9c7b8 owned by Deployment/checkout
checkout-7b4c8d6f9 owned by Deployment/checkout
```

`ownerReferences` tell a reconciler which children belong to it. They also let the garbage collector delete children when the owner goes away.

#### What the reconciler did

```bash
kubectl get events --field-selector reason=ScalingReplicaSet --sort-by=.lastTimestamp | tail -3
```

```plaintext
LAST SEEN   TYPE     REASON              OBJECT                MESSAGE
41s         Normal   ScalingReplicaSet   deployment/checkout   Scaled up replica set checkout-7b4c8d6f9 from 0 to 1
38s         Normal   ScalingReplicaSet   deployment/checkout   Scaled down replica set checkout-5f6d9c7b8 from 3 to 2
35s         Normal   ScalingReplicaSet   deployment/checkout   Scaled up replica set checkout-7b4c8d6f9 from 1 to 2
```

Each line is one reconcile pass deciding the smallest next step of a rolling update.

---

## 5. Errors, Requeue and Resync

A reconcile can fail for boring reasons: the API server returned 429 Too Many Requests, a webhook timed out, or a Secret it needs does not exist yet. The controller does not retry instantly in a tight loop. The key goes back into a rate limited queue.

- **Per item backoff:** client-go's default controller rate limiter waits 5 ms after the first failure and doubles each time, up to 1000 seconds.
- **Overall limit:** the same default also caps the queue at about 10 retries per second with a burst of 100, so one broken object cannot flood the API server.
- **Success resets:** a successful reconcile calls `Forget` on the key, so the next failure starts small again.
- **Resync:** informers can be configured to replay every cached object on a timer, so even objects with no recent events get reconciled again.

> 💡 **Why idempotency is not optional**
> 
> Between retries, resyncs and duplicate events, the same key will be reconciled many more times than anything actually changes. A reconcile that is safe to repeat turns all of that into harmless no ops. One that is not safe turns it into duplicate objects and outages.

---

## 6. A Reconciler in Python

Here is the reconciler Advik wrote to replace the event script. It uses the official `kubernetes` Python client. For simplicity it reads straight from the API server rather than an informer cache, which is fine for a few hundred namespaces.

```python
import time

from kubernetes import client, config, watch
from kubernetes.client.rest import ApiException

NAME = "tenant-quota"
HARD = {"requests.cpu": "16", "requests.memory": "32Gi", "pods": "60"}

config.load_kube_config()
core = client.CoreV1Api()


def reconcile(ns):
    try:
        namespace = core.read_namespace(ns)
    except ApiException as e:
        if e.status == 404:
            return None
        raise
    if (namespace.metadata.labels or {}).get("tier") != "customer":
        return None
    try:
        current = core.read_namespaced_resource_quota(NAME, ns)
    except ApiException as e:
        if e.status != 404:
            raise
        body = client.V1ResourceQuota(
            metadata=client.V1ObjectMeta(name=NAME, labels={"managed-by": "quota-reconciler"}),
            spec=client.V1ResourceQuotaSpec(hard=HARD),
        )
        core.create_namespaced_resource_quota(ns, body)
        return "created quota"
    if current.spec.hard != HARD:
        core.patch_namespaced_resource_quota(NAME, ns, {"spec": {"hard": HARD}})
        return "patched quota"
    return None


def process(queue, failures):
    now = time.time()
    for ns, not_before in list(queue.items()):
        if not_before > now:
            continue
        del queue[ns]
        try:
            result = reconcile(ns)
            failures.pop(ns, None)
            if result:
                print(f"{time.strftime('%H:%M:%S')} {ns}: {result}")
        except ApiException as e:
            failures[ns] = failures.get(ns, 0) + 1
            delay = min(2 ** failures[ns], 300)
            queue[ns] = now + delay
            print(f"{time.strftime('%H:%M:%S')} {ns}: error {e.status}, retry in {delay}s")


def main():
    queue, failures = {}, {}
    w = watch.Watch()
    while True:
        for ns in core.list_namespace(label_selector="tier=customer").items:
            queue.setdefault(ns.metadata.name, 0.0)
        process(queue, failures)
        for event in w.stream(core.list_namespace, label_selector="tier=customer", timeout_seconds=60):
            queue.setdefault(event["object"].metadata.name, 0.0)
            process(queue, failures)


if __name__ == "__main__":
    main()
```

*A dict as the queue gives deduplication, the 60 second watch timeout gives a full relist, and failed keys wait at least 2, 4, 8 seconds and so on, capped at 5 minutes.*

Look at what `reconcile` does not do. It never asks what the event type was. It reads the namespace, reads the quota, and chooses one of three outcomes.

![Decision flow of the quota reconcile function, from top to bottom: take a key from the queue, a tenant namespace. Read the namespace; if it is gone, stop quietly. A yellow node reads the quota and compares it with the desired values. From there three labelled arrows go down: missing leads to create the quota, different leads to patch only the spec, and same leads to a black node, do nothing and stay quiet.](../images/kubernetes-reconciliation/1796029474179-99307971.png)

*Three outcomes, and the most common one is doing nothing.*

The first run against the real cluster printed this. Names are from Advik's cluster; yours will match your namespaces.

```plaintext
09:12:04 acme-retail: created quota
09:12:04 sharma-traders: created quota
09:12:05 zenpay: patched quota
09:12:05 kaveri-foods: error 429, retry in 2s
09:12:09 kaveri-foods: created quota
```

After that first pass it printed nothing at all, because every namespace was already in sync. Silence is what a healthy reconciler looks like.

---

## 7. Advik's Missing Quotas, Replayed Properly

1. **Find the gap:** `kubectl get ns -l tier=customer --no-headers | wc -l` showed 212 tenants, while `kubectl get resourcequota -A -l managed-by=quota-reconciler --no-headers | wc -l` showed 175.
2. **Deploy the reconciler** as a Deployment with one replica and a ServiceAccount allowed to read namespaces and manage resourcequotas.
3. **Let the first relist fix everything:** all 37 missing quotas were created in under a minute, with no special catch up script.
4. **Test the restart case:** Advik deleted the reconciler pod twice. Each new pod relisted, found everything in sync and printed nothing.
5. **Test drift:** someone edited a quota to 64 vCPU by hand; within a minute it was patched back to 16.

The weekend scenario simply cannot happen now. If the reconciler is down for two hours, its first relist after starting closes every gap that appeared while it was away.

---

## 8. Event Handler Versus Reconciler

|  | Event handler script | Reconciler |
|---|---|---|
| Input | The event and its type | Only the object's key |
| After a crash | Misses everything that happened while down | Relists and fixes all gaps |
| On restart | Replays ADDED events, may duplicate work | Finds objects in sync, does nothing |
| Manual drift | Never noticed | Corrected on the next pass |
| Errors | Logged and forgotten, or crash | Requeued with backoff |
| Typical tools | A watch loop with if event == ADDED | client-go, controller-runtime, kopf |

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: reconcile should give the same result whether it runs once or fifty times.
- Reality: the event only names which object to check; current state decides the action.
- Reality: a reconciler that runs often and does nothing most of the time is healthy.
- Reality: retries belong in the work queue with backoff, not in a sleep loop inside reconcile.

**❌ Cons**

- Myth: a controller should do work exactly once per event.
- Myth: you need to know the old and new values of a change to reconcile it.
- Myth: frequent reconciles mean something is wrong with the cluster.
- Myth: reconcile should keep retrying inside the function until it succeeds.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Always calling create | AlreadyExists errors on every restart | Get first, then create, patch or skip |
| Branching on event type | Missed or merged events leave gaps | Reconcile from current state every time |
| Updating status on every pass | Each write triggers another event and a hot loop | Write status only when it actually changes |
| Reading every object from the API server in a big cluster | Heavy load and throttling with 429 errors | Use an informer cache for reads |
| No ownerReferences on children | Orphans pile up after the parent is deleted | Set the parent as owner of what you create |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a reconcile function receive? | A namespace and name key, not the event, and it rereads state |
| Why must reconcile be idempotent? | Retries, resyncs and merged events cause many repeat calls |
| What do informers and work queues add? | Cached reads, fewer API calls, deduplicated keys, rate limited retries |
| What is observedGeneration for? | Shows the controller has processed the latest spec version |
| How does a controller survive being down for an hour? | On start it relists all objects and reconciles each one |

#### A weak answer and a strong one

> Reconciliation is when Kubernetes checks the pods and fixes them if something changes.

> Reconciliation is the function a controller runs per object key. It reads the desired spec and the actual children from an informer cache, then creates, patches or deletes only what differs. It must be idempotent, because the work queue merges events, retries failures with exponential backoff and replays objects on resync. I replaced an event driven quota script with a reconciler, and restarts went from crash loops to doing nothing at all.

The strong answer names the real parts, explains why idempotency matters, and ends with a concrete result.

---

## 11. Try This Today

Free on a laptop with Docker and Python 3, in about 30 minutes.

- **Cluster:** `kind create cluster --name recon`, then `pip install kubernetes`.
- **Tenants:** create three namespaces and label them: `kubectl label ns t1 t2 t3 tier=customer`.
- **Run:** save the Python reconciler from section 6 and run it. It should create three quotas, then go quiet.
- **Break it:** `kubectl delete resourcequota tenant-quota -n t2` and watch it come back within a minute.
- **Restart it:** stop the script with Ctrl+C and start it again. It should print nothing, which proves it is idempotent.

---

## 12. Key Takeaways

- Reconciliation takes an object key, reads current state and makes only the changes needed.
- Informers give cached reads, and work queues give deduplicated keys and rate limited retries.
- Reconcile must be idempotent and must treat missing objects as normal.
- observedGeneration and events show you when a built in reconciler has acted.
- A reconciler survives crashes because its first relist closes every gap.
- Next up is **Desired State vs Current State**, which looks closely at spec and status, the two values every reconcile compares.
