# Scaling policies

*OpenShift › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-scaling-policies

Advik is a platform engineer at a food delivery startup in Hyderabad. The orders API runs on an OpenShift 4.18 cluster on AWS, and every weekday the lunch rush pushes it from 400 to about 3,000 requests per second between 12:20 PM and 12:40 PM. The team had set up a Horizontal Pod Autoscaler with 6 to 40 pods and a 60% CPU target, and for months it seemed fine.

Then one Tuesday the HPA did exactly what it was told, too well. At 12:24 PM it went from 6 pods to 30 in about 30 seconds. Every new pod loads the restaurant menu cache when it starts, which is 40 seconds of heavy queries. With 24 pods warming up together, the PostgreSQL primary hit 100% CPU, order queries took 8 seconds and checkout failed for 3 minutes. At 1:15 PM the HPA cut the same 30 pods down to 9 in one step, the late lunch wave arrived ten minutes later, and the whole storm repeated. About 1,900 orders failed that day, roughly ₹6.6 lakh of food that never left the kitchens.

Nothing was broken in the HPA. It was missing a speed limit. This lesson is about that speed limit: scaling policies.

![Map of this topic. A black header node named Scaling policies points to six parts. What a policy is, a speed limit for the HPA. Pods, Percent, period and selectPolicy. How limits are applied, the defaults and the maths. Writing policies, YAML and oc patch. Advik's lunch rush, 6 pods to 30, calmly. And interview questions, what they really ask.](../images/openshift-scaling-policies/1796032538082-181411828.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scaling Policies Are

> 💡 **In one line**
> 
> Scaling policies are rules in the `behavior` section of an HPA that cap how many pods can be added or removed within a time period, so the replica count changes at a pace your app and everything behind it can handle.

An HPA does two separate jobs. First it works out *how many* pods the metric says you need. Then it decides *how fast* to get there. The first job is the formula you met in earlier lessons. The second job belongs to the `behavior` field of the `autoscaling/v2` API, and policies are the main tool inside it.

`behavior` has two independent halves, `scaleUp` and `scaleDown`. Each half can hold a stabilization window, a list of policies and a `selectPolicy` that says how to combine them. Because the halves are separate, you can scale up fast and down slowly, or the other way round.

> The metric decides where you are going. The policies decide how fast you are allowed to drive.

---

## 2. The Parts of a Policy

Every policy is three fields. A list can hold several policies, and `selectPolicy` picks among them.

| Field | Allowed values | Meaning |
|---|---|---|
| type | Pods or Percent | Limit by a fixed number of pods, or by a share of the current count |
| value | A whole number above 0 | 4 pods, or 100 percent, and so on |
| periodSeconds | 1 to 1800 | The time window the limit applies to, at most 30 minutes |
| selectPolicy | Max (default), Min, Disabled | Use the policy allowing the biggest change, the smallest change, or no change in this direction |
| stabilizationWindowSeconds | 0 to 3600 | How far back the HPA looks at earlier recommendations before acting |

- **Pods:** good for protecting something with a fixed capacity, like a database that can only take so many warm ups at once.
- **Percent:** good for growing in proportion. Doubling 4 pods adds 4, doubling 40 adds 40.
- **Max:** the generous choice. With two policies, the HPA uses whichever allows more movement.
- **Min:** the careful choice. The HPA uses whichever allows less movement.
- **Disabled:** switches that direction off completely. `scaleDown.selectPolicy: Disabled` means the HPA never removes pods.

---

## 3. The Defaults and How Limits Are Applied

If you leave `behavior` out, Kubernetes fills in these defaults. You can see them in `oc describe hpa` even when your YAML never mentioned them.

```yaml
behavior:
  scaleUp:
    stabilizationWindowSeconds: 0
    selectPolicy: Max
    policies:
      - type: Pods
        value: 4
        periodSeconds: 15
      - type: Percent
        value: 100
        periodSeconds: 15
  scaleDown:
    stabilizationWindowSeconds: 300
    selectPolicy: Max
    policies:
      - type: Percent
        value: 100
        periodSeconds: 15
```

*The default behavior of every autoscaling/v2 HPA.*

Scaling up, the HPA may add 4 pods or double the count every 15 seconds, whichever is bigger, and it does not wait. Scaling down, it waits for 5 minutes of lower recommendations, and then it may remove everything above `minReplicas` in a single 15 second period. That is exactly what hit Advik: 6 to 12 to 24 to 30 in about 30 seconds on the way up, and 30 straight to 9 on the way down.

The controller runs every 15 seconds and follows the same order each time.

![Pipeline from top to bottom: metrics show CPU at 118% of request, the raw desired count is ceil of 12 times 118 divided by 60, which is 24, then the stabilization window smooths recent answers, then scaling policies, highlighted in yellow, allow at most 18 now, then the min and max clamp keeps the count between 6 and 40, and finally the Deployment, in black, has its replicas set to 18.](../images/openshift-scaling-policies/1796032539583-953591024.png)

*Policies sit between the formula and the Deployment. They never change the target, only the step size.*

A policy limit is measured from the replica count at the start of its period. The HPA remembers its recent scale events, so if it already added 6 pods in the last 30 seconds and the policy allows 6, it waits. Percent results are rounded so that any value above zero allows at least one pod of movement. Scaling up rounds up, so 100% of 5 pods allows 10. Scaling down rounds the remaining count down, so 20% off 9 pods leaves 7.

![Decision diagram. A black node says 12 pods now, the metric asks for 24. It branches to two policies. Percent 100 per 30 seconds allows up to 24. Pods 6 per 30 seconds allows up to 18. The Percent branch leads to selectPolicy Max, which takes the bigger step, 24. The Pods branch leads to selectPolicy Min, highlighted in yellow, which takes the smaller step, 18.](../images/openshift-scaling-policies/1796032540711-843342310.png)

*The same two policies give very different speeds depending on selectPolicy.*

---

## 4. Writing Advik's Policies

Advik needed two things. Scaling up had to stay fast at small sizes but never start more than 6 pods every 30 seconds, because that is what the database could warm up comfortably. Scaling down had to be a slope, not a cliff.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: orders-api
  namespace: food-orders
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
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      selectPolicy: Min
      policies:
        - type: Percent
          value: 100
          periodSeconds: 30
        - type: Pods
          value: 6
          periodSeconds: 30
    scaleDown:
      stabilizationWindowSeconds: 300
      selectPolicy: Max
      policies:
        - type: Percent
          value: 20
          periodSeconds: 60
        - type: Pods
          value: 2
          periodSeconds: 60
```

*orders-api-hpa.yaml: same target and range as before, plus a behavior section.*

- **scaleUp with Min:** from 6 pods, doubling gives 12 and +6 gives 12, so 12. From 12, doubling gives 24 but +6 gives 18, and Min picks 18. Reaching 30 now takes about 90 seconds, with at most 6 cache warm ups at a time.
- **scaleDown with Max:** after 5 quiet minutes, the HPA removes 20% per minute, or 2 pods if that is more. 30 pods become 24, then 19, 15, 12, 9, 7 and finally 6, spread over about 7 minutes.
- **stabilizationWindowSeconds:** kept at 0 for up and 300 for down, the same as the defaults, so only the step size changed.

Apply the file, or patch an HPA that already exists. A JSON merge patch replaces the whole `policies` list, which is what you want when you are redefining the rules.

```bash
oc apply -f orders-api-hpa.yaml
oc patch hpa orders-api -n food-orders --type merge -p '{"spec":{"behavior":{"scaleUp":{"selectPolicy":"Min","policies":[{"type":"Percent","value":100,"periodSeconds":30},{"type":"Pods","value":6,"periodSeconds":30}]}}}}'
```

*Either command works. The patch only touches scaleUp.*

```plaintext
horizontalpodautoscaler.autoscaling/orders-api configured
horizontalpodautoscaler.autoscaling/orders-api patched
```

The rollout Advik used for the change was short and safe.

1. **Measure first:** pod start time and cache warm up time from the logs, 40 seconds per pod.
2. **Find the real limit:** a load test showed the database handles 6 warm ups at once with CPU under 70%.
3. **Write the policies:** Pods 6 per 30 seconds with Min for scale up, a gentle 20% per minute for scale down.
4. **Apply in staging:** replay lunch traffic with a load generator and watch `oc get hpa -w`.
5. **Apply in production:** through the GitOps repo so the behavior section is reviewed like code.
6. **Check the next rush:** compare replica count, database CPU and failed orders against the bad Tuesday.

---

## 5. Watching Policies Work

The next weekday, Advik watched the rush live. This output is from that OpenShift 4.18 cluster; your numbers will differ.

```bash
oc get hpa orders-api -n food-orders -w
```

```plaintext
NAME         REFERENCE               TARGETS         MINPODS   MAXPODS   REPLICAS   AGE
orders-api   Deployment/orders-api   cpu: 41%/60%    6         40        6          63d
orders-api   Deployment/orders-api   cpu: 127%/60%   6         40        12         63d
orders-api   Deployment/orders-api   cpu: 118%/60%   6         40        18         63d
orders-api   Deployment/orders-api   cpu: 84%/60%    6         40        24         63d
orders-api   Deployment/orders-api   cpu: 74%/60%    6         40        30         63d
orders-api   Deployment/orders-api   cpu: 58%/60%    6         40        30         63d
```

The steps are 6 pods each, 30 seconds apart. At 58% against a 60% target the HPA stops, because the ratio is inside the default 10% tolerance. `oc describe` shows the policies and tells you when they are holding the HPA back.

```bash
oc describe hpa orders-api -n food-orders
```

```plaintext
Name:                                                  orders-api
Namespace:                                             food-orders
Reference:                                             Deployment/orders-api
Metrics:                                               ( current / target )
  resource cpu on pods  (as a percentage of request):  118% (590m) / 60%
Min replicas:                                          6
Max replicas:                                          40
Behavior:
  Scale Up:
    Stabilization Window: 0 seconds
    Select Policy: Min
    Policies:
      - Type: Percent  Value: 100  Period: 30 seconds
      - Type: Pods     Value: 6    Period: 30 seconds
  Scale Down:
    Stabilization Window: 300 seconds
    Select Policy: Max
    Policies:
      - Type: Percent  Value: 20  Period: 60 seconds
      - Type: Pods     Value: 2   Period: 60 seconds
Deployment pods:                                       12 current / 18 desired
Conditions:
  Type            Status  Reason            Message
  ----            ------  ------            -------
  AbleToScale     True    SucceededRescale  the HPA controller was able to update the target scale to 18
  ScalingActive   True    ValidMetricFound  the HPA was able to successfully calculate a replica count from cpu resource utilization (percentage of request)
  ScalingLimited  True    ScaleUpLimit      the desired replica count is increasing faster than the maximum scale rate
```

`ScalingLimited True ScaleUpLimit` is the policy speaking. The formula wanted 24 pods, the policy allowed 18. When you see this during an incident, you know the HPA is not broken, it is obeying its speed limit.

> 💡 **The payoff**
> 
> On the next rush the HPA took 90 seconds instead of 30 to reach 30 pods. Database CPU peaked at 68%, p95 latency stayed under 600 ms, and when the late wave arrived at 1:25 PM the HPA climbed back in 6 pod steps, so the database never saw more than 6 warm ups at once. Failed orders for the day: 4, all card declines.

---

## 6. Common Policy Patterns

| Situation | scaleUp | scaleDown |
|---|---|---|
| Spiky public traffic, stateless app | Defaults or Percent 200 per 15s | Percent 10 to 20 per 60s, 300s window |
| Pods that hit a fragile backend on start | Pods N per 30 to 60s, selectPolicy Min | Gentle Percent per minute |
| Queue workers that drain backlogs | Percent 100 per 15s | Pods 1 to 2 per 60s so in flight jobs finish |
| Sale or match day freeze | Defaults | selectPolicy: Disabled for the event, removed after |
| Dev and test namespaces | Defaults | Defaults, so cost drops quickly |

> **Note**
> 
> Policies limit the HPA, not the cluster. If new pods cannot fit on any node they stay Pending, and the cluster autoscaler has its own, much slower, timings for adding machines.

---

## 7. Common Myths

**✅ Pros**

- Reality: policies change only the pace. The metric target and the min and max decide where the HPA ends up.
- Reality: an HPA always has policies. If you write none, the defaults shown by oc describe apply.
- Reality: Max means the policy that allows the most change, in either direction.
- Reality: selectPolicy Disabled stops one direction only; the other keeps working.

**❌ Cons**

- Myth: a slower policy means you will end up with fewer pods at the peak.
- Myth: an HPA without a behavior section scales at no particular speed.
- Myth: for scale down, Max means remove the fewest pods.
- Myth: Disabled turns the whole HPA off.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving scaleDown at the default | Dozens of pods vanish in one step after 5 minutes | Add a Percent per minute policy for scale down |
| Using Min when you meant Max | Scale up crawls during a real spike | Write out the maths for small and large pod counts |
| Setting periodSeconds above 1800 | The API server rejects the HPA | Keep periods between 1 and 1800 seconds |
| Writing behavior in an autoscaling/v1 HPA | The v1 API has no behavior field, so the rules never apply | Use apiVersion autoscaling/v2 for every HPA |
| Forgetting to remove Disabled after an event | The HPA never scales down and costs pile up | Put the revert in the event runbook with a time |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are HPA scaling policies? | behavior.scaleUp and scaleDown, type Pods or Percent, value, periodSeconds |
| What are the defaults? | Up: 4 pods or 100% per 15s, Max, no window. Down: 100% per 15s after a 300s window |
| Max versus Min selectPolicy? | Max takes the policy allowing most change, Min the least, Disabled none |
| How do you stop an HPA overwhelming a database? | Pods per period with Min, plus a sensible maxReplicas |
| How do you know a policy is limiting scaling? | ScalingLimited condition with ScaleUpLimit or ScaleDownLimit in oc describe |

#### A weak answer and a strong one

> Scaling policies tell the HPA how many pods to run, like a minimum and maximum.

> Policies live in the HPA behavior section and cap the rate of change, not the target. Each one is Pods or Percent over a period of up to 1800 seconds, and selectPolicy picks Max, Min or Disabled. We had a lunch rush where 24 pods warmed caches at once and flattened PostgreSQL, so we capped scale up at 6 pods per 30 seconds with Min, and made scale down 20% per minute. I confirm it by looking for ScaleUpLimit in oc describe.

The strong answer separates rate from target, names the real fields and shows a real reason for choosing the numbers.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop. It takes about 20 minutes.

- **Deploy:** `oc new-app registry.access.redhat.com/ubi9/httpd-24 --name=web`, then `oc set resources deployment/web --requests=cpu=50m`.
- **Autoscale:** write an HPA for `web` with 1 to 8 pods, a 50% CPU target and a scaleUp policy of Pods 1 per 30 seconds with selectPolicy Min.
- **Add load:** `oc run load --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never -- /bin/sh -c 'while true; do curl -s http://web:8080 > /dev/null; done'`.
- **Watch:** run `oc get hpa web -w` and confirm pods are added one at a time. Find `ScaleUpLimit` in `oc describe hpa web`.
- **Compare:** delete the behavior section, repeat, and note how much faster it scales. Clean up with `oc delete pod load`.

---

## 11. Key Takeaways

- Scaling policies limit how fast an HPA changes the replica count; the metric still decides the destination.
- Each policy is Pods or Percent over periodSeconds, and selectPolicy chooses Max, Min or Disabled.
- Defaults scale up by 4 pods or 100% every 15 seconds and can drop to minReplicas in one step after 5 minutes.
- Size scale up steps to what your backends can absorb, and make scale down a slope.
- ScalingLimited with ScaleUpLimit or ScaleDownLimit in oc describe means a policy is holding the HPA back.
- Next up is **Scale-up behavior**, which follows a traffic spike from the first metric reading to the moment new pods actually serve users.
