# Tool Parameters

*AI Engineer › MCP › MCP Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-parameters

The previous lesson covered tool invocation. This lesson goes deeper into tool parameters. It looks at how to design inputs that the AI model fills in correctly.

![A tool parameter made up of a clear name a specific type and a helpful description](../images/tool-parameters/1785826425906-549080709.png)

*A good parameter has a clear name, a specific type and a helpful description.*

---

## 1. Introduction

### 1.1 What is it?

Tool parameter design is the practice of choosing clear names specific types and helpful descriptions so the AI model reliably generates correct arguments.

### 1.2 Why does it exist?

Good parameter design matters because the model knows nothing about a parameter except what the schema tells it. That means the name the type the description the allowed values and the default.

### 1.3 Why should you learn it?

Poor parameter design is one of the most common reasons a tool gets called incorrectly making this a high-leverage skill for building reliable tools.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A clearly labeled thermostat dial marked in specific degrees is far less likely to be misused than one with an unmarked ambiguous knob. Well-designed tool parameters give an AI model this same kind of clear unambiguous guidance.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A tool with a parameter simply named value gives the AI model no real signal about what kind of value is expected increasing the chance of an incorrect or malformed call.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The AI model cannot ask clarifying questions about a parameter mid-call so all the clarity it needs must already be present in the schema itself.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Specific naming | Descriptive names such as order_id or search_query instead of value or data |
| Parameter description | A short sentence with an example that appears in the schema next to the parameter |
| Enum | A fixed list of valid values. In Python a Literal type produces it directly in the schema |
| Default value | The value used when the model leaves an optional parameter out |
| Constraint | A rule such as a minimum a maximum or a pattern that narrows valid values |

### 3.2 Fundamental principles

Vague parameter names like value or data give the AI model far less guidance than specific ones like city or order_id.

![value and data as vague names compared with city and order_id as specific names](../images/tool-parameters/1785826427881-767316643.png)

*Vague names such as value and data next to specific names such as city and order_id.*

### 3.3 Important components

- Specific naming as the single highest leverage improvement.
- Descriptions with examples so the model knows the expected format.
- Enums to limit a parameter to known valid values.
- Defaults so optional parameters can be left out safely.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify each piece of information a tool genuinely needs to do its job.
> - Give each one a specific descriptive name rather than a generic placeholder.
> - Restrict values to an enum wherever only a fixed known set is valid.
> - Provide sensible defaults for anything that does not always need to be explicitly specified.

### 4.2 Internal processing

A parameter like unit can be restricted to an enum of celsius and fahrenheit removing any ambiguity about what values are valid.

![A unit parameter restricted to celsius and fahrenheit as an enum](../images/tool-parameters/1785826429432-323159945.png)

*The unit parameter is limited to celsius or fahrenheit.*

### 4.3 Data flow

A parameter with no default is always required while one with a sensible default becomes optional letting the AI model omit it in common cases.

![No default meaning always required compared with a sensible default meaning optional](../images/tool-parameters/1785826431196-247598369.png)

*No default means required. A sensible default makes it optional.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The AI model reads parameter names and descriptions to generate matching arguments and well-designed parameters directly improve how often it gets this right.

![An AI model reading parameter names and descriptions generating matching arguments with well-designed parameters improving accuracy](../images/tool-parameters/1785826432669-486041673.png)

*The model reads names and descriptions to build arguments. Better parameters mean more correct calls.*

### 5.2 Component interaction

- The next lesson covers tool results which is what comes back after a call completes.
- This connects to tool schemas earlier in this module where these design choices are written down.
- It also connects to tool results because a badly designed parameter leads to more calls that end with isError set.

### 5.3 Scalability considerations

Consistent parameter naming conventions across many tools help the AI model transfer its understanding from one tool to another more easily.

### 5.4 Where it fits in production

Every production tool benefits from deliberate parameter design since it directly affects how reliably that tool gets used correctly in practice.

---

## 6. Examples

### 6.1 Beginner example

The same search written twice. The first version uses vague names. The second uses a specific name a description with an example and an enum. The script prints what a model would see for each. It uses version 2 of the official Python SDK (pip install mcp).

```python
import asyncio
from typing import Annotated, Literal

from pydantic import Field

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("shop")


@mcp.tool()
def run(value: str, mode: str) -> str:
    """Run a search."""
    return f"{mode}: {value}"


@mcp.tool()
def search_products(
    search_query: Annotated[str, Field(description="Product words such as basmati rice 5 kg")],
    sort_by: Literal["price_low_to_high", "price_high_to_low", "rating"] = "rating",
) -> str:
    """Search the product catalogue."""
    return f"{sort_by}: {search_query}"


async def main():
    async with Client(mcp) as client:
        for tool in (await client.list_tools()).tools:
            print(tool.name)
            for name, spec in tool.input_schema["properties"].items():
                hint = spec.get("description") or spec.get("enum") or "no hint"
                print(f"  {name}: {spec['type']} -> {hint}")


asyncio.run(main())
```

```text
run
  value: string -> no hint
  mode: string -> no hint
search_products
  search_query: string -> Product words such as basmati rice 5 kg
  sort_by: string -> ['price_low_to_high', 'price_high_to_low', 'rating']
```

For run the model has to guess what value and mode mean. For search_products every parameter explains itself.

### 6.2 Intermediate example

An order status filter limited to three values with a Literal type. A valid call works. A call with Shipped in capital letters is rejected and the error message lists the allowed values so the model can correct itself.

```python
import asyncio
from typing import Literal

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("orders")
ORDERS = [("ORD-1", "pending"), ("ORD-2", "shipped"), ("ORD-3", "shipped"), ("ORD-4", "delivered")]


@mcp.tool()
def list_orders(status: Literal["pending", "shipped", "delivered"]) -> str:
    """List order IDs that have the given status."""
    return ", ".join(order_id for order_id, s in ORDERS if s == status)


async def main():
    async with Client(mcp) as client:
        good = await client.call_tool("list_orders", {"status": "shipped"})
        print("shipped:", good.content[0].text)

        bad = await client.call_tool("list_orders", {"status": "Shipped"})
        print("is_error:", bad.is_error)
        print(bad.content[0].text.splitlines()[2].strip())


asyncio.run(main())
```

```text
shipped: ORD-2, ORD-3
is_error: True
Input should be 'pending', 'shipped' or 'delivered' [type=literal_error, input_value='Shipped', input_type=str]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production weather tool restricts its unit parameter to an enum of celsius and fahrenheit eliminating an entire category of malformed calls the AI model might otherwise generate with a free-form string.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example is a weather tool with a required city and an optional unit limited to two values. It uses Literal instead of a Python Enum class. Both produce an enum in the schema but an Enum class is moved into a separate $defs section with a $ref pointer while Literal keeps the allowed values inline where the model reads them.

```python
import asyncio
import json
from typing import Annotated, Literal

from pydantic import Field

from mcp import Client
from mcp.server.mcpserver import MCPServer

TEMPERATURES_C = {"pune": 31, "shimla": 12, "chennai": 34}

mcp = MCPServer("weather")


@mcp.tool()
def get_weather(
    city: Annotated[str, Field(description="Indian city name such as Pune")],
    unit: Annotated[Literal["celsius", "fahrenheit"], Field(description="Temperature unit")] = "celsius",
) -> str:
    """Get the current temperature for a city."""
    celsius = TEMPERATURES_C.get(city.lower())
    if celsius is None:
        return f"No data for {city}"
    value = celsius if unit == "celsius" else round(celsius * 9 / 5 + 32)
    return f"{city}: {value} degrees {unit}"


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print(json.dumps(tool.input_schema["properties"]["unit"]))
        print((await client.call_tool("get_weather", {"city": "Pune"})).content[0].text)
        print((await client.call_tool("get_weather", {"city": "Shimla", "unit": "fahrenheit"})).content[0].text)


asyncio.run(main())
```

```text
{"default": "celsius", "description": "Temperature unit", "enum": ["celsius", "fahrenheit"], "title": "Unit", "type": "string"}
Pune: 31 degrees celsius
Shimla: 54 degrees fahrenheit
```

### 7.2 Code explanation

- unit is a Literal so the schema lists exactly celsius and fahrenheit.
- The default of celsius makes unit optional so the first call can leave it out.
- Field(description=...) puts a description with an example next to each parameter in the schema.
- The tool handles an unknown city with a clear message. 12 degrees Celsius converts to 53.6 Fahrenheit which rounds to 54.

### 7.3 Best coding practices

- Use specific descriptive parameter names instead of value or data.
- Use Literal for parameters with a small fixed set of valid values.
- Give each parameter a description with an example of the expected format such as a date like 2026-03-15.
- Prefer flat parameters over deeply nested objects.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK version 2 (MCPServer) which turns Literal types into enum lists and Field settings into descriptions and limits.
- Pydantic for richer rules such as patterns and ranges.

### 8.2 Frameworks

Most frameworks pass parameter names and descriptions directly to the underlying LLM making their clarity directly consequential.

### 8.3 Tools

MCP Inspector displays a tool's full parameter list useful for reviewing naming and enum choices during development.

### 8.4 When to use each

Use an enum whenever a parameter has a small fixed set of valid values and a sensible default whenever a parameter has an obvious common case.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Well-designed parameters significantly improve how reliably an AI model calls a tool correctly.
- Enums eliminate an entire category of invalid values before they can even occur.

### 9.2 Drawbacks

- Overly restrictive enums can prevent legitimate values the original design did not anticipate.
- Poorly chosen defaults can mask cases where the AI model should have specified a value explicitly.

### 9.3 Trade-offs

Careful parameter design trades some upfront design effort for significantly more reliable correct tool calls in production.

### 9.4 Common mistakes

- Using vague generic parameter names that give the AI model no real guidance.
- Choosing a default value that silently produces incorrect behavior in an edge case.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses specific descriptive parameter names enums for fixed value sets and sensible defaults wherever a common case exists.

### 10.2 Optimization techniques

Review real AI model tool calls to identify parameters that frequently get misused refining their design based on that evidence.

### 10.3 Performance recommendations

Keep parameter validation lightweight since it runs on every single tool call before the actual logic executes.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's tool use documentation advises detailed tool and parameter descriptions as the most important factor in tool performance and gives examples of what each parameter means.

### 11.2 OpenAI

OpenAI's function calling guide recommends clear parameter descriptions and enums to make invalid states unrepresentable. Its strict mode makes the model's arguments follow the schema exactly.

### 11.3 Google

Gemini's function calling documentation recommends descriptive parameter names and descriptions and using enums when a parameter has a fixed set of values.

### 11.4 GitHub

GitHub's MCP server uses specific parameter names such as owner repo and issue_number and limits fields such as an issue's state to a fixed set of values.

### 11.5 Pydantic

Pydantic turns Python types and Field settings into JSON Schema. Literal becomes enum and ge or le become minimum and maximum so the schema and the validation always match.

### 11.6 Microsoft

Microsoft's Playwright MCP server uses specific parameter names for its browser tools such as the url for navigation and a target element for clicks.

### 11.7 Production architecture

A typical production team treats parameter design as an iterative process refining names types and defaults based on real observed tool calling behavior.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take a tool with vague parameter names and redesign it with specific names an enum and a sensible default.

### 12.2 Step-by-step implementation

1. Start with a tool using vague parameter names like value and mode.
2. Rename them to specific descriptive names based on what they actually represent.
3. Restrict any fixed-value parameter to an enum.
4. Add a sensible default for any parameter with an obvious common case.

### 12.3 Production-ready approach

A production-ready approach reviews parameter design against real AI model calling behavior refining names and defaults based on evidence rather than assumption.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the AI model consistently misusing a vaguely named parameter in a predictable fixable way.

### 13.2 Debugging techniques

When a tool is frequently called incorrectly review its parameter names and descriptions before assuming the problem lies elsewhere.

### 13.3 Monitoring

Track which specific parameters most often receive invalid or unexpected values a direct signal for where design needs improvement.

### 13.4 Logging

Log the exact arguments provided for every tool call making parameter design issues easy to spot over time.

### 13.5 Security

Validate every parameter value strictly on the server side never trusting the AI model to always generate perfectly valid input.

### 13.6 Cost optimization

Well-designed parameters reduce failed calls and retries directly reducing wasted processing and latency.

---

## 14. Summary

### 14.1 Key takeaways

- Specific parameter names are the single highest leverage improvement to tool design.
- Enums (Literal in Python) remove invalid values for parameters with a fixed set of options.
- Descriptions with examples tell the model the expected format.
- Sensible defaults make a tool easy to call in the common case.

### 14.2 Important points to remember

- The AI model has no source of truth about a parameter beyond its name type and description.
- Review real tool calling behavior to identify and fix poorly designed parameters.
- The next lesson covers tool results structuring what comes back after a call completes.

### 14.3 Quick revision

Good tool parameter design uses specific names and descriptions with examples. It adds enums for fixed value sets and sensible defaults for the common case. The model has no other source of truth about what a parameter means. The next lesson covers tool results which is what comes back after a call completes.

