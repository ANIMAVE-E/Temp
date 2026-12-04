# Supervisor Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-supervisor-pattern

When several agents work on one job someone has to keep them in line. In a fixed pipeline each agent runs once in order and passes its output on. Nobody checks whether the outputs agree with each other or with the facts. **The supervisor pattern** puts one agent in charge of the others. The supervisor decides which worker runs next and what to give it. It checks each result against the shared facts of the job. A result with problems goes back to the worker with clear feedback. A worker that keeps failing is stopped after a few rounds and the job goes to a person. The supervisor finishes only when every piece agrees.

![A supervisor agent directs a quality worker and an invoice worker and a shipping worker. Each output is checked against shared facts](../images/aad-supervisor-pattern/overview.png)

*One agent in charge of the whole job.*

This lesson covers what a supervisor does and how its review loop works. It also covers how it differs from a router and from an orchestrator. A Python example then prepares rice export papers with and without a supervisor.

---

## 1. Understanding the Supervisor Pattern

These words describe one agent managing others.

- **Supervisor:** An agent that directs workers and reviews their results.
- **Worker:** An agent that does one kind of task when asked.
- **Shared facts:** The agreed details of the job that every result must match.
- **Review:** The supervisor checking a result before accepting it.
- **Feedback:** Specific problems sent back to a worker.
- **Round limit:** The most times a worker may retry before escalation.

> 💡 **Think of It Like This**
> 
> Think of the export desk at a rice mill in Kaithal. Three clerks prepare the quality report and the invoice and the shipping papers. A senior clerk sits with the order sheet.
> 
> She hands each clerk the job and reads every paper they hand back. If the weight on the invoice differs from the order sheet she hands it back with a note. If a clerk gets it wrong three times she calls the manager.
> 
> **The senior clerk is the supervisor. The order sheet holds the shared facts. Her note on the returned paper is the feedback.**

---

## 2. A Real Story: Papers That Disagreed

Kaithal is a district in northern Haryana. Its mills process much of the basmati rice grown in the surrounding fields.

### 2.1 The Setup

A basmati mill in Kaithal used three agents to prepare papers for each export lot. One wrote the quality report and one the invoice and one the shipping papers. Owner Rajbir Malik wanted papers ready the same day a lot was packed. Developer Neha Saini ran the three agents one after another.

### 2.2 What Went Wrong

For lot KTL-88 the invoice agent read 2,000 kg instead of 20,000 kg. The shipping agent cut the lot number to KTL-8. Each paper looked fine alone and nobody compared them.

The buyer's bank rejected the papers and the shipment sat at the port for four days.

![Workers ran in fixed order. The invoice showed 2,000 kg. Its shipping lot number was cut short. So the buyer rejected the papers](../images/aad-supervisor-pattern/mismatch.png)

*Nobody checked the papers against each other.*

### 2.3 Adding a Supervisor

Neha put a supervisor agent over the three workers.

> 💡 **Step by Step**
> 
> - The order sheet became the shared facts for every lot.
> - The supervisor gave each worker the facts and asked for its paper.
> - Every paper was checked for lot number and weight and amount.
> - A paper with problems went back with a list of what to fix.
> - A worker got at most three rounds before staff were called.
> - Papers were released only when all three agreed.

---

## 3. The Review Loop

A supervisor repeats one loop until the job is done.

![Pick the next worker. The worker produces output. The supervisor checks it. It is sent back with feedback. It is accepted or escalated](../images/aad-supervisor-pattern/loop.png)

*Direct and check and correct.*

| Step | Supervisor Question |
|---|---|
| Pick | Which worker should go next |
| Brief | What facts does it need |
| Check | Does the result match the facts |
| Feedback | What exactly must change |
| Finish | Do all results agree now |

> **Golden Rule**
> 
> Give feedback as a list of exact problems. A worker told only try again usually makes the same mistake.

---

## 4. Supervisor or Router or Orchestrator

These patterns are often confused.

| Pattern | Main Job | Checks Results |
|---|---|---|
| Router | Send one request to one handler | No |
| Orchestrator | Split a task and combine parts | Sometimes |
| Supervisor | Direct workers and review each result | Yes always |

---

## 5. Designing the Checks

A supervisor is only as good as its checks.

- **Prefer code checks:** Compare numbers and ids with plain code where possible.
- **Use a model for judgment:** Tone or completeness may need a model review.
- **Check across results:** Papers must agree with each other and with the facts.
- **Limit rounds:** Stop loops that do not converge.
- **Keep the supervisor small:** It should judge and direct and not redo the work.

One more risk is specific to model based supervisors. When the supervisor retells a worker's answer in its own words it can drop or change details. This is like a game of telephone. If a worker result passes review unchanged then forward the worker output as it is. Do not let the supervisor rewrite it. Also keep the supervisor's own context small. Give it the shared facts and the check results rather than every worker's full working.

---

## 6. A Supervisor in Python

This example prepares three papers for lot KTL-88 of 400 bags at 50 kg each. The invoice worker gets the weight wrong on its first try and the shipping worker cuts the lot number. A fixed pipeline runs each worker once. The supervisor checks each paper against the facts and sends it back with feedback for up to three rounds.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The workers are scripted stand ins for model agents.

```python
FACTS = {"lot": "KTL-88", "bags": 400, "kg_per_bag": 50, "rate_per_kg": 92}


class QualityWorker:
    def run(self, facts, feedback):
        return {"lot": facts["lot"], "net_kg": facts["bags"] * facts["kg_per_bag"], "grade": "A"}


class InvoiceWorker:
    def __init__(self):
        self.calls = 0

    def run(self, facts, feedback):
        self.calls += 1
        kg = facts["bags"] * facts["kg_per_bag"]
        if self.calls == 1:
            kg = 2000
        return {"lot": facts["lot"], "net_kg": kg, "amount": kg * facts["rate_per_kg"]}


class ShippingWorker:
    def __init__(self):
        self.calls = 0

    def run(self, facts, feedback):
        self.calls += 1
        lot = "KTL-8" if self.calls == 1 else facts["lot"]
        return {"lot": lot, "net_kg": facts["bags"] * facts["kg_per_bag"], "truck": "HR-08-4471"}


def check(name, out, facts):
    problems = []
    if out["lot"] != facts["lot"]:
        problems.append(f"lot should be {facts['lot']} not {out['lot']}")
    expected = facts["bags"] * facts["kg_per_bag"]
    if out["net_kg"] != expected:
        problems.append(f"net_kg should be {expected} not {out['net_kg']}")
    if name == "invoice" and out["amount"] != out["net_kg"] * facts["rate_per_kg"]:
        problems.append("amount does not match weight")
    return problems


def fixed_pipeline(workers):
    docs = {name: w.run(FACTS, None) for name, w in workers.items()}
    return docs


def supervisor(workers, max_rounds=3):
    docs = {}
    log = []
    for name, worker in workers.items():
        feedback = None
        for round_no in range(1, max_rounds + 1):
            out = worker.run(FACTS, feedback)
            problems = check(name, out, FACTS)
            if not problems:
                docs[name] = out
                log.append(f"{name:<9} round {round_no}  accepted")
                break
            feedback = problems
            log.append(f"{name:<9} round {round_no}  sent back: {'; '.join(problems)}")
        else:
            log.append(f"{name:<9} gave up after {max_rounds} rounds  escalate to staff")
    return docs, log


def mismatches(docs):
    kgs = {d["net_kg"] for d in docs.values()}
    lots = {d["lot"] for d in docs.values()}
    return len(kgs) > 1 or len(lots) > 1


def main():
    print("Fixed pipeline with no supervisor")
    docs = fixed_pipeline({"quality": QualityWorker(), "invoice": InvoiceWorker(), "shipping": ShippingWorker()})
    for name, d in docs.items():
        print(f"  {name:<9} {d}")
    print("  documents disagree:", mismatches(docs))
    print()
    print("Supervisor checks each worker")
    docs, log = supervisor({"quality": QualityWorker(), "invoice": InvoiceWorker(), "shipping": ShippingWorker()})
    for line in log:
        print(" ", line)
    for name, d in docs.items():
        print(f"  {name:<9} {d}")
    print("  documents disagree:", mismatches(docs))


main()
```

### 6.2 What You Will See

Save the file as supervisor.py and run `python supervisor.py`.

```text
Fixed pipeline with no supervisor
  quality   {'lot': 'KTL-88', 'net_kg': 20000, 'grade': 'A'}
  invoice   {'lot': 'KTL-88', 'net_kg': 2000, 'amount': 184000}
  shipping  {'lot': 'KTL-8', 'net_kg': 20000, 'truck': 'HR-08-4471'}
  documents disagree: True

Supervisor checks each worker
  quality   round 1  accepted
  invoice   round 1  sent back: net_kg should be 20000 not 2000
  invoice   round 2  accepted
  shipping  round 1  sent back: lot should be KTL-88 not KTL-8
  shipping  round 2  accepted
  quality   {'lot': 'KTL-88', 'net_kg': 20000, 'grade': 'A'}
  invoice   {'lot': 'KTL-88', 'net_kg': 20000, 'amount': 1840000}
  shipping  {'lot': 'KTL-88', 'net_kg': 20000, 'truck': 'HR-08-4471'}
  documents disagree: False
```

### 6.3 How the Code Works

1. **FACTS.** The order sheet with lot and bags and weight and rate.
2. **Workers.** Three classes that return a paper and make one mistake on the first call.
3. **check.** Lists problems with lot number and weight and amount.
4. **supervisor.** Runs each worker and sends problems back until accepted or out of rounds.
5. **mismatches.** Tells whether the final papers disagree.

Look at the fixed pipeline. The invoice claims 2,000 kg and the shipping paper says KTL-8 so the papers disagree. Under the supervisor each wrong paper was sent back once with the exact problem and fixed in round two. All three papers now show 20,000 kg and lot KTL-88.

### 6.4 Try These Changes Yourself

1. Make the invoice worker always wrong and see the escalation.
2. Add a check that the grade in the quality report is A or B.
3. Count how many worker calls the supervisor made.

### 6.5 The Same Loop as a LangGraph Graph

The plain loop above always runs workers in a fixed order. A real supervisor chooses the next worker by looking at the current state. LangGraph models this with a supervisor node that returns a `Command`. The `goto` field names the next node and `update` changes the shared state. Every worker edge leads back to the supervisor so it reviews each result before anything else runs. This version needs the `langgraph` package and no API key. The supervisor here is plain code. In a real system you can let a model pick the next worker and keep the checks in code.

```python
from typing import TypedDict

from langgraph.graph import StateGraph, START, END
from langgraph.types import Command

FACTS = {"lot": "KTL-88", "net_kg": 20000}


class State(TypedDict):
    docs: dict
    tries: dict
    log: list


def invoice(state: State) -> dict:
    n = state["tries"].get("invoice", 0) + 1
    kg = 2000 if n == 1 else FACTS["net_kg"]
    paper = {"lot": FACTS["lot"], "net_kg": kg}
    return {"docs": {**state["docs"], "invoice": paper}, "tries": {**state["tries"], "invoice": n}}


def shipping(state: State) -> dict:
    n = state["tries"].get("shipping", 0) + 1
    lot = "KTL-8" if n == 1 else FACTS["lot"]
    paper = {"lot": lot, "net_kg": FACTS["net_kg"]}
    return {"docs": {**state["docs"], "shipping": paper}, "tries": {**state["tries"], "shipping": n}}


def supervisor(state: State) -> Command:
    for name in ["invoice", "shipping"]:
        paper = state["docs"].get(name)
        if paper == FACTS:
            continue
        if state["tries"].get(name, 0) >= 3:
            return Command(goto=END, update={"log": state["log"] + [f"escalate {name}"]})
        note = "first draft" if paper is None else f"fix {paper}"
        return Command(goto=name, update={"log": state["log"] + [f"send {name}: {note}"]})
    return Command(goto=END, update={"log": state["log"] + ["all papers agree"]})


builder = StateGraph(State)
builder.add_node("supervisor", supervisor)
builder.add_node("invoice", invoice)
builder.add_node("shipping", shipping)
builder.add_edge(START, "supervisor")
builder.add_edge("invoice", "supervisor")
builder.add_edge("shipping", "supervisor")
graph = builder.compile()

result = graph.invoke({"docs": {}, "tries": {}, "log": []})
for line in result["log"]:
    print(line)
```

Run it and the log shows the supervisor sending each worker back until its paper matches the facts.

```text
send invoice: first draft
send invoice: fix {'lot': 'KTL-88', 'net_kg': 2000}
send shipping: first draft
send shipping: fix {'lot': 'KTL-8', 'net_kg': 20000}
all papers agree
```

The supervisor keeps a try count per worker in the state. After three tries it ends the graph with an escalate line instead of looping forever. LangChain also publishes a prebuilt supervisor and shows how to build one by wrapping each worker as a tool that the supervisor model can call. The idea is the same in every version. One node owns the decision about what runs next and every result passes through it.

---

## 7. Common Mistakes

These mistakes turn a supervisor into a bottleneck or a rubber stamp.

### 7.1 Mistakes Teams Make

- A supervisor that accepts every result without checking.
- Vague feedback that workers cannot act on.
- No round limit so loops run forever.
- A supervisor that redoes the work itself.
- Checking each result alone and never across results.
- No escalation path to a person.

> **Golden Rule**
> 
> Check results against shared facts and against each other. Most errors in multi agent jobs are disagreements between parts that each look fine alone.

---

## 8. Interview Questions

These questions check whether you understand the supervisor pattern.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a supervisor agent do? | Directs workers and reviews every result. |
| How is it different from a router? | A router only sends requests while a supervisor checks results. |
| What makes feedback useful? | A list of exact problems to fix. |
| Why limit rounds? | To stop loops that never converge. |
| What should checks compare? | Results with shared facts and with each other. |
| What happens when a worker keeps failing? | The job goes to a person. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A supervisor directs and reviews workers.
- Keep shared facts for every job.
- Send back exact problems.
- Limit rounds and escalate.
- Check results against each other.

### 9.2 What Comes Next

Some tasks split into many parts that are joined at the end. The next lesson **Orchestrator-Worker Pattern** covers planning and splitting work across workers.

