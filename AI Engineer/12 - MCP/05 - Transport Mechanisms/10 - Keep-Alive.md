# Keep-Alive in MCP

*AI Engineer › MCP › Transport Mechanisms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/keep-alive

The previous lesson covered timeouts: when to give up on a request. This final lesson of Module 5 covers keep-alive. It keeps a healthy but quiet connection from being cut by the network and helps a client notice when a connection has died in silence.

![An idle connection sending a periodic ping to a server receiving a pong back and staying alive and trusted as a result](../images/keep-alive/1785824166819-173649651.png)

*Small regular signals keep an idle connection alive.*

---

## 1. Introduction

### 1.1 What is it?

Keep-alive means sending small regular signals over a connection that would otherwise be quiet. In MCP there are two kinds. Servers send SSE comment lines on long streams so proxies see traffic. Clients or servers send the MCP ping request and expect an empty reply which proves the other side is still responding. Together they keep idle connections open and catch dead ones early.

### 1.2 Why does it exist?

Load balancers and proxies and firewalls and NAT routers close connections that carry no data for a while. Common limits range from about 60 seconds to a few minutes. A tool that works quietly for two minutes or an SSE stream waiting for the next notification looks dead to them and gets cut. The opposite problem also exists. A connection can die without any error and the client only finds out when its next request hangs.

### 1.3 Why should you learn it?

Bugs of the form it fails only after the app has been idle for a while are almost always keep-alive problems. They are hard to reproduce on a laptop because there is no proxy in the way and they show up only in production. Knowing the mechanisms lets you find and fix them quickly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A security guard doing a periodic radio check-in proves to headquarters they are still on duty even during a quiet shift with nothing else to report. Keep-alive messages serve this same purpose for a connection proving it is still alive during a quiet period with no real traffic.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A finance team's MCP server exports a ledger in about 90 seconds. In testing it always works. In production the company load balancer has a 60 second idle timeout and every export fails at exactly one minute. The fix is a server that sends a keep-alive comment on the stream every 15 seconds or a longer idle timeout on the load balancer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Devices in the middle of a network cannot tell a quiet healthy connection from a dead one. Keep-alive traffic answers that question for them. MCP ping answers a different question for the client: is the server process still responding at all.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Idle timeout | How long a proxy or load balancer or firewall lets a connection carry no data before closing it |
| SSE keep-alive comment | A line starting with a colon sent on an SSE stream. Clients ignore it but it counts as traffic |
| MCP ping | A request with method ping that either side may send. The receiver must reply promptly with an empty result |
| Keep-alive interval | How often keep-alive signals are sent. It must be shorter than the smallest idle timeout in the path |
| Missed ping | A ping with no reply within its timeout. Several in a row suggest a stuck or dead peer |
| TCP keepalive | An operating system feature that probes idle TCP connections. Its defaults are often two hours so it rarely helps here |
| HTTP keep-alive | Reusing one TCP connection for many HTTP requests. Despite the name it is about reuse and not about idle traffic |

### 3.2 Fundamental principles

When a connection goes quiet a device in the middle may drop it without telling either side. The next message then fails or hangs. Keep-alive makes sure the connection is never quiet for longer than the shortest idle timeout in the path.

![A connection going idle an intermediary or OS assuming it is dead and the connection being silently dropped without notice](../images/keep-alive/1785824170988-43311588.png)

*A quiet connection can be dropped by a device in the middle.*

### 3.3 Important components

- Server side stream keep-alive: SSE comments on long open responses.
- Client side liveness checks: MCP ping with a timeout and a limit on missed pings.
- The idle timeouts of every proxy and load balancer between client and server.
- The interval which must sit comfortably below the smallest of those timeouts.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A connection or stream goes quiet because a tool is working or nothing is happening.
> - On an SSE stream the server writes a comment line every 15 seconds or so. Proxies see traffic and keep the connection open.
> - On its own schedule the client sends a ping when the connection has been idle for a while.
> - If the reply arrives within the timeout the connection is healthy. If it does not the client counts a miss.
> - After several misses in a row the client treats the connection as dead and starts its reconnection strategy.

### 4.2 Internal processing

Sending keep-alives too often wastes a little bandwidth and wakes up idle servers. Sending them too rarely lets the idle timeout win. A common choice is 15 to 30 seconds for SSE comments and 30 to 60 seconds for pings on idle connections. Always check the actual idle timeouts in your path first.

![Too frequent keep-alive wasting bandwidth and resources and too infrequent keep-alive letting the idle timeout happen first anyway](../images/keep-alive/1785824177244-307084491.png)

*Too often wastes traffic. Too rarely lets the idle timeout win.*

### 4.3 Data flow

Keep-alive matters most for long lived HTTP pieces: SSE responses that stream progress for a slow tool and standing SSE streams that wait for server notifications. stdio has no proxies in the middle so idle drops do not happen there. Ping is still useful on stdio to spot a server that is alive but stuck.

![stdio WebSocket and long-lived HTTP as transports where keep-alive relevance matters](../images/keep-alive/1785824181398-512825328.png)

*Long streams need keep-alive far more than short requests.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson completes Module 5 on transport mechanisms. It covered stdio and Streamable HTTP and SSE then remote and local servers and then the reliability pieces: connection management and reconnection and timeouts and keep-alive.

![Module 5 complete covering stdio HTTP WebSockets and SSE remote and local servers and connection management reconnection timeouts and keep-alive](../images/keep-alive/1785824186358-25735847.png)

*Module 5 is complete: transports and connection reliability.*

### 5.2 Component interaction

- The next module covers MCP Resources: data that the host application chooses to read from a server and give to the model.
- The connection management lesson used ping as a health check. Keep-alive applies the same idea on a schedule to idle connections.
- The timeouts lesson set how long one request may take. Each ping needs its own short timeout too.
- The SSE lesson showed comment lines in the stream format. Here they do the keep-alive work.

### 5.3 Scalability considerations

Keep-alive traffic is tiny but it multiplies by the number of open connections. Ten thousand idle connections pinged every 30 seconds is about 333 pings a second. Send pings only on idle connections and do not ping connections that are already busy with real traffic.

### 5.4 Where it fits in production

Any MCP server behind a load balancer or proxy needs stream keep-alive or long enough idle timeouts. Long running hosts and agents benefit from client side pings on idle connections so they find dead servers before a user does.

---

## 6. Examples

### 6.1 Beginner example

The Python SDK already sends stream keep-alive comments. This server has a tool that takes 20 seconds. Save it as idle_server.py and run it.

```python
import anyio
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("exports")


@mcp.tool()
async def export_ledger(month: str) -> str:
    """Export the ledger for a month. Takes about 20 seconds."""
    await anyio.sleep(20)
    return f"Ledger for {month} exported"


if __name__ == "__main__":
    mcp.run(transport="streamable-http", host="127.0.0.1", port=8098)
```

Calling export_ledger over Streamable HTTP (after the usual initialize) returns an SSE stream. This is what arrived:

```text
: ping - 2026-11-30 07:35:41.047909+00:00

event: message
data: {"jsonrpc":"2.0","id":2,"result":{"content":[{"text":"Ledger for 2026-11 exported","type":"text"}],"isError":false,"structuredContent":{"result":"Ledger for 2026-11 exported"}}}
```

The first line arrived 15 seconds into the call. It starts with a colon so it is an SSE comment. The client ignores it but every proxy on the way sees traffic. For a tool that runs longer one comment arrives every 15 seconds until the result is ready.

### 6.2 Intermediate example

Keep-alive from the server is useless if a proxy cuts the connection sooner or buffers the comments. For an MCP server behind nginx the stream route needs settings like these:

```nginx
location /mcp {
    proxy_pass http://127.0.0.1:8098;
    proxy_http_version 1.1;
    proxy_buffering off;
    proxy_read_timeout 300s;
    proxy_send_timeout 300s;
}
```

proxy_buffering off sends each SSE line through at once. proxy_read_timeout is the nginx idle limit while waiting for data from the server. Its default is 60 seconds. Cloud load balancers have the same setting under other names such as the idle timeout on an AWS Application Load Balancer which also defaults to 60 seconds.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An agent backend keeps connections open to four remote MCP servers all day. It sends a ping to any connection that has been idle for 45 seconds with a 5 second timeout. After three misses in a row it marks the connection dead and reconnects with backoff. Its servers send SSE keep-alive comments every 15 seconds and the load balancer idle timeout is set to 120 seconds.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a client side keep-alive loop that uses MCP ping. To see it react the server has a badly written tool that blocks its own event loop for 6 seconds. While it is blocked it cannot answer pings. Save it as busy_server.py.

```python
import time

from mcp.server.mcpserver import MCPServer

mcp = MCPServer("busy")


@mcp.tool()
async def rebuild_index() -> str:
    """Rebuild the search index. Badly written: it blocks the event loop."""
    time.sleep(6)
    return "index rebuilt"


if __name__ == "__main__":
    mcp.run()
```

```python
import sys
import time
import warnings

import anyio
from mcp import Client, MCPDeprecationWarning, StdioServerParameters

warnings.filterwarnings("ignore", category=MCPDeprecationWarning)

params = StdioServerParameters(command=sys.executable, args=["busy_server.py"])
START = time.perf_counter()


def log(message: str) -> None:
    print(f"[{time.perf_counter() - START:4.1f} s] {message}")


async def keep_alive(client: Client, interval: float, timeout: float, max_misses: int) -> None:
    misses = 0
    while True:
        await anyio.sleep(interval)
        try:
            with anyio.fail_after(timeout):
                await client.send_ping()
            if misses:
                log("ping answered again; connection is healthy")
            misses = 0
        except TimeoutError:
            misses += 1
            log(f"ping not answered within {timeout} s (miss {misses} of {max_misses})")
            if misses >= max_misses:
                log("server looks stuck; hand this connection to the reconnect logic")
                return


async def main():
    async with Client(params, mode="legacy") as client:
        async with anyio.create_task_group() as tg:
            tg.start_soon(keep_alive, client, 1.0, 1.5, 3)
            log("calling rebuild_index")
            result = await client.call_tool("rebuild_index", {})
            log(f"tool returned: {result.content[0].text}")
            await anyio.sleep(2.5)
            tg.cancel_scope.cancel()


anyio.run(main)
```

```text
[ 0.5 s] calling rebuild_index
[ 3.0 s] ping not answered within 1.5 s (miss 1 of 3)
[ 5.6 s] ping not answered within 1.5 s (miss 2 of 3)
[ 6.6 s] ping answered again; connection is healthy
[ 6.6 s] tool returned: index rebuilt
```

The short interval and timeout are only for the demo. Exact times will differ a little. Two pings were missed while the server was frozen and the third was answered so the loop did not give up. If the tool had blocked for longer the third miss would have handed the connection to the reconnect logic.

### 7.2 Code explanation

- keep_alive runs in a task group next to the real work and stops when the group is cancelled.
- anyio.fail_after gives each ping its own short timeout so a stuck server shows up as a miss instead of a hang.
- Requiring several misses in a row avoids treating one slow moment as a dead connection.
- mode="legacy" uses the initialize handshake where ping exists. The 2026-07-28 protocol revision removes ping so the SDK marks send_ping as deprecated and the script silences that warning. Under that revision each HTTP request stands alone and the server keeps long replies alive with SSE comments.
- A real client would ping only connections that have been idle and would use an interval like 30 to 60 seconds.

### 7.3 Best coding practices

- Find the smallest idle timeout in your path and keep every keep-alive interval well under it.
- Never block the server's event loop inside a tool. Use async calls or run blocking work in a thread so pings and other requests are still answered.
- Give each ping a short timeout and require a few misses before declaring a connection dead.
- Stop the keep-alive task when the connection closes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python SDK which sends SSE keep-alive comments every 15 seconds on its HTTP streams and offers send_ping on sessions that use the handshake protocol versions.
- sse-starlette which the SDK uses for SSE and which has a configurable ping interval.
- anyio for running a keep-alive task beside other work with timeouts.

### 8.2 Frameworks

Proxies and load balancers decide how long idle connections live. nginx uses proxy_read_timeout. AWS Application Load Balancer and Google Cloud load balancers and Azure Application Gateway each have their own idle or request timeout settings. Check them for every hop.

### 8.3 Tools

curl -N on a slow tool shows whether keep-alive comments really reach the client. If the call always fails at the same round number of seconds compare that number with the idle timeouts of each proxy in the path.

### 8.4 When to use each

Use SSE keep-alive comments on any stream that may sit quiet. Use client pings on long lived idle connections where you want early warning of a dead or stuck server. Short HTTP requests that finish in a second or two need neither.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Healthy idle connections and long streams survive proxies and load balancers.
- Dead or stuck peers are found before a user request hits them.

### 9.2 Drawbacks

- A little extra traffic on every idle connection.
- You must know the idle timeouts of infrastructure you may not control.

### 9.3 Trade-offs

Keep-alive trades a small steady overhead for connections that stay open and failures that are found early. The interval is the main dial: shorter is safer but costs more.

### 9.4 Common mistakes

- No keep-alive on long SSE streams behind a 60 second load balancer.
- Proxy buffering left on so keep-alive comments never reach the client in time.
- Confusing HTTP keep-alive (connection reuse) with idle traffic.
- Relying on TCP keepalive with its default interval of about two hours.
- Blocking the server's event loop so it cannot answer pings and looks dead.

---

## 10. Best Practices

### 10.1 Industry standards

Servers send SSE comments on idle streams every 15 to 30 seconds. Clients check idle connections every 30 to 60 seconds. Proxies and load balancers are configured with idle timeouts longer than the slowest expected quiet period.

### 10.2 Optimization techniques

Skip pings on connections that carried real traffic recently because that traffic already proves the connection works. Keep keep-alive messages as small as possible.

### 10.3 Performance recommendations

Set the interval just comfortably below the relevant idle timeout. About half the timeout is a safe rule. Do not send keep-alives far more often than needed.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud load balancers have a backend service timeout that also limits how long a streamed response can stay open. MCP servers behind them need it set above their longest tool.

### 11.2 OpenAI

OpenAI's streaming APIs send Server-Sent Events over long responses. Clients for them face the same proxy idle limits that MCP streams do.

### 11.3 Anthropic

Anthropic's streaming Messages API sends ping events in its SSE streams which serve the same keep-alive purpose as the comments an MCP server sends.

### 11.4 nginx

nginx closes a proxied connection when the upstream sends nothing for proxy_read_timeout which defaults to 60 seconds. This is one of the most common causes of MCP streams failing at exactly one minute.

### 11.5 Amazon

The AWS Application Load Balancer has an idle timeout of 60 seconds by default and it can be raised up to 4,000 seconds for long running streams.

### 11.6 Microsoft

Azure Load Balancer has a configurable TCP idle timeout and can send TCP reset on idle so clients learn quickly that a connection was closed.

### 11.7 Production architecture

A typical production setup sends SSE keep-alive comments every 15 seconds from the server. Proxies have buffering off and idle timeouts above the longest quiet period. Clients ping idle connections every 30 to 60 seconds and reconnect after a few misses.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Put the slow server from section 6.1 behind a proxy with a short idle timeout and make it survive.

### 12.2 Step-by-step implementation

1. Run idle_server.py and put nginx in front with proxy_read_timeout set to 10 seconds.
2. Call export_ledger through nginx and confirm the call survives because SSE comments arrive every 15 seconds. Then raise the tool time and lower the timeout until it fails and explain why.
3. Turn proxy_buffering on and watch the comments stop reaching the client.
4. Run keepalive.py against busy_server.py and change the block time to see the loop give up after three misses.
5. Fix busy_server.py by making the tool async so pings are answered during the work.

### 12.3 Production-ready approach

A production ready setup sends stream keep-alives from the server and configures every proxy for streaming. Clients ping idle connections with short timeouts and a miss limit and hand dead connections to the reconnection logic.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are calls that fail at exactly 60 seconds because of a proxy or load balancer default and streams where keep-alive comments are buffered by a proxy. Another is a server that misses pings because a tool blocks its event loop.

### 13.2 Debugging techniques

Write down the time to failure. A round number such as 30 or 60 or 100 seconds points to an idle timeout somewhere in the path. Call the server directly and then through each proxy in turn to find which hop cuts the connection.

### 13.3 Monitoring

Track connection drops grouped by how long the connection had been idle. Drops that cluster at one idle duration point to a timeout. Also track missed pings per server.

### 13.4 Logging

Log missed pings and the decisions they cause such as marking a connection dead. Do not log every successful ping in production because it only adds noise.

### 13.5 Security

Keep-alive travels on the same authenticated connection as everything else. Do not raise idle timeouts without limit on public endpoints because many idle connections can be used to tie up a server. Pair long timeouts with limits on connections per client.

### 13.6 Cost optimization

Use the longest interval that still stays safely under the idle timeout and skip pings on busy connections. That keeps keep-alive traffic close to nothing.

---

## 14. Summary

### 14.1 Key takeaways

- Keep-alive stops healthy idle connections and long streams from being cut and helps spot dead peers.
- Servers send SSE comments on quiet streams. Clients send MCP ping with a timeout on idle connections.
- The interval must stay well under the smallest idle timeout in the path.

### 14.2 Important points to remember

- Many proxies and load balancers close idle connections after 60 seconds by default.
- MCP ping exists in the handshake protocol versions and is removed in the 2026-07-28 revision.
- This completes Module 5 on transport mechanisms.
- The next module covers MCP Resources.

### 14.3 Quick revision

Keep-alive sends small signals on quiet connections: SSE comments from the server and pings from the client. They stop proxies from closing healthy connections and reveal dead ones early. This completes Module 5. The next module covers MCP Resources: data that the host application chooses to read from a server.

