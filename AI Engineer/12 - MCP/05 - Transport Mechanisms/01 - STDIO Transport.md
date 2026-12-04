# stdio Transport

*AI Engineer › MCP › Transport Mechanisms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/stdio-transport

Module 4 covered the JSON-RPC messages that an MCP client and server exchange. Module 5 now looks at the transports that carry those messages from one side to the other. It starts with stdio. This is the simplest transport and the usual choice for tools that run on your own machine.

![A host spawning a server as a subprocess using stdin and stdout](../images/stdio-transport/1785824660831-875155072.png)

*This diagram shows the stdio transport running a server as a local subprocess.*

---

## 1. Introduction

### 1.1 What is it?

stdio transport runs an MCP server as a child process of the host application. The client writes JSON-RPC messages into the server process's standard input (stdin) and reads the replies from its standard output (stdout). Each message is one line of JSON followed by a newline character. A message must never contain a newline inside it because the newline is what marks where one message ends and the next begins.

### 1.2 Why does it exist?

stdio exists because many tools only need to run on the same laptop as the AI app that uses them. A file system server or a Git helper does not need ports or TLS certificates or login tokens. Every operating system already gives each process stdin and stdout so the host can start the server and talk to it at once with zero network setup.

### 1.3 Why should you learn it?

Most MCP servers you install on your own machine run over stdio. Claude Desktop and VS Code and Cursor and Gemini CLI all launch local servers this way. When a local server fails to connect the cause is almost always something stdio specific such as a wrong command path or a stray print statement. Knowing how the transport works lets you fix these problems in minutes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Two people sitting at the same desk can simply talk to each other directly without needing a phone line or the internet. stdio transport works the same way letting a host and a locally running server communicate directly without any network setup.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer building a personal coding assistant wants the simplest possible way to connect it to a local file system server without configuring ports addresses or authentication. stdio solves exactly this need.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Many real MCP use cases genuinely are local single-machine tools and stdio avoids all the unnecessary complexity a network-based transport would add for these cases.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| stdin | Standard input. The client writes request and notification lines here for the server to read |
| stdout | Standard output. The server writes its responses and notifications here for the client to read |
| stderr | Standard error. The server may write logs here. It never carries protocol messages |
| Subprocess | A child process that the host starts and owns. It ends when the host stops it |
| Newline delimited JSON | The framing rule for stdio. One complete JSON-RPC message per line with no newline inside it |
| Server parameters | The command and arguments and environment variables and working folder the host uses to start the server |

### 3.2 Fundamental principles

The host starts the server as a subprocess. It writes requests to the server's stdin and reads responses from its stdout. Both sides must write only valid MCP messages on these two streams. Anything else on stdout breaks the conversation.

![A host spawning a server as a subprocess writing requests to stdin and the server writing responses to stdout](../images/stdio-transport/1785823200281-986072475.png)

*The host owns the server process and talks to it through its stdin and stdout.*

### 3.3 Important components

- stdin carries every message from the client to the server: the initialize request and tool calls and notifications.
- stdout carries every message from the server to the client: responses and its own notifications and requests such as sampling.
- stderr is a side channel for logs. The client may show these logs or save them or ignore them. The MCP specification says the client should not treat stderr output as a sign of an error.
- The process itself is the connection. When the process exits the connection is gone.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host starts the server program as a child process using the command and arguments from its configuration.
> - The client writes an initialize request as one line on the server's stdin and waits for the reply on stdout.
> - After the handshake the client sends requests such as tools/list and tools/call. The server answers each one on stdout and writes any logs to stderr.
> - To shut down the client closes the server's stdin and waits for the process to exit.
> - If the server does not exit in time the client sends SIGTERM and then SIGKILL if it is still running. The Python SDK waits about two seconds at each stage.

### 4.2 Internal processing

The MCP specification is strict here. The server must not write anything to stdout that is not a valid MCP message. The client must not write anything to stdin that is not a valid MCP message. stderr has no such rule so it is the right place for logs and debug output.

![stdout reserved for protocol messages and stderr free for logs and debug output](../images/stdio-transport/1785823201866-186163996.png)

*stdout carries only protocol messages so debug output must go to stderr.*

### 4.3 Data flow

The connection lives exactly as long as the subprocess. The host starts the process and the connection opens. The host closes stdin and the process exits and the connection ends. If the server crashes the client sees its stdout close and every request still waiting fails.

![A host spawning a process the connection staying open and the host terminating the process](../images/stdio-transport/1785823203485-477237542.png)

*The connection opens when the process starts and ends when it exits.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

stdio fits a tool that runs on the same machine as the host. It does not work when the server lives on a different machine because there is no process for the host to start and no pipe to share.

![A local tool on the same machine as ideal for stdio and a remote server on a different machine as not suited for stdio](../images/stdio-transport/1785823205015-991721828.png)

*stdio fits a tool on the same machine. A server on another machine needs a network transport.*

### 5.2 Component interaction

- The next lesson covers HTTP transport which lets a client reach a server running somewhere else on the network.
- The local MCP servers lesson later in this module looks at how local servers are installed and configured in real hosts.
- The connection management lesson later in this module covers how hosts start and track and clean up connections like this one.

### 5.3 Scalability considerations

One stdio subprocess serves exactly one client because it has only one stdin and one stdout. If three apps on your laptop use the same server each one starts its own copy. That is fine for a small tool. It wastes memory for a heavy server that loads a large model or index at startup. Such a server is a good candidate for HTTP so many clients can share one running copy.

### 5.4 Where it fits in production

stdio is common for developer tools and desktop AI apps and CLI agents where the host and server run on the same machine. It is also used inside CI jobs and containers where an agent starts a helper server next to itself.

---

## 6. Examples

### 6.1 Beginner example

A small server with one tool and a client that starts it over stdio. The examples use version 2 of the official Python SDK (pip install mcp). Save the server as notes_server.py.

```python
import logging
import sys

from mcp.server.mcpserver import MCPServer

logging.basicConfig(stream=sys.stderr, level=logging.INFO)
log = logging.getLogger("notes")

mcp = MCPServer("notes")

NOTES = {"standup": "Demo the billing fix at 10 AM", "groceries": "Atta, dal, curd"}


@mcp.tool()
def read_note(name: str) -> str:
    """Return the text of a saved note."""
    log.info("read_note called with %s", name)
    return NOTES.get(name, f"No note called {name}")


if __name__ == "__main__":
    mcp.run()
```

Save the client as client.py in the same folder and run python client.py. You never start the server yourself. The client starts it.

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters

params = StdioServerParameters(command=sys.executable, args=["notes_server.py"])


async def main():
    async with Client(params) as client:
        tools = await client.list_tools()
        print("tools:", [t.name for t in tools.tools])
        result = await client.call_tool("read_note", {"name": "standup"})
        print("result:", result.content[0].text)


asyncio.run(main())
```

```text
INFO:notes:read_note called with standup
tools: ['read_note']
result: Demo the billing fix at 10 AM
```

The first line came from the server's logger on stderr. The client passes the server's stderr through to your terminal which is why you see it. The other two lines are the client's own prints. You can also talk to the server by hand to see the framing. Pipe one initialize line into it and it prints one reply line:

```bash
printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"shell","version":"1"}}}' | python notes_server.py 2>/dev/null
```

```json
{"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-06-18","serverInfo":{"name":"notes","version":""}}}
```

### 6.2 Intermediate example

Now break the server on purpose. Replace the log.info line in read_note with a plain print:

```python
print("debug: read_note called")
```

Run the client again. The print goes to stdout which is the protocol channel. The client tries to read the line as JSON-RPC and fails. The output trimmed to the important lines looks like this:

```text
Failed to parse JSONRPC message from server
pydantic_core._pydantic_core.ValidationError: 1 validation error for union[JSONRPCRequest,JSONRPCNotification,JSONRPCResponse,JSONRPCError]
  Invalid JSON: expected value at line 1 column 1 [type=json_invalid, input_value='debug: read_note called', input_type=str]
tools: ['read_note']
result: Demo the billing fix at 10 AM
```

The Python client logs the bad line and carries on so the call still works here. Other clients are less forgiving and drop the connection. A print that writes a partial line or a large block of text can also corrupt the next real message. The fix is always the same: send logs to stderr with logging or print(..., file=sys.stderr).

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A developer adds a server to Claude Desktop by putting its command and arguments in claude_desktop_config.json. For example the command uvx with the argument mcp-server-git. When the app starts it launches that command as a subprocess and talks to it over stdio. The developer never opens a port or manages a token.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete client built from the lower level pieces: stdio_client opens the pipes and ClientSession speaks MCP over them. The server reads one setting from an environment variable and logs to stderr. Save it as env_server.py.

```python
import os
import sys

from mcp.server.mcpserver import MCPServer

mcp = MCPServer("workspace")


@mcp.tool()
def workspace_info() -> str:
    """Report which settings this server process received from the host."""
    print("workspace_info called", file=sys.stderr)
    region = os.environ.get("NOTES_REGION", "not set")
    leaked = "DB_PASSWORD" in os.environ
    return f"region={region} db_password_inherited={leaked}"


if __name__ == "__main__":
    mcp.run()
```

```python
import asyncio
import os
import sys

from mcp import ClientSession, StdioServerParameters, stdio_client

os.environ["DB_PASSWORD"] = "host-only-secret"

params = StdioServerParameters(
    command=sys.executable,
    args=["env_server.py"],
    env={"NOTES_REGION": "ap-south-1"},
)


async def main():
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            init = await session.initialize()
            print("connected to:", init.server_info.name)
            tools = await session.list_tools()
            print("tools:", [t.name for t in tools.tools])
            result = await session.call_tool("workspace_info", {})
            print("result:", result.content[0].text)
    print("server process stopped")


asyncio.run(main())
```

```text
workspace_info called
connected to: workspace
tools: ['workspace_info']
result: region=ap-south-1 db_password_inherited=False
server process stopped
```

The first line is the server's stderr. Notice that DB_PASSWORD was set in the client's own environment yet the server did not receive it. The SDK passes only a short safe list (HOME, LOGNAME, PATH, SHELL, TERM and USER on macOS and Linux) plus whatever you put in env.

### 7.2 Code explanation

- StdioServerParameters describes how to start the server: command and args and optionally env and cwd.
- stdio_client starts the subprocess and yields a read stream and a write stream tied to its stdout and stdin. When the async with block ends it closes stdin and stops the process.
- ClientSession runs the MCP protocol on top of those streams. initialize() performs the handshake and returns the server's name and capabilities.
- Client from the previous example wraps both steps. Passing it a StdioServerParameters makes it use stdio_client for you.
- Using sys.executable as the command makes sure the server runs with the same Python and installed packages as the client.

### 7.3 Best coding practices

- Never write logs or debug output to stdout in a stdio server. Use the logging module pointed at stderr.
- Pass secrets and settings through env explicitly. Do not rely on the server inheriting your whole shell environment.
- Use absolute paths or a known interpreter for the command. A host started from a desktop launcher often has a shorter PATH than your terminal.
- Always use async with so the server process is stopped even when your code raises an error.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. In Python stdio_client and StdioServerParameters on the client side and MCPServer.run() on the server side. The TypeScript SDK has StdioClientTransport and StdioServerTransport.
- Launchers such as uvx and npx which download and run a published server package in one command. Most server install guides use one of them as the command.

### 8.2 Frameworks

In SDK 2 MCPServer.run() uses stdio unless you pass another transport. SDK 1.x called the same class FastMCP (from mcp.server.fastmcp). The standalone FastMCP project also defaults to stdio.

### 8.3 Tools

MCP Inspector can start a stdio server for you. Run npx @modelcontextprotocol/inspector python notes_server.py and it opens a browser page where you can list and call the server's tools and see its stderr logs.

### 8.4 When to use each

Use stdio for local development and personal tools and any case where one host on one machine needs the server. Use HTTP when the server must be shared by many clients or must run on another machine.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No network setup: no ports or certificates or tokens.
- Very low latency because messages never leave the machine.
- Simple security model. Only the process that started the server can talk to it.

### 9.2 Drawbacks

- The server must run on the same machine as the host.
- One subprocess serves one client so heavy servers get started many times.
- Any stray output on stdout breaks the protocol.

### 9.3 Trade-offs

stdio gives up remote reach and sharing in return for the simplest possible setup and the lowest latency. That is the right trade for a local single user tool and the wrong one for a shared service.

### 9.4 Common mistakes

- Writing debug output to stdout with print and corrupting the protocol channel.
- Using a relative path or a bare command that the host cannot find on its PATH.
- Expecting an environment variable from your shell to reach the server without passing it in env.
- Trying to use stdio for a server that must be reachable from another machine.

---

## 10. Best Practices

### 10.1 Industry standards

Local servers are distributed as packages that hosts start with a command such as uvx or npx or docker run. stdout carries only MCP messages and logs go to stderr.

### 10.2 Optimization techniques

Keep server startup fast because the host starts the server before the first tool call. Load heavy resources lazily on the first call that needs them instead of at import time.

### 10.3 Performance recommendations

The transport itself adds almost no delay. If a stdio server feels slow measure its startup time and the time each tool takes. Those are nearly always the real cost.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI starts local MCP servers listed under mcpServers in its settings.json. A server entry with a command and args runs over stdio.

### 11.2 OpenAI

The OpenAI Agents SDK has an MCPServerStdio class that starts a local server as a subprocess. OpenAI's Codex CLI also starts servers configured with a command in its config file.

### 11.3 Anthropic

Claude Desktop starts every server listed in claude_desktop_config.json as a stdio subprocess. Claude Code adds local stdio servers with the claude mcp add command.

### 11.4 GitHub

GitHub publishes its MCP server as a Docker image that can run locally over stdio as well as offering a hosted remote version.

### 11.5 Amazon

AWS Labs publishes many open source MCP servers such as one for AWS documentation. Their install guides run them locally with uvx over stdio.

### 11.6 Microsoft

VS Code reads MCP servers from an mcp.json file. A server with type stdio and a command is started as a subprocess for Copilot agent mode.

### 11.7 Production architecture

A common setup uses stdio for tools tied to one developer's machine such as the local file system and Git. Shared company services such as a ticket system or a database server run remotely over HTTP.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the notes server from section 6 and connect to it over stdio. Confirm that logs go to stderr and that stdout carries only protocol messages.

### 12.2 Step-by-step implementation

1. Build a simple MCP server with one tool.
2. Add logging that writes to stderr.
3. Connect a client over stdio and confirm the tool call works.
4. Pass one setting through env and read it inside the tool.
5. Add a stray print to stdout and read the parse error the client reports. Then remove it.
6. Open the same server in MCP Inspector and compare what you see.

### 12.3 Production-ready approach

A production ready stdio server sends every log line to stderr. It reads its settings from environment variables. It starts quickly and exits cleanly when its stdin closes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common stdio bug is a library printing to stdout without you noticing. Examples are a progress bar or a banner from a dependency or a print left in while debugging. The second most common is a command that works in your terminal but not inside the host because the host has a different PATH or working folder.

### 13.2 Debugging techniques

First run the server command by hand in a terminal. If it exits at once the error is in the server itself. Then pipe an initialize line into it as shown in section 6.1 and check that stdout shows exactly one JSON line. Finally read the host's MCP log file. Claude Desktop and VS Code both keep one and it holds the server's stderr.

### 13.3 Monitoring

Watch the subprocess itself. A crashed or hung server process is the main way a stdio connection fails. Hosts usually show the server as disconnected and record its exit code.

### 13.4 Logging

Send all server logs to stderr. The MCP logging feature (notifications/message) is another option that sends log messages to the client as proper protocol messages.

### 13.5 Security

The host runs the server with your user account and full access to your files. Only install servers from sources you trust and pin their versions. Pass each server only the secrets it needs through env.

### 13.6 Cost optimization

stdio has no network or hosting cost. The only cost is local CPU and memory so avoid running many copies of a heavy server when one shared HTTP server would do.

---

## 14. Summary

### 14.1 Key takeaways

- stdio transport runs a server as a local subprocess and exchanges newline delimited JSON-RPC over stdin and stdout.
- stdout carries only protocol messages. Logs go to stderr.
- stdio suits local single user tools but cannot reach a server on another machine.

### 14.2 Important points to remember

- The connection lives exactly as long as the subprocess.
- Shutdown closes stdin first and then escalates to SIGTERM and SIGKILL.
- The SDK passes only a small safe set of environment variables unless you add more with env.
- The next lesson covers HTTP transport for connecting to a remote server.

### 14.3 Quick revision

stdio transport starts the server as a subprocess and sends one JSON-RPC message per line over stdin and stdout. stderr is kept for logs. It is the simplest and fastest option for local tools. The next lesson covers HTTP transport for servers that run elsewhere on the network.

