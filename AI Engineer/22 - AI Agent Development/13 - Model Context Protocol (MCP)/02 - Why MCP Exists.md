# Why MCP Exists

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-why-mcp-exists

A standard usually exists because many people kept solving the same problem in slightly different ways. **Why MCP exists** comes down to simple multiplication. If 3 AI applications need 4 systems and each pair needs its own connector you must build and maintain 12 connectors. Each one has its own format and its own bugs. When a system changes every connector to it breaks. Adding a new application means writing connectors all over again. MCP turns that multiplication into addition. Each application adds one client side and each system adds one server.

![Three assistants connect to MCP as one standard in the middle. MCP connects to four servers for the dairy's systems](../images/aad-why-mcp-exists/overview.png)

*Each app and each system connects once to the standard.*

This lesson looks at the integration problem and how a shared protocol solves it. It also covers where the idea came from and what it does not fix. A Python example then shows one tool working for two different hosts and counts the connectors saved.

---

## 1. Understanding the Problem

These words describe the problem MCP addresses.

- **Integration:** The code that connects an application to a system.
- **M by N problem:** M applications and N systems needing M times N connectors.
- **Connector:** One piece of code joining one application to one system.
- **Vendor format:** The way one model provider expects tools to be described.
- **Open standard:** A published specification anyone can implement.
- **Ecosystem:** The many servers and clients that work together because they share a standard.

> 💡 **Think of It Like This**
> 
> Think of India before one railway gauge. Goods from a metre gauge line had to be unloaded and reloaded onto a broad gauge wagon at the junction. Every change of line cost time and labour.
> 
> When lines moved to one gauge a wagon could run from any station to any other. New lines could be added without new transfer yards.
> 
> **Each gauge change is a custom connector. The single gauge is MCP. A new line joining the network is a new server that every train can already reach.**

---

## 2. A Real Story: Twelve Connectors for One Dairy

The Guntur region around Tenali has a strong dairy cooperative tradition. Village societies collect milk twice a day and pay farmers every fortnight.

### 2.1 The Setup

A milk union near Tenali built three assistants. A farmer bot answered on WhatsApp and a field officer app helped staff in villages. An office assistant served the head office. General manager Koteswara Rao wanted all three to reach milk collection and payments and vet visits and feed stock. Developer Bhavana Chowdary wrote a connector for each pair. That made twelve.

### 2.2 What Went Wrong

The payment system vendor renamed one field in a new release. All three payment connectors broke on the same morning. Bhavana fixed them one at a time over two days. Until then the farmer bot gave wrong payment replies.

When Koteswara asked for a fourth assistant for vets the estimate was four more connectors and a month of work.

![The payment system changes one field. Three connectors break together and it takes two days to fix all three. Farmers get wrong payment replies](../images/aad-why-mcp-exists/api-change.png)

*One small change upstream cost two days because it had three copies.*

![Three apps each connect to all four systems which makes twelve lines](../images/aad-why-mcp-exists/crossed.png)

*Every line is code someone must write and keep working.*

### 2.3 Moving to a Standard

Bhavana rebuilt the connections around MCP.

> 💡 **Step by Step**
> 
> - She built one MCP server for each of the four systems.
> - Each assistant got an MCP client so it could reach any server.
> - The next field rename needed a change in one server.
> - The vet assistant connected to the four servers with no new connector code.
> - Twelve connectors became seven pieces in total. With the vet assistant it was eight pieces where custom code would have needed sixteen connectors.

---

## 3. Multiplication Becomes Addition

The saving grows quickly as a system grows.

| Apps | Systems | Custom Connectors | MCP Pieces |
|---|---|---|---|
| 3 | 4 | 12 | 7 |
| 5 | 10 | 50 | 15 |
| 10 | 20 | 200 | 30 |

- **For server builders:** One server works with every MCP host.
- **For application builders:** One client reaches every MCP server.
- **For model choice:** Tools stay the same when you change model provider.
- **For users:** New capabilities can be added by connecting a server.

> **Golden Rule**
> 
> Count connectors before you build them. If the number grows by multiplication a standard will pay for itself.

---

## 4. Where the Idea Came From

MCP was introduced by Anthropic in November 2024 as an open standard. OpenAI and Google and Microsoft added support during 2025 and so did most AI coding tools. In December 2025 Anthropic handed MCP to the Agentic AI Foundation under the Linux Foundation so the standard is now run in the open and not by one company.

- **Earlier model:** The Language Server Protocol solved the same problem for code editors and programming languages.
- **Before MCP:** Each provider had its own way to describe tools and each app wrote its own plugins.
- **Open specification:** The rules are public and SDKs exist for several languages.
- **Moving target:** The specification has dated revisions so check which one your SDK supports.

---

## 5. What MCP Does Not Fix

A standard solves the connection problem and leaves others in place.

- **Bad tools:** A vague tool is still vague over MCP.
- **Security:** Connecting a server gives it a place in your system. You must decide whom to trust.
- **Model mistakes:** A model can still pick the wrong tool.
- **Small systems:** One app with two private tools may not need a server at all.

---

## 6. See the Saving in Python

This example builds one payment server with the official SDK. It shows one tool converted into the formats two different hosts expect. It then counts custom connectors against MCP pieces.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

server = MCPServer("milk-payments", version="1.0")


@server.tool()
def milk_payment(farmer_id: str) -> str:
    """Latest milk payment for a society farmer."""
    return f"Farmer {farmer_id} was paid Rs 8,420 for the fortnight."


def for_host_a(tool):
    return {"type": "function", "function": {"name": tool.name, "description": tool.description,
                                             "parameters": tool.input_schema}}


def for_host_b(tool):
    return {"name": tool.name, "description": tool.description, "input_schema": tool.input_schema}


async def main():
    async with Client(server) as client:
        tool = (await client.list_tools()).tools[0]
        print("one server tool shown in the format of two different hosts")
        print(f"  host A keys: {list(for_host_a(tool)['function'])}")
        print(f"  host B keys: {list(for_host_b(tool))}")
        schema = json.dumps(tool.input_schema["properties"])
        print(f"  shared input schema: {schema}")
        result = await client.call_tool(tool.name, {"farmer_id": "F-219"})
        print(f"  either host calls it the same way -> {result.content[0].text}")
    print()
    print(f"{'apps':<6} {'systems':<9} {'custom connectors':<19} MCP pieces")
    for apps, systems in [(3, 4), (5, 10), (10, 20)]:
        print(f"{apps:<6} {systems:<9} {apps * systems:<19} {apps + systems}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as milk_mcp.py and run `python milk_mcp.py`.

```text
one server tool shown in the format of two different hosts
  host A keys: ['name', 'description', 'parameters']
  host B keys: ['name', 'description', 'input_schema']
  shared input schema: {"farmer_id": {"title": "Farmer Id", "type": "string"}}
  either host calls it the same way -> Farmer F-219 was paid Rs 8,420 for the fortnight.

apps   systems   custom connectors   MCP pieces
3      4         12                  7
5      10        50                  15
10     20        200                 30
```

### 6.3 How the Code Works

1. **milk_payment.** One tool on the server.
2. **for_host_a and for_host_b.** Convert the tool into the shapes two hosts expect. The name and description and schema all come from the server.
3. **call_tool.** Works the same way whichever host is calling.
4. **The table.** Multiplies apps by systems for connectors and adds them for MCP pieces.

Look at the host keys. The two hosts want slightly different wrapping but the tool was written once. The table shows the gap growing from 12 against 7 to 200 against 30.

### 6.4 Try These Changes Yourself

1. Add a second tool and print both in each host's format.
2. Add a third host format of your own.
3. Change the input name on the server and see both hosts pick it up with no change.

---

## 7. Common Mistakes

Teams sometimes adopt or skip MCP for the wrong reasons.

### 7.1 Mistakes Teams Make

- Building a server for one private tool in one app.
- Keeping custom connectors for many apps out of habit.
- Assuming every MCP server is safe because it follows the standard.
- Expecting the protocol to improve poor tool design.
- Ignoring which specification revision a server and client support.
- Duplicating business rules in clients after adding a server.

> **Golden Rule**
> 
> Use MCP when several applications share several systems. For one app with one private tool a plain function is enough.

---

## 8. Interview Questions

These questions check whether you understand why MCP matters.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What problem does MCP solve? | The M by N integration problem. |
| How does it change the count? | From M times N connectors to M plus N pieces. |
| What inspired it? | The protocol editors use to talk to language servers. |
| What does a server builder gain? | One server works with every MCP host. |
| When is MCP not needed? | For one app with a few private tools. |
| What does it not fix? | Poor tools and security and model mistakes. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Custom connectors grow by multiplication.
- A shared standard makes them grow by addition.
- Servers and clients are each written once.
- MCP borrowed its idea from how code editors reach language tools.
- A standard does not fix poor tools or weak security.

### 9.2 What Comes Next

Next we open up the protocol. The lesson **MCP Architecture** shows how its layers and messages fit together.

