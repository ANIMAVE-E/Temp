# Agent Execution Traces

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-execution-traces

A single agent run can plan and call tools and call the model again and loop several times. Log records show the events but not how they fit together. When an answer is wrong you need to see the whole run. Which step came first and what each step received and returned and how long each took. **An execution trace** is the record of one run as a tree of spans. A span is one unit of work such as a model call or a tool call. Each span has a name and a start time and an end time and a link to its parent span. It also carries useful details like the model name and tokens and the tool result. Reading a trace is like replaying the run step by step.

![An agent run is the root span. Under it are a plan model call and a search stock tool call and a write reply model call. The answer comes with its full history](../images/aad-agent-execution-traces/overview.png)

*One run seen as a tree of steps.*

This lesson covers spans and how they nest and what details to attach. It also covers how to read a trace to find a fault. A Python example then traces a supply agent that gives a wrong stock answer and finds the step that caused it.

---

## 1. Understanding Execution Traces

These words describe how a run is recorded as a whole.

- **Trace:** All the connected spans of a single run. Every span in it carries the same trace id.
- **Span:** One timed unit of work inside a trace.
- **Root span:** The top span that covers the whole run.
- **Child span:** A span started inside another span.
- **Attributes:** Details attached to a span such as model or tokens.
- **Waterfall view:** A picture of spans as bars along a time line.

> 💡 **Think of It Like This**
> 
> Think of a site diary at a railway bridge project near Noney. The site engineer writes the day as a list of jobs. Under each job he writes the smaller tasks with the time they started and ended and what came out of them.
> 
> When a pier is poured with the wrong mix he opens the diary. He follows the job down to the task that mixed the concrete and sees which bag batch was used.
> 
> **The whole day is the trace. Each job and task is a span. Writing tasks under their job is how child spans hang from a parent.**

---

## 2. A Real Story: Four Hundred Bags

Noney is a district in western Manipur. The Jiribam to Imphal railway line passes through its hills over some of the tallest railway bridge piers in the world.

### 2.1 The Setup

A contractor building a road bridge near Noney used an agent to answer material questions from site engineers. It planned an answer and searched the stock system and wrote a reply. Project manager Gaikhuanlung Kamei wanted engineers to get answers without calling the store. Developer Achingliu Pamei logged each step as a separate line.

### 2.2 What Went Wrong

An engineer asked whether there was cement for pier 7. The agent said 400 bags were ready. In fact the store was empty and the pour was cancelled after the crew had gathered. Logs showed plan done and tool called and reply sent but not what the tool returned.

Nobody could tell whether the model had made up the number or the tool had given it.

![An engineer asked about cement. The agent said 400 bags were ready. The store was actually empty. Pier work stopped for a day](../images/aad-agent-execution-traces/wrong.png)

*Logs showed steps but not what each one returned.*

### 2.3 Tracing Every Run

Achingliu wrapped every step of the agent in a span.

> 💡 **Step by Step**
> 
> - Each run opened a root span with the question.
> - Model calls became child spans with the model name and tokens.
> - Each tool call became a child span with its inputs and its result.
> - Every span saved when it began and finished.
> - Failures marked the span as an error with the message.
> - The trace of the bad run showed the tool read old cached stock.

---

## 3. Anatomy of a Span

Each span holds a few standard fields and some free details.

![One span holds a name and kind and a parent span id and start and end time and inputs and outputs and tokens](../images/aad-agent-execution-traces/span.png)

*Small records that join into a tree.*

| Field | Example |
|---|---|
| name | search_stock |
| kind | tool |
| parent | the agent run span |
| start and end | 900 ms to 1020 ms |
| attributes | item cement and source cache |
| status | ok or error |

> **Golden Rule**
> 
> Record what each tool returned and not only that it was called. Most wrong answers trace back to a step that gave the model bad input.

Real tracers follow the same shape. OpenTelemetry gives every span a trace id shared by the whole run and its own span id and a parent span id. Its conventions for generative AI add standard attribute names for things like the model name and input and output tokens. OpenTelemetry already uses a field called span kind for other values such as client and server. So the type of step such as model call or tool call usually goes in an attribute instead. The example below keeps one run per tracer so it leaves out the trace id.

---

## 4. Reading a Trace

A few habits make traces quick to read.

- **Start at the answer:** Look at the last model call and what it was given.
- **Walk up the inputs:** Find which earlier span produced each input.
- **Check the waterfall:** Long bars show where time went.
- **Look for errors and retries:** Repeated spans often mean a loop.
- **Compare with a good run:** The first difference is often the cause.

---

## 5. What to Attach to Spans

Attributes turn a timed box into a useful record.

| Span Kind | Useful Attributes |
|---|---|
| Run | User id and question and final answer |
| Model call | Model and prompt version and tokens |
| Tool call | Tool name and arguments and result size or summary |
| Retrieval | Query and document ids and scores |
| Any span | Status and error message |

---

## 6. Tracing an Agent in Python

This example builds a small tracer with a context manager that opens and closes spans. A supply agent answers whether there is cement for pier 7. Its stock tool reads a cache that is twelve days old. The trace is printed as a tree and as a waterfall. A small check then flags tool results with old data. The run is repeated without the cache to show the right answer.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A fake clock keeps the times fixed.

```python
import itertools
from contextlib import contextmanager


class Clock:
    def __init__(self):
        self.ms = 0

    def advance(self, ms):
        self.ms += ms


class Tracer:
    def __init__(self, clock):
        self.clock = clock
        self.spans = []
        self.stack = []
        self.ids = itertools.count(1)

    @contextmanager
    def span(self, name, kind, **attrs):
        span = {
            "id": next(self.ids),
            "parent": self.stack[-1]["id"] if self.stack else None,
            "name": name,
            "kind": kind,
            "start": self.clock.ms,
            "attrs": dict(attrs),
            "status": "ok",
        }
        self.spans.append(span)
        self.stack.append(span)
        try:
            yield span
        except Exception as exc:
            span["status"] = "error"
            span["attrs"]["error"] = str(exc)
            raise
        finally:
            span["end"] = self.clock.ms
            self.stack.pop()


STOCK = {"cement": {"bags": 0, "updated": "2026-11-18"}, "steel": {"tonnes": 12, "updated": "2026-11-21"}}
CACHE = {"cement": {"bags": 400, "updated": "2026-11-09"}}


def search_stock(item, use_cache):
    if use_cache and item in CACHE:
        return CACHE[item], "cache"
    return STOCK[item], "store"


def run_agent(tracer, clock, question, item, use_cache):
    with tracer.span("agent run", "run", question=question) as run:
        with tracer.span("plan", "llm", model="model-a", tokens=640):
            clock.advance(900)
        with tracer.span("search_stock", "tool", item=item) as tool:
            clock.advance(120)
            result, source = search_stock(item, use_cache)
            tool["attrs"].update(source=source, result=result)
        with tracer.span("write reply", "llm", model="model-a", tokens=410) as reply:
            clock.advance(700)
            bags = result.get("bags", 0)
            answer = f"Yes {bags} bags of cement are in stock" if bags else "Cement is out of stock"
            reply["attrs"]["answer"] = answer
        run["attrs"]["answer"] = answer
    return answer


def print_tree(spans):
    children = {}
    for s in spans:
        children.setdefault(s["parent"], []).append(s)

    def walk(parent, depth):
        for s in children.get(parent, []):
            ms = s["end"] - s["start"]
            shown = {k: v for k, v in s["attrs"].items() if k not in ("question",)}
            label = "  " * depth + s["name"]
            print(f"  {label:<16} {s['kind']:<4} {ms:>5} ms  {shown}")
            walk(s["id"], depth + 1)

    walk(None, 0)


def print_waterfall(spans, width=40):
    total = max(s["end"] for s in spans)
    for s in spans:
        a = round(s["start"] / total * width)
        b = max(a + 1, round(s["end"] / total * width))
        print(f"  {s['name']:<14} |{' ' * a}{'#' * (b - a)}{' ' * (width - b)}|")


def find_suspects(spans):
    out = []
    for s in spans:
        r = s["attrs"].get("result")
        if s["kind"] == "tool" and r and r.get("updated", "") < "2026-11-15":
            out.append(f"{s['name']} read {s['attrs']['source']} data from {r['updated']}")
    return out


def main():
    q = "Do we have cement for pier 7?"
    clock = Clock()
    tracer = Tracer(clock)
    print("Question:", q)
    print("Answer:", run_agent(tracer, clock, q, "cement", use_cache=True))
    print()
    print("Trace tree")
    print_tree(tracer.spans)
    print()
    print("Waterfall")
    print_waterfall(tracer.spans)
    print()
    print("Suspects:", find_suspects(tracer.spans))
    tokens = sum(s["attrs"].get("tokens", 0) for s in tracer.spans)
    print("Total tokens in run:", tokens)
    print()
    clock2 = Clock()
    tracer2 = Tracer(clock2)
    print("After the fix with no cache:", run_agent(tracer2, clock2, q, "cement", use_cache=False))


main()
```

### 6.2 What You Will See

Save the file as execution_traces.py and run `python execution_traces.py`.

```text
Question: Do we have cement for pier 7?
Answer: Yes 400 bags of cement are in stock

Trace tree
  agent run        run   1720 ms  {'answer': 'Yes 400 bags of cement are in stock'}
    plan           llm    900 ms  {'model': 'model-a', 'tokens': 640}
    search_stock   tool   120 ms  {'item': 'cement', 'source': 'cache', 'result': {'bags': 400, 'updated': '2026-11-09'}}
    write reply    llm    700 ms  {'model': 'model-a', 'tokens': 410, 'answer': 'Yes 400 bags of cement are in stock'}

Waterfall
  agent run      |########################################|
  plan           |#####################                   |
  search_stock   |                     ###                |
  write reply    |                        ################|

Suspects: ['search_stock read cache data from 2026-11-09']
Total tokens in run: 1050

After the fix with no cache: Cement is out of stock
```

### 6.3 How the Code Works

1. **Tracer.span.** Opens a span with a parent from the stack and closes it with an end time.
2. **run_agent.** Wraps the plan and the tool call and the reply in spans.
3. **print_tree.** Shows each span under its parent with time and attributes.
4. **print_waterfall.** Draws each span as a bar on the run time line.
5. **find_suspects.** Flags tool results whose data is older than a set date.

Look at the trace tree. The model did not invent the number. Its search_stock span read from the cache and got 400 bags dated 9 November. The waterfall shows the model calls took most of the time. Without the cache the same question gets the right answer that cement is out of stock.

### 6.4 Try These Changes Yourself

1. Make search_stock raise an error and see the span status.
2. Add a second tool call for steel and print the tree.
3. Print the share of run time spent in model calls.

---

## 7. Common Mistakes

These mistakes leave gaps exactly where answers go wrong.

### 7.1 Mistakes Teams Make

- Logging steps without linking them into one run.
- Not saving tool results or their source.
- Spans without parent ids so the tree cannot be built.
- No status on failed spans.
- Saving full documents in every span and filling storage.
- Tracing only some runs with no way to find the bad one.

> **Golden Rule**
> 
> Give every span a parent id. Without it you have a pile of timed records and not a story of the run.

---

## 8. Interview Questions

These questions check whether you understand execution traces.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a trace? | A tree of spans covering a single run. |
| What is a span? | One timed unit of work inside a trace. |
| How do spans nest? | Each child span stores its parent span id. |
| What should a tool span record? | Its inputs and result and status. |
| What does a waterfall view show? | Where time went during the run. |
| How do you find the cause of a bad answer? | Walk back from the last model call through its inputs. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A trace is a tree of spans for one run.
- Spans have names and times and parents.
- Attach model and tokens and tool results.
- Read traces from the answer backwards.
- Compare bad runs with good ones.

### 9.2 What Comes Next

Tool calls cause many failures. The next lesson **Tool-Call Tracing** looks closely at recording every call an agent makes to the outside world.

