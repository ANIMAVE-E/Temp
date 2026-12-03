# Horizontal Pod Autoscaler

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-horizontal-pod-autoscaler

Sia is an SRE at a ticket booking company in Mumbai. Twice a year the company sells tickets for big cricket matches, and the sale opens at exactly 12 PM. Normal traffic on the checkout service is about 800 requests a minute, handled by 4 pods on OpenShift. Last season, the moment the sale opened, traffic jumped to 9,000 requests a minute. CPU on all 4 pods sat at 100%, p95 latency went from 300 ms to 6 seconds, and payments started timing out.

The odd part was that the team had created a Horizontal Pod Autoscaler months earlier. It never did anything. Sia scaled the Deployment by hand at 12:25 PM, but by then about 11,000 users had seen the spinning payment page and many had given up. In the post incident review, Sia opened the HPA and found the reason in one line of output: `cpu: <unknown>/70%`. This lesson walks through how an HPA really works and how Sia made the next sale scale on its own.

![Map of this topic. A black header node named Horizontal Pod Autoscaler points to six parts. What an HPA is, more pods when busy. The scaling formula, current versus target. HPA YAML and oc, autoscaling/v2. Behavior settings, fast up and slow down. Sia's sale day, 4 pods to 18. And interview questions, what they really ask.](../images/openshift-horizontal-pod-autoscaler/1796026854779-401841513.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Horizontal Pod Autoscaler Is

> 💡 **In one line**
> 
> A Horizontal Pod Autoscaler, or HPA, is a Kubernetes object in OpenShift that watches metrics such as CPU use of a Deployment's pods and automatically raises or lowers its replica count to keep that metric near a target you choose.

**Horizontal** means adding or removing pods. **Vertical** scaling, which the Vertical Pod Autoscaler does, means giving each pod more or less CPU and memory. The HPA works on anything that has a scale subresource: Deployments, StatefulSets, ReplicaSets and, on older OpenShift apps, DeploymentConfigs.

In OpenShift you do not install anything extra for CPU and memory based scaling. The built in monitoring stack serves the resource metrics API that the HPA reads. For scaling on queue length, Kafka lag or HTTP request rate, Red Hat ships the **Custom Metrics Autoscaler Operator**, which is based on the KEDA project.

> The HPA does not make pods faster. It decides how many pods you need, every 15 seconds.

---

## 2. How the HPA Decides: The Formula

The HPA controller runs inside the controller manager. By default it checks every 15 seconds and uses one simple formula.

```plaintext
desiredReplicas = ceil( currentReplicas x currentMetricValue / targetMetricValue )

Example at 12:00 PM on sale day:
currentReplicas = 4, average CPU = 140% of requests, target = 70%
desiredReplicas = ceil( 4 x 140 / 70 ) = 8
```

![Flow from top to bottom. Checkout pods use CPU against their requests. The resource metrics API, served by OpenShift monitoring, collects this. The HPA controller, in yellow, checks every 15 seconds. The formula, also yellow, computes ceil of 4 times 140 divided by 70, which is 8. The Deployment scale is set to 8 replicas. Finally the ReplicaSet, in black, creates 4 new pods.](../images/openshift-horizontal-pod-autoscaler/1796026856132-175907559.png)

*The HPA never creates pods itself. It only changes the replica count on the Deployment.*

- **Utilization is a percentage of requests:** 70% means 70% of the CPU each pod *requested*, not 70% of the node. No request means no percentage.
- **Tolerance:** if the ratio is within 10% of 1.0, the HPA does nothing. This stops tiny changes from causing churn.
- **Not ready pods:** pods that are still starting are treated carefully, so a slow Java warm up does not trigger a second wave of scaling.
- **Several metrics:** the HPA works out a count for each metric and uses the highest one.

---

## 3. Writing an HPA in YAML

The first step is making sure the Deployment sets CPU requests. This is what Sia's team had missed.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: tickets
spec:
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: image-registry.openshift-image-registry.svc:5000/tickets/checkout:5.2.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*checkout-deployment.yaml: there is no replicas field, because the HPA owns that number now.*

Now the HPA itself, using the stable `autoscaling/v2` API.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: checkout
  namespace: tickets
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: checkout
  minReplicas: 4
  maxReplicas: 30
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      policies:
        - type: Percent
          value: 100
          periodSeconds: 15
        - type: Pods
          value: 4
          periodSeconds: 15
      selectPolicy: Max
    scaleDown:
      stabilizationWindowSeconds: 300
      policies:
        - type: Percent
          value: 20
          periodSeconds: 60
```

*checkout-hpa.yaml*

- **scaleTargetRef:** which workload to scale. It must match the Deployment's name and API.
- **minReplicas and maxReplicas:** the floor and the ceiling. The ceiling also protects your budget and your database from a runaway scale up.
- **metrics:** CPU utilization with a 70% target. 70 leaves headroom for the 15 to 60 seconds new pods need to become ready.
- **behavior:** how fast to move in each direction, covered in section 5.

CPU is only one of the metric types the `metrics` list accepts. Pick the one that tracks real load for your app.

| Metric type | Example | Where the number comes from |
|---|---|---|
| Resource | CPU at 70% of requests | Resource metrics API from OpenShift monitoring |
| Pods | Requests per second per pod | Custom metrics API, per pod average |
| Object | Hits on one Route or Ingress | Custom metrics API, one object |
| External | Kafka lag or queue depth | External metrics API, often through KEDA |

---

## 4. Everyday oc Commands

#### Create a simple HPA without YAML

```bash
oc autoscale deployment/checkout --min=4 --max=30 --cpu-percent=70
```

*Good for a quick start. Keep the YAML version in Git for anything real.*

#### Watch it work

```bash
oc get hpa checkout -w
```

During Sia's load test on an OpenShift 4.18 cluster, the output looked like this; your numbers will differ.

```plaintext
NAME       REFERENCE             TARGETS         MINPODS   MAXPODS   REPLICAS   AGE
checkout   Deployment/checkout   cpu: 38%/70%    4         30        4          6d
checkout   Deployment/checkout   cpu: 141%/70%   4         30        4          6d
checkout   Deployment/checkout   cpu: 136%/70%   4         30        8          6d
checkout   Deployment/checkout   cpu: 92%/70%    4         30        16         6d
checkout   Deployment/checkout   cpu: 71%/70%    4         30        18         6d
```

#### Read the reasons

```bash
oc describe hpa checkout | tail -5
```

```plaintext
  Type    Reason             Age    From                       Message
  ----    ------             ----   ----                       -------
  Normal  SuccessfulRescale  3m10s  horizontal-pod-autoscaler  New size: 8; reason: cpu resource utilization (percentage of request) above target
  Normal  SuccessfulRescale  2m55s  horizontal-pod-autoscaler  New size: 16; reason: cpu resource utilization (percentage of request) above target
  Normal  SuccessfulRescale  2m10s  horizontal-pod-autoscaler  New size: 18; reason: cpu resource utilization (percentage of request) above target
```

And this is what Sia saw in the old, broken HPA. The `<unknown>` target and a `FailedGetResourceMetric` warning event saying the pods had no CPU request were the whole story.

```plaintext
NAME       REFERENCE             TARGETS              MINPODS   MAXPODS   REPLICAS   AGE
checkout   Deployment/checkout   cpu: <unknown>/70%   4         10        4          94d
```

---

## 5. Behavior: Fast Up, Slow Down

The `behavior` section controls the speed of scaling. The defaults are sensible, but knowing them helps you tune for spiky traffic.

| Setting | Default | What it means in practice |
|---|---|---|
| scaleUp stabilizationWindowSeconds | 0 | Scale up as soon as the metric says so |
| scaleUp policies | 100% or 4 pods per 15 s, whichever is more | Can at least double every 15 seconds |
| scaleDown stabilizationWindowSeconds | 300 | Uses the highest count of the last 5 minutes before shrinking |
| scaleDown policies | Up to 100% per 15 s | Can drop to minReplicas once the window allows |
| Sync period | 15 seconds | How often the HPA checks metrics |
| Tolerance | 10% | Ignore small swings around the target |

Sia kept the default fast scale up and made scale down gentler: at most 20% of pods removed per minute after a 5 minute window. Ticket sales come in waves, and dropping from 18 pods to 4 in one step just before the next wave would recreate the original problem.

> **Note**
> 
> If you manage the Deployment with Argo CD or OpenShift GitOps, remove replicas from the Deployment manifest. Otherwise every sync resets the count and fights the HPA.

---

## 6. Sia's Sale Day, Replayed Properly

An HPA adds pods, but pods need room on nodes. Sia's fix covered the whole chain, from metrics down to machines.

![Two rows. Top row from left to right: the sale opens at 12 PM with 9,000 requests a minute, shown in black. CPU hits 140% of requested CPU. The HPA scales up from 4 to 8 to 16 pods, in yellow. An arrow leads to the bottom row: some pods are Pending because nodes are full. The cluster autoscaler adds worker nodes. Finally latency is back to normal with 18 pods and CPU near 70%, shown in black.](../images/openshift-horizontal-pod-autoscaler/1796026856856-633555521.png)

*Pod autoscaling and node autoscaling work together. One without the other stalls.*

1. **Set requests:** add `cpu: 500m` and `memory: 512Mi` requests to every checkout container.
2. **Fix the HPA:** apply the autoscaling/v2 YAML with min 4, max 30 and a 70% CPU target.
3. **Check the quota:** raise the project ResourceQuota so 30 pods of 500m fit, which needs at least 15 CPU of requests.
4. **Let nodes grow:** a ClusterAutoscaler and a MachineAutoscaler on the worker MachineSet add nodes when pods stay Pending.
5. **Load test:** replay 10,000 requests a minute a week before the sale and watch `oc get hpa -w`.
6. **Pre warm on the day:** raise minReplicas to 10 at 11:45 AM, since even fast scaling takes a minute or two.

On the next sale day, the HPA went from 10 pods to 18 within 90 seconds of 12 PM, two new worker nodes joined, and p95 latency stayed under 450 ms. Nobody touched a terminal.

> 💡 **What changed**
> 
> The HPA object had existed the whole time. What was missing were CPU requests, room in the quota and room on the nodes. An autoscaler can only scale what the rest of the platform allows.

---

## 7. Common Myths

**✅ Pros**

- Reality: without CPU requests, utilization cannot be calculated and the HPA does nothing.
- Reality: new pods take time to start, so pre warming helps for known spikes.
- Reality: the HPA changes pods; nodes need the cluster autoscaler.
- Reality: CPU target 70% means 70% of requested CPU, not of the node.

**❌ Cons**

- Myth: creating an HPA is enough for autoscaling to work.
- Myth: an HPA reacts instantly to any traffic spike.
- Myth: the HPA will also add worker nodes when they run out.
- Myth: averageUtilization is a share of the whole node's CPU.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No CPU requests on pods | Target shows unknown, no scaling | Set requests on every container |
| replicas set in Git and HPA on | GitOps sync keeps resetting pods | Remove replicas from the manifest |
| maxReplicas too low | Scaling stops right at the peak | Size max from a load test |
| Memory target on a JVM app | Memory never falls, pods never scale down | Scale on CPU or request rate |
| HPA and VPA both on CPU | They fight each other | Use VPA in recommendation mode only |
| Forgetting quotas and nodes | New pods stay Pending | Check ResourceQuota and node autoscaling |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does the HPA calculate replicas? | ceil(current x metric / target), 15 s loop, 10% tolerance |
| Why does an HPA show unknown? | Missing requests or metrics; check describe events |
| HPA vs VPA vs cluster autoscaler? | Pod count vs pod size vs node count |
| How do you stop flapping? | Scale down stabilization window and policies |
| How do you scale on queue length? | External metrics via the Custom Metrics Autoscaler Operator, KEDA based |

#### A weak answer and a strong one

> HPA automatically increases pods when CPU goes high and reduces them when CPU is low.

> The HPA reads metrics every 15 seconds and sets replicas to ceil of current times current metric over target, ignoring swings within 10%. CPU utilization is measured against requests, so pods without requests show unknown. I keep scale up fast and slow down scale down with a 5 minute window, and I pair it with a cluster autoscaler. On our ticket sale, fixing missing requests took checkout from a stuck 4 pods to 18 on its own.

The strong answer covers the formula, the requests dependency, tuning and the node layer, then gives a real result.

---

## 10. Try This Today

About 30 minutes on the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Deploy:** `oc new-app registry.access.redhat.com/ubi9/httpd-24 --name=web`, then `oc set resources deployment/web --requests=cpu=100m`.
- **Autoscale:** `oc autoscale deployment/web --min=1 --max=5 --cpu-percent=50`.
- **Load it:** `oc run load --image=registry.access.redhat.com/ubi9/ubi -it --rm -- bash -c 'while true; do curl -s http://web:8080 > /dev/null; done'`.
- **Watch:** in another terminal run `oc get hpa web -w` and see replicas climb, then stop the load and watch the slow scale down.

---

## 11. Key Takeaways

- An HPA changes the replica count of a Deployment based on metrics, checked every 15 seconds.
- CPU utilization is a percentage of requests, so pods without requests cannot be autoscaled on CPU.
- The formula is ceil(currentReplicas x current / target), with a 10% tolerance.
- Use behavior to scale up fast and down slowly, and pair the HPA with node autoscaling and enough quota.
- For queues and other external signals, use the Custom Metrics Autoscaler Operator.
- Next up is **Deployment YAML**, which takes apart every field of a Deployment manifest so you can write one confidently from scratch.
