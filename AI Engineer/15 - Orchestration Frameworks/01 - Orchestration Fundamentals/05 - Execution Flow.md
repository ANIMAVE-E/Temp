# Execution Flow

*AI Engineer › Orchestration Frameworks › Orchestration Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/execution-flow

The previous lesson State Management covered how a workflow or agent keeps data as it moves between steps. This final lesson of Module 1 covers execution flow: the run time logic that decides which step runs now and which steps must wait and which can run together. Workflow vs Agent decided who picks the path. Execution flow is how that path actually runs.

![Steps ready to run within either a workflow or an agent execution flow being the actual mechanism moving work forward step by step every step genuinely starting and finishing in a real traceable order](../images/execution-flow/1785998147590-77272581.png)

*This is exactly what execution flow provides: the actual mechanism moving steps forward in a real traceable order.*

---

## 1. Introduction

### 1.1 What is it?

Execution flow is the order in which steps run at run time and the rules behind that order. It is driven by dependencies: a step can start only after the steps it needs have finished. Steps with no dependency between them can run at the same time. The part of a system that applies these rules is often called the scheduler or the flow engine or the runtime.

### 1.2 Why does it exist?

Every multi step system has an execution order even if nobody wrote it down. When the order lives only in the programmer's head bugs appear: a summary step runs before the chunks are ready or two steps write the same field at once. Making dependencies explicit lets an engine check the plan before running it and run independent steps in parallel and stop cleanly when something fails.

### 1.3 Why should you learn it?

Every orchestration framework you will use is an execution flow engine underneath. LangGraph runs nodes in steps called super-steps. Airflow and Prefect run tasks from a DAG. Temporal replays workflow history. When you understand dependencies and ready steps and failure rules you can read any of these frameworks quickly and debug them when steps run in the wrong order.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a wedding kitchen. The tandoor team cannot start rotis until the dough is ready. The dal and the paneer can cook at the same time on different stoves. Dessert can be made hours earlier. The head cook keeps a mental chart of what depends on what and starts each dish the moment its inputs are ready. That chart and the cook who follows it are the execution flow.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team built a document pipeline: load PDF then chunk then embed then build index then write report. Steps were started from separate scripts with sleep calls between them. On large files the embed step sometimes started before chunking had finished and the index silently missed pages. Moving the pipeline to an engine with explicit dependencies fixed the bug and also let the summary run in parallel with embedding which cut total time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> State Management from the previous lesson decides where data lives between steps. Execution flow decides when each step is allowed to read and write that data. Without clear execution rules even well designed state is read too early or overwritten by two steps at once.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dependency | A rule that one step must finish before another step starts |
| DAG | Directed acyclic graph: steps as nodes and dependencies as arrows with no cycles |
| Topological order | Any order of steps where every step comes after all its dependencies |
| Ready step | A step whose dependencies have all finished so it can start now |
| Super-step | One round in which all ready steps run and then their results are applied together. LangGraph uses this model |
| Failure policy | What happens to later steps when a step fails: stop everything or skip dependents or retry |

### 3.2 Fundamental principles

Execution flow rests on one simple rule: run a step only when everything it depends on has finished. From that rule three more follow. Steps with no path between them are independent and can run in parallel. A cycle in the dependencies means no valid order exists and must be rejected before running. When a step fails every step that depends on it cannot run and should be marked as skipped and not left waiting forever. Agents fit the same picture: the graph is built one step at a time as the model chooses actions but each tool call still waits for the model output it depends on.

![Workflow vs Agent covered in the previous lesson choosing the overall coordination style compared with Execution Flow being the actual mechanism moving steps forward within either chosen style](../images/execution-flow/1785998149630-313777265.png)

*This comparison shows exactly how execution flow provides the concrete runtime mechanism behind the design-level choice covered in the previous lesson.*

### 3.3 Important components

- A step list: the units of work such as an LLM call or a tool call or a data transform.
- A dependency map: for each step the steps it needs first.
- A scheduler: finds ready steps and starts them and marks them done.
- A status record: pending or running or done or failed or skipped for each step.
- A failure policy and a step limit so the flow always ends.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The engine checks the plan: every dependency exists and there are no cycles.
> - It finds all ready steps. At the start these are the steps with no dependencies.
> - It runs the ready steps and in parallel if they are independent.
> - When a step finishes the engine marks it done and new steps may become ready.
> - If a step fails the engine applies the failure policy. Usually its dependents are skipped while unrelated branches continue.
> - The flow ends when no steps are pending and the engine returns the outputs and the status of every step.

### 4.2 Internal processing

Inside the engine the plan is a graph. A counter per step tracks how many dependencies are still unfinished. When a step finishes the counters of the steps that depend on it go down by one. A step whose counter reaches zero joins the ready queue. This is Kahn's algorithm for topological sorting and Python's standard library graphlib module implements it with get_ready and done methods. LangGraph works in a similar spirit with super-steps: all nodes triggered in one round run and their state updates are applied together before the next round starts.

![A coordinated process begins with its first ready step execution flow determining exactly when each step actually starts and finishes checking if each step completes cleanly before the next dependent step begins the whole process moving forward predictably step by step if yes steps running out of order or overlapping incorrectly corrupting the overall result if no](../images/execution-flow/1785998151740-152764963.png)

*This flow is exactly the practical process behind moving work forward correctly step by step within a coordinated system.*

### 4.3 Data flow

Data follows the same arrows as the dependencies. Each step reads the outputs of the steps it depends on and writes its own output to the shared state. Reading only from dependencies keeps steps independent and makes parallel runs safe. When two parallel steps must write to the same field the engine needs a merge rule such as appending to a list. LangGraph calls these rules reducers and Module 2 uses them for fan-in and fan-out.

![Why execution flow matters as the concrete mechanism behind every coordination style including choosing between Workflow and Agent covered in the previous lesson still needing a real way to actually run giving a concrete traceable order to otherwise abstract coordination decisions and setting up Sequential Parallel and Conditional patterns all covered next in Module 2](../images/execution-flow/1785998153419-831062393.png)

*Recognizing these benefits together is exactly why execution flow completes this module as the concrete mechanism behind every coordination choice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the flow engine sits between the request and the steps. It loads the graph and validates it and pushes ready steps to workers and records the status of every step in a store. If a worker crashes the engine can see which steps finished and resume from there using the checkpoints you met in State Management. A tracing tool records start and end times for every step so you can see the real order later.

![A coordinated process entering the execution flow layer the flow engine tracking which steps are ready running or already complete dependent steps waiting correctly until their real prerequisites genuinely finish the full process completing in a correct traceable order every single time](../images/execution-flow/1785998155250-884443172.png)

*This end-to-end view is exactly how execution flow tracks and enforces the correct order of a coordinated process.*

### 5.2 Component interaction

- This completes Module 1 Orchestration Fundamentals: what orchestration is and why it is needed and workflow versus agent and state management and execution flow.
- The previous lesson State Management provides the data that this lesson's steps read and write.
- The next module covers Workflow Patterns starting with Sequential Workflow which is the simplest execution flow: one step after another.
- Parallel Workflow and Fan-In / Fan-Out in Module 2 build on the ready step and merge ideas from this lesson.

### 5.3 Scalability considerations

Execution flow scales by running more ready steps at once. The limit is usually not the engine but the services the steps call such as model rate limits. Use a worker pool with a fixed size and let ready steps wait in a queue instead of starting hundreds of model calls at once.

### 5.4 Where it fits in production

Use an explicit execution flow for any process with more than a few steps or any parallel steps or any steps that can fail independently. For two steps in a row a plain function call is enough.

---

## 6. Examples

### 6.1 Beginner example

Python's graphlib finds a valid order for a small RAG ingestion pipeline. Adding a dependency that creates a cycle makes the sorter raise CycleError which shows the loop.

```python
from graphlib import CycleError, TopologicalSorter

deps = {
    "chunk": {"load_pdf"},
    "embed": {"chunk"},
    "summarise": {"chunk"},
    "save_index": {"embed"},
    "report": {"save_index", "summarise"},
}
print("order:", list(TopologicalSorter(deps).static_order()))

deps["load_pdf"] = {"report"}
try:
    list(TopologicalSorter(deps).static_order())
except CycleError as error:
    print("cycle found:", " -> ".join(error.args[1]))
```

Running the file prints this output.

```text
order: ['load_pdf', 'chunk', 'embed', 'summarise', 'save_index', 'report']
cycle found: chunk -> embed -> save_index -> report -> load_pdf -> chunk
```

### 6.2 Intermediate example

The same sorter can drive parallel execution. Each wave contains every step whose dependencies are done. The waves run on a thread pool so independent steps overlap.

```python
import time
from concurrent.futures import ThreadPoolExecutor
from graphlib import TopologicalSorter

deps = {
    "fetch_resume": set(),
    "fetch_job_post": set(),
    "extract_skills": {"fetch_resume"},
    "extract_requirements": {"fetch_job_post"},
    "match_score": {"extract_skills", "extract_requirements"},
}


def run_step(name):
    time.sleep(0.2)
    return name


sorter = TopologicalSorter(deps)
sorter.prepare()
wave = 0
with ThreadPoolExecutor(max_workers=4) as pool:
    while sorter.is_active():
        ready = sorter.get_ready()
        wave += 1
        print(f"wave {wave}: {sorted(ready)}")
        for finished in pool.map(run_step, ready):
            sorter.done(finished)
print(f"{len(deps)} steps ran in {wave} waves: about {wave * 0.2:.1f} s instead of {len(deps) * 0.2:.1f} s one by one")
```

Running the file prints this output.

```text
wave 1: ['fetch_job_post', 'fetch_resume']
wave 2: ['extract_requirements', 'extract_skills']
wave 3: ['match_score']
5 steps ran in 3 waves: about 0.6 s instead of 1.0 s one by one
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Apache Airflow is widely used by data teams to run scheduled pipelines. Each pipeline is a DAG of tasks with explicit dependencies. The scheduler starts a task only when its upstream tasks have succeeded and marks downstream tasks as upstream_failed when an earlier task fails. Many teams now run LLM batch jobs such as nightly embedding refreshes this way.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation below is a small but complete flow engine for a support ticket pipeline. It rejects unknown dependencies and cycles before running. It passes each step only the outputs it depends on. When a step fails it skips the steps that depend on it while unrelated steps still finish.

```python
from graphlib import CycleError, TopologicalSorter


class FlowError(Exception):
    pass


def run_flow(steps, deps):
    missing = {d for need in deps.values() for d in need if d not in steps}
    if missing:
        raise FlowError(f"unknown dependencies: {sorted(missing)}")
    sorter = TopologicalSorter({name: deps.get(name, set()) for name in steps})
    try:
        sorter.prepare()
    except CycleError as error:
        raise FlowError("cycle: " + " -> ".join(error.args[1])) from None

    status, outputs = {}, {}
    while sorter.is_active():
        for name in sorted(sorter.get_ready()):
            needs = deps.get(name, set())
            if any(status[d] != "done" for d in needs):
                status[name] = "skipped"
            else:
                try:
                    outputs[name] = steps[name]({d: outputs[d] for d in needs})
                    status[name] = "done"
                except Exception as error:
                    status[name] = "failed"
                    outputs[name] = f"{type(error).__name__}: {error}"
            print(f"{name:<12} {status[name]}")
            sorter.done(name)
    return status, outputs


def fetch_ticket(inp):
    return "Customer says UPI payment debited but order not placed"


def classify(inp):
    return "payments"


def search_kb(inp):
    raise TimeoutError("knowledge base timed out")


def draft_reply(inp):
    return f"Reply using {inp['search_kb']}"


def tag_ticket(inp):
    return f"tagged as {inp['classify']}"


steps = {"fetch_ticket": fetch_ticket, "classify": classify, "search_kb": search_kb,
         "draft_reply": draft_reply, "tag_ticket": tag_ticket}
deps = {"classify": {"fetch_ticket"}, "search_kb": {"classify"},
        "draft_reply": {"search_kb"}, "tag_ticket": {"classify"}}

status, outputs = run_flow(steps, deps)
print(outputs["search_kb"])

try:
    run_flow(steps, {**deps, "fetch_ticket": {"draft_reply"}})
except FlowError as error:
    print("Flow rejected:", error)
```

Running the file prints this output.

```text
fetch_ticket done
classify     done
search_kb    failed
tag_ticket   done
draft_reply  skipped
TimeoutError: knowledge base timed out
Flow rejected: cycle: fetch_ticket -> classify -> search_kb -> draft_reply -> fetch_ticket
```

### 7.2 Code explanation

- run_flow first checks for unknown dependencies and then calls prepare which raises CycleError on a cycle. A naive loop that keeps scanning for runnable steps would spin forever in these cases.
- get_ready returns every step whose dependencies are done. The loop sorts them only to keep the printed order stable.
- Each step receives a dictionary of the outputs it depends on and nothing else.
- search_kb fails with a timeout so draft_reply is marked skipped. tag_ticket does not depend on search_kb so it still runs. This is the skip dependents failure policy.
- sorter.done is called for every step even when it fails or is skipped so the flow always reaches the end.
- The second call adds a dependency from fetch_ticket back to draft_reply and the engine rejects the plan with the full cycle.

### 7.3 Best coding practices

- Declare dependencies explicitly and never rely on the order of lines in a file or on sleep calls.
- Validate the graph before running: unknown names and cycles should fail fast.
- Give every step a clear final status so the flow cannot hang.
- Pass each step only the data it depends on so parallel runs stay safe.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- graphlib in the Python standard library: topological sorting and ready step tracking.
- LangGraph: runs graph nodes in super-steps and supports loops for agents.
- Apache Airflow and Prefect and Dagster: schedulers for DAG based pipelines.
- Temporal: durable execution that records workflow history so long running flows survive crashes.

### 8.2 Frameworks

Orchestration frameworks differ mainly in their execution flow rules. LangGraph allows cycles because agents loop and uses a recursion limit to stop runaway loops. Airflow does not allow cycles because pipelines must finish. Temporal lets you write normal code and records every step so a crashed workflow resumes from its history.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse and OpenTelemetry based backends draw each run as a timeline. The timeline shows which steps overlapped and which step waited and which one was slow.

### 8.4 When to use each

Use plain function calls for a short fixed chain. Use graphlib or a small engine like the one above for a local multi step job. Use LangGraph when agents and loops are involved. Use Airflow or Prefect for scheduled batch pipelines and Temporal for long running business processes that must survive restarts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Steps always run in a valid order and never before their inputs are ready.
- Independent steps run in parallel which cuts total time.
- Failures are contained: only the dependent steps are skipped.
- Every run has a clear record of what ran and in what order.

### 9.2 Drawbacks

- Explicit dependencies add setup work for very small pipelines.
- Parallel steps make shared state harder and need merge rules.
- A wrong dependency map can still produce a valid but wrong order which is harder to spot than a crash.

### 9.3 Trade-offs

Execution flow trades a little upfront design for correct ordering and safe parallelism and clean failure handling. For anything beyond a short chain that trade pays for itself quickly.

### 9.4 Common mistakes

- Starting steps with fixed sleep delays instead of waiting for their dependencies.
- Leaving out a dependency so a step reads data that is not ready yet.
- Not handling failed dependencies so later steps wait forever.
- Letting two parallel steps overwrite the same state field.

---

## 10. Best Practices

### 10.1 Industry standards

Data and workflow tools such as Airflow and Prefect and Temporal all make dependencies explicit and record the status of every task. Treat your LLM pipelines the same way even when they are small.

### 10.2 Optimization techniques

Look for steps that only wait out of habit. If summarise does not need the embeddings remove that dependency so both run together. Shortening the longest chain of dependent steps (the critical path) is the most effective way to cut total time.

### 10.3 Performance recommendations

Cap parallelism to match the rate limits of the model provider. Ten parallel steps that all hit rate limits finish slower than five that do not. Use timeouts on each step so one slow call does not hold up the whole flow.

---

## 11. Real Company Usage

### 11.1 LangGraph

LangGraph executes graphs in super-steps inspired by Google's Pregel model. Nodes that are triggered in the same super-step run in parallel and their updates are applied together before the next super-step.

### 11.2 Apache Airflow

Airflow was created at Airbnb and is now an Apache project. It schedules DAGs of tasks and starts a task only when its upstream tasks meet the trigger rule which by default is that all upstream tasks succeeded.

### 11.3 Temporal

Temporal grew out of the Cadence project at Uber. It records every step of a workflow in an event history so a crashed workflow resumes exactly where it stopped.

### 11.4 Prefect and Dagster

Prefect and Dagster are Python orchestration tools that build task graphs from code and run independent tasks concurrently. Both are common in ML and data teams.

### 11.5 AWS Step Functions

AWS Step Functions defines workflows as state machines. It has Parallel and Map states for running branches together and Catch rules for what happens after a failure.

### 11.6 Python graphlib

The standard library graphlib module provides TopologicalSorter with get_ready and done methods. It is a simple way to build the flow engine logic from this lesson without extra packages.

### 11.7 Production architecture

A typical production setup has a flow engine that stores the graph and the status of every step. Workers pull ready steps from a queue. Checkpoints after each step allow resuming after a crash. Traces record start and end times so the real execution order can be checked later.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a mini execution engine for a resume screening pipeline: fetch resume and fetch job post then extract skills and requirements in parallel then compute a match score then write a short summary.

### 12.2 Step-by-step implementation

1. Write each step as a function that takes a dictionary of its dependency outputs.
2. Write the dependency map and validate it with graphlib before running.
3. Run ready steps on a thread pool and record start and end times for each.
4. Make one step fail and check that only its dependents are skipped.
5. Print a final table of step status and duration.

### 12.3 Production-ready approach

For production add a step timeout and a retry policy for transient failures and a checkpoint after each step. Store the status table in a database so a restarted worker can resume. Cap the number of parallel model calls to your rate limit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a missing dependency: a step runs early and reads empty or partial data without raising any error. Another is a hang: a step waits for a dependency that failed and nothing marks it as skipped.

### 13.2 Debugging techniques

Print or trace the actual start and end time of each step and compare it with the dependency map. If a step started before one of its inputs finished the map is missing an arrow. If a run hangs list the steps that are still pending and check the status of their dependencies.

### 13.3 Monitoring

Track run duration and the duration of each step and the count of failed and skipped steps. Watch the critical path: if one step on it gets slower the whole flow gets slower.

### 13.4 Logging

Log a run ID with every step event: started and finished and failed and skipped. With the run ID you can rebuild the exact order of any past run.

### 13.5 Security

A flow engine that accepts graphs from users or from an LLM planner must validate them first. Reject unknown step names and cycles and graphs that are too large. Check that each step only receives the data it is allowed to see so a step that calls an outside tool does not get personal data it does not need.

### 13.6 Cost optimization

Running independent steps in parallel cuts waiting time. Skipping dependents of a failed step avoids paying for model calls whose results would be thrown away. Caching the outputs of finished steps lets a rerun start from the failure point instead of from the beginning.

---

## 14. Summary

### 14.1 Key takeaways

- Execution flow decides when each step runs based on its dependencies.
- A step is ready when all its dependencies are done. Independent ready steps can run in parallel.
- Validate the graph first: no unknown steps and no cycles.
- On failure skip the dependents so the flow ends cleanly.

### 14.2 Important points to remember

- Never use sleep calls or line order in place of real dependencies.
- Cap parallelism to your model rate limits.
- Record the status and timing of every step.
- The next module covers Workflow Patterns starting with Sequential Workflow.

### 14.3 Quick revision

Execution flow turns a set of steps and dependencies into a real run: ready steps start and independent steps run together and failures skip only what depends on them. This completes Module 1. The next module covers Workflow Patterns starting with Sequential Workflow.

