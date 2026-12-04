# Introduction to MCP

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-mcp

Until now each agent in this course has had its own tools written into its own code. That works for one agent. It breaks down when several applications need the same stock system or the same files. Every app then needs its own connector and every rule change must be made in each copy. The **Model Context Protocol** or MCP is an open standard for connecting AI applications to tools and data. A system is wrapped once as an MCP server. Any application with an MCP client can then find out what the server offers and use it.

![A staff assistant and a WhatsApp agent each have an MCP client and connect to one seed MCP server. The server offers tools such as check stock and resources such as the price list and prompts such as the order note](../images/aad-introduction-to-mcp/overview.png)

*One server and many applications. Each app connects the same way.*

This lesson introduces the parts of MCP and how a request flows through them. It also clears up what MCP is not. A Python example then builds a small server with the official SDK and connects a client to it.

---

## 1. Understanding MCP

These words appear in every lesson of this module.

- **MCP:** An open protocol that standardises how AI applications reach tools and data.
- **Host:** The application the user works with such as a chat app or an agent.
- **Client:** The part of the host that keeps a connection to one server.
- **Server:** A program that offers tools and data over MCP.
- **Tool:** A function the model can ask to run.
- **Resource:** Data the application can read such as a file or a price list.
- **Prompt:** A ready made message template a user can choose.

Anthropic released MCP as an open standard in November 2024. In December 2025 it was handed to the Agentic AI Foundation under the Linux Foundation so that no single company controls it. Many AI products such as Claude and ChatGPT and VS Code and Cursor can act as MCP hosts. That wide support is why a server written once is worth so much.

> 💡 **Think of It Like This**
> 
> Think of a mobile repair shop in Nandyal ten years ago. Every phone had its own charger so the shop kept a drawer full of them. Now one USB-C cable charges a phone and earbuds and a laptop.
> 
> Makers build one port and users buy one cable. Neither side needs to know the other in advance.
> 
> **MCP is the common port. Each server is a device with that port. Each host is a charger that fits any of them.**

---

## 2. A Real Story: The Same Connector Written Twice

Nandyal in Andhra Pradesh is a rice growing area and a local rice research station has bred well known varieties. Seed dealers there sell to farmers across the Kurnool belt.

### 2.1 The Setup

A seed dealer in Nandyal used two assistants. A WhatsApp agent answered farmers and a staff assistant helped the counter team. Owner Venkata Subbaiah wanted both to check live stock. Developer Sirisha Reddy wrote a stock connector for each because they were built on different products.

### 2.2 What Went Wrong

Before the kharif season the dealer began holding bags for cooperative members. Sirisha changed the WhatsApp connector to subtract held bags. The staff assistant's connector was forgotten.

Counter staff sold bags that had been held for members. About 60 members had to wait a week for fresh stock and some bought elsewhere.

![A new rule to hold bags for members is applied to the WhatsApp bot connector. The staff assistant connector is forgotten and reserved bags are sold twice](../images/aad-introduction-to-mcp/two-copies.png)

*Two copies of one rule. Only one was changed.*

### 2.3 Wrapping the System Once

Sirisha moved the stock logic into one MCP server.

> 💡 **Step by Step**
> 
> - She wrapped the stock system as an MCP server with a check stock tool.
> - The price list became a resource and the order note became a prompt.
> - Both assistants connected to the same server through their MCP clients.
> - A rule change now went into one place.
> - New assistants could connect without any new connector code.

---

## 3. The Three Offerings

Servers offer three kinds of things. The difference is who decides to use each one.

| Offering | What It Is | Who Controls It | Seed Example |
|---|---|---|---|
| Tool | A function that can act or look up | The model | Check stock of a variety |
| Resource | Data to read | The application | Today's price list |
| Prompt | A message template | The user | A note confirming an order |

Later lessons in this module cover each of these in depth in **MCP Tools** and **MCP Resources** and **MCP Prompts**.

---

## 4. How a Request Flows

The flow is the same whatever the server does.

![First the client asks what the server offers. Next the model picks a tool and the client calls it. Then the server replies and the model uses the result](../images/aad-introduction-to-mcp/flow.png)

*Only the client talks to the server. The model never does.*

- **Connect:** The client opens the connection and both sides agree on a protocol version and on which features each supports.
- **Discover:** The client asks the server for its tools and resources and prompts.
- **Choose:** The host shows the tool descriptions to the model and it picks one.
- **Call:** The client sends the call to the server with the arguments.
- **Return:** The server replies and the host adds the result to the conversation.

> **Golden Rule**
> 
> Wrap a system once as an MCP server. Rules kept in one server cannot drift apart across applications.

---

## 5. What MCP Is Not

New learners often expect more or less from MCP than it gives.

- **Not a model:** It carries requests. The thinking still happens in the model.
- **Not an agent framework:** Frameworks from **Agent Frameworks** can use MCP servers as a source of tools.
- **Not a replacement for your APIs:** A server usually wraps an API or a database.
- **Not safe by itself:** Permissions and trust still need care and later lessons cover both.

---

## 6. Build a Small Server in Python

This example uses the official MCP Python SDK. It builds a server with one tool and one resource and one prompt. A client then connects in the same process and uses all three. No model is involved so the run needs no API key.

### 6.1 The Full Code

The code needs Python 3.10 or newer and the SDK from `pip install "mcp==2.3.0"`. Version 2 names the server class MCPServer. Older tutorials written for version 1 call the same class FastMCP.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

STOCK = {"BPT 5204": 340, "NDLR 7": 120}

server = MCPServer("nandyal-seeds", version="1.0")


@server.tool()
def check_stock(variety: str) -> int:
    """Bags of a rice seed variety in the godown."""
    return STOCK[variety]


@server.resource("seeds://price-list")
def price_list() -> str:
    """Today's seed prices per bag."""
    return "BPT 5204 is Rs 1,450 a bag. NDLR 7 is Rs 1,380 a bag."


@server.prompt()
def order_note(farmer: str, variety: str) -> str:
    """A note confirming a seed order."""
    return f"Write a short note confirming the order of {variety} seed for {farmer}."


async def main():
    async with Client(server) as client:
        tools = (await client.list_tools()).tools
        resources = (await client.list_resources()).resources
        prompts = (await client.list_prompts()).prompts
        print("what the server offers")
        for t in tools:
            print(f"  tool      {t.name}({', '.join(t.input_schema['properties'])})  {t.description}")
        for r in resources:
            print(f"  resource  {r.uri}  {r.description}")
        for p in prompts:
            print(f"  prompt    {p.name}({', '.join(a.name for a in p.arguments)})  {p.description}")
        print()
        result = await client.call_tool("check_stock", {"variety": "BPT 5204"})
        print(f"call check_stock   -> {result.content[0].text} bags")
        read = await client.read_resource("seeds://price-list")
        print(f"read price list    -> {read.contents[0].text}")
        got = await client.get_prompt("order_note", {"farmer": "Subba Reddy", "variety": "BPT 5204"})
        print(f"get order_note     -> {got.messages[0].content.text}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as seed_server.py and run `python seed_server.py`.

```text
what the server offers
  tool      check_stock(variety)  Bags of a rice seed variety in the godown.
  resource  seeds://price-list  Today's seed prices per bag.
  prompt    order_note(farmer, variety)  A note confirming a seed order.

call check_stock   -> 340 bags
read price list    -> BPT 5204 is Rs 1,450 a bag. NDLR 7 is Rs 1,380 a bag.
get order_note     -> Write a short note confirming the order of BPT 5204 seed for Subba Reddy.
```

### 6.3 How the Code Works

1. **MCPServer.** Creates the server with a name and a version.
2. **@server.tool.** Turns a Python function into a tool. The docstring becomes its description and the type hints become its input schema.
3. **@server.resource.** Offers data at a URI.
4. **@server.prompt.** Offers a message template.
5. **Client.** Connects to the server. Passing the server object runs it in process for testing.

Look at the first block of output. The client learned the names and descriptions and inputs by asking. Nothing about the server was written into the client.

### 6.4 Try These Changes Yourself

1. Add a tool that returns the sowing season for a variety and see it listed.
2. Change check_stock to subtract held bags and notice no client code changes.
3. Add a second resource for the list of dealers.

---

## 7. Common Mistakes

These mistakes come from treating MCP as more or less than it is.

### 7.1 Mistakes Teams Make

- Writing a new connector for every application.
- Expecting MCP to make a poor tool description good.
- Treating an MCP server as trusted just because it speaks MCP.
- Putting everything into tools when resources would fit better.
- Mixing business rules into each client instead of the server.
- Thinking MCP replaces the APIs behind the server.

> **Golden Rule**
> 
> Treat every MCP server as code you are choosing to trust. A standard protocol does not make a server safe.

---

## 8. Interview Questions

These questions check whether you understand the basics.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is MCP? | An open protocol connecting AI applications to tools and data. |
| What does a server offer? | Tools and resources and prompts. |
| Who controls a tool? | The model chooses it. |
| Who controls a prompt? | The user chooses it. |
| Does MCP replace APIs? | No. Servers usually wrap them. |
| How does a client learn a server's tools? | It asks the server at run time. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- MCP is an open standard for reaching tools and data.
- A host holds a client for each server.
- Servers offer tools and resources and prompts.
- Clients discover what a server offers at run time.
- MCP carries requests and does not make them safe.

### 9.2 What Comes Next

You have seen what MCP is. The next lesson **Why MCP Exists** looks at the problem it was created to solve.

