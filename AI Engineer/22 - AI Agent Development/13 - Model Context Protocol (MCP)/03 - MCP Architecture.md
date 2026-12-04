# MCP Architecture

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-architecture

MCP looks simple from the outside. Under the surface it has two layers. The **data layer** defines the messages such as listing tools and calling one. It uses JSON-RPC which is a small format for requests and replies. The **transport layer** moves those messages between client and server. A local server uses standard input and output and a remote one uses HTTP. The same messages work over either. Knowing this split tells you where to look when something fails. A wrong reply is a data layer problem while a stream the client cannot read is a transport problem.

![An MCP client sends JSON-RPC messages through a transport that is stdio or Streamable HTTP to an MCP server](../images/aad-mcp-architecture/overview.png)

*Messages are one layer. How they travel is another.*

This lesson covers the two layers and the kinds of message. It also covers how a connection starts. A Python example then starts a real server and talks to it in raw JSON so you can see every message.

---

## 1. Understanding the Layers

These words describe how MCP is built.

- **Data layer:** The messages and their meaning.
- **Transport layer:** The way messages move between client and server.
- **JSON-RPC:** A small standard for requests and replies written in JSON.
- **Request:** A message with an ID that expects a reply.
- **Response:** The reply carrying the same ID as its request.
- **Notification:** A one way message with no ID and no reply.
- **Capability:** A feature a side says it supports such as tools.

> 💡 **Think of It Like This**
> 
> Think of a registered letter from Kadapa to Hyderabad. The letter has a fixed form with a reference number and a subject. The reply quotes the same reference number.
> 
> Whether it goes by bus or by train changes nothing about what is written in it. A short printed notice that needs no reply can travel the same road.
> 
> **The letter's form is the data layer and the bus or train is the transport layer. The reference number is the request ID. The printed notice is a notification.**

---

## 2. A Real Story: The Print Statement That Broke the Server

Kadapa in Andhra Pradesh is known for its stone. Yards there cut slabs of black and blue stone for buildings across South India.

### 2.1 The Setup

A stone yard in Kadapa built a small MCP server so its sales assistant could check slab stock. Owner Ramesh Naidu wanted the assistant running on the office computer. Developer Keerthi Yadav used the stdio transport because the server and the assistant ran on the same machine.

### 2.2 What Went Wrong

Keerthi added a print statement inside a tool to see what it received. Tool calls began failing at random with confusing errors. Listing tools still worked. She spent two days blaming the model and the SDK.

On stdio the server's standard output is the message channel. Her print sent plain text into the same stream as the JSON messages and the client could not read the mixed stream.

![A print in a tool writes to stdout. The text mixes with JSON messages and the client cannot read the stream so tool calls fail at random](../images/aad-mcp-architecture/print-bug.png)

*On stdio the output stream belongs to the protocol.*

### 2.3 Learning the Layers

Once Keerthi understood the two layers the fix was simple.

> 💡 **Step by Step**
> 
> - She moved all logging to standard error.
> - She looked at the wire to see what each side really sent.
> - She learned that every request must get a response with the same ID. One unreadable line on the stream meant a reply never reached its request.
> - She kept tool logic apart from transport so either transport would work.
> - Tool calls became reliable the same day.

---

## 3. The Two Layers

Each layer has one job and can change without the other.

| Layer | Job | Examples |
|---|---|---|
| Data | Defines messages and what they mean | tools/list and tools/call and resources/read |
| Transport | Moves messages and handles connection details | stdio and Streamable HTTP |

Because the layers are separate a server can start on stdio and later move to HTTP with no change to its tools.

> **Golden Rule**
> 
> On the stdio transport write only protocol messages to standard output. Send every log line to standard error.

---

## 4. Messages on the Wire

Every MCP message is JSON-RPC 2.0. Three shapes cover everything.

| Shape | Has an ID | Expects a Reply | Example |
|---|---|---|---|
| Request | Yes | Yes | tools/call |
| Response | The request's ID | No | The tool's result |
| Notification | No | No | notifications/initialized |

| Method | What It Does |
|---|---|
| tools/list and tools/call | Find tools and run one |
| resources/list and resources/read | Find data and read it |
| prompts/list and prompts/get | Find templates and fetch one |
| sampling/createMessage and elicitation/create | Sent by the server to ask the client for a model reply or for input from the user |
| notifications/tools/list_changed | Tells the client the list of tools has changed so it can fetch it again |

Messages flow both ways. Most requests go from client to server but a server can also send requests back such as asking the client to run the model or to collect an answer from the user. Later lessons in this module use both directions.

---

## 5. Starting a Connection

Both sides must agree on a protocol revision and on features before real work starts.

![First the client sends initialize with a version and capabilities. Next the server replies with its own capabilities. After an initialized notification the real requests can follow](../images/aad-mcp-architecture/handshake.png)

*The handshake used by revisions up to 2025-11-25.*

- **Version:** Each revision is named by a date. The two sides settle on one they both support.
- **Capabilities:** Each side says what it can do so neither sends something the other cannot handle.
- **Handshake revisions:** Up to 2025-11-25 a connection opens with initialize.
- **Revision 2026-07-28:** The handshake is replaced by a server/discover request and each request carries its own version details. This makes requests stateless.
- **SDKs handle this:** The Client class picks a mode and you rarely write these messages by hand.

---

## 6. Read the Raw Messages in Python

This example builds a server with the official SDK and starts it as a separate process over stdio. It then sends raw JSON lines and prints what comes back. It uses the 2025-11-25 handshake because every message is easy to see.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`.

```python
import json
import subprocess
import sys

from mcp.server.mcpserver import MCPServer

server = MCPServer("granite-yard", version="1.0")


@server.tool()
def slab_stock(colour: str) -> int:
    """Slabs of a stone colour in the yard."""
    return {"Kadapa black": 212, "Kadapa blue": 75}[colour]


def send(proc, message):
    print(f"--> {json.dumps(message)}")
    proc.stdin.write(json.dumps(message) + "\n")
    proc.stdin.flush()


def receive(proc, keep):
    reply = json.loads(proc.stdout.readline())
    print(f"<-- {json.dumps(keep(reply))}")
    return reply


def main():
    proc = subprocess.Popen([sys.executable, __file__, "serve"], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.DEVNULL, text=True)
    send(proc, {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {
        "protocolVersion": "2025-11-25", "capabilities": {},
        "clientInfo": {"name": "yard-host", "version": "1.0"}}})
    receive(proc, lambda r: {"id": r["id"], "protocolVersion": r["result"]["protocolVersion"],
                             "serverInfo": r["result"]["serverInfo"]["name"],
                             "capabilities": sorted(r["result"]["capabilities"])})
    send(proc, {"jsonrpc": "2.0", "method": "notifications/initialized"})
    send(proc, {"jsonrpc": "2.0", "id": 2, "method": "tools/list"})
    receive(proc, lambda r: {"id": r["id"], "tools": [t["name"] for t in r["result"]["tools"]]})
    send(proc, {"jsonrpc": "2.0", "id": 3, "method": "tools/call",
                "params": {"name": "slab_stock", "arguments": {"colour": "Kadapa black"}}})
    receive(proc, lambda r: {"id": r["id"], "text": r["result"]["content"][0]["text"], "isError": r["result"]["isError"]})
    proc.stdin.close()
    proc.wait(timeout=5)


if len(sys.argv) > 1:
    server.run("stdio")
else:
    main()
```

### 6.2 What You Will See

Save the file as raw_mcp.py and run `python raw_mcp.py`. Lines with an arrow pointing right were sent and lines pointing left came back. Replies are trimmed to the key fields.

```text
--> {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "yard-host", "version": "1.0"}}}
<-- {"id": 1, "protocolVersion": "2025-11-25", "serverInfo": "granite-yard", "capabilities": ["prompts", "resources", "tools"]}
--> {"jsonrpc": "2.0", "method": "notifications/initialized"}
--> {"jsonrpc": "2.0", "id": 2, "method": "tools/list"}
<-- {"id": 2, "tools": ["slab_stock"]}
--> {"jsonrpc": "2.0", "id": 3, "method": "tools/call", "params": {"name": "slab_stock", "arguments": {"colour": "Kadapa black"}}}
<-- {"id": 3, "text": "212", "isError": false}
```

### 6.3 How the Code Works

1. **server.run with stdio.** Runs the server over standard input and output when the file is started with serve.
2. **subprocess.Popen.** Starts that server the way a host starts a local server.
3. **send and receive.** Write one JSON message per line and read one back.
4. **The message order.** The handshake comes first and then the two tool requests.

Look at the IDs. Each reply carries the ID of its request. The notification has no ID and gets no reply. The tool result comes back as text with an isError flag.

### 6.4 Try These Changes Yourself

1. Call tools/list before initialize and see what the server says.
2. Add a print inside slab_stock and watch the client read fail.
3. Replace it with a print to sys.stderr and see the problem go away.

---

## 7. Common Mistakes

These mistakes come from mixing up the layers.

### 7.1 Mistakes Teams Make

- Writing logs to standard output on the stdio transport.
- Mixing tool logic with transport code.
- Blaming the model for a transport problem.
- Ignoring which protocol revision each side supports.
- Sending a request before the connection is ready.
- Hand writing messages an SDK already handles.

> **Golden Rule**
> 
> Look at the wire when something fails. It shows exactly what each side sent.

---

## 8. Interview Questions

These questions check whether you understand the architecture.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the two layers of MCP? | The data layer and the transport layer. |
| What format do messages use? | JSON-RPC 2.0. |
| How does a response match a request? | It carries the same ID. |
| What is a notification? | A one way message with no ID and no reply. |
| What are capabilities for? | So each side knows which features the other supports. |
| Why must stdio servers avoid print? | Standard output carries the protocol messages. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The data layer defines messages and the transport moves them.
- Messages are JSON-RPC requests and responses and notifications.
- Older revisions open with an initialize handshake.
- The newest revision uses stateless requests and server/discover.
- Keep standard output clean on stdio.

### 9.2 What Comes Next

The next lesson **MCP Hosts, Clients and Servers** looks at who runs what and how the three parts relate.

