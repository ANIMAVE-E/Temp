# What Are Agentic Workflows?

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-what-are-agentic-workflows

Many real AI systems are not free running agents. They are processes with fixed steps where an LLM does the work inside some of those steps. A guest email comes in and the LLM reads it. Code then checks the rooms and works out the price. The LLM writes the reply and a person approves large bookings. This shape is called an **agentic workflow**. Your code decides the path ahead of time. An LLM brings language skill and judgement at the points where they are needed.

![An agentic workflow for guest emails. The email enters workflow code that fixes the order of four steps. First an LLM step reads the email. Code and tools then check rooms and the price. Another LLM step writes the reply. Last comes a human check for big groups](../images/aad-what-are-agentic-workflows/overview.png)

*The order of steps is fixed in code. The LLM is used only where reading or writing language is needed.*

The lesson **AI Agents vs Agentic Workflows** first drew the line between the two ideas. This lesson goes further. You will see what an agentic workflow is made of and why teams pick it so often. You will also meet the patterns that the rest of **Agentic Workflows and Orchestration** covers one by one. At the end you will build a small workflow in plain Python.

---

## 1. Understanding Agentic Workflows

These words appear in every lesson of this module.

- **Workflow:** A set of steps that runs in an order written in code. The same input always takes the same path.
- **Agentic workflow:** A workflow where one or more steps call an LLM or a small agent to do work that needs judgement.
- **Step:** One unit of work in the workflow. It reads the shared state and writes its result back.
- **LLM step:** A step that sends a prompt to a model. Reading an email or writing a reply are LLM steps.
- **Code step:** A step written in normal code. Prices and dates and limits belong here.
- **Gate:** A check between steps that stops the workflow when something is missing or wrong.
- **Human step:** A step that waits for a person to approve or correct the work.
- **Orchestration:** The code that runs the steps in order and passes state between them.

> 💡 **Think of It Like This**
> 
> Think of the outpatient department of a large hospital in Ajmer. Every patient follows the same route. Registration first and then the nurse who checks weight and blood pressure. Then the doctor and then the pharmacy.
> 
> Only one room on that route needs deep judgement. That is the doctor's room. Registration follows a form and the pharmacy follows the prescription. Nobody lets the doctor decide to skip registration or hand out medicine from the store room.
> 
> **The fixed hospital route is the workflow. The doctor's judgement is the LLM step. Registration and the pharmacy are code steps that follow clear rules.**

---

## 2. A Real Story: Quotes for Urs Pilgrim Groups

Every year lakhs of pilgrims come to Ajmer for the Urs at the Dargah of Khwaja Moinuddin Chishti. Guest houses near the Dargah Bazaar fill up weeks before. Most groups book by email and expect a quote the same day.

### 2.1 The Setup

Farhan Qureshi runs three guest houses near the Dargah. In Urs week his small office gets more than 300 booking emails a day. A freelance developer built him an AI agent with four tools. One read the email and one checked rooms in the booking sheet. Another worked out the price and the last one sent the reply. The model was free to call the tools in any order it liked.

### 2.2 What Went Wrong

The agent did well on most emails. On some it decided the email already had enough detail and replied without checking rooms. It promised a Hyderabad group 15 rooms when only 11 were left. It quoted last year's rate to two groups. A group of 52 people got a final quote that Farhan never saw. He had to call three groups and cancel rooms in the middle of the rush.

![Comparison of two builds. The free running agent skipped the room check in 7 of 120 test emails and promised 15 rooms when 11 were left and sent a quote for 52 people with no manager check while using 4 to 9 model calls per email. The agentic workflow passed every email through the same six steps with rooms and prices from code and held groups above 30 for the manager while using 2 model calls per email](../images/aad-what-are-agentic-workflows/agent-vs-workflow.png)

*The model was the same in both builds. The workflow decided where judgement was needed and where code was safer.*

### 2.3 Rebuilding It as a Workflow

A second developer looked at the job and saw that the steps never changed. Every email needed the same checks in the same order. Only two steps needed language skill.

> 💡 **Step by Step**
> 
> - The LLM reads the email and pulls out the number of people and rooms and nights and the home city.
> - A gate checks that every number is present. When something is missing the workflow stops and asks the guest.
> - Code reads the booking sheet and caps the offer at the rooms that are really free.
> - Code works out the price from the current rate card with the group discount.
> - The LLM writes a polite reply from those checked facts only.
> - Groups above 30 people wait for Farhan to approve before the reply goes out.

In the next Urs week the office sent every quote through this path. Not one group was promised rooms that did not exist.

---

## 3. Where Agentic Workflows Sit

AI systems sit on a line from a single model call to a fully autonomous agent. Agentic workflows sit in the middle. Anthropic's public guide Building Effective Agents draws the same line. In that guide a workflow is a system where code fixes the path. An agent is a system where the model directs its own steps and tool use.

![A line with three points. A single LLM call takes one prompt in and gives one answer out. An agentic workflow has code that picks the steps while the LLM works inside them. An autonomous agent lets the LLM pick the steps and the tools](../images/aad-what-are-agentic-workflows/spectrum.png)

*Moving right adds steps and then freedom. Each move adds power and also adds risk and cost.*

| Question | Single LLM Call | Agentic Workflow | Autonomous Agent |
|---|---|---|---|
| Who decides the next step? | There is only one step | Your code | The model |
| Same input gives same path? | Yes | Yes | Not always |
| Model calls per job | One | A fixed small number | Unknown until the run ends |
| How easy to test? | Easy | Easy because each step is tested alone | Hard because paths vary |
| Best for | One clear question | Known processes with a few judgement points | Open problems where the steps are unknown |

The next lesson **Workflows vs Autonomous Agents** shows how to choose between the middle and the right end for a real job.

---

## 4. Why Teams Choose Workflows

Most business processes already have known steps. A loan check or an insurance claim or a booking quote follows a written procedure. For these jobs a workflow brings clear gains.

- **Predictable paths:** Every input passes the same checks. A step cannot be skipped because the model felt confident.
- **Lower cost:** The number of model calls is fixed. In the story it fell from up to nine per email to two.
- **Easier testing:** Each step can be tested alone with its own inputs and expected outputs.
- **Clear blame:** When a reply is wrong the trace shows which step produced the bad value.
- **Safe facts:** Numbers like prices and room counts come from code and data. The model only puts them into words.
- **Easy approval points:** A human step sits at a known place instead of depending on the model asking for help.

> **Golden Rule**
> 
> Give a step to the LLM only when it needs language or judgement. Prices and limits and counts belong in code where they cannot drift.

---

## 5. The Patterns in This Module

Agentic workflows are built from a small set of patterns. Each one gets its own lesson in this module.

| Pattern | What It Does | Lesson |
|---|---|---|
| Sequential | Runs steps one after another and passes each result on | Sequential Workflow Pattern |
| Parallel | Runs independent steps at the same time and joins the results | Parallel Workflow Pattern |
| Conditional | Takes a different branch based on a value | Conditional Workflow Pattern |
| Routing | Sends each input to the right handler after classifying it | Routing and Classification |
| Orchestrator and workers | A planner splits the job and workers finish the parts | Orchestrator-Worker Pattern |
| Map and reduce | Processes many items the same way and then combines them | Map-Reduce Pattern |
| Reflection | Reviews a draft and improves it in a loop with a limit | Reflection Workflow |
| State machine | Allows only named states and legal moves between them | State Machine-Based Workflows |
| Graph | Describes the whole flow as nodes and edges | Graph-Based Orchestration |
| Event driven | Starts steps when events arrive instead of on a call | Event-Driven Agent Workflows |

The module also covers how workflows save their state and recover from failures and run on a schedule. It ends with **Designing Complex Agent Pipelines** where these parts come together.

---

## 6. Build a Small Agentic Workflow in Python

This example builds the guest house quote workflow from the story. The model is a scripted stand in so the code runs without an API key. A real model call can replace the `llm` function and the rest of the code stays the same.

### 6.1 The Full Code

The code needs only Python 3.9 or newer and no extra packages.

```python
import json
import re

ROOMS_LEFT = 11
RATE = 1800
GROUP_DISCOUNT_FROM = 10
APPROVAL_ABOVE = 30
CALLS = []

EMAILS = {
    "Bhopal group": "Salaam. We are 24 people from Bhopal coming for Urs. We need 8 rooms for 3 nights.",
    "Hyderabad group": "We are 45 people from Hyderabad. Please hold 15 rooms for 2 nights in Urs week.",
    "Family": "Please book rooms for our family for Urs.",
}


def number_before(word, text):
    m = re.search(rf"(\d+) {word}", text)
    return int(m.group(1)) if m else None


def llm(task, prompt):
    CALLS.append(task)
    if task == "extract":
        city = re.search(r"from (\w+)", prompt)
        return json.dumps({
            "people": number_before("people", prompt),
            "rooms": number_before("rooms", prompt),
            "nights": number_before("nights", prompt),
            "city": city.group(1) if city else None,
        })
    if task == "draft":
        q = json.loads(prompt)
        return (f"Dear guests from {q['city']}. We can give you {q['rooms']} rooms for {q['nights']} nights "
                f"at Rs {q['total']:,} in total{q['note']}. Reply to confirm.")
    raise ValueError(task)


def extract(state):
    state["request"] = json.loads(llm("extract", state["email"]))
    return state["request"]


def check_fields(state):
    missing = [k for k in ("people", "rooms", "nights") if state["request"][k] is None]
    if missing:
        state["reply"] = f"Thank you for writing. Please tell us the number of {' and '.join(missing)} so we can quote."
        state["stop"] = True
        return f"missing {', '.join(missing)} so stop and ask"
    return "all fields present"


def check_rooms(state):
    asked = state["request"]["rooms"]
    state["rooms"] = min(asked, ROOMS_LEFT)
    if asked > ROOMS_LEFT:
        return f"asked {asked} but only {ROOMS_LEFT} left so offer {ROOMS_LEFT}"
    return f"{asked} rooms free"


def price(state):
    rooms, nights = state["rooms"], state["request"]["nights"]
    gross = rooms * nights * RATE
    total, note = gross, ""
    if rooms >= GROUP_DISCOUNT_FROM:
        total = round(gross * 0.9)
        note = " after a 10 percent group discount"
    state["total"], state["note"] = total, note
    line = f"{rooms} x {nights} x Rs {RATE} = Rs {gross:,}"
    return line if total == gross else f"{line} less 10 percent = Rs {total:,}"


def draft(state):
    facts = {k: state[k] for k in ("rooms", "total", "note")}
    facts.update(city=state["request"]["city"], nights=state["request"]["nights"])
    state["reply"] = llm("draft", json.dumps(facts))
    return "reply written from checked facts"


def approval(state):
    people = state["request"]["people"]
    if people > APPROVAL_ABOVE:
        state["held"] = True
        return f"{people} people is above {APPROVAL_ABOVE} so held for the manager"
    return "no approval needed"


WORKFLOW = [
    ("extract", "LLM", extract),
    ("check_fields", "GATE", check_fields),
    ("check_rooms", "TOOL", check_rooms),
    ("price", "CODE", price),
    ("draft", "LLM", draft),
    ("approval", "HUMAN", approval),
]


def run(email):
    state = {"email": email}
    trace = []
    for name, kind, step in WORKFLOW:
        trace.append((name, kind, step(state)))
        if state.get("stop"):
            break
    return state, trace


for label, email in EMAILS.items():
    CALLS.clear()
    state, trace = run(email)
    print(f"== {label}")
    for name, kind, result in trace:
        print(f"  {kind:<5} {name:<12} {result}")
    status = "HELD FOR MANAGER" if state.get("held") else "SENT"
    print(f"  {status}: {state['reply']}")
    print(f"  model calls {len(CALLS)} in {len(trace)} steps")
    print()
```

### 6.2 What You Will See

Save the file as `quote_workflow.py` and run `python quote_workflow.py`.

```text
== Bhopal group
  LLM   extract      {'people': 24, 'rooms': 8, 'nights': 3, 'city': 'Bhopal'}
  GATE  check_fields all fields present
  TOOL  check_rooms  8 rooms free
  CODE  price        8 x 3 x Rs 1800 = Rs 43,200
  LLM   draft        reply written from checked facts
  HUMAN approval     no approval needed
  SENT: Dear guests from Bhopal. We can give you 8 rooms for 3 nights at Rs 43,200 in total. Reply to confirm.
  model calls 2 in 6 steps

== Hyderabad group
  LLM   extract      {'people': 45, 'rooms': 15, 'nights': 2, 'city': 'Hyderabad'}
  GATE  check_fields all fields present
  TOOL  check_rooms  asked 15 but only 11 left so offer 11
  CODE  price        11 x 2 x Rs 1800 = Rs 39,600 less 10 percent = Rs 35,640
  LLM   draft        reply written from checked facts
  HUMAN approval     45 people is above 30 so held for the manager
  HELD FOR MANAGER: Dear guests from Hyderabad. We can give you 11 rooms for 2 nights at Rs 35,640 in total after a 10 percent group discount. Reply to confirm.
  model calls 2 in 6 steps

== Family
  LLM   extract      {'people': None, 'rooms': None, 'nights': None, 'city': None}
  GATE  check_fields missing people, rooms, nights so stop and ask
  SENT: Thank you for writing. Please tell us the number of people and rooms and nights so we can quote.
  model calls 1 in 2 steps
```

### 6.3 How the Code Works

1. **llm.** The stand in model. It handles two tasks called extract and draft and records every call in `CALLS`.
2. **extract and draft.** The only two LLM steps. One turns the email into numbers and the other turns checked numbers into a reply.
3. **check_fields.** A gate. It stops the run and writes a polite question when any number is missing.
4. **check_rooms and price.** Code steps. The room offer is capped at what is free and the discount follows the rate card.
5. **approval.** The human step. Groups above 30 people are marked as held for the manager.
6. **WORKFLOW and run.** The orchestration. A plain list fixes the order and the loop runs each step on the shared state.

Look at the model calls line in the output. The Bhopal and Hyderabad emails used two calls each. The family email stopped at the gate after one call and asked for the missing details.

### 6.4 Try These Changes Yourself

1. Set `ROOMS_LEFT` to 5 and see how both group quotes change.
2. Add a step after `price` that refuses any quote above Rs 50,000 without approval.
3. Move `draft` before `check_rooms` and notice how the reply would no longer use checked facts.

---

## 7. Common Mistakes

Workflows look simple. These are the mistakes that still show up in real projects.

### 7.1 Mistakes Teams Make

- Building a free running agent for a process whose steps never change.
- Letting the LLM produce prices or counts that code could compute exactly.
- Passing raw model output to the next step without a gate that checks it.
- Putting the human approval inside a prompt instead of as a real step.
- Making one giant prompt do every step so nothing can be tested alone.
- Not logging each step so a wrong reply cannot be traced to its cause.

> **Golden Rule**
> 
> Write the steps of the process on paper before writing any prompt. When the steps are known build a workflow and keep the LLM inside the steps that need it.

---

## 8. Interview Questions

These questions check whether you understand what an agentic workflow is and when it fits.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agentic workflow? | A process with steps fixed in code where some steps call an LLM or small agent. |
| Who decides the next step in a workflow? | The code written ahead of time. In an autonomous agent the model decides. |
| Why do workflows cost less? | The number of model calls per job is fixed and small. |
| What is a gate? | A check between steps that stops the run when a value is missing or wrong. |
| Which values should never come from the LLM? | Prices and counts and limits that code can compute exactly. |
| When is an autonomous agent better? | When the steps cannot be known ahead of time. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- An agentic workflow fixes the steps in code and uses the LLM inside some of them.
- LLM steps handle language and judgement. Code steps handle facts and numbers.
- Gates and human steps sit at known places in the path.
- Workflows are cheaper and easier to test than free running agents.
- This module covers ten patterns plus state and recovery and scheduling.

### 9.2 What Comes Next

Some jobs still need an agent that picks its own steps. The next lesson **Workflows vs Autonomous Agents** shows how to decide which one a job needs.

