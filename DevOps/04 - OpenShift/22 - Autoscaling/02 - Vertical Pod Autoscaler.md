# Vertical Pod Autoscaler

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vertical-pod-autoscaler

Samar is an SRE at a general insurance company in Pune. The claims platform runs on an OpenShift 4.18 cluster on AWS with 14 m6i.2xlarge workers. Two years ago, during a rushed launch, someone gave the 30 pods of `claims-api` a request of 2 CPU and 4Gi memory each, just to be safe. In reality each pod used about 250m CPU and 900Mi. Those requests alone reserved 60 CPU and 120Gi of memory that nobody used, and the cluster autoscaler kept all 14 workers alive to hold that reservation. The AWS bill for the worker pool was about ₹4.6 lakh a month.

The opposite problem sat right next to it. The `pdf-render` service, which builds claim settlement letters, had a memory limit of 512Mi. On the last three days of every month, when settlement volume tripled, its pods were OOMKilled around 40 times a day, and about 1,200 letters went out late each month end. One service was far too big and one was far too small, and nobody had real numbers for either. This lesson shows how Samar used the Vertical Pod Autoscaler to get those numbers and act on them.

![Map of this topic. A black header node named Vertical Pod Autoscaler points to six parts. What a VPA is, right sized pods. Three components, recommender, updater and webhook. Install and YAML, the operator and the VPA object. Update modes, Off, Initial and Auto. Samar's month end, OOMKills and waste. And interview questions, what they really ask.](../images/openshift-vertical-pod-autoscaler/1796032894909-121435744.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Vertical Pod Autoscaler Is

> 💡 **In one line**
> 
> A Vertical Pod Autoscaler, or VPA, watches the real CPU and memory use of a workload's pods and recommends, or applies, better resource requests for each container, so pods are neither starved nor holding capacity they never use.

**Horizontal** scaling changes how many pods you run. **Vertical** scaling changes how big each pod is. In OpenShift, the VPA is not built in. You install the **Vertical Pod Autoscaler Operator** from Red Hat's operator catalog, and then create `VerticalPodAutoscaler` objects for the workloads you care about.

|  | Vertical Pod Autoscaler | Horizontal Pod Autoscaler | Cluster autoscaler |
|---|---|---|---|
| Changes | CPU and memory requests per container | Number of pods | Number of nodes |
| Best for | Workloads with unknown or drifting needs | Load that rises and falls | Pods that cannot fit anywhere |
| How it applies | Evicts pods and resizes them on restart | Edits replicas on the Deployment | Edits replicas on MachineSets |
| Built into OpenShift | No, install the VPA Operator | Yes | Yes, through a ClusterAutoscaler |

> Requests are the price a pod pays for its seat on a node. The VPA tells you what the seat should really cost.

---

## 2. How the VPA Works: Three Components

![Flow from top to bottom. Running pods show their real CPU and memory use. The recommender, in yellow, builds a usage history. The VPA status holds the target, lower bound and upper bound. The updater, in yellow, evicts pods whose requests are far off target. The admission webhook, in yellow, rewrites requests on new pods. Finally a new pod starts with right sized requests, shown in black.](../images/openshift-vertical-pod-autoscaler/1796032896057-872595359.png)

*The recommender decides, the updater evicts, and the webhook resizes pods as they are created.*

- **Recommender:** reads usage from the metrics API, keeps a decaying history where recent samples count more, and writes a recommendation into the VPA status. CPU and memory targets use a high percentile of usage plus a safety margin.
- **Updater:** compares running pods with the recommendation. If a pod's requests fall outside the recommended range, it evicts the pod through the eviction API, which respects PodDisruptionBudgets.
- **Admission plugin:** a mutating webhook. When the Deployment recreates the pod, it rewrites the container requests, and limits in the same ratio, before the pod is scheduled.

One detail surprises people. The VPA never edits your Deployment. The Deployment YAML in Git still says 2 CPU, while the running pods show the new value. That is why the VPA does not fight GitOps tools like Argo CD.

---

## 3. Installing the VPA Operator

Most teams install it from the web console's operator catalog into the `openshift-vertical-pod-autoscaler` namespace. The same install as YAML looks like this.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-vertical-pod-autoscaler
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: vpa-operator-group
  namespace: openshift-vertical-pod-autoscaler
spec:
  targetNamespaces:
    - openshift-vertical-pod-autoscaler
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: vertical-pod-autoscaler
  namespace: openshift-vertical-pod-autoscaler
spec:
  channel: stable
  name: vertical-pod-autoscaler
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*vpa-operator.yaml. Check the channel name in your catalog before applying, since channels can change between releases.*

```bash
oc apply -f vpa-operator.yaml
oc get pods -n openshift-vertical-pod-autoscaler
```

A minute or two later, on Samar's cluster, the three components were running next to the operator; pod name suffixes will differ.

```plaintext
NAME                                                READY   STATUS    RESTARTS   AGE
vertical-pod-autoscaler-operator-6c75fcc9cd-5pb6z   1/1     Running   0          3m
vpa-admission-plugin-default-6cb78d6f8b-rpcrj       1/1     Running   0          2m
vpa-recommender-default-66846bd94c-dsmpp            1/1     Running   0          2m
vpa-updater-default-db8b58df-2nkvf                  1/1     Running   0          2m
```

The operator also creates a `VerticalPodAutoscalerController` named `default`, which holds cluster wide settings such as which components run.

---

## 4. Writing a VPA and Choosing a Mode

Samar started with `claims-api` in `Off` mode. That gives recommendations and touches nothing.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: claims-api-vpa
  namespace: claims
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: claims-api
  updatePolicy:
    updateMode: "Off"
```

*claims-api-vpa.yaml. Keep the quotes around Off. Unquoted, YAML can read it as the boolean false and the object is rejected.*

| updateMode | New pods resized? | Running pods evicted? | Use it when |
|---|---|---|---|
| Off | No | No | Learning the real numbers, or when an HPA scales the same app on CPU |
| Initial | Yes | No | Pods should be resized only when they restart anyway |
| Auto | Yes | Yes | Stateless apps with several replicas and a PDB |
| Recreate | Yes | Yes | Rarely; it restarts pods whenever the recommendation changes enough |

> **Note**
> 
> Newer upstream VPA releases add an InPlaceOrRecreate mode that uses in place pod resize. Check the documentation for your OpenShift version before relying on it.

---

## 5. Reading the Recommendations

Give the recommender at least a few days, ideally including a busy period, before you trust the numbers.

```bash
oc get vpa -n claims
```

```plaintext
NAME             MODE   CPU    MEM          PROVIDED   AGE
claims-api-vpa   Off    297m   1102117711   True       7d
pdf-render-vpa   Off    1      1588014354   True       7d
```

Memory is shown in bytes, so 1102117711 is about 1.03Gi. For the full picture, describe the object. The output below is trimmed to the recommendation part.

```bash
oc describe vpa claims-api-vpa -n claims
```

```plaintext
  Recommendation:
    Container Recommendations:
      Container Name:  claims-api
      Lower Bound:
        Cpu:     214m
        Memory:  864469777
      Target:
        Cpu:     297m
        Memory:  1102117711
      Uncapped Target:
        Cpu:     297m
        Memory:  1102117711
      Upper Bound:
        Cpu:     1180m
        Memory:  2894587802
```

- **Target:** the request the VPA would set. Compare it with the current 2 CPU and 4Gi.
- **Lower and upper bound:** the range the updater treats as acceptable. Pods outside it are candidates for eviction in Auto mode.
- **Uncapped target:** what the VPA would pick without your minAllowed and maxAllowed limits.

---

## 6. Auto Mode With Guard Rails

For `pdf-render`, which has 3 replicas and no state, Samar switched to Auto with firm limits on how small or large a pod may get.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: pdf-render-vpa
  namespace: claims
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: pdf-render
  updatePolicy:
    updateMode: "Auto"
    minReplicas: 2
  resourcePolicy:
    containerPolicies:
      - containerName: pdf-render
        controlledResources: ["cpu", "memory"]
        controlledValues: RequestsAndLimits
        minAllowed:
          cpu: 250m
          memory: 512Mi
        maxAllowed:
          cpu: "2"
          memory: 4Gi
```

*pdf-render-vpa.yaml*

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: pdf-render
  namespace: claims
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: pdf-render
```

*pdf-render-pdb.yaml: the updater evicts through the eviction API, so this PDB keeps two letters workers running at all times.*

![Two rows. Top row from left to right: a pdf-render pod with 512Mi is OOMKilled, shown in black. The target is now 1.5Gi, outside the bounds. The updater, in yellow, checks the PDB and minReplicas. An arrow leads to the bottom row: one pod is evicted and the Deployment recreates it. The webhook, in yellow, sets new requests and limits. Finally the pod runs at 1.5Gi with no more OOMKills, shown in black.](../images/openshift-vertical-pod-autoscaler/1796032896980-869936122.png)

*One pod at a time, the updater replaces undersized pods with right sized ones.*

```bash
oc get pod -n claims -l app=pdf-render -o jsonpath='{.items[0].metadata.annotations.vpaUpdates}'
```

```plaintext
Pod resources updated by pdf-render-vpa: container 0: cpu request, memory request, cpu limit, memory limit
```

That annotation, added by the webhook, is the quickest proof that a pod was resized by the VPA and not by someone editing YAML.

---

## 7. Samar's Month End, Replayed Properly

1. **Install the operator** and confirm the recommender, updater and admission plugin pods are running.
2. **Observe first:** VPAs in Off mode on claims-api and pdf-render, left running through one full month end.
3. **Fix claims-api in Git:** its HPA scales on CPU, so Samar kept the VPA in Off mode and copied the target, rounded to 300m and 1.2Gi, into the Deployment.
4. **Automate pdf-render:** Auto mode with minAllowed, maxAllowed, minReplicas 2 and a PDB.
5. **Let nodes follow:** with 51 fewer CPU reserved, the cluster autoscaler drained and removed spare workers.
6. **Review monthly:** compare Off mode targets with Git values for other services.

The next month end, pdf-render pods grew to about 1.5Gi on their own and had zero OOMKills, so every settlement letter went out on time. The claims-api change freed about 51 CPU and 84Gi of reserved capacity, the worker count settled at 8, and the worker pool bill dropped by roughly ₹1.9 lakh a month.

> 💡 **What changed**
> 
> Nobody guessed better. Samar stopped guessing and let a week of real usage decide. Off mode gave honest numbers, Git kept them for the app with an HPA, and Auto mode with guard rails handled the app whose needs swing every month.

---

## 8. Common Myths

**✅ Pros**

- Reality: today it applies changes by evicting and recreating pods, so plan for restarts.
- Reality: on the same CPU or memory metric, VPA and HPA fight each other.
- Reality: it rewrites pods at admission and leaves your Deployment untouched.
- Reality: Off mode is a safe and useful way to use it in production.

**❌ Cons**

- Myth: the VPA resizes running pods without restarting them.
- Myth: you should always run VPA and HPA together on CPU.
- Myth: the VPA edits the requests in your Deployment YAML.
- Myth: a VPA is only useful if it changes pods automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted updateMode: Off | YAML reads a boolean and the VPA is rejected | Always write "Off" in quotes |
| Auto mode on a single replica app | Each update means downtime, or no update at all | Run at least 2 replicas or use Initial mode |
| No maxAllowed | A memory leak keeps raising the request | Set minAllowed and maxAllowed per container |
| VPA Auto plus HPA on CPU | Both react to the same signal and loop | Use VPA Off, or scale HPA on another metric |
| Trusting one quiet day of data | Targets are too small for the busy days | Observe through a real peak first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| VPA vs HPA? | Pod size vs pod count, and why not both on the same CPU metric |
| What are the VPA components? | Recommender, updater and mutating admission webhook |
| What do the update modes do? | Off recommends, Initial sets at creation, Auto evicts and resizes |
| Does the VPA change the Deployment? | No, it mutates pods at admission; the Deployment spec stays as written |
| How do you use it safely in production? | Off first, then Auto with min and max, PDBs and 2 or more replicas |

#### A weak answer and a strong one

> The VPA increases CPU and memory of pods automatically when they need more.

> The VPA has a recommender that learns usage, an updater that evicts pods outside the recommended range and a webhook that sets new requests when the pod is recreated. I start in Off mode to get honest numbers, then use Auto only for stateless apps with a PDB and maxAllowed. On one cluster this freed 51 CPU of unused requests and stopped month end OOMKills, and I kept VPA off any app that already had an HPA on CPU.

The strong answer explains the mechanism, the safe rollout and a real result. Mentioning the HPA conflict without being asked shows production experience.

---

## 11. Try This Today

Use any OpenShift cluster where you can install operators, such as a team lab cluster or the free OpenShift Local on a laptop with plenty of RAM. On OpenShift Local, run `crc config set enable-cluster-monitoring true` before `crc start`, because the VPA needs the metrics that monitoring provides.

- **Install:** add the Vertical Pod Autoscaler Operator from the operator catalog and check its four pods.
- **Deploy:** create a small Deployment with 2 replicas and a deliberately large request, such as 1 CPU and 2Gi.
- **Observe:** create a VPA in Off mode for it, wait 15 to 30 minutes and run `oc describe vpa`.
- **Apply:** switch to Auto with a maxAllowed, then read the `vpaUpdates` annotation on the new pods.
- **Clean up:** delete the VPA and the Deployment.

---

## 12. Key Takeaways

- The VPA right sizes CPU and memory requests per container, while the HPA changes the number of pods.
- It has three parts: recommender, updater and an admission webhook that resizes pods as they are created.
- Start in Off mode, read the target and bounds, then automate only where it is safe.
- Auto mode evicts pods, so use 2 or more replicas, a PDB and minAllowed and maxAllowed limits.
- Do not combine VPA Auto with an HPA that scales on the same CPU or memory metric.
- Next up is **Cluster Autoscaler**, which adds and removes worker nodes as pod requests grow and shrink.
