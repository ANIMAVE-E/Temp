# Pod Topology Spread Constraints

*Kubernetes › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-topology-spread-constraints

Kartik was the SRE on call at an event ticketing company in Pune. The booking API ran as 6 replicas on an Amazon EKS cluster in the Mumbai region, `ap-south-1`, with worker nodes in three Availability Zones. Everyone believed the service was highly available. Three zones, six Pods, what could go wrong?

On the night a big concert went on sale, one zone had a network problem for 18 minutes. Kartik opened the dashboard and froze. Five of the six booking Pods were running on two nodes in `ap-south-1a`, because those nodes had been the emptiest when the Pods were created. One Pod in `ap-south-1b` tried to carry the whole sale and fell over. Around 9,000 users saw a payment error, and the team later estimated about ₹14 lakh in lost ticket sales.

The postmortem had one line that stung: "Kubernetes never promised to spread our Pods. We never asked it to." This lesson is about how you ask.

![Map of this topic. At the top is a black header node, Topology Spread Constraints, pointing to six parts. Even spread, across zones and nodes. Skew math, how the scheduler decides. Topology domains, zone and hostname labels. Pending Pods, hard and soft rules. The fields, maxSkew and friends. And interview questions, what they really ask.](../images/kubernetes-pod-topology-spread-constraints/1796028780022-941586271.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Topology Spread Constraints Are

> 💡 **In one line**
> 
> A topology spread constraint is a rule in the Pod spec that tells the scheduler how evenly a group of matching Pods must be spread across failure domains such as zones or nodes, measured as a number called skew.

By default the scheduler scores nodes on free resources, image locality and a few other things. It does apply a mild built in spread, but that default is only a preference, and resource pressure can easily win. When Kartik's Pods were created, the nodes in `ap-south-1a` simply scored higher.

The field `spec.topologySpreadConstraints` lets you state the rule yourself: "never let one zone have more than one extra booking Pod compared with the emptiest zone." It is a normal list in the Pod template, so it works with Deployments, StatefulSets, Jobs and anything else that creates Pods.

---

## 2. Topology Domains and Node Labels

A **topology domain** is a group of nodes that share the same value for one node label. The scheduler does not know what a zone is. It only knows labels. Cloud providers set these well known labels on every node:

| Label | Example value | One domain is |
|---|---|---|
| kubernetes.io/hostname | ip-10-20-11-34.ap-south-1.compute.internal | A single node |
| topology.kubernetes.io/zone | ap-south-1a | One Availability Zone |
| topology.kubernetes.io/region | ap-south-1 | One cloud region |

```bash
kubectl get nodes -L topology.kubernetes.io/zone
```

*`-L` adds a column for the label, so you can see which zone each node sits in.*

On Kartik's EKS cluster the output looked like this; your node names and versions will differ.

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION               ZONE
ip-10-20-11-34.ap-south-1.compute.internal   Ready    <none>   12d   v1.34.2-eks-3025e55   ap-south-1a
ip-10-20-12-87.ap-south-1.compute.internal   Ready    <none>   12d   v1.34.2-eks-3025e55   ap-south-1a
ip-10-20-21-15.ap-south-1.compute.internal   Ready    <none>   12d   v1.34.2-eks-3025e55   ap-south-1b
ip-10-20-22-40.ap-south-1.compute.internal   Ready    <none>   12d   v1.34.2-eks-3025e55   ap-south-1b
ip-10-20-31-52.ap-south-1.compute.internal   Ready    <none>   12d   v1.34.2-eks-3025e55   ap-south-1c
ip-10-20-32-09.ap-south-1.compute.internal   Ready    <none>   12d   v1.34.2-eks-3025e55   ap-south-1c
```

> **Note**
> 
> Nodes without the label used in topologyKey are ignored for that constraint. On a bare metal or kubeadm cluster nobody sets the zone label for you, so add it yourself with kubectl label node, or the zone rule has nothing to count.

---

## 3. The Fields, One by One

| Field | What it means | Typical value |
|---|---|---|
| maxSkew | Largest allowed gap between a domain and the emptiest eligible domain | 1 |
| topologyKey | Node label that defines the domains | topology.kubernetes.io/zone |
| whenUnsatisfiable | DoNotSchedule keeps the Pod Pending; ScheduleAnyway only lowers the node score | DoNotSchedule for zones |
| labelSelector | Which Pods are counted in each domain | The app label of this workload |
| matchLabelKeys | Extra label keys whose values are taken from the incoming Pod | pod-template-hash |
| minDomains | Minimum number of eligible domains; only valid with DoNotSchedule | Number of zones, such as 3 |
| nodeAffinityPolicy | Honor (default) counts only nodes that pass the Pod's node affinity | Honor |
| nodeTaintsPolicy | Ignore (default) also counts nodes with taints the Pod does not tolerate | Honor when taints split node pools |

`matchLabelKeys` with `pod-template-hash` deserves a word. During a rolling update, old and new ReplicaSet Pods carry the same `app` label. Without this key the new Pods are counted together with the old ones that are about to be deleted, and the new set can end up lopsided. With it, each revision is spread on its own.

---

## 4. How the Scheduler Calculates Skew

For each candidate node, the scheduler takes the number of matching Pods in that node's domain, adds one for the incoming Pod, and subtracts the smallest count among all eligible domains. If the result is above `maxSkew`, that node fails the constraint.

![Flow of one scheduling decision from top to bottom. A new Pod arrives, the 7th booking-api replica. The scheduler filters eligible nodes using the affinity and taint policies. It counts matching Pods per zone, highlighted in yellow: zone 1a has 3, 1b has 2 and 1c has 1. Then it tries each zone. Zone 1a gives 4 minus 1 equals 3, which fails, shown in grey. Zone 1b gives 3 minus 1 equals 2, which fails, also grey. Zone 1c gives 2 minus 1 equals 1, which passes, shown in black as the outcome.](../images/kubernetes-pod-topology-spread-constraints/1796028780767-93638652.png)

*With maxSkew 1, only the emptiest zone can take the next Pod.*

Two details trip people up. First, the minimum is taken over *eligible* domains, so a zone with no usable nodes does not drag the minimum to zero. That is exactly why `minDomains` exists: with `minDomains: 3`, if only two zones are eligible, the scheduler treats the global minimum as 0 and refuses to pile extra Pods into the two zones it can see. Second, if you list several constraints, a node must satisfy all the DoNotSchedule ones.

---

## 5. Writing and Verifying the Manifest

This is the Deployment Kartik shipped the week after the incident. A hard rule across zones, a soft rule across nodes.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  namespace: booking
spec:
  replicas: 6
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          minDomains: 3
          labelSelector:
            matchLabels:
              app: booking-api
          matchLabelKeys:
            - pod-template-hash
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: booking-api
      containers:
        - name: api
          image: ghcr.io/example/booking-api:2.4.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
```

*Zone spread is strict. Node spread is a preference, so a full node does not block a release.*

```bash
kubectl apply -f booking-api.yaml
kubectl rollout status deployment/booking-api -n booking
kubectl get pods -n booking -l app=booking-api -o wide
```

*Apply, wait for the rollout, then see which node each Pod landed on.*

```plaintext
deployment.apps/booking-api configured
Waiting for deployment "booking-api" rollout to finish: 4 of 6 updated replicas are available...
deployment "booking-api" successfully rolled out
NAME                           READY   STATUS    RESTARTS   AGE   IP             NODE
booking-api-6c9f7d8b54-2kq7x   1/1     Running   0          48s   10.20.11.71    ip-10-20-11-34.ap-south-1.compute.internal
booking-api-6c9f7d8b54-8wzrt   1/1     Running   0          48s   10.20.12.140   ip-10-20-12-87.ap-south-1.compute.internal
booking-api-6c9f7d8b54-c5mhd   1/1     Running   0          47s   10.20.21.33    ip-10-20-21-15.ap-south-1.compute.internal
booking-api-6c9f7d8b54-jx4lp   1/1     Running   0          47s   10.20.22.96    ip-10-20-22-40.ap-south-1.compute.internal
booking-api-6c9f7d8b54-q2v9n   1/1     Running   0          46s   10.20.31.18    ip-10-20-31-52.ap-south-1.compute.internal
booking-api-6c9f7d8b54-tz6fb   1/1     Running   0          46s   10.20.32.211   ip-10-20-32-09.ap-south-1.compute.internal
```

Reading node names is slow, so Kartik wrote a small loop that prints Pods per zone. It reads each Pod's node, looks up that node's zone label and counts them.

```bash
kubectl get pods -n booking -l app=booking-api \
  -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' |
  while read -r node; do
    kubectl get node "$node" -o jsonpath='{.metadata.labels.topology\.kubernetes\.io/zone}{"\n"}'
  done | sort | uniq -c
```

```plaintext
      2 ap-south-1a
      2 ap-south-1b
      2 ap-south-1c
```

---

## 6. When Pods Stay Pending

A DoNotSchedule rule is honest: if no node can keep the skew within limits, the Pod waits. Suppose both nodes in zone 1c are out of CPU and you scale to 9 replicas. The 7th and 8th Pods go to 1a and 1b, and the 9th has nowhere legal to go.

```bash
kubectl scale deployment/booking-api -n booking --replicas=9
kubectl describe pod booking-api-6c9f7d8b54-w8d2k -n booking | tail -4
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  14s   default-scheduler  0/6 nodes are available: 2 Insufficient cpu, 4 node(s) didn't match pod topology spread constraints. preemption: 0/6 nodes are available: 2 No preemption victims found for incoming pod, 4 Preemption is not helpful for scheduling.
```

Read the message as two groups. The two 1c nodes are full, and the four nodes in 1a and 1b would break the zone skew. The fix is capacity in 1c, not a looser rule. If you run Cluster Autoscaler or Karpenter, it sees the Pending Pod and adds a node in the zone that satisfies the constraint.

|  | DoNotSchedule | ScheduleAnyway |
|---|---|---|
| Behaviour | Filter: nodes that break the rule are rejected | Score: nodes that reduce skew are preferred |
| When capacity is short | Pod stays Pending | Pod runs, possibly unevenly |
| minDomains allowed | Yes | No |
| Good for | Zone spread of critical services | Node spread, batch jobs, small clusters |

---

## 7. Spread Constraints, Anti Affinity and Cluster Defaults

Before spread constraints, people used Pod anti affinity. It still works, but it answers a yes or no question, not a how many question.

| Need | Pod anti affinity | Topology spread constraints |
|---|---|---|
| At most one replica per node | Good fit, required rule on hostname | Possible with maxSkew 1, but Pods can share once every node has one |
| 6 replicas evenly over 3 zones | Cannot say two per zone | Natural fit with maxSkew 1 on zone |
| More replicas than domains | Required rule leaves extras Pending | Keeps adding evenly |
| Scheduler cost on big clusters | Higher for required inter Pod rules | Designed for this job |

Cluster admins can also set default constraints for Pods that define none. The kube-scheduler already ships system defaults (a soft spread of maxSkew 3 per node and 5 per zone). On a self managed cluster you can replace them in the scheduler configuration:

```yaml
apiVersion: kubescheduler.config.k8s.io/v1
kind: KubeSchedulerConfiguration
profiles:
  - schedulerName: default-scheduler
    pluginConfig:
      - name: PodTopologySpread
        args:
          defaultConstraints:
            - maxSkew: 1
              topologyKey: topology.kubernetes.io/zone
              whenUnsatisfiable: ScheduleAnyway
          defaultingType: List
```

*Defaults apply only to Pods that define no topologySpreadConstraints. Their labelSelector is filled in from the Pod's Service, ReplicaSet or StatefulSet.*

On EKS, GKE and AKS you cannot edit the scheduler configuration, so put constraints in each workload's manifest. That is also clearer for the next engineer who reads it.

---

## 8. Kartik's Fix, Replayed

1. **Check the labels:** `kubectl get nodes -L topology.kubernetes.io/zone` to confirm every node has a zone.
2. **Add a hard zone rule:** maxSkew 1, DoNotSchedule, minDomains 3, matchLabelKeys with pod-template-hash.
3. **Add a soft node rule:** maxSkew 1 on kubernetes.io/hostname with ScheduleAnyway.
4. **Add a PodDisruptionBudget:** `maxUnavailable: 1`, so node drains take out only one booking Pod at a time.
5. **Verify:** run the per zone count after every rollout, and alert if one zone holds more than half.
6. **Rebalance over time:** install the descheduler with the RemovePodsViolatingTopologySpreadConstraint plugin.

That last step matters because constraints are checked only when a Pod is scheduled. Running Pods are never moved. A scale down picks which Pods to delete without looking at zones, so the spread can drift.

![Two rows showing drift and repair. Top row: night scale down, the HPA goes from 6 to 3 Pods. Zones are ignored when victims are picked, leaving 2, 1 and 0 Pods per zone. Pods stay put, highlighted in yellow, because only new Pods are scheduled. Bottom row: the descheduler finds the violation, highlighted in yellow. It evicts one Pod from the crowded zone. The Pod is re-placed, back to 1, 1 and 1, shown in black as the final outcome.](../images/kubernetes-pod-topology-spread-constraints/1796028781585-715124406.png)

*Spread is enforced at scheduling time. The descheduler repairs drift later.*

Two months later the same zone had a short network issue during another big sale. This time 2 of 6 Pods went away, the other 4 absorbed the load with the HPA adding more, and the error rate peaked at 0.4% for under a minute. Nobody outside the SRE channel even noticed.

> 💡 **What changed**
> 
> Kartik did not add servers or zones. The cluster already had three zones. What changed was writing the spread down as a rule, so the scheduler had to respect it instead of chasing the emptiest node.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: without a rule, resource scoring can stack replicas in one zone.
- Reality: constraints act only at scheduling time; use the descheduler to rebalance.
- Reality: a hard zone rule with no spare capacity keeps Pods Pending by design.
- Reality: only Pods matching labelSelector are counted, so the selector defines the spread.

**❌ Cons**

- Myth: a three zone cluster spreads every Deployment evenly on its own.
- Myth: once set, Kubernetes keeps moving Pods to stay balanced.
- Myth: DoNotSchedule can never block a release.
- Myth: every Pod in the namespace counts towards the skew.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| labelSelector does not match the Pod's own labels | The Pod is not counted, so spread looks wrong | Copy the app label from the template exactly |
| Zone label missing on bare metal nodes | Those nodes are skipped for the zone rule | Label nodes with topology.kubernetes.io/zone |
| DoNotSchedule on hostname with few nodes | Rollouts stall when a node is full | Use ScheduleAnyway for the node rule |
| No matchLabelKeys during rolling updates | New revision lands unevenly | Add pod-template-hash to matchLabelKeys |
| Assuming spread survives scale down | Zones drift to 2, 1, 0 | Run the descheduler and watch per zone counts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is skew? | Matching Pods in a domain minus the minimum across eligible domains |
| DoNotSchedule vs ScheduleAnyway? | Filter versus score; Pending versus uneven placement |
| Why use minDomains? | Stops piling into the zones you can see when a zone has no nodes yet |
| Spread vs anti affinity? | Even counts versus yes or no; extra replicas beyond domain count |
| Will Pods rebalance after a node dies? | No, only new Pods are placed; descheduler fixes drift |

#### A weak answer and a strong one

> Topology spread constraints spread Pods across nodes so the app is highly available.

> It is a Pod spec rule that limits skew, the gap between a domain and the emptiest eligible domain, for Pods matching a selector. I use maxSkew 1 on topology.kubernetes.io/zone with DoNotSchedule and minDomains set to the zone count, plus a soft hostname rule. It only applies at scheduling time, so we run the descheduler, and after a zone issue our booking API lost a third of its Pods instead of five sixths.

The strong answer defines skew precisely, names both modes, knows the scheduling time limit and ends with a real result.

---

## 11. Try This Today

Build a fake three zone cluster on your laptop with kind, which is free and runs in Docker. Save this as `kind-zones.yaml`:

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
    labels:
      topology.kubernetes.io/zone: zone-a
  - role: worker
    labels:
      topology.kubernetes.io/zone: zone-b
  - role: worker
    labels:
      topology.kubernetes.io/zone: zone-c
```

- **Create it:** `kind create cluster --name zones --config kind-zones.yaml`, then check zones with `kubectl get nodes -L topology.kubernetes.io/zone`.
- **Deploy:** run `kubectl create namespace booking`, apply the booking-api manifest from section 5 with `image: nginx:1.27`, `containerPort: 80`, `cpu: 50m` and `minDomains` removed, then run the per zone count loop.
- **Break it:** `kubectl cordon zones-worker3`, scale to 9 and read the FailedScheduling event.
- **Compare:** change the zone rule to ScheduleAnyway, scale again and see where the extra Pods go. Clean up with `kind delete cluster --name zones`.

---

## 12. Key Takeaways

- Topology spread constraints limit skew, the gap between a domain and the emptiest eligible domain, for Pods that match a selector.
- Domains come from node labels such as topology.kubernetes.io/zone and kubernetes.io/hostname.
- Use DoNotSchedule with minDomains for zones and ScheduleAnyway for nodes in most services.
- matchLabelKeys with pod-template-hash keeps each rolling update revision evenly spread.
- Constraints act only at scheduling time; the descheduler repairs drift after scale downs.
- Next up is **StatefulSet**, which shows how Kubernetes runs databases and other apps that need stable names, ordered startup and their own disks.
