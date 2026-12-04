# Common Agent Architecture Anti-Patterns

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-common-agent-architecture-anti-patterns

Teams that build agents tend to fall into the same traps. One agent grows until it holds every tool and a huge prompt. A model is asked to add numbers that plain code would get right every time. Loops run with no limit. Two agents are told to talk until they agree and never reach agreement. Nobody records traces or keeps a test set so problems are found by users. These repeated mistakes are called **anti patterns**. Each one has a known fix and most fixes come from patterns in this module. Learning to spot them early saves weeks of debugging and a lot of money.

![Common anti patterns are a god agent with every tool and a model doing sums and loops with no limit and agents chatting without end and no traces or tests](../images/aad-common-agent-architecture-anti-patterns/overview.png)

*Traps that many teams fall into.*

This lesson lists the most common agent architecture anti patterns with their signs and fixes. It closes the module with a one page summary of every pattern. A Python example then audits a taxi fare agent before and after a redesign.

---

## 1. Understanding Anti Patterns

These words describe designs that look reasonable and work badly.

- **Anti pattern:** A common design choice that causes repeated problems.
- **God agent:** One agent with too many tools and instructions.
- **Chatty agents:** Agents that message each other with no fixed end.
- **Unbounded loop:** A loop with no step or round limit.
- **Flying blind:** Running agents with no traces or evaluation.
- **Design audit:** A check of a design against known anti patterns.

> 💡 **Think of It Like This**
> 
> Think of a taxi union office in Udhampur where one clerk does bookings and fares and complaints and accounts. He works out fares in his head and often gets them wrong. Two senior drivers are asked to agree on a fare dispute and argue for hours.
> 
> A new secretary gives each job to one person and uses a calculator for fares. She also gives every dispute ten minutes and keeps a register of every booking.
> 
> **The overloaded clerk is the god agent. Fares in his head are the model doing sums. The endless argument is chatty agents.**

---

## 2. A Real Story: The Fare Agent

Udhampur is a district in Jammu and Kashmir on the highway to Srinagar. Its railway station is a main stop for pilgrims heading to Katra and Vaishno Devi.

### 2.1 The Setup

A taxi union in Udhampur ran an agent for pilgrims. It quoted fares and booked taxis and handled complaints. Union president Kuldeep Singh Jamwal wanted fewer calls to the office. Developer Shalini Manhas kept adding tools to one agent and later added a fare checker and a fare reviewer that talked until they agreed.

### 2.2 What Went Wrong

The main agent had twenty two tools and a nine thousand token prompt. It worked out fares with the model and sometimes added toll tax wrongly. When the checker and reviewer disagreed they messaged each other dozens of times.

One night their loop ran for hours. Pilgrims got wrong fares and the month's model bill was four times the plan. Nobody could tell why because nothing was traced.

![One agent had 22 tools. The model added fares wrongly. The checker and reviewer argued all night. There were wrong fares and a large bill](../images/aad-common-agent-architecture-anti-patterns/story.png)

*Several anti patterns at once.*

### 2.3 The Redesign

Shalini audited the design and fixed each anti pattern.

> 💡 **Step by Step**
> 
> - A router sent requests to a fares agent and a bookings agent.
> - Fares were computed in plain code and the model only explained them.
> - Every agent got a step limit.
> - The checker and reviewer were replaced by one code check.
> - Tool results were validated before use.
> - Traces and a set of 120 labelled requests were added.

---

## 3. The Common Anti Patterns

Each anti pattern has a sign to look for and a fix.

| Anti Pattern | Sign | Fix |
|---|---|---|
| God agent | Dozens of tools and a huge prompt | Router and focused agents |
| Model where code fits | Wrong sums or dates or ids | Plain code for sums and lookups |
| Unbounded loops | Runs that never end | Step and round limits |
| Chatty agents | Long back and forth messages | Fixed hand offs and limits |
| Blind trust in tools | Bad tool data in answers | Validate tool results |
| Flying blind | Problems found by users | Traces and an evaluation set |
| Shared mutable state | Records overwritten | One owner per record |
| Premature multi agent | Many agents for a simple task | Start with one agent |

> **Golden Rule**
> 
> Use plain code for anything that must be exact. Sums and dates and ids are code jobs and a model should only explain the result.

### 3.1 The Less Obvious Ones

The first four anti patterns are easy to see once a run goes wrong. The last four hide for longer because the agent still gives an answer.

- **Blind trust in tools:** A tool returns an empty list or a timeout message or a fare of zero. The model reads it as a fact and builds a confident answer on it. Check types and ranges and required fields in code before the result reaches the model.
- **Shared mutable state:** Two agents write to the same booking record. The one that finishes last wins and the other result is lost without any error. Give each record one owner and join results in one place.
- **Premature multi agent:** A task that one agent with three tools could handle is split across four agents. Every hand off adds latency and cost and a new place to fail. Start with one agent and split only when traces show a clear reason.
- **Flying blind:** Without traces you cannot see which step went wrong. Without an evaluation set you cannot tell whether a fix helped or broke something else.

---

## 4. Healthier Designs

Most fixes come from patterns in this module.

![A healthier design rests on a router and small agents and code for exact work and step and round limits and traces and an evaluation set](../images/aad-common-agent-architecture-anti-patterns/fixes.png)

*Known fixes for known traps.*

- **Router and small agents:** Replace the god agent.
- **Plain code:** Replace model arithmetic.
- **Limits:** Replace endless loops and chats.
- **Traces and tests:** Replace guessing.
- **Validation at the edge:** Replace blind trust in tool output.
- **One owner per record:** Replace shared writes.
- **One agent first:** Replace multi agent designs that the task does not need.

---

## 5. Running a Design Audit

Check designs against anti patterns before launch and every few months.

- **List agents:** Tools and prompt size and step limits for each.
- **Find exact work:** Any sums or lookups done by the model.
- **Trace hand offs:** Who talks to whom and how many times.
- **Check data flow:** Who writes each record.
- **Check visibility:** Traces and evaluation sets in place.

---

## 6. A Design Audit in Python

This example describes the fare agent design before and after the redesign as data. Seven rules check for the common anti patterns and print a fix for each. A stand in model then works out a fare from Udhampur to Katra. Plain code works out the same fare for comparison.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The fare rate and toll are made up figures.

```python
BEFORE = {
    "agents": [
        {"name": "everything_agent", "tools": 22, "prompt_tokens": 9000, "max_steps": None},
        {"name": "fare_checker", "tools": 1, "prompt_tokens": 800, "max_steps": None},
        {"name": "fare_reviewer", "tools": 1, "prompt_tokens": 800, "max_steps": None},
    ],
    "model_does_math": True,
    "agents_talk_freely": True,
    "trusts_tool_output": True,
    "traces": False,
    "eval_set": 0,
    "shared_writes": True,
}

AFTER = {
    "agents": [
        {"name": "router", "tools": 0, "prompt_tokens": 600, "max_steps": 1},
        {"name": "fares_agent", "tools": 3, "prompt_tokens": 1500, "max_steps": 6},
        {"name": "bookings_agent", "tools": 4, "prompt_tokens": 1800, "max_steps": 8},
    ],
    "model_does_math": False,
    "agents_talk_freely": False,
    "trusts_tool_output": False,
    "traces": True,
    "eval_set": 120,
    "shared_writes": False,
}

RULES = [
    ("god agent", lambda d: any(a["tools"] > 12 or a["prompt_tokens"] > 6000 for a in d["agents"]),
     "split by request type behind a router"),
    ("model used where code fits", lambda d: d["model_does_math"],
     "compute fares in plain code and let the model explain"),
    ("unbounded loops", lambda d: any(a["max_steps"] is None for a in d["agents"]),
     "give every agent a step limit"),
    ("chatty agents", lambda d: d["agents_talk_freely"],
     "fixed hand offs with a round limit"),
    ("blind trust in tools", lambda d: d["trusts_tool_output"],
     "validate tool results before use"),
    ("flying blind", lambda d: not d["traces"] or d["eval_set"] < 50,
     "add traces and a labelled evaluation set"),
    ("shared mutable state", lambda d: d["shared_writes"],
     "one owner per record and results joined once"),
]


def audit(name, design):
    found = [(n, fix) for n, check, fix in RULES if check(design)]
    print(f"{name}: {len(found)} anti patterns")
    for n, fix in found:
        print(f"  - {n:<27} fix: {fix}")
    print()
    return len(found)


def fare_by_model(km, rate, toll):
    return round(km * rate + toll * 1.1)


def fare_by_code(km, rate, toll):
    return km * rate + toll


def main():
    audit("Before", BEFORE)
    audit("After", AFTER)
    print("Fare for Udhampur to Katra 65 km at Rs 18 per km with Rs 140 toll")
    print("  stand in model answer:", fare_by_model(65, 18, 140))
    print("  plain code answer:    ", fare_by_code(65, 18, 140))


main()
```

### 6.2 What You Will See

Save the file as anti_patterns.py and run `python anti_patterns.py`.

```text
Before: 7 anti patterns
  - god agent                   fix: split by request type behind a router
  - model used where code fits  fix: compute fares in plain code and let the model explain
  - unbounded loops             fix: give every agent a step limit
  - chatty agents               fix: fixed hand offs with a round limit
  - blind trust in tools        fix: validate tool results before use
  - flying blind                fix: add traces and a labelled evaluation set
  - shared mutable state        fix: one owner per record and results joined once

After: 0 anti patterns

Fare for Udhampur to Katra 65 km at Rs 18 per km with Rs 140 toll
  stand in model answer: 1324
  plain code answer:     1310
```

### 6.3 How the Code Works

1. **BEFORE and AFTER.** Two designs written as plain data.
2. **RULES.** Each rule has a name and a check and a fix.
3. **audit.** Runs every rule and prints what it found.
4. **fare_by_model.** Stands in for a model that adds toll tax wrongly.
5. **fare_by_code.** Works out the fare exactly.

Look at the audit. The old design hit all seven anti patterns and the new one hit none. The fare line shows why exact work belongs in code. Our stand in model said Rs 1,324 while the correct fare is Rs 1,310.

### 6.4 Try These Changes Yourself

1. Set max_steps to None for one new agent and run the audit.
2. Add a rule for prompts that hold secrets.
3. Lower the evaluation set to 30 and see which rule fires.

---

## 7. Common Mistakes

These mistakes keep anti patterns alive after they are found.

### 7.1 Mistakes Teams Make

- Fixing symptoms like one wrong fare instead of the design.
- Auditing once and never again.
- Adding a new agent to watch a broken agent.
- Keeping a god agent because it still mostly works.
- No owner for the design as a whole.
- Skipping the audit for small changes that add tools.

> **Golden Rule**
> 
> Audit the design before launch and again whenever tools or agents are added. Anti patterns creep back one small change at a time.

---

## 8. Interview Questions

These questions check whether you can spot and fix anti patterns.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a god agent? | One agent with too many tools and instructions. |
| Why not let the model do sums? | Plain code is exact and cheaper. |
| How do you stop chatty agents? | Fixed hand offs and round limits. |
| What does flying blind mean? | No traces or evaluation set. |
| Why avoid shared writes? | Agents overwrite each other's results. |
| When should you audit a design? | Before launch and after adding tools or agents. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Split god agents behind a router.
- Leave sums and ids to plain code.
- Limit loops and conversations.
- Validate tools and trace runs.
- Audit designs again and again.

### 9.2 Advanced Agent Design Patterns on One Page

| Lesson | Key Idea |
|---|---|
| Router Pattern | Send each request to one focused specialist |
| Supervisor Pattern | Direct workers and check every result |
| Orchestrator-Worker Pattern | Plan from a registry with fan out and time limits |
| Planner-Executor Pattern | Plan once as data and replan only what is left |
| Generator-Critic Pattern | An independent critic with a fixed rubric |
| Evaluator-Optimizer Pattern | Improve toward a score that holds every requirement |
| Reflection Pattern | Store lessons from lasting causes only |
| Human-in-the-Loop Pattern | Ask people only about risky actions and hold on timeout |
| Tool-Routing Pattern | Shortlist tools before the model picks |
| Hierarchical Agent Pattern | Levels with summaries up and goals down |
| Parallel Agent Pattern | Cap calls and choose the join rule |
| Event-Driven Agent Pattern | Drop repeats and old events and debounce bursts |
| Stateful Graph Pattern | Nodes and edges with checkpoints and limits |
| Combining Multiple Design Patterns | Patterns per path for named problems |
| Common Agent Architecture Anti-Patterns | Spot known traps and apply known fixes |

### 9.3 What Comes Next

Next comes **Agent Learning and Adaptation**. It starts with **Static vs Adaptive Agents** where agents begin to improve from feedback over time.

