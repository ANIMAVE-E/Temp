# Reconnection Strategies

*AI Engineer › MCP › Transport Mechanisms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/reconnection-strategies

The previous lesson covered connection management: tracking each connection and marking it degraded when it fails. This lesson covers what happens next. A reconnection strategy decides when and how often to try again and what to restore once the connection is back.

![A lost connection recovering through repeated retries with backoff until it reconnects successfully](../images/reconnection-strategies/1785823857192-727385406.png)

*Detect the loss then retry with growing waits until the connection is back.*

---

## 1. Introduction

### 1.1 What is it?

A reconnection strategy is the planned way a client gets a lost connection back. It decides which errors are worth retrying and how long to wait between attempts and when to give up with a clear error. It also covers what to rebuild after reconnecting: a new MCP session and a fresh tool list and a careful decision about any call that was in flight.

### 1.2 Why does it exist?

Most connection failures are temporary. A server restarts during a deploy or a laptop changes Wi-Fi network or a load balancer drops idle connections. A client that gives up at the first error forces a human to fix something that would have healed itself. A client that retries instantly in a tight loop makes the outage worse.

### 1.3 Why should you learn it?

Retry logic is easy to write badly. Missing jitter causes retry storms. Retrying the wrong errors hides real bugs such as a revoked token. Blindly resending a tool call can repeat an action such as a refund. Getting these details right is a core reliability skill for any MCP client that talks over a network.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> If a phone call drops immediately redialing constantly without pause rarely helps and can be counterproductive while waiting a moment and trying again a few times giving up gracefully if it still fails is far more sensible. A reconnection strategy applies this same sensible pacing to a lost connection.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A remote server recovering from a brief outage can be overwhelmed if thousands of clients all reconnect at the exact same instant potentially causing the outage to recur. A well-designed reconnection strategy spreads out these attempts to avoid this problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a deliberate strategy an application either gives up too easily on a genuinely recoverable temporary failure or retries so aggressively that it makes the underlying problem worse.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Exponential backoff | Doubling the wait before each new attempt: 0.5 s then 1 s then 2 s and so on |
| Cap | The largest wait allowed so later attempts do not wait minutes |
| Jitter | Randomness added to each wait so many clients do not retry at the same instant |
| Full jitter | Picking the wait uniformly between zero and the backoff value |
| Max attempts | A limit after which the client stops and reports a clear failure |
| Retryable error | A temporary failure such as connection refused or a timeout. Errors like 401 or a bad request are not retryable |
| Idempotent call | A call that is safe to repeat because doing it twice has the same effect as doing it once |

### 3.2 Fundamental principles

The usual pattern is exponential backoff with jitter and a cap. Each attempt waits longer than the last so a struggling server gets breathing room. The randomness spreads clients out. The cap keeps the worst wait reasonable.

![Attempt 1 waiting 1 second attempt 2 waiting 2 seconds attempt 3 waiting 4 seconds and attempt 4 waiting 8 seconds](../images/reconnection-strategies/1785823860043-859408140.png)

*Each wait doubles: 1 s then 2 s then 4 s then 8 s.*

### 3.3 Important components

- Error classification: retry only temporary transport failures.
- Backoff with a cap: growing waits with an upper limit.
- Jitter: random spread so a fleet of clients does not move in step.
- A stop rule: max attempts or a total time budget then a clear error.
- Restoration: a new MCP session and a fresh tool list and a decision about the interrupted call.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The connection manager marks a connection degraded after a transport error or a failed health check.
> - The client checks the error. If it is not retryable (for example 401 Unauthorized) it reports it at once.
> - Otherwise it waits a random time between zero and the current backoff and then tries to connect again.
> - Each failure doubles the backoff up to the cap. After the max attempts it gives up with a clear error.
> - On success it sets up a new MCP session and fetches the tool list again.
> - It resends the interrupted call only if that call is safe to repeat. Otherwise it asks the user or checks the result first.

### 4.2 Internal processing

If every client waits the same fixed time they all come back at the same moment after an outage. This is called a thundering herd and it can knock the server over again just as it recovers. Random jitter spreads the retries across the whole waiting window.

![Many clients reconnecting at once with a fixed delay causing a thundering herd compared with many clients reconnecting with random jitter spreading out the retries](../images/reconnection-strategies/1785823861748-808174808.png)

*Jitter spreads many clients so they do not retry at the same instant.*

### 4.3 Data flow

Getting the transport back is not the whole job. For Streamable HTTP in protocol versions up to 2025-11-25 a server that restarted has forgotten your session. It answers requests that carry the old Mcp-Session-Id with HTTP 404 and the client must run initialize again to get a new session. The newer 2026-07-28 revision has no sessions so each request stands alone and there is nothing to re-initialise. In every version fetch the tool list again because the server may have changed during the outage.

![A reconnected client re-initializing and re-negotiating capabilities then restoring relevant application state](../images/reconnection-strategies/1785823863675-751891353.png)

*After reconnecting rebuild the session and the tool list.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When retries run out the client must stop and say so clearly: which server and what the last error was and how long it tried. A client stuck in a silent retry loop is harder to debug than one that failed loudly.

![Retries keep failing a max attempts limit is reached and a clear error is surfaced instead of retrying forever](../images/reconnection-strategies/1785823865489-477348620.png)

*After the last attempt stop and report a clear error.*

### 5.2 Component interaction

- The previous lesson's connection manager decides when a connection is degraded. This lesson decides what to do about it.
- The next lesson covers timeouts which decide how long one attempt or one call may take before it counts as failed.
- The SSE lesson introduced event ids and Last-Event-ID. Streamable HTTP uses them to resume a broken stream without losing messages.
- High availability in Module 15 covers the server side: running several instances so clients have something to reconnect to.

### 5.3 Scalability considerations

Jitter matters more as the number of clients grows. Ten clients retrying together is harmless. Ten thousand agents retrying together after a deploy can look like an attack. Servers can help by sending a retry hint (the SSE retry field or a Retry-After header) and clients should respect it.

### 5.4 Where it fits in production

Every client that talks to a remote MCP server needs a reconnection strategy. Local stdio hosts need a simpler version: restart a crashed server process a few times and then stop and show the error so a broken server does not restart in an endless loop.

---

## 6. Examples

### 6.1 Beginner example

Why does jitter matter so much? This simulation sends 1,000 clients through four retries. It counts the most clients that land in any single 100 millisecond slot with fixed delays and with full jitter.

```python
import random
from collections import Counter

random.seed(42)
CLIENTS = 1000


def busiest_slot(delays: list[float]) -> int:
    slots = Counter(int(d * 10) for d in delays)
    return max(slots.values())


for attempt in range(4):
    fixed = [2**attempt for _ in range(CLIENTS)]
    jittered = [random.uniform(0, 2**attempt) for _ in range(CLIENTS)]
    print(
        f"retry {attempt + 1}: fixed backoff puts {busiest_slot(fixed)} clients in one 100 ms slot, "
        f"full jitter puts at most {busiest_slot(jittered)}"
    )
```

```text
retry 1: fixed backoff puts 1000 clients in one 100 ms slot, full jitter puts at most 117
retry 2: fixed backoff puts 1000 clients in one 100 ms slot, full jitter puts at most 67
retry 3: fixed backoff puts 1000 clients in one 100 ms slot, full jitter puts at most 35
retry 4: fixed backoff puts 1000 clients in one 100 ms slot, full jitter puts at most 24
```

With fixed backoff every client hits the server in the same instant on every retry. With full jitter the worst slot holds about a tenth of them on the first retry and it keeps falling as the window grows.

### 6.2 Intermediate example

After reconnecting the client must decide whether to resend the call that was cut off. The server may have finished it before the connection dropped. MCP tools can declare annotations such as readOnlyHint and idempotentHint and a client can use them as a guide. The server here declares one read only tool and one tool that moves money. Save it as ann_server.py.

```python
from mcp.server.mcpserver import MCPServer
from mcp.types import ToolAnnotations

mcp = MCPServer("orders")


@mcp.tool(annotations=ToolAnnotations(read_only_hint=True))
def order_status(order_id: str) -> str:
    """Look up the delivery status of an order."""
    return f"Order {order_id} is out for delivery"


@mcp.tool(annotations=ToolAnnotations(read_only_hint=False, idempotent_hint=False))
def refund_order(order_id: str) -> str:
    """Issue a refund for an order."""
    return f"Refund started for {order_id}"
```

```python
import asyncio

from mcp import Client

from ann_server import mcp


def safe_to_retry(tool) -> bool:
    hints = tool.annotations
    return bool(hints and (hints.read_only_hint or hints.idempotent_hint))


async def main():
    async with Client(mcp) as client:
        tools = await client.list_tools()
        for tool in tools.tools:
            print(f"{tool.name}: retry after reconnect = {safe_to_retry(tool)}")


asyncio.run(main())
```

```text
order_status: retry after reconnect = True
refund_order: retry after reconnect = False
```

Client(mcp) connects to the server object in the same process which is handy for tests. Annotations are hints from the server and not guarantees so only trust them from servers you trust. For a call that is not safe to repeat check its outcome first or ask the user.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company redeploys its remote ticket server and every instance restarts within a minute. Hundreds of agent backends lose their sessions. Each one waits a random time up to its current backoff and reconnects and gets a new session and refetches the tool list. Read only lookups that were cut off are resent automatically. A create_ticket call that was cut off is checked by searching for the ticket before trying again.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a reconnect loop for a Streamable HTTP server. It retries only connection errors and uses capped exponential backoff with full jitter and gives up after six attempts with the real error. To make it self contained the script starts the server two seconds late so the first attempts fail. Save the server as orders_server.py.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("orders")


@mcp.tool()
def order_status(order_id: str) -> str:
    """Look up the delivery status of an order."""
    return f"Order {order_id} is out for delivery"


if __name__ == "__main__":
    mcp.run(transport="streamable-http", host="127.0.0.1", port=8097)
```

```python
import asyncio
import random
import sys
from contextlib import AsyncExitStack

import httpx2
from mcp import Client

URL = "http://127.0.0.1:8097/mcp"
RETRYABLE = (httpx2.ConnectError, httpx2.ConnectTimeout, httpx2.RemoteProtocolError, ConnectionError)


def root_causes(exc: BaseException):
    if isinstance(exc, BaseExceptionGroup):
        for inner in exc.exceptions:
            yield from root_causes(inner)
    else:
        yield exc


def is_retryable(exc: BaseException) -> bool:
    return any(isinstance(cause, RETRYABLE) for cause in root_causes(exc))


def backoff_delay(attempt: int, base: float = 0.5, cap: float = 8.0) -> float:
    return random.uniform(0, min(cap, base * 2**attempt))


async def connect_with_backoff(stack: AsyncExitStack, url: str, max_attempts: int = 6) -> Client:
    for attempt in range(max_attempts):
        try:
            return await stack.enter_async_context(Client(url))
        except Exception as exc:
            if not is_retryable(exc) or attempt == max_attempts - 1:
                raise
            delay = backoff_delay(attempt)
            cause = type(next(root_causes(exc))).__name__
            print(f"attempt {attempt + 1} failed ({cause}); retrying in {delay:.2f} s")
            await asyncio.sleep(delay)


async def start_server_later(seconds: float):
    await asyncio.sleep(seconds)
    return await asyncio.create_subprocess_exec(
        sys.executable,
        "orders_server.py",
        stdout=asyncio.subprocess.DEVNULL,
        stderr=asyncio.subprocess.DEVNULL,
    )


async def main():
    server_task = asyncio.create_task(start_server_later(2.0))
    async with AsyncExitStack() as stack:
        client = await connect_with_backoff(stack, URL)
        result = await client.call_tool("order_status", {"order_id": "BLR-1042"})
        print("connected:", result.content[0].text)
    server = await server_task
    server.terminate()
    await server.wait()


asyncio.run(main())
```

One run printed this. The waits are random so yours will differ:

```text
attempt 1 failed (ConnectError); retrying in 0.20 s
attempt 2 failed (ConnectError); retrying in 0.24 s
attempt 3 failed (ConnectError); retrying in 0.18 s
attempt 4 failed (ConnectError); retrying in 2.90 s
connected: Order BLR-1042 is out for delivery
```

### 7.2 Code explanation

- backoff_delay picks a random wait between zero and base times two to the power of the attempt and never more than the cap. This is full jitter.
- The SDK wraps transport errors in an ExceptionGroup because it runs its work in a task group. root_causes digs out the real errors so is_retryable can check them.
- Only connection level errors are retried. A 401 or a bad URL is raised at once because waiting will not fix it.
- On the last attempt the original exception is raised so the caller sees the real cause and not a vague message.
- The loop does not sleep after the final failure. The original version did which wasted up to 17 seconds before reporting the error.
- Entering Client through an AsyncExitStack means a successful connection is closed properly when the stack closes.

### 7.3 Best coding practices

- Always add jitter to exponential backoff and always cap the delay.
- Retry only errors that can heal by themselves.
- Keep the last error and report it when you give up.
- Never resend a call that changes data unless it is idempotent or you have checked it did not already happen.
- Fetch the tool list again after every reconnect.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tenacity in Python and p-retry in Node for retry loops with backoff and jitter.
- The MCP SDKs which handle the session handshake for each new connection. The Python server can store events for stream resumption when given an event_store.
- httpx (httpx2 in Python SDK 2) whose transport errors are the usual signal to retry.

### 8.2 Frameworks

Hosts usually build reconnection into their connection layer and show progress such as reconnecting in their UI. If you build on an agent framework check whether it reconnects for you or expects you to create a new client after a failure.

### 8.3 Tools

To test your strategy stop the server in the middle of a session and start it again. Watch the client's log. A proxy such as Toxiproxy can also inject latency or cut connections on purpose.

### 8.4 When to use each

Use capped exponential backoff with full jitter for any network client. A fixed short retry is fine only for a single local process where no herd is possible. For stdio servers restart the process a few times with backoff and then stop.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Clients recover from restarts and network blips without human help.
- Jitter protects a recovering server from retry storms.
- Clear stop rules turn endless hidden retries into a visible error.

### 9.2 Drawbacks

- More code paths to test especially around interrupted calls.
- Backoff that is too long makes recovery slow. Backoff that is too short adds load.

### 9.3 Trade-offs

A reconnection strategy trades some complexity for resilience. The main tuning trade is speed of recovery against load on the server which you control with the base delay and the cap and the attempt limit.

### 9.4 Common mistakes

- Retrying in a tight loop with no delay.
- Backoff without jitter so all clients move in step.
- Retrying every error including 401 and 400.
- Reusing an old session id after the server restarted.
- Automatically resending a tool call that charges money or sends an email.

---

## 10. Best Practices

### 10.1 Industry standards

Capped exponential backoff with full jitter is the widely used default. Cloud SDKs and HTTP clients use variations of it. Respect Retry-After and SSE retry hints from the server when they are present.

### 10.2 Optimization techniques

Start with a small base such as 0.5 seconds so short blips heal fast. Cap at around 30 seconds for background reconnects. Use a total time budget for user facing calls so a user never waits longer than they would accept.

### 10.3 Performance recommendations

Reconnect in the background and keep serving tools from other healthy servers. Do not block the whole host while one server reconnects.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud client libraries retry temporary errors with exponential backoff and jitter by default. The same pattern applies to an MCP client.

### 11.2 OpenAI

OpenAI's official Python SDK retries connection errors and some status codes such as 429 and 5xx with exponential backoff. It retries twice by default and the limit is configurable with max_retries.

### 11.3 Anthropic

Anthropic's official SDKs also retry connection errors and overloaded or rate limited responses with backoff by default and expose a max_retries setting.

### 11.4 AWS

The AWS Architecture Blog post on exponential backoff and jitter compared several jitter styles and showed full jitter spreading load well. It is a common reference for this pattern.

### 11.5 Amazon

AWS SDKs ship standard and adaptive retry modes that combine exponential backoff with jitter and a retry quota.

### 11.6 Microsoft

Azure SDKs and the Polly library for .NET provide retry policies with exponential backoff and jitter that are widely used for the same purpose.

### 11.7 Production architecture

A typical production client classifies errors and reconnects with capped full jitter backoff. It creates a fresh session and tool list after reconnecting and resends only safe calls. It reports a clear error after its attempt limit.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the reconnect loop from section 7 and use it against a server you stop and restart.

### 12.2 Step-by-step implementation

1. Run orders_server.py and connect with the reconnect loop.
2. Stop the server and confirm the client logs each attempt with growing random waits.
3. Start the server again and confirm the client reconnects and calls the tool.
4. Point the client at a URL that never comes up and confirm it gives up after six attempts with the real ConnectError.
5. Add tool annotations and only resend calls to read only or idempotent tools after a reconnect.

### 12.3 Production-ready approach

A production ready strategy retries only temporary errors with capped full jitter backoff and a clear limit. It rebuilds the session and tool list after reconnecting and never repeats an unsafe call blindly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are retry storms after a deploy because jitter is missing and clients stuck on HTTP 404 because they keep sending an expired session id. Another is a duplicate action because an interrupted tool call was resent automatically.

### 13.2 Debugging techniques

Plot reconnect attempts per second on the server after a deploy. Sharp spikes at regular intervals mean clients without jitter. For a single client log every attempt with its delay and error and check that the last error matches what you see when you connect by hand.

### 13.3 Monitoring

Track reconnect attempts and successes and give ups per server. A rise in give ups points to a real outage. A rise in attempts with quick successes points to flaky networks or aggressive idle timeouts.

### 13.4 Logging

Log each attempt with the server name and attempt number and delay and the root error. Log the final give up once with a summary.

### 13.5 Security

A reconnect must authenticate again like a new connection. Treat 401 and 403 as reasons to refresh credentials or stop and never as errors to retry blindly. Do not log tokens while logging failed attempts.

### 13.6 Cost optimization

Good backoff avoids wasted attempts against a server that is down. Giving up after a sensible limit stops background clients from burning resources for hours.

---

## 14. Summary

### 14.1 Key takeaways

- Reconnect with capped exponential backoff and full jitter and a clear attempt limit.
- Retry only temporary errors and report the real error when you give up.
- After reconnecting create a new session if needed and refetch tools and resend only calls that are safe to repeat.

### 14.2 Important points to remember

- Jitter prevents thundering herds when many clients reconnect at once.
- HTTP 404 on an old Mcp-Session-Id means start a new session with initialize.
- Tool annotations such as readOnlyHint and idempotentHint help decide what is safe to resend.
- The next lesson covers timeouts.

### 14.3 Quick revision

A reconnection strategy retries temporary failures with capped exponential backoff and full jitter and stops with a clear error after a limit. After reconnecting it rebuilds the session and tool list and resends only calls that are safe to repeat. The next lesson covers timeouts: how long to wait before an attempt or a call counts as failed.

