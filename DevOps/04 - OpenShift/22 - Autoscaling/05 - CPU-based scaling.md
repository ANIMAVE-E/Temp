# CPU-based scaling

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cpu-based-scaling

Charvi was the only platform engineer on call at a movie ticket booking startup in Hyderabad when a big Telugu release opened for advance booking at 10 AM on a Friday. The seats service ran on OpenShift with four fixed pods. Within two minutes traffic was five times the normal level, every pod sat pinned at full CPU, and the p95 response time climbed from 300 milliseconds to 6 seconds. By 10:25 the team had counted about 2,300 failed bookings, roughly ₹6 lakh in lost tickets.

The strange part was that an autoscaler already existed. Someone had run `oc autoscale` weeks earlier with a 70% CPU target. During the whole spike, `oc get hpa` showed `cpu: <unknown>/70%` and the replica count never moved from 4. The containers had no CPU request, so the autoscaler had nothing to measure against. Charvi spent the weekend learning exactly how CPU-based scaling works, and this lesson follows the same path.

![Map of this topic. A black header node, CPU-based scaling, points to six parts in a dashed box. Requests as ruler, usage over request. Watching it work, get and describe hpa. Replica formula, ceil and tolerance. Spikes and limits, readiness and throttling. Setting it up, Deployment and HPA. Interview questions, what they really ask.](../images/openshift-cpu-based-scaling/1796032469435-654809733.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CPU-Based Scaling Actually Is

> 💡 **In one line**
> 
> CPU-based scaling is a HorizontalPodAutoscaler that adds or removes pod replicas so the average CPU use of the pods stays close to a target you choose, usually written as a percentage of each container's CPU request.

CPU is the oldest and most common signal for horizontal scaling. For most web APIs, more requests means more work for the processor, so CPU climbs and falls with traffic. The HPA is a built in Kubernetes controller, and OpenShift ships it with no extra operator to install. The cluster monitoring stack already provides the resource metrics it reads.

The important word is *horizontal*. The HPA does not make a pod bigger. It changes the `replicas` field of a Deployment, StatefulSet or other scalable resource, and the scheduler places the new pods. Making a single pod bigger is the job of the Vertical Pod Autoscaler, which you met earlier in this module.

---

## 2. How the HPA Measures and Decides

The CPU request is the ruler. Utilization is the pod's current CPU use divided by the sum of its containers' CPU requests. A pod using 350m with a 500m request is at 70%. The same 350m against a 1 CPU request is only 35%. That is why Charvi's autoscaler was stuck: with no request, there is no denominator.

| CPU request | Current use | Utilization | Against a 60% target |
|---|---|---|---|
| 500m | 300m | 60% | On target, no change |
| 500m | 700m | 140% | Scale up |
| 500m | 150m | 30% | Scale down, after a wait |
| 1 (1000m) | 700m | 70% | Small scale up |
| Not set | 700m | Unknown | HPA cannot act at all |

Every 15 seconds by default, the HPA controller reads the average utilization of the target's pods and applies one formula:

```plaintext
desiredReplicas = ceil( currentReplicas x currentUtilization / targetUtilization )
```

*The whole decision fits in one line. ceil rounds up to the next whole pod.*

With 4 pods at 140% and a 60% target, that is ceil(4 x 140 / 60) = ceil(9.33) = 10 pods. If the ratio is within a 10% tolerance of 1.0, the HPA does nothing, which stops it from reacting to tiny wobbles. Scaling down also waits for a stabilization window of 300 seconds by default, so a short dip does not remove pods that will be needed a minute later.

![How CPU-based scaling flows, in two rows. Top row: the kubelet measures CPU on each node, which is exposed through the metrics API metrics.k8s.io, which the HPA controller reads every 15 seconds, highlighted in yellow. Bottom row: the formula compares usage over request with the target, also in yellow, then the scale subresource sets the Deployment replicas, and finally new pods are scheduled and made ready, shown in black.](../images/openshift-cpu-based-scaling/1796032470493-654969060.png)

*The HPA never starts pods itself. It only changes the replica count, and the Deployment does the rest.*

---

## 3. Setting It Up Hands On

First, the workload needs a CPU request on every container. Here is the seats service as Charvi fixed it. There is no CPU limit on purpose, which section 6 explains.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: seats-api
  namespace: booking
spec:
  replicas: 4
  selector:
    matchLabels:
      app: seats-api
  template:
    metadata:
      labels:
        app: seats-api
    spec:
      containers:
        - name: seats-api
          image: image-registry.openshift-image-registry.svc:5000/booking/seats-api:2.8.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            initialDelaySeconds: 20
            periodSeconds: 5
```

*The CPU request of 500m is what the HPA divides by. The readiness probe matters for scaling too.*

Next, the HPA itself, using the stable `autoscaling/v2` API:

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: seats-api
  namespace: booking
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: seats-api
  minReplicas: 4
  maxReplicas: 20
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
```

*Keep at least 4 pods, never more than 20, and aim for an average of 60% of the CPU request.*

- **scaleTargetRef:** the resource whose replica count the HPA owns. Do not also set replicas by hand in a pipeline, or the two will fight.
- **minReplicas and maxReplicas:** the floor and the ceiling. The ceiling is your cost and quota guard.
- **type: Resource with name: cpu:** use the built in CPU metric for the whole pod.
- **averageUtilization: 60:** a percentage of the request. A target of 60 to 70 leaves headroom while new pods start.

```bash
oc apply -f seats-api-hpa.yaml
oc autoscale deployment/seats-api --min=4 --max=20 --cpu-percent=60 -n booking
```

*Apply the YAML, or use the one line shortcut. Use one or the other, because both create an HPA named seats-api.*

Keep the YAML in Git with the Deployment. The `oc autoscale` shortcut is handy in a lab, but a file in the repository is what survives a cluster rebuild.

---

## 4. Watching It Work

These outputs come from an OpenShift 4.18 cluster during a load test; your numbers will differ. Start with the summary view and watch it change.

```bash
oc get hpa seats-api -n booking -w
```

```plaintext
NAME        REFERENCE              TARGETS         MINPODS   MAXPODS   REPLICAS   AGE
seats-api   Deployment/seats-api   cpu: 41%/60%    4         20        4          3d
seats-api   Deployment/seats-api   cpu: 140%/60%   4         20        4          3d
seats-api   Deployment/seats-api   cpu: 140%/60%   4         20        8          3d
seats-api   Deployment/seats-api   cpu: 95%/60%    4         20        10         3d
seats-api   Deployment/seats-api   cpu: 58%/60%    4         20        10         3d
```

Notice the jump from 4 to 8 before 10. By default the HPA can at most double the pods or add 4 pods every 15 seconds, whichever is more. The next topic, scaling policies, shows how to change that.

#### See what each pod is using

```bash
oc adm top pods -n booking -l app=seats-api
```

```plaintext
NAME                         CPU(cores)   MEMORY(bytes)
seats-api-6c9b7d8f5-2xkqp    296m         598Mi
seats-api-6c9b7d8f5-7hm4d    281m         603Mi
seats-api-6c9b7d8f5-b9t2w    302m         611Mi
seats-api-6c9b7d8f5-qq8zl    288m         590Mi
```

#### Read the reasons

```bash
oc describe hpa seats-api -n booking
```

```plaintext
Name:                                                  seats-api
Namespace:                                             booking
Reference:                                             Deployment/seats-api
Metrics:                                               ( current / target )
  resource cpu on pods  (as a percentage of request):  58% (290m) / 60%
Min replicas:                                          4
Max replicas:                                          20
Deployment pods:                                       10 current / 10 desired
Conditions:
  Type            Status  Reason              Message
  ----            ------  ------              -------
  AbleToScale     True    ReadyForNewScale    recommended size matches current size
  ScalingActive   True    ValidMetricFound    the HPA was able to successfully calculate a replica count from cpu resource utilization (percentage of request)
  ScalingLimited  False   DesiredWithinRange  the desired count is within the acceptable range
Events:
  Type    Reason             Age    From                       Message
  ----    ------             ----   ----                       -------
  Normal  SuccessfulRescale  6m10s  horizontal-pod-autoscaler  New size: 8; reason: cpu resource utilization (percentage of request) above target
  Normal  SuccessfulRescale  5m55s  horizontal-pod-autoscaler  New size: 10; reason: cpu resource utilization (percentage of request) above target
```

The three conditions are your health check. `ScalingActive False` means the HPA cannot read a metric. `ScalingLimited True` means it wants more pods than `maxReplicas` allows. When requests are missing, the event says so plainly:

```plaintext
Warning  FailedGetResourceMetric  horizontal-pod-autoscaler  failed to get cpu utilization: missing request for cpu in container "seats-api" of Pod "seats-api-5f7c9b6d4-k2x8n"
```

---

## 5. Choosing the Right Kind of CPU Target

The `autoscaling/v2` API gives you three ways to express a CPU goal.

| Target style | YAML shape | Best for | Watch out for |
|---|---|---|---|
| Utilization of the pod | type: Resource, averageUtilization: 60 | Most single container apps | Changing the request changes the meaning |
| Average value | type: Resource, averageValue: 300m | When you think in millicores, not percent | Must be updated if pods are resized |
| One container only | type: ContainerResource, container: seats-api | Pods with sidecars, such as a service mesh proxy | Needs the container name to match exactly |

The `ContainerResource` type is stable since Kubernetes 1.30. It helps when a busy sidecar or an idle one hides the real load of the app container.

```yaml
  metrics:
    - type: ContainerResource
      containerResource:
        name: cpu
        container: seats-api
        target:
          type: Utilization
          averageUtilization: 60
```

*Swap this metrics block into the HPA to scale only on the seats-api container's CPU.*

---

## 6. Startup Spikes, Readiness and CPU Limits

Java and .NET services often burn a lot of CPU in their first minute while classes load and the JIT compiler warms up. If the HPA counted that, every new pod would look overloaded and trigger even more pods. The controller handles this by setting aside CPU samples from pods that are still starting or not yet ready. That protection only works if your readiness probe is honest. A probe that reports ready before the app can serve traffic sends users to cold pods and feeds misleading numbers into the formula.

CPU limits are the other trap. A limit caps a container through CFS throttling. If the limit equals the request, utilization can never go much above 100%, so the HPA sees a calm 100% while users see slow responses. Many teams set a CPU request and no CPU limit for latency sensitive services, and guard the namespace with a ResourceQuota instead. If your platform team requires limits, keep them well above the request.

![Charvi's sale with CPU-based scaling, in two rows. Top row: at 10:00 AM the sale opens and traffic jumps five times. Four pods run at 700m, which is 140% of the 500m request, in yellow. Desired replicas are ceil of 4 times 140 divided by 60, which is 10, in yellow. Bottom row: the HPA scales up from 4 to 8, then to 10. The new pods pass readiness and load spreads out. CPU settles near 58% and bookings keep flowing, shown in black.](../images/openshift-cpu-based-scaling/1796032471288-823535302.png)

*The formula turns a CPU reading into a replica count in a single step.*

> 💡 **What really fixed it**
> 
> The autoscaler was never broken. It was blind. Adding a CPU request gave it a ruler, an honest readiness probe gave it clean numbers, and removing the tight CPU limit let it see the real load.

---

## 7. Charvi's Next Release, Done Properly

Three weeks later another big film opened for booking. This time Charvi prepared the night before.

1. **Measure a baseline:** a load test showed one pod handles about 120 requests per second at 300m CPU.
2. **Set the ruler:** a CPU request of 500m on the seats container and no CPU limit.
3. **Fix readiness:** the probe now hits `/actuator/health/readiness`, which only passes after the database pool is up.
4. **Create the HPA:** min 4, max 20, target 60% utilization, committed to Git with the Deployment.
5. **Check headroom:** the namespace quota and node capacity had room for 20 pods at 500m each, which is 10 CPU.
6. **Watch it live:** `oc get hpa -w` showed 4 to 8 to 10, then 16 at the peak, and p95 stayed under 450 milliseconds.

Zero failed bookings were traced to the seats service that morning. By 1 PM the HPA had scaled back to 4 pods on its own.

---

## 8. Common Myths

**✅ Pros**

- Reality: utilization is measured against the CPU request, not the node's total CPU.
- Reality: the HPA reacts in about 15 seconds, but new pods still need time to start and pass readiness.
- Reality: a target near 60 to 70% leaves room for traffic while new pods start.
- Reality: CPU works well for compute bound APIs, but queue workers often need custom metrics.

**❌ Cons**

- Myth: 70% CPU means 70% of the whole node.
- Myth: autoscaling is instant, so you can run with no headroom.
- Myth: a 95% target saves the most money with no downside.
- Myth: CPU is the right signal for every workload.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No CPU request on containers | TARGETS shows unknown and nothing scales | Set a CPU request on every container in the pod |
| CPU limit equal to request | Throttling hides real load from the HPA | Drop the limit or keep it well above the request |
| Readiness probe that passes too early | Cold pods get traffic and skew the numbers | Probe a real readiness endpoint |
| maxReplicas higher than quota allows | Pods stay Pending during the spike | Size quota and nodes for the maximum |
| Pipeline also sets replicas | Every deploy resets the HPA's choice | Remove replicas from the applied manifest or let the HPA own it |

---

## 10. Interview Questions on This Topic

CPU scaling questions come up in almost every Kubernetes or OpenShift round, often followed by a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| How does the HPA compute replicas? | ceil of current replicas times current over target, 10% tolerance, 15 second loop |
| Utilization of what? | Of the container CPU requests, summed per pod and averaged across pods |
| TARGETS shows unknown. Why? | Missing CPU request, metrics not ready yet, or wrong scaleTargetRef |
| Why can CPU limits hurt autoscaling? | Throttling caps observed usage near the limit, so load looks lower than it is |
| When is CPU the wrong signal? | Queue consumers, IO bound or memory bound apps; use custom metrics |

#### A weak answer and a strong one

> The HPA checks CPU and adds pods when it goes above 70 percent.

> The HPA reads CPU usage as a percentage of each container's request, every 15 seconds, and sets replicas to ceil of current replicas times current over target utilization, ignoring changes within 10%. It needs requests, so a missing request shows unknown. I avoid tight CPU limits because throttling hides load, and I keep the target near 60% so new pods have time to warm up. On a ticket sale it took us from 4 to 16 pods with p95 under 450 ms.

The strong answer names the formula, the dependency on requests and one real trap, then ends with a measured result.

---

## 11. Try This Today

You can practise this for free on the Developer Sandbox for Red Hat OpenShift or on OpenShift Local. Plan about 30 minutes.

- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --port=8080`, then `oc set resources deployment/web --requests=cpu=100m`.
- **Autoscale:** `oc autoscale deployment/web --min=1 --max=5 --cpu-percent=50`.
- **Load it:** `oc expose deployment/web`, then run `oc run load --rm -it --image=registry.access.redhat.com/ubi9/ubi -- bash -c 'while true; do curl -s web:8080 > /dev/null; done'`.
- **Watch:** `oc get hpa web -w` in another terminal and note when replicas change and why. Then remove the CPU request and see the TARGETS column turn to unknown.

---

## 12. Key Takeaways

- CPU-based scaling adds or removes replicas to keep average CPU near a target.
- Utilization is measured against the CPU request, so every container needs one.
- The formula is ceil of current replicas times current over target, checked every 15 seconds with a 10% tolerance.
- Honest readiness probes and loose or no CPU limits keep the numbers truthful.
- oc describe hpa shows the conditions and events that explain every decision.
- Next up is **Memory-based scaling**, which shows when memory is a useful scaling signal and why it often refuses to scale back down.
