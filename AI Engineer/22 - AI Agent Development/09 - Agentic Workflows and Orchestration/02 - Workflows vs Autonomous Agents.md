# Workflows vs Autonomous Agents

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-workflows-vs-autonomous-agents

A workflow fixes the steps in code. An autonomous agent lets the model choose its own steps and tools as it goes. Both use the same LLM and the same tools. The difference is who holds the map. Picking the wrong one costs real money. A free agent on a fixed process wastes calls and skips checks. A rigid workflow on an open problem gives confident answers to the wrong question.

![A decision with three answers. Known steps lead to a workflow where code fixes every step. Partly known steps lead to a workflow with an agent step for the open part. Unknown steps lead to an autonomous agent with limits and approvals](../images/aad-workflows-vs-autonomous-agents/overview.png)

*One question decides most cases. How much of the path can you write down before the job starts?*

This lesson gives you a clear way to choose. You will see the questions that decide it and the two hybrid shapes that most real systems end up using. A small Python program at the end runs one job each way and counts the paths taken.

---

## 1. Understanding the Two Shapes

Both shapes share the same parts. What changes is where control sits.

- **Workflow:** Code decides which step runs next. The LLM fills in work inside a step and hands control back.
- **Autonomous agent:** The LLM decides which tool to call next and when the job is done. Code only enforces limits.
- **Path:** The list of steps a single run actually took. A workflow has one path or a few. An agent can have many.
- **Open part:** A piece of a job where the right next step depends on what was just found.
- **Agent step:** A workflow step that runs a small agent loop with its own tools and step limit.
- **Blast radius:** How much harm one wrong action can cause. Paying money has a large one and reading a report has a small one.

> 💡 **Think of It Like This**
> 
> Think of a cotton mill in Davanagere. The weighing of cotton bales at the gate follows the same steps for every truck. Weigh it and check the moisture and record the lot and send it to the godown. Nobody needs judgement there.
> 
> Now think of the maintenance fitter called when a ring frame starts breaking yarn. He listens and looks and checks the spindles. Then he checks the belt or the humidity based on what he found. His next step depends on the last thing he saw.
> 
> **The weighbridge routine is a workflow. The fitter is an agent. A good mill uses both and never asks the fitter to weigh every truck.**

---

## 2. A Real Story: One Mistake Each Way

Davanagere was once called the Manchester of Karnataka because of its many cotton mills. Some spinning mills still run on the edges of the city and sell yarn to weavers across the south.

### 2.1 The Setup

IT head Kavya Hiremath at a Davanagere spinning mill planned two AI projects in one year. The first handled supplier invoices for cotton and spares. The second handled quality complaints from weaving units that bought the mill's yarn.

### 2.2 What Went Wrong

The team built the invoice job as a free agent with tools for reading invoices and matching purchase orders and checking GST. It worked but used six to eleven model calls per invoice. On some runs it decided the GST looked normal and moved on. An invoice billed at 12 percent GST on cotton yarn was paid in full.

The complaint job went the other way. It was built as a fixed path of lab test then batch report then reply. A buyer in Tiruppur complained that a lot arrived four days late. The workflow ran the lab test and found the yarn normal. It told the buyer there was no fault. The real cause was a truck held at a check post and nobody looked.

![Two jobs at one Davanagere mill. Supplier invoices need the same four checks every time. They were first built as a free agent that skipped the GST check and paid a 12 percent invoice and were rebuilt as a workflow with one model call. Quality complaints need different checks each time. They were first built as a fixed path that told a buyer the yarn was fine when the truck was late and were rebuilt with an agent step while code sets the credit](../images/aad-workflows-vs-autonomous-agents/two-jobs.png)

*Same team and same model. Each job needed the shape that matched how fixed its steps were.*

### 2.3 Swapping the Shapes

Kavya's team looked at each job with one question. Could they write down every step before the job started?

> 💡 **Step by Step**
> 
> - For invoices the answer was yes. Read and match the order and check GST and decide. They rebuilt it as a workflow with one model call to read the invoice.
> - For complaints the answer was partly. Intake and the credit rule and the approval were fixed. The investigation was open.
> - They kept the fixed parts as workflow steps and put a small agent inside the investigation step.
> - The agent could call four tools and had a limit of five steps.
> - Code set the credit note from the agent's findings. The plant head approved any credit above Rs 20,000.

---

## 3. The Questions That Decide It

No single rule picks the shape. These questions together point to the right one.

| Question | Points Toward a Workflow | Points Toward an Agent |
|---|---|---|
| Can you list the steps ahead of time? | Yes and they rarely change | No because they depend on findings |
| How varied are the inputs? | Most inputs look alike | Each input is different |
| What does a wrong action cost? | High so every check must run | Low or the actions are read only |
| Do you need an audit trail? | Yes with the same checks each time | A trace of tool calls is enough |
| How many jobs per day? | Thousands so cost per job matters | A few where quality matters more |
| How fast must it answer? | Within a fixed time | Time can vary |

Most business processes score toward the workflow side on most rows. That is why workflows are the default and agents are used for the open parts.

> **Golden Rule**
> 
> Start with a workflow. Move a part to an agent only when you can name the decision the code cannot make ahead of time.

---

## 4. The Two Hybrid Shapes

Real systems rarely use only one shape. They mix them in one of two ways.

![Two hybrid shapes. In the first an agent sits inside a workflow. Intake code leads to an investigate agent step then a credit rule in code then plant head approval. In the second a support agent calls whole workflows as tools such as a refund workflow and a replacement workflow](../images/aad-workflows-vs-autonomous-agents/hybrids.png)

*Either the workflow holds the agent or the agent holds the workflows. Both keep risky actions on fixed paths.*

The two shapes give control to different sides.

- **Agent inside a workflow:** Here the workflow owns the start and the end. The agent only explores the open part and returns findings. Kavya's mill used this for complaints.
- **Workflows as agent tools:** The agent talks to the user and decides what they need. Each action it can take is a full workflow with its own checks. A refund cannot skip its approval because the agent only calls the whole refund workflow.

In both shapes money and data changes stay on fixed paths. The agent decides what to look at or which workflow to start. It never decides to skip a check.

---

## 5. Costs on Each Side

Each shape has a price. Knowing it helps you explain the choice to your team.

| Area | Workflow | Autonomous Agent |
|---|---|---|
| Model calls | Fixed and known | Varies run to run |
| New kinds of input | Needs a code change | Often handled without changes |
| Testing | Test each step alone | Test many full runs and look at the spread |
| Failure style | Stops at a gate with a clear reason | Can wander or loop until a limit |
| Who maintains it | Engineers change the steps | Prompt and tool changes shift behaviour |

A workflow is cheaper to run and harder to stretch. An agent is easier to stretch and harder to trust. The hybrid shapes try to take the best of both.

---

## 6. Compare Both Shapes in Python

This example runs the invoice job as a workflow and the complaint job with an agent inside a workflow step. The model is a scripted stand in so it runs without an API key. Watch the number of distinct paths for each job.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

CALLS = {"n": 0}

PURCHASE_ORDERS = {"PO-311": 84000, "PO-312": 126000, "PO-313": 47500}
INVOICES = [
    "Invoice SV-1001 against PO-311 for Rs 84000 plus GST 5 percent",
    "Invoice SV-1002 against PO-312 for Rs 131000 plus GST 5 percent",
    "Invoice SV-1003 against PO-313 for Rs 47500 plus GST 12 percent",
]

COMPLAINTS = {
    "C-71": "Yarn from lot 4417 keeps breaking on our looms",
    "C-72": "Our order of lot 4420 reached four days late",
    "C-73": "Lot 4425 feels coarser than the 40s count we ordered",
}
LOT_VALUE = {"4417": 380000, "4420": 210000, "4425": 520000}
TOOLS = {
    "lab_test": {"4417": "strength 12 percent below standard", "4420": "normal", "4425": "measured count 36s not 40s"},
    "batch_report": {"4417": "spun on ring frame 6 with worn spindles", "4425": "count setting changed on the night shift"},
    "shipment_log": {"4420": "truck held two days at a check post"},
    "past_complaints": {"4425": "two other buyers reported the same lot"},
}


def llm(kind, data):
    CALLS["n"] += 1
    if kind == "read_invoice":
        return {
            "po": re.search(r"PO-\d+", data).group(),
            "amount": int(re.search(r"Rs (\d+)", data).group(1)),
            "gst": int(re.search(r"GST (\d+)", data).group(1)),
        }
    if kind == "next_step":
        text, facts = data
        if "breaking" in text:
            plan = ["lab_test", "batch_report"]
        elif "late" in text:
            plan = ["shipment_log"]
        else:
            plan = ["lab_test", "batch_report", "past_complaints"]
        todo = [t for t in plan if t not in facts]
        return todo[0] if todo else "done"
    raise ValueError(kind)


def invoice_workflow(text):
    path = []
    inv = llm("read_invoice", text)
    path.append("read")
    expected = PURCHASE_ORDERS[inv["po"]]
    path.append("match_po")
    problems = []
    if inv["amount"] != expected:
        problems.append(f"amount Rs {inv['amount']} but PO says Rs {expected}")
    path.append("check_gst")
    if inv["gst"] != 5:
        problems.append(f"GST {inv['gst']} percent but cotton yarn is 5 percent")
    path.append("decide")
    return path, ("HOLD " + " and ".join(problems)) if problems else "PAY"


def complaint_agent(text, max_steps=5):
    lot = re.search(r"\d{4}", text).group()
    facts, path = {}, []
    for _ in range(max_steps):
        tool = llm("next_step", (text, facts))
        if tool == "done":
            break
        facts[tool] = TOOLS[tool].get(lot, "no record")
        path.append(tool)
    return lot, path, facts


def complaint_hybrid(text):
    lot, path, facts = complaint_agent(text)
    mill_fault = "batch_report" in facts
    credit = round(LOT_VALUE[lot] * 0.05) if mill_fault else 0
    if credit > 20000:
        action = f"credit note Rs {credit:,} waits for the plant head"
    elif credit:
        action = f"credit note Rs {credit:,} sent"
    else:
        action = "apology and delivery report sent"
    return path, facts, action


print("Supplier invoices as a WORKFLOW")
paths = set()
for text in INVOICES:
    CALLS["n"] = 0
    path, result = invoice_workflow(text)
    paths.add(tuple(path))
    print(f"  {text.split()[1]}  {' > '.join(path)}  {result}  model calls {CALLS['n']}")
print(f"  distinct paths {len(paths)}")
print()

print("Quality complaints with an AGENT inside a workflow step")
paths = set()
for cid, text in COMPLAINTS.items():
    CALLS["n"] = 0
    path, facts, action = complaint_hybrid(text)
    paths.add(tuple(path))
    print(f"  {cid}  {' > '.join(path)}  model calls {CALLS['n']}")
    for tool in path:
        print(f"        {tool:<15} {facts[tool]}")
    print(f"        action          {action}")
print(f"  distinct paths {len(paths)}")
```

### 6.2 What You Will See

Save the file as `two_shapes.py` and run `python two_shapes.py`.

```text
Supplier invoices as a WORKFLOW
  SV-1001  read > match_po > check_gst > decide  PAY  model calls 1
  SV-1002  read > match_po > check_gst > decide  HOLD amount Rs 131000 but PO says Rs 126000  model calls 1
  SV-1003  read > match_po > check_gst > decide  HOLD GST 12 percent but cotton yarn is 5 percent  model calls 1
  distinct paths 1

Quality complaints with an AGENT inside a workflow step
  C-71  lab_test > batch_report  model calls 3
        lab_test        strength 12 percent below standard
        batch_report    spun on ring frame 6 with worn spindles
        action          credit note Rs 19,000 sent
  C-72  shipment_log  model calls 2
        shipment_log    truck held two days at a check post
        action          apology and delivery report sent
  C-73  lab_test > batch_report > past_complaints  model calls 4
        lab_test        measured count 36s not 40s
        batch_report    count setting changed on the night shift
        past_complaints two other buyers reported the same lot
        action          credit note Rs 26,000 waits for the plant head
  distinct paths 3
```

### 6.3 How the Code Works

1. **invoice_workflow.** Four steps in a fixed order. Only reading the invoice uses the model. Matching and the GST rule are plain code.
2. **complaint_agent.** A loop with a limit of five steps. The model picks the next tool from what it has found so far.
3. **complaint_hybrid.** The workflow around the agent. It runs the agent and then applies the credit rule and the approval limit in code.
4. **llm.** The stand in model. Its next step choice depends on the complaint text and the facts already gathered.
5. **distinct paths.** Three invoices took one path. Three complaints took three different paths.

### 6.4 Try These Changes Yourself

1. Add a fourth complaint about a wrong colour and give the agent a `dye_report` tool for it.
2. Set `max_steps` to 1 and see which complaints end before the cause is found.
3. Make the invoice job choose its checks through the model and count how the calls grow.

---

## 7. Common Mistakes

Teams usually go wrong by choosing a shape from habit instead of from the job.

### 7.1 Mistakes Teams Make

- Calling every AI feature an agent and building it as one.
- Forcing an open investigation into a fixed path because workflows feel safer.
- Letting an agent call tools that move money directly instead of calling a checked workflow.
- Giving an agent step no step limit because it sits inside a workflow.
- Choosing the shape once and never checking it against real traffic.
- Measuring an agent only on its best runs and not on the spread of paths.

> **Golden Rule**
> 
> Keep every action that moves money or changes records on a fixed path. Let the agent choose what to look at but never which checks to skip.

---

## 8. Interview Questions

These questions test whether you can choose between the two shapes.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the main difference? | In a workflow code picks the next step. In an agent the model picks it. |
| Which should you start with? | A workflow. Move parts to an agent only when the steps cannot be known. |
| What is an agent step? | A workflow step that runs a small agent loop with its own tools and limit. |
| How do workflows as tools keep things safe? | The agent can start a refund only through a workflow that always runs its checks. |
| When does an agent beat a workflow? | When inputs vary a lot and each step relies on what was found. |
| What is blast radius? | How much harm one wrong action can cause. It decides how fixed the path must be. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Ask whether the steps can be written down before the job starts.
- Fixed steps belong in a workflow. Open investigation belongs in an agent.
- Most systems mix the two as an agent step or as workflows called by an agent.
- Actions with a large blast radius stay on fixed paths.
- Workflows are cheaper and steadier. Agents stretch further but vary more.

### 9.2 What Comes Next

The simplest workflow runs steps one after another. The next lesson **Sequential Workflow Pattern** shows how to build it well with gates between the steps.

