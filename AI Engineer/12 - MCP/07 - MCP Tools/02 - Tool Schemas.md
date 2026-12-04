# Tool Schemas

*AI Engineer › MCP › MCP Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-schemas

The previous lesson covered what tools are. This lesson covers tool schemas. A schema is the precise definition of which arguments a tool accepts and how they must be structured.

![A tool schema made up of parameter names and types required versus optional fields and per-parameter descriptions](../images/tool-schemas/1785826127186-445867869.png)

*A tool schema lists parameter names and types and marks each one required or optional with a description.*

---

## 1. Introduction

### 1.1 What is it?

A tool schema is the inputSchema field of a tool definition. It is a JSON Schema object that lists each parameter's name and type and says which ones are required. It can also give each parameter a description a default value an allowed list of values or a range.

### 1.2 Why does it exist?

Schemas exist so the AI model knows exactly what arguments a tool expects and so the server can reject bad arguments before the tool's code runs.

### 1.3 Why should you learn it?

A well-designed schema is one of the biggest factors in whether an AI model calls a tool correctly making this a critical skill for building reliable tools.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-designed form clearly labels each field marks which ones are required and explains what kind of answer it expects making it hard to fill out incorrectly. A tool schema gives an AI model this same kind of clarity about a tool's expected arguments.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI model calling a tool with a vague undocumented parameter set is far more likely to pass the wrong type of value or miss a required field causing failed or incorrect tool calls.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a precise schema both the AI model generating arguments and the server validating them have no shared reliable contract to work from.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| JSON Schema | The standard format MCP uses to describe tool arguments. A tool's inputSchema must be an object schema with type set to object |
| properties | The map from each parameter name to its own schema such as a type and a description |
| required | The list of parameter names the model must always provide |
| Optional parameter | A parameter left out of required. It usually has a default value |
| Constraints | Extra rules such as enum, minimum, maximum and maxLength that narrow what values are valid |
| outputSchema | An optional second schema that describes the structured result a tool returns. The tool results lesson covers it |

### 3.2 Fundamental principles

Tool parameters are defined using JSON Schema a standard widely understood format for describing structured data.

![Tool parameters defined using JSON Schema](../images/tool-schemas/1785826129033-941524445.png)

*Tool parameters are written in JSON Schema.*

### 3.3 Important components

- JSON Schema as the format behind every tool schema.
- Parameter types and constraints as the rules for each value.
- The required list as the line between mandatory and optional parameters.
- Validation as the step that enforces the schema before the tool runs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer defines a tool's parameters with a name a type and a description for each.
> - The schema is sent as the tool's inputSchema during discovery.
> - The AI model reads the schema and generates arguments that match it.
> - The server validates the arguments before running the tool. In the Python SDK a failed check comes back as a tool result with isError set to true and the validation message as text so the model can fix its arguments and try again.

### 4.2 Internal processing

The basic JSON Schema types are string number integer boolean array and object. Arrays describe their item type with items and objects can nest their own properties. Keep nesting shallow because deep structures are harder for a model to fill in correctly.

![string number and boolean array object as common parameter types](../images/tool-schemas/1785826130635-581396472.png)

*string, number, boolean, array and object are the building blocks of a schema.*

### 4.3 Data flow

When the AI model provides arguments they get validated against the schema executing the tool only if valid and getting rejected before execution otherwise.

![An AI model providing arguments validated against the schema either executing the tool if valid or being rejected before execution if invalid](../images/tool-schemas/1785826132304-759450752.png)

*Arguments are checked against the schema. Valid ones run the tool and invalid ones are rejected.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A tool schema definition on the server directly guides how the AI model generates its arguments during a call tying together the whole discovery and invocation flow.

![A host connecting through a client to a server with a tool schema definition guiding the model argument generation](../images/tool-schemas/1785826133804-530799129.png)

*A schema defined once on the server guides how the model builds its arguments.*

### 5.2 Component interaction

- The next lesson covers tool discovery which is how a client learns what tools and schemas exist.
- This connects to tool parameters later in this module which looks at parameter design in more depth.
- It also connects to tool results later in this module where outputSchema describes the output side.

### 5.3 Scalability considerations

Well-designed minimal schemas scale better across many tools since the AI model needs to correctly interpret every single one during a conversation.

### 5.4 Where it fits in production

Every production tool relies on a precise schema to ensure the AI model calls it correctly and the server can validate incoming requests reliably.

---

## 6. Examples

### 6.1 Beginner example

A tool with one required string parameter. The Python SDK version 2 (pip install mcp) builds the schema from the type hints. This script prints the inputSchema a client would receive.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("greeter")


@mcp.tool()
def greet(name: str) -> str:
    """Greet a person by name."""
    return f"Namaste {name}"


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print(json.dumps(tool.input_schema, indent=2))


asyncio.run(main())
```

```json
{
  "type": "object",
  "properties": {
    "name": {
      "title": "Name",
      "type": "string"
    }
  },
  "required": [
    "name"
  ],
  "title": "greetArguments"
}
```

name has no default value so it lands in required. The title fields are added by Pydantic and are harmless.

### 6.2 Intermediate example

A train search tool with two required parameters and two optional ones. Annotated with pydantic Field adds a description and a range to a parameter. The script then sends one valid call and one call that breaks the range.

```python
import asyncio
import json
from typing import Annotated

from pydantic import Field

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("trains")


@mcp.tool()
def find_trains(
    from_station: Annotated[str, Field(description="Station code such as NDLS")],
    to_station: Annotated[str, Field(description="Station code such as BCT")],
    max_results: Annotated[int, Field(ge=1, le=20, description="How many trains to return")] = 5,
    ac_only: bool = False,
) -> str:
    """Find trains between two stations."""
    kind = "AC trains" if ac_only else "trains"
    return f"Top {max_results} {kind} from {from_station} to {to_station}"


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print("required:", tool.input_schema["required"])
        print("max_results:", json.dumps(tool.input_schema["properties"]["max_results"]))

        ok = await client.call_tool("find_trains", {"from_station": "NDLS", "to_station": "BCT"})
        print(ok.content[0].text)

        bad = await client.call_tool("find_trains", {"from_station": "NDLS", "to_station": "BCT", "max_results": 500})
        print("is_error:", bad.is_error)
        print(bad.content[0].text.splitlines()[2].strip())


asyncio.run(main())
```

```text
required: ['from_station', 'to_station']
max_results: {"default": 5, "description": "How many trains to return", "maximum": 20, "minimum": 1, "title": "Max Results", "type": "integer"}
Top 5 trains from NDLS to BCT
is_error: True
Input should be less than or equal to 20 [type=less_than_equal, input_value=500, input_type=int]
```

Parameters with defaults are left out of required. The le=20 rule becomes maximum 20 in the schema and the server rejects 500 before the function runs. The error comes back as a normal tool result with is_error set so the model can read it and correct the value.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production search tool defines a schema with a required query string and an optional limit number letting the AI model call it with just a query in simple cases while still supporting more precise control when needed.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example is a search tool with a required query and an optional limit. Notice where the parameter descriptions come from. The SDK does not read an Args section from the docstring. The whole docstring becomes the tool description and per parameter descriptions come from Field(description=...).

```python
import asyncio
import json
from typing import Annotated

from pydantic import Field

from mcp import Client
from mcp.server.mcpserver import MCPServer

ARTICLES = [
    "MCP tools explained",
    "MCP resources explained",
    "Writing JSON Schema by hand",
    "MCP prompts explained",
]

mcp = MCPServer("search")


@mcp.tool()
def search(
    query: Annotated[str, Field(description="Words to look for in article titles")],
    limit: Annotated[int, Field(ge=1, le=10, description="Maximum number of results")] = 3,
) -> str:
    """Search article titles. Use it when the user asks for articles on a topic."""
    hits = [title for title in ARTICLES if query.lower() in title.lower()]
    return "\n".join(hits[:limit]) or "No matches"


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print(json.dumps(tool.input_schema, indent=2))

        result = await client.call_tool("search", {"query": "mcp"})
        print(result.content[0].text)


asyncio.run(main())
```

```text
{
  "type": "object",
  "properties": {
    "query": {
      "description": "Words to look for in article titles",
      "title": "Query",
      "type": "string"
    },
    "limit": {
      "default": 3,
      "description": "Maximum number of results",
      "maximum": 10,
      "minimum": 1,
      "title": "Limit",
      "type": "integer"
    }
  },
  "required": [
    "query"
  ],
  "title": "searchArguments"
}
MCP tools explained
MCP resources explained
MCP prompts explained
```

### 7.2 Code explanation

- query has no default so it is required. limit has a default of 3 so it is optional.
- Field(ge=1, le=10) becomes minimum and maximum in the schema. The model sees the limits before it calls the tool.
- The original version typed limit as Optional[int]. That also allows null which the function was not written to handle. A plain int with a default is the correct way to make a parameter optional.
- The call passes only query and the default limit of 3 is used.

### 7.3 Best coding practices

- Use precise type hints because the SDK generates the schema from them.
- Put per parameter descriptions in Field(description=...) so they appear in the schema itself.
- Use a default value to make a parameter optional instead of Optional with None unless None really means something.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK version 2 (MCPServer) which builds JSON Schema from type hints. Version 1 code used FastMCP from mcp.server.fastmcp.
- Pydantic which the Python SDK uses underneath for schema generation and validation.
- Zod in the TypeScript SDK which plays the same role for Node.js servers.

### 8.2 Frameworks

Agent frameworks read tool schemas to correctly present each tool's expected arguments to the underlying LLM.

### 8.3 Tools

MCP Inspector displays a tool's full schema useful for reviewing exactly what arguments it expects during development.

### 8.4 When to use each

Use plain type hints for simple parameters. Add Annotated with Field when a parameter needs a description or a range. Use a Pydantic model as a parameter type when the tool truly needs a nested object.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A precise schema significantly improves how reliably an AI model calls a tool correctly.
- Server-side validation against the schema catches malformed calls before they reach the actual tool logic.

### 9.2 Drawbacks

- An overly complex schema can be harder for an AI model to interpret correctly.
- Poorly chosen parameter names or types can confuse the model even with an otherwise valid schema.

### 9.3 Trade-offs

Simpler schemas are generally easier for an AI model to use correctly even if they offer less fine-grained control than a more complex alternative.

### 9.4 Common mistakes

- Marking a parameter as required when a sensible default would make the tool easier to call correctly.
- Using vague parameter names like value or data that give the AI model no real guidance.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps schemas as simple and specific as possible using descriptive parameter names and clear per-parameter documentation.

### 10.2 Optimization techniques

Provide sensible defaults for optional parameters reducing how much an AI model needs to specify for common cases.

### 10.3 Performance recommendations

Schema validation is fast for normal tools. Keep schemas small so the model spends fewer tokens reading them on every turn.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude's tool use API describes every tool with a name a description and an input_schema written in JSON Schema. MCP tool schemas map onto it directly.

### 11.2 OpenAI

OpenAI's function calling uses JSON Schema for tool parameters and offers a strict mode that makes the model's arguments follow the schema exactly.

### 11.3 Google

Gemini's function calling describes function parameters with an OpenAPI style schema which is a close relative of JSON Schema.

### 11.4 GitHub

Each tool in GitHub's official MCP server publishes a JSON Schema for its arguments such as owner repo and issue number. You can read them by listing the server's tools.

### 11.5 Pydantic

Pydantic generates JSON Schema from Python type hints. The MCP Python SDK uses it so the schema a model sees and the validation the server runs always come from the same source.

### 11.6 Microsoft

VS Code shows the tools of connected MCP servers in its tool picker. Copilot agent mode reads each tool's schema to build its arguments.

### 11.7 Production architecture

A typical production server treats schema design as a first-class concern reviewing and refining it based on how reliably the AI model calls each tool.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool with a mix of required and optional parameters and test how an AI model calls it under different scenarios.

### 12.2 Step-by-step implementation

1. Define a tool with one required and one optional parameter with a default.
2. Add Field descriptions and a numeric range to the optional parameter.
3. Print the generated schema or inspect it in MCP Inspector.
4. Call the tool with only the required parameter and then with a value outside the range and read the error.

### 12.3 Production-ready approach

A production-ready approach reviews and refines tool schemas based on observed AI model behavior not just what seems reasonable on paper.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a schema that technically validates but is ambiguous enough that the AI model frequently provides incorrect or unexpected argument values.

### 13.2 Debugging techniques

When a tool is called incorrectly compare the actual arguments provided against the schema to spot ambiguity or unclear naming.

### 13.3 Monitoring

Track the share of calls per tool that fail validation. A high rate points to a schema that needs clearer names descriptions or limits.

### 13.4 Logging

Log every validation failure with the exact arguments that caused it making schema refinement easier over time.

### 13.5 Security

Use schema validation as a first line of defense rejecting malformed input before it ever reaches a tool's actual implementation logic.

### 13.6 Cost optimization

A clear schema reduces failed tool calls avoiding the wasted cost of retries caused by ambiguous parameter design.

---

## 14. Summary

### 14.1 Key takeaways

- A tool schema is the inputSchema field. It is a JSON Schema object with properties and a required list.
- Constraints such as enum and ranges stop bad values before the tool runs.
- The model builds arguments from the schema and the server validates them before execution.

### 14.2 Important points to remember

- Simple clear schemas are easier for a model to use than deeply nested ones.
- Make a parameter optional with a default value. Put its description in Field(description=...).
- The next lesson covers tool discovery which is how a client learns what tools exist.

### 14.3 Quick revision

A tool schema defines each parameter using JSON Schema. It guides the model's arguments and lets the server reject bad calls before execution. The next lesson covers tool discovery which is how a client learns what tools exist.

