# Graph-Based Orchestration

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-graph-based-orchestration

A workflow with a few steps can be written as a list. As it grows the list gets hard to keep right. Some steps can run together and some must wait for others. A new step must go in exactly the right place. **Graph based orchestration** describes the workflow as nodes and the dependencies between them. Each node names the nodes it needs. Code then works out a safe order and runs independent nodes side by side.

![A graph run in four levels. Level 1 fetches gas readings and the accident log and equipment checks and dust readings. The second level has four summaries by the LLM and the safety score in code. Next comes the draft report by the LLM. Last is the safety officer review](../images/aad-graph-based-orchestration/overview.png)

*Code groups the nodes into levels from their dependencies. Everything in one level can run at the same time.*

The lessons **Nodes, Edges and State Graphs** and **Conditional Routing and Cycles** in **Agent Frameworks** showed how LangGraph builds graphs. This lesson covers ideas that hold in any graph engine. You will learn how to check a graph before it runs and how levels are found. You will also see how to rerun only the part that failed.

---

## 1. Understanding Graph-Based Orchestration

These words describe a workflow written as a graph.

- **Node:** One step in the workflow. It can be an LLM call or a tool or code or a person.
- **Dependency:** A node that must finish before another node can start.
- **Directed acyclic graph:** A graph where edges have a direction and no path leads back to where it started. Most report and data workflows are this shape.
- **Topological order:** An order of nodes where every node comes after all the nodes it needs.
- **Level:** A group of nodes whose dependencies are all finished. They can run together.
- **Cycle:** A path that leads back to an earlier node. Agent loops are cycles and need a limit.
- **Downstream nodes:** Every node that depends on a given node directly or through others.

> 💡 **Think of It Like This**
> 
> Think of a passenger train being made ready in the Asansol yard. The coaches are washed and the water tanks are filled and the pantry is loaded. These jobs happen at the same time because none needs the others.
> 
> The brake test must wait until all coaches are coupled. The train can leave only after the brake test is signed. If the water filling fails the staff refill the tanks. Nobody washes the coaches again.
> 
> **Each job is a node. The rule that the brake test waits for coupling is a dependency. Refilling only the tanks is a rerun of the failed node.**

---

## 2. A Real Story: Last Month's Dust Numbers

The coalfield around Asansol and Raniganj is one of the oldest in India. Every mine sends a monthly safety report built from gas readings and accident records and equipment checks.

### 2.1 The Setup

A mining company's area office near Asansol built its monthly safety report with a script of fourteen steps. Some steps fetched data from different systems. LLM steps summarised each part and code worked out a safety score. A final LLM step drafted the report for safety officer Subrata Ghosh to review.

### 2.2 What Went Wrong

When dust monitoring became part of the report a developer added two steps to the script. One fetched dust readings and one summarised them. The summary step was placed above the fetch step by mistake. It read the dust file left over from the month before. The report showed lower dust levels than the mine really had. Subrata noticed only because one mine had new drilling work that should have raised the numbers.

The script had a second problem. Whenever the equipment system was down the whole script failed and started again from the first step. Each full run took about two hours.

![Comparison of two builds. The hand ordered script ran the dust summary before the dust readings were fetched and used last month's numbers and restarted all fourteen steps when one source failed with each run taking two hours. The dependency graph stopped the dust summary from starting before its readings and caught missing steps and loops before running and ran independent steps in levels and reran only the steps that needed a failed source](../images/aad-graph-based-orchestration/script-vs-graph.png)

*The steps did not change. Declaring what each one needed let code work out a safe and fast order.*

### 2.3 Moving to a Graph

Developer Ankita Mondal turned the script into a graph over a week.

> 💡 **Step by Step**
> 
> - Each step became a node that names the nodes it needs. The dust summary names the dust readings.
> - Code checks the graph before every run. It looks for names that do not exist and for loops.
> - Code groups the nodes into levels. The four data fetches run together and so do the summaries.
> - Every finished node saves its result for the month.
> - When a node fails only that node and the nodes downstream of it are run again. Saved results are reused.

---

## 3. From Order to Dependencies

In a list the order is written by hand. In a graph each node states what it needs and the order is worked out.

| Question | Hand Ordered List | Dependency Graph |
|---|---|---|
| Where does a new step go? | Wherever the developer types it | After the nodes it names as needs |
| Which steps can run together? | None unless someone plans it | All nodes in the same level |
| What reruns after a failure? | Usually everything | Only the failed node and its downstream nodes |
| Can a step read data that is not ready? | Yes if it is placed too early | No because it waits for its needs |

The same graph also documents the workflow. Anyone can see that the draft report needs four summaries and the score.

> **Golden Rule**
> 
> Make every node name the inputs it needs. A step that reads data it never declared is a step that can run too early.

---

## 4. Checking the Graph Before It Runs

A graph is data. Data can be checked before anything runs. Checks like these belong in the test suite.

- **Missing nodes:** A node needs a name that does not exist. In the code a typo of dust reading for dust readings is caught.
- **Cycles:** A path leads back to itself. In a report graph that is a mistake. In an agent graph a cycle is allowed only with a step limit.
- **Unreachable nodes:** A node that nothing leads to and that is not a starting node never runs.
- **Dead ends:** A node whose result no later node uses may be left over from an old version.

Agent loops from **Conditional Routing and Cycles** are planned cycles. Each one needs a limit written next to it so the check can tell a planned loop from an accident.

---

## 5. Running in Levels

Once the graph is checked code finds the levels. Level one holds every node with no needs. Each next level holds the nodes whose needs are all in earlier levels.

- **Time:** A level takes as long as its slowest node. In the code the graph needs 65 minutes against 117 minutes one after another.
- **Caps:** A level with fifty nodes still needs a limit on calls in flight as covered in **Parallel Workflow Pattern**.
- **Failures:** When a node fails its downstream nodes wait. Nodes on other branches carry on.
- **People:** A human review is a node too. It simply takes longer and often sits at the end.

You rarely need to write the level finder yourself in production. Python has `graphlib.TopologicalSorter` in its standard library since Python 3.9. Its `get_ready()` and `done()` methods hand out nodes as soon as their needs finish. It raises `CycleError` when it finds a loop. Data tools such as Airflow and Dagster and Prefect describe pipelines the same way as a graph of tasks with dependencies. LangGraph adds shared state and planned cycles on top of the same idea.

---

## 6. Rerunning Only What Failed

Saved results turn a failure into a small rerun instead of a full restart.

![A rerun after a failure. Equipment checks failed so equipment summary and safety score and draft report and officer review are run again. Gas readings and accident log and dust readings with their summaries are reused from the first run](../images/aad-graph-based-orchestration/rerun.png)

*The failed node and its downstream nodes run again. Everything else is reused.*

Saved results need care.

- **Key by inputs:** Save each result with the node name and its inputs such as the month and the mine.
- **Clear downstream results:** When a node runs again every result downstream of it must be thrown away and rebuilt.
- **Know when results expire:** A gas reading for last month should never be reused for this month.

Saving state for long workflows is covered fully in **Workflow State Persistence** later in this module.

---

## 7. Build a Small Graph Runner in Python

This example checks a broken copy of the safety report graph and then the real one. It runs the graph in levels with one data source down on the first run. The second run repeats only what failed.

### 7.1 The Full Code

The code needs only Python 3.9 or newer. Times are in minutes and are only added up so the program finishes at once.

```python
GRAPH = {
    "gas_readings": [],
    "accident_log": [],
    "equipment_checks": [],
    "dust_readings": [],
    "gas_summary": ["gas_readings"],
    "accident_summary": ["accident_log"],
    "equipment_summary": ["equipment_checks"],
    "dust_summary": ["dust_readings"],
    "safety_score": ["gas_readings", "accident_log", "equipment_checks", "dust_readings"],
    "draft_report": ["gas_summary", "accident_summary", "equipment_summary", "dust_summary", "safety_score"],
    "officer_review": ["draft_report"],
}
MINUTES = {"gas_readings": 20, "accident_log": 5, "equipment_checks": 25, "dust_readings": 15,
           "gas_summary": 4, "accident_summary": 3, "equipment_summary": 4, "dust_summary": 3,
           "safety_score": 2, "draft_report": 6, "officer_review": 30}
DOWN_ON_FIRST_RUN = {"equipment_checks"}


def validate(graph):
    problems = [f"{n} needs {d} which does not exist" for n, deps in graph.items() for d in deps if d not in graph]
    state = {}

    def visit(n, path):
        if state.get(n) == "open":
            problems.append("cycle " + " > ".join(path + [n]))
            return
        if state.get(n) == "done" or n not in graph:
            return
        state[n] = "open"
        for d in graph[n]:
            visit(d, path + [n])
        state[n] = "done"

    for n in graph:
        visit(n, [])
    return problems


def levels(graph):
    left, done, out = dict(graph), set(), []
    while left:
        ready = sorted(n for n, deps in left.items() if all(d in done for d in deps))
        if not ready:
            raise ValueError(f"cycle or missing need among {sorted(left)}")
        out.append(ready)
        done.update(ready)
        for n in ready:
            del left[n]
    return out


def downstream(graph, node):
    found = {node}
    changed = True
    while changed:
        changed = False
        for n, deps in graph.items():
            if n not in found and any(d in found for d in deps):
                found.add(n)
                changed = True
    return found


def run(graph, saved, attempt):
    elapsed, failed = 0, set()
    for i, level in enumerate(levels(graph), 1):
        todo = [n for n in level if n not in saved and not any(d in failed for d in graph[n])]
        skipped = [n for n in level if n not in saved and n not in todo]
        for n in todo:
            if attempt == 1 and n in DOWN_ON_FIRST_RUN:
                failed.add(n)
            else:
                saved[n] = f"{n} done"
        failed.update(skipped)
        spent = max([MINUTES[n] for n in todo], default=0)
        elapsed += spent
        ran = ", ".join(n for n in todo if n in saved) or "nothing new"
        print(f"  level {i}  {spent:>2} min  ran {ran}")
        if skipped or failed & set(todo):
            print(f"           failed {', '.join(sorted(failed & set(todo))) or 'none'}  waiting {', '.join(skipped) or 'none'}")
    return elapsed, failed


broken = dict(GRAPH, dust_summary=["dust_reading"], draft_report=GRAPH["draft_report"] + ["officer_review"])
print("Checking a broken graph")
for p in validate(broken):
    print(f"  {p}")
print()

print("Checking the real graph")
print(f"  problems {validate(GRAPH) or 'none'}")
print(f"  one after another {sum(MINUTES.values())} min")
print()

saved = {}
print("Run 1")
t1, failed = run(GRAPH, saved, attempt=1)
print(f"  took {t1} min  saved {len(saved)} results  not finished {len(failed)}")
print()
print("Run 2 reruns only the failed node and what depends on it")
print(f"  to rerun {', '.join(sorted(downstream(GRAPH, 'equipment_checks')))}")
t2, failed = run(GRAPH, saved, attempt=2)
print(f"  took {t2} min  saved {len(saved)} results  not finished {len(failed)}")
```

### 7.2 What You Will See

Save the file as `graph_runner.py` and run `python graph_runner.py`.

```text
Checking a broken graph
  dust_summary needs dust_reading which does not exist
  cycle draft_report > officer_review > draft_report

Checking the real graph
  problems none
  one after another 117 min

Run 1
  level 1  25 min  ran accident_log, dust_readings, gas_readings
           failed equipment_checks  waiting none
  level 2   4 min  ran accident_summary, dust_summary, gas_summary
           failed none  waiting equipment_summary, safety_score
  level 3   0 min  ran nothing new
           failed none  waiting draft_report
  level 4   0 min  ran nothing new
           failed none  waiting officer_review
  took 29 min  saved 6 results  not finished 5

Run 2 reruns only the failed node and what depends on it
  to rerun draft_report, equipment_checks, equipment_summary, officer_review, safety_score
  level 1  25 min  ran equipment_checks
  level 2   4 min  ran equipment_summary, safety_score
  level 3   6 min  ran draft_report
  level 4  30 min  ran officer_review
  took 65 min  saved 11 results  not finished 0
```

### 7.3 How the Code Works

1. **GRAPH.** Each node lists the nodes it needs. Nothing else defines the order.
2. **validate.** Finds needs that do not exist and walks every path to find cycles.
3. **levels.** Repeatedly picks every node whose needs are done. Each pick is one level. If nothing is ready it stops with an error instead of looping forever.
4. **downstream.** Finds every node that depends on a given node directly or through others.
5. **run.** Runs each level and skips nodes that are saved or whose needs failed. Its time is that of the slowest node it ran.

Look at the two runs. The first run saved six results and stopped five nodes that needed the equipment checks. The second run did only those five and reused the rest.

### 7.4 Try These Changes Yourself

1. Add a ventilation readings node and a ventilation summary and make the draft report need it.
2. Make the gas summary also need the dust readings and see how the levels change.
3. Add a check that reports any node that no other node uses and that is not the final review.

---

## 8. Common Mistakes

Graphs remove whole kinds of bugs. They also bring a few new ones.

### 8.1 Mistakes Teams Make

- Letting a node read data it did not declare as a need.
- Running the graph without checking it first.
- Allowing agent loops in a graph with no step limit.
- Reusing saved results after an upstream node was run again.
- Restarting the whole graph after one node fails.
- Drawing the graph once and letting the drawing drift away from the code.

> **Golden Rule**
> 
> Draw the diagram from the graph definition itself. A picture made by hand will drift away from the real workflow within weeks.

---

## 9. Interview Questions

These questions check whether you can orchestrate a workflow as a graph.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a node declare in a dependency graph? | The other nodes it needs before it can start. |
| What is a topological order? | An order where each node comes after everything it needs. |
| What is a level? | A group of nodes whose needs are all finished so they can run together. |
| When is a cycle acceptable? | In agent loops with a step limit. In report workflows it is a bug. |
| What reruns after one node fails? | That node and every node downstream of it. |
| What should a graph check look for? | Missing names and cycles and nodes that never run or are never used. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Each node names what it needs and code works out the order.
- Check the graph for missing names and cycles before running it.
- Nodes in the same level run together and the slowest one sets its time.
- After a failure rerun only the failed node and its downstream nodes.
- Agent loops are planned cycles and always need a limit.

### 10.2 What Comes Next

Some workflows should start when something happens instead of when someone calls them. The next lesson **Event-Driven Agent Workflows** shows how to build them.

