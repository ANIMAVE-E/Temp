# DaemonSet

*Kubernetes › DaemonSet & Jobs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-daemonset

Esha was an SRE at an insurance company in Gurugram. The claims platform ran on a self managed Kubernetes cluster with 3 control plane nodes and 15 workers. Logs were shipped to Elasticsearch by Fluent Bit, which someone had deployed as a normal Deployment with 4 replicas. Everyone assumed that meant logs were collected everywhere.

Then a customer complaint reached the compliance team. A claim worth 4.2 lakh rupees had been rejected by mistake, and the team needed the claim service logs from a Tuesday afternoon. Esha searched Elasticsearch and found nothing for that service. The Pod had run on a worker called `wk-11`, and no Fluent Bit Pod had ever run on `wk-11`. Fluent Bit reads log files from the node it runs on, so 4 replicas covered at most 4 nodes. Logs from 14 of the 18 nodes had never left the machines, and the old files had already been rotated away. Esha had two days to explain the gap and make sure it could never happen again.

![Map of this topic. A black header node reads DaemonSet and points to six parts. One Pod per node, no replicas field. Some nodes only, nodeSelector and affinity. Where it is used, logs, metrics and CNI. Safe updates, RollingUpdate and OnDelete. The manifest, hostPath and tolerations. Interview questions, what they really ask.](../images/kubernetes-daemonset/1796028915459-61705861.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a DaemonSet Is

> 💡 **In one line**
> 
> A DaemonSet is a Kubernetes workload that makes sure exactly one copy of a Pod runs on every node, or on every node that matches a selector, and it adds or removes that Pod automatically as nodes join or leave the cluster.

A Deployment asks *how many* copies you want and lets the scheduler place them anywhere. A DaemonSet asks *which nodes* need a copy. There is no `replicas` field at all. The number of Pods is simply the number of eligible nodes.

The name comes from Unix daemons, the background services like `sshd` or `rsyslogd` that run on every machine. A DaemonSet is the Kubernetes way of running a background agent on every machine.

|  | Deployment | StatefulSet | DaemonSet |
|---|---|---|---|
| How many Pods | replicas you set | replicas you set | One per eligible node |
| Pod names | Random suffix | Stable ordinals like db-0 | Random suffix |
| Placement | Scheduler picks nodes | Scheduler picks nodes | Pinned to each node |
| Typical use | Web apps, APIs | Databases, brokers | Node agents |
| Grows when | You scale it | You scale it | A node joins |

---

## 2. Where DaemonSets Are Used

You are already running DaemonSets even if you never wrote one. Run `kubectl get daemonsets -A` on almost any cluster and you will see several.

| Agent | Examples | Why it must be on every node |
|---|---|---|
| Log collector | Fluent Bit, Fluentd, Vector | Container logs are files on each node's disk |
| Metrics exporter | Prometheus node-exporter | CPU, disk and memory stats are local to the node |
| Networking | kube-proxy, Calico, Cilium, aws-node on EKS | Every node needs routing rules and Pod networking |
| Storage | CSI node plugins | Volumes are mounted by the node that runs the Pod |
| Security | Falco and other runtime agents | They watch system calls on each host |
| Hardware | NVIDIA device plugin | Each GPU node must advertise its GPUs |

The common thread: the work is tied to the node itself. A log collector on node A cannot read files on node B's disk. That is exactly why Esha's 4 replica Deployment failed.

---

## 3. How a DaemonSet Works Under the Hood

![How a DaemonSet covers nodes, in two rows. First row: a node joins and the kubelet registers it, then the DaemonSet controller sees an uncovered node, shown in yellow, then a Pod is created with node affinity that pins it there. Second row: the scheduler binds the Pod to that node, then the kubelet starts the agent, then every node is covered with one agent each, shown in black.](../images/kubernetes-daemonset/1796028917256-508929268.png)

*The controller creates the Pod, and the normal scheduler places it on the exact node.*

1. The DaemonSet controller in kube-controller-manager watches the list of nodes.
2. For each eligible node without a matching Pod, it creates one. The Pod gets a node affinity rule that matches only that node's name.
3. The default kube-scheduler binds the Pod, so resource requests, taints and priorities all apply as usual.
4. When a node is removed, its DaemonSet Pod is garbage collected with it. When a new node joins, a Pod appears within seconds.

DaemonSet Pods also get some tolerations added automatically, so agents keep running when a node is under stress. These include `node.kubernetes.io/not-ready` and `node.kubernetes.io/unreachable` with effect NoExecute, plus `disk-pressure`, `memory-pressure`, `pid-pressure` and `unschedulable` with effect NoSchedule. That last one means a cordoned node still runs its DaemonSet Pods.

> **Note**
> 
> Tolerations for your own taints are not added for you. The control plane taint, `node-role.kubernetes.io/control-plane:NoSchedule`, is a common example. If you want an agent on control plane nodes, add that toleration yourself.

---

## 4. Writing a DaemonSet Manifest

Here is the Fluent Bit DaemonSet Esha wrote. The output configuration lives in a ConfigMap, which is left out here to keep the focus on the DaemonSet itself.

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: fluent-bit
  namespace: logging
spec:
  selector:
    matchLabels:
      app: fluent-bit
  updateStrategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 1
  template:
    metadata:
      labels:
        app: fluent-bit
    spec:
      serviceAccountName: fluent-bit
      priorityClassName: system-node-critical
      tolerations:
        - key: node-role.kubernetes.io/control-plane
          operator: Exists
          effect: NoSchedule
      containers:
        - name: fluent-bit
          image: fluent/fluent-bit:4.0.3
          resources:
            requests:
              cpu: 50m
              memory: 64Mi
            limits:
              memory: 128Mi
          volumeMounts:
            - name: varlog
              mountPath: /var/log
              readOnly: true
      volumes:
        - name: varlog
          hostPath:
            path: /var/log
```

*A log collector that runs on all 18 nodes, control plane included.*

- **No replicas:** the node count decides the Pod count.
- **selector:** must match the template labels and cannot be changed after creation.
- **hostPath /var/log:** mounts the node's own log folder read only, which is where container logs live under `/var/log/pods` and `/var/log/containers`.
- **tolerations:** lets the agent run on the 3 control plane nodes too, so API server logs are shipped.
- **priorityClassName: system-node-critical:** makes it less likely the agent is evicted or left unscheduled when a node is full.
- **Small requests:** 50m CPU and 64Mi memory, because this is multiplied by every node.

#### Apply and check

```bash
kubectl apply -f fluent-bit-ds.yaml
kubectl -n logging get daemonset fluent-bit
```

On Esha's 18 node kubeadm cluster the output looked like this; your counts will match your node count.

```plaintext
daemonset.apps/fluent-bit created
NAME         DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR   AGE
fluent-bit   18        18        18      18           18          <none>          94s
```

**DESIRED** is how many nodes are eligible, **CURRENT** how many Pods exist and **READY** how many pass their readiness checks. If DESIRED is lower than your node count, a taint or selector is keeping the agent off some nodes. Confirm the spread with `-o wide`.

```bash
kubectl -n logging get pods -l app=fluent-bit -o wide | head -5
```

```plaintext
NAME               READY   STATUS    RESTARTS   AGE   IP             NODE    NOMINATED NODE   READINESS GATES
fluent-bit-2kq8x   1/1     Running   0          94s   10.244.11.7    wk-11   <none>           <none>
fluent-bit-4hzpn   1/1     Running   0          94s   10.244.0.12    cp-1    <none>           <none>
fluent-bit-7mlwd   1/1     Running   0          93s   10.244.4.19    wk-04   <none>           <none>
fluent-bit-9tcvb   1/1     Running   0          94s   10.244.7.3     wk-07   <none>           <none>
```

---

## 5. Running on Only Some Nodes

Not every agent belongs everywhere. A GPU device plugin only makes sense on GPU nodes, and a Linux agent should never land on a Windows node. Use a `nodeSelector` or node affinity in the Pod template, and the DaemonSet only targets nodes that match.

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: nvidia-device-plugin
  namespace: kube-system
spec:
  selector:
    matchLabels:
      app: nvidia-device-plugin
  template:
    metadata:
      labels:
        app: nvidia-device-plugin
    spec:
      nodeSelector:
        accelerator: nvidia
      tolerations:
        - key: nvidia.com/gpu
          operator: Exists
          effect: NoSchedule
      containers:
        - name: device-plugin
          image: nvcr.io/nvidia/k8s-device-plugin:v0.17.0
```

*Runs only on nodes labelled accelerator=nvidia, and tolerates the GPU taint those nodes usually carry.*

Label a node and the Pod appears. Remove the label and the DaemonSet removes the Pod.

```bash
kubectl label node gpu-01 accelerator=nvidia
kubectl -n kube-system get daemonset nvidia-device-plugin
```

```plaintext
node/gpu-01 labeled
NAME                   DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR          AGE
nvidia-device-plugin   1         1         1       1            1           accelerator=nvidia     3m
```

---

## 6. Updating a DaemonSet Safely

Changing the image or config of a node agent touches every node, so updates are paced. The `updateStrategy` field has two types.

- **RollingUpdate:** the default. The controller deletes the old Pod on a node, waits for the new one to be Ready, then moves on. `maxUnavailable` defaults to 1. You can also set `maxSurge` so the new Pod starts before the old one stops, which helps agents that must never have a gap. It is usually paired with `maxUnavailable: 0`, and the two cannot both be 0.
- **OnDelete:** nothing changes until you delete an old Pod yourself. Useful for risky agents like a CNI plugin, where you want to update one node, test it and continue by hand.

![Rolling update of a DaemonSet in two rows. First row: the template is changed with a new image or config, then on node 1 the old Pod is deleted, then on node 1 the new Pod becomes Ready, shown in yellow. Second row: the next node goes through the same two steps, then maxUnavailable 1 keeps it to one node at a time, shown in yellow, then all nodes are updated and the rollout is complete, shown in black.](../images/kubernetes-daemonset/1796028918794-785380872.png)

*A RollingUpdate replaces the agent node by node, never everywhere at once.*

```bash
kubectl -n logging set image daemonset/fluent-bit fluent-bit=fluent/fluent-bit:4.1.0
kubectl -n logging rollout status daemonset/fluent-bit
```

```plaintext
daemonset.apps/fluent-bit image updated
Waiting for daemon set "fluent-bit" rollout to finish: 1 out of 18 new pods have been updated...
Waiting for daemon set "fluent-bit" rollout to finish: 9 out of 18 new pods have been updated...
Waiting for daemon set "fluent-bit" rollout to finish: 17 of 18 updated pods are available...
daemon set "fluent-bit" successfully rolled out
```

If the new version misbehaves, `kubectl -n logging rollout undo daemonset/fluent-bit` rolls back to the previous template, just like a Deployment.

---

## 7. Esha's Log Gap, Fixed Properly

1. **Prove the gap:** `kubectl get pods -A -o wide` showed the 4 Fluent Bit Pods on only 4 nodes.
2. **Replace the Deployment:** the DaemonSet above was applied, and the old Deployment was deleted once every node had an agent.
3. **Cover the control plane:** the toleration brought DESIRED from 15 to 18.
4. **Budget the cost:** 50m CPU and 64Mi per node means 900m CPU and about 1.1 GiB of memory reserved across 18 nodes, which the team approved.
5. **Check new nodes:** when the autoscaler added a node in the next sale week, a Fluent Bit Pod was running on it in under 20 seconds.
6. **Alert on drift:** an alert now fires if READY is lower than DESIRED for more than 10 minutes.

> 💡 **What changed**
> 
> The tool stayed the same, Fluent Bit. What changed was the workload type. A Deployment answers how many copies, but a node agent needs a copy on every node, and only a DaemonSet makes that a guarantee instead of luck. Two months later, an audit request for logs from any node and any hour was answered in minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: a DaemonSet has no replicas field; the count follows the eligible nodes.
- Reality: DaemonSet Pods are placed by the default scheduler, using node affinity the controller adds.
- Reality: a cordoned node keeps its DaemonSet Pods, because they tolerate the unschedulable taint.
- Reality: requests are multiplied by every node, so small agents still add up on big clusters.

**❌ Cons**

- Myth: you can scale a DaemonSet with kubectl scale.
- Myth: DaemonSets bypass the scheduler completely.
- Myth: cordoning a node removes every Pod on it.
- Myth: a 64Mi agent is too small to matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a node agent as a Deployment | Most nodes never get an agent | Use a DaemonSet for anything tied to the node |
| Forgetting tolerations for tainted nodes | Control plane or GPU nodes have no agent | Compare DESIRED with your node count and add tolerations |
| Setting big resource requests | Every node loses that capacity | Measure real usage and keep requests small |
| Running kubectl drain without the flag | Drain stops with an error about DaemonSet managed Pods | Use --ignore-daemonsets, which leaves the agents in place |
| Mounting hostPath read write by default | A bug in the agent can damage node files | Mount read only unless the agent must write |

---

## 10. Interview Questions on This Topic

DaemonSets come up in most Kubernetes interviews, often as a comparison with Deployments.

| Question | What a strong answer includes |
|---|---|
| What is a DaemonSet? | One Pod per eligible node, added and removed as nodes come and go |
| Give real examples | Fluent Bit, node-exporter, kube-proxy, CNI and CSI node plugins |
| How do you run it on some nodes only? | nodeSelector or node affinity, plus tolerations for tainted nodes |
| How are DaemonSets updated? | RollingUpdate with maxUnavailable or maxSurge, or OnDelete for manual control |
| Why might DESIRED be less than the node count? | Taints without tolerations, or a selector that excludes nodes |

#### A weak answer and a strong one

> A DaemonSet runs a Pod on all nodes. It is used for logging.

> A DaemonSet keeps exactly one Pod on every eligible node and follows the cluster as nodes join or leave. It is the right fit for node bound agents like Fluent Bit, node-exporter and CNI plugins. I limit it with nodeSelector or affinity, add tolerations for tainted nodes like the control plane, keep requests small because they multiply by node count, and roll changes with RollingUpdate. We once found a log collector running as a 4 replica Deployment on 18 nodes and fixed the gap by moving it to a DaemonSet.

The strong answer explains why the workload type matters, covers placement and updates, and backs it with a real case.

---

## 11. Try This Today

Use kind to see DaemonSets follow nodes, for free, in about 20 minutes.

- **Create a multi node cluster:** write a kind config with one control plane and two workers, then run `kind create cluster --name lab --config kind.yaml`.
- **Look first:** run `kubectl get daemonsets -A` and note kube-proxy and kindnet.
- **Deploy an agent:** apply a DaemonSet using `busybox:1.36` that runs `sleep 3600`, and check DESIRED. It should be 2, because the control plane is tainted.
- **Add the toleration:** add the control plane toleration, apply again and watch DESIRED become 3.
- **Clean up:** run `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- A DaemonSet runs one Pod on every eligible node, and the node count decides the Pod count.
- Use it for node bound agents: log collectors, metrics exporters, networking, storage and security tools.
- Pods are placed by the normal scheduler through node affinity, and some stress tolerations are added automatically.
- Limit placement with nodeSelector or affinity, and add tolerations for your own taints, including the control plane.
- Update with RollingUpdate for paced rollouts or OnDelete for manual control, and keep requests small.
- Next up is **Job**, which runs Pods that do a piece of work and finish, instead of running forever.
