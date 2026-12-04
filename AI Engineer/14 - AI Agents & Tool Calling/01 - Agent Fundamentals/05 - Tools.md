# MCP Tools

*AI Engineer › AI Agents & Tool Calling › Agent Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/tools

The previous lesson introduced the server as the layer exposing tools resources and prompts. This lesson covers tools specifically the primitive that lets an AI model take real actions in the world.

![An AI model calling a tool and receiving an action or result](../images/tools/1785824516143-614654467.png)

*This diagram shows a tool as a model controlled action the subject of this lesson.*

---

## 1. Introduction

### 1.1 What is it?

A tool is a model controlled action: a function a server exposes that the AI model can decide to call with structured arguments to produce an effect or a result.

### 1.2 Why does it exist?

Tools exist to let an AI model do more than generate text giving it the ability to query data send messages run code or trigger real-world actions.

### 1.3 Why should you learn it?

Tools are the most commonly used MCP primitive in practice so understanding them well is essential for building almost any useful MCP server.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Giving someone a hammer lets them decide when and how to use it to accomplish a task. A tool works the same way for an AI model giving it a capability it can decide to use at the moment it judges appropriate to accomplish part of a task.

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
| Tool name | The unique identifier the AI model uses to call the tool |
| Tool description | Text explaining what the tool does guiding the model's decision to call it |
| inputSchema | The JSON Schema that defines what arguments the tool accepts |
| tools/list and tools/call | The two protocol methods for discovering tools and running one |
| outputSchema | An optional JSON Schema for the structuredContent of the result |
| isError | A flag in the result that marks a failure inside the tool so the model can react |
| Annotations | Hints about behaviour such as readOnlyHint or destructiveHint |

### 3.2 Fundamental principles

The AI model decides to call a tool the tool executes an action and that action produces either a side effect or a computed result.

![An AI model deciding to call a tool the tool executing an action and producing a side effect or computed result](../images/tools/1785800628227-844977594.png)

*This is exactly the core mechanism behind every tool call whether the action is a simple calculation or something with real-world side effects.*

### 3.3 Important components

- The name. A unique identifier such as lookup_order that the model uses in its tool call.
- The description. Plain text that tells the model what the tool does and when to use it.
- The inputSchema. A JSON Schema that defines valid arguments.
- Optional parts: a title and an outputSchema and annotations such as readOnlyHint and destructiveHint and idempotentHint and openWorldHint.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A server registers a tool with a name and a description and an input schema and declares the tools capability.
> - A client sends tools/list and the host turns the tools into the model's tool format.
> - The model reads the descriptions and decides whether and when to call a tool.
> - The host may ask the user to approve the call and then the client sends tools/call with the name and arguments.
> - The server validates the arguments and runs the tool and returns content (with isError true if the tool failed). The host gives the result back to the model.

### 4.2 Internal processing

Every tool has three required parts: a name and a description and an inputSchema (a JSON Schema object for the arguments). It can also have a title for display and an outputSchema for structured results and annotations that describe its behaviour. A tools/call result has a content list (text or image or audio or links to resources) and may carry structuredContent and an isError flag.

![A tool composed of a name a description and a parameter schema](../images/tools/1785800629763-566132806.png)

*This three part structure is exactly what every tool definition needs and getting the description right matters just as much as the implementation itself.*

### 4.3 Data flow

Common tool examples include sending an email running a database query or creating a file each a distinct action a server can expose.

![send_email run_query and create_file as tool examples](../images/tools/1785800631261-232122952.png)

*These examples are exactly the kind of concrete model controlled action a tool is meant to represent each with clearly defined inputs and effects.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A tool is model controlled meaning the AI model decides when to call it while a resource is application controlled meaning the host application decides what data to provide.

![A tool where the model decides when to call it compared with a resource where the application decides what to provide](../images/tools/1785800632701-182713451.png)

*This control model distinction is exactly what separates tools from resources and it is the single most important thing to understand before choosing which primitive fits a given capability.*

### 5.2 Component interaction

- The next lesson covers resources (the application controlled data primitive) and contrasts them with tools.
- Module 7 MCP Tools covers tool schemas and discovery and invocation and error handling in much more depth.
- This connects to function calling from Module 1. Hosts pass MCP tools to the model through function calling.

### 5.3 Scalability considerations

A server can expose many tools but a very large tool list makes it harder for the model to pick the right one and costs tokens on every turn. Group related actions sensibly and let hosts filter tools. Module 7 covers this further.

### 5.4 Where it fits in production

Tools are the primitive most production MCP servers rely on for letting an AI model take real consequential actions.

---

## 6. Examples

### 6.1 Beginner example

The simplest tool adds two numbers. This script prints the exact definition a client receives from tools/list and then calls the tool. Notice how the float type hints became number in the JSON schema.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("calculator")


@mcp.tool()
def add(a: float, b: float) -> float:
    """Add two numbers and return the sum"""
    return a + b


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print(json.dumps({"name": tool.name, "description": tool.description, "inputSchema": tool.input_schema}, indent=2))
        result = await client.call_tool("add", {"a": 2.5, "b": 4})
        print("Result:", result.content[0].text)


asyncio.run(main())
```

Output:

```text
{
  "name": "add",
  "description": "Add two numbers and return the sum",
  "inputSchema": {
    "type": "object",
    "properties": {
      "a": {
        "title": "A",
        "type": "number"
      },
      "b": {
        "title": "B",
        "type": "number"
      }
    },
    "required": [
      "a",
      "b"
    ],
    "title": "addArguments"
  }
}
Result: 6.5
```

### 6.2 Intermediate example

This tool queries a database but only lets the model search on three fields. The Literal type becomes an enum in the schema so the model sees the allowed values and anything else is rejected before the SQL runs. The list result arrives as structured content.

```python
import asyncio
import sqlite3
from typing import Literal

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.types import ToolAnnotations

db = sqlite3.connect(":memory:", check_same_thread=False)
db.execute("CREATE TABLE tickets (id INTEGER, city TEXT, status TEXT, priority TEXT)")
db.executemany(
    "INSERT INTO tickets VALUES (?, ?, ?, ?)",
    [(1, "Delhi", "open", "high"), (2, "Pune", "closed", "low"), (3, "Delhi", "open", "low")],
)

mcp = MCPServer("tickets", log_level="WARNING")


@mcp.tool(annotations=ToolAnnotations(read_only_hint=True))
def find_tickets(field: Literal["city", "status", "priority"], value: str, limit: int = 10) -> list[dict]:
    """Find support tickets where one field equals a value"""
    sql = f"SELECT id, city, status, priority FROM tickets WHERE {field} = ? LIMIT ?"
    rows = db.execute(sql, (value, min(limit, 50))).fetchall()
    return [dict(zip(["id", "city", "status", "priority"], r)) for r in rows]


async def main():
    async with Client(mcp) as client:
        schema = (await client.list_tools()).tools[0].input_schema
        print("field enum:", schema["properties"]["field"]["enum"])
        result = await client.call_tool("find_tickets", {"field": "city", "value": "Delhi"})
        print("rows:", result.structured_content)
        bad = await client.call_tool("find_tickets", {"field": "id; DROP TABLE tickets", "value": "1"})
        print("rejected:", bad.is_error)


asyncio.run(main())
```

Output:

```text
field enum: ['city', 'status', 'priority']
rows: {'result': [{'id': 1, 'city': 'Delhi', 'status': 'open', 'priority': 'high'}, {'id': 3, 'city': 'Delhi', 'status': 'open', 'priority': 'low'}]}
rejected: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support assistant uses a lookup_order tool to get the real current status from the order system instead of guessing. A second tool cancel_order is marked destructive so the host shows the agent a confirmation button before it runs. Logs record every call with the order id for audits.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete order lookup tool with a validated argument and a typed result and a clear error. The in memory client prints what the host would see. It runs with the MCP Python SDK 2.x.

```python
import asyncio
import json
from typing import Annotated

from pydantic import BaseModel, Field

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.types import ToolAnnotations

ORDERS = {
    "ORD-1001": {"status": "shipped", "city": "Lucknow", "eta_days": 2},
    "ORD-1002": {"status": "packed", "city": "Surat", "eta_days": 4},
}

mcp = MCPServer("orders", log_level="WARNING")


class OrderStatus(BaseModel):
    order_id: str
    status: str
    eta_days: int


@mcp.tool(title="Look up order", annotations=ToolAnnotations(read_only_hint=True))
def lookup_order(
    order_id: Annotated[str, Field(description="Order id such as ORD-1001", pattern=r"^ORD-\d{4}$")],
) -> OrderStatus:
    """Look up the current status of one order.

    Use this when a user asks about the status, shipping or delivery of a specific order.
    """
    order = ORDERS.get(order_id)
    if order is None:
        raise ToolError(f"No order with id {order_id}. Ask the user to check the id.")
    return OrderStatus(order_id=order_id, status=order["status"], eta_days=order["eta_days"])


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print("name:", tool.name, "| title:", tool.title)
        print("annotations:", tool.annotations.read_only_hint)
        print("inputSchema:", json.dumps(tool.input_schema["properties"]))
        print("outputSchema keys:", list(tool.output_schema["properties"]))

        ok = await client.call_tool("lookup_order", {"order_id": "ORD-1001"})
        print("structured:", ok.structured_content)
        print("text:", ok.content[0].text)

        missing = await client.call_tool("lookup_order", {"order_id": "ORD-9999"})
        print("isError:", missing.is_error, "|", missing.content[0].text)

        bad = await client.call_tool("lookup_order", {"order_id": "1001"})
        print("isError:", bad.is_error, "|", bad.content[0].text.splitlines()[0])


asyncio.run(main())
```

Output:

```text
name: lookup_order | title: Look up order
annotations: True
inputSchema: {"order_id": {"description": "Order id such as ORD-1001", "pattern": "^ORD-\\d{4}$", "title": "Order Id", "type": "string"}}
outputSchema keys: ['order_id', 'status', 'eta_days']
structured: {'order_id': 'ORD-1001', 'status': 'shipped', 'eta_days': 2}
text: {
  "order_id": "ORD-1001",
  "status": "shipped",
  "eta_days": 2
}
isError: True | Error executing tool lookup_order: No order with id ORD-9999. Ask the user to check the id.
isError: True | Error executing tool lookup_order: 1 validation error for lookup_orderArguments
```

### 7.2 Code explanation

- The docstring becomes the description and title gives a human friendly name for the host's UI.
- Annotated with Field adds a description and a regex pattern to the input schema. The SDK rejects a value such as 1001 (without the ORD prefix) before the function runs.
- Returning the OrderStatus model gives the tool an outputSchema. The result carries structuredContent and also a text copy for older clients.
- ToolError turns a missing order into a normal result with isError true. The model reads the message and can recover.
- read_only_hint tells the host that the tool does not change anything so it can skip the confirmation prompt.

### 7.3 Best coding practices

- Write clear specific tool descriptions that say what the tool does and when to use it.
- Keep each tool focused on one action rather than one tool with a mode argument for many behaviours.
- Raise a clear ToolError with a message the model can act on (for example ask the user to check the id).
- Return a typed result (a Pydantic model) when the caller benefits from structured data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK. In 2.x the @mcp.tool() decorator lives on the MCPServer class. In 1.x the class was FastMCP from mcp.server.fastmcp.
- The official TypeScript SDK with server.registerTool and SDKs for other languages.
- The standalone fastmcp package which offers a similar decorator style with extra features.

### 8.2 Frameworks

LangChain and LangGraph (Module 16) convert MCP tools into their own tool objects through the langchain-mcp-adapters package. The OpenAI Agents SDK does the same for its agents.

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
- Tools with real-world side effects need careful permission and safety consideration covered in Module 7.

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

Keep parameter schemas small and specific. Use Literal for fixed choices and Field for ranges and patterns and give every argument a description. The SDK copies these into the JSON schema the model sees so fewer bad calls reach your code.

### 10.3 Performance recommendations

Keep tool execution fast since the AI model and the user waiting on it is blocked until the tool call completes.

---

## 11. Real Company Usage

### 11.1 GitHub

The GitHub MCP server exposes tools such as creating an issue or opening a pull request or searching code. Its read only mode turns off every tool that writes.

### 11.2 Microsoft

Playwright MCP exposes browser actions as tools (navigate and click and type and take a snapshot). An agent in VS Code can use them to test a web page.

### 11.3 Stripe

The Stripe MCP server exposes payment actions such as creating customers and payment links as tools. Hosts usually ask the user before running them.

### 11.4 Anthropic

Claude Desktop and Claude Code show each tool call with its arguments and ask for permission before running it unless the user has allowed that tool.

### 11.5 OpenAI

The OpenAI Responses API remote MCP tool lets a developer list allowed_tools and choose whether each call needs approval. This is the same consent idea applied by the API.

### 11.6 Reference servers

The official filesystem reference server exposes tools such as read_text_file and write_file and only inside the folders the user allows.

### 11.7 Production architecture

A typical production server exposes a focused well-documented set of tools each mapped to one clear specific action.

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

A common bug is the model calling a tool with malformed arguments because the schema is too loose (for example a plain str where only three values are valid). Use Literal types and Field constraints so the SDK rejects bad arguments with a clear isError result before your code runs.

### 13.2 Debugging techniques

When a tool is called at the wrong time read its description first because the model's decision comes from that text. Then call the tool by hand in MCP Inspector with the same arguments. If it works there the problem is in the description or the host. If it fails the problem is in the server.

### 13.3 Monitoring

Track which tools get called most often and which ones frequently fail both useful signals for improving tool design.

### 13.4 Logging

Log every tool call with its arguments and result making it possible to audit exactly what actions the AI model took.

### 13.5 Security

The model and not a human decides when to call a tool. So treat every argument as untrusted. Validate inputs and use allow lists (such as a Literal field in 6.2) instead of building SQL or shell commands from raw text. The MCP spec says there should always be a human in the loop who can deny a tool call. Mark tools with side effects as destructive so hosts ask for confirmation. Never return secrets in a tool result.

### 13.6 Cost optimization

Avoid exposing unnecessary tools since a large tool set increases the context the AI model must process on every turn.

---

## 14. Summary

### 14.1 Key takeaways

- A tool is a model controlled action exposed by a server and found with tools/list and run with tools/call.
- A tool definition has a name and a description and an inputSchema. It can also have a title and an outputSchema and annotations.
- A tool result holds content blocks and optional structuredContent. A failure inside the tool comes back with isError set to true.
- The model decides when to call a tool mainly from its name and description. The host should let a human approve risky calls.

### 14.2 Important points to remember

- Tools are model controlled while resources (next lesson) are application controlled.
- Annotations such as readOnlyHint and destructiveHint are hints. A host must not trust them from an unknown server.
- Clear specific descriptions are essential for reliable tool use.
- The next lesson covers resources (application controlled data) in more depth.

### 14.3 Quick revision

A tool is a model controlled action defined by its name and description and input schema. Clients list tools with tools/list and run them with tools/call. Results come back as content with an isError flag for failures. The next lesson covers resources which are the application controlled data primitive.

