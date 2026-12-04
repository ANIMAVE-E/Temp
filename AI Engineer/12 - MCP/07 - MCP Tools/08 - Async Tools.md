# Async Tools

*AI Engineer › MCP › MCP Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/async-tools

The previous lesson covered tool results and how a tool hands its output back to the client. This lesson covers async tools. These are tools whose work takes a noticeable amount of time so they keep the client informed with progress updates and can be stopped midway.

![A long-running tool sending progress notifications before a final result when complete](../images/async-tools/1785826699696-673766626.png)

*This is exactly what an async tool does: keep the client informed with progress notifications throughout a genuinely long-running operation.*

---

## 1. Introduction

### 1.1 What is it?

In MCP every tool call is a request that gets exactly one response. An async tool (often called a long-running tool) is a tool whose work takes seconds or minutes before that response is ready. While it works it sends progress notifications so the client knows it is alive. The client can also cancel it if the result is no longer needed.

### 1.2 Why does it exist?

Some real operations such as processing a large file or running a complex analysis cannot finish instantly. Without progress updates the user stares at a frozen screen and the client cannot tell a slow tool from a dead one.

### 1.3 Why should you learn it?

Any tool wrapping a slow real-world operation needs to be designed as an async tool to avoid leaving the client waiting silently with no feedback.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A food delivery app showing order placed preparing and out for delivery feels far more reassuring than a single silent wait until the food arrives. An async tool gives a client this same kind of ongoing visibility into a long-running operation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A tool processing a large dataset might take two full minutes and without progress feedback the user has no way of knowing whether it is still working or has silently failed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A synchronous tool that blocks silently for a long time creates a poor experience and without a proper timeout covered back in Module 5 could even be mistaken for a failure.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Async tool | A tool whose work takes noticeable time and which reports progress along the way |
| Progress token | An id the client puts in the request _meta field to say it wants progress updates for that request |
| Progress notification | A notifications/progress message carrying the progress token plus progress and optional total and message (notifications were covered in Module 4) |
| Cancellation | A notifications/cancelled message from the client asking the server to stop a request that is still running |

### 3.2 Fundamental principles

A synchronous tool taking two minutes leaves the client blocked with no feedback at all a poor experience for both the user and the AI model.

![A synchronous tool taking two minutes leaving the client blocked with no feedback](../images/async-tools/1785826702177-408160549.png)

*This exact problem is what async tools through progress notifications are specifically designed to solve.*

### 3.3 Important components

- Progress notifications which keep the client informed while the tool works.
- The progress token which links each notification to the request it belongs to.
- Cancellation which lets the client stop work it no longer needs.
- The final result which still arrives as the normal response to the original tools/call request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The AI model decides to call a tool that is expected to take a while.
> - The client sends tools/call and includes a progressToken in the request _meta field.
> - The tool starts working and sends a notifications/progress message at each meaningful milestone. Each message carries the same progressToken and a progress value that must increase every time.
> - The host shows this progress to the user for example as a progress bar.
> - When the work is done the server sends the normal tools/call response with the final result. If the client sent notifications/cancelled first the server stops and no result is expected.

### 4.2 Internal processing

An async tool can report step 1 of 5 then step 2 of 5 and so on until step 5 of 5. The total field is optional. If the tool does not know the total in advance it can send only a growing progress number such as rows processed so far.

![An async tool reporting step 1 of 5 step 2 of 5 and step 5 of 5 complete](../images/async-tools/1785826703883-464742386.png)

*This step-by-step progress reporting is exactly what gives a client meaningful granular visibility into how a long-running tool is actually progressing.*

### 4.3 Data flow

Cancellation is a notification and not a request. The client sends notifications/cancelled with the requestId of the running call and an optional reason. The server should stop the work and free its resources. It does not send a reply to the cancellation itself. Because messages cross the network a result may still arrive just after the client cancelled and the client should simply ignore it.

![A client sending a cancel request to a long-running tool that stops gracefully before completion](../images/async-tools/1785826705563-455966641.png)

*This cancellation capability is exactly what lets a user or application abandon an operation that is no longer needed rather than being forced to wait it out.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An async tool handler on the server sends progress notifications throughout its execution followed by the final result once it genuinely completes.

![A host connecting through a client to a server async tool handler sending progress notifications then a final result](../images/async-tools/1785826707142-622358991.png)

*This end-to-end view is exactly how an async tool fits within the broader architecture relying directly on the notification mechanism covered back in Module 4.*

### 5.2 Component interaction

- The next lesson covers tool permissions which control what actions the AI model is allowed to take.
- This builds directly on notifications covered in Module 4 since progress and cancellation are both notifications.
- It also connects to timeouts covered in Module 5. A long-running tool needs a larger timeout budget. The MCP specification lets a client reset its timeout clock when a progress notification arrives but it should still enforce a maximum total time.

### 5.3 Scalability considerations

A server built on asyncio can run many long tool calls at the same time because each call waits without blocking the event loop. Truly heavy work such as CPU bound number crunching should still go to a worker process or a job queue so one call does not slow down every other client.

### 5.4 Where it fits in production

Production tools wrapping data processing report generation or any other genuinely slow operation are implemented as async tools.

---

## 6. Examples

### 6.1 Beginner example

A simple async tool that processes rows and reports progress every 10 rows. The client passes a progress_callback to call_tool which tells the SDK to send a progress token and prints each update as it arrives. Section 7 shows the full runnable version of this example.

### 6.2 Intermediate example

A report builder that the client cancels after half a second. The tool catches the cancellation to clean up and then re raises it so the SDK can finish the request properly.

```python
import asyncio

import anyio
from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("Report Server")


@mcp.tool()
async def build_report(steps: int, ctx: Context) -> str:
    """Build a report in several slow steps"""
    try:
        for step in range(1, steps + 1):
            await asyncio.sleep(0.2)
            await ctx.report_progress(step, steps, f"Finished step {step}")
        return f"Report ready after {steps} steps"
    except asyncio.CancelledError:
        print("server: cancelled, cleaning up temp files")
        raise


async def show_progress(progress: float, total: float | None, message: str | None) -> None:
    print(f"client: {message} ({progress:.0f}/{total:.0f})")


async def main() -> None:
    async with Client(mcp) as client:
        with anyio.move_on_after(0.5) as scope:
            await client.call_tool("build_report", {"steps": 5}, progress_callback=show_progress)
        if scope.cancelled_caught:
            print("client: gave up waiting and cancelled the call")
        await asyncio.sleep(0.3)


if __name__ == "__main__":
    asyncio.run(main())

```

Running this prints the following. The client sees two progress updates and then cancels. The server notices the cancellation and cleans up before the client prints its own message.

```text
client: Finished step 1 (1/5)
client: Finished step 2 (2/5)
server: cancelled, cleaning up temp files
client: gave up waiting and cancelled the call
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data analysis tool that profiles a 5 GB CSV reports progress as a percentage of bytes read. The host shows a live progress bar during the multi-minute run. If the user closes the chat the host cancels the call and the server stops reading the file instead of finishing work nobody will see.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example built with the official MCP Python SDK. In version 2 of the SDK the old FastMCP class is called MCPServer and lives in mcp.server.mcpserver. The script starts the server and an in-process client in the same file so you can run it with a plain python command.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("Processing Server")


@mcp.tool()
async def process_dataset(rows: int, ctx: Context) -> str:
    """Process a dataset with a given number of rows, reporting progress"""
    for i in range(1, rows + 1):
        await asyncio.sleep(0.01)
        if i % 10 == 0:
            await ctx.report_progress(i, rows, f"Processed {i} of {rows} rows")
    return f"Processed {rows} rows successfully"


async def show_progress(progress: float, total: float | None, message: str | None) -> None:
    print(f"progress {progress:.0f}/{total:.0f}: {message}")


async def main() -> None:
    async with Client(mcp) as client:
        result = await client.call_tool(
            "process_dataset", {"rows": 50}, progress_callback=show_progress
        )
        print(result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
progress 10/50: Processed 10 of 50 rows
progress 20/50: Processed 20 of 50 rows
progress 30/50: Processed 30 of 50 rows
progress 40/50: Processed 40 of 50 rows
progress 50/50: Processed 50 of 50 rows
Processed 50 rows successfully
```

### 7.2 Code explanation

- The tool is an async def function so asyncio.sleep and other awaits never block the server while it waits.
- The ctx: Context parameter is injected by the SDK and is not part of the tool's input schema that the model sees.
- ctx.report_progress(progress, total, message) sends a notifications/progress message. It only reaches the client if the client asked for progress by sending a progress token.
- Passing progress_callback to call_tool makes the client SDK add that progress token and call your function for every update.
- The return value still travels as the normal tools/call result after all the progress updates.

### 7.3 Best coding practices

- Report progress at meaningful regular intervals rather than only once at the very end.
- Always make the progress value go up. Never send the same or a smaller number again.
- Catch asyncio.CancelledError only to clean up and then re raise it.
- Keep progress messages short and free of secrets because hosts show them to users and write them to logs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK whose MCPServer Context object provides report_progress (FastMCP in older 1.x versions).
- The official TypeScript SDK which offers the same progress and cancellation support for Node servers.
- Python asyncio or anyio for writing non-blocking long-running tool logic.

### 8.2 Frameworks

Host applications commonly render progress notifications as a live progress indicator in their user interface.

### 8.3 Tools

MCP Inspector displays incoming progress notifications live during a long-running tool call useful for testing.

### 8.4 When to use each

Use progress reporting whenever a tool realistically takes more than a couple of seconds and keep quick operations simple. For work that runs for many minutes or must survive a dropped connection newer MCP specification revisions add tasks. First added as an experimental feature in the 2025-11-25 revision a task lets the client start the work and fetch the result later instead of holding one request open the whole time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Async tools give meaningful ongoing visibility into long-running operations.
- Cancellation lets a user or application abandon an operation that is no longer needed.

### 9.2 Drawbacks

- Implementing progress reporting and cancellation adds complexity compared to a simple synchronous tool.
- Overly frequent progress updates can add unnecessary notification overhead.

### 9.3 Trade-offs

Async tools trade some added implementation complexity for a dramatically better experience during genuinely long-running operations.

### 9.4 Common mistakes

- Implementing a genuinely slow operation as a simple synchronous tool leaving the client blocked with no feedback.
- Reporting progress so frequently that it adds meaningful overhead without proportional benefit.

---

## 10. Best Practices

### 10.1 Industry standards

A common rule of thumb is to add progress reporting to any tool expected to take more than a couple of seconds. Anything that can run for many minutes should also support cancellation and a hard upper time limit on the server.

### 10.2 Optimization techniques

Space out progress updates. One update per second or one per meaningful milestone is plenty. Sending a notification for every single row of a million row file only adds message overhead.

### 10.3 Performance recommendations

Check for cancellation between chunks of work and release locks and file handles in a finally block so a cancelled call frees server resources straight away.

---

## 11. Real Company Usage

### 11.1 Google

Google's open source Gemini CLI can connect to MCP servers as tool providers. When such a client calls a slow tool the user sees progress only if the server reports it. That is why server authors add progress updates to long tools.

### 11.2 OpenAI

The OpenAI Agents SDK and the Responses API can both use MCP servers as tools. A long tool call there still follows the same MCP rules for progress and cancellation described in this lesson.

### 11.3 Anthropic

Anthropic created MCP and its hosts such as Claude Desktop and Claude Code connect to MCP servers. The protocol's progress and cancellation notifications come from the official specification that these hosts and the official SDKs implement.

### 11.4 Data platform teams

Data teams that expose warehouse queries or file conversions through MCP are a typical case. Their queries can run for minutes so progress updates and cancellation stop users from firing the same expensive query again and again.

### 11.5 Amazon Web Services

AWS publishes a set of open source MCP servers for its services. Operations on cloud resources such as deployments can take minutes and are a natural fit for progress reporting.

### 11.6 Microsoft

GitHub Copilot in Visual Studio Code can use MCP servers in agent mode. Long tools such as builds or test runs are where progress updates and cancellation make the experience usable.

### 11.7 Production architecture

A typical production setup accepts the tool call quickly. It runs heavy work in a worker and streams progress back to the client. It honours cancellation and enforces a maximum run time so no call can hold resources forever.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an async tool that reports progress across several steps and supports being cancelled midway.

### 12.2 Step-by-step implementation

1. Build a tool that simulates a five step operation with asyncio.sleep between steps.
2. Call ctx.report_progress with step and total and a short message after each step.
3. Connect a Client with a progress_callback that prints each update as it arrives.
4. Wrap the call in anyio.move_on_after to cancel it midway and confirm the server's cleanup code runs.

### 12.3 Production-ready approach

A production-ready approach implements progress reporting and cancellation for any genuinely long-running tool never leaving a client blocked silently.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a tool that sends progress updates but never returns because an exception is swallowed inside the loop. The client then waits until its timeout fires. Another is calling report_progress and wondering why nothing shows up. Progress only reaches a client that sent a progress token.

### 13.2 Debugging techniques

When a long call seems stuck check the server logs for the last progress value and for exceptions. MCP Inspector shows each progress notification as it arrives which makes it easy to see where the tool stopped moving.

### 13.3 Monitoring

Track how long each long-running tool takes and how often it is cancelled. A rising cancel rate usually means the tool is too slow for users and needs to be split up or made faster.

### 13.4 Logging

Log the start and the end of every long call with its request id. Log progress at a lower level so the full timeline can be rebuilt without flooding the logs.

### 13.5 Security

Never put secrets or personal data in progress messages because hosts display them and often log them. Enforce a maximum run time and a limit on parallel long calls per client so one client cannot tie up all server workers.

### 13.6 Cost optimization

Supporting cancellation lets unwanted long-running work stop early. That saves compute and paid API calls the tool would otherwise make for a result nobody reads.

---

## 14. Summary

### 14.1 Key takeaways

- An async tool handles a slow operation and reports progress until it returns its final result.
- Progress notifications carry the client's progress token plus an increasing progress value and an optional total and message.
- Cancellation is a notifications/cancelled message and the server should stop and clean up when it arrives.

### 14.2 Important points to remember

- Add progress reporting to any tool expected to take more than a couple of seconds.
- In MCP Python SDK 2.x use MCPServer and Context.report_progress and pass progress_callback on the client.
- The next lesson covers tool permissions which control what the AI model is allowed to do.

### 14.3 Quick revision

An async tool handles a long-running operation. It reports progress through notifications and supports cancellation until it returns its final result as the normal tool response. The next lesson covers tool permissions which control what actions the AI model is allowed to take.

