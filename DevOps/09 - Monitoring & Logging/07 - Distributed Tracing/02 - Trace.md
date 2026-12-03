# Trace

*Monitoring & Logging › Distributed Tracing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-trace

Myra was an SRE at an edtech company in Pune that ran live evening classes for students preparing for engineering entrance exams. Every day at 7 PM, about 2 lakh students clicked Join Class within a few minutes. For most of them the class opened in under a second. But for around 30 percent, the spinner ran for 8 to 10 seconds, and some gave up and rang the support line. Parents had started posting angry reviews, and the support team was taking 1,500 calls a week.

The team had already set up OpenTelemetry and Grafana Tempo, so tracing was in place. The problem was that nobody knew how to read what it showed. Engineers opened a random trace, saw 40 coloured bars, shrugged and closed it. The traces they picked were fast ones anyway. Myra realised the data had the answer all along. What the team lacked was the skill of finding the right trace and reading it properly. That skill is what this topic is about.

![Map of this topic. A black header node labelled Trace points to a dashed box with six parts. Yellow: what a trace is, a tree of spans. Yellow: reading the waterfall, critical path and staircases. White: anatomy, trace ID and root span. White: finding traces with the Jaeger API and TraceQL. White: trace as data, OTLP JSON fields. Grey: interview questions, what they really ask.](../images/monitoring-logging-trace/1796023891167-911104677.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Trace Actually Is

> 💡 **In one line**
> 
> A trace is the complete record of one request's journey through your system, stored as a tree of spans that all share the same trace ID, with one root span at the top.

In the last topic you saw distributed tracing as an idea. The trace is the thing you actually open and look at. One click on Join Class produces one trace. That trace contains a span for every piece of work the click caused: the API call, the token check, each database query, each call to another service.

A trace has no separate record of its own in most systems. There is no "trace row" in the database. A trace is simply the set of spans with the same trace ID, put together by the backend when you ask for it. That small fact explains a lot of odd behaviour you will see later, like traces that look incomplete for a few seconds and then fill in.

> A span is one bar. A trace is the whole chart.

---

## 2. Anatomy of a Trace

Every trace has the same parts, whichever backend you use.

- **Trace ID:** 16 random bytes, shown as 32 hex characters, for example `4bf92f3577b34da6a3ce929d0e0e4736`. Created once, at the first instrumented service.
- **Root span:** the first span, with no parent. Its name usually describes the whole request, like `GET /live/join`.
- **Child spans:** each one points to its parent through a parent span ID. Children can have their own children, so the trace forms a tree.
- **Trace duration:** from the earliest span start to the latest span end. For a normal request this matches the root span.
- **Services involved:** every service that added a span. Backends show this as a count, like 4 services, 37 spans.

![Tree of one trace from top to bottom. At the top is the root span in black, GET /live/join in the class-join service. It has three children: verify token in the auth service, check course in the entitlement service highlighted in yellow, and create room in the video service. Under the entitlement span is a grandchild span, a SELECT query on PostgreSQL.](../images/monitoring-logging-trace/1796023894445-27193545.png)

*Each span points to its parent. The backend rebuilds this tree from those pointers.*

---

## 3. How a Trace Is Put Together

No single service ever holds the whole trace. Each service only knows its own spans. The backend joins them.

![How a trace is assembled, in two rows. First row, left to right: a request enters with no traceparent header yet. The root span starts and a new trace ID is created, highlighted in yellow. Calls go downstream with the trace ID in the header. Second row, left to right: each service exports its own spans. The backend groups spans by trace ID, highlighted in yellow. The result in black is one trace, shown as a tree and a waterfall.](../images/monitoring-logging-trace/1796023897970-647998963.png)

*Spans arrive separately from many services. The trace ID is the glue.*

Because spans arrive separately, a trace you open the instant a request ends may be missing a few spans that are still in a Collector batch. Wait a few seconds and refresh. If spans are still missing, the usual causes are a service that is not instrumented, a dropped header or a sampling decision that differed between services.

---

## 4. Reading the Waterfall View

Every tracing UI shows a trace as a waterfall: one row per span, indented under its parent, with a bar showing when it started and how long it ran. Here is one of Myra's slow join traces from Tempo, simplified to text. Your real view will have colours and more rows.

```plaintext
Trace 7d1c90a2e4b84f6c9a3e0b51c2f4d8e1   GET /live/join   8.94s   4 services   31 spans

GET /live/join            class-join    |==============================| 8.94s
  POST /token/verify      auth          |=|                              0.11s
  GET /entitlement/c101   entitlement     |==|                           0.68s
  GET /entitlement/c102   entitlement        |==|                        0.71s
  GET /entitlement/c103   entitlement           |==|                     0.66s
  ... 9 more, one after another ...
  POST /rooms             video                                  |=|     0.29s
```

Read a waterfall in this order.

1. **Root span duration:** 8.94 seconds. That is what the student felt.
2. **The longest bars:** no single span is huge. Each entitlement call is under 0.75 seconds.
3. **The shape:** the entitlement bars form a staircase, each one starting after the last one ends. Twelve calls in a row add up to about 8.2 seconds.
4. **The critical path:** the chain of spans that decides the total time. Here it is the staircase, so speeding up auth or video would barely help.

| Shape in the waterfall | What it usually means | Typical fix |
|---|---|---|
| Staircase of similar spans | Sequential calls in a loop, the N+1 problem | Batch into one call or run in parallel |
| One very long span | Slow query, lock wait or slow third party | Look at that span's attributes and its database |
| Gap with no child spans | Work that is not instrumented, GC pause or CPU starvation | Add a span there, check runtime metrics |
| Many parallel spans | Fan out to many services at once | Fine if bounded; watch the slowest one |
| Spans missing or a second root | Context was lost between two services | Check header propagation and instrumentation |

---

## 5. A Trace as Data: OTLP JSON

Under the pretty UI, a trace is just data. This is a trimmed OTLP JSON export with one root span and one child span, the same format the OpenTelemetry Collector's file exporter writes.

```json
{
  "resourceSpans": [
    {
      "resource": {
        "attributes": [
          { "key": "service.name", "value": { "stringValue": "class-join" } }
        ]
      },
      "scopeSpans": [
        {
          "scope": { "name": "opentelemetry.instrumentation.flask" },
          "spans": [
            {
              "traceId": "7d1c90a2e4b84f6c9a3e0b51c2f4d8e1",
              "spanId": "a3f2c1d4e5b60718",
              "name": "GET /live/join",
              "kind": 2,
              "startTimeUnixNano": "1796048400000000000",
              "endTimeUnixNano": "1796048408940000000",
              "attributes": [
                { "key": "http.request.method", "value": { "stringValue": "GET" } },
                { "key": "http.response.status_code", "value": { "intValue": "200" } }
              ]
            },
            {
              "traceId": "7d1c90a2e4b84f6c9a3e0b51c2f4d8e1",
              "spanId": "b7e19c02d4f3a856",
              "parentSpanId": "a3f2c1d4e5b60718",
              "name": "GET",
              "kind": 3,
              "startTimeUnixNano": "1796048400120000000",
              "endTimeUnixNano": "1796048400800000000"
            }
          ]
        }
      ]
    }
  ]
}
```

*Both spans share the traceId. The child points to the root through parentSpanId. Kind 2 is SERVER and kind 3 is CLIENT.*

- **resource:** describes who produced the spans, such as the service name, version and Kubernetes pod.
- **scope:** names the instrumentation library that created the spans.
- **Timestamps:** nanoseconds since the Unix epoch. 8,940,000,000 nanoseconds between start and end is the 8.94 seconds you saw.
- **No parentSpanId:** marks the root span of the trace.

---

## 6. Finding the Right Trace

Myra's team failed at first because they opened random traces. A busy service records thousands every minute, so you must search. In Jaeger, you can fetch one trace by ID through the same HTTP API the UI uses.

```bash
curl -s http://localhost:16686/api/traces/7d1c90a2e4b84f6c9a3e0b51c2f4d8e1 \
  | jq '.data[0].spans | length'
```

*Counts the spans in one trace. Handy in scripts and incident notes.*

```plaintext
31
```

Grafana Tempo has **TraceQL**, a query language for traces. This search finds slow joins directly, using Tempo's search API on its default HTTP port 3200.

```bash
curl -s -G http://tempo:3200/api/search \
  --data-urlencode 'q={ resource.service.name = "class-join" && duration > 3s }' \
  --data-urlencode 'limit=3' | jq '.traces[] | {traceID, rootTraceName, durationMs}'
```

```plaintext
{
  "traceID": "7d1c90a2e4b84f6c9a3e0b51c2f4d8e1",
  "rootTraceName": "GET /live/join",
  "durationMs": 8940
}
{
  "traceID": "2a6f04c1b9d34e7f8a15c0e9d3b27f64",
  "rootTraceName": "GET /live/join",
  "durationMs": 9312
}
{
  "traceID": "e05b7c3d1a9f4862b4d0f17a6c8e2953",
  "rootTraceName": "GET /live/join",
  "durationMs": 7788
}
```

Other searches worth keeping in a runbook:

- `{ status = error }` finds traces that contain a failed span.
- `{ span.http.response.status_code >= 500 }` finds server errors.
- `{ name = "GET /live/join" && duration > 3s }` filters by span name and duration.

> **Note**
> 
> Put the trace ID in every log line. Then a log in Loki or CloudWatch Logs links straight to its trace, and a trace links back to its logs. Metrics can do the same through exemplars, sample trace IDs attached to a latency histogram.

---

## 7. Myra's 7 PM Problem, Solved

With these skills, Myra ran a short session for the team and then worked the problem in one evening.

1. **Search, do not browse:** a TraceQL query for joins slower than 3 seconds returned hundreds of traces from the 7 PM window.
2. **Compare slow with fast:** a fast trace had 2 entitlement spans, slow ones had 10 to 14.
3. **Spot the shape:** every slow trace showed the same staircase, one entitlement call per enrolled course.
4. **Explain the 30 percent:** students enrolled in many courses, mostly droppers taking combined packages, were exactly the slow group.
5. **Fix:** the developers added a batch endpoint that checks all courses in one call.
6. **Verify with traces:** new slow join searches came back nearly empty, and a sample trace showed one entitlement span of 140 ms and a total of 610 ms.

> 💡 **What made the difference**
> 
> The traces had been there for weeks. The fix came from three reading habits: search for the slow traces instead of opening random ones, compare a slow trace with a fast one, and look at the shape of the waterfall, not just the longest bar.

Support calls about joining classes fell from about 1,500 a week to under 100 within a fortnight.

---

## 8. Common Myths

**✅ Pros**

- Reality: a trace is assembled from spans at query time; no service holds the whole thing.
- Reality: a slow trace often has no single slow span, just many small ones in a row.
- Reality: searching by duration, status and attributes beats opening random traces.
- Reality: a missing span usually means lost context or no instrumentation, not a fast call.

**❌ Cons**

- Myth: the first service stores the complete trace and sends it to the backend.
- Myth: to fix a slow trace you only need to find its longest span.
- Myth: any trace from the slow period will show the problem.
- Myth: if a call has no span, it must have been too quick to matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Opening random traces | You keep seeing fast, healthy requests | Search by duration, error status and service |
| Chasing only the longest bar | You miss staircases of many medium spans | Follow the critical path and the overall shape |
| Judging a trace too early | Spans still in a Collector batch look missing | Wait a few seconds and refresh |
| Logging without trace IDs | No jump from a log line to its trace | Add trace_id and span_id to every structured log |
| Treating two roots as two requests | The real problem, lost context, stays hidden | Check traceparent propagation between those services |

---

## 10. Interview Questions on This Topic

Interviewers often hand you a waterfall screenshot and ask what you see. Practise saying your reading out loud.

| Question | What a strong answer includes |
|---|---|
| What is a trace? | A tree of spans sharing one trace ID, with a root span |
| How is a trace stored? | Spans exported separately, joined by trace ID in the backend |
| What is the critical path? | The chain of spans that decides total duration, where fixes pay off |
| How do you find a slow trace? | Search by duration and status, TraceQL or Jaeger search, exemplars from metrics |
| Why might a trace look broken? | Lost traceparent, uninstrumented service, mixed sampling, late spans |

#### A weak answer and a strong one

> A trace shows how long a request took and which services it called.

> A trace is a tree of spans that share one 128 bit trace ID, with a root span at the top. Each service exports its own spans and the backend joins them, which is why a trace can briefly look incomplete. When I read one, I check the root duration, then the critical path and the shape. We once found a staircase of twelve sequential entitlement calls that turned a 600 ms join into 9 seconds.

The second answer explains how a trace is built, gives a reading method and backs it up with a real pattern.

---

## 11. Try This Today

Use the Jaeger lab from the previous topic. It is free and runs on a laptop.

- **Make a staircase:** change `checkout.py` to call `/price` five times in a `for` loop, then send a request.
- **Read it:** open the trace in Jaeger and find the root span, the five client spans and the critical path.
- **Fetch it as data:** copy the trace ID and run the `curl` and `jq` command from section 6.
- **Fix it:** call `/price` once and compare the new waterfall with the old one.
- **Break it:** stop instrumenting pricing and see how the trace changes.

---

## 12. Key Takeaways

- A trace is a tree of spans sharing one trace ID, with a root span that has no parent.
- No service holds the whole trace; the backend groups spans by trace ID when you open it.
- Read a waterfall by root duration, critical path and shape, not only the longest bar.
- Search for traces with duration, status and attributes, using TraceQL or Jaeger search.
- Put trace IDs in logs and exemplars in metrics so all three signals link together.
- Next up is **Span**, which zooms into a single span: its kind, attributes, events, status and how to create good ones in code.
