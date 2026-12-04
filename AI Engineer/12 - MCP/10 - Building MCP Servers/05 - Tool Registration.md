# Tool Registration

*AI Engineer › MCP › Building MCP Servers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-registration

The previous lesson covered resource registration. This lesson covers tool registration. You will see exactly how a developer adds tools to a real server and turns the ideas from Module 7 MCP Tools into working code.

![A function decorated with a tool decorator becoming a registered tool](../images/tool-registration/1785829114273-272648436.png)

*Tool registration turns a plain function into a tool that clients can discover and call.*

---

## 1. Introduction

### 1.1 What is it?

Tool registration is how you add a tool to a real MCP server. In the official Python SDK you write a normal function and put the @mcp.tool() decorator on it. The SDK uses the function name as the tool name and the docstring as the description. It builds the JSON Schema for the tool's inputSchema from the type hints on the parameters.

### 1.2 Why does it exist?

A model can only call tools that the server lists in tools/list. Registration is the step that connects your plain function to the server's tool registry. After that the tool appears in tools/list and every tools/call with that name is validated against the schema and routed to your function.

### 1.3 Why should you learn it?

Tools are where an MCP server actually does work such as reading a database or creating a ticket. This lesson turns the tool schema and design ideas from Module 7 into code you can ship. You will also learn to read the schema the SDK generates so you can catch mistakes before a model does.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new machine on a factory floor must be wired into the control panel before workers can use it. The panel shows its name and what inputs it accepts. Tool registration works the same way. It wires a function into the server so the model can see its name and its inputs and then use it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer with a working Python function needs a straightforward way to turn it into a genuine MCP tool the AI model can discover and call without hand-writing low-level protocol handling.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a simple registration mechanism every tool would require significant boilerplate code discouraging developers from exposing genuinely useful actions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| @mcp.tool() | The decorator on MCPServer that registers a function as a tool |
| Tool registry | The server side collection of every registered tool that tools/list reads from |
| inputSchema | The JSON Schema for the tool's arguments generated from the type hints |
| Annotated and Field | Pydantic helpers that add per parameter descriptions and limits to the schema |
| ToolAnnotations | Optional hints such as readOnlyHint or destructiveHint that tell the client how risky the tool is |
| Structured output | A typed return value that the SDK also sends as structuredContent with an outputSchema |

### 3.2 Fundamental principles

Python type hints let the SDK generate a tool's input schema automatically. A str parameter becomes a JSON string. An int becomes an integer. A Literal becomes an enum. A parameter without a default goes into the required list. The SDK uses Pydantic under the hood so the same model that builds the schema also validates every incoming call.

![Python type hints letting FastMCP generate a schema automatically with no manual schema writing needed](../images/tool-registration/1785829116339-451964902.png)

*Type hints become the JSON Schema the model sees, so you never write the schema by hand.*

### 3.3 Important components

- The @mcp.tool() decorator which is the core registration mechanism.
- Type hints which drive the automatic input schema.
- The docstring which becomes the tool's description.
- Defaults which make a parameter optional in the schema.
- Optional title and annotations which help clients display and guard the tool.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer writes a function that performs one clear action.
> - They add type hints to every parameter and a docstring that says when to use the tool.
> - They decorate the function with @mcp.tool().
> - When the module loads the SDK builds the input schema from the type hints and stores the tool in the registry.
> - A client calls tools/list and passes the name, description and schema to the model.
> - When the model calls the tool the SDK validates the arguments against the schema and then runs the function.

### 4.2 Internal processing

A function's docstring becomes the tool's description. This is the exact text the model reads to decide when and how to call the tool. Write it for the model: say what the tool does, when to use it and what a valid input looks like. You can also override it with description= on the decorator.

![A docstring becoming the tool description](../images/tool-registration/1785829117920-247861270.png)

*The docstring you write is the description the model reads.*

### 4.3 Data flow

The function name becomes the tool name. A vague name like do_stuff gives the model almost no guidance. A specific name like lookup_order tells it exactly what the tool is for. If you want a different public name you can pass name= to the decorator and keep the Python function name as it is.

![do_stuff as a vague name compared with lookup_order as a specific name](../images/tool-registration/1785829119572-517181013.png)

*A specific tool name helps the model pick the right tool.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A server's tool registry holds every registered tool. It is filled when your module runs its decorators. That happens before the server starts answering requests. Tools can also be added or removed at runtime with add_tool() and remove_tool() and the server can then send a tools list changed notification.

![A server tool registry holding tool 1 and tool 2](../images/tool-registration/1785829121068-683498989.png)

*Where the tool registry sits inside a server.*

### 5.2 Component interaction

- The next lesson covers prompt registration examining how to add prompts to a server using this same practical approach.
- This connects directly to every lesson in Module 7 MCP Tools that this lesson turns into hands-on implementation.
- It also connects to tool discovery and tool invocation both covered in Module 7 that depend entirely on correct registration.

### 5.3 Scalability considerations

Well-organized tool registration with clear naming and focused responsibilities scales better as a server's tool set grows large.

### 5.4 Where it fits in production

Every production server's tools get added through this exact registration mechanism relying on type hints and docstrings for accurate automatic schema generation.

---

## 6. Examples

### 6.1 Beginner example

A simple tool registered with one required parameter. This is a full stdio server. Run it under MCP Inspector with npx @modelcontextprotocol/inspector python server.py and open the Tools tab to see gst_amount with one required number argument.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("calc-server")


@mcp.tool()
def gst_amount(price: float) -> float:
    """Return the 18 percent GST on a price in rupees."""
    return round(price * 0.18, 2)


if __name__ == "__main__":
    mcp.run()
```

### 6.2 Intermediate example

A tool with one required parameter and two optional ones. Annotated with Field adds a description and limits to the schema. Literal turns status into an enum. ToolAnnotations marks the tool as read only. The script then shows the schema, a normal call and a call that breaks the limit.

```python
import asyncio
import json
from typing import Annotated, Literal

from pydantic import Field

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.types import ToolAnnotations

mcp = MCPServer("orders-server")

ORDERS = [
    {"id": "ORD-1001", "city": "Pune", "status": "delivered"},
    {"id": "ORD-1002", "city": "Pune", "status": "pending"},
    {"id": "ORD-1003", "city": "Indore", "status": "pending"},
]


@mcp.tool(title="Search orders", annotations=ToolAnnotations(readOnlyHint=True))
def search_orders(
    city: Annotated[str, Field(description="City name such as Pune")],
    status: Literal["pending", "delivered"] = "pending",
    limit: Annotated[int, Field(ge=1, le=50)] = 10,
) -> list[str]:
    """Find orders in a city filtered by status."""
    found = [o["id"] for o in ORDERS if o["city"] == city and o["status"] == status]
    return found[:limit]


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print(json.dumps(tool.input_schema["properties"], indent=2))
        print("required:", tool.input_schema["required"])

        ok = await client.call_tool("search_orders", {"city": "Pune"})
        print(ok.structured_content)

        bad = await client.call_tool("search_orders", {"city": "Pune", "limit": 500})
        print("is_error:", bad.is_error)
        print(bad.content[0].text.splitlines()[0])


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
{
  "city": {
    "description": "City name such as Pune",
    "title": "City",
    "type": "string"
  },
  "status": {
    "default": "pending",
    "enum": [
      "pending",
      "delivered"
    ],
    "title": "Status",
    "type": "string"
  },
  "limit": {
    "default": 10,
    "maximum": 50,
    "minimum": 1,
    "title": "Limit",
    "type": "integer"
  }
}
required: ['city']
{'result': ['ORD-1002']}
is_error: True
Error executing tool search_orders: 1 validation error for search_ordersArguments
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support server registers a lookup_order tool with a specific name, a one line docstring that says when to use it and a typed order_id parameter. The SDK generates an accurate schema. Bad inputs are rejected by validation before they reach the database.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that registers a tool and then lists and calls it through the SDK's in-process client. It prints the schema the SDK generated so you can see exactly what the model receives.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("orders-server")

ORDERS = {"ORD-1001": "out for delivery", "ORD-1002": "delivered"}


@mcp.tool()
def lookup_order(order_id: str) -> str:
    """Look up the delivery status of one order by its order ID such as ORD-1001."""
    status = ORDERS.get(order_id)
    if status is None:
        return f"Order {order_id} not found"
    return f"Order {order_id}: {status}"


async def main():
    async with Client(mcp) as client:
        tools = await client.list_tools()
        tool = tools.tools[0]
        print(tool.name)
        print(tool.description)
        print(json.dumps(tool.input_schema, indent=2))

        result = await client.call_tool("lookup_order", {"order_id": "ORD-1001"})
        print(result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
lookup_order
Look up the delivery status of one order by its order ID such as ORD-1001.
{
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
Order ORD-1001: out for delivery
```

### 7.2 Code explanation

- MCPServer is the high level server class in version 2 of the Python SDK. In version 1 it was called FastMCP and lived in mcp.server.fastmcp.
- The typed order_id parameter becomes a required string property in inputSchema. No schema was written by hand.
- The docstring becomes the description that guides the model's decision to call the tool.
- ORDERS is an in memory dict standing in for a real database so the script runs anywhere.
- Client(mcp) connects in process which is ideal for tests. A real host connects over stdio or Streamable HTTP.

### 7.3 Best coding practices

- Use specific descriptive function names following the naming guidance from Module 7.
- Write clear docstrings because they become the exact description the model relies on.
- Type every parameter and add Field descriptions and limits for anything that is not obvious.
- Return useful error text for expected failures such as a missing order so the model can recover.
- Mark read only tools with readOnlyHint and risky ones with destructiveHint.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK where MCPServer.tool() is the decorator used in this lesson. Older code uses FastMCP from mcp.server.fastmcp which is the version 1 name.
- The official TypeScript SDK where McpServer.registerTool() takes a name, a config with title, description and a Zod input schema, and a handler.
- The low level Server class in the Python SDK where you write the tools/list and tools/call handlers and the schemas yourself.

### 8.2 Frameworks

Pydantic does the schema generation and validation inside the Python SDK. Annotated with Field and Pydantic models as parameters give you descriptions, ranges and nested objects without writing JSON Schema.

### 8.3 Tools

MCP Inspector confirms newly registered tools appear correctly during discovery with the expected schema and description.

### 8.4 When to use each

Use the decorator on MCPServer for almost every server. Reach for the low level Server only when tools must be built dynamically from a config or database or when you need full control over the raw protocol responses.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Decorator-based registration makes adding a tool quick and straightforward.
- Automatic schema generation from type hints eliminates a whole category of manual schema errors.

### 9.2 Drawbacks

- A poorly written docstring or vague function name undermines the automatic registration's benefits.
- Complex parameter validation may still require manual schema customization in some cases.

### 9.3 Trade-offs

Decorator-based registration trades some low-level control for significant simplicity and speed of development.

### 9.4 Common mistakes

- Registering a tool with a vague name or a missing docstring so the model cannot tell when to use it.
- Leaving out type hints so the schema accepts anything and the model sends unexpected argument types.
- Forgetting the brackets and writing @mcp.tool instead of @mcp.tool(). The SDK raises a TypeError that tells you to add them.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses specific naming clear docstrings and complete type hints for every registered tool.

### 10.2 Optimization techniques

Review the automatically generated schema through MCP Inspector refining docstrings or type hints if the schema does not look quite right.

### 10.3 Performance recommendations

Keep the underlying tool function fast especially for tools expected to be called frequently.

---

## 11. Real Company Usage

### 11.1 GitHub MCP server

GitHub's official MCP server registers dozens of tools such as create_issue and list_pull_requests. It groups them into toolsets and offers a read only mode so a team can register only the tools it actually needs.

### 11.2 MCP reference servers

The Filesystem reference server in the modelcontextprotocol/servers repository registers tools such as list_directory, write_file and edit_file. Each has a focused job and a clear name which is a good pattern to copy.

### 11.3 Claude Code

Claude Code reads tools/list from each connected server and exposes every tool to the model with a name in the form mcp__server__tool. Permission rules can allow or block tools by that name so clear tool names also make permissions easier to manage.

### 11.4 Production architecture

A typical production server registers tools with specific names complete type hints and clear docstrings reviewed through testing for reliable AI model usage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server registering a tool with clear naming complete type hints and a well-written docstring then verify its generated schema.

### 12.2 Step-by-step implementation

1. Register a tool with a specific descriptive name.
2. Add complete type hints to every parameter.
3. Write a clear docstring explaining when and how to use it.
4. Verify the automatically generated schema through MCP Inspector.

### 12.3 Production-ready approach

A production-ready approach reviews every registered tool's generated schema and description refining naming and documentation based on real AI model calling behavior.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a missing type hint. The parameter then has no type in the schema so the model can send a number where text was expected. Another is a long docstring full of internal notes which wastes tokens on every request.

### 13.2 Debugging techniques

When a tool is called incorrectly review its generated schema first checking whether type hints were complete and accurate.

### 13.3 Monitoring

Track which registered tools get called most often and which frequently fail both useful signals for registration quality.

### 13.4 Logging

Log the full set of registered tools at server startup making it easy to confirm what was actually registered.

### 13.5 Security

Apply the tool permission practices covered in Module 7 during registration especially for tools with real side effects.

### 13.6 Cost optimization

Clear well-registered tools reduce failed calls and retries directly reducing wasted processing.

---

## 14. Summary

### 14.1 Key takeaways

- Tool registration uses the tool decorator to add a function as a discoverable tool.
- Type hints drive automatic schema generation while docstrings become the tool description.
- Clear specific naming and documentation directly affect how reliably the AI model calls a tool.

### 14.2 Important points to remember

- Complete type hints and clear docstrings are essential for accurate automatic registration.
- Review the generated schema and description through MCP Inspector before deploying.
- The next lesson covers prompt registration adding prompts to a server.

### 14.3 Quick revision

Tool registration uses the tool decorator to turn a well-named typed and documented function into a discoverable tool with an automatically generated schema. The next lesson covers prompt registration adding prompts to a server.

