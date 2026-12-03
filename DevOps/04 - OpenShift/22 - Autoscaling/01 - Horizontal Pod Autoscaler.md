# Horizontal Pod Autoscaler

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-horizontal-pod-autoscaler-2

Harsh was a DevOps engineer at a food delivery startup in Hyderabad. The `menu-api` service, which loads restaurant menus and prices, ran as a fixed 6 pods on OpenShift. Most of the day it was fine. Then lunch arrived. Between 12:30 and 2 PM traffic rose to five times the morning level, p95 latency jumped from 180 ms to 3.8 seconds, and about 9% of menu loads timed out. Hungry users do not wait; they open another app.

The first fix was simple and expensive. The team raised the Deployment to 20 replicas and left it there. Lunch was smooth again, but at 3 AM twenty pods sat at 4% CPU, and the extra worker nodes added about ₹2.1 lakh a month to the cloud bill. The finance team noticed within one billing cycle.

What Harsh needed was a service that grows for lunch and dinner and shrinks at night, without anyone watching a dashboard. That is exactly what the Horizontal Pod Autoscaler does.

![Map of this topic. A black header node, Horizontal Pod Autoscaler, points to a dashed box with six parts in two rows. The control loop, every 15 seconds. Requests first, because utilization needs a base. Creating an HPA, with oc autoscale and YAML. Scaling behavior, fast up and slow down. Harsh's lunch rush, from 6 fixed pods to between 4 and 18. Interview questions, what they really ask.](../images/openshift-horizontal-pod-autoscaler-2/1796032909839-409838618.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Horizontal Pod Autoscaler Is

> 💡 **In one line**
> 
> The Horizontal Pod Autoscaler (HPA) is a Kubernetes controller, built into OpenShift, that watches a metric such as average CPU utilization across a workload's pods and changes the number of replicas of a Deployment, StatefulSet or other scalable resource to keep that metric near a target you set.

Horizontal means more or fewer copies of the same pod. Each pod keeps the same size. That is different from vertical scaling, which gives each pod more CPU and memory, and from cluster scaling, which adds worker nodes. In practice all three work together.

| Autoscaler | What it changes | Driven by | Where it comes from on OpenShift |
|---|---|---|---|
| Horizontal Pod Autoscaler | Number of pods | CPU, memory or custom metrics | Built in, autoscaling/v2 API |
| Vertical Pod Autoscaler | CPU and memory requests per pod | Observed usage over time | Vertical Pod Autoscaler Operator |
| Custom Metrics Autoscaler | Number of pods, including down to zero | Queues, Prometheus queries, events | Custom Metrics Autoscaler Operator, based on KEDA |
| Cluster autoscaler | Number of worker nodes | Pods that cannot be scheduled | ClusterAutoscaler and MachineAutoscaler resources |

---

## 2. How the HPA Decides: The Control Loop

The HPA controller runs a loop, by default every 15 seconds. Each time, it reads the current metric for the pods, compares it to the target, and calculates how many replicas it wants.

```plaintext
desiredReplicas = ceil( currentReplicas x currentMetricValue / targetMetricValue )

At 12:31:  ceil( 6 x 128% / 65% ) = ceil( 11.8 ) = 12 replicas
```

*The core formula from the Kubernetes HPA algorithm, with Harsh's lunch time numbers.*

![The HPA control loop in two rows. First row: menu-api pods are busy at lunch; the metrics API, metrics.k8s.io, serves their CPU usage; the HPA controller, highlighted in yellow, reads it every 15 seconds. Second row: the formula, highlighted in yellow, ceil of 6 times 128 divided by 65; the scale subresource gets replicas: 12; and the final black node, the Deployment starts 6 new pods.](../images/openshift-horizontal-pod-autoscaler-2/1796032911380-654126152.png)

*The HPA never starts pods itself. It only changes the replica count, and the Deployment does the rest.*

- **Tolerance:** if the ratio of current to target is within 10%, the HPA does nothing. This stops tiny wobbles from causing constant changes.
- **Not ready pods:** pods that are still starting are treated carefully, so a slow starting pod does not trigger a second wave of scale up.
- **Several metrics:** when you give more than one metric, the HPA calculates replicas for each and uses the highest.
- **Limits:** the result is always kept between `minReplicas` and `maxReplicas`.

---

## 3. Requests First: Utilization Needs a Base

CPU utilization in an HPA is a percentage of the pod's **request**, not of the node and not of the limit. A pod requesting 500m that uses 640m is at 128%. If the container has no CPU request, there is nothing to divide by, and the HPA cannot work.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: menu-api
  namespace: food
spec:
  selector:
    matchLabels:
      app: menu-api
  template:
    metadata:
      labels:
        app: menu-api
    spec:
      containers:
        - name: menu-api
          image: quay.io/example/menu-api:3.2.0
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 768Mi
```

*No replicas field on purpose. Once an HPA owns the replica count, a fixed number in Git would fight it on every sync.*

Without a request, `oc describe hpa` shows the target as `<unknown>` and an event like *failed to get cpu utilization: missing request for cpu*. That one line is the most common reason a new HPA does nothing.

---

## 4. Creating an HPA

The quick way is one command. Newer clients may suggest a replacement for the `--cpu-percent` flag; the YAML below works the same everywhere.

```bash
oc autoscale deployment/menu-api -n food --min=4 --max=24 --cpu-percent=65
```

For anything that lives in Git, write the resource yourself with the `autoscaling/v2` API. This is the HPA Harsh committed.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: menu-api
  namespace: food
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: menu-api
  minReplicas: 4
  maxReplicas: 24
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 65
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      policies:
        - type: Percent
          value: 100
          periodSeconds: 30
    scaleDown:
      stabilizationWindowSeconds: 600
      policies:
        - type: Pods
          value: 2
          periodSeconds: 60
```

*Target 65% average CPU, between 4 and 24 pods, with custom scale up and scale down speed.*

- **scaleTargetRef:** the workload to scale. It must support the scale subresource, as Deployments and StatefulSets do.
- **minReplicas: 4:** enough to survive losing a node and to absorb the first seconds of a spike while new pods start.
- **averageUtilization: 65:** leaves headroom, so pods are not already at 100% while new ones are still starting.
- **maxReplicas: 24:** a safety cap, so a bug or a traffic flood cannot fill the whole cluster or the bill.

You can also create an HPA in the web console from the Deployment's **Actions** menu with **Add HorizontalPodAutoscaler**. Then check it. On a cluster with this HPA the output looks like this; your numbers will differ.

```bash
oc get hpa -n food
```

```plaintext
NAME       REFERENCE             TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
menu-api   Deployment/menu-api   cpu: 38%/65%   4         24        4          2d
```

---

## 5. Scaling Behavior: Fast Up, Slow Down

By default the HPA scales up with no waiting, adding up to 100% more pods or 4 pods every 15 seconds, whichever is more. It scales down only after a 5 minute stabilization window, using the highest recommendation seen in that window. The `behavior` block lets you tune both.

![Scaling behavior as a tree. A black node, load changes, splits in two. Load rises, with no stabilization window, highlighted in yellow, leads to doubling the pods at most every 30 seconds. Load falls, with a 600 second stabilization window, leads to removing 2 pods at most every 60 seconds. Both lead to a final black node: fast to protect users, slow to avoid flapping.](../images/openshift-horizontal-pod-autoscaler-2/1796032923408-452281920.png)

*Scale up quickly because users are waiting. Scale down slowly because the next spike may be minutes away.*

| Setting | Default | Harsh's value | Why |
|---|---|---|---|
| scaleUp stabilization | 0 seconds | 0 seconds | React to lunch traffic at once |
| scaleUp policy | 100% or 4 pods per 15 s, the larger | 100% per 30 s | Give new pods time to warm up before adding more |
| scaleDown stabilization | 300 seconds | 600 seconds | Orders come in waves; avoid flapping between them |
| scaleDown policy | 100% per 15 s | 2 pods per 60 s | Shrink gently so a sudden return of traffic is still served |

> **Note**
> 
> Memory is a poor HPA metric for most JVM and Node.js services. Their memory grows with load but rarely drops when load falls, so the HPA scales up and then never scales back down. Use CPU, request rate or a queue length instead.

---

## 6. Watching It Work

`oc describe hpa` is where you see why the HPA did what it did. This is a trimmed output from 12:31 on the first day; your numbers will differ.

```bash
oc describe hpa menu-api -n food
```

```plaintext
Name:                                                  menu-api
Namespace:                                             food
Reference:                                             Deployment/menu-api
Metrics:                                               ( current / target )
  resource cpu on pods  (as a percentage of request):  128% (640m) / 65%
Min replicas:                                          4
Max replicas:                                          24
Deployment pods:                                       6 current / 12 desired
Conditions:
  Type            Status  Reason              Message
  ----            ------  ------              -------
  AbleToScale     True    SucceededRescale    the HPA controller was able to update the target scale to 12
  ScalingActive   True    ValidMetricFound    the HPA was able to successfully calculate a replica count from cpu resource utilization (percentage of request)
  ScalingLimited  False   DesiredWithinRange  the desired count is within the acceptable range
Events:
  Type    Reason             Age   From                       Message
  ----    ------             ----  ----                       -------
  Normal  SuccessfulRescale  20s   horizontal-pod-autoscaler  New size: 12; reason: cpu resource utilization (percentage of request) above target
```

| Condition | If True | If False, look at |
|---|---|---|
| AbleToScale | The HPA can read and change the scale | RBAC, or a scaleTargetRef that points to the wrong name |
| ScalingActive | Metrics are available and valid | Missing requests, or metrics not served for these pods |
| ScalingLimited | Desired count hit min or max | Raise maxReplicas or check why load is so high |

If the HPA asks for more pods but they stay Pending, the cluster is out of room. That is the job of the cluster autoscaler with a MachineAutoscaler on the worker MachineSet, not of the HPA.

---

## 7. Harsh's Rollout, Start to Finish

1. **Measure:** one pod handles about 70 requests a second at 65% of a 500m CPU request, found with a load test in staging.
2. **Set requests:** add `cpu: 500m` and `memory: 768Mi` to the container, and remove `replicas` from the Deployment in Git.
3. **Create the HPA:** min 4, max 24, target 65%, fast scale up and a 10 minute scale down window.
4. **Make room:** add a MachineAutoscaler so new worker nodes appear when HPA pods cannot be scheduled.
5. **Test:** replay lunch traffic in staging and watch `oc get hpa -w` go from 4 to 17 replicas in about two minutes.
6. **Alert:** page someone only if `ScalingLimited` stays True at max replicas for 10 minutes.

> 💡 **What changed**
> 
> At the next lunch rush menu-api grew from 4 to 18 pods by 12:34 and p95 latency stayed under 250 ms. By 3 PM it was back to 6, and overnight it sat at 4. The extra ₹2.1 lakh a month shrank to about ₹45,000, and nobody had to touch the replica count again.

---

## 8. Common Myths

**✅ Pros**

- Reality: utilization is measured against the request, so without requests the HPA cannot calculate anything.
- Reality: HPA adds pods only; if nodes are full they stay Pending until the cluster autoscaler adds nodes.
- Reality: scale up takes time, because new pods must start and pass readiness, so keep headroom with min replicas and a sensible target.
- Reality: with GitOps, remove replicas from the manifest so Argo CD and the HPA do not fight.

**❌ Cons**

- Myth: the HPA works on any Deployment straight away.
- Myth: the HPA makes the cluster bigger when load grows.
- Myth: autoscaling means users never see a slow request during a spike.
- Myth: keeping replicas: 6 in Git is harmless once an HPA exists.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No CPU request on the container | Target shows unknown and nothing scales | Set requests based on measured usage |
| minReplicas: 1 for a user facing API | One pod takes the whole first spike, or a node loss takes the service down | Use at least 2, often 3 or more |
| Scaling a JVM service on memory | Pods scale up and never come back down | Scale on CPU or a request or queue metric |
| replicas kept in the Git manifest | Every sync resets the count the HPA chose | Remove replicas or ignore it in the GitOps tool |
| Target at 90% or more | Pods are saturated before new ones are ready | Start around 60 to 70% and tune with data |

---

## 10. Interview Questions on This Topic

HPA questions are standard in OpenShift and Kubernetes interviews, often with a small calculation.

| Question | What a strong answer includes |
|---|---|
| How does the HPA calculate replicas? | ceil of current replicas times current metric over target, 10% tolerance, highest across metrics, clamped to min and max |
| Why does my HPA show unknown? | Missing CPU request or metrics not available; check oc describe hpa conditions and events |
| Why does scale down take so long? | Default 300 second stabilization window, tunable in behavior.scaleDown |
| HPA vs VPA vs cluster autoscaler? | Pod count, pod size and node count; they solve different problems |
| When would you not use CPU? | Queue workers or IO bound apps; use the Custom Metrics Autoscaler on queue length or request rate |

#### A weak answer and a strong one

> HPA automatically adds pods when CPU is high and removes them when it is low.

> The HPA controller checks metrics every 15 seconds and sets replicas to the ceiling of current replicas times current utilization over target, where utilization is a percentage of the pod's CPU request. With 6 pods at 128% and a 65% target it asks for 12. It scales up quickly and waits 5 minutes before scaling down by default, which I tune in the behavior block. I always set requests, keep at least 3 replicas for user facing APIs, and pair it with the cluster autoscaler so new pods have nodes to land on.

The strong answer shows the formula with numbers, knows the defaults and links HPA to requests and node capacity.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift supports HPAs, so you can watch one scale in about 20 minutes.

- **Deploy:** run `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --port=8080`, then `oc set resources deployment/web --requests=cpu=50m,memory=64Mi` and `oc expose deployment/web`.
- **Autoscale:** run `oc autoscale deployment/web --min=1 --max=5 --cpu-percent=30` and check `oc get hpa` until the target shows a number instead of unknown.
- **Load it:** in a second terminal run `oc run load --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never -- sh -c 'while true; do curl -s http://web:8080 >/dev/null; done'`.
- **Watch:** run `oc get hpa web -w`, see replicas rise, then delete the load pod and time how long scale down takes.

---

## 12. Key Takeaways

- The HPA changes the number of pods to keep a metric, usually average CPU utilization, near a target.
- The formula is the ceiling of current replicas times current over target, checked every 15 seconds with a 10% tolerance.
- CPU utilization is a percentage of the request, so requests are required for the HPA to work.
- The behavior block controls speed: scale up fast for users, scale down slowly to avoid flapping.
- HPA needs node capacity from the cluster autoscaler, and a Git manifest without a fixed replicas field.
- Next up is **Vertical Pod Autoscaler**, which learns how much CPU and memory each pod really needs and sets the requests that the HPA depends on.
