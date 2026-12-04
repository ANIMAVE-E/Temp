# Parallel Workflow

*AI Engineer › Orchestration Frameworks › Workflow Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/parallel-workflow

The previous lesson covered sequential workflow running steps one after another in a fixed order. This lesson covers parallel workflow running independent steps at the same time and combining their results once every branch finishes.

![Several branches starting from one point and running at the same time then joining back together into one combined result](../images/parallel-workflow/1785915204079-972525191.png)

*This fan out and join shape is the core idea of a parallel workflow: independent work happens at the same time then gets combined.*

---

## 1. Introduction

### 1.1 What is it?

A parallel workflow is a pattern where multiple independent steps run at the same time instead of waiting on each other and their results get combined once every branch has finished. With LLMs it comes in two common flavours. Sectioning splits one task into different independent parts such as checking a document for tone facts and policy at once. Voting runs the same task several times or with several models and combines the answers for example by majority vote to get a more reliable result.

### 1.2 Why does it exist?

Parallel workflows exist because many tasks contain steps that do not actually depend on each other. Running them one after another wastes time that could be spent running them together.

### 1.3 Why should you learn it?

Parallel workflow is one of the most effective ways to cut down agent latency. Recognizing when steps are truly independent and running them concurrently instead of in sequence is a skill that pays off in almost every real system you build.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A kitchen preparing a meal works in parallel. One cook grills the meat another chops vegetables a third prepares the sauce all at the same time. The meal only comes together once every part is ready but no one waits idly for the others to start.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A research agent needs to search the web query an internal database and check a knowledge base to answer a question. These three lookups do not depend on each other so running them one after another wastes significant time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without parallel execution an agent would run every independent step one after another anyway adding up latency that a user has no reason to wait through when the work could happen at the same time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Branch | One independent path of work that runs concurrently with the others. |
| Fan out | The point where a task splits into multiple branches that run at the same time. |
| Join | The point where the workflow waits for every branch to finish and combines their results. |
| Sectioning | Running different independent subtasks in parallel and merging their outputs. |
| Voting | Running the same task several times in parallel and combining the answers to improve reliability. |
| Reducer | The rule that merges branch outputs into shared state such as appending lists together. |

### 3.2 Fundamental principles

A parallel workflow starts every independent branch at roughly the same time and waits for all of them to complete before continuing. Total time is set by the slowest branch not the sum of every branch that is the opposite of how a sequential workflow behaves.

![Parallel branches all finishing by the time the slowest one does compared to sequential steps whose total time is the sum of every step](../images/parallel-workflow/1785915206039-6245902.png)

*This is the practical payoff of parallel execution: total time drops to the slowest branch instead of the sum of every step.*

### 3.3 Important components

- A fan out step splitting the task into independent branches.
- Multiple branches each running concurrently with its own input and logic.
- A join step waiting for every branch to finish before continuing.
- A merge function combining each branch's result into one final output.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify which steps in the task are genuinely independent of each other.
> - Fan out by starting all of those independent steps at the same time.
> - Let each branch run concurrently without waiting on the others.
> - Join by waiting until every branch has finished.
> - Merge the branch results into a single combined output.

### 4.2 Internal processing

Internally each branch runs as its own concurrent task. LLM and API calls spend most of their time waiting on the network so asyncio or a thread pool works well even in Python with its global interpreter lock. CPU heavy branches such as local model inference need separate processes or separate machines instead. The workflow runner starts every branch then blocks until all of them report back before moving forward.

![An incoming task splitting into three branches that run at the same time then all branches being waited on before merging into a final output](../images/parallel-workflow/1785915207596-522707520.png)

*This split run and merge sequence is exactly how a parallel workflow gets its speed advantage over running the same steps one after another.*

### 4.3 Data flow

Data moves through three stages in a parallel workflow: independent inputs go to each branch each branch executes concurrently on its own input and the results merge into one combined output at the end.

![Independent inputs feeding concurrent execution that produces a merged output](../images/parallel-workflow/1785915209094-637261767.png)

*These three stages independent inputs concurrent execution and a merged output are what separates a parallel workflow from a sequential one.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a full agent system an orchestrator fans out a request into several branches such as a research branch a search branch and a retrieval branch running them concurrently the way sequential workflow covered in the previous lesson would never allow. An aggregator then combines their results into a single response.

![A user request going through an orchestrator that fans out into three branches running concurrently then an aggregator combining them into a final output](../images/parallel-workflow/1785915210616-504572350.png)

*This end-to-end shape shows the orchestrator the concurrent branches and the aggregator that ties parallel execution back into one result.*

### 5.2 Component interaction

- The next lesson covers conditional routing choosing which single branch to run instead of running every branch at once.
- This pattern builds on sequential workflow from the previous lesson replacing a waiting chain of steps with independent branches that run together.
- The supervisor pattern covered later in the Multi-Agent Patterns module often fans work out to multiple agents in parallel the same way this pattern fans out to branches.

### 5.3 Scalability considerations

A parallel workflow scales well as long as branches stay independent and the system has enough concurrency headroom such as available threads connections or API rate limits to run them all at once.

### 5.4 Where it fits in production

Parallel workflows fit production tasks with multiple independent lookups or computations such as multi-source research agents fan out validation checks and any step where waiting in sequence would be pure wasted time.

---

## 6. Examples

### 6.1 Beginner example

Fetching the weather a stock price and a news headline for a dashboard at the same time instead of one after another.

Here is the research agent from section 2.2 written with asyncio. One branch succeeds one fails and one hangs. Each branch is wrapped with a timeout and an error handler so the join always finishes and the merge step knows what is missing.

```python
import asyncio
import time


async def search_web(query):
    await asyncio.sleep(0.2)
    return f"web results for '{query}'"


async def search_database(query):
    await asyncio.sleep(0.3)
    raise ConnectionError("database is down")


async def search_knowledge_base(query):
    await asyncio.sleep(5)
    return f"kb entries for '{query}'"


async def run_branch(branch, query, timeout):
    try:
        return await asyncio.wait_for(branch(query), timeout=timeout)
    except asyncio.TimeoutError:
        return f"{branch.__name__} timed out"
    except Exception as exc:
        return f"{branch.__name__} failed: {exc}"


async def main():
    branches = [search_web, search_database, search_knowledge_base]
    start = time.perf_counter()
    results = await asyncio.gather(
        *(run_branch(b, "UPI fraud rules", timeout=1.0) for b in branches)
    )
    for r in results:
        print(r)
    print(f"Joined {len(results)} branches in {time.perf_counter() - start:.1f}s")


asyncio.run(main())

```

Running it prints the web result then search_database failed: database is down then search_knowledge_base timed out and finally Joined 3 branches in 1.0s. Without the timeout the workflow would have waited 5 seconds for the slowest branch and without the error handler one failing branch would have crashed the whole gather call.

### 6.2 Intermediate example

A research agent that queries a web search API an internal document store and a knowledge graph concurrently then merges all three sets of findings into one answer.

Here is a sectioning example in LangGraph. Three review checks fan out from START and all three edges lead into summarize so LangGraph runs the checks in the same step and waits for all of them. The Annotated list with operator.add is the reducer that appends every branch's findings instead of letting one branch overwrite another. In a real system each check would be an LLM call.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.graph import END, START, StateGraph


class ReviewState(TypedDict):
    code: str
    findings: Annotated[list[str], operator.add]


def security_check(state: ReviewState) -> dict:
    found = "eval(" in state["code"]
    return {"findings": ["security: uses eval"] if found else []}


def style_check(state: ReviewState) -> dict:
    long_lines = [l for l in state["code"].splitlines() if len(l) > 79]
    return {"findings": [f"style: {len(long_lines)} long line(s)"] if long_lines else []}


def test_check(state: ReviewState) -> dict:
    found = "def test_" in state["code"]
    return {"findings": [] if found else ["tests: no test functions"]}


def summarize(state: ReviewState) -> dict:
    print("Review findings:", state["findings"])
    return {}


builder = StateGraph(ReviewState)
for name, node in [("security", security_check), ("style", style_check), ("tests", test_check)]:
    builder.add_node(name, node)
    builder.add_edge(START, name)
    builder.add_edge(name, "summarize")
builder.add_node("summarize", summarize)
builder.add_edge("summarize", END)
graph = builder.compile()

graph.invoke({"code": "result = eval(user_input)\nprint(result)\n", "findings": []})

```

Running it prints Review findings: ['security: uses eval', 'tests: no test functions']. The style check found no long lines so it added nothing. Forgetting the reducer is a classic bug: LangGraph raises an error when two parallel branches write the same key without one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A large e-commerce recommendation engine computes several types of recommendations recently viewed similar items and personalized picks in parallel branches then merges them into a single ranked list before the page renders.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a parallel workflow runner using concurrent execution.

```python
# A minimal parallel workflow runner using a thread pool: independent
# branches run at the same time, and results are merged once all finish.

import concurrent.futures
import time

def search_web(query):
    """Branch A: simulate a web search lookup."""
    time.sleep(0.2)
    return {"source": "web", "result": f"Web results for '{query}'"}

def search_database(query):
    """Branch B: simulate an internal database lookup."""
    time.sleep(0.3)
    return {"source": "database", "result": f"DB rows matching '{query}'"}

def search_knowledge_base(query):
    """Branch C: simulate a knowledge base lookup."""
    time.sleep(0.1)
    return {"source": "knowledge_base", "result": f"KB entries for '{query}'"}

def run_parallel_workflow(query, branches):
    """Run every branch concurrently and merge their results."""
    with concurrent.futures.ThreadPoolExecutor(max_workers=len(branches)) as pool:
        futures = [pool.submit(branch, query) for branch in branches]
        results = [future.result() for future in futures]
    return results


if __name__ == "__main__":
    branches = [search_web, search_database, search_knowledge_base]
    start_time = time.time()
    merged = run_parallel_workflow("agent workflows", branches)
    elapsed = time.time() - start_time
    for item in merged:
        print(item)
    print(f"Completed {len(branches)} branches in {elapsed:.2f}s")
```

Running it prints the three results in the order the branches were listed and then Completed 3 branches in 0.30s. The branches sleep for 0.2 0.3 and 0.1 seconds so a sequential run would take about 0.6 seconds. The parallel run takes about as long as the slowest branch.

### 7.2 Code explanation

- ThreadPoolExecutor starts every branch function at roughly the same time instead of waiting for each to finish before starting the next.
- future.result() blocks until each branch completes acting as the join point that waits for every branch.
- Total elapsed time approaches the slowest branch rather than the sum of all three branches.

### 7.3 Best coding practices

- Only parallelize steps that are genuinely independent since forcing dependent steps into parallel branches produces wrong results.
- Set a reasonable timeout on each branch so one slow or stuck branch cannot block the whole join indefinitely.
- Handle a branch failure explicitly deciding whether the whole workflow should fail or continue with partial results.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's asyncio and concurrent.futures providing the core primitives for running branches concurrently.
- LangChain's RunnableParallel and the batch and abatch methods for running several runnables or inputs at once and collecting the outputs.
- LangGraph supporting parallel branches natively: several edges out of one node fan out and a reducer on the state merges the results. The Send API fans out to a dynamic number of branches.

### 8.2 Frameworks

CrewAI does not have a separate parallel process. Its processes are sequential and hierarchical but an individual task can be marked with async_execution=True so it runs alongside the following tasks. The OpenAI Agents SDK and LangGraph both let independent tool calls or nodes run concurrently.

### 8.3 Tools

Job queues such as Celery and workflow engines such as Temporal support fan out and join at production scale with retries for each branch. They are worth it when branches take minutes rather than seconds or must survive a server restart.

### 8.4 When to use each

Use a parallel workflow whenever steps do not depend on each other's output. If one step genuinely needs another's result first keep it sequential instead.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Cuts total latency down to roughly the slowest branch instead of the sum of every branch.
- Makes efficient use of waiting time such as network calls that would otherwise sit idle in a sequential chain.
- Scales naturally as more independent branches are added since they do not add to each other's runtime.

### 9.2 Drawbacks

- Adds complexity around coordinating concurrent branches and merging their results correctly.
- A single branch failure needs an explicit policy since the workflow cannot simply stop at the failing step the way a sequential one would.
- Concurrency limits such as API rate limits or thread pool size can cap how many branches truly run at once.

### 9.3 Trade-offs

A parallel workflow trades added coordination complexity for significantly lower latency a good trade whenever steps are genuinely independent and speed matters.

### 9.4 Common mistakes

- Parallelizing steps that actually depend on each other producing incorrect or inconsistent results.
- Not setting a timeout on branches letting one stuck branch block the entire join indefinitely.
- Ignoring partial failures treating a workflow as fully successful even when one branch silently failed.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice sets explicit timeouts on every branch and defines a clear policy for partial failures before deploying a parallel workflow to production.

### 10.2 Optimization techniques

Batch similar branches together where an API supports it reducing the number of separate concurrent calls needed to get the same result.

### 10.3 Performance recommendations

Watch for hidden concurrency limits such as a shared API rate limit that can quietly turn a parallel workflow back into a sequential one under load.

---

## 11. Real Company Usage

### 11.1 Netflix

Netflix runs parallel branches when encoding a single video into multiple resolutions and formats at the same time.

### 11.2 Google

Google Search fans out a query across many independent index shards in parallel and merges the results into one ranked page.

### 11.3 Amazon

Amazon's Dynamo paper (2007) noted that rendering a single product page typically needed responses from over 150 services. Many of those calls are made in parallel and the page is assembled once they return which is the fan out and join shape at huge scale.

### 11.4 Anthropic

Anthropic's Building Effective Agents guide describes parallelization in two forms. Sectioning runs independent subtasks such as a guardrail check alongside the main answer. Voting runs the same prompt several times for example to review code for vulnerabilities and flags a problem if enough runs agree.

### 11.5 Claude Research

Anthropic's write-up of its multi-agent Research feature describes a lead agent that starts several subagents in parallel and subagents that call several tools in parallel. Anthropic reported this cut research time sharply for complex queries compared with doing the searches one after another.

### 11.6 OpenAI Agents SDK

In the OpenAI Agents SDK input guardrails can run at the same time as the agent itself. If the guardrail trips the agent run is stopped so a safety check adds little extra latency to normal requests.

### 11.7 Production architecture

A typical production parallel workflow sits behind an orchestrator that fans a request out to independent branches with individual timeouts then joins and merges their results falling back gracefully if a branch fails.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a research assistant that gathers information from three independent sources in parallel and merges them into a single answer.

### 12.2 Step-by-step implementation

1. Write three branch functions each querying a different mock data source.
2. Fan out by starting all three branches concurrently using a thread pool or async calls.
3. Join by waiting for every branch to return its result.
4. Merge the three results into one combined answer with clear source attribution.
5. Measure and compare total runtime against running the same three branches in sequence.

### 12.3 Production-ready approach

A production-ready version adds a timeout per branch a clear partial-failure policy and structured logging that records how long each branch took so slow branches are easy to spot.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is one branch silently failing while the rest succeed producing a merged result that looks complete but is quietly missing data.

### 13.2 Debugging techniques

Log the start and end time of every branch individually making it easy to see which branch is slow or failing during a join.

### 13.3 Monitoring

Monitor the runtime of the slowest branch specifically since it alone determines the total latency of the whole workflow.

### 13.4 Logging

Log each branch's outcome separately success failure or timeout rather than only logging the final merged result.

### 13.5 Security

Apply the same input validation to every branch independently since a branch running concurrently is just as exposed as one running alone.

### 13.6 Cost optimization

Cap the number of concurrent branches to avoid overwhelming a downstream API or paying for more parallel capacity than the task actually needs.

---

## 14. Summary

### 14.1 Key takeaways

- A parallel workflow runs independent steps at the same time and combines their results once every branch finishes.
- Total latency drops to roughly the slowest branch instead of the sum of every branch.
- It adds coordination complexity around joining results and handling partial failures.

### 14.2 Important points to remember

- Only parallelize steps that are genuinely independent of each other.
- Always set a timeout per branch and a clear policy for partial failures.
- The next lesson covers conditional routing choosing which single branch to run based on the input.

### 14.3 Quick revision

A parallel workflow fans a task out into independent branches that run at the same time then joins and merges their results cutting total latency down to roughly the slowest branch. The next lesson covers conditional routing showing how a workflow can choose which single path to take instead of running every branch at once.

![This lesson Parallel Workflow leading into the next lesson Conditional Routing](../images/parallel-workflow/1785915212133-508163408.png)

*With independent branches now running concurrently the next lesson looks at choosing which single branch to run based on the input.*

