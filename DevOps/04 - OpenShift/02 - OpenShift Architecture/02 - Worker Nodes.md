# Worker Nodes

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-worker-nodes

Kartik was an SRE at a stock broking app in Mumbai. The trading backend ran on OpenShift 4.18 on AWS in ap-south-1: three control plane nodes and 12 worker nodes, each an m6i.2xlarge. The service that mattered most was `order-gateway`, which took buy and sell orders from about 2 lakh active users. It ran two replicas, and everyone assumed two was safe.

At 9:22 AM on a busy Monday, seven minutes after the market opened, a back office reconciliation job with no memory limit grew to almost 30 GB on one worker. The node ran out of memory, slowed to a crawl and stopped talking to the cluster. By bad luck, both `order-gateway` pods were on that node. For 9 minutes every order failed, about 6,800 of them, and the support lines lit up.

The cluster did heal itself in the end, but slowly, and the broken node sat there for another 40 minutes until Kartik rebooted it from the AWS console. Kartik realised the team knew a lot about pods and almost nothing about the machines underneath them. This lesson is what Kartik learned about **worker nodes**.

![Map of this topic. A black header node called Worker Nodes points to six parts. What a worker is, where your pods run. What runs on it: kubelet and CRI-O. Node health: conditions and heartbeats. When a node fails: NotReady and eviction. Self healing: spread, drain and replace. And interview questions, what they really ask, shown in grey.](../images/openshift-worker-nodes/1796033588250-107919943.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Worker Node Actually Is

> 💡 **In one line**
> 
> A worker node is a machine in the cluster, virtual or physical, whose job is to run your application pods, using the kubelet to take instructions from the control plane and CRI-O to run the containers.

The control plane decides what should run and where. Workers do the running. In OpenShift 4, every worker runs Red Hat Enterprise Linux CoreOS, an operating system managed by the cluster itself. You do not log in and install packages on a worker. Changes reach it through the Machine Config Operator, which treats the whole pool of workers as one unit.

A worker carries the label `node-role.kubernetes.io/worker` and has no control plane taint, so the scheduler is free to place ordinary pods on it. On cloud platforms, each worker is backed by a **Machine** object, and a **MachineSet** keeps the right number of them alive, much like a ReplicaSet does for pods.

---

## 2. What Runs on Every Worker

Before a single app pod starts, a worker already runs two system services and a set of platform pods.

![Components on a worker node. At the top, in black, the API server on the control plane. It connects to the kubelet, a systemd service highlighted in yellow. The kubelet talks to two things: CRI-O, which runs the containers, and the Node Lease, a heartbeat renewed every 10 seconds. CRI-O runs your pods, such as order-gateway and batch jobs, and DaemonSet pods such as ovnkube-node, dns and tuned, shown in grey.](../images/openshift-worker-nodes/1796033589753-241645675.png)

*The kubelet is the worker's link to the cluster. If it goes quiet, the cluster loses sight of the node.*

| Piece | Runs as | Job |
|---|---|---|
| kubelet | systemd service | Watches for pods assigned to this node, starts them, reports status |
| CRI-O | systemd service | Container runtime that pulls images and runs containers |
| ovnkube-node | DaemonSet pod | Programs pod networking and Service rules on the node |
| dns-default and node-resolver | DaemonSet pods | Cluster DNS and host name resolution |
| machine-config-daemon | DaemonSet pod | Applies OS and kubelet changes from the Machine Config Operator |
| node-exporter | DaemonSet pod | Exposes CPU, memory and disk metrics to Prometheus |

The outputs below are from an OpenShift 4.18 cluster on AWS; your node names and versions will differ.

```bash
oc get nodes -l node-role.kubernetes.io/worker
oc debug node/ip-10-0-41-17.ap-south-1.compute.internal -- chroot /host systemctl is-active kubelet crio
```

*The first command lists workers. The second checks the two systemd services on one worker through a debug pod.*

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION
ip-10-0-41-17.ap-south-1.compute.internal    Ready    worker   96d   v1.31.6
ip-10-0-52-203.ap-south-1.compute.internal   Ready    worker   96d   v1.31.6
ip-10-0-77-88.ap-south-1.compute.internal    Ready    worker   96d   v1.31.6
Starting pod/ip-10-0-41-17ap-south-1computeinternal-debug-7qx2m ...
To use host binaries, run `chroot /host`
active
active

Removing debug pod ...
```

> **Note**
> 
> Prefer `oc debug node` over SSH. It needs no keys, works through the API and leaves an audit trail. It does need a healthy kubelet, so it cannot help when the node itself is NotReady.

---

## 3. Node Health: Conditions and Heartbeats

The kubelet renews a small **Lease** object in the `kube-node-lease` namespace every 10 seconds and updates the node's conditions. The node lifecycle controller on the control plane watches those heartbeats.

| Condition | Healthy value | What a bad value means |
|---|---|---|
| Ready | True | False: kubelet is unhealthy. Unknown: no heartbeat at all |
| MemoryPressure | False | Node is low on memory, kubelet starts evicting pods |
| DiskPressure | False | Root or image file system is nearly full |
| PIDPressure | False | Too many processes on the node |

Here is what Kartik saw for the broken worker at 9:24 AM:

```bash
oc describe node ip-10-0-52-203.ap-south-1.compute.internal | grep -E -A6 '^(Taints|Conditions):'
```

```plaintext
Taints:             node.kubernetes.io/unreachable:NoExecute
                    node.kubernetes.io/unreachable:NoSchedule
Unschedulable:      false
Lease:
  HolderIdentity:  ip-10-0-52-203.ap-south-1.compute.internal
  AcquireTime:     <unset>
  RenewTime:       Mon, 23 Nov 2026 09:22:31 +0530
--
Conditions:
  Type             Status    Reason              Message
  ----             ------    ------              -------
  MemoryPressure   Unknown   NodeStatusUnknown   Kubelet stopped posting node status.
  DiskPressure     Unknown   NodeStatusUnknown   Kubelet stopped posting node status.
  PIDPressure      Unknown   NodeStatusUnknown   Kubelet stopped posting node status.
  Ready            Unknown   NodeStatusUnknown   Kubelet stopped posting node status.
```

The timestamp columns are trimmed here to fit. *Unknown* is worse than *False*: it means the control plane has no idea what is happening on the node. The `unreachable` taints were added automatically, so no new pods go there.

---

## 4. What Happens When a Worker Fails

![Node failure timeline in two rows. Top row: the node hangs because memory is exhausted; heartbeats stop and the node turns NotReady in a minute, in yellow; its pods turn unready and go out of the Service. Bottom row: the toleration ends and pods are evicted after 5 minutes, in yellow; replacements start on healthy nodes; and finally, in black, a health check replaces the machine.](../images/openshift-worker-nodes/1796033591069-492510955.png)

*Each step has a timer. Knowing them explains why Kartik's outage lasted 9 minutes.*

1. **About a minute:** with no heartbeat, the node lifecycle controller marks the node *NotReady* and adds the `unreachable` taints.
2. **Right after:** pods on that node are marked not ready, so the Service stops sending them traffic. With both replicas there, `order-gateway` had zero endpoints.
3. **Five minutes:** every pod gets a default toleration of 300 seconds for `not-ready` and `unreachable`. When it runs out, the pods are evicted.
4. **A few more minutes:** the ReplicaSet creates replacements, the scheduler places them on healthy workers and they pull images and pass readiness checks.
5. **Only if configured:** a MachineHealthCheck deletes the broken Machine so the MachineSet builds a fresh one. Without it, the dead node just sits there.

```bash
oc get pods -n trading -l app=order-gateway -o wide
```

*Taken at 9:28 AM. Columns after NODE are trimmed.*

```plaintext
NAME                             READY   STATUS        RESTARTS   AGE   IP            NODE
order-gateway-6f8d9c7b54-hz4lp   1/1     Terminating   0          3d    10.129.2.41   ip-10-0-52-203.ap-south-1.compute.internal
order-gateway-6f8d9c7b54-q8w2n   1/1     Terminating   0          3d    10.129.2.44   ip-10-0-52-203.ap-south-1.compute.internal
order-gateway-6f8d9c7b54-7kd9t   0/1     Running       0          41s   10.131.0.87   ip-10-0-41-17.ap-south-1.compute.internal
order-gateway-6f8d9c7b54-tm5vc   0/1     Running       0          41s   10.128.4.19   ip-10-0-77-88.ap-south-1.compute.internal
```

The old pods stay in *Terminating* because the kubelet on the dead node cannot confirm they stopped. A Deployment creates replacements anyway. A StatefulSet does not, which is why stateful apps can stay stuck until the node is fenced or removed.

---

## 5. Making Workers Self Healing

Kartik fixed three separate gaps. First, the app itself: three replicas, spread across nodes, with a PodDisruptionBudget so planned maintenance never takes too many at once.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-gateway
  namespace: trading
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-gateway
  template:
    metadata:
      labels:
        app: order-gateway
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: order-gateway
      containers:
        - name: gateway
          image: quay.io/example/order-gateway:4.2.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1Gi
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: order-gateway
  namespace: trading
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: order-gateway
```

*`topologySpreadConstraints` with `kubernetes.io/hostname` keeps replicas on different workers. The PDB keeps at least two running during a drain.*

Second, the machines: a MachineHealthCheck that replaces any worker that stays NotReady or Unknown for 5 minutes. `maxUnhealthy` stops it from replacing half the cluster during a wider network problem.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineHealthCheck
metadata:
  name: worker-health
  namespace: openshift-machine-api
spec:
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-machine-role: worker
      machine.openshift.io/cluster-api-machine-type: worker
  unhealthyConditions:
    - type: Ready
      status: "False"
      timeout: 300s
    - type: Ready
      status: Unknown
      timeout: 300s
  maxUnhealthy: 40%
  nodeStartupTimeout: 10m
```

Third, the node itself: the reconciliation job got a memory limit, and the worker pool got automatic sizing of the memory and CPU reserved for the kubelet and system services, so a greedy pod is killed before the node freezes.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: KubeletConfig
metadata:
  name: worker-auto-reserved
spec:
  autoSizingReserved: true
  machineConfigPoolSelector:
    matchLabels:
      pools.operator.machineconfiguration.openshift.io/worker: ""
```

*The Machine Config Operator rolls this out to the worker pool, draining and updating one node at a time.*

---

## 6. Planned Maintenance: Cordon and Drain

Not every node problem is a surprise. Before patching or replacing a worker yourself, move the pods off it gracefully.

```bash
oc adm cordon ip-10-0-41-17.ap-south-1.compute.internal
oc adm drain ip-10-0-41-17.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data --timeout=300s
```

*`cordon` stops new pods landing on the node. `drain` evicts the existing ones, respecting PodDisruptionBudgets. DaemonSet pods stay because they belong on every node.*

```plaintext
node/ip-10-0-41-17.ap-south-1.compute.internal cordoned
Warning: ignoring DaemonSet-managed Pods: openshift-dns/dns-default-x7m2k, openshift-ovn-kubernetes/ovnkube-node-9fp4t
evicting pod trading/order-gateway-6f8d9c7b54-7kd9t
pod/order-gateway-6f8d9c7b54-7kd9t evicted
node/ip-10-0-41-17.ap-south-1.compute.internal drained
```

When the work is done, `oc adm uncordon` lets pods return. The Machine Config Operator uses exactly this cordon and drain flow during cluster upgrades.

---

## 7. Kartik's Morning, Replayed Properly

Two months later another worker froze, this time because of a fault on the underlying AWS host. This time the morning looked very different.

- **9:40:10:** the worker stops sending heartbeats.
- **9:41:05:** the node turns NotReady. One of three `order-gateway` pods drops out of the Service; the other two, on other nodes, keep taking orders.
- **9:46:05:** the MachineHealthCheck timeout ends and it deletes the broken Machine.
- **9:53:** a fresh m6i.2xlarge joins the cluster, and the scheduler spreads a third replica onto it.

Not a single order failed, and nobody opened the AWS console.

> 💡 **What changed**
> 
> The workers were the same size and the same count. Kartik stopped trusting any single machine. Replicas were spread across nodes, broken nodes were replaced by the platform, and the kubelet had enough reserved memory to stay alive and report what was wrong.

---

## 8. Common Myths

**✅ Pros**

- Reality: two replicas on one node fail together, so spread them across workers.
- Reality: a NotReady node keeps its pods for 5 minutes by default before eviction.
- Reality: OpenShift replaces broken workers only when a MachineHealthCheck exists.
- Reality: worker changes go through MachineConfigs, not manual edits on the node.

**❌ Cons**

- Myth: two replicas always mean high availability.
- Myth: pods move off a failed node the moment it goes down.
- Myth: OpenShift automatically replaces every broken worker out of the box.
- Myth: you can SSH into a worker and tune it by hand like any Linux server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No spread rules for critical apps | All replicas land on one node and die together | Use topologySpreadConstraints or pod anti affinity |
| Pods without memory limits | One job can starve the kubelet and freeze the node | Set limits and a LimitRange per namespace |
| Powering off a worker without draining | Pods die abruptly and PDBs are ignored | Cordon and drain first |
| Editing files on a worker over SSH | The Machine Config Operator marks the node degraded | Use a MachineConfig or KubeletConfig |
| No MachineHealthCheck on cloud clusters | Dead nodes wait for a human | Add one with a sensible maxUnhealthy |

---

## 10. Interview Questions on This Topic

Worker node questions test whether you can reason about failures, not just list components.

| Question | What a strong answer includes |
|---|---|
| What runs on a worker node? | kubelet and CRI-O as services, plus DaemonSets like ovnkube-node, DNS and node-exporter |
| How does the cluster know a node is down? | Lease heartbeats every 10 seconds, NotReady after missed heartbeats, unreachable taints |
| Why do pods take minutes to move? | Default 300 second tolerations, then rescheduling and readiness checks |
| Drain vs cordon? | Cordon blocks new pods; drain also evicts existing ones and respects PDBs |
| How do you auto replace failed nodes? | MachineHealthCheck with unhealthyConditions, timeouts and maxUnhealthy |

#### A weak answer and a strong one

> Worker nodes run the pods. If a node fails, Kubernetes moves the pods to another node automatically.

> A worker runs the kubelet and CRI-O plus DaemonSets for networking and DNS. If its heartbeats stop, it turns NotReady within about a minute, its pods leave the Service, and they are evicted after the default 300 second toleration. We once lost both replicas of a trading service on one node for 9 minutes, so now we spread replicas with topology constraints and use a MachineHealthCheck to replace dead nodes.

The strong answer explains the timers, which is exactly what the weak answer gets wrong, and backs it with a real incident.

---

## 11. Try This Today

You can watch node failure handling for free on your laptop with kind, which runs a small Kubernetes cluster in Docker or Podman. Plan for about 40 minutes.

- **Create a cluster:** write a kind config with one control plane and two workers, then run `kind create cluster --config kind.yaml`.
- **Deploy and spread:** create a Deployment with 4 replicas, then check `kubectl get pods -o wide` to see which node each landed on.
- **Kill a worker:** run `docker stop kind-worker` and watch `kubectl get nodes -w` until it shows NotReady.
- **Time it:** note when the pods on that node are replaced. It should be around 5 minutes after NotReady.
- **Drain properly:** start the node again with `docker start kind-worker`, then practise `kubectl drain` and `kubectl uncordon` on it.

---

## 12. Key Takeaways

- Worker nodes run your pods using the kubelet and CRI-O, plus DaemonSet pods for networking, DNS and metrics.
- The kubelet renews a Lease every 10 seconds; without it the node turns NotReady and gets unreachable taints.
- Pods on a failed node are evicted only after a default 300 second toleration, so spread replicas across nodes.
- Cordon and drain before planned work, and use a MachineHealthCheck to replace broken machines automatically.
- Change workers through MachineConfigs and KubeletConfigs, never by hand.
- Next up is **API Server**, which looks closely at the front door that every kubelet, controller and oc command talks to.
