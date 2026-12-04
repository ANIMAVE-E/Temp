# Remote MCP Servers

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-remote-mcp-servers

A local server lives and dies with the user's app. A remote server is a web service. It runs all the time and serves many people and it can be reached by anyone who finds the address. **Remote MCP servers** use the same tools and messages as local ones. Almost everything around them changes. They need login and encryption. Several copies must work side by side. They must also refuse requests from places they do not recognise. Most remote server problems are ordinary web service problems that teams forget to think about.

![A clinic app and a staff assistant connect to a load balancer with TLS. It sends requests to server instance 1 or instance 2 and both use a shared database](../images/aad-remote-mcp-servers/overview.png)

*Requests can go anywhere because state lives in the shared database.*

This lesson covers what changes when a server goes remote and how to run one as a service. A Python example then starts a real server over HTTP in stateless mode with a health check. It refuses requests with an unknown Host header or an unknown Origin header.

---

## 1. Understanding Remote Servers

These words describe a server running as a service.

- **Remote server:** An MCP server reached over the network.
- **Instance:** One running copy of the server.
- **Load balancer:** A service that spreads requests across instances.
- **Stateless mode:** The server keeps nothing between requests so any instance can answer.
- **Health check:** A simple URL that shows whether an instance is working.
- **DNS rebinding:** An attack that tricks a browser into reaching a private server.
- **TLS:** Encryption for traffic over the network.

> 💡 **Think of It Like This**
> 
> Think of the token counters at a busy temple in Deoghar during the Shravan rush. In the old days each window kept its own notebook. If you moved to another window nobody knew your place.
> 
> Now each devotee holds a printed token with all the details. Any window can serve any token. Staff check that the token is genuine before serving.
> 
> **Each window is an instance and the old notebook is state kept in one process. The printed token is a stateless request. Checking it is genuine is the Host check and login.**

---

## 2. A Real Story: The Session Lost in the Rush

Deoghar in Jharkhand sees huge crowds during the Shravani Mela. Clinics there get far more calls than usual in that month.

### 2.1 The Setup

A clinic group in Deoghar ran an MCP server for doctor slots. Director Dr Anupam Jha wanted both the patient app and the front desk assistant to use it. Developer Ruchi Mishra deployed one copy on a cloud server with the default settings.

### 2.2 What Went Wrong

As the crowds arrived Ruchi added a second instance behind a load balancer. Each instance kept its sessions in its own memory. A client's first request reached one instance and the next reached the other. Calls began failing with session not found.

A security review then found the server open on the internet with no login. Anyone who found the address could read doctor schedules.

![A second instance is added for the rush. Sessions are kept in one process so the next request lands on the other one and session not found errors follow](../images/aad-remote-mcp-servers/lost-session.png)

*Memory inside one process does not survive a second instance.*

### 2.3 Running It as a Service

Ruchi changed how the server ran without touching its tools.

> 💡 **Step by Step**
> 
> - The server moved to stateless mode so any instance could answer.
> - Slot data lived in a shared database.
> - A health check let the load balancer skip a sick instance.
> - Only known Host values were accepted and TLS ended at the load balancer.
> - Every request needed a token and a limit per client.

---

## 3. What Changes When a Server Goes Remote

The protocol stays the same. The surroundings do not.

| Concern | Local on stdio | Remote on HTTP |
|---|---|---|
| Who starts it | The host | Your operations setup |
| Who can reach it | Only the local app | Anyone with the address |
| Login | The user's own machine | Tokens on every request |
| Scale | One user | Many users and instances |
| Failure | One user is affected | Everyone is affected |

---

## 4. Running It as a Service

Treat a remote server like any production web service.

- **Prefer stateless:** Turn on stateless mode and keep data in a shared store.
- **Add a health check:** A plain URL lets load balancers and monitors test each instance.
- **Use TLS:** Never send tokens or data in plain text.
- **Check Host and Origin:** These stop DNS rebinding attacks from a browser.
- **Limit traffic:** Set rate limits per client and limits on body size.
- **Log with care:** Keep request IDs and leave out private data.

### 4.1 What Stateless Mode Gives Up

Stateless mode is not free. With no session the server cannot hold a stream open to one client between requests. Features that need the server to reach back to the client in the middle of a call are limited. Examples are asking the user a question during a tool call or sending progress over a long lived stream. Most tool servers never need these. If yours does you have two choices. Keep sessions and make the load balancer send each session to the same instance. Or store session data in a shared store such as Redis so any instance can pick it up.

### 4.2 A Typical Deployment

- **Edge:** A load balancer or gateway ends TLS and applies rate limits.
- **Instances:** Two or more copies of the server run behind it. Each one answers `/health`.
- **Shared data:** A database holds slots and bookings so no instance keeps its own copy.
- **Login:** Every request carries a token that the server checks before any tool runs.
- **Monitoring:** Logs carry a request ID so one failing call can be traced across instances.

![A request passes TLS and a Host and Origin check and a token check and a rate limit before the tool runs](../images/aad-remote-mcp-servers/checks.png)

*Each check happens before any tool code.*

> **Golden Rule**
> 
> Keep remote servers stateless where you can. Any instance should be able to answer any request.

---

## 5. Connecting From Clients

Clients also need to behave differently over a network.

- **Use the URL:** The Python Client accepts a URL for Streamable HTTP.
- **Send a token:** The next lesson covers how to get one.
- **Expect failures:** Networks drop calls so use retries from **Handling Agent Failures**.
- **Set timeouts:** A slow server should not hold an agent forever.
- **Avoid repeats:** Use IDs so a retried action does not run twice.

---

## 6. Run a Remote Server in Python

This example starts a real server over HTTP on a local port in stateless mode with JSON replies. It adds a health check and lists the Host and Origin values it accepts. A client calls a tool and three raw requests test the checks.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`. Port 8766 must be free.

```python
import asyncio
import json
import logging
import socket
import subprocess
import sys
import time
import urllib.error
import urllib.request

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.transport_security import TransportSecuritySettings
from starlette.requests import Request
from starlette.responses import JSONResponse

logging.disable(logging.CRITICAL)
PORT = 8766
server = MCPServer("deoghar-clinic", version="1.0")


@server.tool()
def next_slot(doctor: str) -> str:
    """Next free slot for a doctor at the clinic."""
    return f"{doctor} is free at 4:30 PM today"


@server.custom_route("/health", methods=["GET"])
async def health(request: Request) -> JSONResponse:
    return JSONResponse({"status": "ok"})


def wait_for_port(port):
    for _ in range(100):
        with socket.socket() as s:
            if s.connect_ex(("127.0.0.1", port)) == 0:
                return
        time.sleep(0.1)
    raise RuntimeError("server did not start")


def raw_post(host_header, origin=None):
    body = {"jsonrpc": "2.0", "id": 1, "method": "tools/list"}
    headers = {"Host": host_header, "Accept": "application/json, text/event-stream",
               "Content-Type": "application/json", "MCP-Protocol-Version": "2025-11-25"}
    if origin:
        headers["Origin"] = origin
    request = urllib.request.Request(f"http://127.0.0.1:{PORT}/mcp", data=json.dumps(body).encode(), headers=headers)
    try:
        with urllib.request.urlopen(request) as reply:
            return reply.status
    except urllib.error.HTTPError as e:
        return e.code


async def main():
    proc = subprocess.Popen([sys.executable, __file__, "serve"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        wait_for_port(PORT)
        with urllib.request.urlopen(f"http://127.0.0.1:{PORT}/health") as reply:
            print(f"health check     {json.load(reply)}")
        async with Client(f"http://127.0.0.1:{PORT}/mcp") as client:
            result = await client.call_tool("next_slot", {"doctor": "Dr Jha"})
            print(f"client over HTTP {result.content[0].text}")
        print(f"allowed Host     HTTP {raw_post(f'127.0.0.1:{PORT}')}")
        print(f"unknown Host     HTTP {raw_post('evil.example')}")
        print(f"unknown Origin   HTTP {raw_post(f'127.0.0.1:{PORT}', origin='http://evil.example')}")
    finally:
        proc.terminate()
        proc.wait(timeout=5)


if len(sys.argv) > 1:
    server.run("streamable-http", host="127.0.0.1", port=PORT, stateless_http=True, json_response=True,
               transport_security=TransportSecuritySettings(allowed_hosts=[f"127.0.0.1:{PORT}"],
                                                            allowed_origins=[f"http://127.0.0.1:{PORT}"]))
else:
    asyncio.run(main())
```

### 6.2 What You Will See

Save the file as clinic_remote.py and run `python clinic_remote.py`.

```text
health check     {'status': 'ok'}
client over HTTP Dr Jha is free at 4:30 PM today
allowed Host     HTTP 200
unknown Host     HTTP 421
unknown Origin   HTTP 403
```

### 6.3 How the Code Works

1. **custom_route.** Adds a plain /health URL beside the MCP endpoint.
2. **stateless_http and json_response.** Make each request stand alone with a plain JSON reply.
3. **TransportSecuritySettings.** Lists the Host values and the browser Origin values the server accepts.
4. **raw_post.** Sends one request by hand with a chosen Host header and an optional Origin header.

Look at the last three lines. The allowed Host got HTTP 200. The unknown Host got HTTP 421 and the unknown Origin got HTTP 403. Both were refused before any tool code ran. The Python client sends no Origin header because it is not a browser so it passes. The tools themselves needed no change to run this way.

### 6.4 Try These Changes Yourself

1. Start a second copy on another port and call both with one client each.
2. Add a rate limit that refuses a client after five calls in a minute.
3. Add the database status to the health check.

---

## 7. Common Mistakes

Most of these come from treating a remote server like a local one. The Deoghar clinic made the first two.

### 7.1 Mistakes Teams Make

- **Opening a server to the internet with no login.** Scanners find open addresses within days.
- **Keeping sessions or data in one process.** The second instance knows nothing about them.
- **Sending traffic without TLS.** Tokens and patient data can be read on the way.
- **Skipping Host and Origin checks.** A web page in a browser can be used to reach a private server.
- **Running with no rate limits.** One buggy agent in a loop can take the server down for everyone.
- **Having no health check for the load balancer.** Traffic keeps going to a broken instance.

> **Golden Rule**
> 
> Put login in front of every remote server before its first deployment. An open server is found sooner than you expect.

---

## 8. Interview Questions

These questions check whether you can run a server as a service.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What changes for a remote server? | Login and encryption and scale and failure handling. |
| Why use stateless mode? | So any instance can answer any request. |
| What does a health check do? | Lets load balancers skip a broken instance. |
| Why validate the Host header? | To stop DNS rebinding attacks. |
| Where should shared data live? | In a shared store and not in one process. |
| Which transport do remote servers use? | Streamable HTTP. |
| What does stateless mode give up? | Long lived per client streams and server requests back to the client in the middle of a call. |
| What status does the Python SDK return for an unknown Host? | HTTP 421 and HTTP 403 for an unknown Origin. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A remote server is a web service.
- Stateless mode lets instances share the load.
- Use TLS and validate Host and Origin.
- Add health checks and rate limits.
- Never leave a server open with no login.

### 9.2 What Comes Next

Every remote server needs to know who is calling. The next lesson **MCP Authentication and Authorization** covers that.

