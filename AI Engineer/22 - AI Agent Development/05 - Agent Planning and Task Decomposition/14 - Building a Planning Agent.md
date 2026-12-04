# Building a Planning Agent

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-a-planning-agent

Each planning lesson so far added one skill. Writing goals as facts. Breaking work into steps. Ordering steps by what they need. Checking actions before they run. Repairing plans when steps fail. Verifying results. Asking for missing details. A real planning agent needs all of these working together. This final lesson puts them into one agent and runs it on a real request from start to finish.

![The full planning agent. A request goes to the planner which writes steps and their order. The validator checks the plan and gets approval. The executor runs ready steps and each result is read back and verified. If the goal is not met the executor keeps going and when it is met the agent reports with evidence](../images/aad-building-a-planning-agent/overview.png)

*Plan and check and run and verify until the goal is met.*

You will see how the parts connect and which part handles each kind of trouble. The code at the end is a complete small agent that plans a wedding and handles a busy vendor and a timeout and a wrong booking and a missing guest list.

---

## 1. Understanding the Full Planning Agent

A complete planning agent has a few parts. Each one has a clear job and each was covered in an earlier lesson.

- **Planner:** Turns the request into steps with an order and a done check for each one.
- **Validator:** Checks the plan against allowed tools and hard limits such as the budget and sends large steps for approval.
- **Executor:** Runs every step whose needs are met. Independent steps run in the same wave.
- **Repair:** Retries temporary failures and switches to backups and asks a person when nothing else works.
- **Verifier:** Reads each result back from the real system before marking it done.
- **Gap handler:** Notices missing details and asks only for what blocks the next step.
- **Reporter:** Says what is verified and what is waiting and why.

> 💡 **Think of It Like This**
> 
> Think of the committee that runs Bali Jatra on the banks of the Mahanadi in Cuttack. Before the fair they draw a stall map and check every permit and the budget. Stalls go up in order with power and water first.
> 
> When a vendor drops out they give the place to the next one on the waiting list. Inspectors walk the grounds and check each stall with their own eyes before the gates open. Anything that needs the municipality's permission waits for a yes.
> 
> **The stall map is the plan. Permit and budget checks are the validator. Setting up in order is the executor. The waiting list is the backup. The inspectors are the verifier.**

---

## 2. A Real Story: The Wedding in the Silver City

Cuttack is known as the Silver City. Its wedding season is busy and good vendors are booked months ahead.

### 2.1 The Setup

Subhashree runs a wedding planning firm in Cuttack. A family asks her to plan a wedding on 12 February for 300 guests with a budget of 12 lakh rupees. Her agent handles the bookings with the venue and the priest and the caterer and the decorator and the buses and the invitations.

### 2.2 What Went Wrong Before

Her first agent was a single loop with no plan. It booked a decorator before the venue was confirmed and lost the advance when the venue changed. It trusted every ok from a tool so a caterer booking for the wrong number of guests went unnoticed until the week of the wedding. Nothing checked the running total so the budget was crossed.

### 2.3 The Full Agent

Subhashree's team rebuilt the agent from the parts in this course. It plans first and checks the plan against the budget. It gets the family's approval for large bookings and runs steps in waves. Every booking is read back and checked. Trouble is sorted and repaired at the right level and missing details are asked only when needed.

![The wedding planning agent run. It plans seven steps within budget and gets approval for venue and caterer. It books the venue and priest and verifies them. It books caterer and decor and buses and invitations while fixing a wrong guest count and switching to a backup decorator and retrying the bus call. It asks for the guest list and sends invitations. All seven steps are verified within budget](../images/aad-building-a-planning-agent/wedding-run.png)

*Every kind of trouble from this course appeared once and each was handled by its own part.*

> 💡 **Step by Step**
> 
> - The planner writes seven steps with the venue first. The total is 10.41 lakh which fits the budget.
> - Venue and caterer each cost more than 2 lakh so the family approves them before anything runs.
> - Venue and priest are booked and read back.
> - The caterer saved 250 guests instead of 300. The verifier catches it and the booking is fixed.
> - Kalinga Decor is busy so the agent switches to Mahanadi Events and rechecks the budget. The bus call times out once and works on retry.
> - Invitations need the guest list so the agent asks. When the list arrives the invitations go out and the goal is met.

---

## 3. How the Pieces Fit

Every part of the agent comes from a lesson you have already studied. This table connects them.

| Part | What It Does Here | Where You Learned It |
|---|---|---|
| Goal as facts | Seven bookings verified and spend under 12 lakh | Goal-Oriented Planning |
| Steps | Venue and priest and caterer and decor and buses and two invitation steps | Breaking Complex Tasks into Subtasks |
| Order and waves | Venue first and four steps together after it | Task Dependency Management |
| Planner and executor | Plan written once and run step by step | Plan-and-Execute Architecture |
| Budget and approvals | Total checked and large bookings approved | Planning Under Constraints |
| Validator | Allowed tools and missing steps and cost | Evaluating Planned Actions |
| Repair | Retry the bus and switch the decorator | Replanning After Failures |
| Verification | Read back each booking and fix the caterer | Task Completion Verification |
| Missing details | Guest list asked only when invitations are next | Handling Incomplete Plans |

Not every agent needs every part. A two step task needs no dependency graph. An agent that only reads data needs no approvals. Add parts as the risk and size of the task grow.

> **Golden Rule**
> 
> Build the smallest agent that handles the real risks of the task. Add each planning part only when the task needs it.

---

## 4. One Request From Start to Finish

The wedding plan is small enough to draw. The venue sits at the centre because most other steps depend on it.

![Wedding plan graph. Venue leads to caterer and decor and buses and print invites. Print invites leads to send invites which also needs the guest list. Priest has no dependencies](../images/aad-building-a-planning-agent/wedding-plan.png)

*Four steps wait on the venue. The priest can be booked at any time.*

The agent runs in rounds. In the first round it books everything it can and stops only at the invitations because the guest list is missing. It reports six of seven steps verified and asks one question. When the family replies the second round sends the invitations and the report says the goal is met.

---

## 5. Build the Planning Agent in Python

Here is the complete agent. The planner is scripted so the run is the same every time. Scripted tool outcomes create a busy vendor and a timeout and a wrong guest count. All prices are examples.

### 5.1 The Full Code

```python
BUDGET = 1200000
APPROVAL_ABOVE = 200000
GUESTS = 300
ALLOWED = {"book_venue", "book_priest", "book_caterer", "book_decor", "print_invites", "send_invites", "book_buses"}

BOOKINGS = {}
OUTCOMES = {("book_decor", "Kalinga Decor", 1): "UNAVAILABLE", ("book_buses", "Silver City Travels", 1): "TEMPORARY"}


def planner(request):
    return [
        {"id": "venue", "tool": "book_venue", "after": [], "vendors": [("Barabati Banquet", 300000)]},
        {"id": "priest", "tool": "book_priest", "after": [], "vendors": [("Family priest", 21000)]},
        {"id": "caterer", "tool": "book_caterer", "after": ["venue"], "vendors": [("Odisha Rasoi", 450000)]},
        {"id": "decor", "tool": "book_decor", "after": ["venue"], "vendors": [("Kalinga Decor", 180000), ("Mahanadi Events", 195000)]},
        {"id": "buses", "tool": "book_buses", "after": ["venue"], "vendors": [("Silver City Travels", 60000)]},
        {"id": "invites", "tool": "print_invites", "after": ["venue"], "vendors": [("Cuttack Press", 30000)]},
        {"id": "send", "tool": "send_invites", "after": ["invites"], "vendors": [("WhatsApp", 0)], "needs": ["guest_list"]},
    ]


def total_cost(plan):
    return sum(step["vendors"][0][1] for step in plan)


def validate(plan, approved):
    ids = {s["id"] for s in plan}
    problems = [f"{s['id']}: unknown tool {s['tool']}" for s in plan if s["tool"] not in ALLOWED]
    problems += [f"{s['id']}: waits for missing step {a}" for s in plan for a in s["after"] if a not in ids]
    if total_cost(plan) > BUDGET:
        problems.append(f"plan costs Rs {total_cost(plan)} which is over the Rs {BUDGET} budget")
    pending = [s["id"] for s in plan if s["vendors"][0][1] > APPROVAL_ABOVE and s["id"] not in approved]
    return problems, pending


def waves(plan):
    left = {s["id"]: set(s["after"]) for s in plan}
    order = []
    while left:
        ready = [i for i, needs in left.items() if not needs]
        if not ready:
            raise ValueError("cycle in plan")
        order.append(ready)
        for i in ready:
            del left[i]
        for needs in left.values():
            needs.difference_update(ready)
    return order


def call_tool(step, vendor, attempt):
    kind = OUTCOMES.get((step["tool"], vendor, attempt), "OK")
    if kind == "OK":
        guests = 250 if step["id"] == "caterer" and attempt == 1 else GUESTS
        BOOKINGS[step["id"]] = {"vendor": vendor, "guests": guests}
    return kind


def verify(step):
    record = BOOKINGS.get(step["id"])
    if record is None:
        return "no booking found"
    if step["id"] == "caterer" and record["guests"] != GUESTS:
        return f"caterer booked for {record['guests']} guests instead of {GUESTS}"
    return None


def execute(plan, facts, done, waiting, log, approved):
    by_id = {s["id"]: s for s in plan}
    for wave in waves(plan):
        for sid in wave:
            step = by_id[sid]
            if sid in done or waiting.get(sid) == "needs a person":
                continue
            blocked = [a for a in step["after"] if a not in done]
            missing = [n for n in step.get("needs", []) if n not in facts]
            if blocked or missing:
                waiting[sid] = "waits for " + ", ".join(blocked + missing)
                continue
            waiting.pop(sid, None)
            attempt = 1
            while True:
                vendor, cost = step["vendors"][0]
                kind = call_tool(step, vendor, attempt)
                if kind == "TEMPORARY" and attempt < 2:
                    log.append(f"  {sid}: {vendor} timed out so retry")
                    attempt += 1
                    continue
                if kind == "UNAVAILABLE" and len(step["vendors"]) > 1:
                    step["vendors"] = step["vendors"][1:]
                    new_total = total_cost(plan)
                    problems, pending = validate(plan, approved)
                    if problems or sid in pending:
                        kind = "NEEDS_REVIEW"
                        break
                    log.append(f"  {sid}: {vendor} is booked that day so switch to {step['vendors'][0][0]}. New total Rs {new_total} is within budget")
                    attempt = 1
                    continue
                break
            if kind != "OK":
                waiting[sid] = "needs a person"
                continue
            problem = verify(step)
            if problem:
                log.append(f"  {sid}: read back found {problem} so fix it")
                call_tool(step, vendor, attempt + 1)
                problem = verify(step)
            if problem is None:
                done.append(sid)
                log.append(f"  {sid}: verified with {BOOKINGS[sid]['vendor']}")


def report(plan, done, waiting):
    goal_met = len(done) == len(plan)
    print(f"  verified {len(done)} of {len(plan)} steps. Goal met: {goal_met}")
    for sid, why in waiting.items():
        print(f"  {sid} {why}")


request = "Plan my sister's wedding in Cuttack on 12 February for 300 guests. Budget 12 lakh"
plan = planner(request)
problems, pending = validate(plan, approved=set())
print("Validator:", problems or "no rule broken")
print("Needs family approval:", ", ".join(pending))
approved = {"venue", "caterer"}
problems, pending = validate(plan, approved)
print("After the family approves:", "ready to run" if not problems and not pending else problems + pending)

facts, done, waiting, log = {"date": "12 Feb", "guests": GUESTS}, [], {}, []
print("\nRound 1")
execute(plan, facts, done, waiting, log, approved)
print("\n".join(log))
report(plan, done, waiting)
print("  ask the family: please share the guest list for the invitations")

facts["guest_list"] = "312 contacts"
log.clear()
print("\nRound 2 after the guest list arrives")
execute(plan, facts, done, waiting, log, approved)
print("\n".join(log))
report(plan, done, waiting)
print(f"  final cost Rs {total_cost(plan)} of the Rs {BUDGET} budget")
```

### 5.2 What You Will See

Save the file as `wedding_agent.py` and run `python wedding_agent.py`.

```text
Validator: no rule broken
Needs family approval: venue, caterer
After the family approves: ready to run

Round 1
  venue: verified with Barabati Banquet
  priest: verified with Family priest
  caterer: read back found caterer booked for 250 guests instead of 300 so fix it
  caterer: verified with Odisha Rasoi
  decor: Kalinga Decor is booked that day so switch to Mahanadi Events. New total Rs 1056000 is within budget
  decor: verified with Mahanadi Events
  buses: Silver City Travels timed out so retry
  buses: verified with Silver City Travels
  invites: verified with Cuttack Press
  verified 6 of 7 steps. Goal met: False
  send waits for guest_list
  ask the family: please share the guest list for the invitations

Round 2 after the guest list arrives
  send: verified with WhatsApp
  verified 7 of 7 steps. Goal met: True
  final cost Rs 1056000 of the Rs 1200000 budget
```

### 5.3 How the Code Works

1. **planner.** Returns seven steps. Each has a tool and the steps it waits for and a list of vendors with prices.
2. **validate.** Rejects unknown tools and missing steps and plans over budget. It lists steps above 2 lakh that need approval.
3. **waves.** Groups steps that can run together and reports a cycle when none can.
4. **execute.** Skips steps that wait for others or for missing details. It retries timeouts once. When a vendor is busy it switches to the backup and sends the changed plan through `validate` again so a backup that breaks the budget or needs approval waits for a person.
5. **verify.** Reads the booking back and catches the caterer's wrong guest count so it can be fixed.
6. **report.** Prints how many steps are verified and what each waiting step needs.

### 5.4 Try These Changes Yourself

1. Make Mahanadi Events cost 3.5 lakh. The new total crosses the budget and the price is above the approval limit so the decor step waits for a person.
2. Remove the family's approval for the caterer and check what the validator says.
3. Add a `book_mehendi` step that waits for the venue and runs in the second wave.

### 5.5 Plugging In a Real Model Planner

In production the `planner` function calls a language model instead of returning a fixed list. The model is asked to reply in JSON that follows a schema. Never trust that reply as it is. A model can return a price as words or leave out a field. Parse it with a schema first and send anything that fails back to the model with the error message. Only a plan that parses goes on to `validate` where the business rules are checked.

```python
import json
from pydantic import BaseModel, ValidationError


class Step(BaseModel):
    id: str
    tool: str
    after: list[str]
    vendors: list[tuple[str, int]]
    needs: list[str] = []


class Plan(BaseModel):
    steps: list[Step]


model_reply = """{"steps": [
  {"id": "venue", "tool": "book_venue", "after": [], "vendors": [["Barabati Banquet", 300000]]},
  {"id": "caterer", "tool": "book_caterer", "after": ["venue"], "vendors": [["Odisha Rasoi", "four lakh"]]}
]}"""

try:
    plan = Plan.model_validate_json(model_reply)
    print("plan accepted with", len(plan.steps), "steps")
except ValidationError as err:
    first = err.errors()[0]
    print("plan rejected:", ".".join(str(p) for p in first["loc"]), "->", first["msg"])

fixed_reply = model_reply.replace('"four lakh"', "400000")
plan = Plan.model_validate_json(fixed_reply)
steps = [s.model_dump() for s in plan.steps]
print("plan accepted with", len(steps), "steps:", [s["id"] for s in steps])

```

Running it prints the rejected plan with the exact field that failed and then the accepted plan:

```text
plan rejected: steps.1.vendors.0.1 -> Input should be a valid integer, unable to parse string as an integer
plan accepted with 2 steps: ['venue', 'caterer']
```

So there are two gates. The schema check catches a badly shaped plan. The validator catches a well shaped plan that breaks a rule such as the budget. Most model SDKs can also enforce the schema while the model writes its reply. Keep the parse step anyway because it costs nothing and protects the executor.

---

## 6. Common Mistakes

Teams building full planning agents often get the parts right but the connections wrong.

### 6.1 Mistakes Teams Make

- Validating the first plan but not the changes made after a backup is chosen.
- Verifying steps but never checking the whole goal.
- Letting one waiting step stop independent steps from running.
- Asking for every missing detail before starting any work.
- Reporting success without listing the steps that still wait.

> **Golden Rule**
> 
> Every change to a plan goes through the validator again. A backup vendor can break the budget just as easily as the first plan.

---

## 7. Interview Questions

Capstone questions ask you to describe a full agent design and justify each part.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the main parts of a planning agent? | Planner and validator and executor and repair and verifier and gap handler and reporter. |
| Why validate before executing? | To catch rule breaks and get approvals before anything changes. |
| How does the agent handle a busy vendor? | Switches to a backup and rechecks the budget before booking. |
| When is a step marked done? | Only after its result is read back and matches. |
| What does the agent do when a detail is missing? | Runs every other ready step and asks only what blocks the next one. |

---

## 8. Quick Revision

You have finished **Agent Planning and Task Decomposition**. Here is this lesson in short followed by all of its lessons on one page.

### 8.1 Points to Remember From This Lesson

- A full planning agent plans and validates and executes and verifies.
- Large or risky steps need approval before the run starts.
- Independent steps run together in waves.
- Trouble is sorted and repaired at the right level.
- Every change to the plan is validated again.
- The report lists verified steps and what still waits.

### 8.2 Agent Planning and Task Decomposition on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Agent Planning | Work out the steps and their order before acting |
| Goal-Oriented Planning | Write goals as facts and work backwards from what is missing |
| Breaking Complex Tasks into Subtasks | Split until each leaf is one tool call with a done check |
| Task Dependency Management | Run ready steps in waves and watch the critical path |
| Plan-and-Execute Architecture | A big model plans and a small executor runs each step |
| Dynamic Planning | Plan near steps in detail and change only when it matters |
| Replanning After Failures | Retry or switch or replan the rest or ask a person |
| Evaluating Planned Actions | Check each action against trusted records before it runs |
| Handling Uncertain Outcomes | Compare average value and chance of loss and write backups |
| Planning Under Constraints | Keep hard rules in code and score soft wishes as costs |
| Planning and Execution Separation | Planner without tools and executor without a model |
| Task Completion Verification | Read results back from the real system before calling them done |
| Handling Incomplete Plans | Ask what blocks now and use stated defaults and ask the rest later |
| Building a Planning Agent | All the parts working together on one real request |

### 8.3 What Comes Next

Next comes **Agent Reasoning Patterns**. It starts with **Introduction to Agent Reasoning** where you will see how agents think through problems step by step before and between their actions.

