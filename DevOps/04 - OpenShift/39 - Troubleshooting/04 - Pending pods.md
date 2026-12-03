# Pending pods

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pending-pods

Samar was the only SRE on shift at an edtech company in Pune on the morning a state board published its Class 12 results. The result portal ran on an OpenShift cluster on AWS with 3 control plane nodes and 6 workers. At 10:00 AM the traffic jumped twelve times, the HorizontalPodAutoscaler did its job and asked for 40 pods of `result-api` instead of 12. Only 14 of them ever started. The other 26 sat in a state called **Pending**.

For 22 minutes nearly 3 lakh students kept refreshing a page that answered slowly or not at all. Samar restarted pods, which made things worse, and scrolled through application logs, which were empty because the pending pods had never run. The answer was sitting in one line of `oc describe pod` the whole time. This lesson is about reading that line and fixing what it says.

![Map of this topic. A black header node says Pending pods and points to six parts. What Pending means, accepted, not running. Out of CPU or memory, requests and MachineSets. How the scheduler picks, filter, score and bind. Placement and storage, selectors, taints and PVCs. Read the message, FailedScheduling events. Interview questions, what they really ask.](../images/openshift-pending-pods/1796028761238-482945055.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pending Really Means

> 💡 **In one line**
> 
> A Pending pod has been accepted by the OpenShift API server and stored in etcd, but at least one of its containers has not started yet, most often because the scheduler could not find any node where the pod is allowed to run.

Pending is a pod *phase*, not an error message. It covers two very different situations, and telling them apart is the first job:

- **Not scheduled:** the pod has no node. Its `PodScheduled` condition is `False` with reason `Unschedulable`. Nothing has happened on any worker, so there are no container logs to read.
- **Scheduled but not started:** the pod has a node and `oc get pods` shows `ContainerCreating`. The kubelet on that node is still pulling the image or mounting volumes. The phase is still Pending.

Most real incidents are the first kind, and that is the focus here. One more thing to remember: a pod that never gets created at all, for example because a ResourceQuota blocked it, is not Pending. It simply does not exist, and the error lives on the ReplicaSet instead.

---

## 2. How the Scheduler Picks a Node

OpenShift runs the standard Kubernetes scheduler as pods in the `openshift-kube-scheduler` namespace, managed by the kube scheduler operator. Every new pod without a node goes through the same cycle.

![Scheduling cycle from top to bottom. A new pod with no node yet goes to Filter, highlighted in yellow, which drops nodes that cannot fit. If zero nodes fit, the pod stays Pending with a FailedScheduling event, shown in black. If some nodes fit, Score ranks the nodes left, then Bind sets nodeName on the pod, and finally the kubelet starts it by pulling the image, mounting volumes and running containers, shown in black.](../images/openshift-pending-pods/1796028761894-204986405.png)

*If the filter step removes every node, the pod waits in the queue and the scheduler records why.*

- **Filter:** removes nodes that fail a hard rule: not enough unrequested CPU or memory, a nodeSelector or required affinity that does not match, a taint the pod does not tolerate, a volume that cannot attach in that zone, or a host port already in use.
- **Score:** ranks the survivors, for example spreading replicas across zones and balancing load. Scoring never makes a pod Pending; only filtering does.
- **Bind:** writes the chosen node into `spec.nodeName`. From here the kubelet takes over.

The key detail: the scheduler counts **requests**, not real usage. A node running at 20% CPU can still reject your pod if the requests already reserved on it add up to its allocatable CPU.

---

## 3. Read the Scheduler's Message First

Start with a list of stuck pods, then describe one of them. The outputs below are from an OpenShift 4 cluster on AWS during Samar's incident; your names and numbers will differ.

```bash
oc get pods -n results --field-selector=status.phase=Pending
oc describe pod result-api-6f9c7d8b4-q2lwx -n results | sed -n '/^Events:/,$p'
```

*The field selector filters by phase. The sed part prints only the Events section at the end of the describe output.*

```plaintext
NAME                         READY   STATUS    RESTARTS   AGE
result-api-6f9c7d8b4-q2lwx   0/1     Pending   0          9m
result-api-6f9c7d8b4-t8mzn   0/1     Pending   0          9m
result-api-6f9c7d8b4-x4kpd   0/1     Pending   0          9m

Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  9m    default-scheduler  0/9 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 Insufficient cpu. preemption: 0/9 nodes are available: 3 Preemption is not helpful for scheduling, 6 No preemption victims found for incoming pod.
```

Read the message like a bill. **0/9 nodes are available** means every node failed. Then each group of nodes gets a reason: the 3 control plane nodes carry a taint that normal workloads do not tolerate, and all 6 workers lack enough unrequested CPU. The preemption part says evicting lower priority pods would not help either.

To see these messages across a whole project at once, filter events by reason:

```bash
oc get events -n results --field-selector reason=FailedScheduling --sort-by=.lastTimestamp
```

> **Note**
> 
> Events are kept only for a few hours by default. If a pod has been Pending since yesterday, the scheduler still retries it and writes fresh events, so describe the pod again rather than trusting an old screenshot.

---

## 4. Not Enough CPU or Memory

`Insufficient cpu` or `Insufficient memory` is the most common message. Compare what is reserved with what is really used:

```bash
oc describe node ip-10-0-141-27.ap-south-1.compute.internal | grep -A 6 'Allocated resources'
oc adm top nodes
```

*The first shows the sum of requests on one worker. The second shows real usage from the metrics API.*

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                3420m (97%)   6 (171%)
  memory             9216Mi (62%)  14Gi (97%)

NAME                                         CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-141-27.ap-south-1.compute.internal   690m         19%    7104Mi          48%
```

This was Samar's real problem. Each `result-api` pod requested 1 full CPU but used about 150m. The node was 97% reserved and only 19% busy. There are three honest fixes:

- **Right size the requests:** set requests close to observed usage, for example the 95th percentile from the OpenShift monitoring dashboards, plus some headroom.
- **Add capacity now:** scale the worker MachineSet: `oc scale machineset ocp-prod-x7k2p-worker-ap-south-1a --replicas=4 -n openshift-machine-api`. A new AWS worker usually joins within about 5 to 10 minutes.
- **Add capacity automatically:** run the cluster autoscaler. In OpenShift that is one `ClusterAutoscaler` named `default` plus a `MachineAutoscaler` for each MachineSet.

```yaml
apiVersion: autoscaling.openshift.io/v1beta1
kind: MachineAutoscaler
metadata:
  name: worker-ap-south-1a
  namespace: openshift-machine-api
spec:
  minReplicas: 2
  maxReplicas: 6
  scaleTargetRef:
    apiVersion: machine.openshift.io/v1beta1
    kind: MachineSet
    name: ocp-prod-x7k2p-worker-ap-south-1a
```

*A MachineAutoscaler lets the cluster autoscaler grow this MachineSet up to 6 workers when pods are Pending for lack of resources.*

The autoscaler only reacts to pods that would fit on a new node. A pod requesting 20 CPUs on a MachineSet of 4 vCPU machines stays Pending forever, no matter how many nodes are added.

---

## 5. Selectors, Affinity and Taints

If the message says `node(s) didn't match Pod's node affinity/selector` or `had untolerated taint`, the cluster has room but your rules forbid it.

- **nodeSelector and affinity:** the pod asks for a label, such as `node-role.kubernetes.io/infra` or `disktype=ssd`, that no schedulable node carries. Check with `oc get nodes -L disktype`.
- **Project node selector:** an OpenShift specific trap. The `openshift.io/node-selector` annotation on a namespace is merged into every pod in that project. Your YAML looks clean, yet the live pod has a selector you never wrote.
- **Taints:** infra, GPU or control plane nodes often carry taints. Pods need a matching toleration in `spec.tolerations`.

```bash
oc get namespace results -o jsonpath='{.metadata.annotations.openshift\.io/node-selector}{"\n"}'
oc get pod result-api-6f9c7d8b4-q2lwx -n results -o jsonpath='{.spec.nodeSelector}{"\n"}'
oc describe nodes | grep -E '^Name:|^Taints:'
```

*Compare the selector on the live pod with the labels and taints the nodes really have.*

```plaintext
env=prod-batch
{"env":"prod-batch","kubernetes.io/os":"linux"}
Name:               ip-10-0-141-27.ap-south-1.compute.internal
Taints:             <none>
Name:               ip-10-0-152-90.ap-south-1.compute.internal
Taints:             <none>
```

Here the project annotation adds `env=prod-batch`, and if no worker carries that label, every pod in the project waits. Fix either the annotation or the node labels, never both blindly.

---

## 6. Storage, Quota and Other Causes

The remaining causes are less common but show up in every on call rotation sooner or later. Keep this table close.

| Message or symptom | Real cause | Fix |
|---|---|---|
| Insufficient cpu or memory | Requests on every node already add up to allocatable | Lower requests, scale the MachineSet, enable the autoscaler |
| didn't match Pod's node affinity/selector | Selector or project node selector matches no node | Fix labels or the namespace annotation |
| had untolerated taint | Only tainted nodes have room | Add a toleration or free normal workers |
| pod has unbound immediate PersistentVolumeClaims | The PVC is itself Pending | Check the StorageClass and `oc describe pvc` |
| had volume node affinity conflict | The volume lives in another availability zone | Use WaitForFirstConsumer classes, keep pods in that zone |
| No pod at all, ReplicaSet shows FailedCreate | ResourceQuota or admission blocked creation | Read `oc describe rs`, raise quota or lower requests |
| ContainerCreating for minutes | Scheduled, slow image pull or mount | Read pod events on that node |

For the quota case the evidence is on the ReplicaSet, for example `exceeded quota: compute-quota, requested: requests.cpu=1, used: requests.cpu=20, limited: requests.cpu=20`. Engineers often waste time hunting for a Pending pod that was never created.

---

## 7. Samar's Incident, Replayed Properly

Here is the same results morning with a clear head. This triage path works for almost any Pending pod.

![Triage decision tree. A black start node says pod is Pending, run oc describe pod first. It leads to a yellow question: is PodScheduled true? If no, go to a yellow node, read FailedScheduling, the scheduler says why. If yes, go to ContainerCreating, check image pull and mounts. From read FailedScheduling two branches follow: Insufficient cpu or memory, fix requests or add nodes. And selector, taint or PVC, fix labels, tolerations or claims.](../images/openshift-pending-pods/1796028762778-120187797.png)

*One describe command tells you which branch you are on.*

1. **Find the stuck pods:** `oc get pods -n results --field-selector=status.phase=Pending` shows 26.
2. **Read one message:** `oc describe pod` says *6 Insufficient cpu*, so this is a capacity question.
3. **Compare reserved and real:** `oc describe node` shows 97% CPU requested while `oc adm top nodes` shows 19% used.
4. **Buy time:** scale the worker MachineSets so new workers start joining.
5. **Fix the root cause:** change the request from 1 CPU to 250m in the Deployment and roll it out.
6. **Verify:** watch `oc get pods -n results -w` until all 40 show Running, then confirm the HPA is satisfied.

```bash
oc set resources deployment/result-api -n results --requests=cpu=250m,memory=512Mi --limits=memory=768Mi
oc rollout status deployment/result-api -n results
```

```plaintext
deployment.apps/result-api resource requirements updated
Waiting for deployment "result-api" rollout to finish: 32 of 40 updated replicas are available...
deployment "result-api" successfully rolled out
```

> 💡 **What changed**
> 
> Samar did not need more servers as much as honest numbers. With requests matched to real usage, the same 6 workers held all 40 pods. For the next result day the team added a MachineAutoscaler with a maximum of 6 per MachineSet, and 60 pods scheduled in under 90 seconds.

---

## 8. Common Myths

**✅ Pros**

- Reality: Pending pods have no logs because no container ever ran; the answer is in events.
- Reality: the scheduler counts requests, so a quiet node can still be full.
- Reality: deleting a Pending pod just creates an identical one that waits again.
- Reality: the autoscaler only helps when the pod would fit on a new node of that MachineSet.

**❌ Cons**

- Myth: check the application logs to see why a pod is Pending.
- Myth: if oc adm top nodes shows low CPU, there is room for more pods.
- Myth: deleting and recreating the pod will unstick it.
- Myth: turning on the cluster autoscaler fixes every Pending pod.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying large requests from a template | Nodes fill up on paper while sitting idle | Base requests on measured usage |
| Ignoring the project node selector | Pods get a selector nobody can find in Git | Check the namespace annotation early |
| Removing taints from control plane nodes | App load lands on etcd and API servers | Add workers or tolerate only infra nodes |
| Looking for a Pending pod after a quota error | The pod was never created | Describe the ReplicaSet and the quota |
| Restarting pods during the incident | New pods join the same queue | Read the FailedScheduling message first |

---

## 10. Interview Questions on This Topic

Pending pods are a favourite in OpenShift and Kubernetes interviews because they test whether you understand scheduling, not just YAML.

| Question | What a strong answer includes |
|---|---|
| What does Pending mean? | Accepted by the API, not all containers started; unscheduled versus ContainerCreating |
| How do you debug it? | oc describe pod, FailedScheduling message, PodScheduled condition |
| Node is at 20% CPU but pods say Insufficient cpu. Why? | Scheduler uses requests, not usage; compare Allocated resources with top |
| How does OpenShift add nodes automatically? | ClusterAutoscaler named default plus MachineAutoscaler per MachineSet |
| What is a project node selector? | openshift.io/node-selector annotation merged into every pod in the namespace |

#### A weak answer and a strong one

> When a pod is Pending I check the logs and restart the pod. If that does not work I add more nodes.

> Pending means the pod is accepted but not running, usually unscheduled. I run oc describe pod and read the FailedScheduling message, which tells me per node why it was filtered: resources, selectors, taints or volumes. For Insufficient cpu I compare requested CPU in oc describe node with real usage in oc adm top nodes. Once we fixed 26 Pending pods by cutting a 1 CPU request to 250m instead of buying servers.

The strong answer follows the scheduler's own logic and shows the candidate knows the difference between requests and usage.

---

## 11. Try This Today

Make a pod Pending on purpose and read the reason. This takes about 15 minutes and costs nothing.

- **Get a cluster:** sign up for the free Red Hat Developer Sandbox, or run OpenShift Local on a laptop with enough RAM. Any Kubernetes cluster such as kind also works with `kubectl` in place of `oc`.
- **Create a pod with an impossible selector:** `oc run lab --image=registry.access.redhat.com/ubi9/ubi-minimal --overrides='{"spec":{"nodeSelector":{"disktype":"nvme-gold"}}}' -- sleep 3600`
- **Read the reason:** run `oc get pod lab` and `oc describe pod lab` and find the *didn't match Pod's node affinity/selector* line.
- **Clean up:** `oc delete pod lab`, then on OpenShift Local or kind apply a pod whose YAML requests `cpu: "64"` and compare the message. In the Sandbox the quota blocks that pod instead, which is a lesson too.

---

## 12. Key Takeaways

- Pending means accepted but not running; first check whether the pod is scheduled at all.
- The FailedScheduling event in oc describe pod tells you, node group by node group, why the pod did not fit.
- The scheduler counts requests, not usage, so oversized requests make Pending pods on quiet nodes.
- Selectors, the OpenShift project node selector, taints and volume zones are the other usual causes.
- MachineSets and the cluster autoscaler add workers, but only when the pod would fit on one.
- Next up is **OOMKilled**, which explains what happens when a running container uses more memory than its limit and how to fix it.
