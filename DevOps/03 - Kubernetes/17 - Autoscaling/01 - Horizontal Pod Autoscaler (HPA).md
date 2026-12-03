# Horizontal Pod Autoscaler (HPA)

*Kubernetes › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-horizontal-pod-autoscaler-hpa

Kartik was a platform engineer at a fantasy cricket startup in Pune. The `checkout` service, which saves a user's team and takes the entry fee, ran on Amazon EKS with a fixed 4 replicas. On a normal evening it handled about 600 requests per second and every pod sat at a comfortable 40% CPU. Nobody thought about scaling.

Then came an India versus Australia match. In the 15 minutes before the toss, traffic jumped to 3,800 requests per second. All four pods hit their CPU ceiling, p99 latency went from 180 ms to 6 seconds, and for 22 minutes about 9,000 users could not save their teams. Kartik scaled the Deployment to 24 replicas by hand at 7:20 PM, far too late. The next morning the CTO suggested running 24 replicas all day, which would have added roughly ₹1.4 lakh a month in idle nodes.

Kartik had a better idea: let Kubernetes add pods when load rises and remove them when it falls. That is exactly what the Horizontal Pod Autoscaler does, and this lesson follows Kartik setting it up properly.

![Map of this topic. A black header node, Horizontal Pod Autoscaler (HPA), points to a dashed box with six parts. What HPA does, more pods under load. Writing the YAML, min, max and target. The control loop, metrics, formula and replicas. Tuning behaviour, windows and policies. What it needs, metrics and requests. And interview questions, what they really ask.](../images/kubernetes-horizontal-pod-autoscaler-hpa/1796029247259-752371913.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Horizontal Pod Autoscaler Is

> 💡 **In one line**
> 
> The Horizontal Pod Autoscaler is a built in Kubernetes controller that watches a metric such as average CPU across a workload's pods and changes the replica count of a Deployment or StatefulSet so that the metric stays near a target you choose.

**Horizontal** means it scales out and in by changing the *number* of pods. It does not make any single pod bigger. Making pods bigger is vertical scaling, which is the next topic.

HPA is a normal Kubernetes object of kind `HorizontalPodAutoscaler` in the `autoscaling/v2` API, which has been stable since Kubernetes 1.23. It can target anything that exposes the `scale` subresource: Deployments, StatefulSets, ReplicaSets and many custom resources. It cannot scale a DaemonSet, because a DaemonSet runs exactly one pod per node by design.

---

## 2. How HPA Decides: The Control Loop and the Formula

HPA is not magic. It is a loop inside `kube-controller-manager` that runs every 15 seconds by default (the `--horizontal-pod-autoscaler-sync-period` flag). Each pass reads metrics, does one calculation and writes one number.

![HPA data flow from top to bottom. The kubelet on each node reads container CPU and memory. Metrics Server collects that usage about every 15 seconds. It is exposed as the metrics.k8s.io API through the API server. The HPA controller, shown in yellow, reads it every 15 seconds. It writes to the scale subresource, which sets the Deployment replicas. Finally the ReplicaSet adds or removes pods, for example 4 pods become 9, shown in black.](../images/kubernetes-horizontal-pod-autoscaler-hpa/1796029248086-209981599.png)

*HPA never starts pods itself. It only changes the replica count, and the normal Deployment machinery does the rest.*

The heart of HPA is one formula from the Kubernetes documentation:

```plaintext
desiredReplicas = ceil( currentReplicas x currentMetricValue / desiredMetricValue )
```

Say 6 pods average 82% CPU and the target is 60%. That gives 6 x 82 / 60 = 8.2, rounded up to 9 pods. If the ratio is within 10% of 1.0 (the default tolerance), HPA does nothing, which stops it from flapping over tiny changes.

![HPA decision steps. First row: read the current metric, average CPU 82% of request, then apply the formula, ceil of 6 times 82 divided by 60 equals 9, shown in yellow. Second row: check whether the ratio is within the 10% tolerance, if yes do nothing, then clamp and limit using min, max and behaviour rules, shown in yellow. Last step in black: update replicas, the Deployment goes from 6 to 9.](../images/kubernetes-horizontal-pod-autoscaler-hpa/1796029248757-224659419.png)

*One pass of the HPA loop. Every 15 seconds the same steps repeat.*

When you list several metrics, HPA computes a replica count for each one and picks the **highest**. So adding a second metric can only make it scale more, never less.

---

## 3. What HPA Needs Before It Works

Two things must be in place, and missing either one is the most common reason an HPA shows `<unknown>`.

- **Metrics Server:** a small cluster add on that serves the `metrics.k8s.io` API. EKS and self managed clusters need you to install it; GKE and AKS ship it by default.
- **Resource requests:** CPU utilization is measured as a percentage of the container's *request*. With no request, there is nothing to divide by, and HPA cannot compute a percentage.

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl -n kube-system rollout status deployment/metrics-server
kubectl -n shop top pods
```

*Install Metrics Server, wait for it, then check that live usage numbers appear.*

On Kartik's EKS cluster the output looked like this; your pod names and numbers will differ.

```plaintext
NAME                        CPU(cores)   MEMORY(bytes)
checkout-7d9c6b5f4d-2xkpl   212m         318Mi
checkout-7d9c6b5f4d-8hq4n   198m         305Mi
checkout-7d9c6b5f4d-mt7rz   205m         311Mi
checkout-7d9c6b5f4d-x9vwc   220m         322Mi
```

Each pod requests 500m CPU, so 212m is about 42% utilization. Here is the relevant part of the Deployment. Notice there is no `replicas` field, because the HPA will own that number.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop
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
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout:2.14.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*The CPU request of 500m is what the HPA percentage is measured against.*

---

## 4. Writing Your First HPA

The quick way is one command, which is fine for experiments:

```bash
kubectl -n shop autoscale deployment checkout --cpu-percent=60 --min=4 --max=30
```

For anything real, keep the HPA in Git as YAML next to the Deployment:

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: checkout
  namespace: shop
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
          averageUtilization: 60
```

*Keep average CPU near 60% of the request, never fewer than 4 pods, never more than 30.*

- **scaleTargetRef:** which workload to scale. It must match the Deployment's API version, kind and name exactly.
- **minReplicas and maxReplicas:** the floor and ceiling. The ceiling also caps your cloud bill if something goes wrong.
- **averageUtilization: 60:** the target. 60% leaves headroom for the 1 to 2 minutes it takes new pods to start and become ready.

---

## 5. Watching HPA Work

```bash
kubectl -n shop get hpa checkout --watch
```

With kubectl 1.30 or newer, the TARGETS column names the metric. During Kartik's next match it looked like this:

```plaintext
NAME       REFERENCE             TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
checkout   Deployment/checkout   cpu: 41%/60%   4         30        4          3d
checkout   Deployment/checkout   cpu: 96%/60%   4         30        4          3d
checkout   Deployment/checkout   cpu: 96%/60%   4         30        7          3d
checkout   Deployment/checkout   cpu: 71%/60%   4         30        7          3d
checkout   Deployment/checkout   cpu: 71%/60%   4         30        9          3d
checkout   Deployment/checkout   cpu: 58%/60%   4         30        9          3d
```

Read it line by line. At 96% on 4 pods the formula gives ceil(4 x 96 / 60) = 7. The new pods take some load, CPU falls to 71%, and ceil(7 x 71 / 60) = 9. At 58% the ratio is inside the 10% tolerance, so HPA holds at 9. For the full story, `describe` is better:

```bash
kubectl -n shop describe hpa checkout
```

```plaintext
Name:                                                  checkout
Namespace:                                             shop
Reference:                                             Deployment/checkout
Metrics:                                               ( current / target )
  resource cpu on pods  (as a percentage of request):  71% (355m) / 60%
Min replicas:                                          4
Max replicas:                                          30
Deployment pods:                                       7 current / 9 desired
Conditions:
  Type            Status  Reason              Message
  ----            ------  ------              -------
  AbleToScale     True    SucceededRescale    the HPA controller was able to update the target scale to 9
  ScalingActive   True    ValidMetricFound    the HPA was able to successfully calculate a replica count from cpu resource utilization (percentage of request)
  ScalingLimited  False   DesiredWithinRange  the desired count is within the acceptable range
Events:
  Type    Reason             Age   From                       Message
  ----    ------             ----  ----                       -------
  Normal  SuccessfulRescale  40s   horizontal-pod-autoscaler  New size: 9; reason: cpu resource utilization (percentage of request) above target
```

*Trimmed output. The three conditions tell you whether HPA can scale, whether it has a valid metric and whether min or max is holding it back.*

> **Note**
> 
> If `ScalingActive` is False with reason `FailedGetResourceMetric`, check Metrics Server and the container requests first. If `ScalingLimited` is True with `TooManyReplicas`, you have hit maxReplicas and need a higher ceiling or faster pods.

---

## 6. Tuning Scale Up and Scale Down

By default HPA scales up fast and scales down slowly. Scale down uses a 300 second **stabilization window**: HPA picks the highest recommendation from the last 5 minutes, so one quiet minute does not throw away pods you will need again. Scale up has no window by default and can add up to 100% of current pods or 4 pods every 15 seconds, whichever is more.

Kartik's traffic rose so sharply that 4 extra pods per step was not enough at low replica counts, and scaling down after the match was too aggressive. The `behavior` section fixes both:

```yaml
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      selectPolicy: Max
      policies:
        - type: Percent
          value: 100
          periodSeconds: 15
        - type: Pods
          value: 6
          periodSeconds: 15
    scaleDown:
      stabilizationWindowSeconds: 300
      policies:
        - type: Percent
          value: 20
          periodSeconds: 60
```

*Added under spec in the same HPA. Scale up by 100% or 6 pods per 15 seconds, whichever is more. Scale down by at most 20% per minute after a 5 minute window.*

| Field | Default | What Kartik set | Why |
|---|---|---|---|
| scaleUp stabilizationWindowSeconds | 0 | 0 | React at once when the toss happens |
| scaleUp policies | 100% or 4 pods per 15s | 100% or 6 pods per 15s | Grow faster from a small base |
| scaleDown stabilizationWindowSeconds | 300 | 300 | Ignore short dips between overs |
| scaleDown policies | 100% per 15s | 20% per 60s | Shrink gently after the match |
| selectPolicy | Max | Max | Use the policy that allows the bigger change |

---

## 7. Metric Types Compared

CPU is the easy start, but it is not always the right signal. A service waiting on a database can be overloaded at 30% CPU. HPA v2 supports five metric types:

| Type | What it reads | Example | Needs |
|---|---|---|---|
| Resource | CPU or memory averaged across all containers in the pod | averageUtilization: 60 | Metrics Server |
| ContainerResource | CPU or memory of one named container | Ignore a logging sidecar | Metrics Server, Kubernetes 1.30 or newer for stable |
| Pods | A custom per pod metric, averaged | http_requests_per_second: 150 | A custom metrics adapter such as Prometheus Adapter |
| Object | A metric on another Kubernetes object | Requests per second on an Ingress | A custom metrics adapter |
| External | A metric from outside the cluster | Messages waiting in an SQS queue | An external metrics adapter or KEDA |

```yaml
    - type: Pods
      pods:
        metric:
          name: http_requests_per_second
        target:
          type: AverageValue
          averageValue: "150"
```

*A second entry under metrics. HPA computes replicas for CPU and for requests per second and uses the larger result.*

> 💡 **Pick the metric that hurts first**
> 
> Ask what runs out first when this service is overloaded. For a CPU bound API it is CPU. For a queue worker it is queue length. For a service that waits on other services it is usually requests per second or in flight requests. Scale on that signal, and keep CPU as a safety net.

---

## 8. Kartik's Match Night, Done Properly

Here is what Kartik shipped before the next big match:

1. **Install Metrics Server** and confirm `kubectl top pods` works in the `shop` namespace.
2. **Set honest requests:** 500m CPU and 512Mi memory per pod, based on a week of `kubectl top` data.
3. **Remove replicas from the Deployment YAML** so Argo CD stops resetting the count the HPA chose.
4. **Create the HPA** with min 4, max 30, CPU at 60%, plus requests per second at 150 per pod through Prometheus Adapter.
5. **Tune behaviour** to scale up by 100% or 6 pods per 15 seconds and scale down by 20% per minute.
6. **Pre scale for known spikes:** a scheduled pipeline job raises the floor 30 minutes before each toss, because HPA reacts to load and cannot predict it.
7. **Load test** with k6 at 4,000 requests per second and watch `kubectl get hpa --watch`.

```bash
kubectl -n shop patch hpa checkout --type merge -p '{"spec":{"minReplicas":16}}'
```

*Run at 6:45 PM on match days. A second job sets it back to 4 at midnight.*

On the next India match, traffic peaked at 4,100 requests per second. The HPA held CPU between 55% and 70%, replicas peaked at 22, and p99 latency stayed under 300 ms. By 1 AM the service was back to 4 pods. The monthly cost increase was about ₹18,000 instead of ₹1.4 lakh.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: HPA reacts to load. For a spike you know is coming, pre scale with a higher minReplicas or a scheduled scaler.
- Reality: HPA only adds pods. If nodes are full, new pods stay Pending until a node autoscaler adds capacity.
- Reality: utilization is a percentage of the request, so wrong requests give wrong scaling.
- Reality: memory is a poor HPA signal for most apps because many runtimes do not release memory when load drops.

**❌ Cons**

- Myth: HPA handles any sudden spike instantly.
- Myth: HPA gives you more servers.
- Myth: 60% CPU means 60% of the node.
- Myth: scaling on memory works the same as scaling on CPU.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No CPU request on the container | HPA shows unknown and never scales | Always set requests on every container |
| Keeping replicas in the Deployment YAML | Every GitOps sync resets the count HPA chose | Remove replicas once an HPA owns the workload |
| minReplicas: 1 for a user facing API | One pod restart means a full outage | Use at least 2, often 3 across zones |
| Target utilization at 90% | No headroom while new pods start | Start around 60% to 70% and measure |
| HPA and VPA both on CPU | They fight and pods churn | Use VPA in recommendation mode or HPA on a custom metric |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does HPA calculate replicas? | ceil(current x currentMetric / target), 10% tolerance, highest result across metrics |
| Why does my HPA show unknown? | Metrics Server missing or no resource requests on the containers |
| How often does HPA run? | Every 15 seconds by default, in kube-controller-manager |
| Why is scale down slow? | The 300 second scale down stabilization window, tunable in behavior |
| Can HPA scale on queue length? | Yes, through External metrics with an adapter or KEDA |
| HPA scaled up but pods are Pending. Why? | Nodes are full; a cluster or node autoscaler must add capacity |

#### A weak answer and a strong one

> HPA automatically increases pods when CPU goes high and decreases them when CPU goes low.

> HPA is a controller in kube-controller-manager that runs every 15 seconds, reads metrics from the metrics API and sets replicas using ceil of current replicas times current over target, with a 10% tolerance. CPU utilization is relative to the request, so requests must be right. On our fantasy cricket checkout service I added a requests per second metric through Prometheus Adapter, tuned scale up to 6 pods per 15 seconds, and pre scaled minReplicas before each toss because HPA cannot predict a spike.

The strong answer explains the loop, the formula and the dependency on requests, then shows judgement about where HPA falls short.

---

## 11. Try This Today

This is the official HPA walkthrough, and it runs free on your laptop in about 20 minutes.

- **Start a cluster:** `minikube start` then `minikube addons enable metrics-server`. With kind, apply the Metrics Server manifest and add the `--kubelet-insecure-tls` argument.
- **Deploy the sample app:** `kubectl apply -f https://k8s.io/examples/application/php-apache.yaml`
- **Create the HPA:** `kubectl autoscale deployment php-apache --cpu-percent=50 --min=1 --max=10`
- **Generate load:** `kubectl run -i --tty load-generator --rm --image=busybox:1.28 --restart=Never -- /bin/sh -c "while sleep 0.01; do wget -q -O- http://php-apache; done"`
- **Watch it:** in a second terminal run `kubectl get hpa php-apache --watch`. Stop the load with Ctrl+C and time how long scale down takes. It should be a little over 5 minutes.

---

## 12. Key Takeaways

- HPA changes the number of pods to keep a metric near a target; it never makes a pod bigger.
- It runs every 15 seconds and uses ceil(current replicas x current metric / target) with a 10% tolerance.
- CPU utilization is a percentage of the request, so Metrics Server and honest requests are mandatory.
- The behavior section controls how fast it scales up and how gently it scales down.
- HPA reacts to load; pre scale for known spikes and pair it with node autoscaling for capacity.
- Next up is **Vertical Pod Autoscaler (Concept)**, which looks at the other direction: giving each pod the right amount of CPU and memory instead of more copies.
