# Scaling Strategies

*Kubernetes › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-scaling-strategies

Advik ran the platform team at a ticket booking startup in Pune. A big concert pre sale was set for 12:00 noon, and the team had an HPA on the booking API: minimum 6 Pods, maximum 120, scale out at 70% CPU. At 12:00 about 1.2 lakh people opened the app within five minutes. The HPA did react, but the new Pods sat in `Pending` for almost 4 minutes while fresh EC2 nodes booted. For those 4 minutes the 6 old Pods returned errors to half the users.

It got worse after the sale. The payment confirmation workers were fixed at 5 replicas, and their SQS queue backed up to 42,000 messages, so confirmation emails arrived 35 minutes late and support got 900 angry calls. Then the monthly bill arrived: ₹9.4 lakh, because every booking Pod requested 2 CPUs and the 28 nodes sat mostly idle outside sale hours. One autoscaler was not the problem. Having no strategy was.

![Map of this topic. A black header node, Scaling Strategies, points to a dashed box of six parts. Four dimensions: pods, size, nodes and time. Events and schedules: KEDA queues and cron. Tuning the HPA: behavior and windows. The node layer: autoscaler and headroom. Right sizing: VPA recommendations. Interview questions: what they really ask.](../images/kubernetes-scaling-strategies/1796029422865-121321185.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Scaling Strategy Is

> 💡 **In one line**
> 
> A scaling strategy is the deliberate combination of what you scale (Pod count, Pod size, node count), which signal triggers it (CPU, memory, queue length, time of day) and how fast it moves up and down, chosen to match how your workload's traffic actually behaves.

Kubernetes gives you several autoscalers, and each one answers a different question. The HPA answers "how many Pods?". The VPA answers "how big should each Pod be?". The Cluster Autoscaler or Karpenter answers "how many nodes?". KEDA answers "what if the signal is a queue or a clock?". A strategy decides which of these you use for each workload and how they hand off to each other.

> Autoscaling is not a feature you switch on. It is a design decision you make per workload.

---

## 2. The Four Dimensions of Scaling

| Dimension | Tool | Signal | Typical reaction time | Best for |
|---|---|---|---|---|
| Pod count | HorizontalPodAutoscaler | CPU, memory, custom metrics | 15 to 60 seconds | Stateless web and API services |
| Pod size | VerticalPodAutoscaler | Historical CPU and memory usage | Hours to days of data | Right sizing requests, singletons |
| Node count | Cluster Autoscaler or Karpenter | Pending Pods, underused nodes | 1 to 5 minutes for a new node | Making room for new Pods |
| Time and events | KEDA (cron, SQS, Kafka, RabbitMQ) | Clock, queue length, lag | Seconds, or ahead of time | Workers, batch, known peaks |

These layers chain together. The HPA can add Pods in seconds, but if no node has room, those Pods wait for the node layer, which takes minutes. That gap is exactly what hurt Advik at noon.

![How the layers hand off, in two rows. Top row from left to right: a traffic spike pushes CPU across the target. The HPA, highlighted in yellow, raises the replica count. The new Pods stay Pending because no node has room. Second row: the node autoscaler, also yellow, adds a node, and the Pods get scheduled and become Ready, shown in black.](../images/kubernetes-scaling-strategies/1796029423619-822226994.png)

*Pod scaling is fast. Node scaling is slow. A strategy must cover the gap between them.*

---

## 3. Tuning the HPA With behavior

The HPA computes `desiredReplicas = ceil(currentReplicas × currentUtilisation ÷ target)`. With 10 Pods at 90% CPU and a 60% target, that is `ceil(10 × 90 ÷ 60) = 15`. The `behavior` section controls how fast it is allowed to get there.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: search-api
  namespace: tickets
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: search-api
  minReplicas: 4
  maxReplicas: 60
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      selectPolicy: Max
      policies:
        - type: Percent
          value: 100
          periodSeconds: 15
        - type: Pods
          value: 10
          periodSeconds: 15
    scaleDown:
      stabilizationWindowSeconds: 600
      policies:
        - type: Percent
          value: 10
          periodSeconds: 60

```

*Scale up aggressively, scale down gently. This is the search API, which only needs a plain HPA.*

- **scaleUp policies:** every 15 seconds the HPA may double the Pods or add 10, whichever is more (`selectPolicy: Max`).
- **stabilizationWindowSeconds: 0 on scale up:** react at once. This is also the default.
- **scaleDown window of 600:** use the highest recommendation of the last 10 minutes, so a short dip does not remove Pods. The default is 300 seconds.
- **scaleDown policy:** remove at most 10% of Pods per minute, so traffic that comes back finds Pods still warm.

A target of 60% instead of 80% is a strategy choice too. Lower targets keep spare capacity in every Pod, which buys time while new Pods start.

---

## 4. Right Sizing With the VPA

Every HPA percentage is relative to the CPU request. If requests are wrong, every scaling decision is wrong. The VerticalPodAutoscaler, installed separately from the `kubernetes/autoscaler` project, watches real usage and recommends requests.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: booking-api
  namespace: tickets
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: booking-api
  updatePolicy:
    updateMode: "Off"

```

*updateMode Off only records recommendations. It never touches running Pods.*

```bash
kubectl get vpa booking-api -n tickets
```

```plaintext
NAME          MODE   CPU    MEM       PROVIDED   AGE
booking-api   Off    420m   524288k   True       7d
```

This is the output Advik saw after a week; your numbers will differ. Each booking Pod requested 2 CPUs but needed about 420m. Advik set requests to 500m CPU and 640Mi memory through Git and let the HPA add more small Pods instead of running a few oversized ones.

> **Note**
> 
> Do not let the HPA and the VPA both act on CPU or memory for the same Deployment. The HPA adds Pods because utilisation is high, while the VPA changes the request that utilisation is measured against, and they fight. The safe pattern is the HPA on CPU plus the VPA in `Off` mode for recommendations.

---

## 5. Scaling on Events and Schedules With KEDA

CPU is a poor signal for queue workers. A worker waiting on a slow payment gateway uses little CPU while 42,000 messages pile up. KEDA, a CNCF graduated project, scales on the thing that matters: queue length, consumer lag or the clock. It creates and manages an HPA for you, and can scale to zero.

```yaml
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata:
  name: booking-api
  namespace: tickets
spec:
  scaleTargetRef:
    name: booking-api
  minReplicaCount: 6
  maxReplicaCount: 120
  triggers:
    - type: cron
      metadata:
        timezone: Asia/Kolkata
        start: 30 11 * * *
        end: 30 13 * * *
        desiredReplicas: "40"
    - type: cpu
      metricType: Utilization
      metadata:
        value: "60"
---
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata:
  name: payment-worker
  namespace: tickets
spec:
  scaleTargetRef:
    name: payment-worker
  minReplicaCount: 1
  maxReplicaCount: 50
  triggers:
    - type: aws-sqs-queue
      authenticationRef:
        name: keda-aws
      metadata:
        queueURL: https://sqs.ap-south-1.amazonaws.com/123456789012/payment-confirmations
        queueLength: "100"
        awsRegion: ap-south-1

```

*Two ScaledObjects. keda-aws is a TriggerAuthentication (not shown) that uses an IAM role instead of keys.*

- **cron trigger:** from 11:30 to 13:30 IST, keep at least 40 booking Pods. Capacity exists before the crowd arrives.
- **cpu trigger:** outside or inside that window, CPU above 60% can still push the count higher.
- **aws-sqs-queue trigger:** aim for about 100 messages per worker. 4,000 waiting messages means roughly 40 workers.

When KEDA owns a Deployment, it creates an HPA named like `keda-hpa-booking-api`. Never attach your own second HPA to the same Deployment; the two would overwrite each other's replica count.

---

## 6. The Node Layer and Headroom

Pods need nodes. The Cluster Autoscaler adds nodes to a node group when Pods are Pending and removes underused ones. On EKS, Karpenter does the same job by launching right sized instances directly, often faster. Either way, a new node takes a few minutes. The trick to hide that delay is headroom: low priority placeholder Pods that reserve space and get evicted the moment real Pods need it.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: overprovisioning
value: -1
globalDefault: false
description: Placeholder Pods that real workloads can preempt
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: capacity-reservation
  namespace: overprovisioning
spec:
  replicas: 4
  selector:
    matchLabels:
      app: capacity-reservation
  template:
    metadata:
      labels:
        app: capacity-reservation
    spec:
      priorityClassName: overprovisioning
      terminationGracePeriodSeconds: 0
      containers:
        - name: pause
          image: registry.k8s.io/pause:3.10
          resources:
            requests:
              cpu: "2"
              memory: 4Gi

```

*Four pause Pods hold 8 CPUs of spare room. When booking Pods arrive, the scheduler preempts these, and the node autoscaler adds nodes for the evicted placeholders in the background.*

Headroom costs money every hour, so size it to cover only the few minutes a node takes to join, not the whole peak.

---

## 7. Advik's Sale, Replayed Properly

For the next pre sale, Advik layered the tools so that each one covered the weakness of another.

![Advik's layered plan in two rows. Top row from left to right: at 11:30 the cron trigger, in yellow, pre scales the booking API to 40 Pods. Headroom Pods hold spare nodes. At 12:00 the CPU rule adds Pods fast. Second row: the queue scaler, in yellow, grows payment workers. The node autoscaler covers the rest of the demand. The final black node: the sale is served and the system scales down slowly.](../images/kubernetes-scaling-strategies/1796029424397-982702638.png)

*Schedule first, react second, and keep the node layer ahead of the crowd.*

1. **Right size first:** requests cut from 2 CPU to 500m using a week of VPA recommendations.
2. **Pre scale on the clock:** the KEDA cron trigger raised booking Pods to 40 at 11:30.
3. **Keep headroom:** 4 placeholder Pods held about one spare node ready.
4. **React on CPU:** the CPU trigger took the booking API from 40 to 96 Pods in under 2 minutes.
5. **Scale workers on the queue:** payment workers grew from 1 to 38 and the queue never passed 3,100 messages.
6. **Scale down gently:** the cron window ended at 13:30 and Pods drained over the next half hour.

```bash
kubectl get hpa -n tickets -o custom-columns=NAME:.metadata.name,MIN:.spec.minReplicas,MAX:.spec.maxReplicas,REPLICAS:.status.currentReplicas
```

*Checked at 12:04 PM during the sale.*

```plaintext
NAME                        MIN   MAX   REPLICAS
keda-hpa-booking-api        6     120   96
keda-hpa-payment-worker     1     50    38
search-api                  4     60    22
```

No Pod waited for a node, p95 latency stayed under 400 ms, and confirmation emails went out within 2 minutes. Because the cluster shrank between sales, the monthly bill fell from ₹9.4 lakh to about ₹6.1 lakh.

> 💡 **The real lesson**
> 
> Reactive scaling alone always arrives a little late. Known peaks deserve scheduled capacity, queue workers deserve queue based scaling, and requests must be right before any percentage means anything.

---

## 8. Common Myths

**✅ Pros**

- Reality: the HPA only adds Pods; without node capacity they stay Pending.
- Reality: CPU is a poor signal for I/O bound workers; queue length or lag works better.
- Reality: HPA and VPA can coexist if the VPA only recommends or manages a different resource.
- Reality: aggressive scale down causes flapping; slow scale down is usually cheaper overall.

**❌ Cons**

- Myth: once the HPA is on, the cluster can absorb any spike.
- Myth: every workload should scale on CPU.
- Myth: you must pick either the HPA or the VPA, never both.
- Myth: removing Pods the second traffic drops always saves the most money.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Oversized CPU requests | Utilisation looks low, HPA never scales, nodes sit idle | Right size from VPA recommendations first |
| Changing requests without revisiting targets | Same load now shows a very different percentage | Re test the HPA target after every request change |
| Two HPAs, or an HPA plus a ScaledObject, on one Deployment | Replica count flips between two controllers | One scaler owner per workload |
| Relying only on reactive scaling for known peaks | Pods wait minutes for new nodes | Pre scale with a cron trigger and keep headroom |
| Scaling queue workers on CPU | Backlog grows while CPU looks fine | Scale on queue length or consumer lag |
| maxReplicas set without checking quotas | Scaling stops at a ResourceQuota or node group limit | Check quotas and node group max before peaks |

---

## 10. Interview Questions on This Topic

Senior DevOps and SRE interviews often turn this into a design question about a sale or a launch.

| Question | What a strong answer includes |
|---|---|
| HPA vs VPA vs Cluster Autoscaler? | Pod count, Pod size, node count, and how they chain |
| Pods are Pending during a spike. Why? | HPA scaled but nodes are full; node autoscaler lag; fix with headroom or pre scaling |
| Can HPA and VPA run together? | Not on the same resource in auto mode; VPA Off for recommendations is safe |
| How would you scale a queue consumer? | KEDA on queue length or lag, scale to zero, not CPU |
| How do you prepare for a known 12 PM peak? | Scheduled pre scaling, warm headroom, tuned behavior, load test beforehand |

#### A weak answer and a strong one

> I would enable the HPA on CPU so Kubernetes automatically adds Pods when traffic increases.

> I would pick the scaler per workload. The API gets an HPA on CPU with fast scale up and a 10 minute scale down window, and requests sized from VPA recommendations. Queue workers scale on queue length with KEDA. Because nodes take minutes, known peaks get a cron trigger and a few low priority placeholder Pods. After we did this for a ticket sale, Pending Pods disappeared and the bill dropped by about a third.

The strong answer treats each workload differently, explains the node delay and ends with a measurable result.

---

## 11. Try This Today

About 30 minutes on minikube, free.

- **Set up:** `minikube start --cpus=4` and `minikube addons enable metrics-server`.
- **Deploy:** `kubectl create deployment web --image=registry.k8s.io/hpa-example`, `kubectl set resources deployment web --requests=cpu=200m` and `kubectl expose deployment web --port=80`.
- **Autoscale:** `kubectl autoscale deployment web --cpu-percent=50 --min=1 --max=8`, then add the `behavior` block from section 3 with `kubectl edit hpa web`.
- **Load it:** `kubectl run load --image=busybox:1.36 --restart=Never -- /bin/sh -c 'while true; do wget -q -O- http://web; done'` and watch `kubectl get hpa web -w`.
- **Compare:** delete the load Pod and time how long scale down takes with a 60 second window versus 600 seconds.

---

## 12. Key Takeaways

- Scaling has four dimensions: Pod count, Pod size, node count and time or events. A strategy picks the right one per workload.
- Tune HPA behavior: scale up fast, scale down slowly with a stabilization window.
- Right size requests with VPA recommendations before trusting any utilisation target.
- Use KEDA for queues, lag and schedules, and keep exactly one scaler owner per Deployment.
- Hide node start up time with scheduled pre scaling and low priority headroom Pods.
- Next up is **Rolling Update**, which shows how a Deployment replaces old Pods with new ones without downtime, and how maxSurge and maxUnavailable control the pace.
