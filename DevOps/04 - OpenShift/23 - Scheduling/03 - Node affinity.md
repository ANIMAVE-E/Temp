# Node affinity

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-affinity

Samar was an SRE at a logistics company in Gurugram that planned routes for about 4,000 delivery riders every morning. A `route-optimizer` Job ran at 1 AM on Red Hat OpenShift Service on AWS (ROSA classic) in the Mumbai region and started 30 pods, each asking for 2 CPU. To save money, Samar had created a machine pool of Spot Instances labelled `capacity-type=spot` and pinned the Job to it with a plain node selector. That cut the batch bill by about ₹90,000 a month.

Then one Tuesday, Spot capacity for that instance type dried up in the region. The spot pool shrank to zero nodes. The 30 optimizer pods sat in `Pending` for 70 minutes while six on demand workers sat half empty, because the node selector said spot and only spot. Routes reached the riders 45 minutes late, and the morning dispatch in three cities slipped. Samar did not want to give up the savings. What was needed was a rule that said *prefer spot, but run anywhere sensible if spot is gone*. A node selector cannot say that. Node affinity can.

![Map of this topic. A black header node reads Node affinity and points to six parts. What it is, label rules with operators. Operators and logic, In, NotIn, Exists and Gt. Checking placement, where pods landed. Required or preferred, hard or soft. A real spec, spot first then fall back. Interview questions, what they really ask.](../images/openshift-node-affinity/1796032594099-888026790.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Affinity Is

> 💡 **In one line**
> 
> Node affinity is a set of rules in the pod spec that match node labels using operators like In, NotIn and Exists, and each rule is either required, so the pod runs only on matching nodes, or preferred, so matching nodes simply score higher.

It lives under `spec.affinity.nodeAffinity`. Think of it as the grown up version of `nodeSelector`. A node selector can only say "this label must equal this value". Node affinity can say "one of these values", "anything except these", "the label must exist", "a number greater than five", and most importantly, "I would like this, but it is not a deal breaker".

OpenShift uses the upstream Kubernetes scheduler, so node affinity works the same on OpenShift Container Platform, ROSA, ARO and OpenShift Dedicated. You write it in the same YAML you already use for Deployments, StatefulSets and Jobs.

---

## 2. Required and Preferred Rules

The field names are long, but they say exactly what they do.

- **requiredDuringSchedulingIgnoredDuringExecution:** a hard rule. Nodes that do not match are filtered out. If none match, the pod stays Pending.
- **preferredDuringSchedulingIgnoredDuringExecution:** a soft rule. Each preference has a `weight` from 1 to 100. Matching nodes get that weight added to their score, but nodes that do not match are still allowed.
- **IgnoredDuringExecution:** the part both share. If a node's labels change after a pod is running, the pod is not evicted. Rules are only checked when the pod is scheduled.

![How node affinity is applied, in two rows. Top row from left to right: a new pod that has node affinity. Required rules filter out nodes, highlighted in yellow. Nodes left, all of which pass the required rules. Bottom row: in grey, no node left, the pod stays Pending, reached from the required rules. Preferred weights add to the node score, in yellow, reached from the nodes left. Highest total wins and the pod is bound, shown in black.](../images/openshift-node-affinity/1796032595429-775437346.png)

*Required rules act in the filter stage. Preferred rules only change scores.*

A preferred rule is one input among many. Free resources, spreading and image locality also add points, so a preferred node can occasionally lose to another node with a much better overall score. If something must happen every time, it belongs in the required section.

---

## 3. Operators and Logic

| Operator | Meaning | Example |
|---|---|---|
| In | Label value is one of the listed values | zone In ap-south-1a, ap-south-1b |
| NotIn | Label value is none of the listed values, or the label is missing | instance-type NotIn t3.medium |
| Exists | Label key is present, any value | gpu Exists |
| DoesNotExist | Label key is absent | node-role.kubernetes.io/infra DoesNotExist |
| Gt | Label value, read as an integer, is greater | cpu-generation Gt 5 |
| Lt | Label value, read as an integer, is smaller | disk-gb Lt 500 |

The nesting decides how rules combine, and this is where most mistakes happen.

- **Between nodeSelectorTerms:** OR. A node needs to satisfy any one term.
- **Inside one term's matchExpressions:** AND. A node must satisfy every expression in that term.
- **With a nodeSelector as well:** AND. If a pod has both, a node must satisfy both.

```yaml
nodeSelectorTerms:
  - matchExpressions:
      - key: node.kubernetes.io/instance-type
        operator: In
        values:
          - c6i.2xlarge
          - c6i.4xlarge
      - key: topology.kubernetes.io/zone
        operator: NotIn
        values:
          - ap-south-1c
  - matchExpressions:
      - key: cpu-generation
        operator: Gt
        values:
          - "6"
```

*Read it as: (a c6i node AND not in zone 1c) OR (any node with cpu-generation above 6). Gt and Lt take exactly one value.*

---

## 4. A Real Spec: Spot First, Fall Back Safely

Here is the Job Samar ended up with. The required part keeps the pods on x86 nodes and away from infra nodes. The preferred part pulls them towards spot nodes, with a smaller nudge towards one zone where the routing database runs.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: route-optimizer
  namespace: routing
spec:
  parallelism: 30
  completions: 30
  backoffLimit: 4
  template:
    spec:
      restartPolicy: Never
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
              - matchExpressions:
                  - key: kubernetes.io/arch
                    operator: In
                    values:
                      - amd64
                  - key: node-role.kubernetes.io/infra
                    operator: DoesNotExist
          preferredDuringSchedulingIgnoredDuringExecution:
            - weight: 80
              preference:
                matchExpressions:
                  - key: capacity-type
                    operator: In
                    values:
                      - spot
            - weight: 20
              preference:
                matchExpressions:
                  - key: topology.kubernetes.io/zone
                    operator: In
                    values:
                      - ap-south-1a
      containers:
        - name: optimizer
          image: quay.io/routeco/route-optimizer:3.8.2
          resources:
            requests:
              cpu: "2"
              memory: 4Gi
```

*The old nodeSelector is gone. Keeping it would have kept the hard spot only rule.*

- **weight: 80 for spot:** a strong pull. Spot nodes with room almost always win.
- **weight: 20 for the zone:** a tie breaker between nodes that are otherwise similar.
- **DoesNotExist on infra:** keeps batch work off nodes meant for the router, registry and monitoring.

The spot pool itself was created on ROSA with a label, so every node in it carries `capacity-type=spot` from birth:

```bash
rosa create machinepool --cluster=routing-prod --name=spot-batch --instance-type=c6i.2xlarge --replicas=3 --use-spot-instances --labels=capacity-type=spot
```

---

## 5. Checking Where Pods Landed

First, see the labels your rules depend on. On Samar's cluster the output looked like this; yours will differ.

```bash
oc get nodes -l node-role.kubernetes.io/worker -L capacity-type -L topology.kubernetes.io/zone
```

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION            CAPACITY-TYPE   ZONE
ip-10-0-140-12.ap-south-1.compute.internal   Ready    worker   2d    v1.29.10+67d3387   spot            ap-south-1a
ip-10-0-151-87.ap-south-1.compute.internal   Ready    worker   2d    v1.29.10+67d3387   spot            ap-south-1b
ip-10-0-133-20.ap-south-1.compute.internal   Ready    worker   88d   v1.29.10+67d3387                   ap-south-1a
ip-10-0-158-43.ap-south-1.compute.internal   Ready    worker   88d   v1.29.10+67d3387                   ap-south-1b
ip-10-0-166-5.ap-south-1.compute.internal    Ready    worker   88d   v1.29.10+67d3387                   ap-south-1c
ip-10-0-171-61.ap-south-1.compute.internal   Ready    worker   88d   v1.29.10+67d3387                   ap-south-1c
```

Then count pods per node. On a night when only two spot nodes were available, each with room for three optimizer pods, the result looked like this:

```bash
oc get pods -n routing -l job-name=route-optimizer -o custom-columns=NODE:.spec.nodeName --no-headers | sort | uniq -c
```

```plaintext
      6 ip-10-0-133-20.ap-south-1.compute.internal
      3 ip-10-0-140-12.ap-south-1.compute.internal
      3 ip-10-0-151-87.ap-south-1.compute.internal
      6 ip-10-0-158-43.ap-south-1.compute.internal
      6 ip-10-0-166-5.ap-south-1.compute.internal
      6 ip-10-0-171-61.ap-south-1.compute.internal
```

Spot nodes filled first, and the other 24 pods spread over the on demand workers instead of waiting. Compare that with the event from the bad night, when the old node selector was still in place:

```plaintext
Warning  FailedScheduling  12m  default-scheduler  0/12 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/infra: }, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 node(s) didn't match Pod's node affinity/selector. preemption: 0/12 nodes are available: 12 Preemption is not helpful for scheduling.
```

> **Note**
> 
> The same text, didn't match Pod's node affinity/selector, appears for both nodeSelector and required node affinity. When you see it, check both fields in the pod spec.

---

## 6. Node Affinity Compared With Its Neighbours

|  | nodeSelector | Node affinity | Taints and tolerations |
|---|---|---|---|
| Set on | Pod | Pod | Taint on node, toleration on pod |
| Matching | Exact label values only | In, NotIn, Exists, DoesNotExist, Gt, Lt | Key, value and effect |
| Soft option | No | Yes, preferred with weights | PreferNoSchedule effect |
| Direction | Pulls pod to nodes | Pulls or pushes pod by labels | Pushes other pods away |
| Best for | Simple pinning | Choices, exclusions, fallbacks | Reserving nodes |

One OpenShift detail is easy to miss. If an admin sets the cluster scheduler profile to `NoScoring`, scoring plugins are switched off, so **preferred** node affinity stops having any effect. Required rules still work, because they run in the filter stage.

---

## 7. Samar's Night, Replayed Properly

![The new placement logic in two rows. Top row from left to right: the Job starts 30 optimizer pods. Required check, amd64 and not infra, highlighted in yellow. Is a spot node free, with a weight 80 bonus, also yellow. Bottom row shows two outcomes. Yes, the pod goes to a spot node, the cheapest capacity, shown in black. No, it falls back to an on demand worker with no Pending.](../images/openshift-node-affinity/1796032596779-129225733.png)

*Spot when it exists, on demand when it does not, and never stuck.*

1. **Read the event:** `oc describe pod` showed every worker failing the selector, and `rosa list machinepools --cluster=routing-prod` showed the spot pool at zero.
2. **Unblock tonight:** remove the nodeSelector from the Job template and let the remaining pods start on on demand workers.
3. **Write the real intent:** required affinity for amd64 and not infra, preferred weight 80 for spot.
4. **Test the fallback:** scale the spot pool to 0 in a quiet hour with `rosa edit machinepool --cluster=routing-prod --replicas=0 spot-batch` and run the Job; confirm no pod is Pending.
5. **Test the preference:** scale spot back to 3 and confirm spot nodes fill first with the uniq count command.
6. **Watch cost:** check the monthly bill split between spot and on demand in AWS Cost Explorer.

Over the next month, the Job ran on spot nodes on 27 of 30 nights and fell back cleanly on the other 3. The savings stayed close to ₹85,000 a month, and routes never reached riders late again.

> 💡 **What changed**
> 
> The infrastructure was the same. Samar replaced a rule that said "spot or nothing" with one that said "spot if you can, any safe node if you cannot". Writing the real intent into the scheduler is what node affinity is for.

---

## 8. Common Myths

**✅ Pros**

- Reality: preferred rules add score, they never block a pod from running.
- Reality: running pods stay put when node labels change; rules are checked only at scheduling.
- Reality: separate nodeSelectorTerms are ORed, expressions inside one term are ANDed.
- Reality: NotIn and DoesNotExist let you push pods away from nodes by label.

**❌ Cons**

- Myth: a weight of 100 guarantees the pod lands on that node.
- Myth: relabelling a node moves its pods to the right place.
- Myth: every expression anywhere in the affinity block must match.
- Myth: you need taints to keep a pod away from certain nodes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using required when you mean prefer | Pods go Pending when the ideal nodes vanish | Use preferred with a weight for nice to have rules |
| Splitting AND rules into separate terms | They become OR, and pods land on wrong nodes | Put expressions that must all hold in one term |
| Keeping an old nodeSelector next to affinity | Both must match, so the soft rule never helps | Remove the nodeSelector when you move to affinity |
| Giving Gt or Lt several values | The API rejects the pod spec | Give exactly one integer value as a string |
| Expecting preferred rules under NoScoring | Preferences are silently ignored | Check the Scheduler profile with oc get scheduler cluster -o yaml |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Node affinity vs nodeSelector? | Operators, OR across terms, preferred rules with weights; selector is exact and hard |
| What does IgnoredDuringExecution mean? | Rules apply at scheduling only; label changes later do not evict pods |
| How do terms and expressions combine? | Terms are ORed, expressions in one term are ANDed, nodeSelector is ANDed with all of it |
| Does weight 100 guarantee placement? | No, it adds score; other plugins also score; use required for guarantees |
| How would you run batch on spot with a fallback? | Preferred affinity for the spot label, required only for true must haves |

#### A weak answer and a strong one

> Node affinity is like node selector but more advanced, and it lets you pick nodes for a pod.

> Node affinity matches node labels with operators like In, NotIn and Exists. Required rules filter nodes, so no match means Pending. Preferred rules add a weight from 1 to 100 to a node's score, so they guide placement without blocking it. Terms are ORed and expressions inside a term are ANDed. I used preferred affinity with weight 80 to run a nightly Job on spot nodes, and it fell back to on demand workers when spot capacity ran out.

The strong answer separates filter from score, gets the logic right and shows a real tradeoff between cost and reliability.

---

## 11. Try This Today

About 20 minutes on OpenShift Local, which is free with a Red Hat developer account. You need cluster admin to label the node.

- **Label the node:** `oc label node crc tier=gold`. Check the node name first with `oc get nodes`.
- **Write a required rule:** create a Deployment with required affinity `tier In [silver]`. Its pod stays Pending; read the event with `oc describe pod`.
- **Switch to preferred:** move the same expression under preferred with weight 50. The pod now runs, because a preference never blocks.
- **Try the logic:** add a second nodeSelectorTerm with `tier In [gold]` under required, and confirm the pod runs, because terms are ORed.
- **Test IgnoredDuringExecution:** run `oc label node crc tier-` and confirm the running pod is not evicted.

---

## 12. Key Takeaways

- Node affinity matches node labels with In, NotIn, Exists, DoesNotExist, Gt and Lt.
- Required rules filter nodes and can leave pods Pending; preferred rules only add weighted score.
- nodeSelectorTerms are ORed, matchExpressions inside a term are ANDed, and a nodeSelector is ANDed with both.
- IgnoredDuringExecution means label changes never evict running pods.
- Prefer, do not require, anything that can disappear, such as spot capacity.
- Next up is **Pod affinity**, which places pods based on the other pods already running on a node, not on the node's own labels.
