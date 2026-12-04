# Managing Agent Dependencies

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-managing-agent-dependencies

Some agents need the result of another agent before they can start. A dye schedule needs an approved shade and a shade needs a lab sample. A sample needs a recipe. When these links live only in the order someone typed a list they break quietly. A new step goes in the wrong place or an earlier step fails and later steps run anyway. **Managing agent dependencies** means writing each link down as data and letting code work out the order. Independent tasks run together in waves. A task whose input is missing is blocked instead of running on a guess.

![A dependency graph. Fabric check leads to dye recipe then lab sample then buyer approval then dye schedule. Effluent check also leads to dye schedule. Packing stands alone](../images/aad-managing-agent-dependencies/overview.png)

*Arrows say what must finish first. Everything else can run at the same time.*

This lesson covers dependency graphs and running them in waves. It also covers what to do when a task is not finished and how to check the graph itself. A Python example then runs a fabric order from a fixed list and from a graph.

---

## 1. Understanding Dependencies

These words describe how tasks rely on each other.

- **Dependency:** A task that must finish before another can start.
- **Dependency graph:** All tasks with arrows from each task to the tasks that need it.
- **Wave:** A group of tasks that are all ready so they can run together.
- **Blocked task:** A task that cannot run because something it needs did not finish.
- **Cycle:** Tasks that each wait for the other so none can ever start.
- **Critical path:** The longest chain of dependencies which sets the shortest possible finish time.

> 💡 **Think of It Like This**
> 
> Think of a family in Pali planning a wedding. The cards cannot be printed until the date is fixed. And the date cannot be fixed until the priest names an auspicious day. The tent and the cook can be booked once the date is known.
> 
> Meanwhile one cousin buys the clothes and another books the band because neither depends on the date. Nobody prints cards on a guessed date.
> 
> **The chain from priest to date to cards is a dependency path. The cousins working at once form a wave. Waiting instead of printing on a guessed date is a blocked task.**

---

## 2. A Real Story: The Shade Nobody Approved

Pali in Rajasthan is a centre for textile dyeing and printing. Buyers across India order printed cotton from its processing houses.

### 2.1 The Setup

A textile processing house in Pali planned orders with a set of agents. Owner Kailash Jain wanted each order planned within a day. Developer Neha Chhajed listed the agents in the order she thought they should run. The list had fabric check then dye recipe and dye schedule before lab sample and buyer approval.

### 2.2 What Went Wrong

A buyer from Jaipur ordered 4,000 metres of indigo printed cotton. The dye schedule agent ran third and booked the dyeing machines. The lab sample went to the buyer later that day and his approval was still pending.

The machines ran on schedule. When the buyer saw the sample he asked for a darker shade. All 4,000 metres were already dyed and the house lost about Rs 3.2 lakh on re-dyeing and lower prices.

![A fixed list order lets the dye schedule run before the sample. 4,000 metres are dyed and the buyer rejects the shade](../images/aad-managing-agent-dependencies/wrong-shade.png)

*The link from approval to schedule existed only in people's heads.*

### 2.3 Writing the Dependencies Down

Neha replaced the list with a graph.

> 💡 **Step by Step**
> 
> - Each task listed the tasks it needed such as dye schedule needing buyer approval and effluent check.
> - Code built the order from those lists and grouped ready tasks into waves.
> - Tasks in the same wave ran together.
> - A task whose dependency was not done was marked blocked and did not run.
> - Code checked the graph for loops whenever a task was added.

---

## 3. Running a Graph in Waves

A graph tells you the order without anyone typing it.

![Wave 1 runs fabric check and effluent check and packing. Dye recipe runs in wave 2 and lab sample in wave 3. Wave 4 has buyer approval still pending so wave 5 has dye schedule blocked](../images/aad-managing-agent-dependencies/waves.png)

*Each wave starts when everything it needs is done.*

- **Find ready tasks:** Tasks with no unfinished dependencies form the next wave.
- **Run a wave together:** Use the parallel methods from **Parallel Agent Execution**.
- **Pass outputs forward:** Each task receives the results of the tasks it needs.
- **Watch the critical path:** Speeding up a task on the longest chain shortens the whole job.

---

## 4. When a Task Is Not Done

Real tasks fail or wait for people. The graph must handle that.

| Situation | What to Do |
|---|---|
| A required dependency failed | Block the tasks that need it and report why |
| A dependency is waiting for a person | Pause its dependents and resume when it is done |
| An optional dependency failed | Run the task without it and note the gap |
| An input changed later | Rerun only the tasks downstream of the change |

Mark each dependency as required or optional. Most are required. Optional ones such as a nice to have price check should never block the whole job.

> **Golden Rule**
> 
> Block a task whose required input is missing. A task that runs on a guessed input can cost more than one that waits.

---

## 5. Checking the Graph

The graph is code and needs its own checks.

- **Find cycles:** A loop means no task in it can ever start. Refuse the change.
- **Find unknown tasks:** Every dependency must name a real task.
- **Keep it in code:** A model can propose tasks but the links between them belong in data that code checks.
- **Show it:** Draw the graph in the run log so people can see why a task waited.

You do not have to write the wave logic yourself. Python's standard library has `graphlib.TopologicalSorter`. It takes the same task to dependencies mapping and hands out ready tasks with `get_ready`. You report finished tasks with `done`. It raises `CycleError` with the loop it found when the graph cannot be ordered.

```python
from graphlib import CycleError, TopologicalSorter

NEEDS = {
    "fabric_check": [],
    "effluent_check": [],
    "packing": [],
    "dye_recipe": ["fabric_check"],
    "lab_sample": ["dye_recipe"],
    "buyer_approval": ["lab_sample"],
    "dye_schedule": ["buyer_approval", "effluent_check"],
}

sorter = TopologicalSorter(NEEDS)
sorter.prepare()
wave = 1
while sorter.is_active():
    ready = sorted(sorter.get_ready())
    print(f"wave {wave}: {ready}")
    sorter.done(*ready)
    wave += 1

bad = dict(NEEDS, lab_sample=["dye_recipe", "dye_schedule"])
try:
    TopologicalSorter(bad).prepare()
except CycleError as error:
    print("cycle:", " -> ".join(error.args[1]))

```

Output:

```text
wave 1: ['effluent_check', 'fabric_check', 'packing']
wave 2: ['dye_recipe']
wave 3: ['lab_sample']
wave 4: ['buyer_approval']
wave 5: ['dye_schedule']
cycle: lab_sample -> buyer_approval -> dye_schedule -> lab_sample

```

Frameworks offer the same idea. In LangGraph `add_edge(["buyer_approval", "effluent_check"], "dye_schedule")` makes the dye schedule node wait until both nodes have finished. Nodes with no path between them in the same step run in parallel. The checks above still matter because a framework will run whatever links you give it.

---

## 6. Run Dependencies in Python

This example plans one fabric order two ways. First in the order a developer typed and then from a dependency graph run in waves. Buyer approval is still pending. Last it adds a bad link and shows the cycle check.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
NEEDS = {
    "fabric_check": [],
    "effluent_check": [],
    "packing": [],
    "dye_recipe": ["fabric_check"],
    "lab_sample": ["dye_recipe"],
    "buyer_approval": ["lab_sample"],
    "dye_schedule": ["buyer_approval", "effluent_check"],
}
OUTCOME = {"buyer_approval": "pending"}
WRITTEN_ORDER = ["fabric_check", "dye_recipe", "dye_schedule", "lab_sample", "buyer_approval", "effluent_check", "packing"]


def run_agent(task):
    return OUTCOME.get(task, "done")


def fixed_order():
    log = []
    for task in WRITTEN_ORDER:
        log.append(f"{task:<15} {run_agent(task)}")
    return log


def waves(needs):
    left, order = dict(needs), []
    while left:
        ready = sorted(t for t, deps in left.items() if all(d not in left for d in deps))
        if not ready:
            raise ValueError(f"cycle among {', '.join(sorted(left))}")
        order.append(ready)
        for t in ready:
            del left[t]
    return order


def run_graph(needs):
    status, log = {}, []
    for number, wave in enumerate(waves(needs), 1):
        for task in wave:
            blocked = [d for d in needs[task] if status.get(d) != "done"]
            if blocked:
                status[task] = "blocked"
                log.append(f"wave {number}  {task:<15} blocked by {', '.join(blocked)}")
            else:
                status[task] = run_agent(task)
                log.append(f"wave {number}  {task:<15} {status[task]}")
    return log


print("== fixed order as written")
for line in fixed_order():
    print(f"  {line}")
print("  dye_schedule ran before the lab sample existed")
print()
print("== dependency graph")
for line in run_graph(NEEDS):
    print(f"  {line}")
print()
bad = dict(NEEDS, lab_sample=["dye_recipe", "dye_schedule"])
try:
    waves(bad)
except ValueError as e:
    print(f"== graph check after a bad change: {e}")
```

### 6.2 What You Will See

Save the file as dye_dependencies.py and run `python dye_dependencies.py`.

```text
== fixed order as written
  fabric_check    done
  dye_recipe      done
  dye_schedule    done
  lab_sample      done
  buyer_approval  pending
  effluent_check  done
  packing         done
  dye_schedule ran before the lab sample existed

== dependency graph
  wave 1  effluent_check  done
  wave 1  fabric_check    done
  wave 1  packing         done
  wave 2  dye_recipe      done
  wave 3  lab_sample      done
  wave 4  buyer_approval  pending
  wave 5  dye_schedule    blocked by buyer_approval

== graph check after a bad change: cycle among buyer_approval, dye_schedule, lab_sample
```

### 6.3 How the Code Works

1. **NEEDS.** Each task and the tasks it depends on.
2. **WRITTEN_ORDER.** The typed list that put dye schedule too early.
3. **waves.** Repeatedly takes the tasks whose dependencies are done. If none are ready a cycle exists.
4. **run_graph.** Runs each wave and blocks any task whose dependencies are not done.
5. **The bad change.** Makes lab sample need dye schedule which closes a loop.

Look at the two runs. The typed order ran dye schedule third with no sample. But the graph ran three tasks together in wave 1 and blocked dye schedule because buyer approval was pending. The last line shows the check refusing a change that would create a loop.

### 6.4 Try These Changes Yourself

1. Change buyer_approval to done and see dye schedule run in wave 5.
2. Make effluent_check fail and see which tasks are blocked.
3. Add a printing task that needs dye_schedule and see which wave it lands in.

---

## 7. Common Mistakes

Dependency mistakes show up as tasks that ran too early.

### 7.1 Mistakes Teams Make

- Keeping the order in a typed list instead of a graph.
- Running later tasks after an earlier one failed.
- Treating every dependency as required.
- Rerunning the whole job when one input changes.
- Adding links without checking for cycles.
- Letting a model decide the order with no check in code.

> **Golden Rule**
> 
> Write every dependency in code and let the graph decide the order. A typed list breaks the first time someone inserts a step.

---

## 8. Interview Questions

These questions check whether you can order agent tasks safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a dependency graph? | Tasks with arrows showing which must finish before which. |
| What is a wave? | Tasks whose dependencies are all done so they run together. |
| What should happen to a task with a failed dependency? | It is blocked and the reason is reported. |
| How do you find a cycle? | When no remaining task is ready the rest form a loop. |
| What is the critical path? | The longest chain which sets the shortest finish time. |
| What happens when one input changes? | Rerun only the tasks downstream of it. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Write dependencies as data and build a graph.
- Run ready tasks together in waves.
- Block tasks whose required inputs are missing.
- Check the graph for cycles and unknown tasks.
- Rerun only what a change affects.

### 9.2 What Comes Next

Tasks in a graph pass results to each other. The next lesson **Shared Context Management** covers what context each agent should see.

