# MCP Session Lifecycle

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/session-lifecycle

The previous lesson covered capabilities. This last lesson of the module covers the session lifecycle. That is how an MCP connection starts and does its work and ends.

![A session moving from connect through active to closed](../images/session-lifecycle/1785824541987-112553426.png)

*This diagram shows the session lifecycle states covered in this lesson.*

---

## 1. Introduction

### 1.1 What is it?

The MCP specification defines three phases for a session. Initialization is the handshake where the client and server agree on a protocol version and exchange capabilities. Operation is the normal work of listing and calling and reading. Shutdown is the clean end of the connection. A client usually tracks a few more practical states around these phases such as disconnected and connecting and closed.

This three phase model belongs to the classic protocol versions up to 2025-11-25. The 2026-07-28 revision removes the handshake. Every request carries its own protocol version and capabilities so there is no initialization phase on the wire. A client may still call server/discover first to learn what the server supports. Most servers you meet today still speak the classic versions so you need to understand both.

### 1.2 Why does it exist?

A connection is not just on or off. Messages are only valid in certain phases. A client that sends tools/call before the handshake has finished breaks the rules. A client that keeps using a dead connection crashes. The lifecycle gives clear rules for each phase so both sides know what is allowed.

### 1.3 Why should you learn it?

Real connections end. A stdio server can crash and a remote server can restart and a network can drop. Knowing the lifecycle lets you tell a clean end from a lost connection and react correctly. Reconnection and error recovery come later in the course and they build on this lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A phone call has stages. You dial and the other side picks up and you both say hello. Then you talk and finally someone hangs up. If the line drops in the middle you know it was not a proper goodbye and you call back. An MCP session has the same kind of stages and the same need to tell a goodbye from a dropped line.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application that does not track session state may call a tool on a connection that already closed. The user then sees a confusing crash instead of a clear message such as the server disconnected and is being restarted. Tracking the lifecycle prevents this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Connections start and run and end. Sometimes they end without warning. A well built application handles every one of these stages and not just the happy path.

---

## 3. Core Concepts

### 3.1 Key terminology

| State | Meaning |
|---|---|
| Disconnected | No connection exists yet |
| Connecting | The transport is starting. For stdio the server process is launched. For HTTP the first request is sent |
| Initializing | The initialize request and response and the initialized notification are exchanged |
| Active | The operation phase. Discovery and tool calls and reads happen here |
| Closed | The session has ended through a clean shutdown or a lost connection or a failed handshake |

### 3.2 Fundamental principles

A session moves forward through these states. Connecting and initializing are setup. Active is where the work happens. Closed is the end and a closed session is never reused. To continue you open a new session and go through the setup again.

![Disconnected connecting initializing active and closed as the five session states](../images/session-lifecycle/1785801239963-18090438.png)

*Every session moves from disconnected to closed.*

### 3.3 Important components

- Setup: connecting and initializing. Version and capabilities are agreed here.
- Work: the active state. All requests and notifications for real features happen here.
- End: the closed state. It can follow a clean shutdown or a failure.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client starts the transport. For stdio it launches the server as a subprocess.
> - The client sends initialize with the newest protocol version it supports and its capabilities and its name.
> - The server replies with the same version if it supports it or with another version it does support. It adds its own capabilities.
> - If the client cannot use the version the server picked it disconnects.
> - The client sends notifications/initialized. Until this point the client should send nothing except pings and the server should send nothing except pings and log messages.
> - The session is active. Either side can send ping to check that the other is alive.
> - To shut down a stdio session the client closes the server's input and waits for it to exit. It sends SIGTERM if the server does not exit in time and SIGKILL as a last step. An HTTP client can send DELETE with its session id to end the session.

### 4.2 Internal processing

The handshake does two jobs. It picks the protocol version for the whole session and it exchanges capabilities. Everything in the active phase depends on both.

```json
// 1. client -> server
{"jsonrpc": "2.0", "id": 1, "method": "initialize",
 "params": {"protocolVersion": "2025-11-25", "capabilities": {},
            "clientInfo": {"name": "raw-client", "version": "1.0"}}}

// 2. server -> client
{"jsonrpc": "2.0", "id": 1, "result": {"protocolVersion": "2025-11-25",
 "capabilities": {"prompts": {"listChanged": false},
                  "resources": {"listChanged": false, "subscribe": false},
                  "tools": {"listChanged": false}},
 "serverInfo": {"name": "clock", "version": ""}}}

// 3. client -> server (notification, no reply)
{"jsonrpc": "2.0", "method": "notifications/initialized"}
```

![An active session supporting discovery tool calls resource reads and notifications](../images/session-lifecycle/1785801241462-807515296.png)

*The active phase is where discovery and tool calls and reads and notifications happen.*

### 4.3 Data flow

A session can end in three main ways. A clean shutdown is planned by the client. A lost connection happens when the server process dies or the network drops. A timeout happens when the handshake or a request takes too long. A clean shutdown needs no recovery. A lost connection usually leads to a new session. A timeout during the handshake often points to a server that failed to start.

![Clean shutdown connection lost and timeout as different reasons a session ends](../images/session-lifecycle/1785801242951-619846860.png)

*Sessions end by clean shutdown or lost connection or timeout.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson completes Module 2 MCP Fundamentals. The module covered the client and the host and the server. Then the three primitives tools and resources and prompts. Then context and messages and requests and responses. Finally capabilities and the session lifecycle.

![Module 2 complete covering client host server tools resources prompts context messages requests responses and capabilities and session lifecycle](../images/session-lifecycle/1785801244518-891074503.png)

*Module 2 gives the foundation that Module 3 MCP Architecture builds on.*

### 5.2 Component interaction

- The next module MCP Architecture looks at hosts and servers and communication from a system design view. It has its own topics on session management and state management.
- Module 5 covers reconnection strategies and timeouts and keep alive. These handle the unexpected end of a session.
- Module 4 covers protocol versioning and how the version chosen in the handshake affects the rest of the session.

### 5.3 Scalability considerations

A host with many servers keeps one session per server. Each one has its own state. One server can be active while another is reconnecting. The host must track them separately and must not let one failure take down the others.

### 5.4 Where it fits in production

In production the lifecycle drives recovery. A host restarts a crashed stdio server and opens a new session. It refreshes the tool list after the new handshake and it tells the user what happened if the server keeps failing.

---

## 6. Examples

### 6.1 Beginner example

A full lifecycle by hand. The client offers a protocol version the server does not know so you can see version negotiation. Then it pings and calls a tool. Finally it closes stdin and the server exits. The server is shown first.

```python
import os

from mcp.server.mcpserver import MCPServer

mcp = MCPServer("clock")


@mcp.tool()
def ist_time() -> str:
    """Return a fixed demo time in IST."""
    return "10:30 IST"


@mcp.tool()
def crash() -> str:
    """Kill the server process to simulate a lost connection."""
    os._exit(1)


if __name__ == "__main__":
    mcp.run()
```

```python
import json
import subprocess
import sys

server = subprocess.Popen(
    [sys.executable, "life_server.py"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True
)


def send(message):
    server.stdin.write(json.dumps(message) + "\n")
    server.stdin.flush()


def receive():
    return json.loads(server.stdout.readline())


print("phase 1: initialization")
send({"jsonrpc": "2.0", "id": 1, "method": "initialize",
      "params": {"protocolVersion": "2099-01-01", "capabilities": {},
                 "clientInfo": {"name": "raw-client", "version": "1.0"}}})
result = receive()["result"]
print("  asked for 2099-01-01, server chose", result["protocolVersion"])
send({"jsonrpc": "2.0", "method": "notifications/initialized"})

print("phase 2: operation")
send({"jsonrpc": "2.0", "id": 2, "method": "ping"})
print("  ping ->", receive()["result"])
send({"jsonrpc": "2.0", "id": 3, "method": "tools/call", "params": {"name": "ist_time"}})
print("  ist_time ->", receive()["result"]["content"][0]["text"])

print("phase 3: shutdown")
server.stdin.close()
print("  server exited with code", server.wait(timeout=5))
```

```text
phase 1: initialization
  asked for 2099-01-01, server chose 2025-11-25
phase 2: operation
  ping -> {}
  ist_time -> 10:30 IST
phase 3: shutdown
  server exited with code 0
```

The server did not know version 2099-01-01 so it answered with the newest classic version it supports. The client could have disconnected at that point if it did not support 2025-11-25. Closing stdin is the clean way to end a stdio session and the server exited with code 0.

### 6.2 Intermediate example

A lost connection with the Python SDK. Client is given StdioServerParameters so it launches the server itself. The crash tool kills the server process. The pending request fails with Connection closed and the session is over.

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters

params = StdioServerParameters(command=sys.executable, args=["life_server.py"])


def root_cause(exc):
    while isinstance(exc, BaseExceptionGroup):
        exc = exc.exceptions[0]
    return exc


async def main():
    try:
        async with Client(params, read_timeout_seconds=5) as client:
            print("active:", (await client.call_tool("ist_time")).content[0].text)
            await client.call_tool("crash")
            print("never printed")
    except Exception as exc:
        cause = root_cause(exc)
        print("session ended:", type(cause).__name__, str(cause)[:70])


asyncio.run(main())
```

```text
active: 10:30 IST
session ended: MCPError Connection closed
```

The SDK runs its transport in a task group so the error can arrive wrapped in an ExceptionGroup. The helper unwraps it to show the real cause.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production host watches every session. When a stdio server dies it marks that session closed and starts the server again with backoff. It then runs the handshake again and fetches the tool list again because the new process may offer different tools. It never sends calls to the old session.

---

## 7. Code Implementation

### 7.1 Complete implementation

A small wrapper that tracks the state of a session and logs every move. It refuses calls once the session is closed and it records why the session ended. Session A ends cleanly. Session B loses its server.

```python
import asyncio
import sys
from contextlib import AsyncExitStack

from mcp import Client, StdioServerParameters
from mcp.shared.exceptions import MCPError


class TrackedSession:
    def __init__(self, params):
        self.params = params
        self.state = "disconnected"
        self.end_reason = None
        self._stack = AsyncExitStack()
        self.client = None

    def _move(self, new_state):
        print(f"  {self.state} -> {new_state}")
        self.state = new_state

    async def open(self):
        self._move("connecting")
        self.client = await self._stack.enter_async_context(Client(self.params, read_timeout_seconds=5))
        self._move("active")

    async def call(self, name, arguments=None):
        if self.state != "active":
            raise RuntimeError(f"cannot call {name}: session is {self.state} ({self.end_reason})")
        try:
            return await self.client.call_tool(name, arguments or {})
        except MCPError as exc:
            if exc.error.message == "Connection closed":
                self.end_reason = "connection lost"
                self._move("closed")
            raise

    async def close(self):
        if self.state == "active":
            self.end_reason = "clean shutdown"
            self._move("closed")
        try:
            await self._stack.aclose()
        except Exception:
            pass


async def main():
    params = StdioServerParameters(command=sys.executable, args=["life_server.py"])

    print("session A")
    a = TrackedSession(params)
    await a.open()
    print("  result:", (await a.call("ist_time")).content[0].text)
    await a.close()
    print("  ended by:", a.end_reason)

    print("session B")
    b = TrackedSession(params)
    await b.open()
    try:
        await b.call("crash")
    except MCPError:
        pass
    try:
        await b.call("ist_time")
    except RuntimeError as exc:
        print("  refused:", exc)
    await b.close()


asyncio.run(main())
```

```text
session A
  disconnected -> connecting
  connecting -> active
  result: 10:30 IST
  active -> closed
  ended by: clean shutdown
session B
  disconnected -> connecting
  connecting -> active
  active -> closed
  refused: cannot call ist_time: session is closed (connection lost)
```

### 7.2 Code explanation

- Entering Client starts the transport and runs the setup. That is why the wrapper moves from connecting straight to active.
- By default the Python SDK 2.x tries the 2026-07-28 server/discover step first and falls back to the initialize handshake for older servers. Pass mode="legacy" to force the classic handshake.
- A Connection closed error moves the session to closed with the reason connection lost.
- Calls after closing raise a clear RuntimeError instead of a confusing transport error.
- AsyncExitStack keeps the Client open across methods and closes it in close().

### 7.3 Best coding practices

- Track the state of each session and check it before every call.
- Record why a session ended. A clean shutdown and a lost connection need different handling.
- Use async with or an exit stack so sessions are always closed even after errors.
- Never reuse a closed session. Open a new one and run discovery again.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. In Python 2.x the Client class runs the setup when you enter it and cleans up when you leave it.
- Process supervisors and retry libraries. They help restart crashed stdio servers with backoff.

### 8.2 Frameworks

Agent frameworks such as the OpenAI Agents SDK wrap MCP servers in objects with connect and cleanup methods or async context managers. They hide the handshake but you still decide when sessions open and close.

### 8.3 Tools

MCP Inspector shows whether it is connected to a server and shows the server log. If the handshake fails you see the error there before you try any tool.

### 8.4 When to use each

Let the SDK run the handshake and the shutdown. Add your own state tracking when you manage several servers or need reconnection and monitoring.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Clear phases tell both sides which messages are allowed at each point.
- Version negotiation lets old and new software work together.
- State tracking turns crashes into clear errors and planned reconnects.

### 9.2 Drawbacks

- The classic handshake costs an extra round trip before the first real request. The 2026-07-28 revision removes it partly for this reason.
- Handling every transition takes careful code. Lost connections in the middle of a request are the hardest case.

### 9.3 Trade-offs

Tracking the lifecycle adds some code. It pays back the first time a server crashes in front of a user.

### 9.4 Common mistakes

- Sending requests before the initialized notification.
- Calling a tool on a session that has already closed.
- Treating a lost connection like a clean shutdown and not reconnecting.
- Writing logs to stdout in a stdio server so the handshake response is corrupted.
- Reusing tool lists from an old session after a reconnect without fetching them again.

---

## 10. Best Practices

### 10.1 Industry standards

Follow the specification's phase rules exactly and track the state of every session your host manages.

### 10.2 Optimization techniques

Use async with or an exit stack so sessions always close. For stdio close the input stream first and give the server time to exit before stronger signals.

### 10.3 Performance recommendations

Keep a session open as long as you need it. Opening a new session for every request repeats the setup and for stdio it starts a new process each time.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Desktop launches each configured stdio server as a subprocess and runs the handshake when it starts. If a server fails to start it shows an error for that server and the others keep working.

### 11.2 OpenAI

The OpenAI Agents SDK has MCP server classes for stdio and Streamable HTTP. You connect them before running an agent and clean them up afterwards or use them as async context managers.

### 11.3 Microsoft

VS Code lets you start and stop and restart each MCP server from its interface. A restart opens a new session and fetches the server's tools again.

### 11.4 Google

Gemini CLI connects to its configured MCP servers when it starts. Its mcp command shows each server's connection status.

### 11.5 Python SDK

The official Python SDK 2.x supports both lifecycles. It tries the stateless 2026-07-28 style first and falls back to the initialize handshake for older servers.

### 11.6 MCP Inspector

MCP Inspector lets you connect and disconnect from a server by hand. It is useful to watch what happens to a server when a session starts and ends.

### 11.7 Production architecture

A typical production host keeps one session per server with its own state and end reason. A supervisor restarts failed servers with backoff and alerts after repeated failures.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that tracks its session state and logs every transition. Then make the server crash and check the client's behaviour.

### 12.2 Step-by-step implementation

1. Write a server with a normal tool and a crash tool that ends the process.
2. Write a wrapper like TrackedSession that logs each state change.
3. Open a session and call the normal tool and close it cleanly. Check that the reason is clean shutdown.
4. Open a second session and call the crash tool. Check that the reason is connection lost.
5. Try another call and confirm the wrapper refuses it with a clear message.
6. Add a reconnect step that opens a new session and lists tools again.

### 12.3 Production-ready approach

For production add a supervisor that restarts failed servers with exponential backoff and a limit on retries. After each reconnect fetch tools and resources and prompts again before using them.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is code that assumes a session stays active for ever and crashes when the server has gone. Another is a stdio server that prints a banner to stdout at start so the client cannot parse the handshake response and the session never becomes active.

### 13.2 Debugging techniques

When the handshake fails run the server command by hand and look at stderr. When a session dies later check the server log for a crash at that moment and check whether the client hit a timeout first.

### 13.3 Monitoring

Track how long sessions take to become active and how often they end with a lost connection. A server that is slow to start or crashes often shows up quickly in these numbers.

### 13.4 Logging

Log every state change with the server name and the reason. With these logs you can rebuild what happened to a session before a failure.

### 13.5 Security

When a session closes release everything tied to it. Stop the subprocess and close HTTP connections and drop any tokens kept for that session. A stdio server runs with your user's permissions so make sure no orphan processes are left behind.

### 13.6 Cost optimization

Close idle sessions you no longer need. Each one keeps a process or a connection open and uses memory on both sides.

---

## 14. Summary

### 14.1 Key takeaways

- The classic MCP lifecycle has three phases: initialization and operation and shutdown.
- The handshake is initialize then its response then notifications/initialized. It fixes the protocol version and the capabilities.
- Sessions end by clean shutdown or lost connection or timeout and each needs different handling.

### 14.2 Important points to remember

- The 2026-07-28 revision drops the handshake. Each request carries its own version and capabilities and server/discover is optional.
- A closed session is never reused. Reconnect with a new session and discover again.
- This completes Module 2 MCP Fundamentals. The next module MCP Architecture looks at the same pieces from a system design view.

### 14.3 Quick revision

An MCP session is set up by a handshake and then does its work and finally shuts down or is lost. Track its state and handle each kind of ending. Newer servers on the 2026-07-28 revision skip the handshake but the same care applies. This completes Module 2 MCP Fundamentals. The next module MCP Architecture looks at hosts and servers and communication from a system design view.

