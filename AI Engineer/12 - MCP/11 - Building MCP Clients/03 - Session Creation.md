# Session Creation

*AI Engineer › MCP › Building MCP Clients* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/session-creation

The previous lesson covered server discovery. This lesson covers session creation specifically examining exactly how a raw transport connection becomes a genuine working MCP session ready for real use.

![A transport connection wrapped in a client session becoming ready for discovery and invocation](../images/session-creation/1785829668352-60216188.png)

*This is exactly what session creation does: turning a raw connection into a genuine usable MCP session.*

---

## 1. Introduction

### 1.1 What is it?

Session creation is wrapping a raw transport connection in a ClientSession object and running the initialize handshake on it. The result is one stateful conversation with one server that can carry many requests.

### 1.2 Why does it exist?

This wrapping exists because a raw transport connection alone knows nothing about MCP's message structure request tracking or session lifecycle all of which ClientSession provides.

### 1.3 Why should you learn it?

Understanding how session creation works and its resource management pattern is essential for building a client that behaves reliably and cleans up properly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A raw phone line by itself is just a wire but wrapping it with a proper telephone handset gives you dial tones a keypad and a way to actually make a call. A ClientSession gives a raw connection this same kind of usable structure.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Without a structured session object a developer would need to manually track pending requests parse raw messages and manage the connection's lifecycle by hand for every single client implementation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Forgetting to properly close a session can leak connections and resources making the resource management pattern this lesson covers genuinely important.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Transport streams | The read and write streams that stdio_client or streamable_http_client hand back |
| ClientSession | The object that wraps those streams. It numbers requests and matches responses and runs a background task that receives messages |
| Context manager | The async with pattern that guarantees a session closes properly even on error |
| Session reuse | Using one session across many requests instead of reconnecting for each one |
| Mcp-Session-Id | An HTTP header a Streamable HTTP server can assign during initialize. The client sends it on every later request |

### 3.2 Fundamental principles

Using async with ClientSession opens a session lets work happen inside the block and automatically closes the session once that block completes.

![An async with ClientSession block opening a session work happening inside and the session closing automatically](../images/session-creation/1785829670468-125224333.png)

*This context manager pattern is exactly what makes session creation reliable guaranteeing cleanup happens even if an error occurs inside the block.*

### 3.3 Important components

- The ClientSession object covered in this lesson as the core session creation mechanism.
- Context managers covered here as the pattern ensuring reliable cleanup.
- Session reuse covered here as an important efficiency consideration.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client establishes a raw transport connection covered in client initialization.
> - It wraps this connection in a ClientSession using a context manager.
> - Inside this context the client performs initialization discovery and invocation as needed.
> - When the context block exits the session closes automatically releasing the underlying connection.

### 4.2 Internal processing

Manually closing a session is easy to forget when an exception or an early return skips the close call. A context manager always closes the session. Closing it stops the background receive task and closing the transport ends the connection. For stdio it also stops the server process.

![Manual close being easy to forget compared with a context manager always closing properly](../images/session-creation/1785829672045-61055914.png)

*This reliability is exactly why the context manager pattern is the standard recommended way to create and manage a ClientSession.*

### 4.3 Data flow

A session should be reused across many requests within its context avoiding the overhead of reconnecting for every single operation.

![A session being reused across many requests avoiding reconnection overhead](../images/session-creation/1785829673777-304737256.png)

*This reuse is exactly the efficient pattern covered back in connection management in Module 5 now applied specifically to session creation.*

Streamable HTTP adds one more detail. The server may return an Mcp-Session-Id header with its initialize response. The client must send that id on every later request. If the server later answers with HTTP 404 for that id the session has expired and the client must start a new one with a fresh initialize. A client that is finished can send an HTTP DELETE with the id to end the session politely. The Python SDK handles the header for you.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host's ClientSession tracks the full session state connection capabilities and context first covered in depth in Module 9.

![A host ClientSession connecting to a server tracking session state covered in Module 9](../images/session-creation/1785829675441-925733051.png)

*This end-to-end view is exactly how session creation connects to the broader session state concepts covered in Module 9.*

### 5.2 Component interaction

- The next lesson covers resource consumption examining how to actually use resources from a created session.
- This connects directly to session lifecycle covered in Module 2 and session state covered in Module 9 both of which a ClientSession embodies.
- It also connects to connection management covered in Module 5 that informs how sessions should be reused efficiently.

### 5.3 Scalability considerations

Reusing sessions rather than recreating them for every request is essential for a client making frequent calls to remain efficient at scale.

### 5.4 Where it fits in production

Every production client relies on a properly created and managed session to interact reliably with a connected server.

---

## 6. Examples

### 6.1 Beginner example

A session created for one tool call. It uses the small notes server below. Save it as server.py.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("notes")


@mcp.tool()
def echo(text: str) -> str:
    """Return the text unchanged."""
    return text


@mcp.tool()
def word_count(text: str) -> int:
    """Count the words in a piece of text."""
    return len(text.split())


if __name__ == "__main__":
    mcp.run()
```

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


async def main():
    params = StdioServerParameters(command=sys.executable, args=["server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            result = await session.call_tool("echo", {"text": "hello from Indore"})
            print(result.content[0].text)
    print("session and server process closed")


asyncio.run(main())
```

Output:

```text
hello from Indore
session and server process closed
```

### 6.2 Intermediate example

The same five tool calls done two ways. The first opens a new session for every call. The second reuses one session. The timings below came from a laptop and yours will differ but the gap is always large.

```python
import asyncio
import sys
import time

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

PARAMS = StdioServerParameters(command=sys.executable, args=["server.py"])
TEXTS = ["chai", "masala chai", "cutting chai at the station", "filter coffee", "lassi"]


async def new_session_per_call():
    counts = []
    for text in TEXTS:
        async with stdio_client(PARAMS) as (read, write):
            async with ClientSession(read, write) as session:
                await session.initialize()
                result = await session.call_tool("word_count", {"text": text})
                counts.append(result.structured_content["result"])
    return counts


async def one_shared_session():
    counts = []
    async with stdio_client(PARAMS) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            for text in TEXTS:
                result = await session.call_tool("word_count", {"text": text})
                counts.append(result.structured_content["result"])
    return counts


async def main():
    for strategy in (new_session_per_call, one_shared_session):
        start = time.perf_counter()
        counts = await strategy()
        print(f"{strategy.__name__}: {counts} in {time.perf_counter() - start:.2f} s")


asyncio.run(main())
```

Output:

```text
new_session_per_call: [1, 2, 5, 2, 1] in 2.70 s
one_shared_session: [1, 2, 5, 2, 1] in 0.47 s
```

Every new stdio session starts a fresh Python process and repeats the handshake. That cost is paid once in the shared version.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production application creates one ClientSession per connected server reusing it across an entire user conversation rather than recreating it for every individual tool call.

---

## 7. Code Implementation

### 7.1 Complete implementation

Real hosts often need a session that lives longer than one function. For example it may stay open for a whole chat conversation. This class keeps the transport and the session on an AsyncExitStack so it can be opened once and closed once. The demo raises an error halfway to show that cleanup still happens.

```python
import asyncio
import sys
from contextlib import AsyncExitStack

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


class NotesClient:
    def __init__(self, script: str):
        self.params = StdioServerParameters(command=sys.executable, args=[script])
        self.stack = AsyncExitStack()
        self.session: ClientSession | None = None

    async def __aenter__(self):
        read, write = await self.stack.enter_async_context(stdio_client(self.params))
        self.session = await self.stack.enter_async_context(ClientSession(read, write))
        await self.session.initialize()
        print("session opened")
        return self

    async def __aexit__(self, *exc_info):
        await self.stack.aclose()
        self.session = None
        print("session closed")

    async def word_count(self, text: str) -> int:
        result = await self.session.call_tool("word_count", {"text": text})
        return result.structured_content["result"]


async def conversation():
    async with NotesClient("server.py") as notes:
        for message in ["book a cab to Hinjewadi", "what is the fare"]:
            print(message, "->", await notes.word_count(message), "words")
        raise ValueError("the user closed the chat window")


async def main():
    try:
        await conversation()
    except ValueError as error:
        print("conversation ended:", error)


asyncio.run(main())
```

Output:

```text
session opened
book a cab to Hinjewadi -> 5 words
what is the fare -> 4 words
session closed
conversation ended: the user closed the chat window
```

### 7.2 Code explanation

- AsyncExitStack collects the transport and the ClientSession contexts so __aexit__ can close both in the right order with one aclose call.
- __aenter__ creates the session and runs initialize before returning so callers never see a half ready session.
- word_count reuses the same session for every message in the conversation.
- The ValueError still triggers __aexit__ which is why session closed prints before the error is reported.
- structured_content holds the typed tool result. Tools that return a plain int are wrapped as a result key by MCPServer.

### 7.3 Best coding practices

- Always create sessions with async with or an AsyncExitStack and never rely on a manual close call.
- Reuse one session for a logical unit of work such as a conversation instead of opening one per call.
- Close a session in the same asyncio task that opened it because the SDK uses anyio cancel scopes.
- For Streamable HTTP be ready to create a new session when the server reports that the old one has expired.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. In Python 2.x ClientSession is the low level wrapper and the Client class creates the transport and the session together.
- Python's contextlib.AsyncExitStack for keeping several async contexts open across functions and closing them together.

### 8.2 Frameworks

Agent frameworks manage sessions for you but make different choices. The OpenAI Agents SDK keeps one session open while you are inside its async with block. LangChain's MCP adapters open a fresh session for each tool call by default unless you ask for a persistent one. Knowing which model your framework uses explains both its speed and how state behaves.

### 8.3 Tools

MCP Inspector creates and manages its own session internally when you connect to a server for testing.

### 8.4 When to use each

Use the SDK's ClientSession context manager directly for custom host implementations and rely on a framework's internal session management otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The context manager pattern guarantees reliable cleanup even when errors occur.
- Session reuse avoids the overhead of reconnecting for every single operation.

### 9.2 Drawbacks

- A session tied to a context block cannot easily be shared across unrelated parts of an application without careful design.
- Long-lived sessions need the connection management practices covered in Module 5 to stay healthy.

### 9.3 Trade-offs

The context manager pattern trades some structural rigidity for guaranteed reliable resource cleanup.

### 9.4 Common mistakes

- Managing session cleanup manually instead of relying on the context manager pattern.
- Creating a new session for every single operation instead of reusing one across a logical unit of work.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always uses the context manager pattern for session creation ensuring reliable cleanup regardless of errors.

### 10.2 Optimization techniques

Reuse a session across a logical unit of work like a full user conversation rather than recreating it per request.

### 10.3 Performance recommendations

Keep session creation itself lightweight deferring any expensive setup until after the session is genuinely established.

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI Agents SDK keeps one MCP session open for as long as its server object is entered and reuses it across agent runs. It also offers a cache_tools_list option so the tool list is not fetched again on every run.

### 11.2 LangChain

The langchain-mcp-adapters package documents that its MultiServerMCPClient is stateless by default. Each tool call creates and closes its own session. A persistent session is available when a server keeps state between calls.

### 11.3 MCP specification

The Streamable HTTP transport defines the Mcp-Session-Id header and the rule that a 404 means the client must start a new session. Server and client SDKs in every language follow it.

### 11.4 Production architecture

A typical production host keeps one session per connected server for the life of a user conversation or the whole app. It closes them through context managers and recreates a session when the server reports that it has expired.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that creates a session reuses it across several operations and confirms it closes automatically afterward.

### 12.2 Step-by-step implementation

1. Create a session using the context manager pattern.
2. Perform initialization discovery and a tool call within the same session.
3. Deliberately trigger an error inside the session block.
4. Confirm the session still closes properly despite the error.

### 12.3 Production-ready approach

A production-ready approach always uses the context manager pattern and reuses sessions across a logical unit of work rather than recreating them unnecessarily.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a leaked connection because a session was closed manually and that cleanup code was accidentally skipped due to an early error or return.

### 13.2 Debugging techniques

When investigating a connection leak check whether sessions are being created using the reliable context manager pattern.

### 13.3 Monitoring

Track the number of currently open sessions watching for unexpected growth that could indicate a cleanup issue.

### 13.4 Logging

Log session creation and closure events making connection lifecycle issues easier to trace.

### 13.5 Security

Ensure a closed session properly releases any credentials or sensitive state it was holding.

### 13.6 Cost optimization

Reusing sessions instead of recreating them reduces unnecessary connection overhead and resource usage.

---

## 14. Summary

### 14.1 Key takeaways

- Session creation wraps a raw transport connection in a ClientSession giving it usable structure.
- The context manager pattern guarantees reliable cleanup even on error.
- Sessions should be reused across a logical unit of work rather than recreated per request.

### 14.2 Important points to remember

- Never manage session cleanup manually when the context manager pattern is available.
- Reuse a session across multiple operations for efficiency.
- The next lesson covers resource consumption using resources from a client.

### 14.3 Quick revision

Session creation wraps a raw connection in a ClientSession using the reliable context manager pattern guaranteeing cleanup and enabling efficient reuse across multiple operations. The next lesson covers resource consumption using resources from a client.

