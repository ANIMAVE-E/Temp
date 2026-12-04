# Preventing Infinite Handoffs

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-preventing-infinite-handoffs

**Agent Handoffs** showed one guard against loops. It blocks an instant return to the agent that just handed a task over. That stops two agents playing ping pong. It does not stop three agents passing a task in a circle. Nor does it stop an agent that hands work to a helper that hands it back two steps later. **Preventing infinite handoffs** needs guards that travel with the task. The task carries the path of agents it has visited and a count of hops it has left. A check confirms it is making progress. When a guard trips a final owner must answer.

![The hostel agent passes a refund question to the fees agent which passes it to the scholarship agent. The scholarship agent tries to pass it back to hostel. A check asks whether hostel is already on the path. If yes the help desk agent answers. With no guard the loop continues](../images/aad-preventing-infinite-handoffs/overview.png)

*A circle of three is invisible to a guard that only looks one step back.*

This lesson covers the kinds of handoff loop and the guards that stop each one. It also covers how to find loops before users meet them. A Python example then sends one question through three guards and counts the handoffs.

---

## 1. Understanding Handoff Loops

These words describe loops and the guards against them.

- **Handoff loop:** A task that moves between agents without ever being answered.
- **Ping pong:** A loop between two agents.
- **Cycle:** A loop through three or more agents.
- **Path:** The list of agents a task has visited.
- **TTL:** Time to live. A count of hops that goes down with each handoff.
- **Progress check:** A test that the task changed between hops.
- **Depth limit:** The most levels of one helper calling another helper that a task may go down.
- **Final owner:** The agent or person that answers when a guard trips.

> 💡 **Think of It Like This**
> 
> Think of a file in a government office in Dharwad. Each desk that handles it signs on the cover. If the file comes back to a desk that has already signed it the section officer takes it up himself.
> 
> The cover also shows how many desks the file has crossed. After a set number it goes straight to the officer whatever the desks think.
> 
> **The signatures on the cover are the path and the count of desks is the TTL. The section officer is the final owner.**

---

## 2. A Real Story: The Question That Circled All Night

Dharwad is a university town in north Karnataka. Thousands of students write to college help desks about fees and hostels and scholarships.

### 2.1 The Setup

A university in Dharwad answered student questions with a hostel agent and a fees agent and a scholarship agent. Deputy registrar Basavaraj Hiremath wanted each topic handled by its own agent. Developer Megha Kattimani let any agent hand a question to another. A guard blocked handing a question straight back to the agent it came from.

### 2.2 What Went Wrong

At 9 PM a student asked whether her hostel fee could be refunded if her scholarship was approved late. The hostel agent saw refund and passed it to fees. The fees agent saw scholarship and passed it to the scholarship agent. That agent saw hostel and passed it to the hostel agent. No handoff went straight back so the guard never fired.

The question circled 140 times overnight. The model bill for that one question was higher than a normal day's bill for all students. She got no reply until a staff member found the loop the next afternoon.

![A refund question at 9 PM is passed 140 times by three agents. The overnight bill for one question is high and there is no reply until the next afternoon](../images/aad-preventing-infinite-handoffs/all-night.png)

*The guard looked one step back. The loop went three steps round.*

### 2.3 Guards That Travel With the Task

Megha moved the guards into the task itself.

> 💡 **Step by Step**
> 
> - Every task carried the list of agents that had handled it.
> - A handoff to an agent already on that list was refused.
> - Every task also carried a TTL of six hops.
> - When a guard tripped a help desk agent with access to all three topics answered.
> - Any path longer than three agents raised an alert for Basavaraj's team.

---

## 3. Kinds of Loops

Each kind of loop needs a guard that can see it.

| Loop | Example | Guard That Catches It |
|---|---|---|
| Ping pong | Sales to service and back | No instant return |
| Cycle | Hostel to fees to scholarship to hostel | Path check |
| Deep delegation | Each helper calls another helper | Depth limit |
| No progress | Agents pass the task with nothing added | Progress check |
| Any of these | A loop no rule foresaw | TTL |

> **Golden Rule**
> 
> Carry the handoff path with every task and refuse any handoff to an agent already on it.

---

## 4. Guards That Stop Loops

Use more than one guard. Each covers a gap the others leave.

![Every handed off task carries the path of agents so far and the hops left in its TTL. It also gets a progress check on its state and has a final owner](../images/aad-preventing-infinite-handoffs/guards.png)

*The guards travel inside the task so no agent can forget them.*

- **Path check:** Refuse a handoff to an agent already on the path.
- **TTL:** Lower the count with each hop and stop at zero.
- **Progress check:** Compare a short fingerprint of the task state. No change over two hops means no progress.
- **Final owner:** A general agent or a person who must answer and may not hand off.
- **Allow planned returns:** Some flows come back on purpose such as a worker returning a result to its supervisor. Exempt the supervisor from the path check or allow one revisit per agent and pair it with the progress check.
- **Clear ownership for mixed questions:** Decide which agent owns questions that touch two topics.
- **Set the framework limit too:** LangGraph stops a run after `recursion_limit` steps and raises `GraphRecursionError`. Recent versions set a very high default so pass your own value in the run config. The OpenAI Agents SDK has a similar `max_turns` setting on each run. These are a last stop and not a replacement for the guards above.

The progress check is the least obvious guard so here is a small version. It hashes the task state after each hop. If three hops in a row leave the same hash nobody has added anything and the task stops. Only standard library modules are used.

```python
import hashlib
import json


def fingerprint(state):
    text = json.dumps(state, sort_keys=True)
    return hashlib.sha256(text.encode()).hexdigest()[:8]


state = {"question": "Can I get my hostel fee refunded if my scholarship is approved late?", "facts": []}
hops = [
    ("hostel agent", None),
    ("fees agent", "hostel fee refunds close 30 days after payment"),
    ("scholarship agent", None),
    ("hostel agent", None),
]
history = []
for agent, fact in hops:
    if fact:
        state["facts"].append(fact)
    history.append(fingerprint(state))
    stalled = len(history) >= 3 and history[-1] == history[-2] == history[-3]
    print(f"{agent:<18} {history[-1]}  {'no progress so stop' if stalled else 'continue'}")
    if stalled:
        break

```

Running it prints this.

```text
hostel agent       b1d3cdba  continue
fees agent         0138eab1  continue
scholarship agent  0138eab1  continue
hostel agent       0138eab1  no progress so stop
```

The fees agent added a fact so the hash changed and the task went on. The next two agents added nothing so the hash stayed the same and the check stopped the loop. Hash only the fields that matter such as facts found and the draft answer. A timestamp inside the state would change the hash on every hop and hide a real loop.

---

## 5. Finding Loops Before Users Do

Loops are cheaper to find in testing than in production.

- **Draw the routing rules:** Treat each handoff rule as an arrow and look for cycles as in **Managing Agent Dependencies**.
- **Test mixed questions:** Questions that mention two or three topics are the usual trigger.
- **Log every path:** Store the path with each answer.
- **Alert on long paths:** A path longer than normal is an early sign of a loop.

---

## 6. Stop a Handoff Loop in Python

This example routes one mixed question through three agents whose rules form a circle. It tries three guards. First the instant return guard from **Agent Handoffs**. Then a path check and last a TTL of six hops. The routing is a scripted stand in for LLM decisions.

### 6.1 The Full Code

The code needs only Python 3.9 or newer. CAP only stops the first run so the example finishes.

```python
CAP = 12
TTL = 6
QUESTION = "Can I get my hostel fee refunded if my scholarship is approved late?"
LAST_RESORT = "help desk agent"


def llm_route(agent, text):
    t = text.lower()
    if agent == "hostel agent" and "refund" in t:
        return "fees agent"
    if agent == "fees agent" and "scholarship" in t:
        return "scholarship agent"
    if agent == "scholarship agent" and "hostel" in t:
        return "hostel agent"
    return agent


def run(guard):
    agent, path, log = "hostel agent", ["hostel agent"], []
    for hop in range(1, CAP + 1):
        target = llm_route(agent, QUESTION)
        if target == agent:
            log.append(f"{agent} answers")
            return log
        if guard == "no instant return" and len(path) > 1 and target == path[-2]:
            log.append(f"hop {hop}: blocked return to {target}")
            return log
        if guard == "path check" and target in path:
            log.append(f"hop {hop}: {target} already handled this question so {LAST_RESORT} answers")
            return log
        if guard == "ttl" and hop > TTL:
            log.append(f"hop {hop}: TTL of {TTL} used up so {LAST_RESORT} answers")
            return log
        log.append(f"hop {hop}: {agent} -> {target}")
        path.append(target)
        agent = target
    log.append(f"still passing after {CAP} hops with no answer")
    return log


def short(log):
    return log if len(log) <= 6 else log[:4] + ["..."] + log[-2:]


for guard in ["no instant return", "path check", "ttl"]:
    log = run(guard)
    handoffs = sum("->" in line for line in log)
    print(f"== {guard} ({handoffs} handoffs)")
    for line in short(log):
        print(f"  {line}")
    print()
```

### 6.2 What You Will See

Save the file as handoff_loops.py and run `python handoff_loops.py`.

```text
== no instant return (12 handoffs)
  hop 1: hostel agent -> fees agent
  hop 2: fees agent -> scholarship agent
  hop 3: scholarship agent -> hostel agent
  hop 4: hostel agent -> fees agent
  ...
  hop 12: scholarship agent -> hostel agent
  still passing after 12 hops with no answer

== path check (2 handoffs)
  hop 1: hostel agent -> fees agent
  hop 2: fees agent -> scholarship agent
  hop 3: hostel agent already handled this question so help desk agent answers

== ttl (6 handoffs)
  hop 1: hostel agent -> fees agent
  hop 2: fees agent -> scholarship agent
  hop 3: scholarship agent -> hostel agent
  hop 4: hostel agent -> fees agent
  ...
  hop 6: scholarship agent -> hostel agent
  hop 7: TTL of 6 used up so help desk agent answers
```

### 6.3 How the Code Works

1. **llm_route.** The stand in routing rules. Each agent passes the question to the next one in a circle.
2. **run.** Follows handoffs and applies one guard.
3. **The no instant return guard.** Blocks only a handoff back to the previous agent.
4. **The path check.** Blocks a handoff to any agent already visited.
5. **The TTL.** Stops after six handoffs whatever the route.

Look at the first run. The instant return guard never fired and the question was still moving after twelve hops. But the path check stopped it at the third hop because hostel had already seen it. The TTL let it go round twice before the help desk agent answered.

### 6.4 Try These Changes Yourself

1. Add a fourth agent to the circle and see which guards still work.
2. Combine the path check and the TTL and print which one trips first.
3. Change the scholarship agent to answer questions about refunds and see the loop disappear.

---

## 7. Common Mistakes

Loop guards fail when they look at too little.

### 7.1 Mistakes Teams Make

- Guarding only against instant returns.
- Keeping the path in one agent's memory instead of the task.
- Having no TTL as a final stop.
- Having no agent that must answer.
- Never testing questions that touch several topics.
- Not logging the path of each task.

> **Golden Rule**
> 
> Give every system a final owner that cannot hand off. Loops end only when someone must answer.

---

## 8. Interview Questions

These questions check whether you can stop handoff loops.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is an instant return guard not enough? | It cannot see cycles of three or more agents. |
| What is a path check? | Refusing to pass the task to an agent it has already visited. |
| What is a TTL for a task? | A hop count that ends the handoffs when it reaches zero. |
| What is a progress check? | A test that the task state changes between hops. |
| What is a final owner? | An agent or person that answers and cannot hand off. |
| How can you find loops before release? | Draw handoff rules as a graph and test mixed questions. |
| Can a path check be too strict? | Yes. A worker returning results to its supervisor is a planned return. Exempt it or allow one revisit with a progress check. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Loops can be two agents or a circle of many.
- Carry the path and a TTL inside the task.
- Check that the task makes progress.
- Name a final owner.
- Find loops in the routing rules before release.

### 9.2 What Comes Next

Loops are one way to burn time and money. The next lesson **Limiting Agent Execution Budgets** puts firm limits on both.

