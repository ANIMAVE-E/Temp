# What Are Tools?

*AI Engineer › MCP › MCP Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/what-are-tools

Module 6 covered resources which are application controlled data. Module 7 now turns to tools. A tool is the model controlled action primitive first introduced in Module 2 and this module covers it in full depth.

![An AI model deciding to call a tool the tool executing and producing an action or result](../images/what-are-tools/1785826040454-71438426.png)

*The model decides to call a tool and the tool runs to produce an action or a result.*

---

## 1. Introduction

### 1.1 What is it?

A tool is a model controlled action. It is a function a server exposes that the AI model can decide to call with structured arguments to cause an effect or compute a result. Every tool is described by a definition with a name and a description and an inputSchema (a JSON Schema for its arguments). It can also carry a human friendly title and an outputSchema and annotations such as readOnlyHint or destructiveHint.

### 1.2 Why does it exist?

Tools exist to let an AI model do more than generate text giving it the ability to query data send messages run code or trigger real-world actions.

### 1.3 Why should you learn it?

Tools are the most commonly used MCP primitive in practice and this module goes far deeper than the introductory pass back in Module 2 covering schemas invocation error handling and more.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Giving someone a hammer lets them decide when and how to use it to accomplish a task. A tool works the same way for an AI model giving it a capability it can decide to use at the moment it judges appropriate.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support AI assistant needs to actually look up an order status not just describe how a human might do it. Exposing an order lookup as a tool lets the AI model retrieve the real current answer directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without tools an AI model is limited to reasoning over its training data and whatever text is already in the conversation unable to take any real action.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool | A model controlled action exposed by a server |
| Tool name | The identifier the model uses to call the tool. It must be unique within one server |
| Tool description | Text explaining what the tool does and when to use it. The model relies on it to decide whether to call the tool |
| inputSchema | A JSON Schema object describing the arguments the tool accepts |
| Annotations | Optional hints such as readOnlyHint and destructiveHint that tell the host how risky a tool is. They are hints from the server and not guarantees |
| Side effect | A real world change a tool can cause such as sending an email. Resources never cause one |

### 3.2 Fundamental principles

A tool is model controlled and can have side effects. A resource from Module 6 is application controlled and strictly read-only. Model controlled does not mean unsupervised. The MCP specification says there should always be a human able to deny a tool call so hosts show tool calls and ask for confirmation on risky ones.

![A tool as model controlled with possible side effects compared with a resource as application controlled and read only](../images/what-are-tools/1785826044185-180511000.png)

*Tools are model controlled and may change things. Resources are application controlled and read-only.*

### 3.3 Important components

- The tool name as the identifier the model uses to call it.
- The tool description as the guidance that shapes the model's decision.
- The inputSchema as the contract for the arguments.
- Side effects and annotations as what separates a risky tool from a harmless lookup.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A server registers a tool with a name a description and an input schema.
> - The client discovers it with a tools/list request and the host passes the definition to the AI model.
> - The model reads the description and decides whether and when to call it.
> - The model produces arguments and the host sends a tools/call request. The server runs the tool and the result goes back to the model.

### 4.2 Internal processing

Common tool examples include sending an email running a database query or creating a file each a distinct action a server can expose.

![send_email run_query and create_file as tool examples](../images/what-are-tools/1785826045735-393095785.png)

*send_email, run_query and create_file are typical tools.*

### 4.3 Data flow

This module reopens the tool primitive first introduced in Module 2. It covers schemas discovery invocation parameters results async tools and permissions in turn.

![Module 6 complete covering resources application controlled data in full depth and Module 7 starting with mcp tools beginning with what are tools](../images/what-are-tools/1785826042283-225299173.png)

*Module 6 on resources is done and Module 7 on tools begins.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A tool handler on the server produces either a side effect or a computed result flowing back through the client to the host.

![A host connecting through a client to a server tool handler producing a side effect or computed result](../images/what-are-tools/1785826047172-103978671.png)

*A server tool handler produces a side effect or a computed result that flows back to the host.*

### 5.2 Component interaction

- The next lesson covers tool schemas which define the arguments precisely.
- This connects to MCP vs function calling in Module 1 since tools build on the model's function calling ability.
- It also connects to tool permissions later in this module which control tools that have side effects.

### 5.3 Scalability considerations

A server can expose many tools but an overly large tool set can make it harder for the AI model to choose correctly a concern covered further later in this module.

### 5.4 Where it fits in production

Tools are the primitive most production MCP servers rely on for letting an AI model take real consequential actions.

---

## 6. Examples

### 6.1 Beginner example

A calculator server with one tool. The code uses version 2 of the official Python SDK (pip install mcp). In version 1 the server class was called FastMCP and lived in mcp.server.fastmcp. Version 2 renamed it to MCPServer. Passing the server object to Client runs it in memory so the whole example is one file.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("calculator")


@mcp.tool()
def add(a: float, b: float) -> float:
    """Add two numbers and return the sum."""
    return a + b


async def main():
    async with Client(mcp) as client:
        tools = await client.list_tools()
        print("tools:", [tool.name for tool in tools.tools])
        result = await client.call_tool("add", {"a": 2.5, "b": 4})
        print("result:", result.content[0].text)


asyncio.run(main())
```

```text
tools: ['add']
result: 6.5
```

The decorator turns a plain Python function into a tool. The type hints become the input schema and the docstring becomes the description.

### 6.2 Intermediate example

A customer search tool over a small SQLite table. The field argument is a Literal so the schema only allows city or plan. The tool is also marked read only through annotations so a host knows it is safe to run without extra confirmation.

```python
import asyncio
import sqlite3
from typing import Literal

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp_types import ToolAnnotations

db = sqlite3.connect(":memory:", check_same_thread=False)
db.execute("CREATE TABLE customers (name TEXT, city TEXT, plan TEXT)")
db.executemany(
    "INSERT INTO customers VALUES (?, ?, ?)",
    [("Asha", "Pune", "pro"), ("Ravi", "Indore", "free"), ("Meera", "Pune", "free")],
)

mcp = MCPServer("crm")


@mcp.tool(annotations=ToolAnnotations(read_only_hint=True))
def find_customers(field: Literal["city", "plan"], value: str) -> list[str]:
    """Find customer names where the chosen field equals the value."""
    rows = db.execute(f"SELECT name FROM customers WHERE {field} = ?", (value,))
    return [name for (name,) in rows]


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print("allowed fields:", tool.input_schema["properties"]["field"]["enum"])
        print("read only:", tool.annotations.read_only_hint)
        result = await client.call_tool("find_customers", {"field": "city", "value": "Pune"})
        print("Pune:", result.structured_content)
        bad = await client.call_tool("find_customers", {"field": "name; DROP TABLE customers", "value": "x"})
        print("bad field rejected:", bad.is_error)
        print(bad.content[0].text.splitlines()[0])


asyncio.run(main())
```

```text
allowed fields: ['city', 'plan']
read only: True
Pune: {'result': ['Asha', 'Meera']}
bad field rejected: True
Error executing tool find_customers: 1 validation error for find_customersArguments
```

The schema is what keeps this safe. The column name is put into the SQL text so it must never be free text. Because the schema allows only two values the server rejects the injected field before the function body runs. The value itself still goes in as a ? parameter.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support AI assistant uses a lookup_order tool letting it retrieve real current order status directly from a company's order management system rather than guessing based on training data.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example defines an order lookup tool and prints the exact definition a client receives during discovery. Then it calls the tool the way a host would after the model chooses it.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

ORDERS = {
    "ORD-1001": {"status": "shipped", "eta": "2 days"},
    "ORD-1002": {"status": "processing", "eta": "5 days"},
}

mcp = MCPServer("orders")


@mcp.tool()
def lookup_order(order_id: str) -> str:
    """Look up the current status of an order by its order ID.

    Use this when a user asks about the status, shipping or delivery of a specific order.
    """
    order = ORDERS.get(order_id)
    if order is None:
        return f"No order found with ID {order_id}"
    return f"Order {order_id} is {order['status']} and should arrive in {order['eta']}"


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        wire = tool.model_dump(by_alias=True, exclude_none=True, include={"name", "description", "input_schema"})
        print(json.dumps(wire, indent=2))

        result = await client.call_tool("lookup_order", {"order_id": "ORD-1001"})
        print(result.content[0].text)


asyncio.run(main())
```

```text
{
  "name": "lookup_order",
  "description": "Look up the current status of an order by its order ID.\n\n    Use this when a user asks about the status, shipping or delivery of a specific order.\n    ",
  "inputSchema": {
    "type": "object",
    "properties": {
      "order_id": {
        "title": "Order Id",
        "type": "string"
      }
    },
    "required": [
      "order_id"
    ],
    "title": "lookup_orderArguments"
  }
}
Order ORD-1001 is shipped and should arrive in 2 days
```

### 7.2 Code explanation

- The docstring becomes the description field. It says what the tool does and when to use it so the model can choose correctly.
- The typed parameter order_id becomes the inputSchema with order_id listed as required.
- by_alias=True prints the camelCase names that travel on the wire such as inputSchema. In Python the same field is tool.input_schema.
- The tool handles an unknown order ID with a clear message instead of crashing. The model can read that message and tell the user.

### 7.3 Best coding practices

- Write clear specific descriptions because the model relies on them to decide when and how to call a tool.
- Keep each tool focused on one action instead of mixing several behaviours.
- Mark lookups with readOnlyHint and dangerous actions with destructiveHint so hosts can decide when to ask the user first.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK version 2 with MCPServer and its @mcp.tool() decorator. Version 1 code used FastMCP from mcp.server.fastmcp.
- The official TypeScript SDK with registerTool on its McpServer class.
- The separate FastMCP project which Module 16 covers.

### 8.2 Frameworks

LangChain and LangGraph can load MCP tools through the langchain-mcp-adapters package and turn them into their own tool objects. Module 16 covers this.

### 8.3 Tools

MCP Inspector lets you manually invoke a tool with test arguments before connecting a real AI model to it.

### 8.4 When to use each

Use a tool whenever the AI model needs to trigger an action or computation rather than simply read existing data that fits a resource better.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tools let an AI model take real consequential actions beyond generating text.
- A well-described tool gives the model clear guidance on when and how to use it correctly.

### 9.2 Drawbacks

- A poorly described tool can be called incorrectly or at the wrong time by the AI model.
- Tools with real-world side effects need careful permission and safety consideration covered later in this module.

### 9.3 Trade-offs

Tools trade the predictability of a fixed workflow for the flexibility of letting the AI model decide when action is actually needed.

### 9.4 Common mistakes

- Writing vague tool descriptions that leave the AI model unsure of when to call the tool.
- Using a tool for something that is really just data retrieval that a resource would model more accurately.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice writes tool descriptions as clearly as documentation meant for a new engineer since the AI model relies on them just as heavily.

### 10.2 Optimization techniques

Keep tool parameter schemas as simple and specific as possible reducing the chance of the AI model providing malformed arguments.

### 10.3 Performance recommendations

Keep tool execution fast. The model and the user are both waiting until the tool call completes.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Desktop and Claude Code connect to MCP servers and offer their tools to Claude. Claude Code asks the user for permission before it runs an MCP tool unless the user has allowed that tool in advance.

### 11.2 OpenAI

OpenAI's Responses API has a remote MCP tool. You give it a server URL and can limit which tools the model may use with allowed_tools and decide which calls need approval with require_approval.

### 11.3 GitHub

GitHub's official MCP server exposes actions such as creating issues and reading pull requests as tools so an assistant can work with repositories directly.

### 11.4 Google

Gemini CLI can connect to MCP servers listed in its settings file and make their tools available to the Gemini model in the terminal.

### 11.5 Amazon

AWS Labs publishes a collection of open source MCP servers in the awslabs/mcp repository that expose AWS documentation and AWS service actions as tools.

### 11.6 Microsoft

VS Code lets GitHub Copilot agent mode use tools from configured MCP servers and asks for confirmation before running them. Microsoft's Playwright MCP server exposes browser actions such as navigate and click as tools.

### 11.7 Production architecture

A typical production server exposes a small focused set of well described tools. Each tool maps to one clear action and risky ones are marked so the host can ask the user first.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server exposing two tools with clear well-written descriptions and test them through MCP Inspector.

### 12.2 Step-by-step implementation

1. Define a tool with a clear name description and parameter schema.
2. Define a second related tool that performs a different action.
3. Test both tools manually using MCP Inspector.
4. Refine each description based on how clearly it explains when to use the tool.

### 12.3 Production-ready approach

A production-ready approach treats tool descriptions as a first-class part of the implementation reviewed and refined just like the code itself.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the AI model calling a tool with malformed arguments due to an unclear or incomplete parameter schema.

### 13.2 Debugging techniques

When a tool is called incorrectly or unexpectedly review its description first since the model's decision comes directly from that text.

### 13.3 Monitoring

Track which tools get called most often and which ones frequently fail both useful signals for improving tool design.

### 13.4 Logging

Log every tool call with its arguments and result making it possible to audit exactly what actions the AI model took.

### 13.5 Security

Review every tool with real-world side effects carefully since the AI model not a human decides when to invoke it.

### 13.6 Cost optimization

Avoid exposing unnecessary tools since a large tool set increases the context the AI model must process on every turn.

---

## 14. Summary

### 14.1 Key takeaways

- A tool is a model controlled action exposed by a server. A resource is read-only data.
- A tool is defined by its name its description and its inputSchema with optional outputSchema and annotations.
- The model decides when to call a tool but a human should always be able to deny the call.

### 14.2 Important points to remember

- The model decides when to call a tool mostly from its description.
- Tools can have side effects unlike the read-only resources from Module 6.
- In SDK version 2 the server class is MCPServer. Older code uses FastMCP.
- The next lesson covers tool schemas which define the arguments precisely.

### 14.3 Quick revision

A tool is a model controlled action defined by its name its description and its input schema. It lets an AI model take real actions while the host keeps a human in control. The next lesson covers tool schemas which define the arguments precisely.

