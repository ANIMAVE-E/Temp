# Build Your Own MCP Server

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-mcp-server

Every AI assistant eventually needs to do something outside the conversation. Look up a support ticket read a file query a database or call an internal API.

Without a standard every one of those connections is a one-off integration. A team wiring an assistant to Slack a database and a ticket system ends up writing three different incompatible pieces of glue code then repeats that work for every new assistant they build.

The Model Context Protocol MCP fixes this. It is one standard way for an AI application to talk to a tool or data source. Write a server once and any MCP-compatible client can use it.

This project builds a real MCP server from scratch using the official SDK and connects a real client to it. Every example on this page actually runs sending genuine JSON-RPC messages over the same protocol Claude Desktop and other MCP clients use.

![An AI app talks to an MCP client that connects to an MCP server that reaches into a database a file system and an external API on the app's behalf](images/build-your-own-mcp-server/1786004334432-177019779.png)

*What this project builds: one server reusable by any MCP client.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A platform team builds an internal AI assistant. Someone asks it to check a customer's ticket status and the team writes a custom integration to their support system. It works.
> 
> Two months later a different team wants the same ticket lookup inside their own AI coding assistant. There is no way to reuse the first integration. Different app different plugin format different authentication approach. They rebuild the same lookup from scratch.
> 
> Multiply this by every tool every team and every AI application in the company and integration work grows far faster than the number of actual tools being connected.

MCP breaks that pattern. The ticket lookup becomes one MCP server. The first team's assistant the second team's coding tool and any future AI application all connect to the exact same server with no rewritten glue code.

This is the same problem the USB standard solved for hardware. Before USB every peripheral needed its own custom port and driver. MCP is that same idea applied to connecting AI models to tools and data.

---

## 2. Core Concepts

An MCP server exposes exactly three kinds of things to a client.

- Tools: functions the model can call to take an action like looking up a ticket or sending a message. The model decides when to call one and with what arguments.
- Resources: pieces of data the model can read like a file or a database record addressed by a URI. These are for reading not for taking action.
- Prompts: reusable prompt templates the server provides so a client can offer a ready-made well-tested prompt instead of every user writing their own from scratch.

![An MCP server exposes three kinds of things to a client: tools for taking actions resources for reading data and prompts as reusable templates](images/build-your-own-mcp-server/1786004336440-385033881.png)

*Three primitives cover almost everything a server needs to offer.*

Underneath all three every message between a client and a server is JSON-RPC a simple well-established format for remote procedure calls. MCP does not invent a new wire format it standardizes how JSON-RPC gets used for this specific purpose.

![A JSON-RPC request with a method name parameters and an ID is sent over a transport like stdio or HTTP and a matching JSON-RPC response comes back with the same ID](images/build-your-own-mcp-server/1786004338156-702551959.png)

*Every MCP exchange underneath the SDK is just JSON-RPC messages.*

---

## 3. How It Works

### 3.1 The connection handshake step by step

> 💡 **Step-by-step workflow**
> 
> - The client starts the server process or connects to it over the network.
> - The client sends an initialize request describing what it supports.
> - The server responds with its own capabilities: which tools resources and prompts it offers.
> - The client sends an initialized notification confirming the handshake is complete.
> - The connection is now ready for real requests like listing or calling tools.

![A client sends an initialize request the server responds with its capabilities the client sends an initialized notification and the connection is ready](images/build-your-own-mcp-server/1786004339904-570015341.png)

*This handshake happens once right when the connection opens.*

### 3.2 Calling a tool step by step

> 💡 **Step-by-step workflow**
> 
> - The client asks the server to list its available tools.
> - The language model given the user's request and the list of tools decides whether to call one.
> - The client sends a call tool request with the tool's name and arguments.
> - The server runs the matching Python function and returns its result.
> - The result is sent back to the client that passes it to the model to continue the conversation.

![A client lists available tools the model picks one to call the client sends a call tool request the server runs the matching function and the result is sent back](images/build-your-own-mcp-server/1786004341801-847122548.png)

*This happens every time the model decides to use a tool.*

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

A host application like an AI assistant or an IDE embeds an MCP client. That client connects to one or more MCP servers each one wrapping a real backend system.

![A user talks to a host application that uses an MCP client to connect to an MCP server. The server exposes tool resource and prompt functions and the tool functions reach into a real backend like a database API or file system](images/build-your-own-mcp-server/1786004343778-867623876.png)

*The host and the backend never talk directly. The MCP server is the only thing that touches both.*

This separation is the whole point. The host application does not need to know anything about your database schema and your server does not need to know anything about which AI model is asking.

### 4.2 Picking a transport

MCP defines how messages are structured not how they physically travel. That choice is called the transport and it depends on where your server runs.

| Transport | Best for | Tradeoff |
|---|---|---|
| stdio | A server running locally launched directly by the client as a subprocess | Only works when client and server are on the same machine |
| HTTP and SSE (Streamable HTTP) | A server running remotely reachable over the network shared by multiple clients | Needs authentication and a real deployment not just a local script |

![A decision point asks where the server runs: on the same machine as the client points to stdio transport on a different machine or in the cloud points to HTTP and SSE transport](images/build-your-own-mcp-server/1786004345740-410834484.png)

*Local development almost always starts with stdio. Production servers usually end up on HTTP.*

---

## 5. Examples

Take a small support tools server with one piece of data: ticket T-101 "Password reset not working" currently open.

A client calls the get_ticket_status tool with ticket_id set to "T-101". The server looks it up and returns: "Ticket T-101 (Password reset not working) is currently open."

Ask about a ticket ID that does not exist like "T-999" and the server raises a clear error instead of returning something vague. The model sees exactly what went wrong and can tell the user instead of making up an answer.

> 💡 **Real-world production example**
> 
> IDE assistants use this exact pattern to read a codebase. A file system MCP server exposes tools like read_file and list_directory. The assistant calls them to see real current file contents before suggesting a change instead of guessing at code it has never actually read.

---

## 6. Code Implementation

Every example below uses the official mcp Python package and is shown exactly as tested: a real server process and a real client connecting to it over stdio and calling its tools.

Install it with pip install mcp. The server and the client both come from the same package.

```python
from mcp.server.fastmcp import FastMCP

mcp = FastMCP("support-tools")  # the name a client sees when it connects

TICKETS = {
    "T-101": {"status": "open", "subject": "Password reset not working"},
    "T-102": {"status": "closed", "subject": "Refund processed"},
}


@mcp.tool()
def get_ticket_status(ticket_id: str) -> str:
    """Look up the status of a support ticket by its ID."""
    # This docstring is not just documentation. The client reads it and
    # shows it to the model, so the model knows what this tool does.
    ticket = TICKETS.get(ticket_id)
    if not ticket:
        return f"No ticket found with ID {ticket_id}"
    return f"Ticket {ticket_id} ({ticket['subject']}) is currently {ticket['status']}"


@mcp.tool()
def add_two_numbers(a: int, b: int) -> int:
    """Add two numbers together and return the result."""
    return a + b


if __name__ == "__main__":
    mcp.run()  # starts the server, listening for a client over stdio

# This file has no output of its own. A server just waits for a client to
# connect over stdio, it never prints anything by itself. The real output
# shows up on the client side, in the next code block below.

```

This file alone is a complete working MCP server. Save it as server.py and it is ready for any MCP client to connect to. The client code below connects to it directly launching it as a subprocess exactly the way a real host application would.

```python
import asyncio
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

# This tells the client how to start the server: run "python server.py".
server_params = StdioServerParameters(command="python", args=["server.py"])


async def main():
    async with stdio_client(server_params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()  # the handshake from section 3.1

            tools = await session.list_tools()
            print("Tools the server exposes:")
            for t in tools.tools:
                print(f"  - {t.name}: {t.description}")

            result = await session.call_tool("get_ticket_status", {"ticket_id": "T-101"})
            print("\nCalling get_ticket_status(T-101):")
            print(" ", result.content[0].text)

            result2 = await session.call_tool("add_two_numbers", {"a": 5, "b": 7})
            print("\nCalling add_two_numbers(5, 7):")
            print(" ", result2.content[0].text)


asyncio.run(main())

# Output:
# Tools the server exposes:
#   - get_ticket_status: Look up the status of a support ticket by its ID.
#   - add_two_numbers: Add two numbers together and return the result.
#
# Calling get_ticket_status(T-101):
#   Ticket T-101 (Password reset not working) is currently open
#
# Calling add_two_numbers(5, 7):
#   12

```

### 6.2 Exposing data with resources

A tool is for taking an action. A resource is for reading data addressed by a URI the same way a URL addresses a web page.

![A client lists resources the server returns a list of URIs the client reads a specific resource by URI and the server returns that resource's content](images/build-your-own-mcp-server/1786004347375-10878648.png)

*Resources are the read-only counterpart to tools.*

```python
from mcp.server.fastmcp import FastMCP

mcp = FastMCP("support-tools")

TICKETS = {
    "T-101": {"status": "open", "subject": "Password reset not working"},
    "T-102": {"status": "closed", "subject": "Refund processed"},
}


@mcp.resource("tickets://all")
def list_all_tickets() -> str:
    """Expose every ticket as a readable resource, not just a callable tool."""
    lines = [f"{tid}: {t['subject']} ({t['status']})" for tid, t in TICKETS.items()]
    return "\n".join(lines)


if __name__ == "__main__":
    mcp.run()

# A client connecting to this server and reading "tickets://all" gets back:
# T-101: Password reset not working (open)
# T-102: Refund processed (closed)

```

### 6.3 Reusable prompt templates

A prompt in MCP is a named parameterized template the server provides. A client can offer it directly to a user like a slash command instead of everyone writing the same prompt from scratch.

![A client lists available prompts gets a specific prompt by name and arguments the server fills in the template and returns a ready-to-use prompt message](images/build-your-own-mcp-server/1786004348976-639832828.png)

*Prompts turn a well-tested wording into something every client can reuse.*

```python
from mcp.server.fastmcp import FastMCP

mcp = FastMCP("support-tools")

TICKETS = {
    "T-101": {"status": "open", "subject": "Password reset not working"},
}


@mcp.prompt()
def draft_reply(ticket_id: str) -> str:
    """A reusable prompt template for drafting a reply to a ticket."""
    ticket = TICKETS.get(ticket_id, {})
    return f"Write a polite support reply for ticket {ticket_id}, subject: {ticket.get('subject', 'unknown')}."


if __name__ == "__main__":
    mcp.run()

# Calling get_prompt("draft_reply", {"ticket_id": "T-101"}) returns:
# Write a polite support reply for ticket T-101, subject: Password reset not working.

```

### 6.4 Raising errors the client can actually use

A tool that fails silently or returns a vague string like "error" leaves the model guessing. Raising a real exception with a specific message gives the model and the person reading its response something useful to act on.

```python
from mcp.server.fastmcp import FastMCP

mcp = FastMCP("support-tools")

TICKETS = {
    "T-101": {"status": "open", "subject": "Password reset not working"},
}


@mcp.tool()
def get_ticket_status(ticket_id: str) -> str:
    """Look up the status of a support ticket. Raises a clear error for an
    unknown ID instead of returning a vague string, so the calling model
    can react correctly instead of guessing what went wrong."""
    ticket = TICKETS.get(ticket_id)
    if not ticket:
        raise ValueError(f"No ticket found with ID '{ticket_id}'. Valid IDs: {list(TICKETS.keys())}")
    return f"Ticket {ticket_id} ({ticket['subject']}) is currently {ticket['status']}"


if __name__ == "__main__":
    mcp.run()

# Calling get_ticket_status("T-999") on a real client returns:
# isError: True
# message: Error executing tool get_ticket_status: No ticket found with ID 'T-999'. Valid IDs: ['T-101']

```

---

## 7. Libraries and Ecosystem

| Tool | What it gives you | When to reach for it |
|---|---|---|
| mcp (Python SDK) | FastMCP for building servers fast plus the low-level client and server classes | Building any MCP server or client in Python |
| @modelcontextprotocol/sdk (TypeScript SDK) | The same protocol for Node and browser-based clients and servers | Building MCP servers or clients in a JavaScript or TypeScript codebase |
| Claude Desktop | A ready-made MCP host application configured with a JSON file | Trying a server you built against a real AI assistant with no extra client code |
| MCP Inspector | A browser-based tool for manually calling your server's tools and resources | Debugging a server without writing a full client |

---

## 8. Advantages and Limitations

| Aspect | Strength | Limitation |
|---|---|---|
| Reuse | Write a server once any MCP client can use it | Only helps if the client you care about actually speaks MCP |
| Separation of concerns | The AI app never touches your backend directly | Adds a process and a protocol hop compared to calling a function directly |
| Discoverability | Clients can list tools resources and prompts without hardcoding them | The model still has to be given a reason to actually use the right tool |
| Standardization | One protocol instead of a custom integration per AI application | Still a young fast-moving standard so some patterns are still settling |

---

## 9. Best Practices

- Write a real specific docstring on every tool. The model reads it to decide when to call the tool so a vague description leads to it being ignored or misused.
- Raise real exceptions with specific messages for failure cases instead of returning a string like "error" that the model has to interpret.
- Keep each tool doing one thing. A tool that does five unrelated things is harder for a model to use correctly than five small clearly named tools.
- Validate arguments before touching a real backend. A malformed ticket ID should fail with a clear message not crash the whole server.
- Use resources for read-only data and tools for anything that changes state. Mixing the two confuses both the client and the model.
- Version your server the same way you version any API. A tool's name and arguments are a contract other people's code depends on.

---

## 10. Common Mistakes and How to Avoid Them

| Mistake | Why it hurts | Fix |
|---|---|---|
| A tool with no docstring or a one-word description | The model has almost nothing to decide whether this tool fits the user's request | Write a docstring that says exactly what the tool does and when to use it |
| Returning error text as a normal successful result | The model and any code checking isError cannot tell success from failure | Raise a real exception so the failure is marked clearly as shown in section 6.4 |
| One giant tool that takes ten optional arguments | The model has to guess which combination of arguments is valid | Split it into a few smaller clearly scoped tools instead |
| Hardcoding secrets or credentials directly in the server file | Anyone who reads the server code or a client debugging it can see them | Read credentials from environment variables never from a literal string in the code |
| Assuming a tool call is safe to run blindly | A tool that deletes data or sends a real message can cause real damage if the model calls it by mistake | Add confirmation steps or read-only defaults for anything destructive |

---

## 11. Real Company Usage

![An AI assistant or IDE connects to several MCP servers at once: one for a database one for the file system one for Slack and one for Git](images/build-your-own-mcp-server/1786004350574-589359309.png)

*One assistant many servers each one focused on a single system.*

AI-powered IDEs use MCP servers to read a real codebase and run real tests before suggesting a change. Internal AI assistants use them to check a real database or ticket system instead of guessing.

The same server written for one assistant works unchanged for the next one since the protocol not the specific AI application defines how tools get called.

---

## 12. Hands-on Project: Build and Extend It

Build the minimal server from section 6.1 first. Confirm the client output matches what is shown on this page. Then extend it in whichever direction is most useful to you.

- Add a second related tool like create_ticket that adds a new entry to the TICKETS dictionary and returns its ID.
- Add the resources example from section 6.2 and read tickets://all from your test client.
- Add the prompt template from section 6.3 and try get_prompt with a ticket ID that does not exist to see how it behaves.
- Replace the in-memory TICKETS dictionary with a real SQLite database so the server keeps its data between runs.
- Add the error handling from section 6.4 to every tool and write a client call that deliberately triggers each error.
- Point Claude Desktop or another MCP host at your server using its configuration file and call your tools from a real conversation instead of a test script.

---

## 13. Production Tips and Debugging

A server that logs nothing is nearly impossible to debug once it is running inside someone else's AI application instead of your own test script.

```python
import logging
from mcp.server.fastmcp import FastMCP

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger("support-tools")

mcp = FastMCP("support-tools")

TICKETS = {
    "T-101": {"status": "open", "subject": "Password reset not working"},
}


@mcp.tool()
def get_ticket_status(ticket_id: str) -> str:
    """Look up the status of a support ticket by its ID."""
    logger.info("get_ticket_status called with ticket_id=%s", ticket_id)  # log every call
    ticket = TICKETS.get(ticket_id)
    if not ticket:
        logger.warning("Unknown ticket_id requested: %s", ticket_id)
        raise ValueError(f"No ticket found with ID '{ticket_id}'")
    return f"Ticket {ticket_id} ({ticket['subject']}) is currently {ticket['status']}"


if __name__ == "__main__":
    mcp.run()

# When a client calls get_ticket_status("T-101"), this server prints a
# real timestamped log line to its own console, something like:
# 2026-08-06 13:48:13,330 INFO get_ticket_status called with ticket_id=T-101

```

For a server reachable over HTTP instead of stdio add real authentication before deploying it anywhere shared. An MCP server with no auth is an open door into whatever backend it wraps.

Keep tool functions fast. A host application is usually waiting on the result before it can continue the conversation so a slow tool call stalls the whole interaction not just your server.

---

## 14. Frequently Asked Questions

Q: Is MCP specific to Claude or does it work with other AI models?

A: MCP is an open protocol. Any client that implements it can talk to any server that implements it regardless of which model is behind the client.

Q: Do I need to use FastMCP or can I build a server a different way?

A: FastMCP is the fast decorator-based way to build a server and what this page uses throughout. The same SDK also has a lower-level Server class for cases needing more manual control.

Q: What is the difference between a tool and a resource in one sentence?

A: A tool takes an action and can have side effects. A resource just returns data and should be safe to read as often as needed.

Q: Can one server expose tools resources and prompts at the same time?

A: Yes. Sections 6.1 through 6.3 each show one primitive alone for clarity but a real server almost always combines all three.

Q: How does a client know which tool to call?

A: It does not decide on its own. The language model reads the list of available tools along with their descriptions and picks one based on what the user asked for.

Q: Is stdio transport insecure since it runs a local process?

A: stdio itself is not exposed over the network so it inherits whatever trust already exists between the client and the machine it runs on. Real network exposure only starts once you move to HTTP transport that is where authentication becomes essential.

---

## 15. Summary

MCP replaces one-off integrations between AI applications and tools with a single reusable protocol. Three primitives cover almost everything a server needs to offer: tools for actions resources for data and prompts for reusable templates.

This project built a real server with the official SDK and connected a real client to it over the same protocol production MCP hosts use. Every tool call resource read and prompt fetch in this page ran for real with real JSON-RPC messages underneath.

The pattern scales directly to production. Add real backends behind the tool functions move from stdio to HTTP when the server needs to run remotely and the shape of the server barely changes.

