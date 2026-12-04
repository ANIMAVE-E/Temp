# Tool Results

*AI Engineer › MCP › MCP Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-results

The previous lesson covered tool parameters which is the input side of a tool call. This lesson covers tool results. It shows how a tool structures what it sends back when it finishes.

![A tool executing producing a content array plus an isError flag returned to the AI model](../images/tool-results/1785826519250-402148410.png)

*A tool returns a content array plus an isError flag to the model.*

---

## 1. Introduction

### 1.1 What is it?

A tool result is what a tools/call request returns. It always has a content array of parts such as text or images. It can also have structuredContent (a JSON object that matches the tool's outputSchema) and an isError flag that marks a failed call.

### 1.2 Why does it exist?

Results give the model a consistent way to receive a tool's output whether that output is a short sentence an image a link to a large file or a typed JSON object that code can use directly.

### 1.3 Why should you learn it?

A well-structured result directly affects how well the AI model can interpret and use a tool's output in its response.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A lab report presenting results clearly with a summary a chart and raw data is far more useful than a single wall of unstructured text. A tool result gives an AI model this same kind of clear structured presentation of its output.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A data analysis tool that returns both a text summary and a chart image gives the AI model much richer material to build a helpful response from than plain text alone.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a structured result format tools would have no consistent way to return anything beyond plain text limiting what kinds of tools are practical to build.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| content | An array of content parts that make up the tool's output for the model |
| Content part | One piece of output. The types are text, image, audio, resource_link and resource (an embedded resource) |
| structuredContent | A JSON object with the result in machine readable form |
| outputSchema | An optional JSON Schema in the tool definition. When it is present the tool must return structuredContent that matches it |
| isError | Set to true when the tool failed. The error text is in content so the model can read it |

### 3.2 Fundamental principles

The content array can mix part types. text carries plain text. image and audio carry base64 data with a mimeType. resource_link points to a resource by URI so the client can read it later. resource embeds a resource's contents directly in the result.

![text image and resource as content part types](../images/tool-results/1785826521104-948296755.png)

*Text, image and resource are common content part types.*

### 3.3 Important components

- The content array as the output the model reads.
- Content part types for text images audio and resources.
- structuredContent and outputSchema for typed results that code can rely on.
- The isError flag as the signal that the tool failed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A tool finishes and builds its output as one or more content parts.
> - If the tool declares an outputSchema it also returns structuredContent that matches it. For older clients it repeats the same JSON as a text part.
> - isError is false on success. If the tool failed it is true and the error message is in content.
> - The result goes back through the client to the host and the model uses it to write its reply.

### 4.2 Internal processing

A single tool result can combine multiple content parts like a text summary a chart image and a linked resource all in one response.

![A tool result made up of a text summary a chart image and a linked resource](../images/tool-results/1785826522658-111306969.png)

*One result can hold a text summary, a chart image and a linked resource.*

### 4.3 Data flow

A result is either a success with isError false (or missing) or a tool failure with isError true. A tool failure is not a JSON-RPC error. The JSON-RPC error responses from Module 4 are for protocol problems such as an unknown method or a malformed request. A tool failure is returned inside a normal result so the model can read it and decide what to do next.

![isError false and isError true as the two possible result outcomes](../images/tool-results/1785826524137-525883365.png)

*isError false means success. isError true means the tool failed.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A tool result flows from the server through the client to the AI model that uses it directly to formulate its eventual response to the user.

![A server producing a tool result flowing through the client to the AI model that uses it to formulate a response](../images/tool-results/1785826525618-201838811.png)

*The result flows from the server through the client to the model.*

### 5.2 Component interaction

- The next lesson covers async tools which are tools that take a long time and report progress.
- This connects to error responses in Module 4 which cover protocol level errors as opposed to tool failures.
- It also connects to tool invocation earlier in this module which is the call that produces a result.

### 5.3 Scalability considerations

Keeping result content focused and appropriately sized avoids consuming excessive context space in the AI model's conversation.

### 5.4 Where it fits in production

Every production tool call produces a result following this exact structure whether the tool returns simple text or a rich multi-part response.

---

## 6. Examples

### 6.1 Beginner example

A tool that returns a plain string. The code uses version 2 of the official Python SDK (pip install mcp) with the server running in memory.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("greeter")


@mcp.tool()
def greet(name: str) -> str:
    """Greet a person by name."""
    return f"Namaste {name}"


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("greet", {"name": "Asha"})
        print("content:", result.content)
        print("structured:", result.structured_content)
        print("is_error:", result.is_error)


asyncio.run(main())
```

```text
content: [TextContent(type='text', text='Namaste Asha', annotations=None, meta=None)]
structured: {'result': 'Namaste Asha'}
is_error: False
```

The SDK wraps the string in one text part. Because the function has a return type it also builds an outputSchema and fills structuredContent with the value under the key result.

### 6.2 Intermediate example

A report tool that returns a short text summary and a resource_link to the full CSV. The model gets the summary right away and the client can fetch the large file only if it is needed.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp_types import ResourceLink, TextContent

mcp = MCPServer("reports")


@mcp.tool()
def monthly_report(month: str) -> list[TextContent | ResourceLink]:
    """Summarise a month's sales and link to the full report."""
    return [
        TextContent(type="text", text=f"{month}: 1,240 orders worth 18.6 lakh rupees"),
        ResourceLink(
            type="resource_link",
            uri=f"reports://{month}/full.csv",
            name=f"{month}-full-report",
            mime_type="text/csv",
        ),
    ]


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("monthly_report", {"month": "2026-03"})
        for part in result.content:
            if part.type == "text":
                print("text:", part.text)
            elif part.type == "resource_link":
                print("link:", part.uri, part.mime_type)


asyncio.run(main())
```

```text
text: 2026-03: 1,240 orders worth 18.6 lakh rupees
link: reports://2026-03/full.csv text/csv
```

Returning a link instead of the whole CSV keeps the model's context small. Images work the same way with an ImageContent part that carries base64 data and a mimeType.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production analytics tool returns a text summary alongside a generated chart image in the same result giving the AI model rich material to reference when responding to the user's question.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example returns a typed result. The return type is a Pydantic model so the SDK publishes an outputSchema and returns structuredContent plus the same JSON as text. When the month is unknown the tool raises ToolError and the call comes back with isError set.

```python
import asyncio
import json

from pydantic import BaseModel

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

SALES = {"2026-03": [1200, 860, 450], "2026-04": [990, 1310]}

mcp = MCPServer("analytics")


class SalesSummary(BaseModel):
    month: str
    orders: int
    total_rupees: int
    average_rupees: float


@mcp.tool()
def summarize_sales(month: str) -> SalesSummary:
    """Summarise sales for a month given as YYYY-MM."""
    amounts = SALES.get(month)
    if amounts is None:
        raise ToolError(f"No sales data for {month}. Known months: {', '.join(SALES)}")
    total = sum(amounts)
    return SalesSummary(month=month, orders=len(amounts), total_rupees=total, average_rupees=round(total / len(amounts), 2))


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
        print("outputSchema fields:", list(tool.output_schema["properties"]))

        ok = await client.call_tool("summarize_sales", {"month": "2026-03"})
        print("structuredContent:", json.dumps(ok.structured_content))
        print("text part:", ok.content[0].text.replace("\n", " "))

        bad = await client.call_tool("summarize_sales", {"month": "2025-12"})
        print("isError:", bad.is_error, "->", bad.content[0].text)


asyncio.run(main())
```

```text
outputSchema fields: ['month', 'orders', 'total_rupees', 'average_rupees']
structuredContent: {"month": "2026-03", "orders": 3, "total_rupees": 2510, "average_rupees": 836.67}
text part: {   "month": "2026-03",   "orders": 3,   "total_rupees": 2510,   "average_rupees": 836.67 }
isError: True -> Error executing tool summarize_sales: No sales data for 2025-12. Known months: 2026-03, 2026-04
```

### 7.2 Code explanation

- SalesSummary defines the output shape. The SDK turns it into the tool's outputSchema.
- structuredContent holds the typed object for code. The text part repeats it as JSON for clients that only read content.
- ToolError sends a readable message with isError true. The message lists the known months so the model can retry with a valid one.
- Any other exception would be treated as a crash and the model would see only a generic error message.

### 7.3 Best coding practices

- Return only what helps the model answer. Summarise large data and link to the rest with resource_link.
- Use a typed return value when other code will read the result so outputSchema and structuredContent are filled in.
- Raise ToolError with a helpful message for failures you expect so isError is set and the model can recover.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK version 2 which builds text parts and structuredContent from return values and turns ToolError into an isError result.
- The mcp_types package with TextContent ImageContent AudioContent and ResourceLink for building content parts by hand.

### 8.2 Frameworks

Agent frameworks parse tool results and present their content parts to the underlying LLM appropriately.

### 8.3 Tools

MCP Inspector displays a tool's full result structure including every content part during manual testing.

### 8.4 When to use each

Return a simple text result for straightforward tools and a multi-part result when a tool genuinely produces varied rich output.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Structured results let tools return rich varied output beyond plain text.
- A consistent result format lets any client interpret output from any tool predictably.

### 9.2 Drawbacks

- A large or unfocused result uses up context space.
- Not every client supports every content type. Some hosts ignore images audio or resource links.
- Some clients still read only content and ignore structuredContent so the text copy is still needed.

### 9.3 Trade-offs

Richer multi-part results trade some added complexity for significantly more useful material for the AI model to work with.

### 9.4 Common mistakes

- Returning a huge text dump when a short summary would serve the model just as well.
- Raising a plain exception for an expected failure so the model only sees a generic error.
- Treating a tool failure as a JSON-RPC protocol error which hides it from the model.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps result content focused and structures it specifically to help the AI model formulate a good response.

### 10.2 Optimization techniques

Prefer a concise well-structured summary over dumping large amounts of raw unfiltered data into a result.

### 10.3 Performance recommendations

Keep result assembly fast since it happens on the critical path right before the AI model can proceed with its response.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude's API returns tool output to the model as tool_result blocks that can hold text or images and can be marked is_error. MCP results map onto this directly.

### 11.2 OpenAI

OpenAI's Responses API includes the output of each remote MCP tool call in an mcp_call item. Its structured outputs feature makes model replies follow a JSON Schema much like outputSchema does for tools.

### 11.3 MCP specification

The 2025-06-18 version of the MCP specification added structuredContent, outputSchema and resource links to tool results. Later versions keep them.

### 11.4 GitHub

GitHub's MCP server returns issues and pull requests as JSON text so the model gets field names it can reason about instead of loose prose.

### 11.5 Microsoft

Microsoft's Playwright MCP server returns page snapshots as text and can return screenshots as image content.

### 11.6 MCP Inspector

MCP Inspector shows the full result of a tool call including each content part structuredContent and isError so you can check exactly what the model will see.

### 11.7 Production architecture

A typical production tool returns a focused well-structured result using multiple content parts specifically when they genuinely add value.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool that returns a multi-part result combining a text summary and a resource link.

### 12.2 Step-by-step implementation

1. Build a tool that computes a short text summary of some data.
2. Add a resource_link to the full data in the same result.
3. Give the tool a typed return value and check that outputSchema and structuredContent appear.
4. Raise ToolError for a bad input and confirm the result has isError true with your message.

### 12.3 Production-ready approach

A production-ready approach structures every result deliberately including exactly the content parts that genuinely help the AI model and nothing more.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is returning an unstructured overly long text blob instead of a focused well-organized result.

### 13.2 Debugging techniques

When an AI model seems to misinterpret a tool's output review the exact structure and content of the result it actually received.

### 13.3 Monitoring

Track average result size per tool useful for identifying ones that may be returning unnecessarily verbose output.

### 13.4 Logging

Log the full result structure for every tool call making it easy to review exactly what the AI model received.

### 13.5 Security

Avoid including sensitive internal data in a result's content since it becomes part of the AI model's visible context.

### 13.6 Cost optimization

Focused appropriately sized results reduce the context space consumed directly lowering processing cost for the AI model.

---

## 14. Summary

### 14.1 Key takeaways

- A tool result has a content array and may have structuredContent and isError.
- Content parts can be text images audio resource links or embedded resources.
- outputSchema with structuredContent gives code a typed result.
- Tool failures are results with isError true and not JSON-RPC errors.

### 14.2 Important points to remember

- Keep results focused and link to large data instead of pasting it.
- Raise ToolError for expected failures so the model sees a helpful message.
- The next lesson covers async tools which are long running tools that report progress.

### 14.3 Quick revision

A tool result has a content array that can hold text images or resource links. It may add structuredContent that matches an outputSchema and an isError flag for failures. The next lesson covers async tools which are long running tools that report progress.

