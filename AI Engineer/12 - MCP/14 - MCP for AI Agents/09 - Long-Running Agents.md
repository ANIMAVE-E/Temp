# Long Running Agents in MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/long-running-agents

The previous lesson covered dynamic tool routing which picks the right tools for each request. So far every tool call in this module finished in a second or two. Real agent work such as auditing ten thousand invoices or researching fifty companies or migrating a codebase can take minutes or hours. This lesson covers long running agents with MCP: progress notifications for slow calls and the start then poll job pattern and checkpoints that let work resume after a crash.

![An agent starting a task that runs for hours rather than seconds checking in periodically](../images/long-running-agents/1785833057605-780926075.png)

*This is exactly what a long running agent needs to handle: work that spans a meaningful stretch of time requiring periodic check-ins rather than one immediate response.*

---

## 1. Introduction

### 1.1 What is it?

A long running agent is an agent whose task outlives a single request and response. The work may take longer than an HTTP timeout or a model's context window or the life of one server process. Designing for this means three things. The caller must see progress. The work must be split into steps whose results are saved. A restarted process must continue from the last saved step instead of starting again.

### 1.2 Why does it exist?

A blocking tools/call that runs for an hour is fragile. The network drops and the client times out and the server gets redeployed and the user closes the laptop. Anything that was only in memory is lost and the agent repeats work it already paid for. Long running design turns one fragile call into a durable job that survives all of these.

### 1.3 Why should you learn it?

Products such as deep research and background coding agents run for many minutes by design. Batch jobs over thousands of records are common in Indian fintech and e-commerce back offices. Knowing how to checkpoint and resume and report progress is what separates a demo from a system that can be trusted with a night long job.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chartered accountant firm in Ahmedabad audits a client's year of invoices over several days. Each evening the junior marks in the register which invoices are checked. If she is on leave the next morning a colleague opens the register and continues from the first unmarked invoice. Nobody rechecks the first five hundred. The register is the checkpoint and anyone can resume from it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An agent checks GST details on 20,000 invoices and each check calls a model and an API. A single blocking call would run for hours and any deploy or crash would throw away all progress and double the bill. The fix is a job: the agent starts it and gets a job id at once. A worker checks invoices one by one and saves each result. The agent polls for status and a crashed worker resumes from the first unchecked invoice.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Long running sessions in the Context Management module kept one MCP session alive for a long time. Async tools in the MCP Tools module let a tool run without blocking the server. Workflows and orchestration in this module described what to run. Long running design makes sure that work survives restarts and stays visible across many sessions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Progress notification | An MCP notifications/progress message a server sends during a call that carries a progress token |
| Job | A unit of long work with an id and stored state that outlives the request that started it |
| Start then poll | One tool starts the job and returns an id and other tools return status and results later |
| Checkpoint | Saved results of completed steps so work can resume after a failure |
| Idempotent step | A step that gives the same outcome if run twice so a retry after a crash is safe |
| Compaction | Summarising old conversation so a long agent run fits in the model's context window |

### 3.2 Fundamental principles

A short task can live in one request and keep state in memory. A long task must keep its state outside the process. Save after every step and make steps idempotent and give the caller a way to ask how far the work has gone.

![A short-lived task completing in seconds compared with a long-running task spanning hours or days](../images/long-running-agents/1785833059511-240974640.png)

*This comparison is exactly why long running agents need different design: the assumptions that work for a quick task break down over an extended execution time.*

### 3.3 Important components

- Job store: a database table with job status and one row per work item and its result.
- Front door tools: start and status and result tools on an MCP server.
- Worker: a separate process that takes pending items and saves each result as it goes.
- Progress channel: MCP progress notifications for calls that are slow but still finish in one request.
- Context management: notes and summaries so the agent itself can continue across many model calls without losing track.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent calls start_audit with the invoice list. The server stores the job and items and returns a job id immediately.
> - A worker picks up pending items and processes them one at a time and saves each result.
> - The agent or the user calls audit_status whenever it wants to see done and total.
> - If the worker crashes a new worker starts and only picks items that have no result yet.
> - When all items are done the job is marked done and audit_result returns the findings.

### 4.2 Internal processing

MCP gives two building blocks for long work. During a single call a client can attach a progress token and the server sends notifications/progress messages with progress and total and an optional message. The Python SDK exposes this as ctx.report_progress on the server and progress_callback on the client. For work that outlives a call the portable approach is the start then poll pattern built from ordinary tools. The 2025-11-25 MCP specification also added an experimental Tasks feature for call now and fetch the result later. This part of the protocol is still evolving so check what your SDK version supports before relying on it.

![An agent starting a long running task periodically saving checkpoints and resuming from the last one if interrupted](../images/long-running-agents/1785833060958-157022217.png)

*This flow is exactly the standard long running agent pattern making extended tasks resilient to interruption rather than fragile.*

### 4.3 Data flow

After a crash the new worker reads the job store and skips every item that already has a result. Only unfinished items are processed again. Because each item's update only writes when its result is still empty a duplicate worker cannot overwrite a finished item.

![An agent process crashing restarting from its last saved checkpoint and the task continuing without starting over](../images/long-running-agents/1785833062579-517584511.png)

*This is exactly what makes long running agents practical: without checkpointing any interruption would waste all prior progress.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The agent talks to an MCP server that acts as the front door. The server writes jobs to a store. Workers read pending items from the store and write results back. Status and result tools read the same store.

![An agent periodically saving progress into a checkpoint store allowing resumption from any saved checkpoint](../images/long-running-agents/1785833064095-404282426.png)

*This end-to-end view is exactly how long running agents fit within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- Async tools from the MCP Tools module and long running sessions from the Context Management module are the in session building blocks.
- Timeouts and keep alive and reconnection strategies from the Transport Mechanisms module explain why one very long call is fragile.
- Agent workflows and orchestration earlier in this module often run inside a durable job like this one.
- The next lesson covers autonomous agents that keep working toward goals with little human input which makes durability essential.

### 5.3 Scalability considerations

Many workers can share the job store if each one claims items atomically. A queue such as SQS or Redis streams or a workflow engine such as Temporal handles claiming and retries and timeouts for you. Keep items small so a crash loses at most a few seconds of work.

### 5.4 Where it fits in production

In production the MCP server and the workers are separate deployments. The server stays fast and stateless and only reads and writes the job store. Workers scale with the backlog. Users see progress in the app and can come back hours later with the job id.

---

## 6. Examples

### 6.1 Beginner example

For a call that takes seconds to minutes the simplest improvement is progress notifications. The tool reports after each document and the client prints each update while it waits. A host would show this as a progress bar.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

server = MCPServer("indexer")


@server.tool()
async def index_documents(count: int, ctx: Context) -> str:
    """Index a batch of documents and report progress after each one."""
    for done in range(1, count + 1):
        await asyncio.sleep(0.05)
        await ctx.report_progress(done, count, f"indexed doc {done}")
    return f"indexed {count} documents"


async def show_progress(progress: float, total: float | None, message: str | None) -> None:
    print(f"progress {progress:.0f}/{total:.0f}: {message}")


async def main():
    async with Client(server) as client:
        result = await client.call_tool("index_documents", {"count": 3}, progress_callback=show_progress)
        print(result.content[0].text)


asyncio.run(main())
```

```text
progress 1/3: indexed doc 1
progress 2/3: indexed doc 2
progress 3/3: indexed doc 3
indexed 3 documents
```

### 6.2 Intermediate example

Progress notifications do not help if the process dies. Section 7 builds a durable GST audit job with the start then poll pattern and a SQLite job store. The worker is stopped after three invoices to simulate a crash. A second worker run finishes only the remaining two.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Cloud coding agents such as OpenAI Codex run each task in its own sandbox in the background for many minutes and let you check on it later. Deep research features in ChatGPT and Gemini also run for several minutes while showing progress. Anthropic has written about harnesses for agents that span many context windows. Their approach keeps a progress file and commits work to git so each fresh session can see what was already done. All of these use the ideas in this lesson: start in the background and save progress outside the model and resume from it.

---

## 7. Code Implementation

### 7.1 Complete implementation

The gst-audit server exposes start_audit and audit_status and audit_result. The worker is a separate function that would run as its own process in production. The demo runs everything in one script so you can see the crash and resume.

```python
import asyncio
import json
import sqlite3
import uuid

from mcp import Client
from mcp.server.mcpserver import MCPServer

DB = "jobs.db"
server = MCPServer("gst-audit")


def db() -> sqlite3.Connection:
    conn = sqlite3.connect(DB)
    conn.execute("CREATE TABLE IF NOT EXISTS jobs (id TEXT PRIMARY KEY, status TEXT)")
    conn.execute(
        "CREATE TABLE IF NOT EXISTS items (job_id TEXT, invoice TEXT, result TEXT, "
        "PRIMARY KEY (job_id, invoice))"
    )
    return conn


@server.tool()
def start_audit(invoices: list[str]) -> str:
    """Queue a GST audit of many invoices and return a job id at once. Poll audit_status for progress."""
    job_id = uuid.uuid4().hex[:8]
    with db() as conn:
        conn.execute("INSERT INTO jobs VALUES (?, 'running')", (job_id,))
        conn.executemany("INSERT INTO items VALUES (?, ?, NULL)", [(job_id, i) for i in invoices])
    return job_id


@server.tool()
def audit_status(job_id: str) -> dict[str, str | int]:
    """Return how many invoices of a job are checked so far."""
    with db() as conn:
        status = conn.execute("SELECT status FROM jobs WHERE id = ?", (job_id,)).fetchone()[0]
        done, total = conn.execute(
            "SELECT COUNT(result), COUNT(*) FROM items WHERE job_id = ?", (job_id,)
        ).fetchone()
    return {"status": status, "done": done, "total": total}


@server.tool()
def audit_result(job_id: str) -> dict[str, str]:
    """Return the per invoice findings once the job is complete."""
    with db() as conn:
        rows = conn.execute("SELECT invoice, result FROM items WHERE job_id = ? ORDER BY invoice", (job_id,))
        return dict(rows.fetchall())


def check_invoice(invoice: str) -> str:
    return "mismatch in GSTIN" if invoice.endswith("3") else "ok"


async def worker(stop_after: int | None = None) -> None:
    processed = 0
    with db() as conn:
        pending = conn.execute("SELECT job_id, invoice FROM items WHERE result IS NULL ORDER BY invoice").fetchall()
    for job_id, invoice in pending:
        if stop_after is not None and processed == stop_after:
            print(f"worker crashed after {processed} invoices")
            return
        await asyncio.sleep(0.05)
        with db() as conn:
            conn.execute(
                "UPDATE items SET result = ? WHERE job_id = ? AND invoice = ? AND result IS NULL",
                (check_invoice(invoice), job_id, invoice),
            )
        processed += 1
    with db() as conn:
        conn.execute(
            "UPDATE jobs SET status = 'done' WHERE status = 'running' AND id NOT IN "
            "(SELECT job_id FROM items WHERE result IS NULL)"
        )
    print(f"worker finished, processed {processed} invoices")


async def call(client: Client, tool: str, args: dict):
    result = await client.call_tool(tool, args)
    return result.structured_content.get("result", result.structured_content)


async def main():
    async with Client(server) as agent:
        job_id = await call(agent, "start_audit", {"invoices": [f"INV-00{n}" for n in range(1, 6)]})
        print("job started")

        await worker(stop_after=3)
        print("status after crash:", await call(agent, "audit_status", {"job_id": job_id}))

        await worker()
        print("status after restart:", await call(agent, "audit_status", {"job_id": job_id}))
        print(json.dumps(await call(agent, "audit_result", {"job_id": job_id}), indent=1))


if __name__ == "__main__":
    asyncio.run(main())
```

```text
job started
worker crashed after 3 invoices
status after crash: {'status': 'running', 'done': 3, 'total': 5}
worker finished, processed 2 invoices
status after restart: {'status': 'done', 'done': 5, 'total': 5}
{
 "INV-001": "ok",
 "INV-002": "ok",
 "INV-003": "mismatch in GSTIN",
 "INV-004": "ok",
 "INV-005": "ok"
}
```

### 7.2 Code explanation

- start_audit only writes rows and returns a short job id. It never does the slow work so it returns instantly. Its description tells the model to poll audit_status.
- Each invoice is its own row. A NULL result means not done yet. This table is the checkpoint.
- The worker reads pending rows and saves each result in its own transaction right after the check so a crash loses at most one invoice.
- The UPDATE only writes where result IS NULL which makes the step idempotent. Two workers on the same invoice cannot overwrite each other's finished result.
- stop_after simulates a crash. The second worker call only finds two pending rows and processes just those.
- The job is marked done only when no item is pending. audit_status and audit_result read the same store so any session or agent with the job id can check on it.
- jobs.db stays on disk between runs. Delete it to start fresh.

### 7.3 Best coding practices

- Return a job id quickly and never hold a request open for hours.
- Save after every small step and make every step idempotent.
- Store the job id where the agent and the user can find it later such as in memory with MCP from earlier in this module.
- Add a cancel tool and check for cancellation between steps.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK for progress notifications and the job tools.
- SQLite or Postgres for job and item state.
- Celery or RQ or cloud queues such as SQS for running workers.
- Temporal for durable execution where workflow code itself resumes after a crash.

### 8.2 Frameworks

LangGraph has checkpointers that save graph state after every step to SQLite or Postgres. A run can then resume from its thread id after a crash or after waiting for human input. This is the same idea as the item table in section 7 applied to agent state. LangGraph is covered later in the course.

### 8.3 Tools

Workflow engine dashboards show each job with its history and retries. Tracing tools group all model and tool calls of a long run under one trace so you can see where time and tokens went.

### 8.4 When to use each

| Expected duration | Approach |
|---|---|
| Under a few seconds | Normal tool call |
| Seconds to a few minutes | Tool call with progress notifications and a generous timeout |
| Minutes to hours | Start then poll job with a job store and workers |
| Hours to days with human steps | Durable workflow engine or graph checkpointing |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Work survives crashes and deploys and network drops.
- Users and agents can check progress at any time from any session.
- Failed items can be retried without redoing finished ones which saves model cost.

### 9.2 Drawbacks

- More moving parts: a job store and workers and polling.
- Polling adds delay before the agent notices completion.
- Long runs drift. Data and instructions can change before the job ends.

### 9.3 Trade-offs

Durable jobs trade simplicity for reliability. Small items give fine grained resume but more database writes. Large items are cheaper to track but lose more work on a crash.

### 9.4 Common mistakes

- Keeping progress only in memory so a restart starts from zero.
- Steps that are not idempotent so a resume sends the same email or payment twice.
- A single blocking tool call that runs for an hour and dies on the first timeout.

---

## 10. Best Practices

### 10.1 Industry standards

Use the start then poll pattern for long work and report progress for medium work. Persist state after every step. Make steps idempotent with a natural key such as job id and item.

### 10.2 Optimization techniques

Process items in parallel with several workers that claim items atomically. Batch small items to reduce overhead. For the agent's own context write summaries and notes to a file or memory server and start fresh sessions instead of carrying an ever longer conversation.

### 10.3 Performance recommendations

Poll with growing intervals such as 2 then 4 then 8 seconds instead of a tight loop. Index the job store on job id and status.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI Codex runs coding tasks in the background in cloud sandboxes and the Deep Research feature runs multi minute research tasks while showing progress. The OpenAI API also has a background mode for long responses that you poll for the result.

### 11.2 Anthropic

Anthropic's engineering blog describes harnesses for long running coding agents that keep a progress log and use git history so each new context window can pick up where the last one stopped.

### 11.3 Google

Gemini Deep Research runs for several minutes and shows the steps it is taking while it browses and analyses sources.

### 11.4 Amazon

Amazon Bedrock AgentCore Runtime is designed to host agents with long running sessions in isolated environments.

### 11.5 Temporal

Temporal is widely used for durable execution. Its documentation and examples show AI agent loops written as workflows so that model and tool calls are retried and resumed after crashes.

### 11.6 LangChain

LangGraph checkpointers persist agent state after each step and the LangGraph Platform runs agents as background runs that clients can poll or stream.

### 11.7 Production architecture

A typical production setup has a stateless MCP front door with start and status and result and cancel tools. A durable job store or workflow engine sits behind it with autoscaled workers. Progress events reach the UI and every step is traced under the job id.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the GST audit into a job service that supports cancellation and parallel workers and progress events.

### 12.2 Step-by-step implementation

1. Add a cancel_audit tool that sets the job status to cancelled. Make the worker check the status before each invoice and stop.
2. Run two workers at once with asyncio.gather. Add a claimed_by column and claim each item with an UPDATE so two workers never process the same invoice.
3. Add an audit_progress tool that uses ctx.report_progress to stream updates while it waits up to 10 seconds for the job to finish.
4. Start a job with 50 invoices and stop the worker at a random point. Then check that a restart processes exactly the remaining ones.
5. Record the time each item finished and print the average items per second.

### 12.3 Production-ready approach

Move the job store to Postgres and the workers to a queue or Temporal. Deploy the MCP server separately over Streamable HTTP with authentication. Tie every job to the user who started it and expire results after a retention period.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a job stuck in running forever because the worker died after the last item but before marking the job done. Always recompute completion from the item table as section 7 does. Another is a duplicate side effect after resume because a step was not idempotent.

### 13.2 Debugging techniques

Query the item table for pending and failed items with their timestamps. Replay a single failed item in isolation. Check worker logs around the last saved checkpoint.

### 13.3 Monitoring

Track queue depth and items per second and job age and the number of jobs running longer than expected. Alert when a running job has made no progress for a set time.

### 13.4 Logging

Log job id and item and worker id and attempt and result for each step. A job's whole history should be readable from logs alone.

### 13.5 Security

Check that the caller owns a job before returning its status or results. Job ids should be hard to guess. Long jobs run with stored credentials so give workers only the scopes they need.

### 13.6 Cost optimization

Resuming from checkpoints avoids paying twice for model calls. Set a budget per job and stop it when the budget is spent. Cache results for items that appear in many jobs.

---

## 14. Summary

### 14.1 Key takeaways

- Long running agents keep task state outside the process so work survives crashes.
- Use MCP progress notifications for medium calls and the start then poll job pattern for long work.
- Checkpoint after every small idempotent step and resume only unfinished items.

### 14.2 Important points to remember

- Never hold one tool call open for hours.
- MCP Tasks are new and evolving so check your SDK and spec version.
- The next lesson covers autonomous agents that pursue goals with minimal human input.

### 14.3 Quick revision

Report progress during slow calls. For long work return a job id and save each step's result and let workers resume from the first unfinished step. Make steps idempotent. The next lesson covers autonomous agents.

