# Node draining

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-draining

Aarav was the newest of four platform engineers at a general insurance company in Pune. The company ran its policy, claims and quote services on an OpenShift 4.18 cluster with three control plane nodes and nine workers. Once a month there was a patch window on Saturday from 1 AM to 3 AM, and in November it was Aarav's turn to run it alone for the first time.

Worker 1 to worker 3 went fine. Then the drain of worker 4 just sat there, printing the same line every five seconds: *Cannot evict pod as it would violate the pod's disruption budget.* After 52 minutes a senior colleague on a call suggested adding `--disable-eviction`. The drain finished in seconds, and that was the problem. Both replicas of the policy PDF service had been sitting on worker 4, both were deleted together, and the new pods took 7 minutes to pull a 1.2 GB image. In that time 3,400 renewal emails went out with download links that returned errors. Only five of nine nodes were patched by 3 AM.

On Monday Aarav was asked one simple question in the review: what does a drain actually do, and why did it refuse? This lesson answers that question properly.

![Map of this topic. At the top is Node draining. Below it are six parts: what a drain does, cordon then evict. PodDisruptionBudgets, the rule drain respects. oc adm drain flags, DaemonSets, emptyDir and force. Stuck drains, reading the retry loop. Drains by the MCO during MachineConfig rollouts. And interview questions, what they really ask.](../images/openshift-node-draining/1796030607516-553288695.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Draining Actually Is

> 💡 **In one line**
> 
> Draining a node means marking it unschedulable and then safely moving every movable pod off it through the Eviction API, so the node can be patched, rebooted or removed without breaking the applications that were running on it.

A drain is two jobs done in order. First the node is **cordoned**: `spec.unschedulable` is set to true, so the scheduler stops placing new pods there. Pods already running are not touched by the cordon. Then each pod is **evicted**, which is a polite request to the API server to remove it. The request is checked against any PodDisruptionBudget, and only then does the pod get its normal graceful shutdown.

Draining does not move a pod. The old pod is terminated, and its owner, usually a ReplicaSet or StatefulSet, creates a fresh one somewhere else. Pods without an owner never come back.

---

## 2. What Happens During a Drain

Here is the full sequence. The `oc` client does this work itself as a loop of API calls, not a single server side operation.

![Flow of a drain from top to bottom. oc adm drain worker-4 starts it, shown in black. The node is cordoned and marked unschedulable. The client lists pods on the node and skips DaemonSet pods. It sends one eviction request per pod, shown in yellow. The PDB check asks whether a disruption is allowed. If yes, the pod terminates with its preStop hook and grace period, and the controller replaces the pod on another node, shown in black. If no, the API returns 429, the client waits 5 seconds and retries the eviction.](../images/openshift-node-draining/1796030612186-602147386.png)

*Every pod goes through the eviction check. A 429 answer means try again later, not give up.*

- **Cordon:** the node shows `Ready,SchedulingDisabled` in `oc get nodes`.
- **Filter:** DaemonSet pods are skipped, because their controller would put them straight back.
- **Evict:** a POST to the pod's `eviction` subresource. If a matching PDB has no disruptions left, the API server answers HTTP 429 Too Many Requests.
- **Terminate:** an allowed eviction becomes a normal delete. The pod gets SIGTERM, runs its preStop hook, and has `terminationGracePeriodSeconds` (30 by default) before SIGKILL.

---

## 3. The oc adm drain Command and Its Flags

These commands work the same with `kubectl drain`, but on OpenShift you normally use `oc adm`. The outputs below are from an OpenShift 4.18 cluster; your node and pod names will differ.

#### Look before you drain

```bash
oc get pods -A -o wide --field-selector spec.nodeName=worker-4.ocp.internal | grep -v Completed
oc adm drain worker-4.ocp.internal --ignore-daemonsets --delete-emptydir-data --dry-run=server
```

*The field selector lists everything on the node. A server side dry run asks the API what a drain would do without evicting anything.*

#### The real drain

```bash
oc adm drain worker-4.ocp.internal \
  --ignore-daemonsets \
  --delete-emptydir-data \
  --timeout=15m
```

*The usual production form. Without a timeout the command waits forever.*

```plaintext
node/worker-4.ocp.internal cordoned
Warning: ignoring DaemonSet-managed Pods: openshift-cluster-node-tuning-operator/tuned-7xq2m, openshift-dns/dns-default-k8f4d, openshift-dns/node-resolver-4wz9p, openshift-machine-config-operator/machine-config-daemon-v6tbn, openshift-monitoring/node-exporter-2hxc7, openshift-multus/multus-5rjkd, openshift-ovn-kubernetes/ovnkube-node-q7m2d
evicting pod quotes/quote-engine-7c9d5b8f6-2lmxp
evicting pod claims/claims-api-5f7b9c6d8-8wq4n
evicting pod openshift-monitoring/prometheus-k8s-1
pod/claims-api-5f7b9c6d8-8wq4n evicted
pod/quote-engine-7c9d5b8f6-2lmxp evicted
pod/prometheus-k8s-1 evicted
node/worker-4.ocp.internal drained
```

```bash
oc get nodes
```

*Right after the drain, worker 4 is still Ready but no longer accepts new pods.*

```plaintext
NAME                    STATUS                     ROLES                  AGE    VERSION
master-0.ocp.internal   Ready                      control-plane,master   212d   v1.31.6
worker-3.ocp.internal   Ready                      worker                 212d   v1.31.6
worker-4.ocp.internal   Ready,SchedulingDisabled   worker                 212d   v1.31.6
worker-5.ocp.internal   Ready                      worker                 212d   v1.31.6
```

#### The flags you will actually use

| Flag | What it does | When to use it |
|---|---|---|
| --ignore-daemonsets | Skips DaemonSet pods instead of failing | Almost always; every OpenShift node runs several |
| --delete-emptydir-data | Allows evicting pods with emptyDir volumes; that data is lost | When you accept losing scratch data and caches |
| --force | Also deletes pods with no controller | Only after checking that nothing needs them |
| --timeout=15m | Gives up after this long (default 0 means forever) | Every scripted drain |
| --grace-period=60 | Overrides each pod's own termination period | Rarely; let apps use their own setting |
| --pod-selector | Drains only pods matching a label | Moving one app off a node |
| --dry-run=server | Shows what would happen, changes nothing | Before every risky drain |
| --disable-eviction | Deletes pods directly and ignores PDBs | Almost never; it caused Aarav's outage |

When the work is done, `oc adm uncordon worker-4.ocp.internal` makes the node schedulable again.

---

## 4. PodDisruptionBudgets: The Rule Drain Respects

A **PodDisruptionBudget** (PDB) tells the cluster how many pods of an app may be down at the same time because of voluntary disruptions like drains. It only governs evictions, not crashes.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: policy-pdf
  namespace: policy
spec:
  maxUnavailable: 1
  unhealthyPodEvictionPolicy: AlwaysAllow
  selector:
    matchLabels:
      app: policy-pdf
```

*A PDB that lets one policy PDF pod go at a time. unhealthyPodEvictionPolicy AlwaysAllow means pods that are already failing do not block the drain.*

```bash
oc get pdb -n policy
```

```plaintext
NAME         MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
policy-pdf   N/A             1                 1                     12d
```

The column that matters is **ALLOWED DISRUPTIONS**. It is calculated live from how many matching pods are healthy right now. In Aarav's cluster the old PDB said `minAvailable: 2` for a Deployment with exactly 2 replicas, so ALLOWED DISRUPTIONS was permanently 0. No drain could ever evict those pods.

A PDB only helps if the app can survive losing one pod. That needs more than one replica and replicas spread across nodes. This Deployment does both, and it shuts down gracefully:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: policy-pdf
  namespace: policy
spec:
  replicas: 3
  selector:
    matchLabels:
      app: policy-pdf
  template:
    metadata:
      labels:
        app: policy-pdf
    spec:
      terminationGracePeriodSeconds: 45
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: policy-pdf
      containers:
        - name: app
          image: image-registry.openshift-image-registry.svc:5000/policy/policy-pdf:2.7.1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 10"]
```

*Three replicas, at most one per node difference, a readiness probe, and a short preStop pause so the router stops sending traffic before the app exits.*

> **Note**
> 
> minAvailable equal to the replica count, or any PDB on a single replica app, gives zero allowed disruptions. The drain will retry forever. Prefer maxUnavailable: 1, because it keeps working when you scale the Deployment up or down.

---

## 5. Why Drains Get Stuck

A stuck drain is not a crash. It is the client politely retrying. This is what Aarav saw at 1:40 AM:

```plaintext
evicting pod policy/policy-pdf-6b8d7f9c5-q4wzt
error when evicting pods/"policy-pdf-6b8d7f9c5-q4wzt" -n "policy" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
evicting pod policy/policy-pdf-6b8d7f9c5-q4wzt
error when evicting pods/"policy-pdf-6b8d7f9c5-q4wzt" -n "policy" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

The common causes, and how to tell them apart:

| Symptom | Likely cause | Safe fix |
|---|---|---|
| Repeating disruption budget error | PDB with ALLOWED DISRUPTIONS 0 | Scale the app up, or fix the PDB with the app owner |
| Same error, but pods look healthy | Other replicas are not Ready, so the budget is used up | Fix the failing replicas first |
| Drain refuses to start, mentions local storage | Pod uses emptyDir | Add --delete-emptydir-data if that data is disposable |
| Drain refuses, mentions no controller | A bare pod created by hand | Recreate it under a Deployment, or use --force knowingly |
| Pod stays Terminating for long | Long grace period or a stuck finalizer | Check the pod's events and finalizers |

A quick pre check catches most of these before the window starts. Aarav now runs this script for each node:

```bash
#!/usr/bin/env bash
set -euo pipefail

node="${1:?usage: predrain.sh NODE_NAME}"

echo "PDBs that allow zero disruptions right now:"
oc get pdb -A -o jsonpath='{range .items[?(@.status.disruptionsAllowed==0)]}{.metadata.namespace}{"/"}{.metadata.name}{"\n"}{end}'

echo "Pods running on ${node}:"
oc get pods -A --field-selector "spec.nodeName=${node}" --no-headers | wc -l

echo "Server side dry run:"
oc adm drain "${node}" --ignore-daemonsets --delete-emptydir-data --dry-run=server
```

*predrain.sh: lists PDBs with zero allowed disruptions anywhere, counts pods on the node, then does a server side dry run.*

---

## 6. Drains You Did Not Start: The Machine Config Operator

On OpenShift you often drain nodes without typing `oc adm drain` at all. When a MachineConfig changes, for example during a cluster upgrade or after you add a kernel argument, the Machine Config Operator rolls the change through the pool one node at a time.

![MachineConfig rollout in two rows. Top row: a new MachineConfig creates a new rendered config, shown in black. The controller picks a node, up to maxUnavailable. It cordons and drains the node using the same eviction rules, shown in yellow. Bottom row: the machine config daemon writes the files and reboots the node. The node is Ready again and uncordoned. Then the next node, until the pool is Updated, shown in black.](../images/openshift-node-draining/1796030613456-50062192.png)

*The MCO uses the same Eviction API, so a bad PDB blocks an upgrade exactly like it blocks a manual drain.*

The machine config controller performs these drains. If one keeps failing, the pool stays in UPDATING, and the **MCCDrainError** alert fires in the console. You debug it with the same thinking:

```bash
oc get mcp worker
oc logs -n openshift-machine-config-operator deployment/machine-config-controller -c machine-config-controller | grep -i drain | tail -3
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker   rendered-worker-5f1c2a7d9e8b4c6a1f3e2d0b9a8c7e6f   False     True       False      9              4                   4                     0                      212d
... error when evicting pods/"policy-pdf-6b8d7f9c5-q4wzt" -n "policy" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

The pool field `maxUnavailable` (default 1) controls how many nodes drain at once. Raise it only if your PDBs and spare capacity can absorb that many empty nodes.

---

## 7. Aarav's Patch Night, Replayed Properly

In December Aarav ran the window again, with a plan agreed with the app teams the week before.

1. **Fix the budgets:** the policy PDF PDB changed from `minAvailable: 2` to `maxUnavailable: 1`, and the Deployment went to 3 replicas with a topology spread.
2. **Check capacity:** `oc adm top nodes` showed the other eight workers could absorb one node's pods with room to spare.
3. **Pre check each node:** run `predrain.sh`; no PDB showed zero allowed disruptions.
4. **Drain with a timeout:** `oc adm drain` with `--ignore-daemonsets --delete-emptydir-data --timeout=15m`, one node at a time.
5. **Patch and reboot:** apply the update, reboot, and wait until the node is Ready.
6. **Uncordon and watch:** `oc adm uncordon`, then check that error rates in the dashboards stayed flat before moving on.

All nine workers were patched in 1 hour 40 minutes. The slowest drain took 3 minutes. Not one renewal email failed, and nobody used `--disable-eviction`.

> 💡 **What changed**
> 
> The drain command was almost the same. What changed was everything around it: budgets that let one pod leave, replicas spread across nodes, a timeout, and a pre check before each node.

---

## 8. Common Myths

**✅ Pros**

- Reality: a drain only cordons and evicts; the reboot or patch is a separate step you run.
- Reality: a stuck drain is usually doing its job and protecting an app with no spare replica.
- Reality: PDBs only limit voluntary disruptions; a node crash ignores them completely.
- Reality: evicted pods are recreated new by their controller, with a new name and often a new IP.

**❌ Cons**

- Myth: draining a node also reboots or shuts it down.
- Myth: a stuck drain is a bug, so force it through.
- Myth: a PDB guarantees my app stays up during any failure.
- Myth: drain live migrates pods to another node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using --disable-eviction to unblock a drain | PDBs are ignored and all replicas can die together | Find the PDB with zero allowed disruptions and fix the cause |
| Setting minAvailable equal to replicas | No eviction is ever allowed; drains and upgrades hang | Use maxUnavailable: 1 with at least two replicas |
| Running drain with no timeout in a script | The script waits forever and the window runs out | Always pass --timeout and alert when it fails |
| Draining many nodes at once | Not enough capacity, pods stay Pending | One node at a time unless capacity is proven |
| Forgetting to uncordon | Node stays empty and the cluster runs short | Make uncordon the last step of every runbook |

---

## 10. Interview Questions on This Topic

Drains come up in almost every OpenShift or Kubernetes admin interview, usually as a story question.

| Question | What a strong answer includes |
|---|---|
| What does oc adm drain do? | Cordon, skip DaemonSet pods, evict through the Eviction API, wait for pods to be gone |
| Cordon versus drain? | Cordon only stops new scheduling; drain cordons and also evicts existing pods |
| Why would a drain hang? | PDB with zero allowed disruptions, unhealthy replicas, long termination, finalizers |
| What is --delete-emptydir-data for? | emptyDir data is lost on eviction, so drain needs explicit permission |
| How do upgrades use drains? | The MCO drains each node in a pool before writing config and rebooting, limited by maxUnavailable |

#### A weak answer and a strong one

> Drain removes the pods from the node. If it gets stuck you can use force to finish it.

> Drain first cordons the node, then evicts each pod through the Eviction API, skipping DaemonSet pods. Evictions respect PodDisruptionBudgets, so a PDB with zero allowed disruptions makes the client retry every five seconds. I check ALLOWED DISRUPTIONS before a window, run a server side dry run, and always use a timeout. The MCO uses the same mechanism during upgrades, so a bad PDB blocks upgrades too.

The second answer explains the mechanism, names the real blocker and shows a routine that prevents incidents.

---

## 11. Try This Today

You can practise this free on a local cluster in about 30 minutes.

- **Get a cluster:** create a free kind cluster with one control plane and two workers. The same steps work there with `kubectl drain` in place of `oc adm drain`. OpenShift Local is a single node cluster, so pods would have nowhere to go.
- **Deploy and protect:** create a Deployment with 2 replicas and a PDB with `minAvailable: 2`. Run `oc get pdb` and note ALLOWED DISRUPTIONS.
- **Watch it hang:** drain the node with `--timeout=60s` and read the retry messages.
- **Fix it properly:** change the PDB to `maxUnavailable: 1`, scale to 3, drain again, then `oc adm uncordon` the node.

---

## 12. Key Takeaways

- A drain cordons the node, then evicts every movable pod through the Eviction API and waits until they are gone.
- DaemonSet pods are skipped with --ignore-daemonsets; emptyDir data and bare pods need explicit flags.
- PodDisruptionBudgets decide how many pods may leave at once; watch the ALLOWED DISRUPTIONS column.
- A stuck drain is a signal to fix replicas or budgets, not a reason to use --disable-eviction.
- The Machine Config Operator drains nodes the same way during upgrades, so good PDBs keep upgrades moving.
- Next up is **Node cordoning**, which looks closely at marking nodes unschedulable on their own and when that is all you need.
