# Anti-affinity

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-anti-affinity

Kartik was an SRE at a food delivery startup in Hyderabad. The company ran its backend on Red Hat OpenShift Service on AWS in the Mumbai region, with six worker nodes. The `order-service` Deployment had four replicas, and everyone felt safe about it. Four copies of anything sounds highly available.

At 8:40 PM on a Friday, right in the dinner rush, the EC2 instance behind one worker node failed a hardware check and stopped. That alone should have been a small event. But when Kartik ran `oc get pods -o wide`, three of the four order pods had been running on that one node. The last pod took the full load, its CPU hit the limit, readiness checks started failing, and for 12 minutes about 6,500 orders failed at checkout. The scheduler had placed the pods wherever it scored best, and nothing told it that copies of the same app should live apart. That missing instruction is called anti-affinity.

![Map of this topic. A black header node reads Anti-affinity and points to six parts. What it is, keep pods apart. Related rules, node, pod and spread. Scheduler logic, filter then score. Required or preferred, hard or soft. The rollout trap, surge pod stuck. Interview questions, what they really ask.](../images/openshift-anti-affinity/1796029089912-65320831.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Anti-Affinity Actually Is

> 💡 **In one line**
> 
> Pod anti-affinity is a scheduling rule that tells OpenShift to keep a pod away from nodes, or zones, that already run pods with certain labels, usually other replicas of the same app.

It lives in the pod template under `spec.affinity.podAntiAffinity`. Each rule has two parts: a **label selector** that says which pods to stay away from, and a **topologyKey** that says what "away" means. With `kubernetes.io/hostname` it means a different node. With `topology.kubernetes.io/zone` it means a different availability zone.

The OpenShift scheduler is the standard Kubernetes scheduler, so these rules work the same on OpenShift Container Platform, ROSA, ARO and OpenShift Dedicated. Nothing extra needs to be installed.

---

## 2. The Family of Placement Rules

Anti-affinity is one of four related tools. Knowing which one fits saves a lot of confusion.

| Rule | Field | What it says | Typical use |
|---|---|---|---|
| Node affinity | affinity.nodeAffinity | Run only on nodes with these labels | GPU nodes, a dedicated infra pool |
| Pod affinity | affinity.podAffinity | Run near pods with these labels | App next to its cache to cut latency |
| Pod anti-affinity | affinity.podAntiAffinity | Stay away from pods with these labels | Spread replicas so one node failure cannot take them all |
| Topology spread constraints | topologySpreadConstraints | Keep counts even across nodes or zones, within maxSkew | Many replicas spread evenly over a few nodes |

Anti-affinity is a yes or no rule per node: either the node already has a matching pod or it does not. Topology spread constraints count pods and balance them. For a handful of replicas, anti-affinity is simple and clear. For dozens of replicas on a few nodes, spread constraints are the better fit.

---

## 3. How the Scheduler Uses It

Every new pod goes through two phases inside the scheduler. Anti-affinity can take part in both.

![Scheduler flow in two rows. Top row from left to right: a new pod that needs a node. Filter, using required rules, highlighted in yellow. Score, using preferred rules, also yellow. Bottom row shows two outcomes side by side. Best node wins and the pod is bound there, shown in black. No node passes and the pod stays Pending, shown in grey.](../images/openshift-anti-affinity/1796029090717-961410428.png)

*Required rules remove nodes. Preferred rules only change the ranking.*

- **Filter:** a *required* anti-affinity rule removes every node that already runs a matching pod. If no node is left, the pod stays Pending.
- **Score:** a *preferred* rule lowers the score of nodes that already run a matching pod, by its weight from 1 to 100. Other scores, such as free CPU, still count.
- **IgnoredDuringExecution:** both kinds end with this phrase. The rule is checked only when the pod is placed. If labels change later, running pods are not moved.

---

## 4. Required and Preferred Rules in YAML

#### Required: a hard rule

This is the version Kartik applied first. No two order pods may share a node.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
  namespace: orders
spec:
  replicas: 4
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: order-service
              topologyKey: kubernetes.io/hostname
      containers:
        - name: order-service
          image: image-registry.openshift-image-registry.svc:5000/orders/order-service:2.14.0
          ports:
            - containerPort: 8080
```

*The pod selects its own label, so replicas repel each other.*

```bash
oc apply -f order-service.yaml
oc get pods -n orders -l app=order-service -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName,STATUS:.status.phase
```

On a ROSA cluster in ap-south-1 the output looks like this; pod hashes and node names will differ.

```plaintext
deployment.apps/order-service configured
NAME                             NODE                                         STATUS
order-service-7c9d8f6b4-2xkqp    ip-10-0-141-27.ap-south-1.compute.internal   Running
order-service-7c9d8f6b4-8mwtl    ip-10-0-162-90.ap-south-1.compute.internal   Running
order-service-7c9d8f6b4-fq5zn    ip-10-0-185-12.ap-south-1.compute.internal   Running
order-service-7c9d8f6b4-r7jcd    ip-10-0-133-58.ap-south-1.compute.internal   Running
```

Four pods, four different nodes. Losing any one worker now takes out a quarter of the capacity, not three quarters.

#### Preferred: a soft hint

```yaml
affinity:
  podAntiAffinity:
    preferredDuringSchedulingIgnoredDuringExecution:
      - weight: 100
        podAffinityTerm:
          labelSelector:
            matchLabels:
              app: order-service
          topologyKey: kubernetes.io/hostname
```

*This block goes under spec.template.spec. Note the extra podAffinityTerm level.*

With a preferred rule the scheduler tries hard to spread pods, but if every node already has one, it still places the pod somewhere instead of leaving it Pending. That makes it safer when replicas can outnumber nodes, for example under a HorizontalPodAutoscaler.

|  | Required | Preferred |
|---|---|---|
| Scheduler phase | Filter | Score |
| When no node fits | Pod stays Pending | Pod is placed anyway |
| Guarantee | Strict, never two on one node | Best effort |
| Good for | Small fixed replica counts, quorum members | Autoscaled services, busy clusters |
| Risk | Blocked rollouts and scale ups | Pods can still pile up under pressure |

---

## 5. Choosing the topologyKey

The topologyKey is a node label. Pods with the same value of that label count as being in the same place.

| topologyKey | "Apart" means | Protects against |
|---|---|---|
| kubernetes.io/hostname | Different nodes | One node crash or reboot |
| topology.kubernetes.io/zone | Different availability zones | A whole zone going down |
| topology.kubernetes.io/region | Different regions | Rarely used, clusters usually live in one region |
| A custom label such as rack | Different racks you labelled yourself | A rack power or switch failure on bare metal |

```bash
oc get nodes -L topology.kubernetes.io/zone -l node-role.kubernetes.io/worker
```

```plaintext
NAME                                         STATUS   ROLES    AGE    VERSION    ZONE
ip-10-0-133-58.ap-south-1.compute.internal   Ready    worker   96d    v1.31.6    ap-south-1a
ip-10-0-141-27.ap-south-1.compute.internal   Ready    worker   96d    v1.31.6    ap-south-1a
ip-10-0-162-90.ap-south-1.compute.internal   Ready    worker   96d    v1.31.6    ap-south-1b
ip-10-0-171-44.ap-south-1.compute.internal   Ready    worker   96d    v1.31.6    ap-south-1b
ip-10-0-185-12.ap-south-1.compute.internal   Ready    worker   96d    v1.31.6    ap-south-1c
ip-10-0-190-73.ap-south-1.compute.internal   Ready    worker   96d    v1.31.6    ap-south-1c
```

Check that the label exists before you rely on it. On AWS, Azure and GCP the cloud fills in zone labels for you. On bare metal you usually add them yourself, and a missing label means the rule cannot work as you expect.

---

## 6. The Rolling Update Trap

A week later Kartik copied the same required rule to the `checkout` service in the staging cluster, which had only three workers. The next deployment never finished.

![Rolling update trap in two rows. Top row from left to right: 3 pods on 3 workers with a required rule. A surge pod is added because maxSurge is 1. No free worker, since each has a pod, highlighted in yellow. Bottom row from left to right: the surge pod stays Pending with FailedScheduling. No old pod is removed because maxUnavailable is 0. The rollout is stuck until timeout, shown in black.](../images/openshift-anti-affinity/1796029091487-830235266.png)

*Strict spreading plus default rollout settings can deadlock when replicas equal nodes.*

```bash
oc rollout status deployment/checkout -n shop --timeout=120s
oc describe pod checkout-5f8b9c7d6-wq2lx -n shop | tail -3
```

```plaintext
Waiting for deployment "checkout" rollout to finish: 1 out of 3 new replicas have been updated...
error: timed out waiting for the condition
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  2m4s  default-scheduler  0/6 nodes are available: 3 node(s) didn't match pod anti-affinity rules, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }. preemption: 0/6 nodes are available: 3 No preemption victims found for incoming pod, 3 Preemption is not helpful for scheduling.
```

The default strategy has `maxSurge: 25%` and `maxUnavailable: 25%`. With 3 replicas, surge rounds up to 1 and unavailable rounds down to 0. So the Deployment adds a fourth pod before removing an old one, and that fourth pod has nowhere to go. There are three ways out: switch to a preferred rule, add a worker, or let the rollout remove one pod first.

```yaml
spec:
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 0
      maxUnavailable: 1
```

*Replace one pod at a time in place, so a node is always freed before the new pod needs it.*

> 💡 **Rule of thumb**
> 
> Use required anti-affinity only when you always have more eligible nodes than replicas, with room for a surge pod. Otherwise use preferred, or change the rollout strategy, or both.

---

## 7. Kartik's Fix, Replayed Properly

1. **Find the risk:** list pods with their nodes for every critical Deployment and spot any node holding more than one replica.
2. **Pick the rule:** required on `kubernetes.io/hostname` for order-service, since 4 replicas run on 6 workers.
3. **Use preferred where it scales:** the autoscaled menu API, which can grow to 12 pods, got a weight 100 preferred rule.
4. **Check rollouts:** confirm every Deployment with a required rule has spare nodes or `maxSurge: 0`.
5. **Pair with a PDB:** `maxUnavailable: 1` so node drains still leave three order pods serving.
6. **Test it:** drain one worker in staging and confirm only one replica moves.

Two months later another worker failed during the Sunday lunch rush. One order pod restarted on a spare node in about 40 seconds, the other three kept serving, and the dashboard showed no failed orders at all. Kartik only found out from the alert summary the next morning.

---

## 8. Common Myths

**✅ Pros**

- Reality: more replicas do not help if the scheduler stacks them on one node.
- Reality: preferred rules are hints and can be outweighed by other scores.
- Reality: changing labels later does not move running pods; only new placements follow the rule.
- Reality: node spread does not mean zone spread; that needs the zone topologyKey.

**❌ Cons**

- Myth: four replicas are automatically highly available.
- Myth: a preferred rule guarantees one pod per node.
- Myth: editing the rule instantly rebalances existing pods.
- Myth: pods on different nodes are safe from a zone outage.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Required rule with replicas equal to nodes | Rollouts and scale ups hang with Pending pods | Use preferred or set maxSurge: 0 |
| Selector that does not match the pod's labels | Rule matches nothing and pods still stack | Select the same label the template sets |
| Misspelt topologyKey | Nodes lack the label, so the rule does not spread pods as planned | Check labels with oc get nodes -L |
| Missing podAffinityTerm in a preferred rule | API rejects the Deployment | Nest selector and topologyKey under podAffinityTerm |
| Required anti-affinity on huge clusters | Scheduling slows down noticeably | Prefer topology spread constraints at large scale |

---

## 10. Interview Questions on This Topic

Anti-affinity questions usually come right after "how would you make this service highly available on OpenShift?"

| Question | What a strong answer includes |
|---|---|
| What is pod anti-affinity? | Rule in spec.affinity, label selector plus topologyKey, keeps matching pods apart |
| Required vs preferred? | Filter versus score, Pending versus best effort, weight from 1 to 100 |
| What does topologyKey do? | Node label defining a domain: hostname for nodes, zone for zones |
| Anti-affinity vs topology spread constraints? | Yes or no per domain versus even counts with maxSkew |
| A rollout hangs after adding anti-affinity. Why? | Surge pod has no eligible node; fix with preferred, more nodes or maxSurge: 0 |

#### A weak answer and a strong one

> Anti-affinity makes sure pods run on different nodes so the app is highly available.

> Pod anti-affinity keeps pods away from nodes or zones that already run pods with matching labels, using a label selector and a topologyKey. Required rules filter nodes and can leave pods Pending; preferred rules only lower scores. I use required on hostname for small fixed replica sets, preferred for autoscaled ones, and topology spread for large counts. I once had a three node staging rollout hang because the surge pod had nowhere to go, and fixed it with maxSurge: 0.

The strong answer explains the two parts of a rule, the difference between filter and score, and a real failure the candidate understood.

---

## 11. Try This Today

A single node cluster makes the difference between required and preferred very easy to see. Use OpenShift Local on your laptop, which is free with a Red Hat developer account. Plan for about 30 minutes.

- **Set up:** run `crc setup` and `crc start`, then `oc new-project spread-lab`.
- **Deploy:** apply the required order-service YAML above with the namespace changed to `spread-lab`, replicas set to 2 and the image changed to `registry.access.redhat.com/ubi9/httpd-24`.
- **Look:** one pod is Running and the other stays Pending. Run `oc describe pod` on the Pending one and read the message *1 node(s) didn't match pod anti-affinity rules*.
- **Soften it:** replace the required block with the preferred one and apply again. Both pods now run on the same node, because a hint cannot invent a second node.
- **Clean up:** `oc delete project spread-lab`.

---

## 12. Key Takeaways

- Pod anti-affinity keeps pods away from places that already run pods with matching labels.
- Required rules filter nodes and can leave pods Pending; preferred rules only change scores.
- The topologyKey decides the failure domain: hostname for nodes, zone for zones.
- Required anti-affinity with replicas equal to nodes can freeze rolling updates.
- Pair anti-affinity with a Pod Disruption Budget so both crashes and drains are covered.
- Next up is **Load balancing**, which shows how traffic is shared across those spread out replicas.
