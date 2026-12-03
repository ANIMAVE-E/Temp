# Stress Testing

*SRE › Performance & Scalability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-stress-testing

Tejas was an SRE at an edtech company in Noida that runs online mock exams for engineering aspirants. Once a year the company publishes all India rank lists for about 6 lakh students, all at 6 PM on the same evening. Last year the capacity plan expected 2,000 requests per second. At 6:02 PM real traffic was 7,500. The results API did not just slow down. Pods ran out of memory, the mobile app retried every failed call three times, and the whole platform was down for 47 minutes.

The painful part came later. Even after traffic fell back to normal at 6:30, the service stayed broken for another 25 minutes, because restarting pods were flattened by the queue of retries before they could warm up. Support got 11,000 angry messages. This year the plan said 5,000 requests per second, and a load test at that level had passed. Tejas knew that proved nothing about the evening when traffic goes far beyond the plan. The team needed to know where the system breaks, how it breaks and how fast it comes back.

![Map of this topic. A black header node, Stress Testing, points to a dashed box with six parts in two rows. First row: what it is, going past the peak on purpose, in yellow. How systems collapse, through queues, retries and crashes. A step profile built with Locust LoadTestShape. Second row: the breaking point, the knee and the cliff, in yellow. Failing gracefully, by shedding load and backing off. And interview questions, what they really ask, in grey.](../images/sre-stress-testing/1796027350357-576095341.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Stress Testing Actually Is

> 💡 **In one line**
> 
> Stress testing pushes a system deliberately beyond its expected peak, step by step, to find the point where it breaks, see exactly how it fails, and measure how quickly it recovers once the pressure drops.

A load test asks whether you meet the SLO at the traffic you expect. A stress test assumes you will one day get traffic you did not expect, and asks what happens then. Every system has a limit. The goal is to learn yours in a calm afternoon on staging instead of on results night in production.

| What you measure | What it tells you | Example from a real run |
|---|---|---|
| The knee | Load where latency starts rising sharply | p99 jumps from 380 ms to 1.9 s |
| The breaking point | Load where errors cross your abort limit | Errors pass 25% at 10,000 rps asked |
| The failure mode | Whether it degrades gently or collapses | Pods OOMKilled, throughput falls |
| The first bottleneck | Which resource runs out first | Pod memory, then database CPU |
| Recovery time | How long until normal after load drops | 9 minutes to get p99 back under 200 ms |

---

## 2. How Systems Collapse Under Overload

Overloaded systems rarely fail in a neat line. They fall off a cliff, because each problem creates more load for the next one. This is called a **cascading failure**, and it is exactly what happened to Tejas last year.

![Cascading failure in three rows. First row: a black node, traffic above capacity, more than the pods can serve, leads to queues grow and latency climbs fast. Second row: clients time out and retry right away, which leads to a yellow node, load multiplies, one user now sends three requests. Third row: pods crash, OOMKilled or failing probes, which leads to a yellow node, survivors get more load and crash next.](../images/sre-stress-testing/1796027351393-439946847.png)

*Each step adds load to the next. Retries and crashes turn a slowdown into an outage.*

- **Queues:** requests wait in thread pools, connection pools and load balancer queues, so latency rises long before CPU hits 100%.
- **Retries:** clients that retry instantly on timeout turn 7,500 real requests per second into 20,000 or more.
- **Crashes:** memory grows with the queue until the kernel OOM killer stops the container, and failing readiness probes pull pods out of rotation.
- **Survivors:** every pod that leaves pushes its share onto the rest, which then fail faster.

A stress test shows which of these links exists in your system, so you can break the chain before real users meet it.

---

## 3. Designing a Step Profile With Locust

A good stress test climbs in steps, holding each level long enough for autoscaling and caches to settle. A plain ramp hides where the knee is. Locust lets you write the profile in Python with a `LoadTestShape` class. Tejas saved this as `stressfile.py`.

```python
import random

from locust import HttpUser, LoadTestShape, between, task


class Student(HttpUser):
    wait_time = between(1, 2)

    @task(4)
    def view_result(self):
        roll = random.randint(100000, 699999)
        self.client.get(f"/api/results/{roll}", name="/api/results/[roll]")

    @task(1)
    def view_rank_list(self):
        page = random.randint(1, 500)
        self.client.get(f"/api/ranks?page={page}", name="/api/ranks")


class StepShape(LoadTestShape):
    step_users = 2000
    step_seconds = 300
    max_steps = 10
    normal_users = 4000
    recovery_seconds = 900

    def tick(self):
        run_time = self.get_run_time()
        step = int(run_time // self.step_seconds) + 1
        if step <= self.max_steps:
            return (step * self.step_users, 100)
        if run_time < self.max_steps * self.step_seconds + self.recovery_seconds:
            return (self.normal_users, 100)
        return None
```

*Ten steps of 2,000 users, five minutes each, then 15 minutes at normal load to measure recovery.*

- **tick():** Locust calls it about once a second. It returns a tuple of user count and spawn rate, or `None` to stop the test.
- **Steps:** each step adds 2,000 users. With a 1 to 2 second think time, that is roughly 1,250 more requests per second per step.
- **The recovery phase:** after the last step the shape drops to 4,000 users, a normal evening, so you can time how long the system takes to become healthy again.
- **Roll numbers across 6 lakh values:** requests spread over real looking data instead of one cached result.

---

## 4. Running It and Finding the Breaking Point

Run it distributed, exactly like a load test. When a shape class is in the file, Locust takes users and duration from the shape, so you do not pass `-u`, `-r` or `-t`.

```bash
locust -f stressfile.py --master --headless --expect-workers 10 \
  --host https://staging.example.com --csv stress1 --csv-full-history

locust -f stressfile.py --worker --master-host 10.0.4.10
```

*`--csv-full-history` writes stats every few seconds, so you can line them up with each step.*

Tejas grouped the history CSV by step into this summary of the first run. Your numbers will differ.

```plaintext
step   users   asked rps   served rps   p99 ms   errors
  1     2000       1250         1248      140    0.00%
  2     4000       2500         2494      150    0.00%
  3     6000       3750         3741      170    0.00%
  4     8000       5000         4980      210    0.01%
  5    10000       6250         6190      380    0.03%
  6    12000       7500         6820     1900    0.90%
  7    14000       8750         6400     5200    7.80%
  8    16000      10000         4100    10000   31.50%
aborted at step 8: error rate above 25%
```

Step 5 is the **knee**: latency starts climbing but errors stay tiny. Step 6 is where served throughput falls behind what was asked. Steps 7 and 8 are the **cliff**: adding users made throughput drop from 6,820 to 4,100. That falling line is the signature of collapse, not graceful overload. Grafana showed why: pod memory hit its 1 GiB limit, pods were OOMKilled, and the HPA was stuck at its maximum of 20 replicas.

![Stress test loop from top to bottom. Step up the load, adding 2,000 users per step. Watch the signals: p99, errors and saturation. A yellow decision: abort limit hit, errors above 25 percent? If no, go back and step up again. If yes, drop to normal load of 4,000 users. Then a yellow node: time the recovery until p99 is normal again. Finally a black node: record the limits and fixes, the knee, the cliff and the failure mode.](../images/sre-stress-testing/1796027352413-238910063.png)

*Climb until an abort limit trips, then drop to normal and time the recovery.*

> **Note**
> 
> Always set abort limits before you start, such as errors above 25% or p99 above 10 seconds, and agree them with the team. On shared staging, tell everyone first; a stress test can take down services that sit next to yours.

---

## 5. Stressing One Resource at a Time

Sometimes you want to know how a service behaves when one resource is scarce, for example when a noisy neighbour eats the CPU on a node. `stress-ng` loads a single resource on purpose. Run it only on a staging node or a lab VM, never on production.

```bash
sudo apt install -y stress-ng
stress-ng --cpu 4 --cpu-load 90 --timeout 300s --metrics-brief
stress-ng --vm 2 --vm-bytes 75% --timeout 120s
```

*Hold four CPU workers at 90% for five minutes, then use 75% of memory for two minutes while the load test keeps running.*

On an Ubuntu 24.04 staging node with 4 vCPUs, the CPU run prints something like this:

```plaintext
stress-ng: info:  [2817] setting to a 5 mins, 0 secs run per stressor
stress-ng: info:  [2817] dispatching hogs: 4 cpu
stress-ng: metrc: [2817] stressor  bogo ops  real time  usr time  sys time  bogo ops/s
stress-ng: metrc: [2817]                      (secs)    (secs)    (secs)  (real time)
stress-ng: metrc: [2817] cpu         412860    300.01   1076.42      1.21     1376.15
stress-ng: info:  [2817] successful run completed in 5 mins, 0.01 secs
```

The bogo ops number only matters for comparing runs on the same machine. What matters is what your service did meanwhile: with the node at 90% CPU, results API p99 on that node went from 150 ms to 900 ms, which showed the pods had CPU requests set far too low.

---

## 6. Making Failure Graceful

You cannot make a system infinitely large. You can make it fail politely: serve as many users as possible well, and tell the rest to come back shortly instead of everyone getting timeouts.

#### Let autoscaling react in time

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: results-api
  namespace: exams
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: results-api
  minReplicas: 12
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
      policies:
        - type: Percent
          value: 100
          periodSeconds: 30
    scaleDown:
      stabilizationWindowSeconds: 300
```

*Start with 12 pods before results go live, allow doubling every 30 seconds up to 40, and scale down slowly.*

#### Shed load and back off

Put a rate limit at the edge, for example an AWS WAF rate based rule or a local rate limit in Envoy, set just below the breaking point you measured. Excess requests get a fast `429 Too Many Requests` with a `Retry-After` header. Then make clients wait before retrying, with growing delays and random jitter so they do not all return in the same second.

```python
import random
import time

import requests


def get_result(url, attempts=4):
    resp = None
    for attempt in range(attempts):
        resp = requests.get(url, timeout=3)
        if resp.status_code not in (429, 503):
            return resp
        retry_after = resp.headers.get("Retry-After", "")
        if retry_after.isdigit():
            delay = int(retry_after) + random.uniform(0, 1)
        else:
            delay = random.uniform(0, min(8, 0.5 * 2 ** attempt))
        time.sleep(delay)
    return resp
```

*Client retries that respect Retry-After and otherwise use exponential backoff with full jitter.*

| Protection | What it stops | Where it lives |
|---|---|---|
| Rate limiting and load shedding | More work than the system can finish | Gateway, load balancer, WAF |
| Backoff with jitter | Retry storms after a blip | Mobile app, web client, SDKs |
| Timeouts on every call | Threads waiting forever on slow services | App code and HTTP clients |
| Right sized memory limits | OOMKilled pods under queue growth | Kubernetes resources |
| Circuit breakers | Hammering a dependency that is already down | Service mesh or client library |

---

## 7. Tejas's Stress Test, Start to Finish

1. **Agree the rules:** staging only, abort when errors pass 25%, and announce the window in the team channel.
2. **Run the first test:** the knee came at 6,250 rps asked, and throughput collapsed to 4,100 rps when pods hit their memory limit.
3. **Time the recovery:** after dropping to 4,000 users, p99 took 9 minutes to fall back under 200 ms.
4. **Fix the chain:** memory limit raised to 2 GiB, CPU requests corrected, HPA maximum raised to 40, a WAF rate rule added at 10,000 rps, and the app switched to backoff with jitter.
5. **Run it again:** served throughput climbed to 10,100 rps, and beyond that extra requests got fast 429s while p99 for accepted requests stayed near 300 ms.
6. **Check recovery:** back to normal in 90 seconds instead of 9 minutes.

> 💡 **What changed**
> 
> The system did not become unbreakable. It still has a limit, near 10,000 requests per second. What changed is how it fails: the people past the limit wait a few seconds and retry, while everyone else gets results quickly.

On results night traffic peaked at 8,700 requests per second at 6:01 PM. A few hundred students saw a short "please retry" message during the first minute, nobody saw an outage, and support received 140 messages instead of 11,000.

---

## 8. Common Myths

**✅ Pros**

- Reality: every system has a limit; the goal is to know it and fail gracefully there.
- Reality: a passing load test says nothing about traffic above the plan.
- Reality: recovery time matters as much as the breaking point.
- Reality: autoscaling has a maximum, a delay and dependencies that do not scale.

**❌ Cons**

- Myth: a good system never breaks under load.
- Myth: if the load test passed, we are ready for anything.
- Myth: once traffic drops, the system heals instantly.
- Myth: autoscaling makes stress testing unnecessary.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Stress testing production without a plan | A real outage for real users | Use staging, or a careful game day with abort limits |
| One smooth ramp to a huge number | You cannot see where the knee is | Climb in steps and hold each one |
| Stopping at the first error | You never see the failure mode or recovery | Continue to the abort limit, then drop to normal |
| Test clients that retry instantly | The test cannot reproduce retry storms | Mirror real client retry behaviour |
| Ignoring dependencies | The database or a third party API breaks first | Watch every layer, and stub paid external APIs |
| Not telling the team | Others chase a fake incident on shared staging | Announce the window and the abort plan |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Stress test vs load test? | Load checks the SLO at expected peak; stress goes past it to find limits, failure mode and recovery |
| What is a cascading failure? | Queues, timeouts, retries and crashes each add load, so a slowdown becomes an outage |
| How do you design a stress profile? | Steps held for minutes, abort limits, then a drop to normal to time recovery |
| Throughput falls as you add users. Why? | Collapse from crashes, thrashing or retries; the system is past its cliff |
| How do you make overload graceful? | Rate limiting with 429, backoff with jitter, timeouts, circuit breakers, autoscaling headroom |

#### A weak answer and a strong one

> I would keep increasing users in JMeter until the server crashes and then add more servers.

> I climb in steps with a Locust shape, five minutes per step, with abort limits agreed in advance. I record the knee, the breaking point, the failure mode and recovery time. In one test our throughput fell from 6,800 to 4,100 rps because pods were OOMKilled. We fixed memory limits, added a rate rule that returns 429 with Retry-After and moved clients to backoff with jitter. The rerun degraded gracefully and recovered in 90 seconds.

The strong answer measures four things, not one, and turns the result into concrete changes to how the system fails.

---

## 11. Try This Today

Find a breaking point on your own laptop in about 30 minutes, for free.

- **Start a small target:** `docker run -d --cpus 0.5 --memory 128m -p 8080:80 nginx:1.27`, so it breaks early.
- **Write a shape:** copy the `StepShape` class above with `step_users = 100`, `step_seconds = 60` and a task that calls `/`.
- **Run it:** `locust -f stressfile.py --headless --host http://localhost:8080 --csv lab --csv-full-history`.
- **Read it:** open `lab_stats_history.csv` and mark the step where p99 jumps and the step where requests per second stop rising.
- **Watch the container:** keep `docker stats` open in a second terminal to see which resource hits its limit.

---

## 12. Key Takeaways

- Stress testing goes past the expected peak on purpose to find the knee, the breaking point, the failure mode and recovery time.
- Overload usually cascades: queues, timeouts, retries and crashes each add load to the next stage.
- Climb in held steps with agreed abort limits, then drop to normal load and time the recovery.
- Throughput that falls while users rise means collapse, not graceful overload.
- Rate limits with 429, backoff with jitter, timeouts and enough autoscaling headroom make failure polite.
- Next up is **Caching**, which shows how to serve repeated reads from memory so the same hardware handles far more traffic.
