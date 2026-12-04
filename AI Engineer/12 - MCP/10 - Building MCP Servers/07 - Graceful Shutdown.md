# Graceful Shutdown

*AI Engineer › MCP › Building MCP Servers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/graceful-shutdown

The previous lesson covered prompt registration. This final lesson of the module covers graceful shutdown. It is the mirror image of initialization and makes sure a server stops cleanly instead of being cut off mid request.

![A shutdown signal leading to finishing in-flight requests releasing resources and a clean exit](../images/graceful-shutdown/1785829311124-321711795.png)

*This is exactly what graceful shutdown means: finishing current work and releasing resources properly before the server process actually exits.*

---

## 1. Introduction

### 1.1 What is it?

Graceful shutdown is the practice of finishing in-flight requests and releasing resources properly when a server receives a signal to stop rather than exiting abruptly.

### 1.2 Why does it exist?

Graceful shutdown exists because an abrupt exit can leave requests incomplete resources leaked or data corrupted none of which happen with a properly managed shutdown.

### 1.3 Why should you learn it?

Every server deployed in production eventually needs to restart or scale down making graceful shutdown essential for reliable operation.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A store closing for the night finishes serving customers already in line rather than turning off the lights mid-transaction. Graceful shutdown gives a server this same courtesy toward requests already in progress.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A server killed abruptly during a routine deployment could leave a database write half-completed or a client waiting indefinitely for a response that will now never arrive.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Production deployments restart servers routinely for updates scaling or maintenance making graceful shutdown a frequent not rare operational event.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Graceful shutdown | Finishing in-flight work and releasing resources before exiting |
| SIGTERM | The standard POSIX signal that asks a process to stop. Docker and Kubernetes send it first |
| SIGINT | The signal sent when you press Ctrl+C in a terminal |
| SIGKILL | A signal that ends the process at once. It cannot be caught so no cleanup runs |
| Grace period | How long a platform waits after SIGTERM before it sends SIGKILL |
| Lifespan | A hook in the MCP Python SDK that runs setup code at startup and cleanup code at shutdown |

### 3.2 Fundamental principles

An abrupt shutdown kills the process immediately while a graceful shutdown finishes current work first then exits cleanly.

![Abrupt shutdown killing immediately compared with graceful shutdown finishing then exiting](../images/graceful-shutdown/1785829313133-534496306.png)

*This distinction is exactly what separates a server that risks incomplete work and leaked resources from one that stops reliably and cleanly.*

### 3.3 Important components

- The distinction between abrupt and graceful shutdown covered in this lesson as the core concept.
- Cleanup tasks covered here as the concrete work graceful shutdown needs to perform.
- Signal handling covered here as how a server actually detects a shutdown request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Something asks the server to stop. For a stdio server the host closes the server's stdin. For an HTTP server the operating system or the orchestration platform sends SIGTERM.
> - The server notices the request through end of input on stdin or a signal handler.
> - It stops accepting new requests but lets requests already in flight finish within a time limit.
> - It releases resources such as database connections and file handles and flushes pending writes.
> - It exits with status 0 before the platform runs out of patience and sends SIGKILL.

### 4.2 Internal processing

Common cleanup tasks during graceful shutdown include closing database connections flushing pending writes and releasing file handles.

![Closing database connections flushing pending writes and releasing file handles as cleanup tasks](../images/graceful-shutdown/1785829314649-780170931.png)

*These are exactly the kinds of concrete cleanup work a graceful shutdown sequence needs to perform before the process actually exits.*

### 4.3 Data flow

How the stop request arrives depends on the transport. The MCP lifecycle rules say a stdio client should first close the server's stdin and wait for the process to exit. If it does not exit in reasonable time the client sends SIGTERM and finally SIGKILL. The Python SDK client waits about two seconds at each step so a stdio server has only a short window for cleanup. An HTTP server is usually stopped by its platform with SIGTERM. Docker waits 10 seconds by default and Kubernetes waits 30 seconds before force killing. A Streamable HTTP client can also end its own session early by sending an HTTP DELETE with its Mcp-Session-Id header.

![The OS sending SIGTERM a signal handler catching it and triggering a graceful shutdown sequence](../images/graceful-shutdown/1785829316549-522214746.png)

*This signal handling is exactly the mechanism that lets a server detect a shutdown request and respond appropriately rather than being killed without any warning.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson completes Module 10 Building MCP Servers having now covered server lifecycle initialization capability declaration resource registration tool registration prompt registration and finally graceful shutdown.

![Module 10 complete covering server lifecycle and initialization capability declaration and registration and graceful shutdown](../images/graceful-shutdown/1785829319770-877211883.png)

*This full picture is exactly the complete practical server-building foundation Module 11 Building MCP Clients will now mirror from the client implementation side.*

### 5.2 Component interaction

- The next module Building MCP Clients covers the practical implementation of clients mirroring this module's server focus.
- This connects directly to server lifecycle covered earlier in this module that introduced shutdown as the final lifecycle stage.
- It also connects to high availability covered in Module 15 that relies on reliable graceful shutdown for safe deployments and scaling.

### 5.3 Scalability considerations

Reliable graceful shutdown is essential in an auto-scaling environment where servers routinely start and stop in response to changing load.

### 5.4 Where it fits in production

Every production server needs graceful shutdown handling since deployments scaling and maintenance all routinely trigger server restarts.

---

## 6. Examples

### 6.1 Beginner example

A plain Python process that catches SIGTERM and SIGINT and runs its cleanup before exiting. Start it in one terminal and stop it with Ctrl+C or with kill and its pid from another terminal.

```python
import os
import signal
import sys
import time


def handle_shutdown(signum, frame):
    print(f"Received {signal.Signals(signum).name}, cleaning up")
    print("Cleanup complete, exiting")
    sys.exit(0)


signal.signal(signal.SIGTERM, handle_shutdown)
signal.signal(signal.SIGINT, handle_shutdown)

print(f"Server running with pid {os.getpid()}. Press Ctrl+C or run kill <pid>", flush=True)
while True:
    time.sleep(1)
```

Stopping it with kill prints the lines below. Your pid will be different.

```text
Server running with pid 97957. Press Ctrl+C or run kill <pid>
Received SIGTERM, cleaning up
Cleanup complete, exiting
```

Without the handler SIGTERM would end the process straight away with no cleanup. This is the behaviour a server gets during every routine deployment if nobody handles the signal.

### 6.2 Intermediate example

An asyncio worker that keeps accepting requests until SIGTERM arrives. It then refuses new work and waits up to five seconds for requests already in flight. To keep the demo self contained the script sends SIGTERM to itself after half a second the way a deployment platform would.

```python
import asyncio
import os
import signal


async def handle_request(request_id: int):
    print(f"request {request_id} started")
    await asyncio.sleep(1.0)
    print(f"request {request_id} finished")


async def main():
    stop = asyncio.Event()
    loop = asyncio.get_running_loop()
    loop.add_signal_handler(signal.SIGTERM, stop.set)
    loop.add_signal_handler(signal.SIGINT, stop.set)

    in_flight = set()
    loop.call_later(0.5, os.kill, os.getpid(), signal.SIGTERM)

    request_id = 0
    while not stop.is_set():
        request_id += 1
        task = asyncio.create_task(handle_request(request_id))
        in_flight.add(task)
        task.add_done_callback(in_flight.discard)
        try:
            await asyncio.wait_for(stop.wait(), timeout=0.2)
        except TimeoutError:
            pass

    print(f"SIGTERM received, refusing new requests, waiting for {len(in_flight)} in flight")
    done, pending = await asyncio.wait(in_flight, timeout=5)
    for task in pending:
        task.cancel()
    print(f"finished {len(done)} requests, cancelled {len(pending)}, releasing resources")


asyncio.run(main())
```

Output:

```text
request 1 started
request 2 started
request 3 started
SIGTERM received, refusing new requests, waiting for 3 in flight
request 1 finished
request 2 finished
request 3 finished
finished 3 requests, cancelled 0, releasing resources
```

The five second limit matters. It must stay well below the platform grace period so the cleanup step still has time to run. Anything still pending after the limit is cancelled on purpose instead of being killed at random.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production server deployed behind a rolling update strategy handles SIGTERM by finishing in-flight requests closing its database connection pool cleanly and exiting allowing zero-downtime deployments.

---

## 7. Code Implementation

### 7.1 Complete implementation

In an MCP server built with the Python SDK the right place for cleanup is the lifespan hook. Code before yield runs at startup and the finally block runs when the server stops serving. For a stdio server that happens when the host closes stdin which is the first step of the MCP shutdown sequence. The example connects an in-memory client to the server so you can run it as one file. Here the finally block runs when that client disconnects.

```python
import asyncio
import sqlite3
from contextlib import asynccontextmanager
from dataclasses import dataclass

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer


@dataclass
class AppState:
    db: sqlite3.Connection


@asynccontextmanager
async def lifespan(server: MCPServer):
    db = sqlite3.connect(":memory:")
    db.execute("CREATE TABLE orders (id INTEGER, item TEXT)")
    db.execute("INSERT INTO orders VALUES (1, 'masala dosa'), (2, 'filter coffee')")
    print("startup: database opened")
    try:
        yield AppState(db=db)
    finally:
        db.close()
        print("shutdown: database closed")


mcp = MCPServer("orders", lifespan=lifespan)


@mcp.tool()
async def count_orders(ctx: Context) -> int:
    """Return how many orders are stored."""
    db = ctx.request_context.lifespan_context.db
    return db.execute("SELECT COUNT(*) FROM orders").fetchone()[0]


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("count_orders", {})
        print("orders:", result.content[0].text)
    print("client closed")


asyncio.run(main())
```

Output:

```text
startup: database opened
orders: 2
shutdown: database closed
client closed
```

### 7.2 Code explanation

- lifespan is an async context manager. MCPServer enters it when the server starts and leaves it when the server stops.
- The try and finally around yield guarantee db.close() runs even if the server stops because of an error.
- Tools reach the shared state through ctx.request_context.lifespan_context so there is one connection for the whole server instead of one per call.
- count_orders is async on purpose. MCPServer runs plain def tools in a worker thread and a sqlite3 connection refuses to be used from a thread other than the one that created it.
- In production you call mcp.run() instead of the in-memory client. We tested a stdio server with SDK 2.3. The finally block ran when stdin closed. A SIGTERM ended the process at once without running it because Python does not turn SIGTERM into an exception by default. So keep cleanup short enough to finish in the window after stdin closes and save important data as you go instead of only at shutdown.

### 7.3 Best coding practices

- Put every open and close pair in the lifespan hook instead of scattering cleanup across signal handlers.
- Handle SIGTERM explicitly in HTTP servers because it is the signal Docker and Kubernetes send first.
- Keep cleanup fast. A stdio server may get only a couple of seconds before the client escalates to SIGTERM and SIGKILL.
- Never write log lines to stdout in a stdio server because stdout carries the protocol messages. Use stderr or a log file.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's signal module and asyncio loop.add_signal_handler for catching shutdown signals in your own code.
- The MCP Python SDK. Its MCPServer class (called FastMCP in version 1) accepts a lifespan function whose cleanup runs on shutdown.
- Uvicorn which serves Streamable HTTP apps. It handles SIGTERM by finishing open requests and has a timeout_graceful_shutdown setting to cap the wait.

### 8.2 Frameworks

Container platforms decide how long a server gets. docker stop sends SIGTERM and waits 10 seconds by default before SIGKILL. Kubernetes sends SIGTERM to a pod and waits terminationGracePeriodSeconds which defaults to 30. A preStop hook can add a short pause so the load balancer stops sending traffic before shutdown begins.

### 8.3 Tools

Process monitoring tools can help verify a server actually completes graceful shutdown within an expected time frame.

### 8.4 When to use each

Implement explicit signal handling for any server with real cleanup needs like open connections or pending writes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Graceful shutdown prevents incomplete requests and leaked resources.
- It enables reliable zero-downtime deployments and scaling in production.

### 9.2 Drawbacks

- Implementing thorough cleanup logic adds some upfront development effort.
- A shutdown sequence that takes too long risks being forcibly terminated anyway.

### 9.3 Trade-offs

Graceful shutdown trades a small amount of implementation effort for significantly more reliable production operation.

### 9.4 Common mistakes

- Never handling SIGTERM explicitly leaving the server vulnerable to abrupt termination during routine deployments.
- Cleanup logic that takes too long getting forcibly killed before it can finish.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always handles SIGTERM explicitly keeping cleanup logic fast enough to finish well within the orchestration platform's grace period.

### 10.2 Optimization techniques

Track how long shutdown cleanup actually takes tuning it to comfortably fit within your deployment platform's grace period.

### 10.3 Performance recommendations

Stop accepting new requests immediately upon receiving a shutdown signal while still finishing already in-flight ones.

---

## 11. Real Company Usage

### 11.1 Kubernetes

Kubernetes documents a fixed termination sequence for every pod. It runs any preStop hook and sends SIGTERM and then waits the grace period of 30 seconds by default before SIGKILL. Any MCP server deployed on Kubernetes has to finish its cleanup inside that window.

### 11.2 Docker

The docker stop command sends SIGTERM to the main process of a container and waits 10 seconds by default before SIGKILL. A server started through a shell script that does not forward signals never sees SIGTERM and is always killed hard. Using exec in the script or an init process avoids this.

### 11.3 MCP specification and SDKs

The MCP lifecycle rules define shutdown for stdio as closing the server's input stream first and then escalating to SIGTERM and SIGKILL. The official Python SDK client follows this order with a short wait at each step.

### 11.4 Production architecture

A typical production MCP server handles SIGTERM explicitly and does its cleanup in a lifespan hook. It finishes in-flight work within a time limit that sits well inside the platform grace period.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server that handles a shutdown signal gracefully finishing an in-flight operation before exiting.

### 12.2 Step-by-step implementation

1. Build a server with a signal handler for SIGTERM.
2. Simulate an in-flight operation that takes a short noticeable amount of time.
3. Trigger a shutdown signal while this operation is in progress.
4. Confirm the operation completes before the server actually exits.

### 12.3 Production-ready approach

A production-ready approach handles SIGTERM explicitly testing that cleanup reliably completes within the deployment platform's configured grace period.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a server with no explicit signal handling getting abruptly killed during routine deployments and leaving requests incomplete.

### 13.2 Debugging techniques

When investigating incomplete requests after a deployment check whether the server actually handles shutdown signals gracefully.

### 13.3 Monitoring

Track shutdown duration and whether cleanup completes successfully both important signals for deployment reliability.

### 13.4 Logging

Log the start and completion of every shutdown sequence making it easy to confirm cleanup actually ran successfully.

### 13.5 Security

Ensure shutdown cleanup properly releases any sensitive credentials or connections the server was holding.

### 13.6 Cost optimization

Reliable graceful shutdown avoids the cost of incomplete work needing to be redone or investigated after an abrupt termination.

---

## 14. Summary

### 14.1 Key takeaways

- Graceful shutdown finishes in-flight requests and releases resources before a server actually exits.
- Handling SIGTERM explicitly is essential for reliable operation in production deployments.
- Cleanup tasks include closing connections flushing writes and releasing file handles.

### 14.2 Important points to remember

- This completes Module 10 Building MCP Servers covering the full practical lifecycle of a real server.
- Keep cleanup logic fast enough to finish within your deployment platform's grace period.
- The next module Building MCP Clients covers the practical implementation of clients.

### 14.3 Quick revision

Graceful shutdown handles SIGTERM explicitly finishing in-flight requests and releasing resources cleanly before a server exits essential for reliable production deployments. This completes Module 10 Building MCP Servers. The next module Building MCP Clients covers the practical implementation of clients.

