# Scale-up behavior

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-scale-up-behavior

Aadhya is an SRE at a stock broking app in Mumbai. Every weekday the equity market opens at 9:15 AM, and in the first two minutes the orders API on OpenShift goes from 800 to about 7,000 requests per second. The HPA was set to 8 to 60 pods at a 65% CPU target, and on paper it was ready for that.

One Monday, after a big overnight move in global markets, the opening rush was heavier than usual. The HPA reacted within 30 seconds, yet the service did not have enough serving pods until 9:22 AM. For seven minutes p99 latency sat above 3 seconds and about 9,000 order attempts timed out. Users posted screenshots, and the support team spent the whole day answering angry tickets. In the review, Aadhya laid out the timeline minute by minute and found that the HPA was the fastest part. The slow parts were everything that happens after it says *scale*.

![Map of this topic. A black header node named Scale-up behavior points to six parts. The scale up timeline, from spike to serving pod. How each step is picked, formula, tolerance and readiness. Tuning scaleUp, policies and pre scaling. No room for pods, machines and placeholders. Aadhya's market open, 9:15 AM with 8 times the traffic. And interview questions, what they really ask.](../images/openshift-scale-up-behavior/1796032778977-359647944.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scale-Up Behavior Means

> 💡 **In one line**
> 
> Scale-up behavior is everything that decides how quickly and how far an HPA adds pods when load rises: the scaleUp rules inside the HPA, plus the time each new pod needs before it can actually serve traffic.

The HPA only changes a number, the `replicas` field of a Deployment. Users feel the effect only when new pods are scheduled, started and marked Ready. So when someone says "autoscaling is slow", the real question is which link in that chain is slow.

> Your scale up time is the time to the first Ready pod, not the time to the first HPA event.

---

## 2. The Scale-Up Timeline

Every scale up passes through the same stages. Knowing the typical time of each one tells you where to spend effort.

![Scale up timeline in two rows. Top row: a traffic spike makes CPU climb on pods, metrics are updated after being sampled every few seconds, then the HPA sync, highlighted in yellow, runs every 15 seconds. Bottom row: the ReplicaSet creates new pods, then scheduling and start covers finding a node, pulling the image and booting the app, and finally the pod is Ready and joins the Service.](../images/openshift-scale-up-behavior/1796032780057-328804807.png)

*The HPA is only the first third of the journey.*

| Stage | Typical time | What controls it |
|---|---|---|
| Metric reflects the spike | 15 to 60 seconds | Metrics pipeline sampling, not tunable per HPA |
| HPA notices and decides | Up to 15 seconds | Controller sync period, plus scaleUp window and policies |
| Pod is scheduled | Under a second if there is room | Free CPU and memory on existing nodes |
| New node if there is no room | 3 to 6 minutes on most clouds | Cluster autoscaler, MachineSet, instance boot |
| Image pull | Seconds to over a minute | Image size and whether the node already has it |
| App start and readiness | 5 to 90 seconds | Framework start time and readiness probe settings |

Aadhya's Monday added up like this: 30 seconds for the HPA, 4 minutes for new machines, 50 seconds to pull a 1.1 GB image on fresh nodes and 70 seconds for Spring Boot to pass readiness. Almost seven minutes, and only half a minute of it was the HPA.

---

## 3. How the HPA Picks Each Step

On each 15 second sync the HPA runs the usual formula, `desired = ceil(current x currentMetric / target)`. If the ratio is within the default 10% tolerance, it does nothing. Otherwise the result passes through the scaleUp stabilization window, which is 0 seconds by default, and then the scaleUp policies, which by default allow 4 pods or 100% every 15 seconds, whichever is bigger.

At 9:15:30 the 8 pods were at 190% of their CPU request. The formula said `ceil(8 x 190 / 65) = 24`, and the default policy allowed `max(8 + 4, 8 x 2) = 16`. So the first step was 16 pods.

#### New pods are counted carefully

On the next sync, 8 pods were busy and 8 were still starting. For CPU, the HPA treats pods that are not Ready yet as using 0% of their request when it is deciding a scale up. That gives `(8 x 190 + 8 x 0) / 16 = 95%`, so the next desired count is `ceil(16 x 95 / 65) = 24`, not 47. This deliberate caution stops the HPA from overshooting while new pods boot.

- **Initial readiness delay:** 30 seconds by default. A pod changing readiness in this time after start is treated as not yet ready.
- **CPU initialization period:** 5 minutes by default. CPU samples from a pod in its first minutes are used only once it is Ready.
- **Where these live:** flags on the kube-controller-manager, cluster wide. On OpenShift the operator manages them and you normally leave them alone.

> **Note**
> 
> The caution has a cost. If your pods take 70 seconds to become Ready, the HPA keeps undercounting load for those 70 seconds. Faster readiness makes the HPA smarter, not only faster.

---

## 4. Tuning scaleUp in the HPA

Aadhya first made the HPA step bigger so a single decision could cover most of the opening rush. Tripling, or adding 10 pods, every 15 seconds turns 8 pods into 24 in the first step.

```bash
oc patch hpa orders-api -n trading --type merge -p '{"spec":{"behavior":{"scaleUp":{"stabilizationWindowSeconds":0,"selectPolicy":"Max","policies":[{"type":"Percent","value":200,"periodSeconds":15},{"type":"Pods","value":10,"periodSeconds":15}]}}}}'
```

*Percent 200 means the count can grow to three times its value in one period.*

```plaintext
horizontalpodautoscaler.autoscaling/orders-api patched
```

| Setting | Default | Aadhya's value | Effect from 8 pods |
|---|---|---|---|
| stabilizationWindowSeconds | 0 | 0 | React on the first high reading |
| Percent policy | 100 per 15s | 200 per 15s | Up to 24 pods in one step |
| Pods policy | 4 per 15s | 10 per 15s | At least 10 more pods per step |
| selectPolicy | Max | Max | Use whichever policy allows more |

A non zero scaleUp window is useful for metrics that spike briefly, such as a queue that fills for 10 seconds during a batch import. It makes the HPA use the lowest recommendation in the window, so a short blip does not add pods. For a market open you want the opposite.

---

## 5. When the New Pods Have Nowhere to Run

If existing nodes are full, new pods stay Pending until the cluster autoscaler adds machines through a MachineSet. That path is measured in minutes.

![Capacity chain in two rows. Top row: a pod is Pending with Insufficient cpu, the cluster autoscaler, highlighted in yellow, sees the unschedulable pod, and the MachineSet has its replicas raised by 2. Bottom row: new machines boot as EC2 instances, the nodes join and turn Ready, and finally the pod is scheduled, pulls its image and starts.](../images/openshift-scale-up-behavior/1796032780986-754628036.png)

*Adding a node is the slowest link in most scale ups.*

The common fix is spare capacity held by placeholder pods. They request real CPU and memory but run only the tiny pause container, at a negative priority. When a real pod needs room, the scheduler preempts a placeholder in seconds, and the evicted placeholder goes Pending and makes the cluster autoscaler add a node in the background.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: capacity-placeholder
value: -5
globalDefault: false
description: "Placeholder pods that real workloads can preempt"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: capacity-placeholder
  namespace: capacity
spec:
  replicas: 4
  selector:
    matchLabels:
      app: capacity-placeholder
  template:
    metadata:
      labels:
        app: capacity-placeholder
    spec:
      priorityClassName: capacity-placeholder
      terminationGracePeriodSeconds: 0
      containers:
        - name: pause
          image: registry.k8s.io/pause:3.10
          resources:
            requests:
              cpu: "3"
              memory: 6Gi
```

*Four placeholders hold about 12 CPU cores of headroom.*

The priority is -5 on purpose. OpenShift's ClusterAutoscaler has `podPriorityThreshold`, and pods at or below it never trigger new nodes. With the usual value of -10, placeholders at -5 still get nodes of their own, while every normal pod at priority 0 can push them out.

#### Starting before the spike

Market open is the most predictable spike in India. Aadhya moved the orders API to the Custom Metrics Autoscaler, the Red Hat build of KEDA, which creates and manages the HPA for you. A cron trigger holds at least 30 pods from 9:00 AM to 3:30 PM on weekdays, and the CPU trigger still adds more when needed. Delete the old HPA first, because the operator will not manage a workload that another HPA already targets.

```yaml
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata:
  name: orders-api
  namespace: trading
spec:
  scaleTargetRef:
    name: orders-api
  minReplicaCount: 8
  maxReplicaCount: 60
  advanced:
    horizontalPodAutoscalerConfig:
      behavior:
        scaleUp:
          stabilizationWindowSeconds: 0
          selectPolicy: Max
          policies:
            - type: Percent
              value: 200
              periodSeconds: 15
            - type: Pods
              value: 10
              periodSeconds: 15
  triggers:
    - type: cron
      metadata:
        timezone: Asia/Kolkata
        start: 0 9 * * 1-5
        end: 30 15 * * 1-5
        desiredReplicas: "30"
    - type: cpu
      metricType: Utilization
      metadata:
        value: "65"
```

*The ScaledObject builds an HPA with the same behavior section you would write by hand.*

---

## 6. Aadhya's Market Open, Replayed

1. **Measure each stage:** HPA events, Pending time, image pull and readiness, from `oc get events` and pod conditions.
2. **Shrink the image:** a UBI minimal runtime base cut the image from 1.1 GB to 380 MB.
3. **Fix readiness:** lazy loading of reference data brought readiness down from 70 to 25 seconds.
4. **Pre scale:** the cron trigger holds 30 pods from 9:00 AM.
5. **Hold headroom:** placeholder pods keep 12 cores free for anything above 30.
6. **Step bigger:** scaleUp allows tripling or 10 pods every 15 seconds.

On the next market open Aadhya watched it live. This output is from that OpenShift 4.18 cluster; your numbers will differ.

```bash
oc get deployment orders-api -n trading -w
```

```plaintext
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
orders-api   30/30   30           30          212d
orders-api   30/45   45           30          212d
orders-api   38/45   45           38          212d
orders-api   45/45   45           45          212d
```

The cron trigger had already raised the count to 30 at 9:00 AM. At 9:15:40 CPU reached 97% of request, so the HPA that KEDA manages, named `keda-hpa-orders-api`, asked for `ceil(30 x 97 / 65) = 45` pods. All 15 new pods were Ready within 55 seconds.

```bash
oc describe hpa keda-hpa-orders-api -n trading | tail -4
```

```plaintext
Events:
  Type    Reason             Age   From                       Message
  ----    ------             ----  ----                       -------
  Normal  SuccessfulRescale  71s   horizontal-pod-autoscaler  New size: 45; reason: cpu resource utilization (percentage of request) above target
```

Placeholders were preempted to make room for the extra pods, so none of them went Pending.

```bash
oc get events -n capacity --field-selector reason=Preempted
```

```plaintext
LAST SEEN   TYPE     REASON      OBJECT                                     MESSAGE
48s         Normal   Preempted   pod/capacity-placeholder-6b7f9c8d4-kx2tq   Preempted by pod 4d1c7a2e-90b3-4f6e-8c11-2b7e5d93a0f4 on node ip-10-0-42-17.ap-south-1.compute.internal
```

> 💡 **The payoff**
> 
> From the first spike to 45 Ready pods took 55 seconds instead of seven minutes. p99 latency peaked at 640 ms, timed out orders fell from about 9,000 to 12, and the extra cost of holding 30 pods and 12 spare cores during market hours came to about ₹2,800 a day.

---

## 7. Common Myths

**✅ Pros**

- Reality: the HPA usually reacts in under a minute; nodes, images and app start take longer.
- Reality: not Ready pods count as 0% CPU during scale up, so slow readiness slows the HPA's maths too.
- Reality: a known daily spike is cheaper to pre scale than to chase with metrics.
- Reality: a big scaleUp policy is useless if the new pods have nowhere to run.

**❌ Cons**

- Myth: if scaling is slow, lower the CPU target and the problem is solved.
- Myth: the HPA counts a new pod as full capacity the moment it is created.
- Myth: autoscaling means you never need to plan capacity for known events.
- Myth: tuning scaleUp policies alone fixes every slow scale up.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only reading HPA events in a review | Minutes of Pending and image pull go unnoticed | Time every stage up to the first Ready pod |
| Huge images with many layers | Each fresh node spends a minute pulling | Use slim base images and keep layers lean |
| Readiness probe with a long initialDelaySeconds | Pods sit unused while the HPA undercounts load | Use a startupProbe and a quick readiness check |
| Placeholder priority below the autoscaler threshold | Placeholders never get nodes, so there is no headroom | Keep placeholder priority above podPriorityThreshold |
| A manual HPA and a ScaledObject on one Deployment | The two fight or KEDA refuses to manage it | Use exactly one autoscaler per workload |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why might scale up be slow even with an HPA? | Pending pods, node provisioning, image pull, app start, readiness |
| What are the default scaleUp rules? | No window, 4 pods or 100% every 15 seconds, selectPolicy Max |
| How does the HPA treat pods that are still starting? | For CPU, not Ready pods count as 0% during scale up to avoid overshoot |
| How do you handle a predictable spike? | Pre scale with a cron trigger or a raised minimum before it starts |
| How do you avoid waiting for new nodes? | Placeholder pods at negative priority that real pods preempt |

#### A weak answer and a strong one

> If scale up is slow I would lower the CPU target so the HPA scales earlier.

> I would time each stage first. In our market open incident the HPA reacted in 30 seconds but new machines took 4 minutes, image pulls 50 seconds and readiness 70 seconds. We pre scaled with a KEDA cron trigger, kept placeholder pods for headroom, cut the image and readiness time, and widened scaleUp to triple every 15 seconds. Time to 45 Ready pods went from seven minutes to under one.

The strong answer treats scale up as a pipeline, measures it and fixes the slowest link first.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 25 minutes.

- **Deploy:** `oc new-app registry.access.redhat.com/ubi9/httpd-24 --name=web` and `oc set resources deployment/web --requests=cpu=50m`.
- **Autoscale:** create an HPA for `web` with 1 to 10 pods and a 50% CPU target, keeping the default behavior.
- **Add load:** `oc run load --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never -- /bin/sh -c 'while true; do curl -s http://web:8080 > /dev/null; done'`.
- **Time it:** note when the first HPA event appears in `oc describe hpa web` and when each new pod shows 1/1 in `oc get pods -w`.
- **Change one thing:** add a readiness probe with `initialDelaySeconds: 40` and repeat. Compare how long the new pods take to help.

---

## 11. Key Takeaways

- Scale-up time runs from the traffic spike to the first Ready pod, and the HPA is only the first part.
- Default scaleUp has no window and allows 4 pods or 100% every 15 seconds, whichever is bigger.
- Pods that are not Ready count as 0% CPU during scale up, so slow readiness slows the maths too.
- Placeholder pods and pre scaling remove the minutes spent waiting for new machines.
- Measure each stage before tuning, then fix the slowest link.
- Next up is **Scale-down behavior**, which covers how pods and nodes are removed safely after the rush without flapping or dropping requests.
