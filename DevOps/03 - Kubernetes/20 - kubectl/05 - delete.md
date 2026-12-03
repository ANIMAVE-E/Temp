# delete

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-delete

Kartik was an SRE at a food delivery startup in Hyderabad. On a Friday at 8:40 PM, right in the dinner rush, Kartik decided to tidy up some old test Deployments in staging before the weekend. The command looked harmless: `kubectl delete deployment -l team=orders`. It returned in under a second.

The terminal was still pointed at the production EKS cluster from an earlier check. Four Deployments and 18 pods vanished. Order placement was down for six minutes while Kartik reapplied the manifests from Git, and about 2,300 orders failed during peak hour. To make the night worse, the real staging cleanup later got stuck: the old namespace sat in `Terminating` for two hours. This lesson covers what `kubectl delete` really does, and the routine Kartik now follows every single time.

![Map of this topic. A black header node reads kubectl delete and points to six parts. Picking targets by name, file, label or --all. Cascading deletes, background, foreground and orphan. Graceful shutdown, SIGTERM then SIGKILL. Stuck in Terminating, finalizers and force. A safe delete routine, Kartik's Friday fix. Interview questions, what they really ask.](../images/kubernetes-delete/1796029400391-11267068.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl delete Actually Does

> 💡 **In one line**
> 
> `kubectl delete` asks the API server to remove one or more objects, and Kubernetes then shuts them down gracefully, cleans up the objects they own, and waits for any finalizers before the object finally disappears.

It is the opposite of `kubectl create`, but it is not instant and it is rarely limited to one object. Deleting a Deployment also removes its ReplicaSets and pods. Deleting a namespace removes *everything* inside it. And there is no undo and no recycle bin. The only way back is to apply the object again from Git.

That last point matters most. Kubernetes trusts the person holding the credentials. If your context points at production and RBAC allows the `delete` verb, the API server will do exactly what you asked.

---

## 2. Choosing What to Delete

delete accepts the same ways of selecting objects as `get`. Always run the matching `get` first so you see the list before it is gone.

| Form | Example | What it removes |
|---|---|---|
| Type and name | kubectl delete deployment orders-api -n orders | Exactly one object |
| From a manifest | kubectl delete -f k8s/orders/ | Every object described in those files |
| Label selector | kubectl delete deploy,svc -l app=orders-api -n orders | Every matching object of those types |
| Everything of a type | kubectl delete pods --all -n orders | All pods in that one namespace |
| Field selector | kubectl delete pods --field-selector=status.phase=Failed -n orders | Only pods in the Failed phase |
| Whole namespace | kubectl delete namespace pr-482 | The namespace and every object inside it |

On a recent kubectl, the output names the namespace too. Older versions print the same line without the *from ... namespace* part.

```bash
kubectl delete deployment orders-api -n orders
```

```plaintext
deployment.apps "orders-api" deleted from orders namespace
```

> **Note**
> 
> `--all` means all objects of that type in the *current* namespace, not the whole cluster. Add `-A` and it really does mean every namespace, so treat `-A` on a delete with great care.

---

## 3. Graceful Shutdown: Why Pods Do Not Vanish Instantly

When you delete a pod, the API server first sets a `deletionTimestamp` on it. `kubectl get pods` now shows **Terminating**. The pod is taken out of Service endpoints so new traffic stops, the kubelet runs any `preStop` hook, then sends `SIGTERM` to the main process. The app gets `terminationGracePeriodSeconds`, 30 seconds by default, to finish in flight requests. Only if it is still running after that does the kubelet send `SIGKILL`.

![Two row flow of a pod deletion. Top row, left to right: kubectl delete pod, request accepted. Then deletionTimestamp set and the pod shows Terminating, highlighted in yellow. Then out of endpoints, no new traffic. Bottom row: preStop hook then SIGTERM while the app finishes requests, in yellow. Then SIGKILL, in grey, only if the 30 seconds run out. Then the final black node, the pod object is removed from the API.](../images/kubernetes-delete/1796029401341-960435291.png)

*A pod gets a polite warning and some time before anything is forced.*

```bash
kubectl delete pod orders-api-7d9f8c6b5-k2x9q -n orders --wait=false
kubectl get pods -n orders
```

*`--wait=false` returns as soon as the request is accepted instead of waiting for the pod to go.*

```plaintext
pod "orders-api-7d9f8c6b5-k2x9q" deleted from orders namespace
NAME                         READY   STATUS        RESTARTS   AGE
orders-api-7d9f8c6b5-k2x9q   1/1     Terminating   0          3d4h
orders-api-7d9f8c6b5-p8m2d   1/1     Running       0          3d4h
orders-api-7d9f8c6b5-sx4hn   1/1     Running       0          3d4h
orders-api-7d9f8c6b5-zt6wn   0/1     Running       0          4s
```

Notice the new pod `zt6wn`, only 4 seconds old. The pod belonged to a ReplicaSet that wants three replicas, so it immediately made a replacement. Deleting a managed pod is really a restart, which is why people use it to recover a single stuck pod.

- **--grace-period=10:** overrides the pod's own grace period for this delete.
- **--now:** the same as a grace period of 1 second.
- **--timeout=60s:** how long kubectl waits for the delete to finish before giving up.
- **--ignore-not-found:** exits cleanly if the object is already gone, handy in scripts.

---

## 4. Cascading Deletes and Owner References

A Deployment owns its ReplicaSets, and each ReplicaSet owns its pods. Each child carries an `ownerReferences` entry pointing at its parent. When a parent goes, the **garbage collector** in the controller manager removes the children. The `--cascade` flag picks how.

![Cascade options for kubectl delete deployment orders-api. Three branches. Background, the default, highlighted in yellow. Foreground, children first. Orphan, in grey, only the Deployment. Background and foreground both lead to the black node: the ReplicaSet and pods are removed by the garbage collector. Orphan leads to a white node: pods keep running and nothing will restart them.](../images/kubernetes-delete/1796029402103-858778020.png)

*Same command, three very different results.*

| --cascade | Order of events | When to use it |
|---|---|---|
| background (default) | Deployment goes at once, the garbage collector removes children after | Normal deletes |
| foreground | Owner waits with a foregroundDeletion finalizer until children are gone | Scripts that must know everything is gone |
| orphan | Only the owner is deleted, children lose their ownerReferences | Handing pods over to a new controller |

```bash
kubectl delete deployment orders-api -n orders --cascade=orphan
kubectl get rs,pods -n orders -l app=orders-api
```

```plaintext
deployment.apps "orders-api" deleted from orders namespace
NAME                                   DESIRED   CURRENT   READY   AGE
replicaset.apps/orders-api-7d9f8c6b5   3         3         3       3d4h

NAME                             READY   STATUS    RESTARTS   AGE
pod/orders-api-7d9f8c6b5-p8m2d   1/1     Running   0          3d4h
pod/orders-api-7d9f8c6b5-sx4hn   1/1     Running   0          3d4h
pod/orders-api-7d9f8c6b5-zt6wn   1/1     Running   0          6m
```

---

## 5. Finalizers and Objects Stuck in Terminating

A **finalizer** is a key in `metadata.finalizers` that says "a controller must clean something up before this object goes". The object stays in Terminating until every finalizer is removed. This is how a PersistentVolumeClaim waits until no pod uses it, and how an operator deletes the cloud resource behind a custom object.

Kartik's staging namespace was stuck because of one custom resource whose operator had already been uninstalled. Nothing was left to remove its finalizer. The namespace status said so plainly:

```bash
kubectl get namespace staging-old -o jsonpath='{.status.conditions[?(@.type=="NamespaceFinalizersRemaining")].message}'
```

```plaintext
Some content in the namespace has finalizers remaining: messaging.acme.io/cleanup in 1 resource instances
```

```bash
kubectl get queuebindings.messaging.acme.io -n staging-old
kubectl patch queuebinding orders-events -n staging-old --type=merge -p '{"metadata":{"finalizers":null}}'
```

*Find the object, confirm its external resource is already cleaned up, then clear the finalizer.*

Within seconds the object went, and the namespace with it. Clearing a finalizer skips whatever cleanup it guarded, so check first that nothing real, such as a cloud disk or a DNS record, is left behind.

---

## 6. Force Deletion: The Last Resort

When a node dies, its pods can stay Terminating forever because the kubelet that should confirm the shutdown is gone. Force deletion removes the pod object from the API without that confirmation.

```bash
kubectl delete pod orders-worker-0 -n orders --grace-period=0 --force
```

```plaintext
Warning: Immediate deletion does not wait for confirmation that the running resource has been terminated. The resource may continue to run on the cluster indefinitely.
pod "orders-worker-0" force deleted from orders namespace
```

The warning is honest. If the node is actually alive but unreachable, the container may still be running. For a StatefulSet pod that is dangerous: Kubernetes can start a second `orders-worker-0` elsewhere while the first one still writes to the same data. Confirm the node is really down, or shut it down, before you force anything.

---

## 7. Kartik's Safe Delete Routine

After that Friday, Kartik wrote down a routine and turned the staging part into a small script. It has been used for every cleanup since.

1. **Check the context:** `kubectl config current-context`. Production and staging get clearly different names.
2. **Look before you delete:** run the exact same selector with `kubectl get`.
3. **Server dry run:** `--dry-run=server` runs RBAC and admission without removing anything.
4. **Confirm interactively:** `--interactive` lists the objects and asks y or n.
5. **Prefer Git:** for anything Argo CD or Flux manages, delete the file in Git and let the sync remove it.

```bash
#!/usr/bin/env bash
set -euo pipefail

EXPECTED_CONTEXT="staging-ap-south-1"
NS="${1:?usage: safe-delete.sh <namespace> <label-selector>}"
SELECTOR="${2:?usage: safe-delete.sh <namespace> <label-selector>}"

CURRENT="$(kubectl config current-context)"
if [[ "${CURRENT}" != "${EXPECTED_CONTEXT}" ]]; then
  echo "Refusing: current context is ${CURRENT}, expected ${EXPECTED_CONTEXT}" >&2
  exit 1
fi

kubectl get deployments,services,configmaps -n "${NS}" -l "${SELECTOR}"
kubectl delete deployments,services,configmaps -n "${NS}" -l "${SELECTOR}" --dry-run=server
kubectl delete deployments,services,configmaps -n "${NS}" -l "${SELECTOR}" --interactive
```

*safe-delete.sh, checked with shellcheck. It refuses to run against any context except staging.*

On the staging cluster a run looks like this:

```plaintext
NAME                              READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/orders-load-test  1/1     1            1           41d

NAME                       TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)   AGE
service/orders-load-test   ClusterIP   10.100.42.17   <none>        80/TCP    41d
deployment.apps "orders-load-test" deleted (server dry run) from orders namespace
service "orders-load-test" deleted (server dry run) from orders namespace
You are about to delete the following 2 resource(s):
deployment.apps/orders-load-test
service/orders-load-test
Do you want to continue? (y/n): y
deployment.apps "orders-load-test" deleted from orders namespace
service "orders-load-test" deleted from orders namespace
```

> 💡 **What changed**
> 
> The command was never the problem. Kartik's six minute outage came from deleting without looking. Now every delete is preceded by a context check, a get with the same selector and a confirmation, and production access needs a separate role. There has not been a repeat.

---

## 8. Common Myths

**✅ Pros**

- Reality: delete starts a graceful shutdown that can take up to the grace period, 30 seconds by default.
- Reality: deleting a pod owned by a ReplicaSet just makes the controller create a fresh one.
- Reality: a stuck Terminating object almost always has a finalizer nobody is removing.
- Reality: there is no undo; Git and backups are the only way back.

**❌ Cons**

- Myth: kubectl delete kills the pod immediately.
- Myth: deleting a pod is a safe way to permanently scale an app down.
- Myth: a stuck namespace means the cluster is broken and must be rebuilt.
- Myth: Kubernetes keeps deleted objects somewhere so you can restore them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting without checking the context | Production objects disappear | Check current-context, use a script that refuses the wrong one |
| Using --force as a habit | Two copies of a stateful pod can run at once | Force only when the node is confirmed dead |
| Deleting a managed pod to scale down | It comes straight back | Scale the Deployment or change replicas in Git |
| Clearing finalizers blindly | Cloud disks or load balancers are left behind and billed | Find what the finalizer guards and clean it first |
| Deleting objects that GitOps manages | Argo CD or Flux recreates them, or drift alerts fire | Remove them from Git and let the sync delete them |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when you delete a pod? | deletionTimestamp, out of endpoints, preStop, SIGTERM, grace period, SIGKILL |
| What does --cascade=orphan do? | Deletes only the owner, children keep running without ownerReferences |
| A namespace is stuck in Terminating. How do you debug it? | Read the namespace conditions, find resources with finalizers, fix or clear them |
| When is --grace-period=0 --force acceptable? | Node confirmed dead, pod object stuck, awareness of StatefulSet risks |
| How do you avoid deleting in the wrong cluster? | Context checks, get first, server dry run, --interactive, least privilege RBAC |

#### A weak answer and a strong one

> kubectl delete removes the resource. If it gets stuck you use --force.

> delete sets a deletionTimestamp, the pod leaves Service endpoints, runs preStop, gets SIGTERM and has 30 seconds by default before SIGKILL. Owners cascade to children through ownerReferences, in background mode by default. If something sticks in Terminating I look for finalizers first, and I only force delete a pod when its node is confirmed dead. After an incident where I deleted in the wrong context, I moved to a get, server dry run and interactive confirm routine.

The strong answer walks through the mechanism, treats force as a last resort, and owns a real mistake with the fix that followed.

---

## 11. Try This Today

Use a free local cluster such as kind or minikube. About 20 minutes.

- **Set up:** `kubectl create namespace lab` and `kubectl create deployment web --image=nginx:1.27 --replicas=3 -n lab`.
- **Watch a restart:** in one terminal run `kubectl get pods -n lab -w`, in another delete one pod and watch the replacement appear.
- **Orphan:** delete the Deployment with `--cascade=orphan` and confirm the ReplicaSet and pods are still there.
- **Confirm:** delete the ReplicaSet with `--interactive` and answer the prompt.
- **Clean up:** `kubectl delete namespace lab` and watch it pass through Terminating.

---

## 12. Key Takeaways

- kubectl delete is permanent; Git is your only undo.
- Pods shut down gracefully: endpoints removed, preStop, SIGTERM, then SIGKILL after the grace period.
- Owners cascade to children; background is the default, orphan leaves pods running unmanaged.
- Stuck in Terminating almost always means a finalizer; force deletion is a last resort.
- Check the context, get first, dry run on the server and confirm before deleting.
- Next up is **edit**, which shows how to change a live object in your editor, when that is fine, and why the change can vanish on the next deploy.
