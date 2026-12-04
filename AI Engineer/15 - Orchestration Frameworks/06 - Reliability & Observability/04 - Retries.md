# Retries

*AI Engineer › Orchestration Frameworks › Reliability & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/retries

Retry & Fallback in Module 5 was about one tool call recovering from one failure. This lesson looks at the same retries from the operator's side. You count them across the whole orchestrated system and treat the retry rate as an early warning signal.

![A failure signal observed across the whole orchestrated system retries turning that observed signal into a genuinely tracked measured reliability practice clear measurable visibility into how often and why recovery actually happens](../images/retries/1785998870370-420655101.png)

*This is exactly what tracking retries provides: clear measurable visibility into how often and why recovery actually happens across a whole system.*

---

## 1. Introduction

### 1.1 What is it?

Retries as a monitored practice means recording every retry attempt in your orchestrated system with the tool name and the reason and then watching the numbers over time. The core number is the retry rate. It is the count of retry attempts divided by the count of logical calls for a tool in a time window. If the search tool was called 1,000 times in an hour and needed 50 extra attempts its retry rate is 0.05 or 5%.

### 1.2 Why does it exist?

Retry logic hides failures by design. When a call fails once and then succeeds the user sees a normal answer and no error is logged. That is good for the user but it means a slowly degrading dependency stays invisible. Tracking retries exists to make that hidden work visible so the team can act before retries run out and real failures start.

### 1.3 Why should you learn it?

A rising retry rate usually shows up hours or days before an outright outage. Retries also cost money and time. Every retry of an LLM call spends tokens again and every retry adds backoff delay to the user's wait. An engineer who can read retry metrics can tell the difference between a healthy system and one that only looks healthy because it is quietly retrying everything.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car mechanic who notes how often one part needs adjustment can spot a developing fault long before the part breaks. If the brake pads needed adjustment once a year and now need it every month the car still drives fine today but something is clearly wrong. Retry tracking gives a software system the same early warning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support chatbot called a third party order lookup API. Each call retried up to three times so users rarely saw errors. Over two weeks the API's retry rate climbed from 2% to 35% and the average answer time went from 2 seconds to 9 seconds because of backoff waits. Nobody noticed until the API failed completely during a sale and every retry was exhausted at once. A per tool retry rate chart with an alert at 10% would have flagged the problem in the first few days.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> One retry event tells you almost nothing. Networks drop packets and rate limits happen. Only the aggregate across many calls and over time separates normal noise from a real trend. That aggregate view is what this lesson adds on top of the per call Retry & Fallback logic from Module 5.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retry attempt | One extra execution of a call after an earlier attempt failed |
| Retry rate | Retry attempts divided by logical calls in a time window for one tool or step |
| Recovered call | A call that failed at first but succeeded on a later attempt |
| Exhausted call | A call that failed on every allowed attempt and surfaced an error |
| Retry trend | How the retry rate moves over hours or days compared with its normal baseline |
| Retry amplification | Extra load created when several layers each retry the same failure |
| Retry budget | A cap on retries such as retries may not exceed 10% of normal requests |

### 3.2 Fundamental principles

Retry & Fallback covered earlier in Module 5 is the specific tool-level recovery action. Retries tracks and measures that same recovery behavior across the whole system.

Two numbers matter most. The retry rate tells you how hard the system is working to hide failures. The exhausted rate tells you how often that effort is not enough. A healthy tool has a low and stable retry rate and an exhausted rate close to zero.

Retries can also make an outage worse. Suppose an agent retries a tool up to 3 times and the tool's own HTTP client retries up to 3 times and the database driver under it retries up to 3 times. One failing request at the top can become 3 x 3 x 3 = 27 attempts at the bottom exactly when the bottom service is struggling. Tracking retries per layer is how you notice this amplification and fix it by retrying at only one layer.

![Retry and Fallback covered earlier in Module 5 being the specific tool-level recovery action compared with Retries tracking and measuring that same recovery behavior across the whole system](../images/retries/1785998872633-487669362.png)

*This comparison shows exactly how tracking retries system-wide extends the individual action covered earlier in Module 5.*

### 3.3 Important components

- Retry events: one record per retry with tool name step name attempt number error reason and wait time.
- Counters: running totals of calls retries recoveries and exhausted calls per tool.
- Baselines: the normal retry rate for each tool learned from past weeks.
- Alerts: rules that fire when a tool's retry rate stays well above its baseline.
- Dashboards: charts of retry rate per tool over time next to latency and error rate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retry attempts happen throughout every layer of an orchestrated system.
> - Every retry attempt gets tracked counted and measured continuously.
> - Retry rates are checked for whether they stay within expected historically normal ranges overall.
> - Normal ranges confirm overall reliability rising rates reveal a real underlying problem emerging.

### 4.2 Internal processing

Retry attempts happen throughout the system every one gets tracked continuously and the aggregated trend reveals whether overall reliability is genuinely holding up.

![Retry attempts happen throughout every layer of an orchestrated system every retry attempt getting tracked counted and measured continuously checking if retry rates stay within expected historically normal ranges overall the system's overall reliability genuinely holding up as expected if yes rising retry rates revealing a real underlying reliability problem emerging if no](../images/retries/1785998874221-725435458.png)

*This flow is exactly the practical process behind turning individual retry events into a system-wide reliability signal.*

### 4.3 Data flow

The data flows in four hops. First the retry wrapper around each tool call emits an event such as tool=database_tool attempt=2 reason=timeout. Second a metrics library turns these events into counters labelled by tool and reason. Third a metrics backend stores the counters as time series. Fourth dashboards and alert rules read those series and compute the retry rate per tool per minute or per hour. Keeping the labels small and fixed (tool name and error class rather than full error messages) keeps this pipeline cheap.

![Why tracking retries matters for genuine system-wide observability including a rising retry rate often signaling a real problem well before it causes an outright failure turning individual retry and fallback actions covered earlier into a measurable system-wide signal and feeding directly into Monitoring and Error Recovery both covered elsewhere in this module](../images/retries/1785998875908-835905679.png)

*Recognizing these benefits together is exactly why tracking retries matters as a genuine observability signal not just a per-call recovery action.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Retry events from every tool and step get collected centrally and a shared tracking system aggregates retry counts and rates across the whole system. A rising retry trend gets flagged for deeper focused investigation and the underlying reliability issue gets identified and addressed before it grows worse.

![Retry events from every tool and step getting collected centrally a shared tracking system aggregating retry counts and rates across the whole system a rising retry trend getting flagged for deeper focused investigation the underlying reliability issue getting identified and addressed before it grows worse](../images/retries/1785998877494-809991316.png)

*This end-to-end view is exactly how aggregating retry data across the whole system reveals and addresses emerging reliability issues.*

### 5.2 Component interaction

- The next lesson covers Timeouts limiting how long any single step is allowed to wait.
- It turns Retry and Fallback covered earlier in Module 5 into a measurable system-wide signal.
- It feeds directly into Monitoring and Error Recovery both covered elsewhere in this module.

### 5.3 Scalability considerations

Counting retries is cheap because a counter is just a number that goes up. Cost grows with the number of unique label combinations. Use labels like tool name and error class which have a few dozen values. Never use user IDs request IDs or raw error text as metric labels because each new value creates a new time series. Put those details in logs and traces instead. The Metrics Collection lesson in the AI Safety & Evaluation track covers this collection layer in more depth.

### 5.4 Where it fits in production

Retry tracking sits next to Logging and Tracing from this module. Metrics tell you that the retry rate went up. Traces show the individual slow requests with each retry attempt as a span. Logs hold the exact error messages. In production you usually jump from a retry rate alert to a few example traces and then to their logs.

---

## 6. Examples

### 6.1 Beginner example

Count retries per tool inside one Python process with a Counter and print the retry rate at the end. This is exactly what the implementation in section 7 does. It is enough to compare two tools during local testing.

### 6.2 Intermediate example

Here a fake flaky search API fails once and then succeeds. The before_sleep hook of the tenacity library runs just before each wait so it is a natural place to count retries.

```python
from collections import Counter
from tenacity import retry, stop_after_attempt, wait_exponential_jitter, retry_if_exception_type

retry_counts = Counter()


def count_retry(retry_state):
    retry_counts[retry_state.fn.__name__] += 1


calls = {"n": 0}


@retry(
    stop=stop_after_attempt(3),
    wait=wait_exponential_jitter(multiplier=0.01, max=0.1),
    retry=retry_if_exception_type(ConnectionError),
    before_sleep=count_retry,
)
def call_search_api():
    calls["n"] += 1
    if calls["n"] == 1:
        raise ConnectionError("503 from search API")
    return "results"


print(call_search_api())
print(dict(retry_counts))
```

```text
results
{'call_search_api': 1}
```

Send retry counts to a real metrics system so they survive restarts and can be charted. OpenTelemetry is the standard vendor neutral way to do this in Python. The example below uses an in memory reader so it runs offline. In production you swap the reader for an exporter to Prometheus or any OTLP backend.

```python
from opentelemetry.sdk.metrics import MeterProvider
from opentelemetry.sdk.metrics.export import InMemoryMetricReader

reader = InMemoryMetricReader()
meter = MeterProvider(metric_readers=[reader]).get_meter("orchestrator")
retry_counter = meter.create_counter("tool.retries", description="Retry attempts per tool")

retry_counter.add(1, {"tool": "database_tool", "reason": "timeout"})
retry_counter.add(1, {"tool": "database_tool", "reason": "rate_limit"})
retry_counter.add(1, {"tool": "database_tool", "reason": "timeout"})
retry_counter.add(1, {"tool": "search_tool", "reason": "timeout"})

data = reader.get_metrics_data()
for point in data.resource_metrics[0].scope_metrics[0].metrics[0].data.data_points:
    print(dict(point.attributes), point.value)
```

```text
{'tool': 'database_tool', 'reason': 'timeout'} 2
{'tool': 'database_tool', 'reason': 'rate_limit'} 1
{'tool': 'search_tool', 'reason': 'timeout'} 1
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Consider an agent that calls a payments status API, a search API and an LLM. Its dashboard shows retry rate per tool. Over three days the payments API climbs from a baseline of 1% to 12% while the other tools stay flat. The alert fires at 10%. The team pulls a few traces and sees most retries are HTTP 503 responses from one region of the provider. They move traffic to the provider's other region before the API fails outright. Without the per tool view the overall retry rate only rose from 3% to 6% which looked like noise.

---

## 7. Code Implementation

### 7.1 Complete implementation

The class below wraps any tool call with retries and exponential backoff and records calls retries recoveries and exhausted calls per tool. The fake flaky function replays a fixed pattern of outcomes so the output is the same on every run.

```python
from collections import Counter
import time


class RetryTracker:
    def __init__(self):
        self.calls = Counter()
        self.retries = Counter()
        self.recovered = Counter()
        self.failed = Counter()

    def run(self, tool, fn, max_attempts=3, base_delay=0.01):
        self.calls[tool] += 1
        for attempt in range(1, max_attempts + 1):
            try:
                result = fn()
                if attempt > 1:
                    self.recovered[tool] += 1
                return result
            except ConnectionError:
                if attempt == max_attempts:
                    self.failed[tool] += 1
                    raise
                self.retries[tool] += 1
                time.sleep(base_delay * 2 ** (attempt - 1))

    def report(self):
        for tool in sorted(self.calls):
            rate = self.retries[tool] / self.calls[tool]
            print(f"{tool:<14} calls={self.calls[tool]:<3} retries={self.retries[tool]:<3} "
                  f"retry_rate={rate:.2f} recovered={self.recovered[tool]} failed={self.failed[tool]}")


def flaky(pattern):
    outcomes = iter(pattern)

    def call():
        if next(outcomes) == "fail":
            raise ConnectionError("upstream timed out")
        return "ok"

    return call


if __name__ == "__main__":
    tracker = RetryTracker()
    search_runs = [["ok"]] * 9 + [["fail", "ok"]]
    db_runs = [["fail", "ok"]] * 6 + [["fail", "fail", "fail"]] * 2 + [["ok"]] * 2
    for pattern in search_runs:
        tracker.run("search_tool", flaky(pattern))
    for pattern in db_runs:
        try:
            tracker.run("database_tool", flaky(pattern))
        except ConnectionError:
            pass
    tracker.report()
```

```text
database_tool  calls=10  retries=10  retry_rate=1.00 recovered=6 failed=2
search_tool    calls=10  retries=1   retry_rate=0.10 recovered=1 failed=0
```

### 7.2 Code explanation

- RetryTracker.run makes up to max_attempts attempts and waits base_delay x 2^(attempt-1) seconds between them which is exponential backoff.
- Only ConnectionError is retried. Other errors such as a bad argument fail at once because retrying them can never help.
- calls counts logical calls. retries counts extra attempts. recovered counts calls that succeeded after at least one retry. failed counts calls that ran out of attempts.
- The database tool needed 10 retries for 10 calls so its retry rate is 1.00 and 2 calls still failed. The search tool sits at 0.10 with no failures. Both tools mostly returned answers yet only the per tool numbers reveal that the database is in trouble.

### 7.3 Best coding practices

- Track retry rates per tool or step not just as one aggregate total so you can pinpoint the source of an issue.
- Record the error class as a label so you can tell timeouts from rate limits from server errors.
- Count recovered and exhausted calls separately from retries.
- Add jitter to backoff so many clients do not retry at the same moment.
- Alert on a sustained rise above baseline not on a single retry event.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tenacity: the most widely used Python retry library. Its before_sleep and after hooks are where you increment retry counters.
- LangGraph RetryPolicy: per node retry settings (max_attempts initial_interval backoff_factor jitter retry_on) passed to add_node. Shown below.
- OpenTelemetry metrics: vendor neutral counters and histograms with labels exported to Prometheus Datadog Grafana Cloud and others.
- LLM SDK retries: the OpenAI Python SDK retries some failures on its own (max_retries defaults to 2). These retries are hidden unless you log them so set max_retries deliberately and avoid stacking another retry layer on top.

This LangGraph example attaches a RetryPolicy to one node. The node fails twice and succeeds on the third attempt. The counting is done by the node itself here so you can see how many attempts LangGraph made.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

attempts = {"fetch": 0}


class State(TypedDict):
    answer: str


def fetch(state: State) -> dict:
    attempts["fetch"] += 1
    if attempts["fetch"] < 3:
        raise ConnectionError("upstream timed out")
    return {"answer": "ok"}


builder = StateGraph(State)
builder.add_node("fetch", fetch, retry_policy=RetryPolicy(max_attempts=3, initial_interval=0.01, retry_on=ConnectionError))
builder.add_edge(START, "fetch")
builder.add_edge("fetch", END)
graph = builder.compile()

print(graph.invoke({"answer": ""}))
print("attempts:", attempts["fetch"], "retries:", attempts["fetch"] - 1)
```

```text
{'answer': 'ok'}
attempts: 3 retries: 2
```

### 8.2 Frameworks

Prometheus with Grafana is the common open source stack for storing and charting retry counters. A retry rate query divides the increase in the retry counter by the increase in the call counter over the same window. LLM observability platforms such as Langfuse and LangSmith show retries inside traces of individual runs which helps when you need examples behind a rising rate.

### 8.3 Tools

Service proxies such as Envoy already count retries for HTTP traffic with statistics like upstream_rq_retry and upstream_rq_retry_success. If your tools are called through such a proxy you get retry metrics without changing application code.

### 8.4 When to use each

Use tenacity or LangGraph RetryPolicy to perform the retries. Use OpenTelemetry or Prometheus counters to count them. Use traces in Langfuse LangSmith or any OpenTelemetry tracing backend when you need to see individual retried requests. Use proxy level retry statistics when the calls go through a service mesh.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A rising retry rate often signals a real problem well before it causes an outright failure.
- It turns individual retry and fallback actions from Module 5 into a measurable system wide signal.
- It exposes hidden cost such as extra LLM tokens spent on retried calls.
- It reveals retry amplification between layers before it turns a small outage into a large one.

### 9.2 Drawbacks

- Tracking retries across many tools and steps adds implementation work and some storage cost.
- The normal retry rate differs a lot between tools so one global threshold does not work.
- Retries hidden inside SDKs and proxies are easy to miss and can make your own counts look lower than reality.

### 9.3 Trade-offs

Tracking retries trades some added implementation overhead for genuine early visibility into developing reliability problems.

### 9.4 Common mistakes

- Tracking only an aggregate retry count and missing which tool or step drives the trend.
- Never establishing a normal baseline so real problems cannot be told apart from ordinary variation.
- Retrying at every layer and causing retry amplification.
- Retrying errors that can never succeed such as invalid arguments or authentication failures.
- Using request IDs or raw error messages as metric labels which explodes the number of time series.

---

## 10. Best Practices

### 10.1 Industry standards

Widely followed practice is to retry with exponential backoff and jitter, to cap total attempts at a small number such as 3, to retry at only one layer of the stack, and to keep retries within a budget. The Google SRE book chapter Handling Overload describes a per client retry budget where retries are allowed only while they stay below about 10% of requests.

### 10.2 Optimization techniques

Learn a baseline retry rate per tool from the last few weeks and alert when the rate stays above a multiple of that baseline for a sustained period such as 15 minutes. Review baselines after big changes such as a new provider or a new region.

### 10.3 Performance recommendations

Increment counters in memory and export them in batches rather than writing to a database on every retry. Keep labels to tool name step name and error class. Sample traces of retried calls instead of storing every one.

---

## 11. Real Company Usage

### 11.1 Google

The Google SRE book (chapter Handling Overload) recommends limiting each request to about three attempts and adding a per client retry budget so that retries stay below roughly 10% of requests. It also explains how retries at several layers multiply load during an overload.

### 11.2 Amazon Web Services

The Amazon Builders' Library article Timeouts, retries and backoff with jitter explains why AWS services use exponential backoff with jitter and prefer to retry at a single point in the stack. AWS SDKs in standard retry mode also use a retry quota that stops retrying when too many recent calls have failed.

### 11.3 Envoy proxy

Envoy was built at Lyft and is now a CNCF project. It counts retries per upstream cluster (upstream_rq_retry upstream_rq_retry_success upstream_rq_retry_overflow) and supports retry budgets that cap retries as a percentage of active requests.

### 11.4 gRPC

gRPC supports retry policies in its service config together with retry throttling. Throttling uses a token bucket that drains on failures so clients automatically stop retrying when a server is failing a lot.

### 11.5 Stripe

Stripe's API accepts an Idempotency-Key header so a client can retry a request such as creating a charge without charging twice. Its official client libraries can retry network failures automatically. This is the standard pattern for making retries safe on actions with side effects.

### 11.6 OpenAI SDK

The OpenAI Python SDK retries connection errors timeouts rate limits and server errors automatically with backoff. The max_retries setting defaults to 2 and can be changed per client or per request. Teams that wrap these calls in their own retry logic should account for these built in attempts.

### 11.7 Production architecture

A typical production setup wraps every tool and model call with one retry layer that emits counters labelled by tool and error class. Counters flow through OpenTelemetry into Prometheus or a hosted backend. A Grafana dashboard shows retry rate and exhausted rate per tool and alert rules page the on call engineer when a tool stays well above its baseline.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the RetryTracker from section 7 into a small retry monitor for an imaginary agent with three tools: a web search tool, a database tool and an LLM call.

### 12.2 Step-by-step implementation

1. Give each tool a different fake failure pattern so one tool is clearly degrading.
2. Run 200 simulated calls per tool through RetryTracker and print the report.
3. Add an exhausted rate column and a recovered rate column.
4. Store a baseline retry rate per tool and print ALERT when a tool's rate is more than three times its baseline.
5. Replace the Counter fields with OpenTelemetry counters labelled by tool and reason and print them with InMemoryMetricReader.

### 12.3 Production-ready approach

A production ready version uses one retry layer per call path, counts retries recoveries and exhausted calls as OpenTelemetry counters, exports them to a metrics backend, learns baselines per tool, and alerts on sustained deviation with a link to example traces.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is counting attempts instead of retries. If you increment on every attempt the first attempt is counted too and every tool shows a retry rate of at least 1.0. Another common bug is forgetting the retries done inside SDKs so your numbers look healthier than reality.

### 13.2 Debugging techniques

When a rising retry trend is flagged break it down by tool then by error class then by region or model. Pull a few traces of retried calls to see the exact errors and wait times. Check whether the rise lines up with a deploy, a provider incident or a traffic spike.

### 13.3 Monitoring

Chart retry rate and exhausted rate per tool next to latency and error rate. A retry rate rise with flat error rate means retries are still saving you. A rise in both means the dependency is failing faster than retries can help.

### 13.4 Logging

Log every retry at WARNING level with tool name, attempt number, error class, wait time and a trace ID. Keep the full error message in the log and not in the metric labels.

### 13.5 Security

Retrying actions with side effects such as payments emails or database writes can repeat them. Use idempotency keys or check whether the action already happened before retrying. Do not retry authentication or permission errors since they will not succeed and can look like brute force attempts. Keep secrets and personal data out of retry logs. A sudden spike in retries can also be a sign of abuse or a denial of service attack so it is worth alerting on.

### 13.6 Cost optimization

Each retried LLM call spends tokens again. If 8% of calls to a model retry once the token spend on that model rises by about 8%. Retry tracking with a cost label shows which tools waste money on retries. Catching a rising retry trend early also avoids the far higher cost of an outright failure.

---

## 14. Summary

### 14.1 Key takeaways

- Retries as monitoring tracks recovery behaviour across the whole orchestrated system.
- Retry rate is retry attempts divided by logical calls per tool in a time window.
- A rising retry rate often signals a real problem well before it causes an outright failure.
- Count recovered and exhausted calls separately and label metrics by tool and error class.

### 14.2 Important points to remember

- Track retry rates per tool not just as an aggregate total.
- Establish a normal baseline to tell real problems from ordinary variation.
- Retry at one layer only and keep retries within a budget to avoid amplification.
- The next lesson covers Timeouts which limit how long any single step is allowed to wait.

### 14.3 Quick revision

Retries hide failures from users so you must count them to see them. Track retry rate and exhausted rate per tool against a baseline and alert on sustained rises. Retry at one layer with backoff and jitter and keep retries inside a budget. The next lesson covers Timeouts which limit how long any single step is allowed to wait.

