# Pod topology spread

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-topology-spread

Advik was a DevOps engineer at an edtech company in Bengaluru that streamed live classes to students across India. The platform ran on OpenShift 4.16 in the AWS Mumbai region, `ap-south-1`, with 9 worker nodes split evenly across three availability zones. The `stream-api` Deployment had 6 replicas, and everyone assumed that meant it was spread safely.

It was not. A week earlier two nodes had been replaced, and the fresh, empty nodes in `ap-south-1a` attracted most of the new pods. Five of the six replicas ended up in that one zone. On a Sunday morning, during a mock test with 30,000 students online, a network problem cut off all three nodes in `ap-south-1a` for 25 minutes. Five pods vanished at once, the last pod could not take the load, and students saw a spinning wheel instead of their test. Six replicas gave Advik no protection because nothing told the scheduler *where* to put them. That is the job of **pod topology spread constraints**.

![Map of this topic. A black header node labelled Pod topology spread points to six parts. Skew explained, count per zone or node. Hard and soft rules, a hard filter or a soft score. The constraint fields, maxSkew, key and selector. One zone goes dark, Advik's live class outage. Rollouts and scale down, keeping the balance. And interview questions, what they really ask.](../images/openshift-pod-topology-spread/1796032527352-379273547.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Topology Spread Actually Is

> 💡 **In one line**
> 
> Pod topology spread constraints tell the scheduler to keep matching pods evenly balanced across failure domains such as zones or nodes, so that losing one domain takes out only a small share of your replicas.

A **topology domain** is any group of nodes that share a label value. All nodes with `topology.kubernetes.io/zone=ap-south-1a` form one zone domain. Each node on its own is a domain for the label `kubernetes.io/hostname`. You pick the label, and the scheduler counts your pods per value of that label.

The feature is part of standard Kubernetes and has been stable for years, so it works the same on OpenShift with `oc` and on any other cluster with `kubectl`. You add it under `spec.topologySpreadConstraints` in the pod template.

> Replicas protect you from a pod crashing. Spread protects you from a zone disappearing.

---

## 2. Skew: The One Number That Matters

**Skew** is how uneven the spread is. For each domain the scheduler counts the pods that match your label selector, then takes the difference between a domain's count and the smallest count among all eligible domains. `maxSkew` is the largest difference you will accept.

Say zones 1a, 1b and 1c hold 2, 2 and 1 stream-api pods, and a sixth pod arrives with `maxSkew: 1`. Placing it in 1a would give counts 3, 2, 1 and a skew of 2, which breaks the rule. Placing it in 1c gives 2, 2, 2 and a skew of 0. Only 1c passes.

![Scheduler decision from top to bottom. A new stream-api pod with maxSkew 1 across zones. The scheduler counts matching pods: zone 1a has 2, 1b has 2, 1c has 1. Then it works out the skew if placed in each zone, highlighted in yellow: 1a gives 2, 1b gives 2, 1c gives 0. One branch shows skew within maxSkew, only zone 1c passes. The other branch, in grey, shows skew above maxSkew, where the hard rule filters out 1a and 1b. The final black box shows the pod bound in 1c, with zones now at 2, 2 and 2.](../images/openshift-pod-topology-spread/1796032528468-954429085.png)

*The scheduler checks what the skew would become in every domain before it picks one.*

---

## 3. The Constraint Fields

| Field | What it does | Typical value |
|---|---|---|
| maxSkew | Largest allowed difference between the fullest and emptiest domain | 1 |
| topologyKey | Node label that defines the domains | topology.kubernetes.io/zone |
| whenUnsatisfiable | DoNotSchedule keeps the pod Pending; ScheduleAnyway only lowers the node's score | DoNotSchedule |
| labelSelector | Which pods are counted, usually the app's own label | app: stream-api |
| matchLabelKeys | Extra pod label keys whose values must match too, such as pod-template-hash | pod-template-hash |
| minDomains | With DoNotSchedule, treat the minimum as 0 until this many domains have matching pods | 3 |
| nodeAffinityPolicy | Honor counts only nodes the pod's node selector and affinity allow; Ignore counts all | Honor (default) |
| nodeTaintsPolicy | Honor skips nodes with taints the pod does not tolerate; Ignore counts them | Ignore (default) |

Check which zone labels your nodes actually carry before you write anything. On OpenShift installed on AWS, the installer sets these labels for you:

```bash
oc get nodes -l node-role.kubernetes.io/worker -L topology.kubernetes.io/zone
```

*-L adds a column for the given label.*

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION           ZONE
ip-10-0-14-201.ap-south-1.compute.internal   Ready    worker   41d   v1.29.8+f10c92d   ap-south-1a
ip-10-0-19-77.ap-south-1.compute.internal    Ready    worker   6d    v1.29.8+f10c92d   ap-south-1a
ip-10-0-28-143.ap-south-1.compute.internal   Ready    worker   6d    v1.29.8+f10c92d   ap-south-1a
ip-10-0-37-12.ap-south-1.compute.internal    Ready    worker   41d   v1.29.8+f10c92d   ap-south-1b
ip-10-0-42-90.ap-south-1.compute.internal    Ready    worker   41d   v1.29.8+f10c92d   ap-south-1b
ip-10-0-45-166.ap-south-1.compute.internal   Ready    worker   41d   v1.29.8+f10c92d   ap-south-1b
ip-10-0-71-35.ap-south-1.compute.internal    Ready    worker   41d   v1.29.8+f10c92d   ap-south-1c
ip-10-0-76-208.ap-south-1.compute.internal   Ready    worker   41d   v1.29.8+f10c92d   ap-south-1c
ip-10-0-83-54.ap-south-1.compute.internal    Ready    worker   41d   v1.29.8+f10c92d   ap-south-1c
```

> **Note**
> 
> On bare metal or vSphere clusters the zone label may be missing. With DoNotSchedule, nodes without the topologyKey label cannot take the pod, and the event says the node is missing the required label. Label the nodes yourself first.

---

## 4. Writing a Spread for Zones and Nodes

A common pattern uses two constraints together: a hard rule across zones, and a soft rule across nodes inside each zone.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: stream-api
  namespace: learning
spec:
  replicas: 6
  selector:
    matchLabels:
      app: stream-api
  template:
    metadata:
      labels:
        app: stream-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: stream-api
          matchLabelKeys:
            - pod-template-hash
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: stream-api
      containers:
        - name: api
          image: quay.io/acme/stream-api:3.8.2
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
```

*The zone rule is hard, so zones never drift apart by more than one pod. The node rule is soft, so a busy node does not block a rollout.*

- **Zone constraint:** `DoNotSchedule` means a pod waits in Pending rather than break the zone balance.
- **Node constraint:** `ScheduleAnyway` means the scheduler prefers empty nodes but can still double up if it must.
- **labelSelector:** must match the pod's own labels, or the scheduler counts zero pods everywhere and the rule does nothing.
- **matchLabelKeys:** adds the ReplicaSet's `pod-template-hash`, so during a rollout only pods of the same version are counted together.

To see the spread by zone, a short script joins each pod's node to its zone label:

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:-learning}"
app="${2:-stream-api}"
oc get pods -n "$ns" -l app="$app" -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' |
  while read -r node; do
    oc get node "$node" -o jsonpath='{.metadata.labels.topology\.kubernetes\.io/zone}{"\n"}'
  done | sort | uniq -c
```

*Save as zones.sh and run bash zones.sh learning stream-api. It prints how many pods sit in each zone.*

After the new rollout on Advik's cluster, the output looked like this:

```plaintext
      2 ap-south-1a
      2 ap-south-1b
      2 ap-south-1c
```

---

## 5. Hard Rules, Soft Rules and Pending Pods

With `DoNotSchedule`, if no domain can take a pod without breaking `maxSkew`, the pod stays Pending. Say zone 1c is full and the other two already have one more pod each. The event tells you exactly that:

```bash
oc describe pod stream-api-5d8c7f9b6-xk2lp -n learning | grep -A3 Events
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  48s   default-scheduler  0/12 nodes are available: 3 Insufficient cpu, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 node(s) didn't match pod topology spread constraints. preemption: 0/12 nodes are available: 3 No preemption victims found for incoming pod, 9 Preemption is not helpful for scheduling.
```

> 💡 **Choosing between the two**
> 
> Use DoNotSchedule when an uneven spread is an outage risk, such as zones for a customer facing service. Use ScheduleAnyway when spread is nice to have, such as nodes inside a zone, or when Pending pods would hurt more than an uneven layout.

Even if you write no constraint at all, Kubernetes applies soft default spreading by hostname and zone. It is only a scoring preference, which is exactly why five of Advik's six pods could still land in one zone when those nodes looked emptier.

---

## 6. Topology Spread Compared With Anti Affinity

| Need | Pod anti affinity | Topology spread |
|---|---|---|
| At most one pod per node | Good fit with a required rule | maxSkew 1 on hostname works, but allows more once all nodes have one |
| Even pods across 3 zones with 12 replicas | Cannot express four per zone | maxSkew 1 on zone gives 4, 4, 4 |
| Scales past the number of domains | Required rule leaves extra pods Pending | Keeps adding evenly |
| Soft version | preferredDuringScheduling with weights | whenUnsatisfiable: ScheduleAnyway |
| Cost for the scheduler on big clusters | Higher, checks pod to pod rules | Lower, counts per domain |

Anti affinity says keep apart. Topology spread says keep balanced. For most stateless services with more replicas than zones, balanced is what you actually want.

---

## 7. Rollouts, Scale Down and Advik's Fix

#### Rolling updates

During a rolling update old and new pods share the `app` label. Without `matchLabelKeys`, the scheduler counts old pods that are about to be deleted, and new pods can bunch up in the zone that had fewest old ones. Adding `pod-template-hash` makes each ReplicaSet balance on its own.

#### Scale down

The scheduler only acts when a pod is created. When a Deployment scales down, the ReplicaSet controller picks which pods to delete without looking at your constraints, so the spread can drift. On OpenShift, the **Kube Descheduler Operator** with the `TopologyAndDuplicates` profile evicts pods that break the spread so they get rescheduled evenly.

![Before and after in two rows. Top row, before: zone ap-south-1a held 5 of 6 pods, shown in grey, zone ap-south-1b held 1 pod, and zone ap-south-1c held 0 pods. Bottom row, after the fix: ap-south-1a holds 2 pods and ap-south-1b holds 2 pods, both highlighted in yellow, and ap-south-1c holds 2 pods, shown in black as the final balanced state.](../images/openshift-pod-topology-spread/1796032529671-380609506.png)

*Same six replicas, same nine nodes. Only the spread changed.*

Here is the order Advik followed on the Monday after the outage:

1. **Check the labels:** `oc get nodes -L topology.kubernetes.io/zone` to confirm every worker has a zone.
2. **Add the constraints:** the hard zone rule and soft node rule shown in section 4.
3. **Raise replicas to a multiple of 3:** 6 stays, and the HPA minimum moved from 4 to 6 so each zone always has two.
4. **Roll out:** `oc rollout restart deployment/stream-api -n learning` creates fresh pods that follow the new rules.
5. **Verify:** run `zones.sh` and expect 2, 2 and 2.
6. **Keep it balanced:** install the Kube Descheduler Operator from OperatorHub with the TopologyAndDuplicates profile.

Two months later a node group upgrade drained zone 1b for 40 minutes. Four pods kept serving across 1a and 1c, the HPA added two more there, and the 22,000 students in an evening class never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: replicas only help if they live in different failure domains.
- Reality: the default spreading is a soft score and can still pile pods into one zone.
- Reality: constraints apply at scheduling time, so scale down and node changes can unbalance pods later.
- Reality: a labelSelector that matches nothing makes the rule silently do nothing.

**❌ Cons**

- Myth: six replicas are automatically highly available.
- Myth: Kubernetes always spreads pods evenly across zones on its own.
- Myth: once balanced, the spread stays balanced forever.
- Myth: any label selector works because the scheduler figures it out.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard rule on hostname for a big Deployment | Pods stay Pending when a few nodes are full | Use ScheduleAnyway for nodes, DoNotSchedule for zones |
| Selector that does not match the pod labels | Nothing is counted, so the rule has no effect | Copy the labels from the pod template |
| Nodes missing the zone label | Those nodes cannot take the pod under a hard rule | Label nodes or use the right topologyKey |
| Replica count not a multiple of zones | One zone always carries more load | Use multiples like 3, 6 or 9 for three zones |
| Expecting rebalance after scale down | Spread drifts and stays uneven | Run the descheduler or roll the Deployment |

---

## 10. Interview Questions on This Topic

High availability questions almost always lead here in OpenShift and Kubernetes interviews.

| Question | What a strong answer includes |
|---|---|
| What does maxSkew mean? | Largest allowed difference in matching pod count between the fullest and emptiest domain |
| DoNotSchedule or ScheduleAnyway? | Hard filter that leaves pods Pending versus a soft score, and when to use each |
| Topology spread vs pod anti affinity? | Balance versus separation, behaviour when replicas exceed domains |
| Why use matchLabelKeys with pod-template-hash? | Rolling updates count old and new pods together otherwise |
| Does spread survive scale down? | No, constraints apply only at scheduling; use the descheduler |

#### A weak answer and a strong one

> Topology spread spreads pods across nodes so they are not all in one place.

> Topology spread constraints balance pods that match a selector across domains defined by a node label, like topology.kubernetes.io/zone. maxSkew caps the difference between the fullest and emptiest domain, and whenUnsatisfiable picks a hard filter or a soft score. I use a hard rule on zones, a soft rule on hostnames and matchLabelKeys with pod-template-hash for clean rollouts, plus the descheduler because the scheduler does not rebalance on scale down. That setup kept a live service up when one AWS zone was drained.

The strong answer defines skew, contrasts the two modes, mentions rollouts and drift, and ends with a real result.

---

## 11. Try This Today

You can try this for free on a laptop with kind, which runs Kubernetes in Docker and lets you fake zones with labels. The same YAML works unchanged on OpenShift.

- **Create a cluster:** write a kind config with one control plane and three workers, then `kind create cluster --config kind.yaml`.
- **Fake zones:** `kubectl label node kind-worker topology.kubernetes.io/zone=zone-a`, and zone-b and zone-c for the other two workers.
- **Deploy:** apply the stream-api Deployment from section 4 with a public image such as `nginx:1.27` and 6 replicas.
- **Check:** `kubectl get pods -o wide` and confirm two pods per worker.
- **Break it:** scale to 7, run `kubectl cordon` on the two workers that still hold two pods, scale to 8 and read the FailedScheduling event of the Pending pod. Uncordon them afterwards.

---

## 12. Key Takeaways

- Topology spread constraints balance matching pods across zones, nodes or any labelled domain.
- maxSkew is the largest allowed gap between the fullest and emptiest domain.
- DoNotSchedule is a hard filter that can leave pods Pending; ScheduleAnyway only changes the score.
- Use matchLabelKeys with pod-template-hash for rollouts and the descheduler to fix drift after scale down.
- Replicas give high availability only when they are spread across failure domains.
- Next up is **Scheduling constraints**, which brings selectors, affinity, taints, priority and spread together so you can reason about how they combine.
