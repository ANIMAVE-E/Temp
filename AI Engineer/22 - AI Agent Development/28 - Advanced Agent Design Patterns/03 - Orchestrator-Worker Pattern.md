# Orchestrator-Worker Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-orchestrator-worker-pattern-m28

Earlier in the course the orchestrator worker idea appeared as a workflow where a model plans the parts of a job. As a system grows this becomes an architecture choice with its own risks. Workers turn into separate agents with their own tools and their own costs. An orchestrator that plans freely may start ten workers for a question that needs two. One slow worker can hold back the whole answer. **The orchestrator worker pattern** at this level means a planner that picks workers from a fixed registry. It starts only the workers the request needs and caps how many run. Every worker gets a time limit and the merge step names any part that did not arrive.

![A visitor question goes to an orchestrator that plans subtasks. Workers come from a registry. Each worker has a time limit. The combined answer names any gaps](../images/aad-orchestrator-worker-pattern-m28/overview.png)

*Plan the parts and bound the work.*

This lesson covers the building blocks of a bounded orchestrator and how to merge worker results. It also covers when the pattern costs more than it gives. A Python example then answers fair visitors with a free planner and a bounded one.

---

## 1. Understanding the Pattern at Scale

These words describe an orchestrator that manages many worker agents.

- **Orchestrator:** The agent that plans subtasks and combines results.
- **Worker agent:** An agent with its own tools that handles one kind of subtask.
- **Worker registry:** The fixed list of worker kinds the orchestrator may start.
- **Fan out:** How many workers one request starts.
- **Per worker timeout:** The most time a single worker may take.
- **Merge step:** Joining worker results into one answer.

> 💡 **Think of It Like This**
> 
> Think of the information tent at the Shivratri fair in Mandi. A volunteer lead hears each question and sends runners to the bus office or the police post or the temple committee. For a parking question she sends one runner and not the whole team.
> 
> If the runner to the weather office is not back in five minutes she answers with what she has. She also says the weather update is coming later.
> 
> **The lead is the orchestrator. Runners are workers from a fixed list. Five minutes is the per worker timeout.**

---

## 2. A Real Story: Ten Runners for One Question

Mandi is a town on the Beas river in Himachal Pradesh. Its week long International Shivratri fair brings hundreds of village deities and many visitors.

### 2.1 The Setup

The district tourism office in Mandi ran a fair help agent. An orchestrator planned what to look up and started worker agents for buses and the procession and parking and weather and temples. Tourism officer Kamal Thakur wanted visitors answered within seconds. Developer Ritika Rana let the orchestrator plan freely.

### 2.2 What Went Wrong

A visitor asked how to reach the procession and where to park. The orchestrator started ten workers including one per temple and one for weather. The weather service was slow that week and the answer waited for it every time.

Replies took about forty seconds and each cost five times more than needed. Many visitors gave up and phoned the office.

![A simple parking question started ten workers. The slow weather worker blocked the reply. The answer came after 40 seconds](../images/aad-orchestrator-worker-pattern-m28/fanout.png)

*Free planning started far too much work.*

### 2.3 Bounding the Orchestrator

Ritika put limits around the orchestrator.

> 💡 **Step by Step**
> 
> - Worker kinds were listed in a registry with cost and typical time.
> - The orchestrator chose only workers linked to words in the question.
> - One request could start at most four workers.
> - Six temple lookups became one worker for all temples.
> - Every worker had a five second limit.
> - The merged answer named any part that was missing.

---

## 3. Building Blocks

A bounded orchestrator rests on four pieces.

![A bounded orchestrator rests on a worker registry and a fan out limit and a time limit per worker and a merge step that names gaps](../images/aad-orchestrator-worker-pattern-m28/bounds.png)

*Limits that keep planning sane.*

| Piece | What It Prevents |
|---|---|
| Registry | Workers that do not exist or are unsafe |
| Fan out limit | Runaway cost on simple requests |
| Grouping | One worker per item when one would do |
| Timeout | A slow worker holding back the answer |
| Merge with gaps | Silent missing parts |

> **Golden Rule**
> 
> Cap the number of workers one request may start. A planner with no cap will sometimes plan far more work than the question needs.

### 3.1 Letting a Model Plan Inside the Bounds

In a real system the orchestrator is usually a model that reads the question and writes a plan. Structured output keeps that plan inside the registry. The worker kind is a fixed set of names so the model cannot invent a new worker. The cap and the removal of repeats are then applied in plain code. A prompt that says use at most four can be ignored but a slice in code cannot.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

WorkerKind = Literal["bus", "procession", "parking", "weather", "temple"]
MAX_WORKERS = 4


class Plan(BaseModel):
    workers: list[WorkerKind]
    reason: str


PLANNER_PROMPT = (
    "You plan lookups for a fair help desk. "
    "Choose only the worker kinds the question really needs. "
    "Use one temple worker for all temples. "
    "Most questions need one or two workers."
)

client = OpenAI()


def plan_question(question: str) -> list[str]:
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=PLANNER_PROMPT,
        input=question,
        text_format=Plan,
    )
    kinds = list(dict.fromkeys(response.output_parsed.workers))
    return kinds[:MAX_WORKERS]


if __name__ == "__main__":
    print(plan_question("How do I reach the procession and where can I park?"))
```

This code uses the OpenAI Python SDK and needs an `OPENAI_API_KEY`. Swap the model name for any small model your account offers. `dict.fromkeys` removes repeated kinds while keeping their order and the slice enforces the cap. The prompt also tells the model how much effort is normal. Anthropic described the same lesson from building its multi agent research system. Early versions started far too many subagents for simple questions. Writing rough effort rules into the orchestrator prompt helped. One example was a single agent for a simple fact and several for a broad comparison.

Graph frameworks have a direct tool for the fan out step. In LangGraph a routing function can return a list of `Send` objects. Each one starts the same worker node with its own input and the results flow back to a merge node. The registry and the cap still belong in your code before those `Send` objects are created.

---

## 4. Merging Worker Results

The merge step decides what the user sees.

- **Keep a fixed order:** Show parts in the same order every time.
- **Remove repeats:** Two workers may return the same fact.
- **Resolve conflicts:** Prefer the worker that owns the data.
- **Name gaps:** Say which part did not arrive and why.
- **Record each part:** Keep which worker produced what for later checks.

---

## 5. When It Is Worth It

The pattern adds planning cost and moving parts.

| Situation | Good Fit |
|---|---|
| Parts depend on the request | Yes |
| Parts need different tools or data | Yes |
| The same fixed steps every time | No use a plain workflow |
| One small lookup | No use one agent |
| Parts need each other's output | Partly plan them in stages |

---

## 6. A Bounded Orchestrator in Python

This example answers fair visitors using five kinds of worker. Each has a cost and a typical time and the weather worker is slow at forty seconds. The naive orchestrator starts every worker plus one per temple with no time limit. The bounded one starts only workers linked to the question and at most four. It groups temples into one worker and gives each worker five seconds.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is scaled down so the run takes under a second.

```python
import asyncio

SCALE = 0.01
TEMPLES = ["Bhootnath", "Panchvaktra", "Ardhnarishwar", "Triloknath", "Shyamakali", "Raj Madhav Rai"]

REGISTRY = {
    "bus": {"seconds": 2, "cost": 0.8, "answer": "HRTC shuttle every 20 min from the bus stand"},
    "procession": {"seconds": 3, "cost": 1.0, "answer": "Jaleb procession leaves Raj Madhav Rai temple at 2 PM"},
    "parking": {"seconds": 2, "cost": 0.6, "answer": "Parking at Paddal ground fills by 11 AM"},
    "weather": {"seconds": 40, "cost": 0.5, "answer": "Clear and 6 C at night"},
    "temple": {"seconds": 3, "cost": 1.2, "answer": "open 5 AM to 9 PM"},
}


def naive_plan(question):
    plan = [("bus", None), ("procession", None), ("parking", None), ("weather", None)]
    plan += [("temple", t) for t in TEMPLES]
    return plan


def bounded_plan(question, limit=4):
    hints = {"bus": ["bus", "reach"], "procession": ["procession", "jaleb"], "parking": ["park"], "weather": ["weather", "cold"]}
    q = question.lower()
    wanted = [(kind, None) for kind, words in hints.items() if any(w in q for w in words)]
    if "temple" in q:
        wanted.append(("temple", "All six temples"))
    return wanted[:limit]


async def worker(kind, item, timeout):
    spec = REGISTRY[kind]
    try:
        await asyncio.wait_for(asyncio.sleep(spec["seconds"] * SCALE), timeout * SCALE)
    except asyncio.TimeoutError:
        return kind, item, None, spec["cost"], timeout
    text = spec["answer"] if item is None else f"{item}: {spec['answer']}"
    return kind, item, text, spec["cost"], spec["seconds"]


async def orchestrate(question, planner, timeout):
    plan = planner(question)
    results = await asyncio.gather(*(worker(k, i, timeout) for k, i in plan))
    answer = [r[2] for r in results if r[2]]
    missing = [r[0] for r in results if r[2] is None]
    cost = sum(r[3] for r in results)
    wall = max(r[4] for r in results)
    return len(plan), answer, missing, cost, wall


def report(title, out):
    n, answer, missing, cost, wall = out
    print(title)
    print(f"  workers started {n}  cost Rs {cost:.1f}  waited {wall} s")
    for line in answer:
        print("   -", line)
    if missing:
        print("  missing:", ", ".join(missing), "(answered without it)")
    print()


def main():
    q = "How do I reach the procession and where can I park?"
    print("Question:", q)
    print()
    report("Naive orchestrator: one worker per topic and per temple, no time limit", asyncio.run(orchestrate(q, naive_plan, 100)))
    report("Bounded orchestrator: only needed workers, at most 4, 5 s limit each", asyncio.run(orchestrate(q, bounded_plan, 5)))
    q2 = "Weather tonight and temple timings please"
    print("Question:", q2)
    print()
    report("Bounded orchestrator", asyncio.run(orchestrate(q2, bounded_plan, 5)))


main()
```

### 6.2 What You Will See

Save the file as orchestrator.py and run `python orchestrator.py`.

```text
Question: How do I reach the procession and where can I park?

Naive orchestrator: one worker per topic and per temple, no time limit
  workers started 10  cost Rs 10.1  waited 40 s
   - HRTC shuttle every 20 min from the bus stand
   - Jaleb procession leaves Raj Madhav Rai temple at 2 PM
   - Parking at Paddal ground fills by 11 AM
   - Clear and 6 C at night
   - Bhootnath: open 5 AM to 9 PM
   - Panchvaktra: open 5 AM to 9 PM
   - Ardhnarishwar: open 5 AM to 9 PM
   - Triloknath: open 5 AM to 9 PM
   - Shyamakali: open 5 AM to 9 PM
   - Raj Madhav Rai: open 5 AM to 9 PM

Bounded orchestrator: only needed workers, at most 4, 5 s limit each
  workers started 3  cost Rs 2.4  waited 3 s
   - HRTC shuttle every 20 min from the bus stand
   - Jaleb procession leaves Raj Madhav Rai temple at 2 PM
   - Parking at Paddal ground fills by 11 AM

Question: Weather tonight and temple timings please

Bounded orchestrator
  workers started 2  cost Rs 1.7  waited 5 s
   - All six temples: open 5 AM to 9 PM
  missing: weather (answered without it)
```

### 6.3 How the Code Works

1. **REGISTRY.** Each worker kind with its typical seconds and cost and answer.
2. **naive_plan.** Starts every kind plus one worker per temple.
3. **bounded_plan.** Picks kinds from hint words and groups temples and caps the list.
4. **worker.** Waits its time under asyncio.wait_for and returns nothing on timeout.
5. **orchestrate.** Runs the plan in parallel and merges answers and missing parts.

Look at the first question. The naive orchestrator started ten workers and spent Rs 10.1 and waited 40 seconds for weather nobody asked about. The bounded one started three workers for Rs 2.4 and answered in 3 seconds. For the weather question the slow worker hit its limit. The answer still gave temple timings and said weather was missing.

### 6.4 Try These Changes Yourself

1. Lower the fan out limit to 2 and ask about bus and parking and weather.
2. Let the weather worker take 4 seconds and see it arrive.
3. Add a food stall worker to the registry with its own hint words.

---

## 7. Common Mistakes

These mistakes make orchestrators slow and costly.

### 7.1 Mistakes Teams Make

- Letting the planner invent worker kinds.
- No cap on workers per request.
- One worker per item instead of one per kind.
- Waiting for the slowest worker with no limit.
- Hiding missing parts in the merged answer.
- Using an orchestrator where a fixed workflow would be enough.

> **Golden Rule**
> 
> Give every worker a time limit and name what is missing. A partial answer now is often worth more than a full answer far too late.

---

## 8. Interview Questions

These questions check whether you can run the pattern at scale.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the orchestrator decide? | Which workers a request needs and how to join results. |
| Why keep a worker registry? | So the planner can start only known and safe workers. |
| What is fan out? | How many workers one request starts. |
| Why a per worker timeout? | So one slow worker cannot hold back the answer. |
| What should the merge do with missing parts? | Name them in the answer. |
| When is a fixed workflow better? | When the steps are the same every time. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Plan only from a fixed registry.
- Cap fan out per request.
- Group items into one worker.
- Time limit every worker.
- Merge in order and name gaps.

### 9.2 What Comes Next

Some tasks need a full plan before any work starts. The next lesson **Planner-Executor Pattern** covers separating planning from doing.

