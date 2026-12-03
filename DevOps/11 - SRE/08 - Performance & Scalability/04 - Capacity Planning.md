# Capacity Planning

*SRE › Performance & Scalability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-capacity-planning

Viraj was an SRE at an online event ticketing company in Mumbai. Last year the company sold tickets for a cricket final, and traffic hit 8,000 requests per second within a minute of the sale opening. The booking API on Amazon EKS was set to autoscale, so nobody had worried much.

It did not go to plan. The autoscaler asked for new EC2 nodes, and AWS refused with `VcpuLimitExceeded`: the account's On Demand vCPU quota was 384, and the cluster had already used most of it. The site served errors for 22 minutes. About 30,000 fans gave up, and the business estimated ₹60 lakh in lost convenience fees, plus a week of angry posts.

This year marketing announced a three city concert tour and expected three times last year's peak. The sale was six weeks away. Viraj's manager asked one question: *how much do we need, and what has to happen before the day?* Answering it properly is **capacity planning**.

![Map of this topic. At the top is Capacity Planning, pointing to six parts. What it is, enough capacity in time at a fair cost. The four inputs, demand, unit capacity, headroom and failure. The math, from RPS to nodes. Plan into config with HPA, quotas and alerts. Viraj's ticket sale, three times last year's peak. And interview questions, what they really ask.](../images/sre-capacity-planning/1796025699902-954677583.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Capacity Planning Is

> 💡 **In one line**
> 
> Capacity planning is the practice of forecasting future demand and making sure enough compute, storage, network and quota is in place before that demand arrives, so the service meets its SLOs at a sensible cost.

It sits on top of the last two topics. Throughput tells you how much work one unit can finish. Bottleneck analysis tells you which stage limits it. Capacity planning multiplies those answers by the demand you expect, then adds a safety margin.

It has two flavours:

- **Organic growth:** the slow, steady rise from more users month after month. Planned quarterly, mostly from trends.
- **Inorganic or event driven demand:** sales, launches, exam results, big matches, marketing campaigns. Planned per event, with the business.

---

## 2. Why Autoscaling Does Not Replace Planning

Cloud makes it easy to believe capacity is infinite and instant. Viraj learned that both parts are false. Many things have lead times or hard limits that autoscaling cannot fix during the event:

| Limit | Typical lead time | What happens if you forget |
|---|---|---|
| EC2 vCPU service quota | Minutes to a few days for an increase | New nodes fail with VcpuLimitExceeded |
| Instance type availability in a zone | Can be short during busy periods | InsufficientInstanceCapacity errors on launch |
| New node boot and pod start | Usually a few minutes | A one minute spike is over before help arrives |
| Database instance resize | Minutes of failover, needs a window | Cannot be done safely in the middle of a peak |
| Third party API limits | Days or weeks of talks with the vendor | Payment or SMS calls return HTTP 429 |

There is also cost on both sides. Too little capacity costs revenue and trust. Too much costs money every hour. Good planning is the cheapest point where the SLO still holds.

---

## 3. The Four Inputs

- **Demand forecast:** the peak you expect, in the same unit you can measure, such as requests per second at the booking API.
- **Safe capacity per unit:** how much one pod, node or database can handle *while still meeting the SLO*, found by load testing, not by guessing.
- **Target utilisation or headroom:** you never plan to run at 100%. A target such as 70% leaves room for forecast errors and short bursts.
- **Failure tolerance:** the plan must survive losing something, often one node (N+1) or one availability zone.

For the concert sale, Viraj gathered each input. Last year's peak was 8,000 requests per second, and marketing expected three times that, so the forecast was 24,000. A load test on staging showed one booking pod stayed under the 500 ms p99 SLO up to 400 requests per second, and fell apart above about 520. The team agreed on 70% target utilisation, and the cluster ran across three zones in `ap-south-1`.

> **Note**
> 
> The safe rate per unit must come from the SLO, not from the crash point. If a pod falls over at 520 requests per second but its p99 breaks at 410, the number you plan with is about 400.

---

## 4. The Math: From Requests per Second to Nodes

![Capacity calculation from top to bottom. Forecast peak of 24,000 requests per second. Divide by the safe pod rate of 400 per second at the SLO. Divide by the 70% target, giving 86 pods to carry the peak, highlighted in yellow. Plan to survive one zone loss, giving 43 pods in each zone, highlighted in yellow. The final plan is 129 pods on 12 nodes, shown in black.](../images/sre-capacity-planning/1796025701043-886916014.png)

*Each step answers one question: how much demand, how much per pod, how much margin, and what failure to survive.*

Viraj put the math in a short script so the plan could be rerun whenever an input changed:

```python
import math

peak_rps = 8000 * 3
safe_rps_per_pod = 400
target_util = 0.70
zones = 3
pods_per_node = 14
vcpus_per_node = 16

needed = math.ceil(peak_rps / (safe_rps_per_pod * target_util))
per_zone = math.ceil(needed / (zones - 1))
total_pods = per_zone * zones
nodes_per_zone = math.ceil(per_zone / pods_per_node)
nodes = nodes_per_zone * zones

print(f"Pods to carry peak at 70% target: {needed}")
print(f"Pods per zone to survive one zone loss: {per_zone}")
print(f"Total pods: {total_pods}")
print(f"Nodes: {nodes_per_zone} per zone, {nodes} total")
print(f"vCPUs for this service: {nodes * vcpus_per_node}")
```

*capacity.py: each c7i.4xlarge node has 16 vCPUs and fits 14 booking pods after system overhead.*

```plaintext
Pods to carry peak at 70% target: 86
Pods per zone to survive one zone loss: 43
Total pods: 129
Nodes: 4 per zone, 12 total
vCPUs for this service: 192
```

Walk through it. 24,000 ÷ (400 × 0.70) gives 85.7, rounded up to 86 pods. If one of three zones fails, the other two must still carry all 86, so each zone needs 43. Three zones of 43 gives 129 pods, about 50% more than the bare minimum. That extra is the price of surviving a zone outage on sale day.

---

## 5. Forecasting Organic Growth

Events get special plans, but the slow rise of daily traffic and data needs watching too. Two simple tools cover most of it:

- **Monthly peak trend:** record the busiest five minutes each month. If peaks grow 6% a month, they roughly double in a year, since 1.06 to the power 12 is about 2.0.
- **Linear prediction for disks:** Prometheus `predict_linear()` fits a line to recent data and projects it forward, which is perfect for disks that fill steadily.

```yaml
groups:
  - name: capacity
    rules:
      - record: service:capacity_used:ratio
        expr: |
          sum(rate(http_requests_total{service="booking-api"}[5m]))
          /
          (400 * sum(kube_deployment_status_replicas_available{deployment="booking-api"}))
      - alert: BookingCapacityAboveTarget
        expr: service:capacity_used:ratio > 0.7
        for: 15m
        labels:
          severity: ticket
        annotations:
          summary: "booking-api is running above its 70% capacity target"
      - alert: DataDiskFullIn30Days
        expr: predict_linear(node_filesystem_avail_bytes{mountpoint="/data"}[7d], 30 * 24 * 3600) < 0
        for: 1h
        labels:
          severity: ticket
        annotations:
          summary: "{{ $labels.instance }} /data will fill within 30 days at the current rate"
```

*capacity-rules.yml: how full the booking API is against its plan, and an early warning for disks.*

The first rule turns the plan into a live number: current traffic divided by what the running pods can safely handle. When it stays above 0.7 for 15 minutes, the plan is out of date and someone gets a ticket, not a page.

---

## 6. Turning the Plan Into Config

#### Check and raise the quota first

Viraj checked the EC2 On Demand vCPU quota for standard instance families. `L-1216C47A` is the quota code for running On Demand Standard instances.

```bash
aws service-quotas get-service-quota --service-code ec2 --quota-code L-1216C47A --region ap-south-1 --query 'Quota.[QuotaName,Value]' --output text
aws service-quotas request-service-quota-increase --service-code ec2 --quota-code L-1216C47A --desired-value 1024 --region ap-south-1
```

*Read the current quota, then ask for 1,024 vCPUs to cover the whole cluster at peak with margin.*

```plaintext
Running On-Demand Standard (A, C, D, H, I, M, R, T, Z) instances	384.0
```

#### Pre scale and spread across zones

A one minute spike is faster than node boot time, so the plan pre scales. The HPA's `minReplicas` is raised to 129 two hours before the sale, and a topology spread constraint keeps pods balanced across zones.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  namespace: tickets
spec:
  replicas: 129
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: booking-api
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/booking-api:4.12.0
          resources:
            requests:
              cpu: "1"
              memory: 2Gi
            limits:
              memory: 2Gi
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: booking-api
  namespace: tickets
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: booking-api
  minReplicas: 129
  maxReplicas: 180
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 1800
```

*booking-sale.yaml: the sale day plan as code. After the event, minReplicas goes back to its normal value.*

The resource requests matter as much as the replica count. The scheduler places pods by their requests, so 14 pods per node only holds if each pod really asks for 1 vCPU and 2 GiB.

---

## 7. Viraj's Plan, Step by Step

![The capacity planning loop in two rows. First row: measure real peaks and growth, then forecast organic growth plus events, then load test to find the safe rate per unit, highlighted in yellow. Second row: calculate with headroom and N+1, highlighted in yellow, then provision early to beat the lead time, then review after the peak comparing plan versus actual, shown in black.](../images/sre-capacity-planning/1796025702076-308747332.png)

*Capacity planning is a loop. Every peak feeds the next forecast.*

1. **Six weeks out:** agree the forecast of 24,000 requests per second with marketing, and a 500 ms p99 SLO with product.
2. **Five weeks out:** load test one pod on staging and record 400 requests per second as the safe rate.
3. **Four weeks out:** run the math, then raise the vCPU quota to 1,024 and confirm the increase was approved.
4. **Three weeks out:** check every dependency: database connections, the payment gateway's agreed rate and the SMS provider's limit.
5. **Sale day minus 2 hours:** apply the pre scaled config and check all 129 pods are ready across three zones.
6. **Sale day plus 1 day:** compare plan with reality and scale back to normal.

The sale opened at 12 PM sharp. Traffic peaked at 21,700 requests per second, a little under forecast. The capacity ratio touched 0.42, the p99 stayed at 340 ms, and errors stayed under 0.02%. The extra nodes ran for about six hours and cost roughly ₹14,000, a tiny fraction of last year's ₹60 lakh loss.

> 💡 **Why it worked**
> 
> Nothing clever happened on sale day. Every hard limit, from quotas to partner rate limits, was found and raised weeks earlier, when fixing it was calm and cheap. The day itself was boring, which is exactly what a good capacity plan buys.

---

## 8. Common Myths

**✅ Pros**

- Reality: quotas, boot time and partner limits still need planning before the event.
- Reality: plan with the rate that still meets the SLO, not the crash point.
- Reality: a plan that cannot survive a zone failure is a plan for good days only.
- Reality: plans are reviewed after every peak and corrected with real data.

**❌ Cons**

- Myth: with autoscaling in the cloud, capacity planning is no longer needed.
- Myth: a pod's capacity is the load where it starts crashing.
- Myth: adding exactly enough capacity for the forecast is efficient planning.
- Myth: once written, a capacity plan is good for the whole year.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting service quotas | Autoscaling fails at the worst moment | Check and raise quotas weeks ahead |
| Using average traffic | Peaks are often several times the average | Plan for the busiest five minutes |
| Ignoring zone failure | One zone outage overloads the rest | Size each zone to carry the load without one zone |
| Planning only the app tier | The database or a partner API becomes the ceiling | Check every dependency on the request path |
| Requests that do not match reality | Nodes pack too many pods and throttle | Set requests from measured usage |

---

## 10. Interview Questions on This Topic

Expect a small sizing problem on a whiteboard. Show each step out loud.

| Question | What a strong answer includes |
|---|---|
| How do you size a service for a known event? | Forecast, safe rate per unit from load tests, target utilisation, failure tolerance |
| Peak 12,000 RPS, 300 safe per pod, 75% target. How many pods? | 12,000 ÷ 225 = 53.3, so 54 pods before failure margin |
| Why not just rely on autoscaling? | Quotas, boot time, capacity shortages and dependency limits |
| How do you plan to survive a zone outage? | Size the remaining zones to carry full peak, then spread pods evenly |
| How do you forecast organic growth? | Monthly peak trends, growth rate, predict_linear for disks |

#### A weak answer and a strong one

> We use Kubernetes with autoscaling, so the cluster grows automatically when traffic comes. We do not need much planning.

> I plan with four inputs: a forecast peak agreed with the business, the safe rate per pod from load tests at our SLO, a 70% utilisation target and survival of one zone loss. For a ticket sale forecast at 24,000 requests per second with 400 safe per pod, that came to 86 pods, then 129 across three zones. We raised the vCPU quota four weeks early and pre scaled two hours before, because last year autoscaling hit the quota and we lost 22 minutes.

The strong answer shows the method, the numbers and the hard lesson about quotas. That is what separates planning from hoping.

---

## 11. Try This Today

Build a capacity plan for a real or imaginary service in about 30 minutes, for free.

- **Pick a service:** use any app you know, or a toy nginx container on your laptop.
- **Measure one unit:** run `wrk -t2 -c50 -d30s` against it and note the requests per second where latency is still good.
- **Run the math:** copy the capacity script, set a forecast peak and a 70% target, and change zones from 3 to 2 to see the cost of surviving a zone loss.
- **Check a quota:** in the AWS console, open Service Quotas, search for Running On-Demand Standard instances and read your account's value. Reading it is free.
- **Write a one page plan:** list the forecast, inputs, result, lead time items and the date you will review it.

---

## 12. Key Takeaways

- Capacity planning means enough capacity, in place before demand arrives, at a sensible cost.
- Four inputs drive every plan: demand forecast, safe rate per unit, target utilisation and failure tolerance.
- Plan with the load that still meets the SLO, and size each zone to survive losing one.
- Autoscaling still needs quotas, boot time and dependency limits planned weeks ahead.
- Review every peak against the plan, because the next forecast depends on it.
- Next up is **Load Testing**, which shows how to measure that safe rate per unit reliably with real tools before you trust any plan.
