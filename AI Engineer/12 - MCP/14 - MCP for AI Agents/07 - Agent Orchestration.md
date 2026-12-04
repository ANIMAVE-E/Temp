# Agent Orchestration in MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/agent-orchestration

The previous lesson covered multi-agent collaboration where agents shared a board and reviewed each other's work. As the number of agents grows someone has to decide which agent does what and notice when an agent is stuck and combine the results. This lesson covers agent orchestration: a central orchestrator that discovers agents exposed as MCP servers and assigns sub tasks and runs them in parallel with timeouts and fallbacks and assembles the final output.

![A central orchestrator directing three separate agents](../images/agent-orchestration/1785832878151-471919941.png)

*This is exactly what agent orchestration adds: a dedicated coordinator that actively manages which agent does what rather than agents figuring out coordination among themselves.*

---

## 1. Introduction

### 1.1 What is it?

Agent orchestration is a pattern where one component the orchestrator owns the overall task. It splits the task into sub tasks and assigns each to a worker agent and tracks the status of each and handles failures and merges the results. The workers do not talk to each other. They only talk to the orchestrator.

The orchestrator can be plain code or a model. A code orchestrator is predictable and suits sub tasks that are known in advance. A model orchestrator decides the sub tasks at run time and suits open ended work such as research. Anthropic's Building effective agents guide calls the second form orchestrator workers.

### 1.2 Why does it exist?

In the collaboration lesson three agents could coordinate through a shared board. With ten agents peer coordination breaks down. Two agents pick up the same work or nobody notices that one agent has hung. A single owner makes assignment and progress and failure handling explicit.

### 1.3 Why should you learn it?

Most production multi-agent systems are orchestrated rather than fully peer to peer because orchestration is easier to monitor and debug. Orchestration questions such as how do you handle a slow worker or how do you avoid a single point of failure also come up often in AI system design interviews.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A site engineer building a house in Nagpur hires an electrician and a plumber and a carpenter. She decides who works when and checks progress every evening. If the plumber does not turn up she calls a backup plumber instead of waiting a week. The workers never need to coordinate with each other because she does it. That engineer is the orchestrator.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending startup prepares a due diligence report for each business loan. It needs a financial analysis and a news scan and a compliance check. Run one after another they take minutes and one slow news source can block the whole report. An orchestrator runs all three agents in parallel and gives each a time limit. It switches to a backup news agent when the first one is too slow so the credit team still gets a full report quickly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-agent collaboration showed how agents share work. Multi-server orchestration in the Advanced MCP Concepts module showed how one host uses several MCP servers. Agent orchestration combines them: the workers are agents behind MCP servers and the orchestrator manages them as a team with a clear owner for the result.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Orchestrator | The component that owns the task and assigns and tracks and merges the work |
| Worker agent | An agent that does one kind of sub task. Here each worker sits behind an MCP server |
| Registry | A map from capability or tool name to the worker that provides it built from tools/list |
| Fan out and fan in | Starting several sub tasks in parallel and then waiting to combine their results |
| Fallback worker | A second worker for the same capability used when the first fails or times out |
| Choreography | The opposite style where agents react to events from each other with no central owner |

### 3.2 Fundamental principles

Peer agents coordinating among themselves can work for two or three agents. A central orchestrator scales better because one place knows the full state. The price is that the orchestrator itself must be reliable and must not become a bottleneck.

![Agents coordinating as peers with no central control compared with an orchestrator directing every agent's turn](../images/agent-orchestration/1785832880460-244531653.png)

*This comparison is exactly why orchestration matters at scale: a central point of coordination keeps a growing multi-agent system manageable.*

### 3.3 Important components

- Registry: which worker can do which sub task. With MCP it can be built automatically from each server's tools/list.
- Dispatcher: sends each sub task to a worker with a timeout.
- Status tracker: records running and done and timed out and failed for each sub task.
- Failure policy: retry and fallback worker and a partial result when nothing works.
- Aggregator: merges worker results into the final output. Often a model call that writes the report.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The orchestrator connects to each worker server and builds the registry.
> - It splits the task into sub tasks either with fixed code or with a planning model call.
> - It starts all independent sub tasks in parallel each with a timeout.
> - When a worker times out or errors it tries the fallback worker.
> - It waits for all sub tasks and marks any that failed.
> - It merges the results into one output and states clearly which parts are missing.

### 4.2 Internal processing

Each assignment is a tools/call to a worker server. The MCP client lets you set a read timeout per call. If the server does not answer in time the client raises an MCP error and the orchestrator moves on. The MCP specification also defines a cancellation notification so a client can tell a server to stop work it no longer needs.

![An orchestrator assigning subtasks tracking progress and results and combining them into a final output](../images/agent-orchestration/1785832882138-616424305.png)

*This flow is exactly the standard agent orchestration pattern giving a multi-agent system a single reliable point of coordination.*

### 4.3 Data flow

A stalled worker must never block the whole task. The orchestrator gives up on it after the timeout and reassigns the work or returns a partial result with a note. The other sub tasks continue in parallel the whole time.

![An agent stalling or failing the orchestrator reassigning or timing it out and the overall task still completing](../images/agent-orchestration/1785832883896-51775894.png)

*This is exactly why orchestration improves reliability: a single failing agent does not have to derail the entire multi-agent task.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The orchestrator keeps a task queue and a status table. It sends sub tasks to worker agents through MCP clients and collects their results into one output.

![An orchestrator managing a task queue assigning work to two agents and aggregating their results](../images/agent-orchestration/1785832885507-429251789.png)

*This end-to-end view is exactly how agent orchestration fits within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- Multi-agent collaboration in the previous lesson is the peer style that orchestration replaces when the team grows.
- Multi-server orchestration in the Advanced MCP Concepts module covered one host using many servers. Here the servers are agents.
- Timeouts and reconnection strategies from the Transport Mechanisms module set how long the orchestrator waits.
- The next lesson covers dynamic tool routing where the choice of tool or worker is made at run time for each request.

### 5.3 Scalability considerations

The orchestrator is a single point of failure. Store its task state in a database or a durable workflow engine so another instance can resume after a crash. Limit how many sub tasks run at once with a semaphore so a big job does not overload the workers or hit model rate limits.

### 5.4 Where it fits in production

Production orchestrators sit behind an API. They receive a job and fan out to worker agents running as remote MCP servers. They stream progress to the user and return a merged result. The same worker servers are often shared by several orchestrators.

---

## 6. Examples

### 6.1 Beginner example

Before it can assign work the orchestrator must know which agent does what. This example builds a registry from each worker server's tool list and sends each sub task to the right worker.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

translator = MCPServer("translator-agent")
summariser = MCPServer("summariser-agent")


@translator.tool()
def translate_to_hindi(text: str) -> str:
    """Translate short English text to Hindi."""
    return {"Your order has shipped": "Aapka order bhej diya gaya hai"}.get(text, text)


@summariser.tool()
def summarise(text: str) -> str:
    """Return the first sentence of a text."""
    return text.split(". ")[0] + "."


async def build_registry(servers: list[MCPServer]) -> dict[str, MCPServer]:
    registry = {}
    for server in servers:
        async with Client(server) as client:
            for tool in (await client.list_tools()).tools:
                registry[tool.name] = server
    return registry


async def assign(registry: dict[str, MCPServer], tool: str, args: dict) -> str:
    server = registry[tool]
    async with Client(server) as client:
        result = await client.call_tool(tool, args)
    return f"{server.name} -> {result.content[0].text}"


async def main():
    registry = await build_registry([translator, summariser])
    print("registry:", {tool: server.name for tool, server in registry.items()})
    print(await assign(registry, "summarise", {"text": "Your order has shipped. It reaches Indore on Friday."}))
    print(await assign(registry, "translate_to_hindi", {"text": "Your order has shipped"}))


asyncio.run(main())
```

```text
registry: {'translate_to_hindi': 'translator-agent', 'summarise': 'summariser-agent'}
summariser-agent -> Your order has shipped.
translator-agent -> Aapka order bhej diya gaya hai
```

### 6.2 Intermediate example

Section 7 adds what real orchestration needs: parallel fan out and a timeout per call and a fallback worker and a status table. The primary news agent takes 5 seconds and the timeout is 1 second. The orchestrator switches to the backup and still finishes the whole report in under 2 seconds.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Microsoft Research's Magentic-One has an orchestrator agent that directs four workers: a web surfer and a file surfer and a coder and a terminal agent. The orchestrator keeps a ledger of facts and the plan and checks progress after each step. When progress stalls it revises the plan and reassigns work. This is the same assign and track and recover loop shown in this lesson with a model as the orchestrator.

---

## 7. Code Implementation

### 7.1 Complete implementation

This orchestrator runs three due diligence sub tasks in parallel across four worker MCP servers. The workers use asyncio.sleep to stand in for slow model calls and APIs.

```python
import asyncio
import logging
import time

from mcp import Client
from mcp.shared.exceptions import MCPError
from mcp.server.mcpserver import MCPServer

logging.getLogger("mcp").setLevel(logging.WARNING)

finance = MCPServer("finance-agent")
news = MCPServer("news-agent")
news_backup = MCPServer("news-agent-backup")
compliance = MCPServer("compliance-agent")


@finance.tool()
async def analyse_financials(company: str) -> str:
    """Summarise revenue and profit trends."""
    await asyncio.sleep(0.2)
    return f"{company}: revenue up 18 percent, profit margin 11 percent"


@news.tool()
async def scan_news(company: str) -> str:
    """Summarise recent news coverage."""
    await asyncio.sleep(5)
    return f"{company}: no major news"


@news_backup.tool()
async def scan_news_backup(company: str) -> str:
    """Summarise recent news coverage from a second source."""
    await asyncio.sleep(0.3)
    return f"{company}: new plant announced in Pune"


@compliance.tool()
async def check_compliance(company: str) -> str:
    """Check filings and penalties."""
    await asyncio.sleep(0.1)
    return f"{company}: all annual filings on time"


WORKERS = {
    "financials": [(finance, "analyse_financials")],
    "news": [(news, "scan_news"), (news_backup, "scan_news_backup")],
    "compliance": [(compliance, "check_compliance")],
}


async def call_worker(server: MCPServer, tool: str, company: str, timeout: float) -> str | None:
    async with Client(server) as client:
        try:
            result = await client.call_tool(tool, {"company": company}, read_timeout_seconds=timeout)
        except MCPError:
            return None
    return result.content[0].text


async def run_subtask(name: str, company: str, status: dict, timeout: float = 1.0) -> str:
    for attempt, (server, tool) in enumerate(WORKERS[name], start=1):
        status[name] = f"running on {server.name}"
        finding = await call_worker(server, tool, company, timeout)
        if finding is not None:
            status[name] = f"done by {server.name} (attempt {attempt})"
            return finding
        print(f"{name}: {server.name} timed out, trying next worker")
    status[name] = "failed"
    return f"{name}: unavailable"


async def orchestrate(company: str) -> None:
    status: dict[str, str] = {}
    start = time.perf_counter()
    findings = await asyncio.gather(*(run_subtask(name, company, status) for name in WORKERS))
    elapsed = time.perf_counter() - start
    for name, state in status.items():
        print(f"{name:<11} {state}")
    print("report:")
    for line in findings:
        print(" -", line)
    print(f"finished in under 2 s: {elapsed < 2}")


asyncio.run(orchestrate("Sahyadri Foods"))
```

```text
news: news-agent timed out, trying next worker
financials  done by finance-agent (attempt 1)
news        done by news-agent-backup (attempt 2)
compliance  done by compliance-agent (attempt 1)
report:
 - Sahyadri Foods: revenue up 18 percent, profit margin 11 percent
 - Sahyadri Foods: new plant announced in Pune
 - Sahyadri Foods: all annual filings on time
finished in under 2 s: True
```

### 7.2 Code explanation

- WORKERS is the registry with an ordered list of workers per sub task. The first entry is the primary and later entries are fallbacks.
- call_worker passes read_timeout_seconds to call_tool. When the worker is too slow the client raises MCPError and call_worker returns None. The error is caught inside the async with block so the client session closes cleanly.
- run_subtask tries each worker in order and updates the status table so the orchestrator always knows where each sub task stands.
- asyncio.gather fans out all three sub tasks at once. The slow news worker does not delay finance or compliance.
- If every worker for a sub task fails the report says unavailable for that part instead of failing the whole job.
- The last line checks the total time. Without the timeout the report would wait the full 5 seconds for the slow worker.

### 7.3 Best coding practices

- Give every worker call a timeout. Never wait forever on another agent.
- Keep status per sub task so you can show progress and debug failures.
- Return partial results with a clear note rather than failing the whole job.
- Make worker tools idempotent so retrying on a fallback does not duplicate side effects.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK for worker servers and the orchestrator's clients.
- asyncio or anyio for fan out with timeouts.
- OpenAI Agents SDK where an agent can be turned into a tool for a manager agent.
- langgraph-supervisor for a supervisor agent that routes work to worker agents in LangGraph.

### 8.2 Frameworks

Google's Agent Development Kit provides sequential and parallel and loop workflow agents for code style orchestration and also lets a model agent delegate to sub agents. Amazon Bedrock supports multi-agent collaboration with a supervisor agent. Temporal is often used underneath for durable task state.

### 8.3 Tools

Tracing tools such as Langfuse and LangSmith show the orchestrator's span with each worker's span inside it. That view answers the key question in orchestration debugging: which worker was slow or wrong.

### 8.4 When to use each

| Situation | Orchestrator type |
|---|---|
| Sub tasks known in advance such as a fixed report | Code orchestrator with parallel fan out |
| Sub tasks depend on the request such as open research | Model orchestrator that plans and delegates |
| Long jobs that must survive restarts | Durable workflow engine under either type |
| Two or three agents that rarely fail | Simple collaboration may be enough |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One place knows the full state so monitoring and debugging are simpler.
- Parallel fan out cuts total time to roughly the slowest sub task.
- Timeouts and fallbacks keep one bad worker from breaking the job.

### 9.2 Drawbacks

- The orchestrator is a single point of failure unless its state is durable.
- A model orchestrator adds planning cost and can split work badly.
- Workers only see their own sub task so they cannot use context from other workers.

### 9.3 Trade-offs

Central orchestration trades some flexibility and a possible bottleneck for control and visibility. Choreography where agents react to events scales without a central owner but is much harder to trace. Most teams start with orchestration.

### 9.4 Common mistakes

- No timeouts so one hung worker blocks the whole job.
- Running independent sub tasks one after another instead of in parallel.
- Keeping task state only in memory so a crash loses all progress.

---

## 10. Best Practices

### 10.1 Industry standards

Use a clear owner for each job and a timeout per worker call and a status record per sub task. Show users progress and which parts of a result are missing.

### 10.2 Optimization techniques

Limit concurrency with a semaphore. Cache worker results that do not change often. Use a small model for workers with narrow jobs and a stronger model only for planning and final merging.

### 10.3 Performance recommendations

Set timeouts from measured worker latency such as the 99th percentile plus a margin. Reuse client sessions to long lived worker servers instead of reconnecting for every call.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's Research feature uses a lead agent that plans and starts parallel subagents and then combines their findings. Its engineering write up discusses how the lead agent must give each subagent a clear objective and output format.

### 11.2 OpenAI

The OpenAI Agents SDK documents a manager pattern where a central agent calls specialist agents exposed as tools and keeps control of the conversation.

### 11.3 Microsoft

Magentic-One uses an orchestrator with task and progress ledgers to direct specialist agents and re-plan when progress stalls.

### 11.4 Google

Google's Agent Development Kit offers workflow agents for sequential and parallel and looping orchestration of sub agents.

### 11.5 Amazon

Amazon Bedrock multi-agent collaboration lets a supervisor agent break a request into parts and route them to specialist agents.

### 11.6 LangChain

LangGraph provides supervisor and hierarchical multi-agent patterns and a langgraph-supervisor package that builds them.

### 11.7 Production architecture

A typical production setup has an API that creates a job and an orchestrator that stores job and sub task state durably. It fans out to worker agents on remote MCP servers with timeouts and fallbacks. It merges the results with a model and streams progress to the user.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Turn the due diligence orchestrator into a model style orchestrator that decides which sub tasks a company needs.

### 12.2 Step-by-step implementation

1. Add a planner function that returns the list of sub task names. Return all three for a private company and only news and compliance for a listed company.
2. Build WORKERS automatically from list_tools on each server as in the beginner example.
3. Add an asyncio.Semaphore so at most two sub tasks run at once and measure the new total time.
4. Make the backup news agent also time out and confirm the report shows news unavailable.
5. Write the status table to a JSON file after every change so a restarted orchestrator could resume.

### 12.3 Production-ready approach

Run workers as Streamable HTTP servers. Keep long lived client sessions. Store job state in Postgres or a workflow engine. Use a model to merge findings into a report that cites which worker produced each part.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is letting a timeout or tool error escape from inside the client context so the whole fan out fails with an exception group. Catch errors per sub task as call_worker does. Another is a status table that never records a failure so the job looks stuck forever.

### 13.2 Debugging techniques

Look at the status table and the trace for the slow or failed sub task first. Call that worker directly with the same input to see if the problem is the worker or the orchestration.

### 13.3 Monitoring

Track job duration and per worker latency and timeout rate and fallback rate. A rising fallback rate means a primary worker is degrading.

### 13.4 Logging

Log job id and sub task and worker and attempt number and outcome and duration for every assignment.

### 13.5 Security

Workers should get only the data their sub task needs. Authenticate the orchestrator to every worker server. Treat worker output as untrusted text before merging it into prompts.

### 13.6 Cost optimization

Skip sub tasks the job does not need and cache stable results. Cancel work that is no longer needed so workers stop spending tokens.

---

## 14. Summary

### 14.1 Key takeaways

- An orchestrator owns the job and assigns sub tasks to worker agents behind MCP servers.
- Fan out in parallel with a timeout per call and fall back to another worker on failure.
- Track status per sub task and return partial results honestly.

### 14.2 Important points to remember

- Make orchestrator state durable because it is a single point of failure.
- Catch worker errors per sub task so one failure does not sink the job.
- The next lesson covers dynamic tool routing which chooses the right tool or worker for each request at run time.

### 14.3 Quick revision

Orchestration means one owner that builds a registry and fans out sub tasks with timeouts and falls back on failure and tracks status and merges results. The next lesson covers dynamic tool routing.

