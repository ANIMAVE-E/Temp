# Streaming in MCP

*AI Engineer › Prompting & APIs › API Production Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/streaming

The previous lesson covered batching where several JSON-RPC messages travel together in one round trip. This lesson covers streaming which works the other way. One request stays open for a long operation and the server sends updates back over time before the final response.

![A server sending chunk 1 chunk 2 and a final message to a client](../images/streaming/1785824653221-903836110.png)

*This diagram shows streaming delivering data incrementally over time.*

---

## 1. Introduction

### 1.1 What is it?

In MCP streaming means a server sends messages back to the client while a request is still running instead of staying silent until the end. The main tool for this is the progress notification. It is a JSON-RPC notification with the method notifications/progress that says how far a long operation has got. The request still ends with exactly one normal response that carries the final result.

### 1.2 Why does it exist?

Some tools take a long time. Parsing a big CSV or running a test suite or crawling a website can take minutes. Without updates the host and the user cannot tell a slow tool from a stuck one. The client may even time out and cancel a request that was working fine. Progress notifications fix this by giving regular signs of life and a rough sense of how much is left.

### 1.3 Why should you learn it?

Any real MCP server that does heavy work needs progress reporting so that hosts can show a progress bar and keep their timeouts happy. It builds directly on the notifications lesson earlier in this module and it prepares you for the transport lessons in the next module where you will see how these messages travel over stdio and HTTP.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A pizza delivery tracker that shows live status updates order placed in the oven out for delivery feels far more reassuring than a single silent wait followed by a final delivery. Streaming gives an MCP client this same kind of live incremental visibility into a long-running operation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A tool that processes a large file might take thirty seconds to complete and without streaming the user sees nothing at all during that entire time creating a poor unresponsive-feeling experience.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Long-running operations without any incremental feedback feel broken or frozen to a user even when they are actually working correctly in the background.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Progress token | A unique value the client puts in the request's _meta.progressToken to ask for progress updates on that request |
| Progress notification | A notifications/progress message with progressToken and progress and optional total and message |
| progress | A number that must increase with every notification for the same token |
| total | The optional expected final value such as 10 steps or 1000 rows. Leave it out when the total is unknown |
| Final response | The single JSON-RPC response that ends the request and carries the actual result |
| Cancellation | A notifications/cancelled message the client can send to stop a long request it no longer needs |

### 3.2 Fundamental principles

Batching combines many messages into one trip while streaming sends one request but receives many messages back over time. In MCP the updates are notifications so they never get a reply. The server may only send progress for a request if the client asked for it by including a progress token. Each update must carry a larger progress value than the one before.

![Batching as many requests one response compared with streaming as one request many incremental chunks](../images/streaming/1785822750966-913901969.png)

*This contrast is exactly the key distinction between these two optimization techniques each solving a very different kind of performance concern.*

### 3.3 Important components

- The progress token chosen by the client and sent in the request's _meta field.
- Progress notifications sent by the server with progress and total and a short human readable message.
- The final response that closes the request. Progress notifications must stop once it is sent.
- The client side progress handler that turns notifications into a progress bar or a status line.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client sends a request for an operation expected to take a meaningful amount of time.
> - As the server works it sends progress notifications reporting incremental status.
> - The client can use these notifications to update a progress indicator or process partial data as it arrives.
> - Once the operation genuinely completes the server sends the final response closing out the original request.

### 4.2 Internal processing

Here is one tool call on the wire. The client sends tools/call with id 7 and _meta.progressToken "abc". The server starts work and sends notifications/progress with progressToken "abc" and progress 1 and total 3. Then it sends progress 2 and progress 3. Finally it sends the response with id 7 and the tool result. The client matches the notifications to the call by the token and matches the response by the id.

![A server sending chunk 1 chunk 2 chunk 3 and a final message to a client](../images/streaming/1785822752639-834159903.png)

*This incremental delivery pattern is exactly what gives a client visibility into a long-running operation's progress rather than a single silent wait.*

### 4.3 Data flow

The most common streaming use case in MCP is progress for long tool calls. A server can also send other notifications during a request such as log messages or a notice that its tool list changed. Newer protocol versions deprecate the logging capability so prefer progress messages for status. MCP tool results themselves are not streamed in pieces. The whole result arrives in the final response so very large outputs are better returned as resources or split across several calls.

![Progress updates large tool results and live log output as streaming use cases](../images/streaming/1785822754300-805971258.png)

*These are exactly the kinds of scenarios where streaming meaningfully improves the user experience compared to a single silent wait for a final result.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

MCP implements streaming mainly through progress notifications sent during a long tool call followed by the final response once the work finishes. Over stdio these are just extra lines on the server's output. Over the Streamable HTTP transport the server can answer the client's POST with a server-sent events stream that carries the notifications and then the final response.

![A long-running tool call sending progress notifications followed by the final response when complete](../images/streaming/1785822756150-752820.png)

*This notification-based approach is exactly how MCP achieves streaming behavior building directly on the notifications concept already covered earlier in this module.*

### 5.2 Component interaction

- The next lesson covers event handling which looks at how a client processes these incoming notifications and responses.
- This builds on notifications covered earlier in this module which is the message type progress uses.
- It connects to server-sent events in the next module (Transport Mechanisms) which is how HTTP based servers deliver these updates.
- It also connects to timeouts in the next module because a client can treat progress as a sign that a slow request is still alive.

### 5.3 Scalability considerations

Streaming improves how responsive an operation feels without changing how long it takes. Each notification is a small message so the cost is low but thousands of updates per second would still waste bandwidth and CPU on both sides. Report at meaningful points such as every few percent or every few seconds.

### 5.4 Where it fits in production

Production systems commonly use streaming for any operation expected to take more than a couple of seconds keeping the user or AI model informed throughout.

---

## 6. Examples

### 6.1 Beginner example

A tool reports three steps and the client prints each one. It uses the in memory Client from the MCP Python SDK 2.x so it runs without any separate process. In SDK 1.x the server class was called FastMCP and lived in mcp.server.fastmcp. In 2.x it is MCPServer in mcp.server.mcpserver.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("Demo Server")


@mcp.tool()
async def slow_task(ctx: Context) -> str:
    """A short task with three steps"""
    for step in range(1, 4):
        await asyncio.sleep(0.1)
        await ctx.report_progress(step, 3)
    return "done"


async def on_progress(progress: float, total: float | None, message: str | None) -> None:
    print(f"step {progress:.0f} of {total:.0f}")


async def main() -> None:
    async with Client(mcp) as client:
        result = await client.call_tool("slow_task", {}, progress_callback=on_progress)
        print("result:", result.content[0].text)


asyncio.run(main())
```

Output:

```text
step 1 of 3
step 2 of 3
step 3 of 3
result: done
```

### 6.2 Intermediate example

A tool that imports 1000 rows should not send 1000 notifications. This one reports about every 25 percent and includes a message the host can show directly.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("Import Server")


@mcp.tool()
async def import_rows(total_rows: int, ctx: Context) -> str:
    """Import rows and report progress about every 25 percent"""
    step = max(total_rows // 4, 1)
    for done in range(1, total_rows + 1):
        await asyncio.sleep(0)
        if done % step == 0 or done == total_rows:
            await ctx.report_progress(done, total_rows, f"{done} rows imported")
    return f"Imported {total_rows} rows"


async def on_progress(progress: float, total: float | None, message: str | None) -> None:
    print("progress:", message)


async def main() -> None:
    async with Client(mcp) as client:
        result = await client.call_tool("import_rows", {"total_rows": 1000}, progress_callback=on_progress)
        print("result:", result.content[0].text)


asyncio.run(main())
```

Output:

```text
progress: 250 rows imported
progress: 500 rows imported
progress: 750 rows imported
progress: 1000 rows imported
result: Imported 1000 rows
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production data analysis tool streams progress notifications as it processes a large dataset letting the host application display a live progress bar to the user throughout the entire multi-minute operation.

---

## 7. Code Implementation

### 7.1 Complete implementation

The full example below is a file processing tool. It works through the file in chunks and reports progress with a message after each chunk. The client passes a progress_callback to call_tool. The SDK adds the progress token for you and calls your function for every notification. The final result arrives only after all chunks are done. The code runs as shown with the installed MCP SDK.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("Processing Server")


async def process_chunk(index: int) -> int:
    await asyncio.sleep(0.05)
    return 100


@mcp.tool()
async def process_file(path: str, chunks: int, ctx: Context) -> str:
    """Process a large file chunk by chunk and report progress"""
    rows = 0
    for index in range(chunks):
        rows += await process_chunk(index)
        await ctx.report_progress(index + 1, chunks, f"Processed chunk {index + 1} of {chunks}")
    return f"{path}: {rows} rows processed"


async def show_progress(progress: float, total: float | None, message: str | None) -> None:
    percent = progress / total * 100 if total else 0
    print(f"progress {percent:5.1f}%  {message}")


async def main() -> None:
    async with Client(mcp) as client:
        result = await client.call_tool(
            "process_file",
            {"path": "sales_2026.csv", "chunks": 4},
            progress_callback=show_progress,
        )
        print("final result:", result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
progress  25.0%  Processed chunk 1 of 4
progress  50.0%  Processed chunk 2 of 4
progress  75.0%  Processed chunk 3 of 4
progress 100.0%  Processed chunk 4 of 4
final result: sales_2026.csv: 400 rows processed
```

### 7.2 Code explanation

- MCPServer creates the server and @mcp.tool() registers process_file as a tool. The ctx: Context parameter is filled in by the SDK and is not part of the tool's input schema.
- ctx.report_progress(progress, total, message) sends a notifications/progress message. It only sends something when the client asked for progress with a token.
- On the client side progress_callback makes the SDK attach a progress token to the tools/call request and call show_progress for each notification.
- The four progress lines arrive while the call is still running. The final result line prints only after call_tool returns with the single final response.
- process_chunk stands in for real work such as parsing part of a CSV.

### 7.3 Best coding practices

- Report progress for any tool likely to take more than a couple of seconds.
- Send a total when you know it so hosts can draw a real progress bar.
- Keep messages short and human readable such as "Processed chunk 3 of 10".
- Throttle updates to meaningful steps and always finish with a proper final response or a clear error.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python SDK with ctx.report_progress on the server and progress_callback on the client.
- The MCP TypeScript SDK which offers the same progress features for Node based servers and clients.

### 8.2 Frameworks

Host applications decide how to show progress. A desktop host might draw a progress bar under the tool call while an IDE might show a status line. The protocol only carries the numbers and the message.

### 8.3 Tools

MCP Inspector lets you call a tool and watch incoming notifications including progress as they arrive which makes it easy to test streaming behaviour by hand.

### 8.4 When to use each

Use progress notifications for any operation with a meaningful duration and skip streaming entirely for genuinely fast near-instant operations.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Streaming significantly improves perceived responsiveness for long-running operations.
- It gives users and AI models useful incremental visibility into an operation's progress.

### 9.2 Drawbacks

- Streaming adds implementation complexity compared to a simple single final response.
- Overly frequent progress updates can add unnecessary notification overhead.

### 9.3 Trade-offs

Streaming trades some added implementation complexity for a much better perceived user experience during long-running operations.

### 9.4 Common mistakes

- Sending progress notifications so often that they add overhead without helping anyone.
- Sending progress values that go down or stay the same. Progress must increase.
- Forgetting the final response or an error so the client's request is never resolved.
- Trying to stream a huge tool result through progress messages instead of using resources.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses streaming specifically for operations with a meaningful noticeable duration avoiding it for near-instant operations.

### 10.2 Optimization techniques

Space out progress updates at meaningful intervals rather than reporting after every trivial internal step.

### 10.3 Performance recommendations

Keep progress notification payloads small and lightweight since they should add minimal overhead to the overall operation.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini CLI can connect to MCP servers so long running tools there benefit from the same progress mechanism.

### 11.2 OpenAI

OpenAI supports MCP servers in its Agents SDK and as remote tools in the Responses API.

### 11.3 Anthropic

Anthropic created MCP and its Claude Desktop and Claude Code apps act as MCP hosts that call tools on local and remote servers.

### 11.4 Cursor

The Cursor code editor can act as an MCP host and connect to MCP servers for extra tools.

### 11.5 Amazon

AWS publishes a set of open source MCP servers for its services so AI assistants can work with AWS resources through MCP.

### 11.6 Microsoft

Visual Studio Code supports MCP servers in GitHub Copilot's agent mode so tools such as build or test runners can be exposed through MCP.

### 11.7 Production architecture

A typical production system streams progress for any operation expected to take more than a couple of seconds keeping users and AI models informed throughout.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a CSV analysis tool that reports progress. The tool reads a large CSV in chunks with pandas and reports progress after each chunk and returns a short summary at the end. A client prints a simple text progress bar from the notifications.

### 12.2 Step-by-step implementation

1. Start from the complete example in section 7 and replace process_chunk with pandas read_csv using chunksize.
2. Count the chunks first so you can send a total.
3. Call ctx.report_progress after each chunk with a short message.
4. In the client draw a bar such as [#####-----] from progress and total.
5. Confirm the final summary only arrives after every chunk is processed.

### 12.3 Production-ready approach

A production-ready approach streams progress meaningfully at reasonable intervals for any operation genuinely long enough to warrant it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a tool that starts sending progress updates but never sends the final response leaving the client's original request perpetually unresolved.

### 13.2 Debugging techniques

When a streamed operation seems stuck check whether progress notifications are still arriving. If they stop the server is probably blocked or crashed. If they keep coming but the response never arrives the tool may have forgotten to return. MCP Inspector shows both the notifications and the final response so you can see exactly where it stopped.

### 13.3 Monitoring

Track the time between progress updates watching for gaps that could indicate a stalled or stuck operation.

### 13.4 Logging

Log every progress notification alongside the operation's eventual final response making it easy to reconstruct the full timeline.

### 13.5 Security

Avoid leaking sensitive intermediate data through progress notifications intended only to communicate status.

### 13.6 Cost optimization

Balance progress update frequency against overhead sending enough updates to feel responsive without excessive notification traffic.

---

## 14. Summary

### 14.1 Key takeaways

- Streaming in MCP mainly means progress notifications sent during a long request.
- The client asks for progress with a progress token and progress values must increase.
- A streamed operation still ends with exactly one final response.
- In the Python SDK 2.x use ctx.report_progress on MCPServer tools and progress_callback on the client.

### 14.2 Important points to remember

- Use streaming specifically for operations with a meaningful duration not near-instant ones.
- Space out progress updates at meaningful intervals rather than reporting excessively.
- The next lesson covers event handling examining how a client actually processes these incoming streamed events.

### 14.3 Quick revision

Streaming delivers data incrementally over time mainly through progress notifications giving a client useful visibility into a long-running operation before its eventual final response. The next lesson covers event handling examining how a client actually processes these incoming streamed events.

