# Production Monitoring Architecture

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-production-monitoring-architecture

Each lesson in this module covered one part of watching agents in production. Real teams need them working together. Logs and traces and token counts and costs and failure labels and quality scores all come from the same runs. If each part is bolted on separately the team ends up with several tools and gaps between them. Storage fills with data nobody reads. **Production monitoring architecture** is the design that joins these parts. The agent is instrumented once and sends spans and events to a collector. A processor masks personal data and keeps every failed run but only a sample of good ones. Metrics are counted from every run before sampling. Traces and metrics go to their stores. Dashboards and alerts and replay tools all read from the same place.

![The agent sends spans and events. A collector queues them. Then a processor masks and samples. Both a trace store and a metric store keep them. Dashboards and alerts and debugging read from them](../images/aad-production-monitoring-architecture/overview.png)

*One path from the agent to every view.*

This lesson joins the ideas from this module into one design. It covers the layers and where sampling and masking happen. It also covers how to keep the system cheap and safe. A Python example then runs a small monitoring pipeline for a boat booking agent through an incident.

---

## 1. Understanding the Architecture

These words describe the parts of a monitoring system.

- **Instrumentation:** Code in the agent that creates spans and events.
- **Collector:** A service that receives telemetry and buffers it.
- **Processor:** A step that masks and enriches and samples telemetry.
- **Tail sampling:** Deciding to keep a trace after seeing how the run ended.
- **Trace store:** Where kept traces are saved for search and replay.
- **Metric store:** Where counts and rates are saved for dashboards and alerts.

> 💡 **Think of It Like This**
> 
> Think of the boat ghats around Loktak lake near Moirang. Every boatman hands a trip slip to one collection box. A clerk blacks out phone numbers and files every slip about a problem. She keeps one in ten of the normal slips.
> 
> She also adds every trip to a tally sheet before throwing slips away. The office reads the tally each day and the filed slips when something goes wrong.
> 
> **The box is the collector. Our clerk is the processor. Her tally sheet is the metric store and the file is the trace store.**

---

## 2. A Real Story: Three Tools and a Big Bill

Moirang is a town in Bishnupur district of Manipur on the shore of Loktak lake. It is known as the place where the INA flag was first raised on Indian soil.

### 2.1 The Setup

A tourism cooperative in Moirang ran an agent that booked boat rides on Loktak lake and homestays nearby. Over a year the team added logging and a cost tool and an alert service one at a time. Cooperative head Ibomcha Meitei wanted to know the agent was healthy without reading reports. Developer Thoibi Devi kept the full prompt of every run in case it was needed.

### 2.2 What Went Wrong

The storage bill grew every month from saving every prompt with guest phone numbers in it. Alerts came from three tools that did not agree. When a new version of the boat booking tool started failing for many guests nobody could join the alert to the traces. Guests reported it first.

Thoibi spent a day matching ids across tools to find the cause.

![Full prompts were saved for every run. The storage bill kept rising. Alerts came from three separate tools. A boat booking fault was found by guests](../images/aad-production-monitoring-architecture/patchwork.png)

*Parts added one by one never joined up.*

### 2.3 One Pipeline

Thoibi redesigned monitoring as one pipeline.

> 💡 **Step by Step**
> 
> - The agent sent spans and run events to one collector.
> - A processor masked phone numbers before anything was stored.
> - Every run updated the metric store before any sampling.
> - Every failed run was kept and one in ten good runs.
> - Alerts read the metric store and linked to kept traces.
> - Traces carried prompt and tool versions for root-cause analysis.

---

## 3. The Layers

A monitoring system has four layers.

![A monitoring system rests on instrumenting the agent and collecting and processing and storing traces and metrics and using them through dashboards and alerts and replay](../images/aad-production-monitoring-architecture/layers.png)

*Each layer feeds the next.*

| Layer | Job | Lessons Behind It |
|---|---|---|
| Instrument | Create spans and log records with ids | Structured logging and traces and tool tracing |
| Collect and process | Buffer and mask and sample | Distributed tracing |
| Store | Keep traces and metrics | Latency and tokens and cost and failures |
| Use | See and alert and debug | Dashboards and alerts and root-cause analysis |

> **Golden Rule**
> 
> Count metrics from every run before you sample traces. Sampling saves storage but a failure rate worked out from a sample of traces will be wrong.

---

## 4. Sampling and Masking

These two steps keep the system cheap and safe.

- **Keep all failures:** Every error and soft failure trace is kept.
- **Sample good runs:** Keep a share such as one in ten.
- **Keep slow runs:** Runs above the p95 time are kept too.
- **Mask early:** Remove personal data in the processor before storage.
- **Set retention:** Delete old traces after a fixed number of days.

---

## 5. Checking the Design

A few questions test whether the design works.

| Question | Good Answer |
|---|---|
| Can an alert link to sample traces | Yes through shared run ids |
| Are metrics exact | Yes counted before sampling |
| Is personal data stored | No it is masked in the processor |
| Can a bad run be replayed | Yes its trace holds all outputs |
| Does every run carry versions | Yes for prompt and model and tools |

---

## 6. A Monitoring Pipeline in Python

This example runs two thousand boat bookings through a small pipeline. The agent makes three spans per run with a tool version and a prompt holding a phone number. From run 1400 the booking tool moves to version 2.1 and for a while half its calls fail. A collector queues events. The metric store counts every run. A processor masks phone numbers and keeps all errors and one in ten good runs. An alert reads the metric store over a five minute window.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Each group of twenty runs counts as one minute.

```python
import random
import re
from collections import defaultdict, deque

RNG = random.Random(47)
PHONE = re.compile(r"\b\d{10}\b")
KEEP_OK_SHARE = 0.10
INCIDENT = range(1400, 1600)


class Agent:
    def run(self, i):
        tool_version = "boat-2.0" if i < 1400 else "boat-2.1"
        fail = RNG.random() < (0.5 if i in INCIDENT and tool_version == "boat-2.1" else 0.03)
        spans = [
            {"name": "plan", "ms": RNG.randint(500, 900), "tokens": RNG.randint(600, 900)},
            {"name": "book_boat", "ms": RNG.randint(100, 300) + (4000 if fail else 0), "tool": tool_version},
            {"name": "reply", "ms": RNG.randint(400, 800), "tokens": RNG.randint(200, 400)},
        ]
        return {
            "run_id": f"run-{i:04d}",
            "status": "error" if fail else "ok",
            "prompt": f"Book a boat for guest 98620{RNG.randint(10000, 99999)} on Loktak",
            "prompt_version": "p4",
            "tool_version": tool_version,
            "spans": spans,
        }


class Collector:
    def __init__(self):
        self.queue = deque()

    def send(self, event):
        self.queue.append(event)


class Processor:
    def __init__(self):
        self.dropped = 0

    def handle(self, event):
        event["prompt"] = PHONE.sub("[phone]", event["prompt"])
        if event["status"] == "ok" and RNG.random() > KEEP_OK_SHARE:
            self.dropped += 1
            return None
        return event


class Metrics:
    def __init__(self):
        self.by_minute = defaultdict(lambda: [0, 0, 0.0])

    def add(self, minute, event):
        row = self.by_minute[minute]
        row[0] += 1
        row[1] += event["status"] == "error"
        row[2] += sum(s.get("tokens", 0) for s in event["spans"]) / 1000 * 1.5


class Alerter:
    def __init__(self, window=5, limit=0.2):
        self.window = window
        self.limit = limit
        self.fired = []

    def check(self, minute, metrics):
        rows = [metrics.by_minute[m] for m in range(max(0, minute - self.window + 1), minute + 1)]
        runs = sum(r[0] for r in rows)
        errors = sum(r[1] for r in rows)
        if runs >= 30 and errors / runs > self.limit and (not self.fired or minute - self.fired[-1] > 30):
            self.fired.append(minute)


def main():
    agent, collector, processor = Agent(), Collector(), Processor()
    metrics, alerter, trace_store = Metrics(), Alerter(), []
    per_version = defaultdict(lambda: [0, 0])
    for i in range(2000):
        collector.send(agent.run(i))
        event = collector.queue.popleft()
        minute = i // 20
        metrics.add(minute, event)
        per_version[event["tool_version"]][0] += 1
        per_version[event["tool_version"]][1] += event["status"] == "error"
        kept = processor.handle(event)
        if kept:
            trace_store.append(kept)
        alerter.check(minute, metrics)
    total = sum(r[0] for r in metrics.by_minute.values())
    errors = sum(r[1] for r in metrics.by_minute.values())
    cost = sum(r[2] for r in metrics.by_minute.values())
    kept_errors = sum(t["status"] == "error" for t in trace_store)
    print(f"runs {total}  errors {errors}  model cost Rs {cost:.0f}")
    print(f"traces stored {len(trace_store)} of {total}  ok traces dropped {processor.dropped}")
    print(f"error traces stored {kept_errors} of {errors}")
    print(f"raw phone numbers in stored traces {sum(bool(PHONE.search(t['prompt'])) for t in trace_store)}")
    print()
    print(f"alerts fired at minute {alerter.fired}  incident starts at minute {INCIDENT.start // 20}")
    print()
    for version, (runs, errs) in per_version.items():
        print(f"tool {version}  runs {runs}  error rate {errs / runs:.1%}")
    slow = max(trace_store, key=lambda t: sum(s["ms"] for s in t["spans"]))
    print("slowest stored run", slow["run_id"], [(s["name"], s["ms"]) for s in slow["spans"]])


main()
```

### 6.2 What You Will See

Save the file as monitoring_pipeline.py and run `python monitoring_pipeline.py`.

```text
runs 2000  errors 141  model cost Rs 3149
traces stored 330 of 2000  ok traces dropped 1670
error traces stored 141 of 141
raw phone numbers in stored traces 0

alerts fired at minute [72]  incident starts at minute 70

tool boat-2.0  runs 1400  error rate 3.0%
tool boat-2.1  runs 600  error rate 16.5%
slowest stored run run-1530 [('plan', 828), ('book_boat', 4297), ('reply', 800)]
```

### 6.3 How the Code Works

1. **Agent.run.** Makes one run with spans and status and versions.
2. **Collector.** A queue that receives events from the agent.
3. **Metrics.** Counts runs and errors and cost per minute from every event.
4. **Processor.** Masks phone numbers and keeps errors and a sample of good runs.
5. **Alerter.** Fires when the error rate over five minutes passes twenty percent.

Look at the storage line. Only 330 of 2000 traces were kept yet all 141 error traces were among them. No stored trace held a raw phone number. The alert fired at minute 72 two minutes after the incident began. Next the version split shows tool 2.1 failing at 16.5 percent against 3 percent for version 2.0. The slowest kept run points straight at the book_boat span.

### 6.4 Try These Changes Yourself

1. Also keep runs slower than three seconds and count them.
2. Work out the failure rate from stored traces and compare it with the metric store.
3. Add a daily cost alert to the Alerter.

---

## 7. Building It With Real Tools

The Python classes above are stand ins. In production most teams build the same pipeline with OpenTelemetry because it is an open standard and many backends accept its data. The table maps each class to the usual real part.

| In the Example | Real Component | Notes |
|---|---|---|
| Agent spans | OpenTelemetry SDK in the agent | OpenTelemetry has semantic conventions for generative AI spans with attribute names under gen_ai such as the model and token counts |
| Collector | OpenTelemetry Collector | Receives OTLP data and buffers and batches it |
| Processor masking | A redaction or transform processor in the Collector | Removes phone numbers and other personal data before export |
| Processor sampling | The tail_sampling processor | Decides per trace after the trace has finished |
| Metrics before sampling | A spanmetrics connector or counters in the agent | Counts every span before the sampling step |
| Trace store | Jaeger or Grafana Tempo or an LLM tracing tool such as Langfuse or Arize Phoenix | Many LLM tracing tools now accept OTLP |
| Metric store and alerts | Prometheus with Alertmanager or a hosted service | Alerts carry run ids that link to traces |

The sampling rules of this lesson look like this in a Collector config. A trace is kept if any policy matches. So every error trace and every trace slower than five seconds is kept along with about one in ten of the rest.

```yaml
processors:
  tail_sampling:
    decision_wait: 10s
    policies:
      - name: keep-errors
        type: status_code
        status_code:
          status_codes: [ERROR]
      - name: keep-slow
        type: latency
        latency:
          threshold_ms: 5000
      - name: sample-ok
        type: probabilistic
        probabilistic:
          sampling_percentage: 10
```

Tail sampling has one design catch. All spans of a trace must reach the same Collector instance or it cannot see the whole trace before deciding. With several Collectors teams put a first layer in front that routes spans by trace id. The OpenTelemetry load balancing exporter does this job. The `decision_wait` setting is how long the Collector waits for late spans before it decides.

---

## 8. Common Mistakes

These mistakes make monitoring costly or blind.

### 8.1 Mistakes Teams Make

- Several tools with no shared ids.
- Saving every full prompt forever.
- Masking data after it is already stored.
- Metrics worked out from sampled traces.
- Sampling that drops failed runs.
- Traces without version fields.

> **Golden Rule**
> 
> Give logs and traces and metrics the same run id. That one shared id is what lets you move from an alert to the exact runs behind it.

---

## 9. Interview Questions

These questions check whether you can design production monitoring.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the layers? | Instrument and collect and store and use. |
| What does the processor do? | Masks and enriches and samples. |
| What is tail sampling? | Choosing to keep a trace after seeing how it ended. |
| Why count metrics before sampling? | So rates stay exact. |
| Which traces must always be kept? | Failed and very slow runs. |
| What joins alerts to traces? | Shared run ids. |

---

## 10. Quick Revision

Here is the lesson and the module in brief.

### 10.1 Points to Remember From This Lesson

- Instrument once and send to one collector.
- Mask before storing.
- Count metrics from every run.
- Keep all failures and sample the rest.
- Share run ids across logs and traces and metrics.

### 10.2 Agent Observability and AgentOps on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to AgentOps | Record and measure and alert from day one |
| Structured Logging | Named fields and run ids on every record |
| Agent Execution Traces | One run as a tree of timed spans |
| Tool-Call Tracing | Record arguments and results of every tool call |
| Distributed Tracing | Pass trace context across services |
| Latency Measurement | Percentiles and stage times instead of averages |
| Token Usage Tracking | Count tokens per call with user and turn |
| Cost Monitoring | Price each call and watch a daily budget |
| Agent Failure Monitoring | Label every run including soft failures |
| Prompt and Model Versioning | Version the bundle and stamp every run |
| Evaluation in Production | Score a random sample of live answers |
| Agent Performance Dashboards | User outcomes on top with links to runs |
| Alerts and Notifications | Windows and duration and routing by severity |
| Root-Cause Analysis | Timeline and change log and lift by group |
| Debugging Failed Agent Runs | Replay the trace and find the first bad step |
| Production Monitoring Architecture | One pipeline from agent to every view |

### 10.3 What Comes Next

Next comes **Agent Backend Engineering**. It starts with **Designing Agent APIs** where teams learn to expose agents to apps and other services.

