# MCP Transport Mechanisms

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-transport-mechanisms

A transport is how MCP messages travel between a client and a server. The messages are the same on every transport. Two transports matter today. With **stdio** the host launches the server as a child process on the same machine and they talk through its input and output streams. With **Streamable HTTP** the server runs on its own and any number of clients reach it over the network. Picking the wrong one causes real problems. A shared system on stdio splits into many copies. A local file tool over HTTP opens a door it never needed.

![Two rows. With stdio the host launches a child process and they talk over stdin and stdout. With Streamable HTTP the server runs on its own and many clients connect and talk over HTTP POST and streams](../images/aad-mcp-transport-mechanisms/overview.png)

*One lives inside your machine. The other is a service.*

This lesson covers how each transport works and how to choose. A Python example then runs one server over both and shows who shares what.

---

## 1. Understanding Transports

These words describe how messages move. Every MCP message is a JSON-RPC 2.0 object. The transport only decides how those objects travel.

- **Transport:** The channel that carries MCP messages.
- **stdio:** Messages sent through a process's input and output streams.
- **Child process:** A program started and managed by another program.
- **Streamable HTTP:** Messages sent as HTTP POST requests to one endpoint.
- **SSE:** Server sent events. A way for a server to stream messages over HTTP.
- **Stateless server:** A server that keeps nothing between requests.

> 💡 **Think of It Like This**
> 
> Think of a jute mill office in Vizianagaram. The manager has a personal clerk who sits in his room and works only for him. When the manager leaves the clerk goes home.
> 
> The stores counter is different. It stays open all day and every supervisor walks up to the same counter and sees the same register.
> 
> **The personal clerk is a stdio server. The stores counter is a Streamable HTTP server. Giving every supervisor a personal clerk with a private register is how you get different counts.**

### 1.1 The Same Message on Every Transport

Here is a tool call as the client sends it. On stdio this is one line written to the server's standard input. Over Streamable HTTP the same text is the body of a POST request. The server code that reads it and runs the tool does not know or care which road it came by.

```json
{"jsonrpc": "2.0", "id": 7, "method": "tools/call", "params": {"name": "bale_stock", "arguments": {}}}
```

This is why you can move a server from one transport to another without touching the tools. Only the outer layer changes.

---

## 2. A Real Story: Five Laptops With Five Stock Counts

Vizianagaram in north Andhra has a long history of jute mills. Bales arrive by truck and each shift draws from the godown.

### 2.1 The Setup

A jute mill in Vizianagaram built an MCP server for bale stock. Owner Appala Naidu wanted his supervisors to ask an assistant how many bales were left. Developer Ramya Kandregula started on stdio because it was simple. The server kept a small stock file beside it.

### 2.2 What Went Wrong

It worked on the first supervisor's laptop so the team copied it to five laptops. Each laptop now started its own server with its own stock file. A bale taken on the first shift never showed up on the second shift's laptop.

Supervisors argued over five different counts. One shift planned a full run on bales that had already gone.

![A stock server on stdio is copied to five laptops. That gives five local stock files and five different counts](../images/aad-mcp-transport-mechanisms/five-laptops.png)

*stdio gives each client its own copy of the server.*

### 2.3 Moving to a Service

Ramya changed only the transport and where the server ran.

> 💡 **Step by Step**
> 
> - The server moved to one machine in the mill office.
> - It ran over Streamable HTTP so every assistant reached the same process.
> - The tools did not change at all.
> - Each assistant now connected to one URL.
> - Access was limited to the mill network until a login was added.

Within a day every supervisor saw the same count. When the first shift drew forty bales the second shift saw the drop straight away. Nobody touched the tool code. The bug had never been in the tools. It was in the choice of transport.

---

## 3. How stdio Works

The host starts the server and owns its life.

- **Start:** The host runs a command and keeps the process open.
- **Messages:** One JSON message per line on standard input and output.
- **Logs:** Go to standard error as in **MCP Architecture**.
- **Good for:** Local files and tools that belong to one user on one machine.
- **Limits:** One client per process and no sharing between machines.

### 3.1 What a stdio Session Looks Like

The host reads a command from its config file and starts the server with it. A typical entry names the program and its arguments. The exact file differs between hosts but the shape is nearly always the same.

```json
{
  "mcpServers": {
    "jute-mill": {
      "command": "python",
      "args": ["jute_server.py"],
      "env": {"STOCK_FILE": "/home/ramya/stock.csv"}
    }
  }
}
```

- **Writing:** The host writes each request as one line to the server's standard input.
- **Reading:** The server writes each reply as one line to its standard output. A stray `print()` on standard output mixes plain text into this stream and the host fails to parse it.
- **Environment:** Hosts usually pass only a few safe variables plus the ones listed under `env`. The Python SDK does the same. A key your server needs must be listed there.
- **Ending:** When the host closes the input stream the server should exit. If the server crashes the host sees the stream end and can start it again.

> **Golden Rule**
> 
> Install only stdio servers you trust. A stdio server runs with the same rights as the user who started the host and can read any file that user can read.

---

## 4. How Streamable HTTP Works

The server is a web service with one MCP endpoint.

- **One endpoint:** Every message is an HTTP POST to a path such as /mcp.
- **Replies:** The server answers with plain JSON or streams several messages.
- **Many clients:** All of them share one running server.
- **Older design:** An early HTTP with SSE transport was replaced by this one. Keep it only for old clients.
- **Stateless option:** The newest revision carries what is needed in each request so servers scale more easily.
- **Protect it:** Network access needs login and origin checks. **Remote MCP Servers** covers both.

### 4.1 One Request Over HTTP

The client sends a POST to the endpoint with the JSON-RPC message as the body. Its Accept header lists both `application/json` and `text/event-stream`. A quick tool can reply with one JSON body. A slow tool can open a stream and send progress notifications before the final result.

- **Protocol version:** After the first exchange the client sends the agreed version in an `MCP-Protocol-Version` header.
- **Sessions:** Older revisions tie requests together with an `Mcp-Session-Id` header that the server hands out. A server that keeps no state between requests can skip this so a load balancer may send each request to any copy.
- **Local safety:** A server meant only for your own machine should listen on 127.0.0.1 and check the Origin header. Without that a web page you visit could reach it through a trick called DNS rebinding.

> **Golden Rule**
> 
> Use stdio for tools that belong on one machine. Use Streamable HTTP for anything shared.

---

## 5. Choosing a Transport

One question settles most cases.

![For a new MCP server ask whether one person on one machine uses it. If yes choose stdio. If not choose Streamable HTTP](../images/aad-mcp-transport-mechanisms/choose.png)

*Shared state needs a shared server.*

| Need | Choose |
|---|---|
| Read files on the user's own computer | stdio |
| A single developer's helper tool | stdio |
| A coding assistant reading a project folder in the editor | stdio |
| Stock or orders shared by a team | Streamable HTTP |
| Many agents running in the cloud calling one tool | Streamable HTTP |
| A service offered to other companies | Streamable HTTP |

Ask where the data lives and who needs to see it. If the answer is one person on one machine pick stdio. If two people must see the same numbers pick Streamable HTTP. Many published servers support both and choose with a flag at start up. That is the pattern the code below follows.

### 5.1 What Changes When You Switch

Moving a server from stdio to Streamable HTTP keeps the tools but changes everything around them. Plan for these before the move.

- **Where it runs:** From the user's laptop to a machine or container that stays up all day.
- **How clients connect:** From a command in a config file to a URL.
- **Who may call:** From only the local user to anyone on the network. You now need a login.
- **Calls at the same time:** Two clients can call a tool together. Writes to shared data must be safe under that.
- **Logs:** From the host's log window to your own log files or a log service.
- **State:** A local file works for one copy. Once you run several copies the data must move to a database they all share.

---

## 6. Run Both Transports in Python

This example runs the same server over stdio and over Streamable HTTP on a local port. Two clients call it each way. The tool reports its process ID so you can see who shares a server.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`. Port 8765 must be free.

```python
import asyncio
import os
import socket
import subprocess
import sys
import time

from mcp import Client, StdioServerParameters
from mcp.server.mcpserver import MCPServer

PORT = 8765
server = MCPServer("jute-mill", version="1.0")


@server.tool()
def bale_stock() -> str:
    """Raw jute bales in the godown and which process serves them."""
    return f"1,240 bales. Served by process {os.getpid()}"


def wait_for_port(port):
    for _ in range(100):
        with socket.socket() as s:
            if s.connect_ex(("127.0.0.1", port)) == 0:
                return
        time.sleep(0.1)
    raise RuntimeError("server did not start")


async def call(target):
    async with Client(target) as client:
        result = await client.call_tool("bale_stock", {})
        return result.content[0].text


async def main():
    print("stdio: each client starts its own server process")
    params = StdioServerParameters(command=sys.executable, args=[__file__, "stdio"])
    first = await call(params)
    second = await call(params)
    print(f"  answer {first.split('.')[0]}")
    print(f"  two clients used {'the same process' if first == second else 'two different processes'}")
    print()
    print("Streamable HTTP: many clients share one running server")
    proc = subprocess.Popen([sys.executable, __file__, "http"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        wait_for_port(PORT)
        url = f"http://127.0.0.1:{PORT}/mcp"
        first = await call(url)
        second = await call(url)
        print(f"  answer {first.split('.')[0]}")
        print(f"  two clients used {'the same process' if first == second else 'two different processes'}")
    finally:
        proc.terminate()
        proc.wait(timeout=5)


if len(sys.argv) > 1 and sys.argv[1] == "stdio":
    server.run("stdio")
elif len(sys.argv) > 1 and sys.argv[1] == "http":
    server.run("streamable-http", host="127.0.0.1", port=PORT)
else:
    asyncio.run(main())
```

### 6.2 What You Will See

Save the file as jute_transports.py and run `python jute_transports.py`. Standard output shows the lines below. You may also see INFO lines about HTTP requests on standard error. Those come from the HTTP client library and are not part of the result.

```text
stdio: each client starts its own server process
  answer 1,240 bales
  two clients used two different processes

Streamable HTTP: many clients share one running server
  answer 1,240 bales
  two clients used the same process
```

### 6.3 How the Code Works

1. **StdioServerParameters.** Tells the client which command to start.
2. **Client with a URL.** Connects over Streamable HTTP.
3. **server.run.** The same server starts on either transport.
4. **os.getpid.** Shows which process answered.

Look at the two blocks. On stdio each client started its own process. Over HTTP both clients reached the same process. That is why the stock counts differed in the story. The tool code was the same in both.

### 6.4 Try These Changes Yourself

1. Add a counter in the tool and see it grow only over HTTP.
2. Change the path to /stock and connect to the new URL.
3. Stop the HTTP server and see the error the client gets.

---

## 7. Common Mistakes

Transport mistakes appear when a demo becomes a real system. Each one below has a clear cause.

### 7.1 Mistakes Teams Make

- **Copying a stdio server to many machines for shared data.** Each copy keeps its own data as the story showed.
- **Exposing an HTTP server on the open network with no login.** Anyone who finds the URL can call every tool.
- **Using HTTP for tools that only touch local files.** It adds a port and a login problem for no gain.
- **Writing logs to standard output on stdio.** The host reads that stream as messages and breaks.
- **Building new servers on the old HTTP with SSE design.** New clients expect Streamable HTTP.
- **Mixing tool logic with transport code.** Then a transport change means rewriting tools.

> **Golden Rule**
> 
> Keep tools free of transport code. The same server should run on either transport with one changed line.

---

## 8. Interview Questions

These questions check whether you can choose a transport.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a transport do? | Carries MCP messages between client and server. |
| How does stdio work? | The server runs as a child process and they use its input and output. |
| How does Streamable HTTP work? | Clients POST messages to one endpoint and may get streamed replies. |
| When should you use stdio? | For one user on one machine. |
| When should you use HTTP? | For anything shared or remote. |
| What replaced HTTP with SSE? | Streamable HTTP. |
| Why must a stdio server never print to standard output? | That stream carries the protocol messages so extra text breaks parsing. |
| What does a stateless HTTP server gain? | Any copy can answer any request so it scales behind a load balancer. |
| How do you protect a local HTTP server? | Listen on 127.0.0.1 and validate the Origin header. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Messages are the same JSON-RPC objects on every transport.
- stdio runs a child process for one client.
- A stdio server must keep standard output for messages only.
- Streamable HTTP is a shared service on one endpoint.
- Shared data needs a shared server.
- Network servers need login and origin checks.

### 9.2 What Comes Next

You now know how messages travel. The next lesson **Building an MCP Server** puts tools and resources and prompts together in one working server.

