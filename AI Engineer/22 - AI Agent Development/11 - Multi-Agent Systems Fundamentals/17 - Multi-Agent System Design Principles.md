# Multi-Agent System Design Principles

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-multi-agent-system-design-principles

Each lesson in this module covered one part of a multi-agent system. Roles and shapes came first and then delegation and handoffs. State and messages followed along with coordination and joining results and settling conflicts. This lesson turns those parts into a short set of design principles. They are the questions to ask before you build a team of agents and again before you ship it. Most failures in multi-agent systems break one of them. A team that follows all of them is usually cheap to run and easy to debug when something goes wrong.

![Multi-agent design rests on three groups of principles. Structure means a single agent first and a single owner for each task. Messages and state means typed messages and least context. Control and safety means limits and one trace and people approve risk](../images/aad-multi-agent-system-design-principles/overview.png)

*Three groups of rules cover most of what can go wrong.*

This lesson groups the principles under structure and messages and control. A story shows a design review that cut nine agents to four. A Python example then checks two designs against the principles and prints which ones fail.

---

## 1. Understanding Design Principles

These words appear throughout the principles.

- **Design principle:** A rule that guides choices before code is written.
- **Baseline:** The simpler design you compare against such as one agent.
- **Budget:** The limit on steps and hops and calls for one job.
- **Trace:** The record of every agent's work for one job under one ID.
- **Guard:** A check in code that blocks an unsafe action whatever the model says.
- **Design review:** Checking a design against the principles before building or shipping it.

> 💡 **Think of It Like This**
> 
> Think of a contractor in Ongole building a market complex. He does not hire a new crew for every wall. Each crew has a clear job and one supervisor. Cement and steel are counted in the store register and not from memory.
> 
> Every evening the site diary records what each crew did. Any payment above a fixed amount needs the owner's signature.
> 
> **The crews are agents with clear roles and the store register is coordination in code. His site diary is the trace and the owner's signature is a person approving risky actions.**

---

## 2. A Real Story: The Nine Agents That Missed the Ship

The quarries around Ongole produce black granite that is cut into slabs and shipped to buyers in many countries.

### 2.1 The Setup

A granite exporter in Ongole had built a team of nine agents for export orders. Owner Koteswara Rao wanted orders quoted and booked without long phone calls. The first developer had added an agent for every new request until there were nine. Developer Sravani Reddy took over the system.

### 2.2 What Went Wrong

Each order took about 31 model calls. Two agents both set prices and two both booked containers. No agent checked the buyer's credit. Messages between agents were plain sentences and some jobs bounced with no limit.

One order to Vietnam got two containers booked and none confirmed with the shipping line. The slabs missed the vessel by a week. Nobody could trace which agent had done what.

![Two rows. Nine agents used 31 calls an order with loops and double bookings and missed the vessel. Four agents used 11 calls an order with limits and claims in code and shipped on time](../images/aad-multi-agent-system-design-principles/before-after.png)

*The new design did not add anything clever. It followed the principles.*

### 2.3 A Design Review

Sravani checked the system against the principles from this module.

> 💡 **Step by Step**
> 
> - She listed every task and found two with two owners and one with none.
> - Nine agents became four. An order lead now supervised a yard agent and a freight agent and a finance agent.
> - Messages became typed with IDs and every job carried one trace ID.
> - Container claims and price arithmetic moved into code with step and hop limits.
> - Orders above Rs 5 lakh needed Koteswara's approval. She compared the new system with a single agent before switching.

---

## 3. Principles for Structure

These principles decide how many agents there are and what each one does.

- **Start with one agent:** Split only for a problem you can name. This is the test from **When to Use Multiple Agents**.
- **Split along real responsibilities:** Follow how the work is divided in the business.
- **One owner per task:** List every task and give each exactly one agent.
- **Keep tool lists short:** A handful of tools per agent avoids look alike choices.
- **Pick the simplest shape:** Begin with a supervisor and add layers or peers only for a reason.

---

## 4. Principles for Messages and State

These principles decide how facts move between agents.

- **Typed messages:** Facts an agent acts on go in fields with IDs and acknowledgements.
- **Least context:** Send each agent only what its task needs.
- **One writer per field:** Shared state has owners and version checks.
- **Promises travel:** Handoff packets carry every promise made to the user.
- **Sources travel:** Every result keeps the name of the agent and source behind it.

---

## 5. Principles for Control and Safety

These principles keep a team of agents bounded and explainable.

- **Limit every loop:** Steps and hops and calls all have caps that end in a person or a partial answer.
- **Keep control in code:** Claims and arithmetic and order rules run in code and not in prompts.
- **People approve risk:** Payments and bookings above a limit need a person.
- **One trace per job:** Every message carries the job's ID so any run can be followed.
- **Test the joins:** Test each agent alone and also every handoff and merge.
- **Measure against a baseline:** Keep a design only if it beats the simpler one on real numbers.

> **Golden Rule**
> 
> Put the rules of the system in code. Models suggest what to do while code decides what is allowed.

![A review loop. A draft design is checked against the principles and what fails is fixed. It is then measured against one agent and shipped. If it is no better it goes back to the draft](../images/aad-multi-agent-system-design-principles/review.png)

*Check and fix and measure. Ship only what beats the simpler design.*

---

## 6. Check Two Designs in Python

This example describes the old nine agent design and the new four agent design as data. It runs eight principle checks on both and lists the task ownership problems. Simple checks like these can run in a test suite every time the design changes.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
OLD = {
    "agents": {"intake": 2, "quote": 3, "pricing": 3, "yard": 4, "slab check": 2, "container": 3,
               "freight": 3, "papers": 2, "finance": 3},
    "owners": {"price": ["quote", "pricing"], "slab stock": ["yard"], "container": ["container", "freight"],
               "papers": ["papers"], "credit": []},
    "messages": "free text", "step_limit": None, "hop_limit": None, "trace_id": False,
    "coordination": "model", "maths": "model", "approval_above": None, "baseline": False,
    "calls_per_order": 31,
}
NEW = {
    "agents": {"order lead": 2, "yard": 4, "freight": 5, "finance": 4},
    "owners": {"price": ["finance"], "slab stock": ["yard"], "container": ["freight"],
               "papers": ["freight"], "credit": ["finance"]},
    "messages": "typed", "step_limit": 8, "hop_limit": 3, "trace_id": True,
    "coordination": "code", "maths": "code", "approval_above": 500000, "baseline": True,
    "calls_per_order": 11,
}

CHECKS = [
    ("every task has one owner", lambda d: all(len(o) == 1 for o in d["owners"].values())),
    ("no agent has more than 6 tools", lambda d: max(d["agents"].values()) <= 6),
    ("messages are typed", lambda d: d["messages"] == "typed"),
    ("loops have step and hop limits", lambda d: bool(d["step_limit"] and d["hop_limit"])),
    ("one trace ID across agents", lambda d: d["trace_id"]),
    ("claims and maths live in code", lambda d: d["coordination"] == "code" and d["maths"] == "code"),
    ("big orders need a person", lambda d: d["approval_above"] is not None),
    ("measured against one agent", lambda d: d["baseline"]),
]


def problems(design):
    found = []
    for task, owners in design["owners"].items():
        if not owners:
            found.append(f"nobody owns {task}")
        elif len(owners) > 1:
            found.append(f"{task} has {len(owners)} owners")
    return found


print(f"{'principle':<34} {'old design':<12} new design")
for name, check in CHECKS:
    print(f"{name:<34} {'pass' if check(OLD) else 'FAIL':<12} {'pass' if check(NEW) else 'FAIL'}")
print()
print(f"old owner problems: {', '.join(problems(OLD))}")
print(f"new owner problems: {', '.join(problems(NEW)) or 'none'}")
print()
print(f"agents {len(OLD['agents'])} -> {len(NEW['agents'])}   model calls per order {OLD['calls_per_order']} -> {NEW['calls_per_order']}")
```

### 6.2 What You Will See

Save the file as design_check.py and run `python design_check.py`.

```text
principle                          old design   new design
every task has one owner           FAIL         pass
no agent has more than 6 tools     pass         pass
messages are typed                 FAIL         pass
loops have step and hop limits     FAIL         pass
one trace ID across agents         FAIL         pass
claims and maths live in code      FAIL         pass
big orders need a person           FAIL         pass
measured against one agent         FAIL         pass

old owner problems: price has 2 owners, container has 2 owners, nobody owns credit
new owner problems: none

agents 9 -> 4   model calls per order 31 -> 11
```

### 6.3 How the Code Works

1. **OLD and NEW.** Each design as data with agents and their tool counts and task owners and limits.
2. **CHECKS.** Eight principles written as small functions that pass or fail.
3. **problems.** Lists tasks with no owner or more than one owner.
4. **The report.** Prints both designs side by side and the change in agents and calls.

Look at the second row. The old design passed the tool check because each of its many agents was small. It failed every other principle. The new design passed all eight with fewer than half the model calls.

### 6.4 Try These Changes Yourself

1. Remove the hop limit from NEW and see which check fails.
2. Add a check that fails any design with more than five agents.
3. Describe a system you know as data and run the checks on it.

---

## 7. Common Mistakes

These mistakes break the principles most often.

### 7.1 Mistakes Teams Make

- Adding an agent for every new request.
- Never listing tasks and owners.
- Letting agents talk in plain sentences.
- Leaving loops and costs without limits.
- Keeping coordination and arithmetic in prompts.
- Shipping without comparing against a single agent.

### 7.2 Symptoms and the Principle Behind Them

Most production complaints about a team of agents point back to one broken principle. Use this table during a review or an incident to find where to look first.

| Symptom | Principle Broken | First Fix |
|---|---|---|
| Two agents do the same action twice | One owner per task | List tasks and owners and remove the second owner |
| A task silently never happens | One owner per task | Give the orphan task an owner and a test |
| An agent picks the wrong tool often | Keep tool lists short | Split the tools or merge look alike tools |
| A fact changes as it passes between agents | Typed messages | Move the fact into a field with an ID |
| Cost per job keeps climbing | Limit every loop | Add step and hop and call caps with a clear stop |
| Nobody can explain a bad result | One trace per job | Pass one job ID through every message and log |
| Totals or prices are sometimes wrong | Keep control in code | Do the arithmetic in a tool and not in the prompt |
| The team is slower than the old single agent | Measure against a baseline | Compare on the same jobs and merge agents if it does not win |

> **Golden Rule**
> 
> Review the design against the principles before every major change. A new agent is a design change.

---

## 8. Interview Questions

These questions check whether you can design a team of agents from first principles.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where should a design start? | With one agent and a named reason before any split. |
| How do you divide work? | Along real responsibilities with a single owner for each task. |
| How should agents exchange facts? | Typed messages with IDs and the least context. |
| What belongs in code? | Claims and arithmetic and order rules and limits. |
| What needs a person? | Risky actions such as large payments or bookings. |
| How do you know the design is right? | It beats a simpler baseline on measured numbers. |

---

## 9. Quick Revision

You have finished Multi-Agent Systems Fundamentals. Here is this lesson in short followed by all of its lessons on one page.

### 9.1 Points to Remember From This Lesson

- Begin with a single agent and split for named problems.
- Give every task one owner and every agent a short tool list.
- Use typed messages and send the least context.
- Limit every loop and let code decide what is allowed.
- Trace every job and measure against a baseline.

### 9.2 Multi-Agent Systems Fundamentals on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Multi-Agent Systems | Several agents with their own prompts and tools share one goal |
| When to Use Multiple Agents | Split only for a named problem after cheaper fixes |
| Single-Agent vs Multi-Agent Architecture | Single agents lose old messages while teams lose facts at handovers |
| Agent Roles and Responsibilities | Every task needs exactly one owner |
| Specialized Agents | One narrow job with rules in tools and a not mine reply |
| Supervisor Architecture | One lead picks each step and workers report only to it |
| Planner-Executor Architecture | Plan every step first and replan only what failed |
| Hierarchical Multi-Agent Systems | Team leads keep spans small and send status up |
| Peer-to-Peer Agent Collaboration | Equals need hop limits and one finish owner |
| Agent Delegation | Send a brief with least context and check the result |
| Agent Handoffs | Move ownership with a packet that keeps every promise |
| Shared State vs Isolated State | One writer per field and version checks |
| Agent Communication | Typed messages with IDs and acknowledgements |
| Agent Coordination | Claims and a fixed order prevent clashes and deadlocks |
| Aggregating Agent Results | Convert units and check every part before combining in code |
| Managing Conflicting Responses | Settle by trust and date and never average |
| Multi-Agent System Design Principles | Start simple and keep control in code |

### 9.3 What Comes Next

Next comes **Advanced Multi-Agent Orchestration**. It starts with **Designing an Agent Supervisor** where you will build a supervisor for larger teams with dynamic routing and budgets.

