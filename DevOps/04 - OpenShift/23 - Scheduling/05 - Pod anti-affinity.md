# Pod anti-affinity

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-anti-affinity

Kartik was a site reliability engineer at a UPI payments startup in Gurugram. The payment gateway ran on an on premises OpenShift 4.16 cluster in a Navi Mumbai data centre: three control plane nodes and six workers spread over three racks. The gateway had three replicas, a readiness probe, a Horizontal Pod Autoscaler and a neat Grafana dashboard. On paper it was highly available.

On the first of the month, salary day, at 11:42 AM, the power supply on worker-04 failed. The dashboard went red for every replica at once. All three gateway pods had been running on that one node, because after a node replacement the week before it was the emptiest machine and the scheduler kept choosing it. The node was marked unreachable within a minute, but the pods were only evicted and recreated elsewhere after the default five minute toleration ran out. About 18,000 UPI requests failed in six minutes. Three replicas on one node is really one replica with extra steps. Pod anti-affinity is how Kartik made sure it never happened again.

![Map of this topic. A black header node, Pod anti-affinity, points to a dashed box with six parts in two rows. Top row: What it is, keep pods apart; Hard and soft, node and rack rules; Writing the YAML, self matching selector. Bottom row: Rollout traps, surge and Pending; At work, Kartik's salary day; Interview questions, what they ask.](../images/openshift-pod-anti-affinity/1796032365486-78686413.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Anti-affinity Actually Is

> 💡 **In one line**
> 
> Pod anti-affinity is a scheduling rule that tells OpenShift not to place a pod in a topology domain, such as a node or a zone, where pods with certain labels are already running.

It uses exactly the same building blocks as pod affinity: a `labelSelector`, a `topologyKey` and the required or preferred strength. The only difference is the meaning. Affinity says "go where they are". Anti-affinity says "stay away from where they are".

The most common use is the selector matching the pod's *own* label. Every replica of the payment gateway avoids nodes that already run a payment gateway replica, so replicas end up spread out. The second use is keeping two noisy workloads apart, for example a database and a batch job that both hammer the same disk.

---

## 2. Hard and Soft Rules

| Rule | Behaviour | Good fit |
|---|---|---|
| requiredDuringSchedulingIgnoredDuringExecution | A filter. Nodes that break it are never used; extra pods stay Pending | Critical services with fewer replicas than nodes |
| preferredDuringSchedulingIgnoredDuringExecution | A score with weight 1 to 100. The scheduler avoids crowding but still places pods | Wider domains like zones or racks, and services that may scale past the node count |

- **Symmetry:** a required anti-affinity rule also protects itself. If a running pod says "no app=batch near me", the scheduler will not put a new batch pod on that node either, even though the batch pod has no rule of its own.
- **IgnoredDuringExecution:** pods that were scheduled before the rule existed are not evicted. Only new pods follow the rule.
- **Performance:** like pod affinity, it is costly in clusters with several hundred nodes, so keep selectors tight.

The usual production pattern is a hard rule at node level and a soft rule at zone or rack level.

---

## 3. How the Scheduler Applies a Node Level Rule

![Decision flow from top to bottom. A new replica labelled app=payment-gateway goes to Check each node, is a replica already there, highlighted yellow. If yes, the node is filtered out, shown grey. If no, the node stays a candidate. Candidates lead to Bind, one replica per node, the black outcome.](../images/openshift-pod-anti-affinity/1796032366144-375218788.png)

*With a required hostname rule, a node that already runs a replica is never a candidate.*

For each node, the scheduler looks at the pods in that node's topology domain. With `topologyKey: kubernetes.io/hostname` the domain is the node itself. With `topology.kubernetes.io/zone` the domain is every node in that zone, so one replica in a zone blocks the whole zone for a required rule.

That second point surprises people. A required zone rule on a cluster with three zones allows at most three replicas in total, however many nodes you have.

---

## 4. Writing Pod Anti-affinity on OpenShift

On cloud clusters the zone label is set for you. Kartik's cluster was bare metal, so the racks first had to become topology domains. Labels are the only change on the nodes:

```bash
oc label node worker-01 worker-02 topology.kubernetes.io/zone=rack-a
oc label node worker-03 worker-04 topology.kubernetes.io/zone=rack-b
oc label node worker-05 worker-06 topology.kubernetes.io/zone=rack-c
oc get nodes -l node-role.kubernetes.io/worker -L topology.kubernetes.io/zone
```

*On bare metal you choose the domains. Using the well known zone label keeps other tools working.*

```plaintext
NAME        STATUS   ROLES    AGE    VERSION            ZONE
worker-01   Ready    worker   212d   v1.29.10+67d3387   rack-a
worker-02   Ready    worker   212d   v1.29.10+67d3387   rack-a
worker-03   Ready    worker   212d   v1.29.10+67d3387   rack-b
worker-04   Ready    worker   6d     v1.29.10+67d3387   rack-b
worker-05   Ready    worker   212d   v1.29.10+67d3387   rack-c
worker-06   Ready    worker   212d   v1.29.10+67d3387   rack-c
```

Then the Deployment gets both rules: never two replicas on one node, and try hard to keep them in different racks.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment-gateway
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payment-gateway
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: payment-gateway
    spec:
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: payment-gateway
              topologyKey: kubernetes.io/hostname
          preferredDuringSchedulingIgnoredDuringExecution:
            - weight: 100
              podAffinityTerm:
                labelSelector:
                  matchLabels:
                    app: payment-gateway
                topologyKey: topology.kubernetes.io/zone
      containers:
        - name: payment-gateway
          image: quay.io/example/payment-gateway:3.8.0
          ports:
            - containerPort: 8443
          resources:
            requests:
              cpu: "1"
              memory: 1Gi
```

*The selector matches the pod's own label. The hard rule uses hostname; the soft rule uses the rack label.*

- **labelSelector:** must match the template labels exactly, or the rule matches nothing and silently does nothing.
- **maxSurge: 1 with maxUnavailable: 0:** works here because six workers leave room for a fourth pod during a rollout. The next section shows when it does not.
- **Checking it:** `oc get pods -n payments -l app=payment-gateway -o wide` should show three different nodes.

```plaintext
NAME                               READY   STATUS    RESTARTS   AGE   IP            NODE        NOMINATED NODE   READINESS GATES
payment-gateway-5f7c9d6b8d-4lq2k   1/1     Running   0          3m    10.128.2.41   worker-01   <none>           <none>
payment-gateway-5f7c9d6b8d-9xw7c   1/1     Running   0          3m    10.131.0.18   worker-03   <none>           <none>
payment-gateway-5f7c9d6b8d-tz5mh   1/1     Running   0          3m    10.129.2.77   worker-05   <none>           <none>
```

> **Note**
> 
> OpenShift uses this pattern for its own components. The default ingress router pods, for example, are kept on separate nodes, which is why a cluster with a single worker can show a router pod stuck in Pending.

---

## 5. Rollout and Scaling Traps

Required anti-affinity caps how many pods can exist at once. Two situations hit teams again and again.

#### More replicas than eligible nodes

During a sale, someone scaled the gateway to 7 replicas on 6 workers. Six pods ran; the seventh did this:

```bash
oc get events -n payments --field-selector reason=FailedScheduling
```

```plaintext
LAST SEEN   TYPE      REASON             OBJECT                                 MESSAGE
47s         Warning   FailedScheduling   pod/payment-gateway-5f7c9d6b8d-hn2rd   0/9 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 node(s) didn't match pod anti-affinity rules. preemption: 0/9 nodes are available: 9 Preemption is not helpful for scheduling.
```

#### A rolling update that cannot move

Picture a smaller staging cluster with exactly three workers and three replicas under a required hostname rule, using the default strategy of 25 percent surge and 25 percent unavailable. Surge rounds up to 1, so a new pod is created, but every node already has a replica, so it stays Pending. Unavailable rounds down to 0, so no old pod is removed to make room. The rollout waits until it hits its progress deadline.

```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 0
    maxUnavailable: 1
```

*When replicas equal eligible nodes, replace pods one at a time instead of surging.*

> 💡 **Anti-affinity is not a PodDisruptionBudget**
> 
> Anti-affinity limits the damage of an unplanned failure, like a dead power supply. A PodDisruptionBudget limits planned disruption, like a node drain during an OpenShift upgrade. Kartik added both: anti-affinity to spread the replicas and a PDB with minAvailable 2 so drains never take out two at once.

---

## 6. Anti-affinity Compared With Topology Spread

| Question | Required anti-affinity | Preferred anti-affinity | Topology spread constraints |
|---|---|---|---|
| Max pods per domain | One matching pod per domain | No hard cap | Set by maxSkew, for example a difference of 1 |
| Scaling past the domain count | Extra pods stay Pending | Pods crowd in, with a score penalty | Pods keep spreading evenly |
| Best for | Small, critical replica sets | Soft spreading over zones or racks | Large replica counts spread evenly |
| Keeps apart different apps | Yes | Yes | Not its job; it balances one set of pods |

Topology spread gets its own topic later in this module. A good rule of thumb: anti-affinity for "never together", topology spread for "evenly balanced".

---

## 7. Kartik's Salary Day, Fixed Properly

1. **Find the risk:** list every Deployment with 2 or more replicas and check which ones have all pods on one node.
2. **Label the racks:** set `topology.kubernetes.io/zone` to rack-a, rack-b and rack-c on the six workers.
3. **Add the rules:** required hostname anti-affinity plus preferred rack anti-affinity with weight 100.
4. **Fix the strategy:** keep `maxSurge: 1, maxUnavailable: 0` in production, and use `maxSurge: 0, maxUnavailable: 1` in the three node staging cluster.
5. **Add a PDB:** `minAvailable: 2` for the gateway.
6. **Test it:** drain one worker during a quiet hour and watch the gateway keep serving.

![Two columns compared. Left column: Anti-affinity, one replica per rack, in yellow; then One node fails, one replica gone; then Still serving, 2 of 3 replicas up, the black outcome. Right column: No rule, 3 replicas on worker-04, in grey; then worker-04 fails, every replica gone; then Full outage, about 6 minutes, in grey.](../images/openshift-pod-anti-affinity/1796032366696-187617452.png)

*Same failure, very different result.*

Two months later a top of rack switch in rack-b failed during the evening peak. One gateway replica went with it. The other two absorbed the traffic, the HPA added a pod on a rack-c node, and the failed request count was zero. The incident review took ten minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: replicas can all land on one node unless a rule or spread constraint stops them.
- Reality: a required zone rule allows only one pod per zone in total.
- Reality: existing pods stay put; only new pods follow a new rule.
- Reality: anti-affinity handles failures; drains need a PodDisruptionBudget too.

**❌ Cons**

- Myth: the scheduler always spreads replicas on its own.
- Myth: a zone rule just means "prefer different zones".
- Myth: adding the rule immediately reshuffles running pods.
- Myth: with anti-affinity, upgrades can never take down two replicas.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Required rule with replicas above node count | Extra pods stay Pending forever | Use preferred, or keep replicas at or below eligible nodes |
| Default surge with replicas equal to nodes | Rollout hangs until the progress deadline | Set maxSurge 0 and maxUnavailable 1 |
| Required rule on topology.kubernetes.io/zone | Only one pod per zone can ever run | Use preferred for zones, required for hostname |
| Selector label differs from template label | The rule never matches; pods still crowd | Copy the label from the template and verify with -o wide |
| Bare metal nodes without zone labels | Zone rules have nothing to work with | Label racks or rooms as zones first |

---

## 10. Interview Questions on This Topic

Expect at least one scheduling question in any OpenShift or Kubernetes interview, often framed as "how do you make this service highly available?"

| Question | What a strong answer includes |
|---|---|
| What is pod anti-affinity? | Keeps pods out of domains where matching pods run, using labelSelector and topologyKey |
| Required or preferred for zones? | Usually preferred, because required allows one pod per zone |
| Why is my rollout stuck? | Surge pod Pending under required anti-affinity; switch to maxSurge 0 |
| Anti-affinity vs topology spread? | Never together versus evenly balanced with maxSkew |
| Does it replace a PDB? | No; it covers unplanned failures, a PDB covers drains |

#### A weak answer and a strong one

> I would just run three replicas so if one fails the others keep working.

> Replicas alone are not enough, because the scheduler can put all three on one node. I add required pod anti-affinity on kubernetes.io/hostname with a selector matching the app's own label, and preferred anti-affinity on topology.kubernetes.io/zone. I add a PodDisruptionBudget for drains, and if replicas equal the node count I set maxSurge 0 so rollouts do not hang. After we lost a node with all three payment pods on it, this setup turned the next hardware failure into a non event.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox, which runs on a shared multi node cluster. It takes about 20 minutes.

- **Deploy:** a Deployment named `spread-test` with 3 replicas of `registry.access.redhat.com/ubi9/ubi-minimal` running `sleep infinity`.
- **Look:** run `oc get pods -o wide` and note whether any two replicas share a node.
- **Add the rule:** required anti-affinity on `app=spread-test` with `topologyKey: kubernetes.io/hostname`, then check that all NODE values differ.
- **Trigger the trap:** change the image tag with the default strategy and watch `oc rollout status`. On a large cluster it should pass; explain why it would hang on three nodes.
- **Compare:** swap the rule for preferred with weight 100, scale to 10 replicas and see how the pods are placed.

---

## 12. Key Takeaways

- Pod anti-affinity keeps a pod out of any domain where pods matching its selector already run.
- A selector that matches the pod's own label is the standard way to spread replicas.
- Use required on hostname and preferred on zone; a required zone rule allows one pod per zone.
- Required rules cap pod counts, so watch scaling and set maxSurge 0 when replicas equal nodes.
- Pair anti-affinity with a PodDisruptionBudget, because one covers failures and the other covers drains.
- Next up is **Taints**, which works from the node side, letting a node repel every pod that does not explicitly tolerate it.
