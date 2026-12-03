# Zone-aware deployments

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-zone-aware-deployments

Saanvi was the SRE lead at an edtech company in Hyderabad that streams live classes to school students every evening. Their OpenShift cluster on AWS Hyderabad, region ap-south-2, had just been rebuilt properly: three control plane nodes and nine workers, three in each zone. The team felt safe. At 7 PM on weekdays around 40,000 students joined live classes, and the `live-class-api` Deployment ran 6 replicas, which was exactly what peak load needed.

Then came the first zone drill. Saanvi's team blocked traffic to the ap-south-2a subnets to simulate a zone outage during a quieter Saturday class. Four of the six API pods turned out to be in 2a. For about seven minutes, two pods carried the whole class, CPU sat at 100%, p99 latency climbed to 9 seconds and about 3,100 students dropped out of their session. The workers were spread across zones. The pods were not.

![Map of this topic. At the top is a black header node, Zone-aware deployments, pointing to six parts in a dashed box. Zone aware, replicas in every zone. Hard or soft rules, filter or score. Default spreading, why it is not enough. PDBs and stateful apps, drains and volumes. Spread constraints, maxSkew and topologyKey. And capacity per zone, Saanvi's evening class.](../images/openshift-zone-aware-deployments/1796029224336-159681413.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Zone Aware Means

> 💡 **In one line**
> 
> A zone-aware deployment tells the scheduler to place an application's replicas evenly across availability zones, using the zone label on nodes, and gives each zone enough copies that losing any one zone still leaves enough capacity to serve peak traffic.

The previous topic made sure nodes sit in separate failure domains. This topic makes sure **your pods** do. Two things have to be true at once: the replicas must be spread across zones, and the replica count must be high enough that the surviving zones can carry the load alone.

In OpenShift you do this with plain Kubernetes features: **topology spread constraints** on the pod template, a **PodDisruptionBudget**, storage that binds in the right zone, and per zone autoscaling of workers. No extra operator is needed.

---

## 2. What the Scheduler Does by Default

Kubernetes does spread pods by default, but only as a gentle preference. The built in defaults in the kube-scheduler are equivalent to these two constraints:

```yaml
defaultConstraints:
- maxSkew: 3
  topologyKey: kubernetes.io/hostname
  whenUnsatisfiable: ScheduleAnyway
- maxSkew: 5
  topologyKey: topology.kubernetes.io/zone
  whenUnsatisfiable: ScheduleAnyway
```

*Shown for understanding. On OpenShift you do not edit the scheduler configuration like this; you add constraints to your own workloads.*

`ScheduleAnyway` only adds a scoring preference, and a zone skew of up to 5 is tolerated. Other scores, such as which node has the most free resources, can easily win. That is how Saanvi ended up with this, counted with a small loop:

```bash
for n in $(oc get pods -n classes -l app=live-class-api -o jsonpath='{.items[*].spec.nodeName}'); do
  oc get node "$n" -o jsonpath='{.metadata.labels.topology\.kubernetes\.io/zone}{"\n"}'
done | sort | uniq -c
```

*For each pod, look up its node's zone label, then count per zone.*

```plaintext
      4 ap-south-2a
      2 ap-south-2b
```

Zone ap-south-2c does not even appear, because no pod landed there. The 2a workers were newer and had more free CPU, so they scored higher.

---

## 3. Topology Spread Constraints, Field by Field

Here is the Deployment Saanvi's team shipped after the drill. Replicas went from 6 to 9 for a reason explained in section 6.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: live-class-api
  namespace: classes
spec:
  replicas: 9
  selector:
    matchLabels:
      app: live-class-api
  template:
    metadata:
      labels:
        app: live-class-api
    spec:
      topologySpreadConstraints:
      - maxSkew: 1
        topologyKey: topology.kubernetes.io/zone
        whenUnsatisfiable: DoNotSchedule
        labelSelector:
          matchLabels:
            app: live-class-api
        matchLabelKeys:
        - pod-template-hash
      - maxSkew: 1
        topologyKey: kubernetes.io/hostname
        whenUnsatisfiable: ScheduleAnyway
        labelSelector:
          matchLabels:
            app: live-class-api
      containers:
      - name: api
        image: image-registry.openshift-image-registry.svc:5000/classes/live-class-api:2.14.0
        ports:
        - containerPort: 8080
        resources:
          requests:
            cpu: 500m
            memory: 512Mi
          limits:
            memory: 512Mi
        readinessProbe:
          httpGet:
            path: /healthz
            port: 8080
```

*A hard rule for zones and a soft rule for nodes. Resource requests matter, because the scheduler and autoscaler plan with them.*

| Field | What it means | Value used here |
|---|---|---|
| topologyKey | The node label that defines a domain | topology.kubernetes.io/zone |
| maxSkew | Largest allowed difference between the fullest and emptiest domain | 1 |
| whenUnsatisfiable | DoNotSchedule keeps the pod Pending; ScheduleAnyway only prefers | DoNotSchedule for zones |
| labelSelector | Which pods are counted, usually the app's own pods | app: live-class-api |
| matchLabelKeys | Adds label values from the new pod to the selector, so old and new ReplicaSets are counted separately during a rollout | pod-template-hash |
| minDomains | Minimum number of domains expected; works only with DoNotSchedule | Not used here |

#### How maxSkew is checked

For each candidate zone, the scheduler asks: if this pod went here, would the gap between the busiest zone and the emptiest zone exceed maxSkew? Only zones that keep the gap within the limit are allowed.

![A black node, pod 6 of 6 needs a home with maxSkew 1 on zone, points to three zones side by side. ap-south-2a has 2 pods; placing it there would make 3 versus 1, a skew of 2, rejected. ap-south-2b has 2 pods; same result, skew 2, rejected. ap-south-2c has 1 pod, shown in yellow; placing it there makes 2, 2 and 2, skew 0, allowed. That zone leads to the black result node: scheduled in ap-south-2c and zones stay even.](../images/openshift-zone-aware-deployments/1796029225321-294988999.png)

*The scheduler checks every zone and only allows the ones that keep the skew within the limit.*

---

## 4. Hard or Soft Rules

|  | DoNotSchedule | ScheduleAnyway |
|---|---|---|
| Behaviour | Filter: the pod stays Pending if no zone keeps the skew | Score: the pod lands somewhere, spread is preferred |
| Spread guarantee | Strong | Best effort |
| During a full zone outage | Replacements for the lost zone stay Pending | Replacements pile into surviving zones |
| Good for | User facing services where even spread matters | Batch jobs and spreading across nodes |

The Pending behaviour surprises people. When a whole zone is drained or down, it still counts as a domain with zero pods, so putting a fourth pod into 2b would break maxSkew 1. In Saanvi's drill the event looked like this:

```plaintext
Warning  FailedScheduling  0/12 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 3 node(s) were unschedulable, 6 node(s) didn't match pod topology spread constraints. preemption: 0/12 nodes are available: 12 Preemption is not helpful for scheduling.
```

That is by design. A zone-aware deployment does not rely on replacements during a zone loss. The surviving zones must already hold enough pods, which is why capacity planning in section 6 matters more than the YAML.

---

## 5. PDBs and Stateful Apps

#### A PodDisruptionBudget sized to one zone

Drains during upgrades and drills respect PodDisruptionBudgets. With nine pods and three per zone, a budget of three lets a whole zone be drained while six pods keep serving. A budget of one would stall the drain, because the first evicted pod stays Pending and keeps the budget used up.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: live-class-api
  namespace: classes
spec:
  maxUnavailable: 3
  selector:
    matchLabels:
      app: live-class-api
```

#### Stateful apps and zonal volumes

For a StatefulSet, combine the zone constraint with a storage class that uses `WaitForFirstConsumer`, such as `gp3-csi` on AWS. Each replica is scheduled first, and its volume is then created in that replica's zone.

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: session-cache
  namespace: classes
spec:
  serviceName: session-cache
  replicas: 3
  selector:
    matchLabels:
      app: session-cache
  template:
    metadata:
      labels:
        app: session-cache
    spec:
      topologySpreadConstraints:
      - maxSkew: 1
        topologyKey: topology.kubernetes.io/zone
        whenUnsatisfiable: DoNotSchedule
        labelSelector:
          matchLabels:
            app: session-cache
      containers:
      - name: redis
        image: registry.redhat.io/rhel9/redis-7:latest
        ports:
        - containerPort: 6379
        volumeMounts:
        - name: data
          mountPath: /var/lib/redis/data
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes:
      - ReadWriteOnce
      storageClassName: gp3-csi
      resources:
        requests:
          storage: 10Gi
```

*One replica and one volume per zone. Replication between the instances is still the job of the application or its operator; spreading only places them.*

> **Note**
> 
> Once a StatefulSet replica's volume exists in a zone, that replica can only ever run in that zone. Get the spread right before the first rollout, because fixing it later means moving data.

---

## 6. Capacity Per Zone

Here is the arithmetic Saanvi skipped. Peak needs 6 pods. With three zones, losing one leaves two. For two zones to hold 6 pods, each zone needs 3. So the Deployment runs 9 replicas, 3 per zone. In general, with Z zones and a peak of P pods, run P divided by (Z minus 1) per zone.

The workers have to grow the same way. On AWS each zone has its own MachineSet, so each gets its own MachineAutoscaler, and the ClusterAutoscaler keeps similar groups balanced.

```yaml
apiVersion: autoscaling.openshift.io/v1beta1
kind: MachineAutoscaler
metadata:
  name: worker-ap-south-2a
  namespace: openshift-machine-api
spec:
  minReplicas: 3
  maxReplicas: 6
  scaleTargetRef:
    apiVersion: machine.openshift.io/v1beta1
    kind: MachineSet
    name: learn-prod-4m9qd-worker-ap-south-2a
```

*Create one of these for each zone's MachineSet, 2a, 2b and 2c.*

```yaml
apiVersion: autoscaling.openshift.io/v1
kind: ClusterAutoscaler
metadata:
  name: default
spec:
  balanceSimilarNodeGroups: true
  resourceLimits:
    maxNodesTotal: 24
  scaleDown:
    enabled: true
    delayAfterAdd: 10m
    unneededTime: 5m
```

*The ClusterAutoscaler must be named default. balanceSimilarNodeGroups keeps the zones growing together.*

Do not forget the front door. The default IngressController runs router pods that every route passes through. Giving it three replicas lets each zone hold one router:

```bash
oc patch ingresscontroller/default -n openshift-ingress-operator --type=merge -p '{"spec":{"replicas":3}}'
oc get pods -n openshift-ingress -o wide
```

*Then check that the router pods landed on workers in different zones.*

![Two rows of steps. Top row: peak load needs 6 pods. Lose one zone, so the two left must carry 6. 3 per zone, 9 pods in total, shown in yellow. This leads to the bottom row: a MachineAutoscaler, one per zone. Balanced scaling with balanceSimilarNodeGroups, shown in yellow, makes zones grow together. The final black node: a zone loss, with no peak capacity lost.](../images/openshift-zone-aware-deployments/1796029226433-609463572.png)

*Capacity planning for zones: size each zone so the other two can carry peak, and let workers grow evenly.*

---

## 7. Saanvi's Drill, Replayed

A month later the team ran the same drill, this time with a cordon and drain of every 2a worker during a Saturday class.

1. **Before:** the loop from section 2 showed 3 pods in each of 2a, 2b and 2c.
2. **Cordon the zone:** `oc adm cordon -l topology.kubernetes.io/zone=ap-south-2a,node-role.kubernetes.io/worker`.
3. **Drain it:** the same selector with `oc adm drain`, `--ignore-daemonsets --delete-emptydir-data --timeout=10m`. The PDB of 3 let all three 2a pods go.
4. **Watch:** six pods in 2b and 2c ran at about 61% CPU, and p99 stayed near 240 ms. Three pods sat Pending with the topology spread message, as expected.
5. **Expect the autoscaler:** it may try to add a 2a node for the Pending pods. In a drill that is harmless; in a real outage that machine simply cannot join.
6. **Restore:** `oc adm uncordon` with the same selector, and the three Pending pods scheduled back into 2a within a minute.

```plaintext
      3 ap-south-2a
      3 ap-south-2b
      3 ap-south-2c
```

> 💡 **What changed**
> 
> The cluster was the same. Three extra pods and a few lines of YAML turned a zone loss from 3,100 dropped students into a graph nobody noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: default spreading is a soft score and allows a zone skew of up to 5.
- Reality: spreading places replicas; extra replicas are what keep capacity during a zone loss.
- Reality: replacements may stay Pending under DoNotSchedule, so surviving zones must already be big enough.
- Reality: workers need per zone autoscaling too, or pods have nowhere even to go.

**❌ Cons**

- Myth: Kubernetes already spreads pods evenly across zones.
- Myth: once pods are spread, the app survives a zone loss at full speed.
- Myth: when a zone dies, the lost pods instantly restart in other zones.
- Myth: zone spreading is only a pod setting.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| labelSelector does not match the pod labels | No pods are counted, so nothing is spread | Copy the selector from the pod template labels |
| Replicas not a multiple of the zone count | One zone always holds fewer pods | Use 3, 6, 9 for three zones |
| PDB of 1 with a hard zone rule | Zone drains stall after the first eviction | Size the budget to one zone's pods |
| Sizing replicas for peak only | A zone loss leaves too little capacity | Run peak divided by surviving zones, per zone |
| Spreading on hostname only | All nodes used may still be in one zone | Add a zone constraint as well |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you spread replicas across zones? | topologySpreadConstraints with topologyKey zone, maxSkew and a matching labelSelector |
| DoNotSchedule or ScheduleAnyway? | Filter versus score, and what happens during a zone outage |
| Why might pods stay Pending after a zone drain? | The empty zone still counts, so maxSkew blocks other zones |
| How many replicas for a peak of 6 in 3 zones? | 9, so two zones can carry peak |
| How do StatefulSets stay zone aware? | Zone constraint plus WaitForFirstConsumer storage, one volume per zone |

#### A weak answer and a strong one

> I would use pod anti-affinity so pods are on different nodes, and Kubernetes handles the zones.

> I add a topology spread constraint on topology.kubernetes.io/zone with maxSkew 1 and DoNotSchedule, plus a soft one on hostname. Then I size replicas so two zones can carry peak, so 9 for a peak of 6, with a PDB of one zone's worth and a MachineAutoscaler per zone. I prove it with a drain drill, because during a zone loss the lost replicas may stay Pending by design.

The strong answer covers placement, capacity and testing, and shows the candidate understands the Pending trade-off.

---

## 11. Try This Today

Reuse the free kind cluster from the previous topic, with three workers labelled zone-a, zone-b and zone-c.

- **Deploy:** apply the Deployment from section 3 with 6 replicas, the `nginx:1.27` image, port 80 and the readiness probe removed, and count pods per zone with `kubectl get pods -o wide` and `kubectl get nodes -L topology.kubernetes.io/zone`.
- **Break the rule:** change the labelSelector to a label the pods do not have, roll out again and see the spread drift.
- **Drain a zone:** `kubectl drain zones-worker --ignore-daemonsets` and watch two pods go Pending with the topology spread message.
- **Switch to soft:** change whenUnsatisfiable to ScheduleAnyway and repeat. The pods now pile into the other zones.

---

## 12. Key Takeaways

- Default spreading is only a soft preference; add your own zone constraint.
- maxSkew 1 on topology.kubernetes.io/zone with a matching labelSelector keeps zones even.
- DoNotSchedule can leave replacements Pending during a zone loss, by design.
- Size each zone so the surviving zones carry peak, and size the PDB to one zone's pods.
- Use WaitForFirstConsumer storage and per zone MachineAutoscalers so volumes and workers follow the spread.
- Next up is **Disaster recovery**, which covers what to do when a failure is bigger than any zone and the cluster itself has to be brought back.
