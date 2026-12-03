# Cloud Profiler

*Google Cloud › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-profiler

Rehan was a platform engineer at a food delivery company in Hyderabad. The checkout API, a Python service on Google Kubernetes Engine, handled about 1,800 requests a second at dinner time. Every evening between 7 and 10 PM the Horizontal Pod Autoscaler pushed it to 40 replicas, all sitting near 70% CPU. The GKE bill for that one service had crossed ₹3.2 lakh a month, and finance wanted to know why checkout cost more than the whole search team.

Cloud Monitoring showed the symptom: high CPU, rising with traffic. It could not say which line of code was burning it. The team guessed the database driver, then the JSON library, and spent two sprints tuning things that made no difference. A laptop profiler never saw real dinner rush traffic or real cart sizes. Rehan needed a profiler running in production, on live traffic, without slowing checkout down. That tool already existed in the project: Cloud Profiler.

![Map of this topic. At the top is Cloud Profiler. Below it are six parts: what it is, always on code profiling. How the agent works, 10 second samples. Setting it up, API, role and agent code. Reading flame graphs, wide frames cost most. Comparing versions, proof the fix worked. And interview questions, what they really ask.](../images/gcp-cloud-profiler/1796026932973-231149384.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Profiler Actually Is

> 💡 **In one line**
> 
> Cloud Profiler is Google Cloud's continuous, low overhead statistical profiler that samples CPU time, memory and other resources from your running production code and shows which functions consume them as flame graphs in the console.

Monitoring says a service uses a lot of CPU. Traces say where time went between services. A **profiler** answers a different question: inside this one process, which functions use the CPU and memory?

Cloud Profiler does this with a small **agent** library that you add to your application. The agent takes short samples of the call stack on a few instances at a time, uploads them, and Google Cloud aggregates them over time. You open the Profiler page in the console, pick the service and version, and see a flame graph built from real production traffic.

It is **continuous**, so you never have to reproduce a problem. It is **low overhead**, because it samples small slices of time on a few instances. And it is **free**: Google does not charge for Cloud Profiler itself.

---

## 2. Profile Types and Supported Languages

Different languages expose different runtime data, so the profile types you get depend on the agent. This table is the one to remember.

| Profile type | What it measures | Go | Java | Node.js | Python |
|---|---|---|---|---|---|
| CPU time | Time a function spends running on the CPU | Yes | Yes | No | Yes |
| Wall time | Elapsed time, including waiting on I/O and locks | No | Yes | Yes | Yes |
| Heap | Memory in use at the moment of sampling | Yes | Yes | Yes | No |
| Allocated heap | Total memory allocated over the sample window | Yes | No | No | No |
| Contention | Time goroutines wait on mutexes | Yes | No | No | No |
| Threads | Number of goroutines and where they were created | Yes | No | No | No |

**CPU time** shows code that is busy computing. **Wall time** also counts waiting, so a function stuck on a slow database call looks small in CPU time but large in wall time. Slow API with low CPU? Look at wall time. High bill from high CPU? Look at CPU time.

> **Note**
> 
> The agents run on Linux. You can profile workloads on Compute Engine, GKE, Cloud Run, App Engine and even outside Google Cloud, as long as the agent can reach the Profiler API with valid credentials.

---

## 3. How the Agent Collects Profiles

The agent does not stream data constantly. It holds a long running request open to the Profiler API, asking whether it should collect a profile. The backend decides which instance and which profile type to sample next, so the work is spread across your fleet.

![How Cloud Profiler collects data, in two rows. First row: the agent in your app, started at boot, asks the Profiler API whether to profile now, then the agent samples for about 10 seconds. Second row: the agent uploads the profile in pprof format, the profile is stored for 30 days by service and version, and you view it as a flame graph in the console.](../images/gcp-cloud-profiler/1796026933852-316102075.png)

*The backend tells each agent when to sample, so only a few instances do work at any moment.*

- **Sampling window:** each profile covers about 10 seconds of activity, and the backend aims for roughly one profile of each type per minute for each deployment, spread across instances.
- **Deployment:** a combination of project, service name, version and zone. The service name and version come from your agent configuration.
- **Format:** profiles are uploaded in the open pprof format, which is why you can download them and open them with `go tool pprof`.
- **Retention:** profiles are kept for 30 days, so you can compare this week with last week.

---

## 4. Setting It Up Step by Step

Setup has three parts: enable the API, let the workload's identity write profiles, and start the agent in your code.

#### Enable the API and grant the role

```bash
gcloud services enable cloudprofiler.googleapis.com --project=swiggo-prod

gcloud projects add-iam-policy-binding swiggo-prod \
  --member="serviceAccount:checkout-api@swiggo-prod.iam.gserviceaccount.com" \
  --role="roles/cloudprofiler.agent"
```

*The `roles/cloudprofiler.agent` role lets the service account create and upload profiles. People who only view flame graphs need `roles/cloudprofiler.user`.*

#### Start the agent in a Python service

```bash
pip install google-cloud-profiler
```

*The Python agent builds a small native extension, so the image needs a compiler during the build stage.*

```python
import os

import googlecloudprofiler


def start_profiler():
    try:
        googlecloudprofiler.start(
            service="checkout-api",
            service_version=os.environ.get("APP_VERSION", "dev"),
            verbose=1,
        )
    except (ValueError, NotImplementedError) as exc:
        print(f"profiler not started: {exc}")


start_profiler()
```

*Call this once at startup. A failure to start the profiler is logged and never stops the app.*

The `service` name groups profiles in the console, and `service_version` lets you compare a release with the previous one. Rehan passed the image tag in through an environment variable.

#### Java and Go in one glance

```bash
java -agentpath:/opt/cprof/profiler_java_agent.so=-cprof_service=orders-api,-cprof_service_version=2.7.0 \
  -jar orders-api.jar
```

*The Java agent is a native library downloaded from Google's public bucket and attached with `-agentpath`. Add `-cprof_enable_heap_sampling=true` to also collect heap profiles.*

In Go you call `profiler.Start` from `cloud.google.com/go/profiler`. In Node.js you call `require('@google-cloud/profiler').start()` before loading anything else.

#### Pass the version from the Deployment

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: checkout
spec:
  replicas: 3
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      serviceAccountName: checkout-api
      containers:
        - name: app
          image: asia-south1-docker.pkg.dev/swiggo-prod/apps/checkout-api:1.4.2
          env:
            - name: APP_VERSION
              value: "1.4.2"
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
```

*The Kubernetes service account `checkout-api` is linked to the Google service account through Workload Identity Federation for GKE, so the agent gets credentials without any key file.*

> **Note**
> 
> On Cloud Run, CPU is normally only allocated while a request is being handled, so the agent may miss its sampling windows. Use instance based billing, set with `--no-cpu-throttling`, for services you want to profile reliably.

---

## 5. Reading a Flame Graph

Open **Profiler** in the console, choose the service, the profile type and a time range. The flame graph is the main view, and it reads top down in Cloud Profiler: the root is at the top and each row below is a function called by the one above.

- **Width:** the wider a frame, the more of the chosen resource it used, including everything it called. This is the only thing that matters at first.
- **Self time:** the part of a frame with no child below it is time spent in that function's own code.
- **Filters:** *Focus* on one function, *Hide stacks* for noise like the runtime, and *Highlight* to colour every frame matching a name.

You can also download a profile and inspect it from a terminal. On a Mac or Linux machine with Go installed, the output looks like this for Rehan's service; your numbers will differ.

```bash
go tool pprof -top -nodecount=5 checkout-api-cpu.pb.gz
```

```plaintext
Type: cpu
Showing nodes accounting for 6.21s, 62.10% of 10s total
      flat  flat%   sum%        cum   cum%
     3.84s 38.40% 38.40%      3.84s 38.40%  re._compile
     1.02s 10.20% 48.60%      1.02s 10.20%  json.encoder.iterencode
     0.71s  7.10% 55.70%      4.71s 47.10%  coupons.apply_rules
     0.38s  3.80% 59.50%      0.38s  3.80%  decimal.Decimal.quantize
     0.26s  2.60% 62.10%      0.26s  2.60%  ssl.SSLSocket.read
```

The `flat` column is self time and `cum` includes children. Here `coupons.apply_rules` has a small flat time but a huge cumulative time, because it calls `re._compile`. That pointed straight at the bug.

---

## 6. Rehan's Fix, Step by Step

With the profiler running for one evening, the answer took ten minutes to find.

![Rehan's fix in two rows. First row: pods at 70% CPU with 40 replicas and a high bill. The flame graph shows the widest frame is re.compile. Fix the code so the pattern is compiled once. Second row: deploy version 1.4.3, with the agent tagging the version. Compare to 1.4.2 and the frame shrinks by 90%. The result is 24 replicas for the same traffic at lower cost.](../images/gcp-cloud-profiler/1796026934655-402794963.png)

*Profile, fix, deploy and compare. The comparison is the proof.*

1. **Pick the window:** CPU time profile, service `checkout-api`, version 1.4.2, 7 PM to 10 PM.
2. **Find the widest frame:** `re._compile` under `coupons.apply_rules` took 38% of CPU.
3. **Read the code:** every coupon rule called `re.compile` on its pattern for every cart, about 60 times a request.
4. **Fix it:** compile each pattern once when rules load and reuse the compiled object.
5. **Ship it:** release 1.4.3 with `APP_VERSION` set to the new tag.
6. **Compare:** use *Compare to* with version 1.4.2 to see the change in each function.

```python
import re


class CouponRule:
    def __init__(self, code, pattern, discount):
        self.code = code
        self.matcher = re.compile(pattern)
        self.discount = discount

    def applies_to(self, sku):
        return self.matcher.fullmatch(sku) is not None
```

*The pattern is compiled once when the rule is created, not on every request.*

> 💡 **What changed**
> 
> The code change was four lines. What made it possible was evidence from real production traffic. Two sprints of guessing became one evening of looking at the widest frame.

---

## 7. Comparing Versions and Time Ranges

The **Compare to** option turns the flame graph into a diff. You choose a baseline, such as an older version or last week, and the console shows how each function's share changed. Frames that got cheaper and frames that got more expensive are coloured differently, so a regression stands out.

Rehan's comparison showed `re._compile` down by about 90%. Pod CPU at dinner time dropped from 70% to 41%, the autoscaler settled at 24 replicas instead of 40, and the monthly bill for checkout fell by about ₹1.3 lakh. The team now checks the comparison after every major release.

| Tool | Question it answers | Granularity |
|---|---|---|
| Cloud Monitoring | Is CPU or memory high right now? | Whole container or VM |
| Cloud Trace | Which service or span made this request slow? | One request across services |
| Cloud Logging | What did the code record when it ran? | Individual log lines |
| Cloud Profiler | Which functions use CPU and memory over time? | Functions inside one service |

---

## 8. Common Myths

**✅ Pros**

- Reality: sampling is spread across instances, so the cost per pod is very small and it can stay on in production.
- Reality: production traffic shows the real hot paths that a laptop benchmark never reaches.
- Reality: Cloud Profiler itself has no charge; you only pay for the compute you already run.
- Reality: wall time profiles show waiting on I/O, which CPU profiles hide.

**❌ Cons**

- Myth: profilers are too heavy to run in production.
- Myth: profiling a copy of the service on a laptop gives the same answer.
- Myth: always on profiling is an expensive add on.
- Myth: if CPU is low, a profiler cannot help with a slow API.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding the version as 1.0 | Every release mixes into one bucket and comparisons are useless | Pass the image tag or Git SHA as the service version |
| Forgetting the IAM role | The agent logs permission errors and no profiles appear | Grant roles/cloudprofiler.agent to the workload's service account |
| Reading only colour or height | You chase deep but cheap stacks | Look for the widest frames first |
| Using CPU time for a slow, idle API | The waiting code looks tiny | Switch to wall time for latency problems |
| Letting the agent crash startup | A missing permission takes down the app | Wrap the start call and log the error |

---

## 10. Interview Questions on This Topic

Profiling questions appear in SRE rounds, usually as a cost or latency scenario.

| Question | What a strong answer includes |
|---|---|
| What is Cloud Profiler? | Continuous, sampled, low overhead profiling of production code shown as flame graphs |
| CPU time vs wall time? | CPU counts only running time, wall time includes waiting on I/O and locks |
| How does it stay cheap? | About 10 second samples, spread across instances, roughly one per type per minute |
| How do you prove a fix? | Tag the service version and use Compare to against the old version |
| Profiler vs Trace? | Trace follows one request across services, Profiler shows functions inside one service |

#### A weak answer and a strong one

> Cloud Profiler is a tool that shows CPU usage of the application so you can make it faster.

> Cloud Profiler is a continuous statistical profiler. An agent in the app samples stacks for about 10 seconds at a time across a few instances, so overhead stays low in production. I use CPU time for cost problems and wall time for latency. On a Python checkout API I found re.compile inside a coupon loop taking 38% of CPU, fixed it, and used Compare to between versions to show the drop before we cut replicas from 40 to 24.

The strong answer explains the mechanism, picks the right profile type for each problem and ends with a measured result.

---

## 11. Try This Today

This costs nothing: Cloud Profiler has no charge and Cloud Shell is free.

- **Enable:** run `gcloud services enable cloudprofiler.googleapis.com` in Cloud Shell.
- **Write:** a Python script with a CPU heavy loop, for example compiling a regex inside a loop 100,000 times, and add the `googlecloudprofiler.start` call from section 4.
- **Run:** install the agent with `pip install google-cloud-profiler` and run the script for 5 minutes. Cloud Shell uses your own credentials.
- **Look:** open Profiler in the console, choose CPU time and find the widest frame.
- **Compare:** move the compile out of the loop, change the version to 2, run again and use Compare to.

---

## 12. Key Takeaways

- Cloud Profiler is a free, continuous, sampled profiler for Go, Java, Node.js and Python code running in production.
- The agent samples about 10 seconds at a time across a few instances, so overhead stays low.
- Use CPU time for cost problems and wall time for latency problems.
- Always tag the service version so Compare to can prove a fix.
- The widest frame in the flame graph is the first place to look.
- Next up is **Error Reporting**, which groups crashes and exceptions from your services so you can see which errors are new and how often they happen.
