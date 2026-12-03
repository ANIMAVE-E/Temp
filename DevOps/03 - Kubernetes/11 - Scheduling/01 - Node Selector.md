# Node Selector

*Kubernetes › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-node-selector

Advik worked on the platform team of an insurance tech company in Gurugram. Their EKS cluster in Mumbai ran on eight m6i.xlarge nodes, and the monthly AWS bill had crossed ₹6.5 lakh. The finance head asked for savings, so Advik added a new node group of four Graviton m7g.xlarge nodes. Graviton instances often cost 15 to 20% less for a similar size, and most of the team's Go and Node.js images were already built for both CPU types.

At 11:20 AM on a Monday, the cluster autoscaler scaled down two old nodes and the scheduler moved pods onto the new Graviton nodes. Nine pods of `claims-pdf`, a service built on an old x86 only PDF library, went straight into `CrashLoopBackOff`. The logs had a single line: `exec format error`. For 40 minutes, about 3,000 claim settlement letters were stuck, and the customer care team in Noida was taking calls they could not answer.

The image was fine. The node was fine. The pod had simply been placed on a CPU it could not run on. The fix was four lines of YAML called a node selector, and this lesson covers it fully.

![Map of this topic. A black header node, Node Selector, points to a dashed box with six parts. What it is, a label filter for nodes. Writing it, with YAML and kubectl label. Node labels, built in and custom. Where it falls short, no OR and it does not repel other pods. How matching works, every label must match. And interview questions, what they really ask.](../images/kubernetes-node-selector/1796029049336-106736605.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Node Selector Is

> 💡 **In one line**
> 
> A node selector is a map of key and value pairs in a pod spec that tells the scheduler to place the pod only on nodes whose labels contain every one of those pairs.

This is the first lesson of the Scheduling module. Until now, the scheduler picked any node with enough free requests, as you saw in **CPU Requests** and **Memory Requests**. A node selector adds a hard rule before that: *only consider nodes with these labels*.

It lives in `spec.nodeSelector` of a pod, or in `spec.template.spec.nodeSelector` of a Deployment, StatefulSet, DaemonSet or Job. It is the simplest scheduling constraint Kubernetes has, and it has been stable since the earliest versions.

> Labels describe the node. The node selector says which descriptions the pod insists on.

---

## 2. Node Labels: Built In and Custom

A node selector is only as good as the labels on your nodes. Every node gets a set of well known labels from the kubelet and the cloud provider. Show them as columns with `-L`:

```bash
kubectl get nodes -L kubernetes.io/arch,node.kubernetes.io/instance-type,topology.kubernetes.io/zone
```

On Advik's EKS cluster the output looked like this; your node names and versions will differ:

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION               ARCH    INSTANCE-TYPE   ZONE
ip-10-30-1-22.ap-south-1.compute.internal    Ready    <none>   41d   v1.34.2-eks-3025e55   amd64   m6i.xlarge      ap-south-1a
ip-10-30-2-57.ap-south-1.compute.internal    Ready    <none>   41d   v1.34.2-eks-3025e55   amd64   m6i.xlarge      ap-south-1b
ip-10-30-1-140.ap-south-1.compute.internal   Ready    <none>   2d    v1.34.2-eks-3025e55   arm64   m7g.xlarge      ap-south-1a
ip-10-30-3-91.ap-south-1.compute.internal    Ready    <none>   2d    v1.34.2-eks-3025e55   arm64   m7g.xlarge      ap-south-1c
```

| Label | Example value | Set by |
|---|---|---|
| kubernetes.io/arch | amd64, arm64 | Kubelet |
| kubernetes.io/os | linux, windows | Kubelet |
| kubernetes.io/hostname | ip-10-30-1-22... | Kubelet |
| node.kubernetes.io/instance-type | m6i.xlarge | Cloud provider integration |
| topology.kubernetes.io/zone | ap-south-1a | Cloud provider integration |
| eks.amazonaws.com/capacityType | ON_DEMAND, SPOT | EKS managed node groups |
| workload=batch | Anything you choose | You, on the node group or with kubectl |

To add a custom label by hand, or remove one, use `kubectl label`. The trailing minus removes a label, and `--overwrite` is needed to change an existing value:

```bash
kubectl label nodes ip-10-30-3-91.ap-south-1.compute.internal workload=batch
kubectl label nodes ip-10-30-3-91.ap-south-1.compute.internal workload=reports --overwrite
kubectl label nodes ip-10-30-3-91.ap-south-1.compute.internal workload-
kubectl get nodes -l workload=batch
```

> **Note**
> 
> A label added with kubectl lives only on that node object. When the autoscaler replaces the node, the label is gone. In real clusters, set labels on the node group, Karpenter NodePool or machine template so every new node gets them.

---

## 3. How Matching Works

The rule is strict and simple: the node must have **every** key in the selector with **exactly** that value. Extra labels on the node do not matter. Missing or different ones rule the node out.

![Scheduling with a node selector, top to bottom. A new pod has nodeSelector arch amd64. The scheduler filter, in yellow, asks whether node labels match. Graviton nodes, which are arm64, are filtered out, shown in grey. The m6i nodes, which are amd64, stay in the race. They then go through resource fit and scoring, where requests are checked as usual. Finally the pod is bound to a matching node, shown in black.](../images/kubernetes-node-selector/1796029050229-447088641.png)

*The selector removes nodes first; requests and scoring happen only among the nodes left.*

If no node matches, the pod is not placed anywhere. It stays Pending, and the event tells you why:

```bash
kubectl -n claims describe pod claims-pdf-7d8f6c9b54-q2lnv | tail -4
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  18s   default-scheduler  0/4 nodes are available: 4 node(s) didn't match Pod's node affinity/selector. preemption: 0/4 nodes are available: 4 Preemption is not helpful for scheduling.
```

The message says *affinity/selector* because both features are checked by the same scheduler plugin. When you see it, compare the pod's selector with `kubectl get nodes --show-labels`. Nine times out of ten it is a typo or a label that only existed on a node that has since been replaced.

---

## 4. Writing a Node Selector

Here is the `claims-pdf` Deployment after Advik's fix. Two labels must both match: the node must be x86, and it must be an on demand node, because PDF letters are not something the team wanted interrupted by a Spot reclaim.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-pdf
  namespace: claims
spec:
  replicas: 9
  selector:
    matchLabels:
      app: claims-pdf
  template:
    metadata:
      labels:
        app: claims-pdf
    spec:
      nodeSelector:
        kubernetes.io/arch: amd64
        eks.amazonaws.com/capacityType: ON_DEMAND
      containers:
        - name: renderer
          image: registry.example.in/claims/claims-pdf:3.8.2
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 768Mi
```

*The selector sits in the pod template, next to containers. Changing it triggers a normal rolling update.*

The second use was the opposite: a nightly report Job that was happy to run on cheap nodes. Advik's team labelled one node group `workload=batch` and pointed the Job at it:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: nightly-claims-report
  namespace: claims
spec:
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      nodeSelector:
        workload: batch
      containers:
        - name: report
          image: registry.example.in/claims/report:1.4.0
          args: ["--date", "yesterday"]
          resources:
            requests:
              cpu: "1"
              memory: 2Gi
            limits:
              memory: 2Gi
```

*Custom labels work exactly like built in ones. Quote values like true or 1 in YAML, because label values must be strings.*

Check where pods actually landed with the wide output, which adds the node column:

```bash
kubectl -n claims get pods -l app=claims-pdf -o wide
```

```plaintext
NAME                          READY   STATUS    RESTARTS   AGE   IP             NODE                                        NOMINATED NODE   READINESS GATES
claims-pdf-7d8f6c9b54-4xk2m   1/1     Running   0          3m    10.30.1.183    ip-10-30-1-22.ap-south-1.compute.internal   <none>           <none>
claims-pdf-7d8f6c9b54-9vbtl   1/1     Running   0          3m    10.30.2.41     ip-10-30-2-57.ap-south-1.compute.internal   <none>           <none>
```

---

## 5. Where Node Selector Falls Short

A node selector is great for simple rules, but it has three limits you should know before an interviewer asks.

- **Only AND, never OR:** you cannot say "zone a or zone b". For that you need node affinity, the next lesson.
- **Only hard rules:** there is no "prefer this node if possible". If nothing matches, the pod waits.
- **It attracts but does not repel:** it keeps your pod on certain nodes, but it does not keep other pods off them.

The third point surprises people. If you label GPU nodes and add a selector to your ML pods, a random web pod with no selector can still land on those expensive GPU nodes. To make nodes truly dedicated, pair the selector with a taint on the node and a toleration on the chosen pods.

![Flow in three rows. First row: a nodeSelector lets the pod pick labelled nodes, shown in yellow, but other pods can still land there. Second row: add a taint so the node repels the rest, then add a toleration only on the chosen pods. Last row, in black: dedicated nodes, where the right pods run and only there.](../images/kubernetes-node-selector/1796029051024-385801916.png)

*Selector pulls pods in. Taints push everyone else out. Dedicated nodes usually need both.*

> 💡 **Labels are not security**
> 
> A node selector is a placement hint the scheduler follows. It is not an access control. Anyone who can create pods can also write a selector, so use taints, admission policies and RBAC when isolation really matters.

Once a pod is running, changing node labels does not move it. The selector is checked only at scheduling time. Remove the label from a node and the pods already there keep running until they are recreated.

---

## 6. Node Selector Compared With Other Placement Tools

| Tool | What it does | When to use it |
|---|---|---|
| nodeName | Skips the scheduler and binds to one named node | Almost never; debugging only |
| nodeSelector | Hard AND match on node labels | Simple rules like arch, OS, node group |
| Node affinity | Hard or preferred rules with In, NotIn, Exists and OR | Zones, multiple instance types, soft preferences |
| Taints and tolerations | Node repels pods unless they tolerate it | Dedicated or special hardware nodes |
| Pod anti affinity and spread constraints | Places pods relative to other pods | Spreading replicas across nodes and zones |

Many production manifests use a node selector together with these. Node selector and node affinity can both be set on one pod; then a node must satisfy both.

---

## 7. Advik's Fix, Step by Step

1. **Diagnosed:** `kubectl logs` showed `exec format error`, and `kubectl get pods -o wide` showed every crashing pod on an arm64 node.
2. **Confirmed the image:** `docker manifest inspect` on the image listed only `linux/amd64`.
3. **Pinned the service:** added `kubernetes.io/arch: amd64` to the `claims-pdf` pod template and applied it.
4. **Watched the rollout:** `kubectl rollout status deployment/claims-pdf -n claims` finished in under two minutes, all nine pods on m6i nodes.
5. **Labelled node groups properly:** moved custom labels like `workload=batch` into the EKS node group config instead of kubectl.
6. **Planned the real fix:** scheduled a multi architecture build of the PDF image so it can move to Graviton later.

The stuck letters went out within the hour. A month later 70% of the cluster ran on Graviton, the bill dropped by about ₹80,000 a month, and only `claims-pdf` still carried its amd64 selector.

---

## 8. Common Myths

**✅ Pros**

- Reality: a node selector keeps your pod on matching nodes, but other pods can still use those nodes.
- Reality: every key and value in the selector must match; there is no OR.
- Reality: labels are checked only at scheduling, so running pods stay put when labels change.
- Reality: built in labels like kubernetes.io/arch already exist on every node, no setup needed.

**❌ Cons**

- Myth: a node selector reserves the matching nodes for your pods only.
- Myth: a pod with two selector labels can land on a node with either one.
- Myth: removing a node label instantly moves pods off that node.
- Myth: you must label every node by hand before using any selector.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Labelling nodes only with kubectl | Autoscaled replacement nodes lack the label and pods go Pending | Set labels in the node group or NodePool config |
| Typo in a key or value | No node matches and the pod waits forever | Compare with kubectl get nodes --show-labels |
| Unquoted true or numbers as values | YAML sends a boolean or number and the API rejects it | Quote label values like "true" |
| Expecting nodes to be dedicated | Other pods fill the special nodes | Add a taint and matching tolerations |
| Using a selector to hide a bad image | Cheaper nodes stay unused for years | Pin for now, then build multi architecture images |

---

## 10. Interview Questions on This Topic

Node selector questions usually open the scheduling part of an interview and then lead into affinity and taints.

| Question | What a strong answer includes |
|---|---|
| What is a node selector? | Map in pod spec; node must have all those labels; checked at scheduling |
| Pod is Pending with didn't match node affinity/selector. Next step? | Compare selector with node labels, check for typos and replaced nodes |
| Node selector vs node affinity? | Selector is AND only and hard; affinity adds operators, OR and soft preferences |
| How do you make nodes dedicated? | Taints on nodes, tolerations on pods, plus a selector or affinity to attract |
| What happens to running pods if you remove a label? | Nothing; selectors only affect scheduling |

#### A weak answer and a strong one

> Node selector is used to run a pod on a particular node by giving the node name.

> A node selector is a set of labels in the pod spec, and the scheduler only considers nodes that have all of them. It is checked at scheduling time only. It attracts pods but does not repel others, so for dedicated nodes I add taints and tolerations. When we added Graviton nodes, an x86 only image crashed with exec format error, and pinning it with kubernetes.io/arch: amd64 fixed it while we built a multi architecture image.

The weak answer confuses node selector with nodeName. The strong one explains the matching rule, its limits and a real use.

---

## 11. Try This Today

Try this free on a local kind cluster with three nodes, in about 15 minutes.

- **Create the cluster:** write a kind config with one control plane and two workers, then run `kind create cluster --config kind.yaml`.
- **Look at labels:** run `kubectl get nodes --show-labels` and find `kubernetes.io/arch` and `kubernetes.io/hostname`.
- **Label a worker:** run `kubectl label nodes kind-worker2 disktype=ssd`.
- **Schedule with a selector:** create a Deployment of 3 nginx replicas with `nodeSelector: {disktype: ssd}` and confirm with `kubectl get pods -o wide` that all are on `kind-worker2`.
- **Break it on purpose:** change the value to `nvme`, apply, and read the FailedScheduling event on the new pod.

---

## 12. Key Takeaways

- A node selector is a map of labels in the pod spec; a node must have all of them to be considered.
- Built in labels like kubernetes.io/arch, kubernetes.io/os and topology.kubernetes.io/zone are ready to use.
- Put custom labels in node group or NodePool config so replacement nodes keep them.
- A selector attracts but does not repel; dedicated nodes also need taints and tolerations.
- Selectors are checked only at scheduling time and support only exact AND matches.
- Next up is **Node Affinity**, which keeps the same label idea but adds operators like In and NotIn, OR between rules, and soft preferences.
