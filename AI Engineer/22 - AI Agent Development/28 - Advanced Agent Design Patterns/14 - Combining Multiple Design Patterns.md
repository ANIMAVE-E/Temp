# Combining Multiple Design Patterns

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-combining-multiple-design-patterns

Each pattern in this module solves one problem. Real systems have several problems at once so they combine patterns. A router sends requests to the right path. One path plans with a planner and executor. Its checks run as parallel agents and a critic reviews the result. Another path pauses for a person before a costly booking. All of it may run inside a stateful graph. The danger is stacking patterns where they are not needed. Every pattern adds model calls and time and moving parts. **Combining design patterns** well means using each one only on the paths that need it. A simple question should still get a simple fast answer.

![A router sends road or rules questions to a simple lookup. Trip plans go to a planner executor with parallel checks and a critic. Helicopter bookings go to human approval](../images/aad-combining-multiple-design-patterns/overview.png)

*Each path gets only the patterns it needs.*

This lesson covers how to match problems to patterns and how to build up a design step by step. It also covers how patterns fit together. A Python example then compares putting every pattern on every request with using them only where needed.

---

## 1. Understanding Pattern Combinations

These words describe designs built from several patterns.

- **Composite design:** A system that uses several patterns together.
- **Path:** The route one kind of request takes through the system.
- **Outer pattern:** The pattern that holds others such as a router or graph.
- **Inner pattern:** A pattern used inside one path such as a critic.
- **Pattern stacking:** Adding patterns everywhere without a clear need.
- **Per path cost:** The time and money one kind of request uses.

> 💡 **Think of It Like This**
> 
> Think of a pilgrim help centre in Uttarkashi during the yatra season. A front desk sends people to the right counter. Road status is read off a board in seconds.
> 
> Planning a full trip goes to a planner who sends runners to check weather and roads and hotels at once. Helicopter tickets need a senior officer's signature. Nobody makes a pilgrim asking about the road wait for the officer.
> 
> **The front desk is the router. The planner and runners are inner patterns on one path. That signature is human approval used only where it matters.**

---

## 2. A Real Story: Every Pattern Everywhere

Uttarkashi is a district in Garhwal in Uttarakhand. Pilgrims pass through it on the way to Gangotri and Yamunotri during the Char Dham yatra.

### 2.1 The Setup

A pilgrim help desk in Uttarkashi built an agent system for the yatra. It answered road questions and registration rules and planned trips and booked helicopter seats. Officer Rajesh Semwal wanted fast and safe answers. Developer Neelam Rawat had read about many patterns and used all of them on every request.

### 2.2 What Went Wrong

Each request went through a supervisor and a router and a planner and three executors. It then went through three checks and two critic rounds and a human approval step. A simple question about the Gangotri road took over twenty seconds and needed a staff member to click approve.

Staff spent the day approving road answers. Pilgrims with weak mobile signal gave up and phoned instead.

![Every pattern ran on every request. A road question took 23 seconds. Staff approved simple answers. Pilgrims gave up and called instead](../images/aad-combining-multiple-design-patterns/stacked.png)

*More patterns made simple things slow.*

### 2.3 Patterns Where Needed

Neelam rebuilt the design path by path.

> 💡 **Step by Step**
> 
> - A router became the only pattern every request passed through.
> - Road and rules questions went to a direct lookup.
> - Trip plans used a planner and executor with parallel checks.
> - A critic reviewed only full trip plans for safety notes.
> - Human approval stayed only on helicopter bookings.
> - Each path was measured for time and cost and quality.

---

## 3. Matching Problems to Patterns

Each pattern answers a specific problem.

| Problem | Pattern |
|---|---|
| Different kinds of request | Router |
| Long tasks with known steps | Planner executor |
| Independent lookups | Parallel agents |
| Quality varies | Generator critic or evaluator optimizer |
| Risky actions | Human in the loop |
| Reacting to changes | Event driven |
| Complex control flow and recovery | Stateful graph |
| Many workers | Supervisor or hierarchy |

> **Golden Rule**
> 
> Add a pattern only when you can name the problem it solves on that path. If you cannot name the problem the pattern is only adding cost.

---

## 4. Building Up Step by Step

Good composite designs grow from simple ones.

![Start with one simple agent. Find a real problem. Add the pattern that fixes it. Measure time and cost and quality. Keep it or remove it](../images/aad-combining-multiple-design-patterns/steps.png)

*Grow the design one proven need at a time.*

- **Start simple:** One agent with a few tools.
- **Watch real traffic:** Find where it fails or is slow.
- **Add one pattern:** On the path that has the problem.
- **Measure:** Check it helped and did not slow other paths.
- **Remove:** Take out patterns that do not earn their cost.

---

## 5. How Patterns Fit Together

Some patterns hold others and some sit inside.

| Outer | Common Inner Patterns |
|---|---|
| Router | A different pattern per route |
| Stateful graph | Any pattern as nodes or subgraphs |
| Planner executor | Parallel steps and human approval steps |
| Supervisor | Generator critic for each worker |

---

## 6. Combining Patterns in Python

This example sends four pilgrim requests through two designs. Each pattern has a made up time and cost. The first design runs every pattern on every request. The second uses a router and then only the patterns each path needs. The trip plan path runs three checks for weather and road and hotels side by side. The helicopter path runs two checks for seat and weather side by side before it asks a person. Parallel checks count the time of one check. The code prints time and cost and whether a person was involved.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Times and costs are illustrative figures.

```python
COST = {"router": (1, 0.3), "planner": (4, 3.0), "executor": (1, 0.5), "check": (3, 0.4), "critic": (2, 1.5), "lookup": (1, 0.0), "human": (0, 0.0), "supervisor": (2, 2.0)}

REQUESTS = [
    ("Is the Gangotri road open today", "road"),
    ("Plan a 4 day Yamunotri and Gangotri trip for 6 people", "plan"),
    ("Book a helicopter seat to Harsil for my mother", "heli"),
    ("What documents do I need for registration", "faq"),
]


def call(log, kind, n=1, parallel=False):
    secs, rupees = COST[kind]
    log.append((kind, n, secs if parallel else secs * n, rupees * n))


def everything_everywhere(kind):
    log = []
    call(log, "supervisor")
    call(log, "router")
    call(log, "planner")
    call(log, "executor", 3)
    call(log, "check", 3)
    call(log, "critic", 2)
    call(log, "human")
    return log


def where_needed(kind):
    log = []
    call(log, "router")
    if kind == "road":
        call(log, "lookup")
    elif kind == "faq":
        call(log, "lookup")
    elif kind == "plan":
        call(log, "planner")
        call(log, "check", 3, parallel=True)
        call(log, "executor", 3)
        call(log, "critic")
    elif kind == "heli":
        call(log, "check", 2, parallel=True)
        call(log, "executor")
        call(log, "human")
    return log


def totals(log):
    return sum(x[2] for x in log), sum(x[3] for x in log), "human" in [x[0] for x in log]


def main():
    print(f"{'request':<56} {'design':<12} secs  Rs    person")
    grand = {"all": [0, 0], "needed": [0, 0]}
    for text, kind in REQUESTS:
        for name, design in (("all", everything_everywhere), ("needed", where_needed)):
            secs, rupees, human = totals(design(kind))
            grand[name][0] += secs
            grand[name][1] += rupees
            label = text if name == "all" else ""
            print(f"{label:<56} {name:<12} {secs:>4}  {rupees:>4.1f}  {'yes' if human else 'no'}")
    print()
    for name, (secs, rupees) in grand.items():
        print(f"total {name:<7} {secs:>3} seconds  Rs {rupees:.1f}")
    print()
    print("Patterns used per request when added only where needed:")
    for text, kind in REQUESTS:
        parts = [k for k, *_ in where_needed(kind)]
        print(f"  {kind:<5} {' > '.join(parts)}")


main()
```

### 6.2 What You Will See

Save the file as combined.py and run `python combined.py`.

```text
request                                                  design       secs  Rs    person
Is the Gangotri road open today                          all            23  11.0  yes
                                                         needed          2   0.3  no
Plan a 4 day Yamunotri and Gangotri trip for 6 people    all            23  11.0  yes
                                                         needed         13   7.5  no
Book a helicopter seat to Harsil for my mother           all            23  11.0  yes
                                                         needed          5   1.6  yes
What documents do I need for registration                all            23  11.0  yes
                                                         needed          2   0.3  no

total all      92 seconds  Rs 44.0
total needed   22 seconds  Rs 9.7

Patterns used per request when added only where needed:
  road  router > lookup
  plan  router > planner > check > executor > critic
  heli  router > check > executor > human
  faq   router > lookup
```

### 6.3 How the Code Works

1. **COST.** Seconds and rupees for each pattern step.
2. **call.** Adds a step to the log and counts parallel steps once for time.
3. **everything_everywhere.** Runs every pattern for any request.
4. **where_needed.** Routes first and adds patterns per path.
5. **main.** Prints each request and the totals and the paths.

Look at the road question. With every pattern it took 23 seconds and Rs 11 and a person had to approve. With patterns where needed it took 2 seconds. The trip plan still used the planner and parallel checks and a critic. Only the helicopter booking asked a person. In total time fell from 92 to 22 seconds and cost from Rs 44 to under Rs 10.

One number is kinder than real life. The human step is given zero seconds because the code counts only machine time. A real person may take minutes or hours to answer. So in the stacked design every road question would also wait for a staff member. That wait is the biggest reason to keep human approval off paths that carry no risk.

### 6.4 Try These Changes Yourself

1. Add a critic to the road path and see the cost.
2. Make the checks run one after another in the plan path.
3. Add a complaint request type with its own path.

---

## 7. Common Mistakes

These mistakes make combined designs heavy.

### 7.1 Mistakes Teams Make

- Using every known pattern for all traffic.
- Adding patterns before seeing a real problem.
- Never measuring what each pattern adds.
- Human approval on answers that carry no risk.
- Deep nesting that nobody can trace.
- Keeping patterns that no longer help.

> **Golden Rule**
> 
> Measure each path on its own. A pattern that helps trip planning can still make road questions ten times slower.

---

## 8. Interview Questions

These questions check whether you can combine patterns well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why combine patterns? | Real systems face several problems at once. |
| What is pattern stacking? | Adding patterns everywhere without a clear need. |
| Which pattern often sits at the front? | A router. |
| How should a design grow? | One pattern at a time for a proven problem. |
| What should be measured? | Time and cost and quality per path. |
| When should a pattern be removed? | When it no longer earns its cost. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Match each pattern to a named problem.
- Use patterns per path and not everywhere.
- Start simple and grow.
- Measure each path.
- Remove what does not help.

### 9.2 What Comes Next

Some designs fail in ways that repeat across teams. The last lesson of this module **Common Agent Architecture Anti-Patterns** covers those mistakes and their fixes.

