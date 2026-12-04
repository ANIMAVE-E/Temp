# What Are Resources?

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/what-are-resources

Module 5 covered every transport MCP can run over. Module 6 now returns to resources. You first met this primitive in the resources lesson of Module 2 and this module covers it in full technical depth: URIs then static and dynamic resources then templates discovery reading pagination versioning and security.

![A resource made up of a URI a name a MIME type and content](../images/what-are-resources/1785824790745-238887957.png)

*The parts of a resource: a URI a name a MIME type and the content itself.*

---

## 1. Introduction

### 1.1 What is it?

A resource is a piece of data that an MCP server exposes under a unique URI. The host application can read it and decide whether to give it to the AI model as context. Every resource has a URI and a name. It can also carry a title a description a MIME type that says what format the content is in and an optional size in bytes.

Think of files source code database schemas configuration logs or product documents. If an AI model would benefit from seeing the data before it answers then it is a good candidate for a resource.

### 1.2 Why does it exist?

Resources exist so a server can share background data without forcing the AI model to request it through a tool call every time. The MCP specification calls resources application controlled. The host or the user decides which resources go into the context. Tools on the other hand are model controlled because the model itself decides when to call them.

### 1.3 Why should you learn it?

Almost every useful MCP server exposes some data. Knowing when to make that data a resource instead of a tool keeps your server simple and keeps the model's context focused. The rest of this module builds directly on the ideas in this lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A library catalog lets you look up any book by its unique catalog number without needing to physically search the shelves. A resource works the same way giving every piece of server data a unique lookupable URI.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI coding assistant benefits from having the current file automatically available as context without needing the AI model to explicitly decide to call a read_file tool for something the application already knows is relevant.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without resources every piece of background context would need to flow through an explicit tool call adding unnecessary friction for data the application already knows is useful.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Resource | A piece of data exposed by a server and identified by a URI |
| URI | The unique identifier used to reference one specific resource |
| MIME type | The format of the content such as text/plain or application/json or image/png |
| resources/list | The request a client sends to learn which resources a server has |
| resources/read | The request a client sends to fetch the content of one resource by its URI |
| Text and blob content | A read returns either a text field or a blob field that holds base64 encoded binary data |
| Application controlled | The host or user chooses which resources reach the model unlike tools that the model chooses to call |

### 3.2 Fundamental principles

A resource is meant to be read without side effects. The protocol has no method for writing to a resource and reading the same URI twice should never change anything on the server. This is a design rule that you as the server author must follow. Nothing in the protocol stops a badly written handler from changing data when it is read so keep every resource handler a pure read.

![A tool that can change something compared with a resource that is read only with no side effects](../images/what-are-resources/1785824794426-311945550.png)

*A tool may change something. A resource should only be read.*

### 3.3 Important components

- The no side effects rule covered in this lesson as the defining property of resources.
- The URI covered here as a resource's unique identifier with the next lesson covering it in much greater depth.
- The resource lifecycle covered here as how a resource moves from registration to being used as context.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A server registers a resource with a URI a name and a MIME type.
> - After the initialize handshake the client sends a resources/list request and gets back the list of resources.
> - The host or the user decides which resources are relevant to the current task.
> - The client sends a resources/read request with the chosen URI and receives the content.
> - The host adds that content to the context for the AI model's next turn.

### 4.2 Internal processing

Common resource examples include a file a database schema and a configuration setting each identified by its own distinct URI.

![file notes txt db schema and config settings as resource examples](../images/what-are-resources/1785824796077-736372880.png)

*Files schemas and settings are typical resources.*

### 4.3 Data flow

A resource moves through a simple lifecycle: registered by the server discovered by a client read on demand and finally attached as context for the AI model.

![A resource being registered discovered read and attached as context](../images/what-are-resources/1785824797611-902024637.png)

*The lifecycle of a resource from registration to context.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson reopens the resource primitive first introduced in Module 2 now as the focus of an entire dedicated module covering URIs templates discovery pagination versioning and security.

![Module 5 complete covering transport mechanisms stdio through keep-alive and Module 6 starting with mcp resources beginning with what are resources](../images/what-are-resources/1785824792758-616799174.png)

*Module 5 on transports ends here and Module 6 on resources begins.*

### 5.2 Component interaction

- The next lesson covers resource URIs the identifier scheme in full technical depth.
- This builds on the resources lesson in Module 2 which introduced resources alongside tools and prompts.
- Prompts in Module 8 can embed resource content inside prompt messages and Module 9 on context management covers how that context is carried through a session.

### 5.3 Scalability considerations

A server can expose many resources and pagination covered later in this module becomes important once that number grows large.

### 5.4 Where it fits in production

Production servers use resources for file contents database schemas configuration and reference documents. Tools handle anything that searches with model chosen arguments or changes data. Many servers expose both: a resource for the database schema and a tool that runs a query.

---

## 6. Examples

### 6.1 Beginner example

A minimal server with one resource and an in-process client that lists and reads it. The examples in this module use version 2 of the official Python SDK (pip install mcp). Passing the server object to Client connects to it inside the same Python process which is handy for learning and for tests.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("shop-info")


@mcp.resource("config://store", mime_type="text/plain")
def store_config() -> str:
    """Opening hours and delivery radius of the store"""
    return "Open 9 AM to 9 PM. Delivery within 5 km."


async def main():
    async with Client(mcp) as client:
        listing = await client.list_resources()
        for r in listing.resources:
            print(r.uri, "|", r.name, "|", r.mime_type, "|", r.description)
        result = await client.read_resource("config://store")
        print(result.contents[0].text)


asyncio.run(main())
```

```text
config://store | store_config | text/plain | Opening hours and delivery radius of the store
Open 9 AM to 9 PM. Delivery within 5 km.
```

The function name became the resource name and its docstring became the description. In SDK 1.x the server class was called FastMCP and lived in mcp.server.fastmcp.

### 6.2 Intermediate example

Under the SDK calls these are plain JSON-RPC messages. This is the read request the client sent above and the reply the server returned.

```json
{"jsonrpc": "2.0", "id": 2, "method": "resources/read",
 "params": {"uri": "config://store"}}

{"jsonrpc": "2.0", "id": 2, "result": {
  "contents": [
    {"uri": "config://store", "mimeType": "text/plain",
     "text": "Open 9 AM to 9 PM. Delivery within 5 km."}
  ]
}}
```

The result holds a contents array. Each item repeats the URI and carries either a text field for text or a blob field with base64 encoded bytes for binary data such as images or PDFs. The resources/list reply has the same idea: a resources array where each entry has uri name and the optional fields.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant automatically attaches the currently open file as a resource giving the AI model relevant context without requiring an explicit tool call to fetch it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete server for a small kirana store. It exposes a README a billing configuration and a live summary of today's orders as resources. Adding an order changes data so that part is a tool. The demo at the bottom lists both and shows that the summary resource reflects the new order.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("kirana-store")

README = """# Sharma Kirana Store
Billing assistant for a neighbourhood shop in Indore.
All prices are in INR and include GST."""

ORDERS = [
    {"id": 101, "item": "toor dal 1kg", "amount": 160},
    {"id": 102, "item": "basmati rice 5kg", "amount": 540},
]


@mcp.resource("docs://readme", mime_type="text/markdown")
def readme() -> str:
    """What this server is for"""
    return README


@mcp.resource("config://billing", mime_type="application/json")
def billing_config() -> str:
    """Currency and GST settings used for every bill"""
    return json.dumps({"currency": "INR", "gst_percent": 5})


@mcp.resource("orders://today/summary", mime_type="application/json")
def todays_orders() -> str:
    """Count and total value of orders placed today"""
    total = sum(o["amount"] for o in ORDERS)
    return json.dumps({"orders": len(ORDERS), "total_inr": total})


@mcp.tool()
def add_order(item: str, amount: int) -> str:
    """Record a new order. This changes data so it is a tool."""
    ORDERS.append({"id": 100 + len(ORDERS) + 1, "item": item, "amount": amount})
    return f"order saved for {item}"


async def main():
    async with Client(mcp) as client:
        resources = await client.list_resources()
        tools = await client.list_tools()
        print("resources:", [r.uri for r in resources.resources])
        print("tools:", [t.name for t in tools.tools])

        summary = await client.read_resource("orders://today/summary")
        print("before:", summary.contents[0].text)

        await client.call_tool("add_order", {"item": "mustard oil 1l", "amount": 185})

        summary = await client.read_resource("orders://today/summary")
        print("after:", summary.contents[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

```text
resources: ['docs://readme', 'config://billing', 'orders://today/summary']
tools: ['add_order']
before: {"orders": 2, "total_inr": 700}
after: {"orders": 3, "total_inr": 885}
```

To use it from a real host run the server with mcp.run() which uses the stdio transport by default and add it to the host's MCP configuration.

### 7.2 Code explanation

- @mcp.resource(uri) registers a function as a resource. The URI must be unique on this server.
- mime_type tells the client how to interpret the content. Without it the SDK reports text/plain.
- The function runs each time a client reads the resource so orders://today/summary always reflects the current ORDERS list.
- add_order is a tool because it changes data. A resource handler should never append or delete anything.
- Client(mcp) connects in-process. With a URL it would use Streamable HTTP and with StdioServerParameters it would start the server as a subprocess.

### 7.3 Best coding practices

- Keep resource handlers free of side effects and move every write into a tool.
- Set mime_type on every resource so clients do not have to guess the format.
- Write a one line docstring or description because hosts show it to users when they pick context.
- Use clear structured URIs that make it obvious what data a resource contains.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official Python SDK where MCPServer provides the @mcp.resource() decorator (the class was called FastMCP in SDK 1.x).
- The official TypeScript SDK where McpServer registers resources with registerResource().
- The standalone FastMCP project which offers a similar @mcp.resource() decorator with extra features.

### 8.2 Frameworks

Host applications decide how resources reach the model. Claude Desktop lets the user attach resources from connected servers to a chat. VS Code lets you add MCP resources as chat context and browse them with its MCP: Browse Resources command.

### 8.3 Tools

MCP Inspector lets you browse and read a server's resources directly during development.

### 8.4 When to use each

Use a resource when the AI model needs read-only data as context and a tool when it needs to trigger an action instead.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Resources let an application attach relevant context automatically without an explicit tool call.
- The strict read-only guarantee makes resources safe to read freely.

### 9.2 Drawbacks

- Too many attached resources can consume significant context space unnecessarily.
- A server with many resources needs pagination covered later in this module to stay efficient.

### 9.3 Trade-offs

Resources trade the AI model's explicit decision-making present in tools for the host application's more predictable application-driven context selection.

### 9.4 Common mistakes

- Using a resource for something that actually needs to trigger an action that fits a tool better.
- Attaching too many resources as context crowding out space needed for the actual conversation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses resources for read-only reference-style data and reserves tools for anything with a side effect.

### 10.2 Optimization techniques

Use resource templates covered later in this module for large structured sets of related data.

### 10.3 Performance recommendations

Keep resource content reasonably sized since very large resources can consume excessive context space when attached.

---

## 11. Real Company Usage

### 11.1 Claude Desktop

Anthropic's Claude Desktop app lists resources from connected MCP servers in its attachment menu. The user picks which ones to attach which is the application controlled model in action.

### 11.2 VS Code

VS Code with GitHub Copilot Chat supports MCP resources. You can add a resource as chat context and browse all resources from your configured servers.

### 11.3 GitHub MCP server

GitHub's official MCP server exposes repository file contents through resource templates so a host can attach a specific file at a specific branch or commit.

### 11.4 Reference servers

The modelcontextprotocol/servers repository has reference servers that show resources in practice. The Everything test server exposes many sample text and binary resources and the archived Postgres server exposed each table's schema as a resource.

### 11.5 MCP Inspector

The official MCP Inspector has a Resources tab that lists resources and templates and lets you read any of them. It is the standard way to test a server's resources during development.

### 11.6 Production architecture

A typical production server exposes a curated set of resources for the data an AI model most commonly needs as background context.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server exposing two resources and test reading each one through MCP Inspector.

### 12.2 Step-by-step implementation

1. Define a static resource exposing a fixed piece of configuration data.
2. Define a second resource exposing dynamic computed data.
3. List both resources through MCP Inspector.
4. Read each resource and confirm its content matches what the server provides.

### 12.3 Production-ready approach

A production-ready approach curates which resources exist carefully avoiding an overwhelming set that could crowd out useful context space.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a host that keeps showing an old copy of a resource. The server changed the underlying data but never sent a notifications/resources/updated message so subscribed clients did not know to read it again. Another is a resource handler that quietly writes data which breaks the rule that reads have no side effects.

### 13.2 Debugging techniques

Open the server in MCP Inspector and read the resource directly. If the Inspector shows fresh data but the host shows old data the problem is caching or a missing notification on the client side. If the Inspector also shows old data the bug is in the server handler.

### 13.3 Monitoring

Track how often each resource gets read useful for identifying which ones are genuinely valuable context versus rarely used.

### 13.4 Logging

Log every resource read request making it easier to trace exactly what context an AI model had access to during a given interaction.

### 13.5 Security

Apply the same access control rigor to resources as to tools since resources can expose sensitive data just as easily covered further in resource security later in this module.

### 13.6 Cost optimization

Keep resource content focused and reasonably sized since every attached resource adds to the context the AI model must process.

---

## 14. Summary

### 14.1 Key takeaways

- A resource is a read-only piece of data identified by a URI that a host can attach as context.
- Resources are strictly read-only unlike tools making them safe to read freely.
- A resource moves through registration discovery reading and finally being attached as context.

### 14.2 Important points to remember

- This module covers resources in much greater depth than the introductory pass in Module 2.
- Resources are distinct from tools that are model controlled and can have side effects.
- The next lesson covers resource URIs the identifier scheme in full technical depth.

### 14.3 Quick revision

A resource is a read-only piece of data identified by a URI that a host discovers reads and attaches as context for the AI model. The next lesson covers resource URIs the identifier scheme in full technical depth.

