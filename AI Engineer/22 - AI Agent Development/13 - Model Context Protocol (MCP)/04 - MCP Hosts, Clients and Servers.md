# MCP Hosts, Clients and Servers

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-hosts-clients-and-servers

MCP names three parts and each has a clear job. The **host** is the application the user works with. It holds the model and decides what is allowed. A **client** lives inside the host and keeps a connection to exactly one server. A **server** offers tools and data and knows nothing about other servers. This split keeps each server simple and keeps control with the host. It also means a host with several servers must merge their tools with care.

![A host application holds the model and the approvals. It has client 1 connected to the orders server and client 2 connected to the shipments server](../images/aad-mcp-hosts-clients-and-servers/overview.png)

*One host and one client for each server. Servers never see each other.*

This lesson covers what each part does and why there is one client per server. It also covers the requests a server can send back to the host. A Python example then connects one host to two servers that use the same tool name.

---

## 1. Understanding the Three Roles

These words describe who does what.

- **Host:** The application that runs the model and manages clients.
- **Client:** The connector inside the host for one server.
- **Server:** The program offering tools and resources and prompts.
- **Tool prefix:** A server name added to a tool name so names stay unique.
- **Sampling:** A server asking the host's model for a reply.
- **Elicitation:** A server asking the user for more information through the host.
- **Roots:** Folders or locations the host tells a server it may work in.

> 💡 **Think of It Like This**
> 
> Think of the manager of a car parts firm near Anantapur. She has one clerk for the customs office and one clerk for the transporter. Each clerk deals with one outside office only.
> 
> The two offices never talk to each other. Everything comes back to her and she decides what goes out in the firm's name.
> 
> **The manager is the host and each clerk is a client. The outside offices are servers. Nothing leaves without her approval.**

---

## 2. A Real Story: Two Tools With One Name

The Penukonda area near Anantapur grew quickly after a large car plant came up. Small suppliers there ship parts to the line every day.

### 2.1 The Setup

A parts supplier near Anantapur gave its planners an assistant. Owner Narayana Swamy wanted it to answer questions about both orders and shipments. Developer Tejaswini Rao connected the assistant to an orders server and a shipments server.

### 2.2 What Went Wrong

Both servers offered a tool called get_status. Tejaswini's host merged tools into one list by name so the second server's tool replaced the first. Planners asking about a purchase order got shipment details instead.

A planner told the plant that an order had shipped when it was still in production. The line nearly stopped that shift.

![Both the orders server and the shipments server offer get_status. Merging tools by name sends order questions to shipments](../images/aad-mcp-hosts-clients-and-servers/same-name.png)

*Each server was fine alone. The merge lost one of them.*

### 2.3 Keeping the Roles Clear

Tejaswini changed how the host handled its servers.

> 💡 **Step by Step**
> 
> - Each server kept its own client inside the host.
> - Tool names shown to the model got a server prefix such as orders__get_status.
> - The host kept a map from each prefixed name to the right client.
> - Tools that changed data needed a planner's approval in the host.
> - The host logged which server handled every call.

---

## 3. Who Does What

Most design questions are answered by asking which part owns the job.

| Part | Owns | Does Not Own |
|---|---|---|
| Host | The model and user interface and approvals and merging tools | The tool logic |
| Client | One connection and its messages | Decisions about what is allowed |
| Server | Its tools and data and their rules | Other servers or the model |

The model never connects to a server. It sees tool descriptions from the host and asks for a call. The host decides whether the call goes ahead.

You have already used hosts even if you did not call them that. Claude Desktop and Claude Code and VS Code with GitHub Copilot and Cursor are all MCP hosts. When you add a server in their settings the host starts a new client for it. The client runs the handshake where both sides declare their capabilities. The host then lists that server’s tools for the model.

---

## 4. One Client per Server

Each client talks to one server. That keeps servers isolated from each other.

- **Isolation:** A server cannot read another server's data or tools through the protocol.
- **Separate failure:** One server going down does not break the others.
- **Merging is the host's job:** The host combines tool lists for the model.
- **Prefix names:** Add the server name so two tools can never clash. Claude Code for example shows MCP tools to its model as mcp__ followed by the server name and the tool name.

> **Golden Rule**
> 
> Prefix tool names with the server name when you merge them. Sooner or later two servers will use the same name.

---

## 5. Requests From Server to Host

Most requests go from client to server. A server can also ask the host for help.

![A server can ask the host for sampling which is a model reply and elicitation which is input from the user and roots which are the allowed folders](../images/aad-mcp-hosts-clients-and-servers/server-asks.png)

*The host stays in control of each of these.*

- **Sampling:** A server can get a model reply without its own API key. The host may refuse or show it to the user.
- **Elicitation:** A server can put a question to the user through the host's screens.
- **Roots:** The host tells a server which folders it should work within. Roots are guidance for a well behaved server. The host and the operating system must still enforce real limits.
- **Declared first:** These work only if the client says it supports them.

---

## 6. Connect One Host to Two Servers in Python

This example builds two servers that both offer get_status. A small host first merges tools by name and shows the clash. It then uses prefixed names and calls both correctly.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

orders = MCPServer("orders", version="1.0")
shipments = MCPServer("shipments", version="1.0")


@orders.tool()
def get_status(ref: str) -> str:
    """Status of a purchase order."""
    return f"Order {ref} is approved and in production."


@shipments.tool()
def get_status(ref: str) -> str:
    """Status of a shipment."""
    return f"Shipment {ref} left Penukonda at 6 AM."


async def main():
    async with Client(orders) as order_client, Client(shipments) as ship_client:
        clients = {"orders": order_client, "shipments": ship_client}

        flat = {}
        for server_name, client in clients.items():
            for tool in (await client.list_tools()).tools:
                flat[tool.name] = server_name
        print(f"flat tool list      {flat}")
        print("  the orders tool was overwritten so order questions reach shipments")
        print()

        named = {}
        for server_name, client in clients.items():
            for tool in (await client.list_tools()).tools:
                named[f"{server_name}__{tool.name}"] = (client, tool.name)
        print(f"prefixed tool list  {list(named)}")
        for full_name, ref in [("orders__get_status", "PO-4471"), ("shipments__get_status", "SH-208")]:
            client, tool_name = named[full_name]
            result = await client.call_tool(tool_name, {"ref": ref})
            print(f"  {full_name:<23} {result.content[0].text}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as parts_host.py and run `python parts_host.py`.

```text
flat tool list      {'get_status': 'shipments'}
  the orders tool was overwritten so order questions reach shipments

prefixed tool list  ['orders__get_status', 'shipments__get_status']
  orders__get_status      Order PO-4471 is approved and in production.
  shipments__get_status   Shipment SH-208 left Penukonda at 6 AM.
```

### 6.3 How the Code Works

1. **orders and shipments.** Two servers with a tool of the same name.
2. **Two Client objects.** One client for each server inside the same host.
3. **flat.** A dictionary keyed by tool name. The second server overwrites the first.
4. **named.** Keys with a server prefix pointing to the right client and tool.

Look at the first line of output. The flat list has one entry and the orders tool is gone. With prefixes both tools exist and each call reaches the right server.

### 6.4 Try These Changes Yourself

1. Add a third server with a get_status tool and add its prefix.
2. Add a rule in the host that asks for approval before any tool that changes data.
3. Stop one client and see that the other server still answers.

---

## 7. Common Mistakes

These mistakes blur the roles.

### 7.1 Mistakes Teams Make

- Merging tools from several servers by name alone.
- Sharing one client between servers.
- Putting approval logic in each server instead of the host.
- Letting the model reach a server directly.
- Assuming servers can see each other.
- Letting one failed server break the whole host.

> **Golden Rule**
> 
> Keep approvals in the host. A server offers actions but the host decides whether they run.

---

## 8. Interview Questions

These questions check whether you know the three roles.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the host? | The application that runs the model and manages clients. |
| How many servers does a client talk to? | Exactly one. |
| Can a server see other servers? | No. The host keeps them apart. |
| Why prefix tool names? | So tools from two servers cannot clash. |
| What is sampling? | A server asking the host's model for a reply. |
| What is elicitation? | A server asking the user for input through the host. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The host runs the model and decides what is allowed.
- Each client connects to one server.
- Servers stay isolated from each other.
- Prefix tool names when merging.
- Servers can ask the host for sampling or elicitation or roots.

### 9.2 What Comes Next

Next we look at each offering in depth. The lesson **MCP Tools** starts with the one models use most.

