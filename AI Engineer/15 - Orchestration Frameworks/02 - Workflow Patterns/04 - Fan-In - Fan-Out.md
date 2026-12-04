# Fan-In / Fan-Out

*AI Engineer › Orchestration Frameworks › Workflow Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/fan-in-fan-out

Parallel Workflow earlier in this module ran a few fixed branches at the same time. Conditional Routing in the previous lesson sent a request down one of several paths. This lesson covers fan-out and fan-in: splitting one task into many independent pieces and running them in parallel and then gathering every result into one combined answer. The number of pieces often depends on the input such as one branch per document or per search source.

![One task splitting into many parallel branches fan-in fan-out spreading work out and then gathering it back together many independent pieces completed in parallel then combined into one final result](../images/fan-in-fan-out/1785998258112-681203156.png)

*This is exactly what fan-in/fan-out does: spreading work out into independent parallel pieces then explicitly gathering it back into one combined result.*

---

## 1. Introduction

### 1.1 What is it?

Fan-out is the step that splits one task into many independent sub-tasks and starts them in parallel. Fan-in is the step that waits for those sub-tasks and merges their results into one output. Together they are often called the map-reduce or scatter-gather pattern. In LLM systems the sub-tasks are usually model calls or tool calls: summarise each chunk or search each source or review each file.

### 1.2 Why does it exist?

Many AI tasks are made of the same small job repeated over many inputs. A 200 page contract has 40 sections. A research question can be searched in five sources. Doing these one by one takes the sum of all their times. Running them in parallel takes roughly the time of the slowest one. The fan-in step exists because parallel results arrive at different times and in any order and some may fail. Someone has to wait for them and decide what to do with missing ones and merge the rest correctly.

### 1.3 Why should you learn it?

Fan-out and fan-in power long document summarisation and multi source research agents and batch evaluation runs and code review over many files. The hard parts are not the parallel calls. They are the fan-in decisions: how long to wait and what to do with a failed branch and how to merge results without losing or duplicating any. These are common interview questions for AI engineering roles.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a teacher correcting board exam answer sheets. The head examiner splits 600 sheets into bundles of 50 and hands them to twelve teachers who correct them at the same time. That is fan-out. At the end the head examiner collects every bundle and checks that all 600 sheets came back and adds up the marks into one result sheet. That is fan-in. If one teacher falls ill the head examiner must notice the missing bundle and reassign it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal tech team summarised contracts by sending each section to a model one after another. A long contract took over four minutes. They switched to fan-out with one model call per section and a fan-in step that merged the section summaries. Time dropped to about the time of the slowest section. Their first version had a bug: the merge started when most sections were back and occasionally dropped the last one. A proper fan-in that waited for every branch or marked it as failed fixed it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Parallel Workflow runs a fixed set of branches that you wrote in advance. Fan-out and fan-in handle a variable number of branches created at run time from the input. They also make the gathering step explicit with clear rules for waiting and failures and merging.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fan-out | Splitting one task into many independent sub-tasks and starting them in parallel |
| Fan-in | Waiting for the sub-tasks and merging their results into one output |
| Map-reduce | Another name for the pattern: map a function over many inputs then reduce the results to one |
| Barrier | The point where the flow waits until every branch has finished or timed out |
| Reducer | The rule used to merge branch results such as append to a list or sum or pick the best |
| Quorum | The minimum number of successful branches needed to produce an answer |

### 3.2 Fundamental principles

Fan-out only works when the pieces are truly independent. If section 5 needs the summary of section 4 they cannot run at the same time. Fan-in needs three decisions made in advance. First the barrier: wait for all branches or stop after a timeout. Second the failure rule: fail the whole task or continue with the branches that succeeded if there are enough of them. Third the merge rule: how to combine results in a way that does not depend on the order they arrive in.

![Parallel Workflow covered earlier running several independent branches at the same time compared with Fan-In Fan-Out being the specific pattern of splitting out and then explicitly gathering back together](../images/fan-in-fan-out/1785998260102-621804850.png)

*This comparison shows exactly how fan-in/fan-out extends parallel workflow with an explicit reliable gathering step.*

### 3.3 Important components

- A splitter that turns one input into a list of independent sub-tasks.
- A worker that handles one sub-task such as one model call per chunk.
- A concurrency limit so the fan-out does not exceed model rate limits.
- A barrier with a timeout per branch.
- A merge step with an order independent reducer and a quorum rule.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The splitter divides the input into independent pieces such as sections or sources.
> - The fan-out step starts one branch per piece and runs them in parallel up to a concurrency limit.
> - Each branch returns a result or an error or times out.
> - The fan-in step waits at the barrier until every branch has an outcome.
> - It checks the quorum. If enough branches succeeded it merges their results. If not it fails with a clear error listing the failed branches.

### 4.2 Internal processing

Inside the runtime each branch is a task. In plain Python this is asyncio.gather or a thread pool. In LangGraph a node returns a list of Send objects and each Send starts one branch with its own input. All branches of a fan-out run in the same super-step. Their outputs are written to a shared state key that has a reducer such as operator.add so results from many branches are appended and not overwritten. The next node runs once after the branches finish and sees the merged list.

![A single task gets split into several independent parallel sub-tasks every sub-task running independently and in parallel without waiting on the others checking if all the independent sub-tasks have finished and returned their results the results fanning back in combining into one complete unified outcome if yes the system waiting since combining too early would miss real incomplete results if no](../images/fan-in-fan-out/1785998261835-304841220.png)

*This flow is exactly the practical process behind splitting work out in parallel and reliably gathering it back together.*

### 4.3 Data flow

Data flows out as small inputs and comes back as small results. Each branch gets only its own piece such as one section of text and not the whole document. This keeps prompts short and costs low. On the way back every result should carry an identifier such as section title or source name. Results arrive in any order so the merge step sorts or groups by that identifier before combining.

![Why fan-in fan-out matters for genuinely independent work including splitting independent work out in parallel finishing far faster than running it one at a time gathering results back together explicitly avoiding losing or missing any individual piece and extending Parallel Workflow covered earlier with an explicit reliable gathering step](../images/fan-in-fan-out/1785998263654-678336798.png)

*Recognizing these benefits together is exactly why fan-in/fan-out matters as a complete reliable pattern beyond parallel execution alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the fan-out often goes through a queue. The splitter pushes one job per piece and a pool of workers processes them with a fixed concurrency. Each worker writes its result with the parent task ID. The fan-in step counts results for that task ID and runs the merge when all pieces are in or when a deadline passes. Long jobs such as summarising a 500 page report can then survive worker restarts.

![A single request entering the system needing several independent pieces of work the request fanning out into several independent parallel sub-tasks simultaneously every sub-task completing independently and returning its own result fan-in gathering every result together into one complete combined response](../images/fan-in-fan-out/1785998265213-747414990.png)

*This end-to-end view is exactly how fan-in/fan-out splits work efficiently and gathers it back together reliably.*

### 5.2 Component interaction

- Parallel Workflow earlier in this module covered fixed parallel branches. This lesson adds a variable number of branches and an explicit gathering step.
- The previous lesson Conditional Routing picks one path. Fan-out takes many paths at once.
- The next lesson covers Event-Driven Workflow where steps start in response to events instead of a fixed graph.
- Execution Flow in Module 1 explained ready steps and parallel waves which fan-out relies on.
- Multi-Agent Orchestration in Module 3 often uses fan-out to run several worker agents in parallel.

### 5.3 Scalability considerations

Fan-out scales until it hits a shared limit. Model providers limit requests and tokens per minute. Starting 300 branches at once can trigger rate limit errors on most of them. Use a semaphore or a worker pool to cap parallel calls and send large jobs through a queue. Also remember that total time is set by the slowest branch so a single slow source can hold up the whole answer unless it has a timeout.

### 5.4 Where it fits in production

Use fan-out and fan-in when a task is made of many independent pieces: summarising long documents chunk by chunk and searching several knowledge sources and evaluating a model on hundreds of test cases and reviewing many files in a pull request.

---

## 6. Examples

### 6.1 Beginner example

A price comparison that asks three stores at the same time with asyncio.gather. The fan-in picks the lowest price. Total time is the time of the slowest store.

```python
import asyncio
import time

SOURCES = {"flipkart": 0.3, "amazon": 0.5, "croma": 0.2}
PRICES = {"flipkart": 61999, "amazon": 62499, "croma": 63990}


async def fetch_price(source, product):
    await asyncio.sleep(SOURCES[source])
    return {"source": source, "price": PRICES[source]}


async def compare(product):
    start = time.perf_counter()
    results = await asyncio.gather(*(fetch_price(s, product) for s in SOURCES))
    best = min(results, key=lambda r: r["price"])
    took = time.perf_counter() - start
    print(f"{len(results)} sources answered. Best: {best['source']} at Rs {best['price']}")
    print(f"Took about {took:.1f} s (slowest branch) instead of {sum(SOURCES.values()):.1f} s one by one")


asyncio.run(compare("iPhone 16"))
```

Running the file prints this output. The time line can vary by a few hundredths of a second.

```text
3 sources answered. Best: flipkart at Rs 61999
Took about 0.5 s (slowest branch) instead of 1.0 s one by one
```

### 6.2 Intermediate example

A fan-in that handles failures. Each branch has a timeout. return_exceptions=True keeps one failing branch from cancelling the others. The fan-in answers if at least two sources succeeded and reports the rest as failed.

```python
import asyncio


async def search(source, delay, fail=False):
    await asyncio.sleep(delay)
    if fail:
        raise ConnectionError(f"{source} returned 502")
    return f"{source}: 3 results"


async def with_timeout(coro, seconds):
    return await asyncio.wait_for(coro, timeout=seconds)


async def fan_out_fan_in(min_ok=2):
    branches = {
        "docs": search("docs", 0.1),
        "tickets": search("tickets", 0.2, fail=True),
        "wiki": search("wiki", 0.1),
        "slack": search("slack", 2.0),
    }
    outcomes = await asyncio.gather(
        *(with_timeout(c, 0.5) for c in branches.values()), return_exceptions=True
    )
    ok, failed = [], []
    for name, outcome in zip(branches, outcomes):
        if isinstance(outcome, Exception):
            failed.append(f"{name} ({type(outcome).__name__})")
        else:
            ok.append(outcome)
    print("ok:", ok)
    print("failed:", failed)
    if len(ok) < min_ok:
        raise RuntimeError("not enough sources to answer")
    return f"answer built from {len(ok)} of {len(branches)} sources"


print(asyncio.run(fan_out_fan_in()))
```

Running the file prints this output.

```text
ok: ['docs: 3 results', 'wiki: 3 results']
failed: ['tickets (ConnectionError)', 'slack (TimeoutError)']
answer built from 2 of 4 sources
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic described its multi-agent research system in a public engineering post. A lead agent plans the research and starts several subagents that search in parallel. Each subagent returns condensed findings and the lead agent combines them into the final answer. That is fan-out to subagents and fan-in to the lead agent. Azure Durable Functions documents the same shape as its fan-out and fan-in application pattern.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation below uses LangGraph's Send API to summarise a policy document. The splitter creates one branch per section so the number of branches depends on the input. Each branch writes to a list with an operator.add reducer and the combine node runs once after every branch is done.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.graph import END, START, StateGraph
from langgraph.types import Send


class OverallState(TypedDict):
    document: str
    summaries: Annotated[list[str], operator.add]
    final: str


class SectionState(TypedDict):
    section: str


def split_into_sections(state: OverallState):
    sections = [s.strip() for s in state["document"].split("##") if s.strip()]
    return [Send("summarise_section", {"section": s}) for s in sections]


def summarise_section(state: SectionState):
    title, _, body = state["section"].partition("\n")
    return {"summaries": [f"{title}: {len(body.split())} words"]}


def combine(state: OverallState):
    return {"final": " | ".join(sorted(state["summaries"]))}


builder = StateGraph(OverallState)
builder.add_node("summarise_section", summarise_section)
builder.add_node("combine", combine)
builder.add_conditional_edges(START, split_into_sections, ["summarise_section"])
builder.add_edge("summarise_section", "combine")
builder.add_edge("combine", END)
graph = builder.compile()

doc = """## Leave policy
Employees get 24 paid leaves each year.
## Work from home
Two days a week with manager approval.
## Reimbursement
Submit bills within 30 days in the finance portal."""

result = graph.invoke({"document": doc, "summaries": [], "final": ""})
print("sections summarised:", len(result["summaries"]))
print(result["final"])
```

Running the file prints this output.

```text
sections summarised: 3
Leave policy: 7 words | Reimbursement: 9 words | Work from home: 7 words
```

### 7.2 Code explanation

- OverallState.summaries is annotated with operator.add. This reducer appends each branch's list to the shared list instead of replacing it.
- split_into_sections is a conditional edge from START. It returns one Send per section. Each Send names the target node and gives it a private input of type SectionState.
- summarise_section runs once per section in parallel. In a real system it would call a model. Here it counts words so the example runs offline.
- The edge from summarise_section to combine makes combine wait until every branch has finished. This is the barrier.
- combine sorts the summaries before joining them because branches can finish in any order.

### 7.3 Best coding practices

- Fan out only independent pieces and give each branch only the data it needs.
- Cap concurrency to your model rate limits.
- Put a timeout on every branch and decide the quorum in advance.
- Tag every result with an ID and merge in an order independent way.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- asyncio: gather and TaskGroup and wait_for for fan-out with timeouts in plain Python.
- concurrent.futures: thread pools for blocking SDK calls.
- LangGraph: Send for dynamic fan-out and reducers for fan-in.
- LangChain: batch on runnables runs one chain over many inputs with a max_concurrency setting.

### 8.2 Frameworks

LangGraph in Module 8 handles fan-out with the Send API and fan-in with reducers on state keys. CrewAI and AutoGen can run several agents on separate tasks and combine their outputs. Workflow engines such as AWS Step Functions with its Map state and Azure Durable Functions offer fan-out and fan-in as built in features.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show each branch as a separate span under the parent run. This makes the slowest branch and the failed ones easy to find.

### 8.4 When to use each

Use Parallel Workflow for a small fixed set of different branches such as check grammar and check facts. Use fan-out and fan-in when the same work runs over a variable number of inputs or when you need explicit rules for timeouts and partial failure.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Total time drops to roughly the slowest branch instead of the sum of all branches.
- Each branch gets a short focused input which often improves quality and lowers cost per call.
- The explicit fan-in step makes missing or failed pieces visible.

### 9.2 Drawbacks

- Only works for independent pieces. Hidden dependencies give wrong results.
- The slowest branch sets the total time unless it has a timeout.
- Many parallel calls can hit rate limits and spike cost for a short period.
- Merging many partial answers can lose the links between them such as a point that spans two sections.

### 9.3 Trade-offs

Fan-out and fan-in trade extra coordination code and short bursts of load for much lower total time. The quorum rule is a second trade: answering with some branches missing is faster and more available but the answer may be less complete.

### 9.4 Common mistakes

- Fanning out work that has hidden dependencies between pieces.
- Merging before every branch has finished or timed out.
- Using a merge that depends on arrival order so results change from run to run.
- Letting one failed branch cancel all the others when partial results would have been fine.
- Starting hundreds of model calls at once with no concurrency limit.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to set a concurrency limit and a per branch timeout and a quorum for every fan-out. Results carry IDs and the merge step is tested with results arriving in random order.

### 10.2 Optimization techniques

Choose the split size with care. Very small pieces mean many calls and a large merge step. Very large pieces lose the speed benefit. For document summaries splitting by section or by a fixed token size such as 2000 to 4000 tokens is a common starting point.

### 10.3 Performance recommendations

Put a timeout on every branch so one slow source cannot hold up the whole response. For user facing features answer with the branches that are back by the deadline and mention what was missing.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's engineering post on its multi-agent research system explains how a lead agent spins up subagents that explore different parts of a question in parallel and then combines their findings.

### 11.2 LangGraph

The LangGraph documentation shows map-reduce with the Send API: a node creates one Send per item and a reducer on the state collects the results for a final step.

### 11.3 Azure Durable Functions

Microsoft documents fan out and fan in as one of the core application patterns of Azure Durable Functions. An orchestrator starts many activity functions in parallel and waits for all of them before aggregating.

### 11.4 AWS Step Functions

The Map state in AWS Step Functions runs the same steps for every item in a list in parallel. The distributed version can process very large datasets stored in Amazon S3.

### 11.5 Google MapReduce

Google's 2004 MapReduce paper by Jeffrey Dean and Sanjay Ghemawat made this pattern famous for large data processing. Hadoop and Spark later brought it to most data teams.

### 11.6 LangChain batch

LangChain runnables provide batch and abatch methods that run the same chain over many inputs in parallel with a max_concurrency setting. This is a simple fan-out with fan-in to a list.

### 11.7 Production architecture

A typical production architecture has a splitter that creates jobs and a queue and a worker pool with a concurrency cap. Each result is stored with its parent task ID. A fan-in step merges results once all pieces are in or the deadline passes and records which pieces were missing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi source answer tool for a college helpdesk that searches the notice board and the FAQ and the timetable at the same time and merges the results into one reply.

### 12.2 Step-by-step implementation

1. Write three async search functions with different delays and make one of them fail sometimes.
2. Fan out with asyncio.gather using return_exceptions=True and a timeout per branch.
3. Tag each result with its source and merge them in a fixed source order.
4. Add a quorum rule: answer only if at least two sources responded.
5. Rebuild the same flow in LangGraph with Send and an operator.add reducer and compare the outputs.

### 12.3 Production-ready approach

For production add a concurrency limit and per branch timeouts and retries for transient errors. Log the outcome of every branch with the parent task ID. Show the user when some sources were missing instead of hiding it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is merging before every branch has reported. Another is a reducer that overwrites instead of appending so only the last branch's result survives. In LangGraph this happens when the state key has no reducer.

### 13.2 Debugging techniques

Count results against the number of branches started. If they differ list which IDs are missing. Rerun the merge with results shuffled into a different order. If the output changes the merge depends on arrival order.

### 13.3 Monitoring

Track branch count per task and branch latency and the failure rate per source. A single source that is always the slowest is a candidate for a shorter timeout or a cache.

### 13.4 Logging

Log every branch start and finish with the parent task ID and the branch ID and its status. These logs answer the question of why an answer was missing a section.

### 13.5 Security

Each branch should receive only the piece of data it needs. Do not send a whole customer record to every branch when only one needs it. When branches call outside tools validate each tool result before merging because one compromised source can inject instructions into the combined prompt.

### 13.6 Cost optimization

Fan-out does not reduce the number of tokens. It only reduces waiting time. Smaller focused prompts per branch can cut cost per call and a small cheap model often works well for the map step while a stronger model does the final merge.

---

## 14. Summary

### 14.1 Key takeaways

- Fan-out splits a task into independent pieces and runs them in parallel. Fan-in waits and merges.
- Total time is close to the slowest branch instead of the sum.
- Decide the barrier and the failure rule and the merge rule in advance.
- In LangGraph use Send for fan-out and a reducer for fan-in.

### 14.2 Important points to remember

- Only fan out truly independent work.
- Cap concurrency and set a timeout per branch.
- Merge in an order independent way using IDs.
- The next lesson covers Event-Driven Workflow where steps react to events.

### 14.3 Quick revision

Fan-out and fan-in split work into independent parallel branches and then gather and merge every result with clear rules for waiting and failures. The next lesson covers Event-Driven Workflow where steps start in response to events instead of a fixed path.

