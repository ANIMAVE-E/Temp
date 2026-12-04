# Orchestrator-Worker Pattern

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-orchestrator-worker-pattern

Some jobs cannot be split ahead of time because the parts depend on the input. One export shipment needs four papers and the next one needs five. The **orchestrator worker pattern** is built for such jobs. A central LLM step called the orchestrator reads the job and decides which subtasks are needed. Worker steps each handle one subtask with a narrow brief. The orchestrator then checks their results and combines them.

![An orchestrator worker workflow. A shipment order goes to an orchestrator that uses an LLM to plan the papers. It chooses workers for this order such as an invoice worker and a packing list worker and a health certificate worker and a residue report worker. All workers feed a cross check and assemble step in code](../images/aad-orchestrator-worker-pattern/overview.png)

*The orchestrator picks the workers for each order. Their results meet in a cross check before the pack is assembled.*

This lesson shows how the pattern differs from simple parallel steps and how to keep the orchestrator within bounds. You will learn how to write narrow briefs for workers and how to cross check their results. A Python example then builds export paper packs for two shipments.

---

## 1. Understanding the Pattern

The pattern has a few parts that each do one job.

- **Orchestrator:** The step that reads the whole job and lists the subtasks it needs. It is usually an LLM call.
- **Worker:** A step that handles one kind of subtask. Each worker can be an LLM call or a tool or plain code.
- **Plan:** The list of subtasks the orchestrator returns as structured data.
- **Plan check:** Code that compares the plan with rules and fixes or rejects it before any worker runs.
- **Brief:** The small set of facts and instructions a worker receives for its subtask.
- **Cross check:** A step that compares worker results with each other and with the original job.
- **Assembly:** The final step that puts the checked results together into one output.

> 💡 **Think of It Like This**
> 
> Think of a building contractor in Kakinada who takes on a new house. He studies the drawing and decides which trades the job needs. A house with a flat concrete roof needs no roof tiler. A house with a sump needs a plumber twice.
> 
> Each trade gets only its own part of the drawing. The electrician does not need the paint colours. At the end the contractor checks that the parts fit. The switch boards must not sit where the carpenter put a cupboard.
> 
> **The contractor is the orchestrator and the trades are the workers. Each one's part of the drawing is the brief. A final walk through is the cross check.**

---

## 2. A Real Story: The Container Held at Rotterdam

Kakinada and the East Godavari belt around it form one of the biggest hubs for farmed shrimp processing in Andhra Pradesh. Containers from its plants usually sail from the container terminals at Visakhapatnam or Chennai. Buyers in Europe and Japan and the United States each ask for their own set of papers.

### 2.1 The Setup

A seafood exporter in Kakinada ships around forty containers of frozen vannamei shrimp a month. Every shipment needs a pack of papers. An invoice and a packing list and a health certificate request are always needed. Shipments to the European Union also need an antibiotic residue test report for the lot.

### 2.2 What Went Wrong

The first system was a fixed workflow that made the same four papers for every shipment. One container went to Rotterdam without the residue report. It waited six days at the port while the report was sent and the exporter paid the demurrage charges.

The team then tried one large agent that wrote every paper for a shipment in one long conversation. On a busy afternoon two shipments were prepared together. The agent put the lot number of one shipment on a certificate for the other. It also wrote the gross weight on a certificate where the net weight belonged. The documentation manager Lakshmi Prasanna caught both by reading every page.

![Comparison of two builds. One agent for every paper mixed up lot numbers of two shipments and wrote gross weight where net was needed while an earlier fixed list missed the residue report and a container waited six days. Orchestrator and workers checked the plan against required papers and gave each worker only its own fields and cross checked weights and lot numbers and ran a mismatched worker again](../images/aad-orchestrator-worker-pattern/one-vs-workers.png)

*The papers did not change. A planner with narrow workers kept each paper clean and the pack consistent.*

### 2.3 Splitting the Job

Developer Ravi Teja rebuilt the system around an orchestrator and a set of workers.

> 💡 **Step by Step**
> 
> - The orchestrator reads the shipment order and the buyer's country and returns a list of papers as JSON.
> - Code checks the list. Papers with no worker are dropped. Papers the region requires are added if missing.
> - Each worker gets a brief with only the fields its paper needs. For the residue report that means only the lot and the weight.
> - Workers run side by side because the papers do not depend on each other.
> - A cross check compares net weight and lot number across every paper and against the order.
> - Any paper that does not match is written again with a note about the mismatch. After a second failure it goes to Lakshmi.

---

## 3. How It Differs From Fixed Parallel Steps

The pattern looks like the fan out in **Parallel Workflow Pattern**. The difference is who decides the branches.

| Pattern | Who Decides the Subtasks | When to Use It |
|---|---|---|
| Parallel sectioning | Code written ahead of time | The parts are the same for every input |
| Orchestrator and workers | An LLM at run time for each input | The parts change from one input to the next |
| Map and reduce | The list of items in the input | The same work repeats over many items |

This orchestrator is a planner like the one in **Plan-and-Execute Architecture**. Here it plans only which workers to call. The workers themselves are fixed and tested. The planner chooses from a menu and cannot invent new kinds of work.

---

## 4. Keeping the Orchestrator in Bounds

An orchestrator with no limits can plan too much or too little. Code around it keeps the plan sane.

![The orchestrator control loop. The LLM writes a plan. Code checks it for allowed workers and required papers. The workers run. A check asks whether values match. When they match the pack is assembled. When they do not that worker runs again with a note and the check repeats](../images/aad-orchestrator-worker-pattern/control-loop.png)

*The plan is checked before any worker runs. Results are checked before anything is assembled.*

A plan check usually looks at four things.

- **Allowed workers:** Every subtask must match a worker that exists. Unknown kinds of work are dropped and logged.
- **Required subtasks:** Rules in code add anything that must always be there. The residue report for the European Union is one.
- **Size limits:** A cap on the number of subtasks stops a plan of fifty workers for a job that needs five.
- **Budget:** An estimate of calls and cost before the run starts with a stop when it is too high.

> **Golden Rule**
> 
> Never let the orchestrator decide alone what is required. Rules that must always hold belong in the plan check and not in the planner's prompt.

---

## 5. Writing Narrow Briefs

Workers do better with less. A short brief keeps a worker focused and stops data from one task leaking into another.

| Part of the Brief | Example for the Residue Report Worker |
|---|---|
| Task | Write the residue test request for one lot |
| Only the needed facts | Lot number and net weight |
| Output format | JSON with document name and lot and net weight |
| Rules for this paper | Use the net weight. Never the gross weight |

Each worker starts fresh with its own brief. It does not see other workers' briefs or results. That is exactly what stopped the lot number mix up in the story. A worker cannot copy a value it was never shown.

---

## 6. Cross Checking the Results

Workers that run alone can disagree. The cross check is where those disagreements are caught.

- **Against the job:** Every value that came from the order must match the order.
- **Against each other:** The same fact on two papers must be the same. Net weight on the invoice must equal net weight on the packing list.
- **One retry with a note:** A worker that fails is run again with the mismatch explained in its brief.
- **Then a person:** A second failure stops the pack and sends it to a person with both values shown.

---

## 7. Build the Export Pack in Python

This example builds paper packs for a Rotterdam shipment and a Tokyo shipment. The orchestrator and workers are scripted stand ins so the code runs without an API key. Like real models the planner forgets a paper and adds one nobody can write. One worker uses the wrong weight.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
from concurrent.futures import ThreadPoolExecutor

ORDERS = {
    "KKD-2207": {"port": "Rotterdam", "region": "EU", "cartons": 1600, "net_kg": 16000, "gross_kg": 17600, "lot": "L-88", "rate_usd": 8.4},
    "KKD-2208": {"port": "Tokyo", "region": "JP", "cartons": 900, "net_kg": 9000, "gross_kg": 9900, "lot": "L-91", "rate_usd": 9.1},
}
REQUIRED = {"EU": ["invoice", "packing_list", "health_cert", "residue_report"], "JP": ["invoice", "packing_list", "health_cert"]}
BRIEF_FIELDS = {
    "invoice": ["port", "cartons", "net_kg", "rate_usd", "lot"],
    "packing_list": ["cartons", "net_kg", "gross_kg", "lot"],
    "health_cert": ["region", "net_kg", "lot"],
    "residue_report": ["lot", "net_kg"],
    "origin_cert": ["port", "net_kg", "gross_kg", "lot"],
}
ATTEMPTS = {}


def llm_plan(order):
    if order["region"] == "EU":
        return ["invoice", "packing_list", "health_cert", "origin_cert"]
    return ["invoice", "packing_list", "health_cert", "origin_cert", "label_translation"]


def check_plan(order, plan):
    notes = []
    for doc in list(plan):
        if doc not in BRIEF_FIELDS:
            plan.remove(doc)
            notes.append(f"dropped {doc} because no worker handles it")
    for doc in REQUIRED[order["region"]]:
        if doc not in plan:
            plan.append(doc)
            notes.append(f"added {doc} because {order['region']} requires it")
    return plan, notes


def worker(doc, brief, feedback=None):
    ATTEMPTS[doc] = ATTEMPTS.get(doc, 0) + 1
    weight = brief["net_kg"]
    if doc == "origin_cert" and not feedback:
        weight = brief["gross_kg"]
    return {"doc": doc, "net_kg": weight, "lot": brief["lot"]}


def brief_for(order, doc):
    return {k: order[k] for k in BRIEF_FIELDS[doc]}


def cross_check(order, results):
    return [d for d, r in results.items() if r["net_kg"] != order["net_kg"] or r["lot"] != order["lot"]]


def orchestrate(oid, order):
    ATTEMPTS.clear()
    print(f"== {oid} to {order['port']} ({order['region']})")
    plan = llm_plan(order)
    print(f"  orchestrator plan  {', '.join(plan)}")
    plan, notes = check_plan(order, plan)
    for n in notes:
        print(f"  plan check         {n}")
    with ThreadPoolExecutor(max_workers=4) as pool:
        outputs = pool.map(lambda d: worker(d, brief_for(order, d)), plan)
        results = dict(zip(plan, outputs))
    for d, r in results.items():
        print(f"    worker {d:<15} brief {len(BRIEF_FIELDS[d])} fields  net {r['net_kg']} kg  lot {r['lot']}")
    for d in cross_check(order, results):
        print(f"  cross check        {d} says {results[d]['net_kg']} kg but the order says {order['net_kg']} kg")
        results[d] = worker(d, brief_for(order, d), feedback="use the net weight")
        print(f"    worker {d:<15} second try  net {results[d]['net_kg']} kg")
    left = cross_check(order, results)
    status = "PACK READY" if not left else f"HELD for a person: {', '.join(left)}"
    print(f"  {status}  {len(results)} documents  worker calls {sum(ATTEMPTS.values())}")
    print()


for oid, order in ORDERS.items():
    orchestrate(oid, order)
```

### 7.2 What You Will See

Save the file as `export_pack.py` and run `python export_pack.py`.

```text
== KKD-2207 to Rotterdam (EU)
  orchestrator plan  invoice, packing_list, health_cert, origin_cert
  plan check         added residue_report because EU requires it
    worker invoice         brief 5 fields  net 16000 kg  lot L-88
    worker packing_list    brief 4 fields  net 16000 kg  lot L-88
    worker health_cert     brief 3 fields  net 16000 kg  lot L-88
    worker origin_cert     brief 4 fields  net 17600 kg  lot L-88
    worker residue_report  brief 2 fields  net 16000 kg  lot L-88
  cross check        origin_cert says 17600 kg but the order says 16000 kg
    worker origin_cert     second try  net 16000 kg
  PACK READY  5 documents  worker calls 6

== KKD-2208 to Tokyo (JP)
  orchestrator plan  invoice, packing_list, health_cert, origin_cert, label_translation
  plan check         dropped label_translation because no worker handles it
    worker invoice         brief 5 fields  net 9000 kg  lot L-91
    worker packing_list    brief 4 fields  net 9000 kg  lot L-91
    worker health_cert     brief 3 fields  net 9000 kg  lot L-91
    worker origin_cert     brief 4 fields  net 9900 kg  lot L-91
  cross check        origin_cert says 9900 kg but the order says 9000 kg
    worker origin_cert     second try  net 9000 kg
  PACK READY  4 documents  worker calls 5
```

### 7.3 How the Code Works

1. **llm_plan.** The stand in orchestrator. It forgets the residue report for Rotterdam and adds a label translation for Tokyo.
2. **check_plan.** Drops papers with no worker and adds papers the region requires.
3. **brief_for.** Builds each worker's brief from `BRIEF_FIELDS`. The worker for the residue report gets only two fields.
4. **ThreadPoolExecutor.** Runs the workers side by side and keeps results in plan order.
5. **cross_check.** Finds any paper whose weight or lot does not match the order.
6. **orchestrate.** Runs the failing worker again with a note and holds the pack for a person if a mismatch remains.

### 7.4 Try These Changes Yourself

1. Add a United States region with its own required papers and a new order.
2. Make the origin certificate worker ignore the note and see the pack held for a person.
3. Add a size limit that refuses any plan with more than five papers.

---

## 8. Common Mistakes

This pattern is powerful and easy to overuse.

### 8.1 Mistakes Teams Make

- Using an orchestrator when the subtasks are the same for every input.
- Trusting the plan without checking it against required items.
- Giving workers the whole job so they mix data between subtasks.
- Letting the orchestrator invent kinds of work that no worker handles.
- Skipping the cross check because each worker passed its own test.
- Retrying a failed worker forever instead of once and then asking a person.

> **Golden Rule**
> 
> Give the orchestrator a menu of workers and give each worker only its own brief. A planner that can only choose and workers that can only see their part are much harder to confuse.

---

## 9. Interview Questions

These questions check whether you understand when and how to use the pattern.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the orchestrator do? | It plans which subtasks and workers each input needs. |
| How is it different from parallel sectioning? | The subtasks are chosen at run time for each input instead of fixed in code. |
| What is a plan check? | Code that drops unknown subtasks and adds required ones before workers run. |
| Why give workers narrow briefs? | So they stay focused and cannot copy data from another subtask. |
| What does the cross check compare? | Worker results against the job and against each other. |
| What happens when a worker keeps failing? | One retry with a note and then a person decides. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- An orchestrator plans subtasks at run time and workers handle one each.
- Use it when the parts of a job change from one input to the next.
- Check the plan in code against allowed workers and required items.
- Give each worker only the facts its subtask needs.
- Cross check worker results before assembling the final output.

### 10.2 What Comes Next

Some jobs repeat the same work over hundreds of items. The next lesson **Map-Reduce Pattern** shows how to process each item and then combine the results.

