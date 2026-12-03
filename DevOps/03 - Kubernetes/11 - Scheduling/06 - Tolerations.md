# Tolerations

*Kubernetes › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-tolerations

Samar ran the Kubernetes platform for a mid sized insurance company in Pune. The cluster was self managed with kubeadm in the company's own data centre: three control plane nodes and eighteen workers. Every night at 1:30 AM a CronJob recalculated premiums for about 2 lakh policies, and the results had to be ready for the sales team by 8 AM.

One Tuesday the job finished at 10:15 AM. Samar found 36 batch pods running on the three control plane nodes, which had only 4 vCPUs each. etcd was starved, the API server slowed down, and even `kubectl get pods` took nine seconds. The cause was four lines a developer had copied from a blog into the CronJob: a toleration with `operator: Exists` and no key. It quietly told the scheduler that this pod tolerated every taint in the cluster, including the one protecting the control plane. The same month, a worker node died and the quote API threw errors for almost five minutes before its pods moved. Both problems came from not understanding **tolerations**.

![Map of this topic. A black header node named Tolerations points to a dashed box with six parts. What a toleration is, the pod's entry pass. The five fields, key, operator, value and effect. Equal versus Exists, how matching works. tolerationSeconds, how long to stay. Tolerations at work, Samar's crowded control plane. And interview questions, what they really ask.](../images/kubernetes-tolerations/1796028905339-661975071.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Toleration Is

> 💡 **In one line**
> 
> A toleration is an entry in a pod's spec that says which node taints the pod is willing to accept, so the scheduler may place it on a tainted node and, for NoExecute taints, how long it may stay there.

In the last topic you saw taints, the "Staff only" signs on nodes. A toleration is the staff badge. Without it the pod is turned away. With it the pod is *allowed* in, but nothing forces it in. That is why tolerations almost always travel with a `nodeSelector` or node affinity when you want pods on special nodes.

Tolerations sit under `spec.tolerations` in a Pod, or under `spec.template.spec.tolerations` in a Deployment, StatefulSet, DaemonSet, Job or CronJob.

> A toleration is a permission, not a destination.

---

## 2. The Five Fields of a Toleration

| Field | What it does | If you leave it out |
|---|---|---|
| key | The taint key to match, such as dedicated | With operator Exists, it matches every key |
| operator | Equal (key and value must match) or Exists (key only) | Defaults to Equal |
| value | The taint value to match, used with Equal | Matches only taints with an empty value |
| effect | NoSchedule, PreferNoSchedule or NoExecute | Matches all effects for that key |
| tolerationSeconds | How long the pod may stay after a NoExecute taint appears | The pod tolerates the taint forever |

```yaml
tolerations:
  - key: dedicated
    operator: Equal
    value: batch
    effect: NoSchedule
  - key: dedicated
    operator: Exists
  - operator: Exists
```

*Three tolerations from narrow to wide. The first matches one exact taint. The second matches any value and any effect for the key `dedicated`. The third matches every taint in the cluster.*

Most real tolerations set four fields: key, operator, value and effect. Each one you leave out makes the toleration wider, so leave fields out only on purpose.

---

## 3. Equal Versus Exists: How Matching Works

A toleration matches a taint when the keys are the same, the effects are the same (or the toleration has no effect), and the operator rule passes.

- **Equal:** the taint's value must be exactly the toleration's value. `dedicated=batch` does not match `dedicated=Batch`.
- **Exists:** only the key is checked, and the toleration must not set a value. Any value of that key is accepted.
- **Empty key with Exists:** matches every taint on every node. Kubernetes allows it, and that is exactly what hurt Samar.

| Node taint | Toleration | Match? |
|---|---|---|
| dedicated=batch:NoSchedule | key dedicated, Equal, value batch, effect NoSchedule | Yes |
| dedicated=batch:NoSchedule | key dedicated, Equal, value gpu, effect NoSchedule | No, value differs |
| dedicated=batch:NoExecute | key dedicated, Equal, value batch, effect NoSchedule | No, effect differs |
| dedicated=batch:NoExecute | key dedicated, Exists, no effect | Yes, any value and any effect |
| node-role.kubernetes.io/control-plane:NoSchedule | operator Exists, no key | Yes, it matches everything |

---

## 4. Tolerating Every Taint on a Node

A node often carries more than one taint. The scheduler's TaintToleration filter walks through each NoSchedule and NoExecute taint on a candidate node and looks for a matching toleration. One miss is enough to reject the node.

![How the scheduler checks tolerations against a node, from top to bottom. A candidate node has two hard taints. The scheduler takes the next taint with its key, value and effect. A yellow decision asks: does any toleration match this taint? If no, the node is rejected with an untolerated taint reason. If yes, a second decision asks: are there more taints left to check? If yes, it loops back to take the next taint. If no, the node passes the filter and goes on to scoring.](../images/kubernetes-tolerations/1796028906312-24237731.png)

*Every hard taint needs its own match. PreferNoSchedule taints are not checked here; they only lower a node's score.*

To see what a running pod actually tolerates, including tolerations Kubernetes added for you, use `kubectl describe`. This output is from the quote API after Samar's fix; your pod names will differ.

```bash
kubectl describe pod quote-api-6f8b9c7d4-k2v9m -n policy | grep -A2 Tolerations
```

```plaintext
Tolerations:                 node.kubernetes.io/not-ready:NoExecute op=Exists for 30s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 30s
Events:                      <none>
```

---

## 5. tolerationSeconds and NoExecute

`tolerationSeconds` only matters for NoExecute taints, because only NoExecute evicts running pods. It answers one question: once this taint appears on my node, how long may I stay?

![What happens to three pods when a NoExecute taint is added to their node. At the top, a yellow node: a NoExecute taint is added and the node is marked unreachable. Three branches below it. A grey node: a pod with no matching toleration is evicted at once. A white node: a pod with tolerationSeconds 30 is evicted after 30 seconds. Another white node: a pod with a matching toleration and no tolerationSeconds stays bound forever. The first two branches lead to a black node: the controller recreates the pod on a healthy node. The third leads to a white node: the pod waits on the node until it comes back.](../images/kubernetes-tolerations/1796028908757-482659558.png)

*The same taint, three different outcomes, decided only by each pod's tolerations.*

Every pod that does not set its own gets two tolerations from the `DefaultTolerationSeconds` admission plugin: `node.kubernetes.io/not-ready` and `node.kubernetes.io/unreachable`, both NoExecute with 300 seconds. That is the five minutes Samar's quote API spent sending errors after a worker died. For a stateless API with six replicas, a shorter window is safer.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quote-api
  namespace: policy
spec:
  replicas: 6
  selector:
    matchLabels:
      app: quote-api
  template:
    metadata:
      labels:
        app: quote-api
    spec:
      tolerations:
        - key: node.kubernetes.io/unreachable
          operator: Exists
          effect: NoExecute
          tolerationSeconds: 30
        - key: node.kubernetes.io/not-ready
          operator: Exists
          effect: NoExecute
          tolerationSeconds: 30
      containers:
        - name: api
          image: registry.example.in/policy/quote-api:3.8.0
          ports:
            - containerPort: 8080
```

*When the pod sets its own tolerations for these keys, the admission plugin does not add the 300 second defaults.*

> **Note**
> 
> Do not go too low. A node that misses heartbeats for a few seconds because of a network blip would then trigger mass evictions. For stateful pods such as databases, a long window or no tolerationSeconds at all is often better, because a sudden move can cost more than waiting.

---

## 6. Tolerations in Real Workloads

#### A batch job on dedicated nodes

Samar created a separate pool of six batch nodes, labelled `pool=batch` and tainted `dedicated=batch:NoSchedule`. The CronJob now asks for exactly that taint and nothing else.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: premium-calc
  namespace: batch
spec:
  schedule: "30 1 * * *"
  timeZone: Asia/Kolkata
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          tolerations:
            - key: dedicated
              operator: Equal
              value: batch
              effect: NoSchedule
          nodeSelector:
            pool: batch
          containers:
            - name: calc
              image: registry.example.in/policy/premium-calc:1.12.0
```

*The toleration opens the batch nodes. The nodeSelector keeps the job on them. Nothing opens the control plane.*

#### DaemonSets that must run everywhere

Node level agents such as a metrics exporter really should run on every node, including tainted ones. Here a wide toleration is correct.

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-exporter
  namespace: monitoring
spec:
  selector:
    matchLabels:
      app: node-exporter
  template:
    metadata:
      labels:
        app: node-exporter
    spec:
      tolerations:
        - operator: Exists
      containers:
        - name: node-exporter
          image: quay.io/prometheus/node-exporter:v1.8.2
          ports:
            - containerPort: 9100
```

*An empty key with Exists lets the exporter run on control plane, GPU and batch nodes alike.*

The DaemonSet controller also adds tolerations by itself for built in taints such as `not-ready`, `unreachable`, `memory-pressure`, `disk-pressure`, `pid-pressure` and `unschedulable`, so DaemonSet pods are not evicted from sick or cordoned nodes. It does not add tolerations for your custom taints.

#### Find pods that tolerate everything

```bash
kubectl get pods -A -o json | jq -r '.items[] | select(any(.spec.tolerations[]?; .operator == "Exists" and (.key // "") == "")) | "\(.metadata.namespace)/\(.metadata.name)"'
```

*Lists every pod with a wildcard toleration. Anything here that is not a node agent deserves a second look.*

```plaintext
kube-system/kube-proxy-8ltqz
kube-system/calico-node-4mfx7
monitoring/node-exporter-x9w2d
batch/premium-calc-29120731-7xk2p
```

---

## 7. Samar's Cluster, Fixed Properly

Here is the order Samar followed, and what the nightly run looks like now.

1. **Prove the cause:** `kubectl get pods -A -o wide --field-selector spec.nodeName=cp-1` showed the premium calculation pods on the three control plane nodes.
2. **Audit wide tolerations:** the jq command above found the CronJob plus the expected node agents.
3. **Build a batch pool:** six workers labelled `pool=batch` and tainted `dedicated=batch:NoSchedule`.
4. **Replace the wildcard:** the CronJob got one exact toleration and a nodeSelector, as shown above.
5. **Shorten failover:** the quote API got 30 second tolerations for `not-ready` and `unreachable`.
6. **Guard the future:** a code review rule rejects `operator: Exists` without a key outside the `kube-system` and `monitoring` namespaces.

The next night the job finished at 4:40 AM, the control plane stayed quiet, and `kubectl` answered in under a second. A month later a worker failed during office hours and the quote API recovered in well under a minute instead of five.

> 💡 **What changed**
> 
> The taints did not change. Samar changed what the pods claimed to tolerate: exact matches for normal apps, wildcards only for true node agents, and tolerationSeconds tuned to how quickly each app should move.

---

## 8. Common Myths

**✅ Pros**

- Reality: a toleration only allows a node. Use nodeSelector or affinity to choose it.
- Reality: tolerationSeconds has effect only with NoExecute taints.
- Reality: leaving out the effect makes a toleration wider, matching all effects for that key.
- Reality: wildcard tolerations belong on node agents like kube-proxy and log shippers, not on apps.

**❌ Cons**

- Myth: adding a toleration sends the pod to the tainted node.
- Myth: tolerationSeconds delays scheduling onto NoSchedule nodes.
- Myth: an empty effect means the toleration matches nothing.
- Myth: operator Exists with no key is a handy default for any workload.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying operator Exists with no key | Pods land on control plane and dedicated nodes | Tolerate the exact key, value and effect you need |
| Setting a value with operator Exists | The API server rejects the pod spec | Use Equal with a value, or Exists with no value |
| Wrong case in key or value | Pods stay Pending with untolerated taint | Copy the taint from kubectl describe node |
| Very low tolerationSeconds on stateful pods | A short network blip moves the database | Keep long or unlimited windows for stateful apps |
| Toleration without node affinity | Pods spread onto general nodes too | Pair it with nodeSelector or node affinity |

---

## 10. Interview Questions on This Topic

Interviewers usually ask about taints and tolerations together, then dig into the pod side.

| Question | What a strong answer includes |
|---|---|
| What is a toleration? | Pod spec entry that lets a pod past matching taints; permission, not placement |
| Equal vs Exists? | Equal checks key and value; Exists checks only the key; empty key with Exists matches all |
| What does tolerationSeconds do? | Time a pod may stay after a NoExecute taint appears; no value means forever |
| Why do pods move 5 minutes after a node dies? | DefaultTolerationSeconds adds 300 second tolerations for not-ready and unreachable |
| How do DaemonSets run on cordoned nodes? | The controller adds tolerations for built in taints like unschedulable |

#### A weak answer and a strong one

> A toleration lets a pod run on a tainted node. You add it in the YAML.

> A toleration in the pod spec matches a taint by key, effect and either Equal with a value or Exists. It only allows placement, so I pair it with node affinity. For NoExecute, tolerationSeconds sets how long the pod stays; by default every pod gets 300 seconds for not-ready and unreachable. I once removed a keyless Exists toleration that put batch pods on our control plane.

The second answer covers matching, the permission versus placement gap and the eviction timer, then backs it with a real incident.

---

## 11. Try This Today

Use a free kind cluster with two workers, the same `kind.yaml` as the Taints topic, about 15 minutes.

- **Taint a worker:** `kubectl taint nodes taints-lab-worker dedicated=batch:NoSchedule`
- **Watch it repel:** `kubectl create deployment web --image=nginx --replicas=4`, then `kubectl get pods -o wide`; nothing lands on `taints-lab-worker`.
- **Add an exact toleration:** `kubectl patch deployment web --type=json -p='[{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"dedicated","operator":"Equal","value":"batch","effect":"NoSchedule"}]}]'` and see pods spread to both workers.
- **Test tolerationSeconds:** add `maint=now:NoExecute` to a worker and time how fast pods leave, then remove it with a trailing minus.
- **Inspect defaults:** `kubectl describe pod` on any pod and find the 300 second tolerations.

---

## 12. Key Takeaways

- A toleration lives in the pod spec and lets the pod past matching taints; it never chooses the node.
- Equal matches key and value, Exists matches the key only, and an empty key with Exists matches every taint.
- A pod must tolerate every NoSchedule and NoExecute taint on a node to be scheduled there.
- tolerationSeconds works only with NoExecute; the 300 second defaults explain the five minute failover.
- Keep wildcard tolerations for node agents, and give apps exact tolerations plus node affinity.
- Next up is **Priority Classes**, which decides which pods win when the cluster runs out of room and what gets preempted to make space.
