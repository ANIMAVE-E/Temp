# Multi-Agent Observability

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-multi-agent-observability

A single agent is hard enough to understand from the outside. A team of agents is harder because one user request becomes many calls. They spread across a supervisor and workers and tools. When a reply is slow or costly or wrong you need to know which part caused it. **Multi-agent observability** records every job as one trace. Inside it each agent step and tool call is a span with its time and cost and result. Metrics per agent show patterns across many jobs. With this in place a slow reply points to the exact span that was slow.

![A trace for job G-103 took 97 seconds. Under it the stock agent took 0.5 seconds and the certificate agent took 95 seconds. The writer agent took 1.3 seconds and cost Rs 0.80. Under the certificate agent the PDF tool took 94.5 seconds](../images/aad-multi-agent-observability/overview.png)

*One trace per job. Each span shows where the time and money went.*

This lesson covers traces and spans and the metrics that matter for a team of agents. It also covers privacy and alerts. A Python example then records six rice orders and finds the slow span and the costly agent.

---

## 1. Understanding Observability

These words describe how you watch a running system.

- **Trace:** The full record of one job from request to reply.
- **Span:** One step inside a trace such as an agent call or a tool call.
- **Parent span:** The step that started another step.
- **Metric:** A number tracked over many jobs such as average time per agent.
- **Job ID:** The ID that ties every span and log line to one job.
- **Redaction:** Removing private data before it is stored in traces.

> 💡 **Think of It Like This**
> 
> Think of a rice mill in Gondia that ships to buyers across India. Each truck has a gate pass. The pass is stamped at the weighbridge and the loading bay and the billing desk with the time at each.
> 
> When a buyer complains of a late truck the manager reads the stamps on that pass. He sees at once that the truck sat at the weighbridge for two hours.
> 
> **The gate pass is the trace and each stamp is a span. Its truck number is the job ID. The manager's weekly report of average loading time is a metric.**

---

## 2. A Real Story: The Slow Replies Nobody Could Explain

Gondia in Maharashtra is called a rice city for its many mills. Buyers ask for quotes with quality certificates before they order.

### 2.1 The Setup

A rice mill in Gondia answered quote requests with a supervisor and a stock agent and a certificate agent and a writer. Owner Sachin Lilhare wanted replies within ten seconds. Developer Pallavi Rahangdale logged each agent to its own file with no shared ID.

### 2.2 What Went Wrong

Some replies took more than a minute and a half. The team could not tell which agent was slow because the logs could not be joined. They blamed the model provider and moved to a costlier model. The slow replies continued.

The monthly bill also rose. Nobody could say which agent was spending the most.

![Replies take over a minute. Separate logs have no job ID so the team blames the model and moves to a costlier model with no change](../images/aad-multi-agent-observability/blind.png)

*Without a joined trace the slow part was invisible.*

### 2.3 Adding Traces

Pallavi added tracing across every agent.

> 💡 **Step by Step**
> 
> - Each quote request got a job ID that all agents and tools passed along.
> - Every agent call and tool call recorded a span with time and cost and a short note.
> - Spans were linked to the span that started them so the trace formed a tree.
> - A daily table showed calls and average time and slowest time and cost for each agent.
> - The first table showed the lab PDF server and the writer agent at once.

---

## 3. Traces and Spans

A trace answers the question of what happened in this job.

| Span Field | Why It Matters |
|---|---|
| Job ID and span ID and parent ID | Join every step into one tree |
| Agent or tool name | See who did the work |
| Start time and duration | Find slow steps |
| Tokens and cost | Find costly steps |
| Short input and output summary | Understand decisions without storing everything |
| Status and error | Find failures and retries |

Pass the job ID in every message between agents as in **Agent Communication**. A span without it cannot be joined to its job.

---

## 4. Metrics for a Team of Agents

Metrics answer the question of how the system behaves over many jobs.

![What to watch splits into traces with one per job and metrics per agent and logs with the job ID and alerts on limits](../images/aad-multi-agent-observability/signals.png)

*Traces explain one job. Metrics and alerts watch them all.*

- **Time per agent:** Average and slowest. The slowest often tells the real story.
- **Cost per agent and per job:** Shows which agent to make cheaper first.
- **Success rate per agent:** Shows which agent fails or gets retried.
- **Handoffs and steps per job:** A rise warns of loops.
- **Budget hits:** How often jobs reach soft or hard limits.

> **Golden Rule**
> 
> Give every job one ID and pass it to every agent and tool. Logs that cannot be joined cannot explain anything.

---

## 5. Privacy and Alerts

Traces hold real user data and should be treated with care.

- **Redact private data:** Remove phone numbers and IDs and payment details before storing spans.
- **Store summaries:** Keep short notes and not full prompts unless debugging needs them.
- **Sample busy systems:** Keep every failed trace and a share of the good ones.
- **Alert on change:** Warn when an agent's slowest time or cost jumps or when loops appear.

### 5.1 Using Standard Tools

You rarely build tracing from scratch. Most teams use OpenTelemetry which is the open standard for traces and metrics and logs. In OpenTelemetry the job ID of this lesson is the trace ID and it is created for you.

- **Context propagation:** When one agent calls another over HTTP or a queue the trace context travels in a `traceparent` header defined by the W3C Trace Context standard. The receiving agent continues the same trace instead of starting a new one.
- **GenAI attributes:** OpenTelemetry has semantic conventions for generative AI with attribute names such as `gen_ai.request.model` and `gen_ai.usage.input_tokens`. Using the standard names lets any backend chart tokens and models without custom code.
- **LLM tracing services:** Tools such as LangSmith and Langfuse and Arize Phoenix show agent traces with prompts and tool calls. The OpenAI Agents SDK and LangGraph can send traces to such tools with little setup.
- **Your own job ID still helps:** Add the business ID such as the quote number as a span attribute so support staff can search by it.

The ideas in this lesson apply whichever tool you choose. The Python example below builds the same tree by hand so you can see what these tools record.

---

## 6. Trace a Team in Python

This example traces six rice quote jobs. Each has a supervisor and a stock agent and a certificate agent with a PDF tool and a writer. Two jobs hit a slow PDF server. It prints the slowest job as a tree and then a table per span. The times are fixed numbers so the run is instant.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import itertools

SLOW_CERT = {"G-103", "G-105"}
ids = itertools.count(1)


class Trace:
    def __init__(self, job):
        self.job, self.spans = job, []

    def span(self, name, parent, ms, cost, note=""):
        sid = next(ids)
        self.spans.append({"id": sid, "name": name, "parent": parent, "ms": ms, "cost": cost, "note": note})
        return sid


def run_job(job):
    t = Trace(job)
    root = t.span("supervisor", None, 300, 0.20)
    t.span("stock agent", root, 450, 0.10, "2,000 bags of Sona Masoori in stock")
    cert = t.span("certificate agent", root, 95000 if job in SLOW_CERT else 600, 0.05)
    t.span("pdf tool", cert, 94500 if job in SLOW_CERT else 400, 0.0, "lab PDF server" if job in SLOW_CERT else "")
    t.span("writer agent", root, 1300, 0.80, "big model used to format a short reply")
    return t


def total_ms(trace):
    return sum(s["ms"] for s in trace.spans if s["parent"] == trace.spans[0]["id"]) + trace.spans[0]["ms"]


def show(trace):
    def walk(parent, depth):
        for s in trace.spans:
            if s["parent"] == parent:
                print(f"  {'  ' * depth}{s['name']:<18} {s['ms'] / 1000:>6.1f} s  Rs {s['cost']:.2f}  {s['note']}".rstrip())
                walk(s["id"], depth + 1)
    walk(None, 0)


traces = [run_job(f"G-10{i}") for i in range(1, 7)]
slowest = max(traces, key=total_ms)
print(f"slowest job {slowest.job} took {total_ms(slowest) / 1000:.1f} s")
show(slowest)
print()
print(f"{'span':<18} {'count':<6} {'average':<9} {'slowest':<9} cost")
names = ["supervisor", "stock agent", "certificate agent", "pdf tool", "writer agent"]
for name in names:
    spans = [s for t in traces for s in t.spans if s["name"] == name]
    avg = sum(s["ms"] for s in spans) / len(spans) / 1000
    top = max(s["ms"] for s in spans) / 1000
    cost = sum(s["cost"] for s in spans)
    print(f"{name:<18} {len(spans):<6} {avg:>5.1f} s   {top:>5.1f} s   Rs {cost:.2f}")
```

### 6.2 What You Will See

Save the file as rice_tracing.py and run `python rice_tracing.py`.

```text
slowest job G-103 took 97.0 s
  supervisor            0.3 s  Rs 0.20
    stock agent           0.5 s  Rs 0.10  2,000 bags of Sona Masoori in stock
    certificate agent    95.0 s  Rs 0.05
      pdf tool             94.5 s  Rs 0.00  lab PDF server
    writer agent          1.3 s  Rs 0.80  big model used to format a short reply

span               count  average   slowest   cost
supervisor         6        0.3 s     0.3 s   Rs 1.20
stock agent        6        0.5 s     0.5 s   Rs 0.60
certificate agent  6       32.1 s    95.0 s   Rs 0.30
pdf tool           6       31.8 s    94.5 s   Rs 0.00
writer agent       6        1.3 s     1.3 s   Rs 4.80
```

### 6.3 How the Code Works

1. **Trace.** Holds the spans of one job. Each span has an ID and a parent and a time and a cost and a note.
2. **run_job.** Records the spans of one quote job. The certificate agent's PDF tool is slow for two jobs.
3. **show.** Prints a trace as a tree by walking from each span to its children.
4. **The table.** Groups spans by name and prints count and average and slowest and cost.
5. **Own time and real tools.** Each span here records only its own work and the job total adds them up as if the steps ran one after another. In OpenTelemetry a parent span lasts from its start to its end so its duration includes its children. Steps that run in parallel overlap so the job's wall time is less than the sum.

Look at the tree. Almost all of the 97 seconds sat in the PDF tool under the certificate agent. Then look at the table. The writer agent cost Rs 4.80 across six jobs. That was more than every other span together because it used a big model to format a short reply.

### 6.4 Try These Changes Yourself

1. Add a timeout span for the PDF tool and see the slowest job shrink.
2. Lower the writer's cost to Rs 0.10 as if it used a small model and compare the totals.
3. Add a status field and count failed spans per agent.

---

## 7. Common Mistakes

Observability gaps hide the cause of most production problems.

### 7.1 Mistakes Teams Make

- Logging each agent separately with no shared job ID.
- Recording time but not cost.
- Looking only at averages and never the slowest jobs.
- Storing full prompts with private data.
- Changing models before finding the slow span.
- Having no alerts so problems are found by users.

> **Golden Rule**
> 
> Find the slow or costly span before changing anything. A trace often shows the problem is not where everyone assumed.

---

## 8. Interview Questions

These questions check whether you can watch a team of agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a trace? | The full record of one job from request to reply. |
| What is a span? | One step inside a trace such as an agent or tool call. |
| Why pass a job ID everywhere? | So every step can be joined into one trace. |
| How does a trace continue across agents in different services? | The trace context is passed in a traceparent header so the next agent adds its spans to the same trace. |
| Which metrics matter per agent? | Time and cost and success rate and steps per job. |
| How do you protect privacy in traces? | Redact private data and store summaries. |
| Why look at the slowest jobs? | Averages hide the cases users complain about. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Record one trace per job with a span per step.
- Pass the job ID to every agent and tool.
- Track time and cost and success per agent.
- Redact private data and sample busy systems.
- Alert on jumps in cost and time and steps.

### 9.2 What Comes Next

Traces show where something went wrong. The next lesson **Debugging Multi-Agent Workflows** shows how to find out why.

