# Autoscaling

*SRE › Kubernetes & Cloud Reliability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-autoscaling

Pranav was the only SRE at a cloud kitchen ordering app in Hyderabad. The `orders-api` service ran on Amazon EKS with a fixed 6 pods, which was plenty for a normal evening of about 1,200 requests per second. Then came the IPL final. At 7:45 PM, right after the toss, traffic jumped to 5,000 requests per second. CPU on every pod sat at 95%, p99 latency went from 300 ms to 3.8 seconds, and customers started seeing "Something went wrong" on the payment screen.

Pranav scaled the Deployment by hand, but the new pods sat in Pending because the nodes were full. Adding nodes to the node group took another 6 minutes. By the time things settled, 22 minutes had passed and around 3,100 orders had failed. The next week, the team's panic fix was to run 30 pods all day, every day. The AWS bill went up by ₹2.8 lakh a month for capacity that sat idle for 20 hours of every day. Pranav knew both answers were wrong, and set out to make the platform grow and shrink on its own.

![Map of this topic. At the top is a black header node, Autoscaling, pointing to six parts. Three layers, pods, sizes and nodes. The HPA, replicas follow load. Node autoscaling with Karpenter and Cluster Autoscaler. Event driven scaling with KEDA, queues and cron. Dinner rush replayed, Pranav's IPL night. And interview questions, what they really ask, shown in grey.](../images/sre-autoscaling/1796025327401-740482781.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Autoscaling Actually Is

> 💡 **In one line**
> 
> Autoscaling is a control loop that keeps watching a signal such as CPU, requests or queue length, and changes the amount of running capacity so that the signal stays near a target you chose, adding capacity under load and removing it when load falls.

Without autoscaling you pick one capacity number. Pick it for the peak and you pay for idle machines most of the day. Pick it for the average and you fall over at the peak. Autoscaling replaces that single guess with a **minimum**, a **maximum** and a **target**, and lets a controller move between the limits.

For an SRE, autoscaling is a reliability tool first and a cost tool second. It protects SLOs during surprise spikes and saves money afterwards. It reacts to signals, takes time to act, and only helps if your app can run as many copies as the controller asks for.

---

## 2. The Three Layers of Autoscaling

In Kubernetes, scaling happens at three layers, each with its own controller. Incidents like Pranav's happen when one layer scales and the next does not.

![Two rows showing how the layers work together. First row from left to right: traffic rises and CPU per pod climbs, then the HPA adds pods and 6 replicas become 14, highlighted in yellow, then the new pods are Pending because there is no room on the nodes. Second row: the node autoscaler, Karpenter, adds 2 nodes, highlighted in yellow, and finally the pods are running and latency is back to normal, shown in black.](../images/sre-autoscaling/1796025328363-992829085.png)

*Pod scaling and node scaling must work as a pair. Pods without nodes just wait in Pending.*

| Autoscaler | What it changes | Signal it uses | Good for |
|---|---|---|---|
| Horizontal Pod Autoscaler (HPA) | Number of pod replicas | CPU, memory, custom or external metrics | Stateless web and API services |
| Vertical Pod Autoscaler (VPA) | CPU and memory requests of each pod | Historical usage of the containers | Right sizing requests, batch jobs |
| Cluster Autoscaler | Number of nodes in node groups | Pods that cannot be scheduled | Clusters with fixed node groups |
| Karpenter | Nodes, picked per workload | Pending pods and their requirements | EKS and other supported clouds, mixed instance types |
| KEDA | Replicas, including down to zero | Queues, streams, Prometheus, cron | Workers and event driven apps |
| EC2 Auto Scaling group | Number of virtual machines | CloudWatch metrics such as average CPU | Services that run directly on VMs |

---

## 3. The Horizontal Pod Autoscaler

The HPA reads a metric, compares it with a target and changes the `replicas` field of a Deployment or StatefulSet. For CPU and memory targets it needs **metrics-server** running in the cluster, and the pods must have CPU requests set, because a utilization target is a percentage of the request.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: orders-api
  namespace: orders
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: orders-api
  minReplicas: 6
  maxReplicas: 40
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
```

*Keep 6 pods at minimum, never go past 40, and aim for an average of 60% of the requested CPU across pods.*

Why 60% and not 90%? New pods take time to start and pass readiness checks. The gap up to 100% absorbs traffic meanwhile. Latency sensitive APIs usually target 50 to 70%.

#### The formula behind every decision

The HPA uses one simple formula: `desiredReplicas = ceil(currentReplicas x currentMetric / targetMetric)`. With 6 pods averaging 90% CPU against a 60% target, that is ceil(6 x 90 / 60) = 9 pods. By default it ignores changes when the ratio is within 10% of 1.0, so small wobbles do not cause constant scaling.

```bash
kubectl apply -f orders-hpa.yaml
kubectl get hpa -n orders
kubectl describe hpa orders-api -n orders | tail -4
```

```plaintext
horizontalpodautoscaler.autoscaling/orders-api created
NAME         REFERENCE               TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
orders-api   Deployment/orders-api   cpu: 91%/60%   6         40        9         3m
  Type    Reason             Age   From                       Message
  ----    ------             ----  ----                       -------
  Normal  SuccessfulRescale  45s   horizontal-pod-autoscaler  New size: 9; reason: cpu resource utilization (percentage of request) above target
```

This output is from an EKS cluster during a load test; your numbers will differ. The event tells you exactly why the replica count changed.

---

## 4. Tuning How Fast It Moves

The HPA controller runs a loop roughly every 15 seconds. The `behavior` section of the HPA decides how quickly it may scale up and how carefully it scales down.

![Two rows showing the HPA control loop. First row from left to right: metrics-server reads CPU from the kubelets, the HPA controller checks every 15 seconds, and it computes desired replicas with the ratio formula, highlighted in yellow. Second row: behavior rules apply stabilization windows and rate limits, highlighted in yellow, and then the Deployment is updated as the replicas field changes, shown in black.](../images/sre-autoscaling/1796025329298-517138097.png)

*Every 15 seconds the loop reads, calculates, applies limits and writes a new replica count.*

```yaml
spec:
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      selectPolicy: Max
      policies:
        - type: Percent
          value: 100
          periodSeconds: 30
        - type: Pods
          value: 8
          periodSeconds: 30
    scaleDown:
      stabilizationWindowSeconds: 300
      selectPolicy: Min
      policies:
        - type: Percent
          value: 20
          periodSeconds: 60
```

*Scale up fast, by double or 8 pods per 30 seconds, whichever is more. Scale down slowly, at most 20% per minute, after 5 minutes of lower load.*

- **stabilizationWindowSeconds:** the HPA looks back over this window and uses the safest recommendation. The default for scale down is 300 seconds, which stops pods being removed and added again within minutes. This is often called flapping.
- **policies:** cap how many pods or what percentage may change in each period.
- **selectPolicy:** `Max` allows the biggest change, `Min` the smallest.

> **Note**
> 
> Autoscaling reacts after load arrives. Total reaction time is metric delay plus the 15 second loop plus image pull plus app startup plus readiness. If your Java service takes 90 seconds to become ready, no HPA setting will save a spike that peaks in 30 seconds. Fix startup time, keep a buffer, or scale ahead of known events.

---

## 5. Node Autoscaling: Making Room for Pods

When the HPA asks for more pods than the nodes can fit, the extra pods go Pending. A node autoscaler notices those Pending pods and adds machines.

**Cluster Autoscaler** works with node groups you define in advance, such as an EKS managed node group of `m6i.xlarge`. It raises the desired size of a group that can fit the Pending pods, and removes nodes that stay underused for about 10 minutes when their pods can move elsewhere.

**Karpenter** skips fixed groups. It reads the requirements of Pending pods and launches whatever instance type fits best, often within about a minute. It also consolidates underused nodes to save money.

```yaml
apiVersion: karpenter.sh/v1
kind: NodePool
metadata:
  name: general
spec:
  template:
    spec:
      requirements:
        - key: karpenter.sh/capacity-type
          operator: In
          values: ["spot", "on-demand"]
        - key: kubernetes.io/arch
          operator: In
          values: ["amd64"]
      nodeClassRef:
        group: karpenter.k8s.aws
        kind: EC2NodeClass
        name: default
  limits:
    cpu: "200"
  disruption:
    consolidationPolicy: WhenEmptyOrUnderutilized
    consolidateAfter: 1m
```

*A Karpenter NodePool that may use spot or on-demand amd64 nodes, never more than 200 vCPUs in total, and consolidates underused nodes after one minute.*

On plain VMs, the same idea is an EC2 Auto Scaling group with target tracking.

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name orders-asg \
  --policy-name cpu-60 \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration '{"PredefinedMetricSpecification":{"PredefinedMetricType":"ASGAverageCPUUtilization"},"TargetValue":60.0}'
```

*Keep the group's average CPU near 60%. AWS creates and manages the CloudWatch alarms for you.*

---

## 6. Event Driven Scaling with KEDA

A Kafka or SQS worker can sit at 20% CPU while the queue grows to 2 lakh messages. **KEDA**, a graduated CNCF project, scales on the real source of work: queue length, consumer lag, a Prometheus query or a schedule. It can also scale a Deployment down to zero when there is nothing to do.

```yaml
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata:
  name: orders-api
  namespace: orders
spec:
  scaleTargetRef:
    name: orders-api
  minReplicaCount: 6
  maxReplicaCount: 40
  triggers:
    - type: cron
      metadata:
        timezone: Asia/Kolkata
        start: 30 18 * * *
        end: 30 23 * * *
        desiredReplicas: "20"
    - type: prometheus
      metadata:
        serverAddress: http://prometheus-server.monitoring.svc:9090
        query: sum(rate(http_requests_total{service="orders-api"}[1m]))
        threshold: "150"
```

*Hold at least 20 pods from 6:30 PM to 11:30 PM IST, and on top of that add one pod for every 150 requests per second.*

KEDA works by creating and managing an HPA for you. So never put your own HPA on the same Deployment as a ScaledObject; the two would fight over the replica count.

---

## 7. Pranav's Dinner Rush, Replayed Properly

Before the next big match, Pranav rebuilt the setup and load tested it at 6,000 requests per second.

1. **Set honest requests:** measured real usage and set each pod to request 500m CPU and 768Mi memory, so utilization numbers meant something.
2. **Cut startup time:** trimmed the container image from 1.1 GB to 280 MB and tuned the readiness probe, bringing ready time from 75 to 20 seconds.
3. **Add pod scaling:** replaced the HPA with the KEDA ScaledObject above, so the cron trigger pre scales for evening peaks and the Prometheus trigger follows real traffic.
4. **Add node scaling:** installed Karpenter with the NodePool above so Pending pods get nodes in about a minute.
5. **Protect availability:** added a PodDisruptionBudget so consolidation never removes more than 20% of pods at once.
6. **Alert on the limit:** paged when replicas stayed at the maximum for 10 minutes, because that means the ceiling, not the load, is now in charge.

During the next final, traffic hit 5,600 requests per second. Pods went from 20 to 34, Karpenter added 4 nodes, and p99 latency stayed under 400 ms. By 1 AM the cluster was back to 6 pods. The idle 30 pod setup was gone, and the monthly bill came down by ₹2.1 lakh compared with the panic fix.

> 💡 **What changed**
> 
> Pranav did not buy bigger servers. The platform now has a minimum for safety, a maximum for cost control, a target with a buffer, a node layer that keeps up with the pod layer, and a schedule for the peaks everyone knows are coming.

---

## 8. Common Myths

**✅ Pros**

- Reality: autoscaling reacts in minutes, so you still need a buffer and pre scaling for known spikes.
- Reality: without CPU requests, the HPA cannot calculate utilization and will not scale on it.
- Reality: scaling out a service that waits on a slow database adds more load to the database.
- Reality: a good max and a budget alert are part of every autoscaling design.

**❌ Cons**

- Myth: with autoscaling you can never run out of capacity.
- Myth: the HPA works fine even if pods have no resource requests.
- Myth: more replicas always fix high latency.
- Myth: setting maxReplicas very high is the safe choice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No CPU requests on pods | HPA shows unknown targets and never scales | Set realistic requests from measured usage |
| HPA and VPA both acting on CPU | They fight, one changes requests, the other replicas | Use VPA in recommendation mode or scale HPA on another metric |
| Target at 90% CPU | No buffer while new pods start, latency spikes | Target 50 to 70% for latency sensitive services |
| Pod scaling without node scaling | New pods sit in Pending during the spike | Pair the HPA with Karpenter or Cluster Autoscaler |
| Very short scale down window | Pods flap up and down every few minutes | Keep a stabilization window of around 5 minutes |
| minReplicas set to 1 | A single pod crash takes the service down | Keep at least 2 or 3 replicas across zones |

---

## 10. Interview Questions on This Topic

These often come up as a traffic spike scenario.

| Question | What a strong answer includes |
|---|---|
| How does the HPA decide the replica count? | The ceil(current x metric / target) formula, 15 second loop, tolerance, behavior rules |
| HPA vs VPA vs Cluster Autoscaler? | Replicas vs pod size vs nodes, and how they work together |
| Why are new pods stuck in Pending during a spike? | Nodes are full; node autoscaler missing, too slow or at its limit |
| When would you not scale on CPU? | Queue workers and IO bound services; use queue length, lag or request rate with KEDA |
| How do you handle a known event like a sale? | Pre scale with a cron trigger or raised minReplicas, warm nodes, load test first |

#### A weak answer and a strong one

> I would turn on the HPA so Kubernetes adds pods automatically when traffic increases.

> I set CPU requests from real usage, then an HPA with a minimum of 6, a maximum of 40 and a 60% target so new pods have a buffer while they start. I pair it with Karpenter so Pending pods get nodes, slow the scale down with a 5 minute window, and pre scale with a KEDA cron trigger before known peaks like an IPL final. I also alert when replicas sit at the maximum.

The strong answer covers all three layers, explains the headroom and watches the maximum.

---

## 11. Try This Today

You can watch the HPA work on your laptop in about 30 minutes, for free, using kind.

- **Create a cluster:** install kind and run `kind create cluster --name scale-lab`.
- **Add metrics:** apply the metrics-server release manifest from its GitHub releases page, and add the `--kubelet-insecure-tls` argument, which kind needs.
- **Deploy a test app:** run `kubectl apply -f https://k8s.io/examples/application/php-apache.yaml`, the sample from the Kubernetes HPA walkthrough. It already sets a CPU request.
- **Add an HPA:** copy the YAML from section 3, point it at `php-apache` with a minimum of 1, a maximum of 10 and a target of 50%.
- **Generate load:** run `kubectl run load --rm -it --image=busybox:1.36 --restart=Never -- /bin/sh -c "while sleep 0.01; do wget -q -O- http://php-apache; done"` and watch `kubectl get hpa --watch` in another terminal.
- **Then stop the load:** and time how long the scale down takes. It should match the 5 minute stabilization window.

---

## 12. Key Takeaways

- Autoscaling is a control loop with a minimum, a maximum and a target, not unlimited capacity.
- The HPA scales replicas using ceil(current x metric / target) and needs requests and metrics-server for CPU targets.
- Pod scaling must be paired with node scaling through Karpenter or Cluster Autoscaler.
- Scale up fast, scale down slowly, and leave headroom for slow starting pods.
- Use KEDA for queues, lag and schedules, and pre scale before peaks you already know about.
- Next up is **Self-Healing**, which shows how Kubernetes restarts, replaces and reschedules broken pods without a human being paged.
