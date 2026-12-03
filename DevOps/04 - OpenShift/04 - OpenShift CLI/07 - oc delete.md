# oc delete

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-delete

Mira was a DevOps engineer at an online grocery company in Hyderabad. The platform team ran about 40 services on an OpenShift 4.16 cluster, and Mira had two terminals open most days: one logged in to the `orders-dev` project and one to `orders-prod`. One Thursday evening, while cleaning up after a failed experiment, Mira typed `oc delete deployment orders-api` in what felt like the dev terminal.

It was the prod terminal. The command returned instantly with a polite `deployment.apps "orders-api" deleted`, and within seconds all six checkout pods were Terminating. For 11 minutes nobody in Hyderabad, Bengaluru or Pune could place an order. Roughly 1,400 baskets were abandoned before the team re applied the manifest from Git. The postmortem did not blame Mira. It asked a better question: why did one short command with no namespace, no preview and no second look reach production at all? This lesson answers it.

![Map of this topic. A black header node reads oc delete and points to six parts. What delete really does, a request and not a wipe. Grace period and force, SIGTERM then SIGKILL. Ways to pick targets, by name, file, label or all. Cascade and finalizers, what goes with it. Mira's wrong project, 11 minutes of no checkout. Interview questions, what they really ask.](../images/openshift-oc-delete/1796027059000-300204926.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc delete Actually Does

> 💡 **In one line**
> 
> `oc delete` asks the OpenShift API server to remove one or more objects, and the cluster then shuts them down gracefully, cleans up whatever they own and finally removes them from etcd.

It is easy to picture `oc delete` as an instant wipe, like `rm` on a laptop. It is not. The command sends a DELETE request to the API server. The API server checks that you have the `delete` permission on that resource in that project, marks the object with a `deletionTimestamp`, and from then on controllers, the kubelet and the garbage collector each do their part. The object disappears only when all of that work is finished.

That is why a pod shows `Terminating` for a few seconds, why a project can sit in `Terminating` for minutes, and why deleting a pod that belongs to a Deployment just gives you a new pod. `oc delete` uses the same logic as `kubectl delete`, because `oc` is built on top of kubectl, and it also understands OpenShift types such as `project`, `route`, `buildconfig` and `imagestream`.

> Delete is a request to the cluster. What happens next depends on owners, grace periods and finalizers.

---

## 2. The Ways to Choose What Gets Deleted

There are five common ways to point `oc delete` at objects. The outputs below are from an OpenShift 4.16 cluster; your object names will differ.

#### By type and name

```bash
oc delete pod orders-api-7c9d6b5f4-x9q4t -n orders-dev
oc delete deployment,service orders-api -n orders-dev
```

*The first form deletes one pod. The second deletes a Deployment and a Service that share the name `orders-api`.*

```plaintext
pod "orders-api-7c9d6b5f4-x9q4t" deleted
deployment.apps "orders-api" deleted
service "orders-api" deleted
```

#### By file

```bash
oc delete -f orders-api.yaml -n orders-dev
oc delete -f k8s/ -R -n orders-dev
```

*`-f` deletes exactly the objects described in a file. `-R` walks a whole folder. This mirrors `oc apply -f` from the previous topic.*

#### By label selector

```bash
oc get all -l app=orders-api -n orders-dev
oc delete all -l app=orders-api -n orders-dev
```

*Run the `get` first with the same selector, read the list, then run the `delete`.*

```plaintext
pod "orders-api-7c9d6b5f4-k2m8w" deleted
pod "orders-api-7c9d6b5f4-x9q4t" deleted
service "orders-api" deleted
deployment.apps "orders-api" deleted
replicaset.apps "orders-api-7c9d6b5f4" deleted
route.route.openshift.io "orders-api" deleted
```

#### By field selector

```bash
oc delete pod --field-selector=status.phase==Failed -n orders-dev
oc delete pod --field-selector=status.phase==Succeeded -n orders-dev
```

*Field selectors match built in fields instead of labels. These two lines clear out failed pods and finished build or job pods that eat into quota.*

#### Everything of one type

```bash
oc delete pod --all -n orders-dev
```

*`--all` removes every pod in the project. In a project that runs Deployments, they come straight back, which makes this a crude restart rather than a cleanup.*

> **Note**
> 
> The word `all` is a shortcut for common workload types: pods, Services, Deployments, ReplicaSets, StatefulSets, Jobs and a few more, plus OpenShift types like Routes and BuildConfigs. It does *not* include ConfigMaps, Secrets, PersistentVolumeClaims or RoleBindings. After `oc delete all -l app=x`, those are still there.

---

## 3. What Happens After You Press Enter

![Steps of deleting one pod from top to bottom. oc delete pod sends a request to the API server. The API server checks the RBAC delete verb. The deletionTimestamp is set and the pod shows Terminating, highlighted in yellow. The kubelet on the node sends SIGTERM and waits 30 seconds. If the finalizers list is empty the object leaves etcd, highlighted in yellow. Finally the owner ReplicaSet notices and creates a fresh pod, shown in black.](../images/openshift-oc-delete/1796027059857-57075884.png)

*Deleting a pod that a ReplicaSet owns is effectively a restart.*

- **Permission check:** the API server confirms your user or service account has the `delete` verb. `oc auth can-i delete deployments -n orders-prod` answers yes or no before you try.
- **Graceful shutdown:** the kubelet runs any `preStop` hook, then sends SIGTERM to the containers. The pod is removed from Service endpoints, so new traffic stops reaching it.
- **Grace period:** by default the kubelet waits up to 30 seconds (`terminationGracePeriodSeconds`) before sending SIGKILL.
- **Finalizers:** if the object lists finalizers, it stays in Terminating until the controllers responsible for them remove each one.
- **Owners react:** if a ReplicaSet, StatefulSet or Job owns the pod, it sees a missing replica and creates a new one.

---

## 4. Grace Period, Force and Waiting

Most of the time the default grace period is right. A few flags change it, and one of them is dangerous.

```bash
oc delete pod orders-api-7c9d6b5f4-x9q4t --grace-period=60 -n orders-dev
oc delete pod orders-api-7c9d6b5f4-x9q4t --now -n orders-dev
oc delete deployment orders-api --wait=false -n orders-dev
```

*`--grace-period=60` allows a slow app a full minute to drain. `--now` sets the grace period to 1 second. `--wait=false` returns without waiting for the object to be fully gone.*

#### Force delete, the last resort

```bash
oc delete pod orders-api-7c9d6b5f4-x9q4t --grace-period=0 --force -n orders-dev
```

*This removes the pod from the API immediately without waiting for the kubelet to confirm the container stopped.*

```plaintext
Warning: Immediate deletion does not wait for confirmation that the running resource has been terminated. The resource may continue to run on the cluster indefinitely.
pod "orders-api-7c9d6b5f4-x9q4t" force deleted
```

Read that warning slowly. If the node is unreachable, the old container may still be running and writing to a volume while a replacement starts elsewhere. For a stateless web pod that is usually harmless. For a StatefulSet pod holding a database volume, two copies writing at once can corrupt data. Force delete is for pods stuck on a node that is truly gone, after you have checked.

---

## 5. Cascade, Owners and Finalizers

Objects in OpenShift form a family tree through `metadata.ownerReferences`. A Deployment owns ReplicaSets, and each ReplicaSet owns pods. When you delete the parent, the garbage collector follows those references.

![Cascade deletion in two rows. First row: oc delete deployment orders-api, highlighted in yellow, goes to the garbage collector, which follows ownerReferences, and then to the ReplicaSets, deleted in background. Second row: the pods are terminated gracefully, and finally a black box shows what is left behind: the Service, Route and ConfigMap.](../images/openshift-oc-delete/1796027060571-318959126.png)

*Delete follows ownership. Objects that are only linked by labels or names stay behind.*

| --cascade value | What happens to children | When to use it |
|---|---|---|
| background (default) | Parent is deleted at once, children are cleaned up afterwards | Normal day to day deletes |
| foreground | Children are deleted first, parent waits with a foregroundDeletion finalizer | When a script must know everything is gone before it continues |
| orphan | Parent is deleted, children keep running with no owner | Rare migrations, such as replacing a Deployment without restarting its pods |

**Finalizers** are the other half. A PersistentVolumeClaim carries `kubernetes.io/pvc-protection`, so deleting a claim that a running pod still mounts leaves it in Terminating until that pod is gone. A project waits until every object inside it is deleted. An Operator's custom resource may wait while the Operator removes cloud resources it created.

```bash
oc get pvc orders-db-data -n orders-dev -o jsonpath='{.metadata.finalizers}{"\n"}'
oc get pod -n orders-dev -o wide | grep orders-db
```

*First see which finalizer is holding the object, then find what is still using it.*

```plaintext
["kubernetes.io/pvc-protection"]
orders-db-0   1/1   Running   0   3d2h   10.128.2.41   worker-2   <none>   <none>
```

> **Note**
> 
> You will find blog posts that remove finalizers with `oc patch` to unstick an object. That skips the cleanup the finalizer was protecting, so cloud disks, load balancers or DNS records can be left behind and billed. Fix the cause first and treat patching finalizers away as a last resort.

---

## 6. Previewing a Delete Before It Happens

The fix for Mira's evening is not a cleverer delete. It is a habit of looking first. Three tools help.

```bash
oc project -q
oc delete deployment orders-api -n orders-dev --dry-run=server
oc delete all -l app=orders-api -n orders-dev --dry-run=client -o name
```

*`oc project -q` prints just the current project. `--dry-run=server` runs the full permission and admission checks without deleting. `--dry-run=client` with `-o name` prints the list of targets.*

```plaintext
orders-prod
deployment.apps "orders-api" deleted (server dry run)
pod/orders-api-7c9d6b5f4-k2m8w
pod/orders-api-7c9d6b5f4-x9q4t
service/orders-api
deployment.apps/orders-api
replicaset.apps/orders-api-7c9d6b5f4
route.route.openshift.io/orders-api
```

The first line of that output is the whole story. The terminal Mira thought was dev was in `orders-prod`. Recent `oc` clients also support `-i` (interactive), which lists the targets and waits for a typed `y` before deleting anything.

```bash
oc delete -i all -l app=orders-api -n orders-dev
```

```plaintext
You are about to delete the following 6 resource(s):
pod/orders-api-7c9d6b5f4-k2m8w
pod/orders-api-7c9d6b5f4-x9q4t
service/orders-api
deployment.apps/orders-api
replicaset.apps/orders-api-7c9d6b5f4
route.route.openshift.io/orders-api
Do you want to continue? (y/n):
```

---

## 7. Deleting Projects and Other Big Things

Some deletes are much larger than they look.

| Command | What it removes | Risk level |
|---|---|---|
| oc delete pod NAME | One pod, usually recreated by its owner | Low, acts like a restart |
| oc delete deployment NAME | Deployment, its ReplicaSets and pods | High in prod, the app goes down |
| oc delete pvc NAME | The claim and, with a Delete reclaim policy, the data | Very high, data may be gone for good |
| oc delete all -l app=NAME | Workloads, Services and Routes with that label | High, but leaves Secrets and PVCs |
| oc delete project NAME | The namespace and everything inside it | Highest, there is no undo |
| oc delete node NAME | The node object only, not the machine | Medium, pods are rescheduled |

```bash
oc delete project orders-experiment
oc get project orders-experiment
```

*Deleting a project starts an asynchronous cleanup. The name cannot be reused until it finishes.*

```plaintext
project.project.openshift.io "orders-experiment" deleted
NAME                 DISPLAY NAME   STATUS
orders-experiment                   Terminating
```

> 💡 **Delete is not undo**
> 
> OpenShift has no recycle bin. Once an object leaves etcd, the only way back is to recreate it from Git, a backup taken with a tool such as OADP, or memory. That is why teams keep every manifest in Git: the delete becomes recoverable because the source of truth lives somewhere else.

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting a pod owned by a Deployment just triggers a replacement.
- Reality: oc delete all skips ConfigMaps, Secrets and PVCs.
- Reality: force delete only removes the API record; the container may keep running.
- Reality: a Terminating object is usually waiting on a finalizer for a reason.

**❌ Cons**

- Myth: deleting a pod is the same as removing the app.
- Myth: oc delete all wipes every object in the project.
- Myth: --force kills the process on the node instantly.
- Myth: anything stuck in Terminating is a bug you should patch away.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on the current project | Delete lands in prod instead of dev | Always pass -n and check oc project -q |
| Deleting by selector without looking | A loose label matches other apps too | Run oc get with the same -l first |
| Force deleting StatefulSet pods | Two copies can write to one volume | Confirm the node is really down first |
| Expecting delete all to clean up fully | Secrets and PVCs stay behind | Delete them by label or delete the project |
| Deleting objects that GitOps manages | Argo CD recreates them a minute later | Remove the manifest from Git instead |
| Patching away finalizers out of habit | Cloud disks and load balancers are orphaned | Find out what the finalizer waits for |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when you delete a pod managed by a Deployment? | Graceful termination, then the ReplicaSet creates a replacement |
| Why is a pod stuck in Terminating? | Finalizers, an unreachable node or a container ignoring SIGTERM, and how to check each |
| When is --force acceptable? | Only when the node is confirmed gone; risks for StatefulSets and volumes |
| What does --cascade=orphan do? | Deletes the parent but leaves children running without an owner |
| How do you avoid deleting in the wrong place? | Explicit -n, oc project -q, dry runs, -i, RBAC and GitOps |

#### A weak answer and a strong one

> oc delete removes a resource from the cluster. If it gets stuck you can use --force.

> oc delete sends a delete request; the API server sets a deletionTimestamp, the kubelet sends SIGTERM and waits for the grace period, and finalizers must clear before the object leaves etcd. Owners like a ReplicaSet will recreate deleted pods, and the default background cascade removes children of a Deployment. I avoid --force unless a node is confirmed dead, because the old container can still be writing. After a near miss on our team we made explicit -n and a server side dry run the rule for prod.

The strong answer walks through the lifecycle in order, shows the candidate knows when force is risky and ends with a real practice the team adopted.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox for OpenShift, or OpenShift Local on your laptop, and practise safely in about 30 minutes.

1. Create a test app with `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2`.
2. Delete one pod by name and watch a new one appear with `oc get pods -w`.
3. Run `oc delete deployment web --dry-run=server` and confirm nothing changed.
4. `oc create deployment` already labels everything `app=web`, so preview `oc delete all -l app=web --dry-run=client -o name` and read the list.
5. Create a ConfigMap with `oc create configmap web-config --from-literal=mode=test`, run `oc delete all -l app=web`, and notice the ConfigMap survives.
6. Clean up the ConfigMap by name and note how you would have missed it in a real cleanup.

Back in Hyderabad, Mira's team now opens every prod change with `oc project -q`, passes `-n` on every delete and runs a server side dry run first. Production deletes go through Git, so Argo CD removes objects only after a reviewed pull request. Three months later a teammate typed the same wrong command in the same wrong terminal; the dry run printed `orders-prod`, and the only cost was a nervous laugh.

---

## 12. Key Takeaways

- `oc delete` is a request; grace periods, owners and finalizers decide what happens next.
- Pods owned by a Deployment come back, so deleting them is a restart, not a removal.
- Target by name, file, label or field selector, and preview with `oc get`, `--dry-run` or `-i` first.
- `all` skips ConfigMaps, Secrets and PVCs, and deleting a project has no undo.
- Use `--force` with `--grace-period=0` only when the node is confirmed gone.
- Next up is **oc edit**, which shows how to change a live object in your editor and why that change may not last.
