# DaemonSets

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-daemonsets

Charvi worked on the platform team of a payments company in Hyderabad. Their OpenShift cluster had 3 control plane nodes and 6 workers, and a teammate had set up Fluent Bit to ship container logs to Loki. It ran as a Deployment with 6 replicas, one for each worker, or so everyone believed.

Then a merchant raised a dispute over a failed settlement of ₹4.2 lakh. Charvi searched Loki for the request ID and found nothing. After an hour of digging the reason was embarrassing: the scheduler had placed two Fluent Bit pods on `worker-3` and none on `worker-5`, the exact node where the settlement pod had run. Three days of logs from that node were simply never collected. The tool Charvi needed was not more replicas. It was a **DaemonSet**.

![Map of this topic. A black header node named DaemonSets points to a dashed box with six parts in two columns. What a DaemonSet is, one pod per node, in yellow. Choosing the nodes, selectors and taints, in yellow. Built in DaemonSets, DNS, metrics and networking that OpenShift runs. Charvi's missing logs, fixed the right way. A real agent, Fluent Bit on every node. And interview questions, what they really ask, in grey.](../images/openshift-daemonsets/1796026731288-541379748.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a DaemonSet Actually Is

> 💡 **In one line**
> 
> A DaemonSet is a Kubernetes workload, used unchanged in OpenShift, that makes sure exactly one copy of a pod runs on every node, or on every node that matches a selector, and adds or removes that pod automatically as nodes join or leave the cluster.

You never set `replicas` on a DaemonSet. The number of pods equals the number of eligible nodes. Add a seventh worker and a seventh pod appears within seconds. Drain and delete a node and its pod goes with it.

That makes DaemonSets the natural home for **node level agents**: log collectors, metrics exporters, network plugins, storage drivers and security scanners. Anything that has to look at the node itself, its files, its kernel or its network, belongs in a DaemonSet.

The opposite is also true. Your API, your frontend and your background workers should never be DaemonSets, even when you happen to want one copy per node today. Their replica count should follow traffic, not the number of machines, and a Deployment with a HorizontalPodAutoscaler does that job.

---

## 2. DaemonSets OpenShift Already Runs

Before writing your own, look at how much of OpenShift itself is built from DaemonSets. The output below is from an OpenShift 4.19 cluster with 9 nodes; your ages will differ.

```bash
oc get daemonset -n openshift-dns
```

```plaintext
NAME            DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR            AGE
dns-default     9         9         9       9            9           kubernetes.io/os=linux   212d
node-resolver   9         9         9       9            9           kubernetes.io/os=linux   212d
```

| Namespace | DaemonSet | What it does on each node |
|---|---|---|
| openshift-dns | dns-default | CoreDNS that answers cluster DNS queries |
| openshift-monitoring | node-exporter | Exposes CPU, memory, disk and network metrics to Prometheus |
| openshift-ovn-kubernetes | ovnkube-node | Programs the pod network for OVN-Kubernetes |
| openshift-machine-config-operator | machine-config-daemon | Applies MachineConfig changes to RHCOS |
| openshift-cluster-node-tuning-operator | tuned | Applies kernel tuning profiles |

The columns matter. **DESIRED** is the number of eligible nodes, **CURRENT** is how many pods exist, **READY** and **AVAILABLE** show healthy ones, and **UP-TO-DATE** shows how many run the latest template. If DESIRED is lower than your node count, a selector or taint is excluding nodes.

---

## 3. How the Controller Places Pods

![A black DaemonSet controller node that watches every node points to a yellow node list of eligible nodes only. From that list come three white pods: a pod on worker-1 with node affinity to worker-1, a pod on worker-2 with node affinity to worker-2, and a pod on master-0 that needs a toleration. All three go to a yellow default scheduler node that binds each pod to its node. A grey node, new node joins as worker-7 becomes Ready, points back to the DaemonSet controller.](../images/openshift-daemonsets/1796026732004-836942843.png)

*The controller creates one pod per eligible node and the scheduler binds each one to its node.*

The DaemonSet controller watches nodes. For each eligible node it creates a pod with a node affinity rule that matches only that node's name, and the normal scheduler binds it. The controller also adds tolerations automatically, such as `node.kubernetes.io/not-ready`, `node.kubernetes.io/unreachable`, `node.kubernetes.io/disk-pressure` and `node.kubernetes.io/unschedulable`. That is why a DaemonSet pod keeps running on a cordoned node and why `oc adm drain` needs the `--ignore-daemonsets` flag.

---

## 4. A Real Agent: Fluent Bit on Every Node

Fluent Bit has to read `/var/log/containers` on the host, so it needs a hostPath volume. OpenShift's default `restricted-v2` SCC forbids that, and RHCOS runs SELinux in enforcing mode, so log collectors usually run privileged. Charvi gave that power to one dedicated service account in its own project and nothing else.

```bash
oc new-project node-agents
oc annotate namespace node-agents openshift.io/node-selector="" --overwrite
oc create serviceaccount fluent-bit
oc adm policy add-scc-to-user privileged -z fluent-bit
```

*The empty node selector annotation stops a cluster wide default selector from hiding nodes from this DaemonSet.*

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: fluent-bit-config
  namespace: node-agents
data:
  fluent-bit.conf: |
    [SERVICE]
        Flush        5
        Log_Level    info

    [INPUT]
        Name              tail
        Path              /var/log/containers/*.log
        multiline.parser  cri
        Tag               kube.*
        Mem_Buf_Limit     50MB

    [OUTPUT]
        Name    loki
        Match   *
        Host    loki.logging.svc
        Port    3100
        Labels  job=fluent-bit, node=${NODE_NAME}
---
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: fluent-bit
  namespace: node-agents
  labels:
    app: fluent-bit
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
        - operator: Exists
      containers:
        - name: fluent-bit
          image: cr.fluentbit.io/fluent/fluent-bit:3.2.2
          securityContext:
            privileged: true
          env:
            - name: NODE_NAME
              valueFrom:
                fieldRef:
                  fieldPath: spec.nodeName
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
            - name: config
              mountPath: /fluent-bit/etc/
      volumes:
        - name: varlog
          hostPath:
            path: /var/log
        - name: config
          configMap:
            name: fluent-bit-config
```

*fluent-bit.yaml: a ConfigMap with the Fluent Bit pipeline and the DaemonSet that runs it on every node.*

- **No replicas field:** the node count decides the pod count.
- **tolerations with operator: Exists:** tolerates every taint, so the agent also runs on control plane and infra nodes. Use specific keys if you want fewer nodes.
- **priorityClassName: system-node-critical:** makes the kubelet evict ordinary pods before this one when a node runs short of memory.
- **NODE_NAME from spec.nodeName:** the Downward API gives each pod its node name, which Fluent Bit adds as a Loki label.
- **hostPath /var/log, readOnly:** the agent can read logs but never change them.

Without the SCC step, nothing appears to happen. The DaemonSet shows DESIRED 9 and CURRENT 0, and the reason sits in its events (trimmed here):

```plaintext
Warning  FailedCreate  daemonset-controller  Error creating: pods "fluent-bit-" is forbidden: unable to validate against any security context constraint: [... spec.volumes[0]: Invalid value: "hostPath": hostPath volumes are not allowed to be used ...]
```

---

## 5. Checking and Updating It

```bash
oc apply -f fluent-bit.yaml
oc get daemonset fluent-bit
oc get pods -l app=fluent-bit -o wide
```

*The -o wide flag adds the NODE column, which is the whole point of a DaemonSet.*

```plaintext
configmap/fluent-bit-config created
daemonset.apps/fluent-bit created

NAME         DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR   AGE
fluent-bit   9         9         9       9            9           <none>          48s

NAME               READY   STATUS    RESTARTS   AGE   IP            NODE       NOMINATED NODE   READINESS GATES
fluent-bit-4kq8d   1/1     Running   0          48s   10.128.2.31   worker-1   <none>           <none>
fluent-bit-7wzrm   1/1     Running   0          48s   10.131.0.17   worker-5   <none>           <none>
fluent-bit-bx2nt   1/1     Running   0          48s   10.129.0.44   master-0   <none>           <none>
...
```

Updates follow `updateStrategy`. With `RollingUpdate` and `maxUnavailable: 1`, one node at a time loses its old pod and gets the new one. `OnDelete` only replaces a pod when you delete it yourself, which is useful for agents you want to roll node by node during a maintenance window.

You can also set `maxSurge: 1` with `maxUnavailable: 0`. The new pod then starts on a node before the old one stops, so there is no gap in coverage. Only do this when two copies can safely run side by side for a few seconds, which is true for most log and metrics agents but not for agents that bind a fixed host port.

```bash
oc set image daemonset/fluent-bit fluent-bit=cr.fluentbit.io/fluent/fluent-bit:3.2.4
oc rollout status daemonset/fluent-bit
```

```plaintext
daemonset.apps/fluent-bit image updated
Waiting for daemon set "fluent-bit" rollout to finish: 3 out of 9 new pods have been updated...
Waiting for daemon set "fluent-bit" rollout to finish: 8 of 9 updated pods are available...
daemon set "fluent-bit" successfully rolled out
```

---

## 6. Choosing Which Nodes Get a Pod

Not every agent belongs everywhere. A GPU metrics exporter only makes sense on GPU nodes. Four checks decide whether a node gets a pod.

![Decision path in three rows. Top row: a yellow check, does the nodeSelector match the labels on the node, then a yellow check, are the taints tolerated, such as master, infra or custom taints. Second row: a white check, is there a project node selector set through a namespace annotation, then a white check, does the SCC allow the pod, for example hostPath or privileged. Below them a black outcome: the pod runs on the node, exactly one copy.](../images/openshift-daemonsets/1796026732759-775985312.png)

*A node gets a DaemonSet pod only if it passes every one of these checks.*

```yaml
spec:
  template:
    spec:
      nodeSelector:
        nvidia.com/gpu.present: "true"
```

*Limit the DaemonSet to nodes carrying this label. The NVIDIA GPU Operator's feature discovery sets it on GPU nodes.*

> **Note**
> 
> The OpenShift specific trap is the project node selector. If a cluster admin set a default node selector such as node-role.kubernetes.io/worker in the scheduler config, every pod in a normal project inherits it, and your DaemonSet silently skips control plane and infra nodes. The empty openshift.io/node-selector annotation on the namespace switches that off for one project.

---

## 7. Charvi's Logs, Collected Properly

1. **Remove the Deployment:** `oc delete deployment fluent-bit -n logging`.
2. **Prepare the project:** create `node-agents`, clear the node selector, create the service account and grant the SCC.
3. **Apply the DaemonSet** and confirm DESIRED equals CURRENT equals 9.
4. **Check coverage:** query Loki for `count by (node) (rate({job="fluent-bit"}[5m]))` and see 9 nodes.
5. **Add an alert** on `kube_daemonset_status_number_unavailable` so a missing agent pages someone.
6. **Test growth:** when the seventh worker joined the next month, its pod started on its own.

The next settlement dispute took Charvi four minutes to trace, because every node, including `worker-5`, was sending logs.

> 💡 **What changed**
> 
> Charvi did not tune replicas or add anti affinity rules to spread a Deployment. The question was never how many pods. It was which nodes, and a DaemonSet answers that by following the node list itself. In production, the Red Hat OpenShift Logging operator runs its own collector the same way, as a DaemonSet you configure through a ClusterLogForwarder.

---

## 8. Common Myths

**✅ Pros**

- Reality: a DaemonSet runs one pod per eligible node, and selectors or taints can exclude nodes.
- Reality: control plane nodes are skipped unless the pod tolerates their taint.
- Reality: DaemonSet pods use the normal scheduler and can be stuck Pending for lack of resources.
- Reality: a Deployment with N replicas never guarantees one pod per node.

**❌ Cons**

- Myth: a DaemonSet always runs on every single node.
- Myth: DaemonSet pods land on control plane nodes automatically.
- Myth: DaemonSet pods bypass the scheduler, so they always fit.
- Myth: a Deployment with replicas equal to node count does the same job.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a Deployment for a node agent | Some nodes get two pods, some get none | Use a DaemonSet |
| Forgetting the SCC for hostPath | DESIRED 9, CURRENT 0, FailedCreate events | Grant a suitable SCC to one dedicated service account |
| Ignoring the project node selector | Control plane and infra nodes are skipped | Set openshift.io/node-selector to an empty string on the namespace |
| No resource requests or limits | A leaking agent starves apps on every node at once | Set small requests and a memory limit |
| Granting privileged to the default service account | Every pod in the project becomes privileged | Use a separate service account only for the agent |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When do you use a DaemonSet? | Node level agents: logs, metrics, CNI, CSI, security |
| How do you run it on only some nodes? | nodeSelector or node affinity, plus taints and tolerations |
| Why does oc adm drain need --ignore-daemonsets? | The controller would recreate those pods on the node anyway |
| DESIRED is 6 but you have 9 nodes. Why? | Untolerated taints, a selector, or a project node selector |
| RollingUpdate vs OnDelete? | Automatic node by node rollout versus manual replacement |

#### A weak answer and a strong one

> A DaemonSet runs a pod on all nodes, for things like logging.

> A DaemonSet keeps one pod on each eligible node and follows nodes as they join or leave. Eligibility comes from nodeSelector, tolerations and, on OpenShift, the project node selector. Agents that read the host need an SCC like privileged on a dedicated service account. I replaced a Fluent Bit Deployment that missed whole nodes with a DaemonSet and alerted on unavailable pods.

The strong answer explains placement, names the OpenShift specific traps and ends with a real fix.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift does not give you cluster admin rights, so OpenShift Local on a laptop with 16 GB of RAM or more is the better place for this exercise.

- **Look first:** run `oc get daemonset -A` and count how many DaemonSets OpenShift itself runs.
- **Create:** apply a small DaemonSet using `registry.access.redhat.com/ubi9/ubi-minimal` with the command `sleep infinity`.
- **Compare:** check DESIRED against `oc get nodes`. OpenShift Local has one node, so expect 1.
- **Exclude:** add a nodeSelector that matches no node and watch DESIRED drop to 0.
- **Clean up:** `oc delete daemonset` with the name you used.

---

## 12. Key Takeaways

- A DaemonSet runs exactly one pod on every eligible node and follows nodes as they come and go.
- nodeSelector, tolerations and the OpenShift project node selector decide which nodes are eligible.
- Node agents that read host files need an SCC granted to a dedicated service account.
- OpenShift itself runs DNS, monitoring, networking and node config as DaemonSets.
- RollingUpdate replaces pods node by node; OnDelete waits for you.
- Next up is **Jobs**, which runs pods that do one piece of work, finish and stop, instead of running forever.
