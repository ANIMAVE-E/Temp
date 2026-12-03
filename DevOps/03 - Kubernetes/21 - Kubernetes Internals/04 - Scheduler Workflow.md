# Scheduler Workflow

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-scheduler-workflow

Yuvan worked on the platform team of a food delivery company in Hyderabad. On the night of the IPL final, orders jumped from 900 a minute to 4,200 a minute in the first innings break. The Horizontal Pod Autoscaler did its job and raised the checkout service from 20 replicas to 60. Dashboards showed the replica count climbing, so everyone relaxed.

Twelve minutes later the payment team called. Checkout latency had crossed 6 seconds and about 1,100 orders had failed. Yuvan ran `kubectl get pods` and saw 18 checkout Pods stuck in `Pending`. The cluster had nine worker nodes and the Grafana CPU panel showed them at only 45% usage. Yuvan could not understand why Kubernetes refused to place Pods on nodes that were clearly half idle. The answer was sitting in one event message, and it took a proper understanding of the scheduler to read it.

![Map of this topic. A black header node reads Scheduler Workflow and points to six parts. The scheduling cycle: queue, filter, score, bind. Filter plugins: which nodes can run it. Score plugins: which node is best. Steering the choice: requests, affinity and taints. Pending and preemption: Yuvan's IPL night. Interview questions: what they really ask.](../images/kubernetes-scheduler-workflow/1796029321419-532786069.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Scheduler Actually Does

> 💡 **In one line**
> 
> The kube-scheduler is a control plane component that watches for Pods with no node assigned, picks the best node for each one by filtering and scoring every candidate, and records that choice in the API server so the kubelet on that node can start the Pod.

The scheduler does not start containers, and it never talks to the kubelet or etcd. Its whole job is to fill one field, `spec.nodeName`, on Pods that do not have it yet. Pulling images and starting containers is the kubelet's job.

On a kubeadm cluster the scheduler runs as a static Pod defined in `/etc/kubernetes/manifests/kube-scheduler.yaml` and serves health and metrics on port `10259`. On managed services like Amazon EKS, Azure Kubernetes Service and Google Kubernetes Engine, the provider runs it for you, but it behaves the same way. If you run three control plane nodes, three scheduler processes run, and only the one holding the leader lease does any work.

```bash
kubectl get lease kube-scheduler -n kube-system
```

*The lease shows which control plane node currently holds scheduler leadership.*

```plaintext
NAME             HOLDER                                                AGE
kube-scheduler   cp-2_5b8c1e2a-7f3d-4a61-9c0e-2d4f8a7b6c11             41d
```

---

## 2. The Scheduling Cycle Step by Step

The scheduler is built on the **scheduling framework**. Each step of the workflow is an extension point, and plugins plug into those points. The default profile, called `default-scheduler`, turns on a standard set of plugins. One Pod at a time goes through the cycle below.

![Scheduler workflow in three rows of two steps. First row: the scheduling queue holds a Pod with no nodeName, then Filter drops nodes that cannot fit, highlighted yellow. Second row: Score ranks the nodes left, highlighted yellow, then Reserve and Permit hold the chosen node in the scheduler cache. Third row: Bind sends a POST to the pods binding subresource, then in black the kubelet starts the Pod because spec.nodeName is set.](../images/kubernetes-scheduler-workflow/1796029322099-121092268.png)

*The scheduling cycle picks a node. The binding cycle writes that choice to the API server.*

1. **Queue:** an informer watches the API server for Pods with an empty `spec.nodeName` and a `schedulerName` of `default-scheduler`. They wait in the active queue, sorted by priority.
2. **PreFilter:** plugins compute data about the Pod once, such as its total resource requests or its topology spread rules.
3. **Filter:** every candidate node is checked. A node that fails any filter plugin is out. The survivors are called *feasible nodes*.
4. **PostFilter:** runs only when no node is feasible. The default plugin here is preemption, covered in section 7.
5. **PreScore, Score and NormalizeScore:** each scoring plugin gives every feasible node a score from 0 to 100, scores are multiplied by plugin weights and summed.
6. **Reserve:** the highest scoring node is picked (ties are broken randomly) and its resources are marked used in the scheduler cache. The binding cycle then runs in the background while the next Pod is scheduled, so the cache must hold the decision before the API server confirms it.
7. **Permit:** a plugin can approve, deny or make the Pod wait. Gang scheduling plugins use this point.
8. **PreBind and Bind:** volumes are bound if needed, then the scheduler creates a `Binding` object for the Pod through the API server, which sets `spec.nodeName`.

---

## 3. Filtering: Which Nodes Can Run the Pod

Filtering is a set of yes or no checks. These are the filter plugins you will meet most often in event messages.

| Filter plugin | What it checks | Typical event text when it fails |
|---|---|---|
| NodeResourcesFit | Free allocatable CPU, memory and other resources versus the Pod's `requests` | Insufficient cpu, Insufficient memory |
| NodeAffinity | nodeSelector and required nodeAffinity rules | node(s) didn't match Pod's node affinity/selector |
| TaintToleration | Node taints with NoSchedule or NoExecute effect | node(s) had untolerated taint |
| NodeUnschedulable | Nodes cordoned with `kubectl cordon` | node(s) were unschedulable |
| NodePorts | A requested hostPort already in use | node(s) didn't have free ports |
| PodTopologySpread | maxSkew rules with DoNotSchedule | node(s) didn't match pod topology spread constraints |
| VolumeBinding and VolumeZone | PersistentVolume zone and binding rules | node(s) had volume node affinity conflict |
| InterPodAffinity | Required Pod affinity and anti affinity | node(s) didn't match pod anti-affinity rules |

> **Note**
> 
> NodeResourcesFit compares requests with allocatable capacity, not with real usage. A node using 10% CPU can still be full if the Pods on it have requested 95% of its allocatable CPU. This is exactly what bit Yuvan.

---

## 4. Scoring: Picking the Best Node

After filtering, several nodes may be feasible. Score plugins rank them. Each plugin returns 0 to 100 per node, and the weighted total decides the winner.

| Score plugin | What it prefers |
|---|---|
| NodeResourcesFit (LeastAllocated by default) | Nodes with more free requested capacity, which spreads load |
| NodeResourcesBalancedAllocation | Nodes where CPU and memory usage stay balanced after placing the Pod |
| ImageLocality | Nodes that already have the container image, so startup is faster |
| InterPodAffinity | Nodes matching preferred Pod affinity terms |
| NodeAffinity | Nodes matching preferred node affinity terms |
| PodTopologySpread | Nodes that keep replicas evenly spread across zones or hosts |

In very large clusters, checking every node is slow. The scheduler stops filtering once it finds enough feasible nodes, controlled by `percentageOfNodesToScore`. By default the percentage adapts to cluster size and the scheduler always checks at least 100 nodes, so clusters under 100 nodes always get every node checked.

You can change scoring behaviour with a `KubeSchedulerConfiguration` file passed to the scheduler with `--config`. A common change is a second profile that packs Pods tightly, which suits batch jobs and saves money with the cluster autoscaler.

```yaml
apiVersion: kubescheduler.config.k8s.io/v1
kind: KubeSchedulerConfiguration
clientConnection:
  kubeconfig: /etc/kubernetes/scheduler.conf
profiles:
  - schedulerName: default-scheduler
  - schedulerName: bin-packing-scheduler
    pluginConfig:
      - name: NodeResourcesFit
        args:
          scoringStrategy:
            type: MostAllocated
            resources:
              - name: cpu
                weight: 1
              - name: memory
                weight: 1
```

*Two profiles in one scheduler process. Pods choose one with `spec.schedulerName`. MostAllocated prefers fuller nodes, so empty nodes can be removed.*

---

## 5. Watching the Scheduler Work

You never call the scheduler directly, but its decisions are visible through Pod fields and events. The outputs below come from a kubeadm cluster running Kubernetes 1.31; names and numbers on yours will differ.

#### Where did the Pod land?

```bash
kubectl get pods -l app=checkout -o wide
```

*The NODE column is `spec.nodeName`, filled in by the scheduler.*

```plaintext
NAME                        READY   STATUS    RESTARTS   AGE   IP            NODE        NOMINATED NODE   READINESS GATES
checkout-6c9f8d7b5d-2kq7x   1/1     Running   0          14m   10.244.3.17   worker-3    <none>           <none>
checkout-6c9f8d7b5d-9lmzp   0/1     Pending   0          4m    <none>        <none>      <none>           <none>
```

#### Why is it Pending?

```bash
kubectl describe pod checkout-6c9f8d7b5d-9lmzp | sed -n '/Events:/,$p'
```

*The Events section at the bottom of describe is where the scheduler explains itself.*

```plaintext
Events:
  Type     Reason            Age                  From               Message
  ----     ------            ----                 ----               -------
  Warning  FailedScheduling  2m10s (x5 over 4m)   default-scheduler  0/9 nodes are available: 3 node(s) had untolerated taint {dedicated: batch}, 6 Insufficient cpu. preemption: 0/9 nodes are available: 3 Preemption is not helpful for scheduling, 6 No preemption victims found for incoming pod.
```

Read the message as a tally. Nine nodes were checked. Three were rejected by a taint, six by CPU requests. Then preemption was tried and could not help. Every node is accounted for, which tells you exactly which filter to fix.

#### Check requested capacity, not usage

```bash
kubectl describe node worker-3 | sed -n '/Allocated resources:/,/Events:/p'
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                3800m (96%)   7 (178%)
  memory             5612Mi (38%)  9Gi (63%)
  ephemeral-storage  0 (0%)        0 (0%)
  hugepages-1Gi      0 (0%)        0 (0%)
  hugepages-2Mi      0 (0%)        0 (0%)
Events:              <none>
```

---

## 6. Steering the Scheduler From the Pod Spec

You influence placement through the Pod template. This Deployment uses the four tools you will use most: requests, node affinity, tolerations and topology spread.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: checkout
spec:
  replicas: 20
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      priorityClassName: business-critical
      containers:
        - name: checkout
          image: registry.example.com/checkout:4.12.0
          resources:
            requests:
              cpu: 400m
              memory: 512Mi
            limits:
              memory: 512Mi
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
              - matchExpressions:
                  - key: node.kubernetes.io/instance-type
                    operator: In
                    values:
                      - c6i.2xlarge
                      - c6i.4xlarge
      tolerations:
        - key: dedicated
          operator: Equal
          value: web
          effect: NoSchedule
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: checkout
```

*Validated with kubeconform. Each field maps to a filter or score plugin.*

- **requests:** what NodeResourcesFit adds up. Set them close to real steady usage, measured from metrics, not guessed.
- **requiredDuringSchedulingIgnoredDuringExecution:** a hard filter. If no node matches, the Pod stays Pending. The *preferred* form only adds score.
- **tolerations:** allow the Pod onto nodes tainted `dedicated=web:NoSchedule`. A toleration permits a node; it does not attract the Pod to it.
- **topologySpreadConstraints:** with `ScheduleAnyway` this only affects scoring. With `DoNotSchedule` it becomes a filter and can leave Pods Pending.
- **priorityClassName:** sets the Pod's priority, which decides queue order and preemption.

---

## 7. Pending Pods, the Queue and Preemption

When no node passes filtering, the scheduler does not give up. It runs PostFilter, and the default PostFilter plugin is **DefaultPreemption**.

![Flow when a Pod cannot be placed, top to bottom. No node passes Filter, so the Pod is unschedulable. PostFilter runs the DefaultPreemption plugin, highlighted yellow. A decision asks whether lower priority victims were found. If yes, the victims are evicted and the Pod gets a nominatedNodeName, highlighted yellow. If no, the Pod goes to the unschedulable pool and a FailedScheduling event is recorded, shown grey. Both paths lead back to the queue, shown black, where the Pod is retried when the cluster changes.](../images/kubernetes-scheduler-workflow/1796029322756-448310600.png)

*Preemption only helps a Pod whose priority is higher than the Pods it would replace.*

Preemption looks for a node where evicting some lower priority Pods would make room. If it finds one, those Pods get a graceful termination, the pending Pod's `status.nominatedNodeName` is set, and it is retried. If no victims exist, the Pod moves to the unschedulable pool. The scheduler moves it back to the active queue when something relevant changes, such as a node joining or another Pod being deleted, and also retries it periodically.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: business-critical
value: 100000
preemptionPolicy: PreemptLowerPriority
globalDefault: false
description: Customer facing services such as checkout and payments
```

*Pods using this class can preempt Pods with a lower value. Keep values below one billion; higher values are reserved for system classes.*

```bash
kubectl get priorityclass
```

```plaintext
NAME                      VALUE        GLOBAL-DEFAULT   AGE     PREEMPTIONPOLICY
business-critical         100000       false            3m      PreemptLowerPriority
system-cluster-critical   2000000000   false            41d     PreemptLowerPriority
system-node-critical      2000001000   false            41d     PreemptLowerPriority
```

Preemption cannot create capacity. If every Pod has the same priority, nothing can be evicted, which is what *No preemption victims found* means. Then only freeing requests or adding nodes helps, which is the job of the cluster autoscaler or Karpenter.

---

## 8. Yuvan's IPL Night, Replayed Properly

Here is how the incident goes once Yuvan reads the scheduler correctly. The fix took 9 minutes on the night, and the permanent fix went in the next morning.

1. **Read the event:** 6 nodes reported *Insufficient cpu* and 3 had an untolerated `dedicated=batch` taint. Real CPU usage was irrelevant.
2. **Check requests:** each checkout Pod requested `2` CPU but used about 350m at peak. Twenty Pods were reserving 40 cores while using 7.
3. **Quick relief:** scale the nightly report Deployment, a low value workload, down to zero to free requested CPU on the web nodes.
4. **Right size:** change checkout requests to `400m` CPU based on a week of p95 usage, and roll out.
5. **Protect the important Pods:** create the `business-critical` PriorityClass so checkout can preempt batch Pods next time.
6. **Add room to grow:** enable the cluster autoscaler on the web node group with a maximum of 15 nodes.

```bash
kubectl -n checkout set resources deployment/checkout -c checkout --requests=cpu=400m,memory=512Mi
kubectl -n checkout rollout status deployment/checkout
kubectl -n checkout get pods --field-selector status.phase=Pending
```

*Lower the request, wait for the rollout, then confirm nothing is Pending.*

```plaintext
deployment.apps/checkout resource requirements updated
Waiting for deployment "checkout" rollout to finish: 42 of 60 updated replicas are available...
deployment "checkout" successfully rolled out
No resources found in checkout namespace.
```

> 💡 **What changed**
> 
> The nodes, the cluster and the scheduler stayed the same. Yuvan stopped looking at CPU usage graphs and started reading scheduler events and requested capacity. The scheduler had been doing exactly what the Pod specs asked for.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the scheduler only places Pods; the kubelet starts the containers.
- Reality: placement uses requests, so an idle looking node can be full.
- Reality: preemption needs a priority difference and cannot add nodes.
- Reality: tolerations only allow a node; use affinity to attract Pods to it.

**❌ Cons**

- Myth: the scheduler creates and runs the containers on the node.
- Myth: the scheduler places Pods on nodes with the lowest real CPU usage.
- Myth: setting a PriorityClass guarantees a Pod will always be scheduled.
- Myth: adding a toleration pins the Pod to the tainted nodes.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Guessing large CPU requests | Nodes fill up on paper and Pods sit Pending | Size requests from p95 usage metrics |
| No requests at all | The scheduler thinks Pods cost nothing and overpacks nodes | Always set CPU and memory requests |
| Required affinity on a label no node has | Every replica stays Pending forever | Check labels with `kubectl get nodes --show-labels` |
| DoNotSchedule spread with one zone down | New replicas cannot satisfy maxSkew | Use ScheduleAnyway unless spread is a hard rule |
| Setting nodeName by hand | Skips the scheduler and its checks entirely | Use nodeSelector or affinity instead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does the scheduler pick a node? | Queue, filter to feasible nodes, score, reserve, bind through the API server |
| A Pod is Pending. How do you debug it? | describe pod events, read the per node tally, check requests, taints, affinity, PVC zone |
| Does the scheduler use real usage? | No, it uses requests against allocatable; metrics are for HPA and autoscalers |
| What is preemption? | PostFilter evicts lower priority Pods, sets nominatedNodeName, needs PriorityClass |
| Can you run two schedulers? | Yes, as profiles or separate deployments, chosen by spec.schedulerName |

#### A weak answer and a strong one

> The scheduler looks at all the nodes and puts the Pod on the one with the most free CPU.

> The kube-scheduler watches for Pods with no nodeName. It filters out nodes that fail checks like resource requests, taints and affinity, scores the rest with plugins like LeastAllocated and ImageLocality, reserves the winner in its cache, and binds the Pod through the API server. If nothing fits, DefaultPreemption may evict lower priority Pods. During an IPL traffic spike I found Pods Pending on half idle nodes because requests were five times real usage, and fixing requests cleared it.

The strong answer names the stages in order, separates requests from usage and ends with a real debugging story that invites good follow up questions.

---

## 11. Try This Today

Use kind or minikube on your laptop, both free, and watch the scheduler reject and place Pods in about 20 minutes.

- **Create a cluster:** `kind create cluster --name sched`, a single node cluster is enough.
- **Taint the node:** `kubectl taint nodes sched-control-plane dedicated=batch:NoSchedule`, then create a Deployment and watch it go Pending.
- **Read the event:** `kubectl describe pod` and find the untolerated taint message.
- **Fix it two ways:** add a matching toleration, then remove it and instead remove the taint with `kubectl taint nodes sched-control-plane dedicated-`.

---

## 12. Key Takeaways

- The scheduler only sets `spec.nodeName`; the kubelet does the rest.
- Every Pod goes through queue, filter, score, reserve, permit and bind.
- Filtering and NodeResourcesFit use requests against allocatable, never real usage.
- The FailedScheduling event gives a per node tally that points to the exact filter to fix.
- Preemption needs a PriorityClass difference and cannot create new capacity.
- Next up is **API Server Request Flow**, which follows a request through authentication, authorization and admission before it is stored.
