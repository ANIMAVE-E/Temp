# Resource Consumption

*AI Engineer › MCP › Building MCP Clients* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resource-consumption

The previous lesson covered session creation. This lesson covers resource consumption specifically examining exactly how a client implementation discovers selects and reads resources to actually use.

![A client discovering selecting relevant items reading and attaching content as context](../images/resource-consumption/1785829763784-157395890.png)

*This is exactly the resource consumption workflow this lesson covers: turning discovered resources into content actually used as context.*

---

## 1. Introduction

### 1.1 What is it?

Resource consumption is the client-side process of discovering available resources selecting the relevant ones reading their content and attaching that content as context.

### 1.2 Why does it exist?

This practical workflow turns the resource concepts from Module 6 into client code. In MCP resources are application controlled. The host application decides which resources to read and attach while tools are model controlled and the model decides when to call them. So the selection logic in this lesson lives in your client code.

### 1.3 Why should you learn it?

Correctly consuming resources including handling different content types is essential for building a client that gives the AI model genuinely useful context.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A researcher browsing a library catalog selecting relevant books and actually reading them is a very different task than simply knowing the catalog exists. Resource consumption is this same practical process of selecting and actually reading not just discovering.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A client that discovers a hundred available resources but attaches all of them indiscriminately would waste enormous context space most of it irrelevant to the current task.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The selective attachment principle first covered back in Module 2 needs a concrete implementation strategy that is exactly what this lesson provides.

---

## 3. Core Concepts

### 3.1 Key terminology

| Step | What Happens |
|---|---|
| Discovery | resources/list returns the concrete resources and resources/templates/list returns URI templates such as orders://{order_id} |
| Selection | Filtering the discovered list down to resources that matter for the current task using name and description and MIME type and annotations |
| Reading | resources/read returns a contents list where each item has either text or a base64 blob |
| Attachment | Wrapping the text with its URI and adding it to the context sent to the model |
| Subscription | resources/subscribe asks the server to send notifications/resources/updated when a resource changes |

### 3.2 Fundamental principles

Out of every discovered resource a client should filter by relevance ensuring only genuinely relevant ones actually get read and attached as context.

![Discovered resources filtered by relevance with only relevant ones getting read](../images/resource-consumption/1785829766068-427082774.png)

*This filtering step is exactly what implements the selective attachment principle first covered back in the resources lesson in Module 2.*

### 3.3 Important components

- Selection logic covered in this lesson as filtering discovered resources by relevance.
- Content handling covered here as correctly processing text or binary results.
- Context attachment covered here as the final step making content available to the AI model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client discovers every resource a connected server currently exposes.
> - It applies selection logic filtering down to resources genuinely relevant to the current task.
> - It reads the content of each selected resource checking its MIME type appropriately.
> - It attaches this content to the assembled context sent to the AI model.

### 4.2 Internal processing

Each item in a read result is either a text content with a text field or a blob content with a base64 encoded blob field. Both carry the uri and usually a mimeType. Text can go straight into the prompt. Binary content needs decoding and is passed on only if the model accepts that type such as an image. Otherwise it is skipped or described.

![Checking MIME type parsing text or decoding binary and attaching to context as content handling steps](../images/resource-consumption/1785829769169-182074120.png)

*These are exactly the practical steps needed to correctly consume a resource building directly on the reading resources lesson in Module 6.*

### 4.3 Data flow

On the client side calling read_resource sends a resources/read request with the URI. The server returns the contents for that URI. A templated resource is read the same way once the client fills the template variables such as orders://A101. Servers can also attach annotations such as audience and priority to a resource which a client can use when deciding what to include.

![A client calling read_resource the server returning content by MIME type](../images/resource-consumption/1785829770983-861988499.png)

*This client-side call is exactly the practical implementation of the resources/read operation first covered back in Module 6.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host attaches consumed resource content directly to the context sent to the AI model tying resource consumption to the broader context management concepts covered in Module 9.

![A host connecting through a client to a server with content attached to the AI model context](../images/resource-consumption/1785829772829-21420713.png)

*This end-to-end view is exactly how resource consumption fits within the broader context management architecture covered in Module 9.*

### 5.2 Component interaction

- The next lesson covers prompt usage examining how to trigger prompts from a client.
- This connects directly to every lesson in Module 6 MCP Resources that this lesson turns into practical client implementation.
- It also connects to memory management covered in Module 9 that governs how much consumed resource content a client can reasonably keep.

### 5.3 Scalability considerations

Careful selection logic becomes increasingly important as a connected server exposes a growing number of resources avoiding excessive context consumption.

### 5.4 Where it fits in production

Every production client relies on deliberate resource consumption logic to keep the AI model's context focused and useful.

---

## 6. Examples

### 6.1 Beginner example

A server that exposes a few documents and a client that lists them and reads one. Save the server as server.py. Later examples reuse it.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("shop-docs")


@mcp.resource("docs://readme", name="readme", description="How the shop API works", mime_type="text/markdown")
def readme() -> str:
    return "# Shop API\nOrders move from placed to packed to shipped."


@mcp.resource("docs://refund-policy", name="refund-policy", description="Refund rules", mime_type="text/plain")
def refund_policy() -> str:
    return "Refunds are allowed within 7 days of delivery."


@mcp.resource("docs://holiday-list", name="holiday-list", description="Office holidays", mime_type="text/plain")
def holiday_list() -> str:
    return "Diwali, Holi, Pongal, Eid"


@mcp.resource("images://logo", name="logo", description="Shop logo", mime_type="image/png")
def logo() -> bytes:
    return bytes.fromhex("89504e470d0a1a0a")


@mcp.resource("orders://{order_id}", name="order", description="One order by id", mime_type="application/json")
def order(order_id: str) -> str:
    return f'{{"id": "{order_id}", "status": "packed"}}'


if __name__ == "__main__":
    mcp.run()
```

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


async def main():
    params = StdioServerParameters(command=sys.executable, args=["server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            listing = await session.list_resources()
            for r in listing.resources:
                print(f"{r.uri}  {r.mime_type}  {r.description}")
            result = await session.read_resource("docs://readme")
            print("---")
            print(result.contents[0].text)


asyncio.run(main())
```

Output:

```text
docs://readme  text/markdown  How the shop API works
docs://refund-policy  text/plain  Refund rules
docs://holiday-list  text/plain  Office holidays
images://logo  image/png  Shop logo
---
# Shop API
Orders move from placed to packed to shipped.
```

The order resource does not appear in this list because it is a template. Templates are listed separately.

### 6.2 Intermediate example

A client that discovers the URI template and fills it with an order id and reads a binary resource. The describe function shows how to tell text content from blob content.

```python
import asyncio
import base64
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client
from mcp.types import BlobResourceContents, TextResourceContents


def describe(content) -> str:
    if isinstance(content, TextResourceContents):
        return f"text ({content.mime_type}): {content.text}"
    if isinstance(content, BlobResourceContents):
        raw = base64.b64decode(content.blob)
        return f"binary ({content.mime_type}): {len(raw)} bytes, starts with {raw[:4]!r}"
    return "unknown content type"


async def main():
    params = StdioServerParameters(command=sys.executable, args=["server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            templates = await session.list_resource_templates()
            for t in templates.resource_templates:
                print("template:", t.uri_template)
            for uri in ["orders://A101", "images://logo"]:
                result = await session.read_resource(uri)
                print(uri, "->", describe(result.contents[0]))


asyncio.run(main())
```

Output:

```text
template: orders://{order_id}
orders://A101 -> text (application/json): {"id": "A101", "status": "packed"}
images://logo -> binary (image/png): 8 bytes, starts with b'\x89PNG'
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production coding assistant discovers dozens of file resources but selectively reads only the currently open file and its direct imports avoiding attaching irrelevant files as unnecessary context.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete consumption step that a host could run before each model call. It selects resources by keyword and MIME type and reads them concurrently and wraps each one with its URI. It also stops adding content once a size budget is reached.

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client
from mcp.types import TextResourceContents

MAX_CONTEXT_CHARS = 2000


def is_relevant(resource, keywords: list[str]) -> bool:
    haystack = f"{resource.name} {resource.description or ''}".lower()
    return any(word in haystack for word in keywords)


async def read_text(session: ClientSession, uri: str) -> str:
    result = await session.read_resource(uri)
    parts = [c.text for c in result.contents if isinstance(c, TextResourceContents)]
    return "\n".join(parts)


async def build_context(session: ClientSession, keywords: list[str]) -> str:
    listing = await session.list_resources()
    selected = [
        r for r in listing.resources
        if is_relevant(r, keywords) and (r.mime_type or "").startswith("text/")
    ]
    print("selected:", [r.name for r in selected], "of", len(listing.resources))

    texts = await asyncio.gather(*(read_text(session, str(r.uri)) for r in selected))

    blocks, used = [], 0
    for resource, text in zip(selected, texts):
        block = f'<resource uri="{resource.uri}">\n{text}\n</resource>'
        if used + len(block) > MAX_CONTEXT_CHARS:
            print("skipped for size:", resource.name)
            continue
        blocks.append(block)
        used += len(block)
    return "\n".join(blocks)


async def main():
    params = StdioServerParameters(command=sys.executable, args=["server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            context = await build_context(session, ["refund", "api"])
            print(context)


asyncio.run(main())
```

Output with the server from section 6.1:

```text
selected: ['readme', 'refund-policy'] of 4
<resource uri="docs://readme">
# Shop API
Orders move from placed to packed to shipped.
</resource>
<resource uri="docs://refund-policy">
Refunds are allowed within 7 days of delivery.
</resource>
```

### 7.2 Code explanation

- list_resources performs discovery and returns every concrete resource the server exposes.
- is_relevant checks the name and the description. The MIME check keeps the binary logo out of a text prompt.
- asyncio.gather sends the reads at the same time over the one session. This is safe because the session matches each response to its request id.
- read_text keeps only the text contents. Attaching the raw result objects would give the model Python object text instead of the document.
- Each block carries its URI so the model and your logs can tell where every fact came from. The size budget stops a large resource from filling the context window.

### 7.3 Best coding practices

- Select before you read and never attach every discovered resource by default.
- Check whether each content item is text or blob before using it.
- Wrap attached content with its source URI so answers can cite it and logs can be audited.
- Put a size budget on attached resources and summarise or skip anything that does not fit.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs with list_resources and list_resource_templates and read_resource and subscribe_resource on the session.
- Python's base64 module for decoding blob contents.
- Token counters such as tiktoken when the size budget must be measured in tokens instead of characters.

### 8.2 Frameworks

Agent frameworks commonly automate resource selection based on the current conversation or task context.

### 8.3 Tools

MCP Inspector lets you manually browse select and read resources during development to verify correct consumption.

### 8.4 When to use each

Implement custom selection logic when the relevance criteria are specific to your application and rely on framework defaults otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Deliberate resource consumption keeps the AI model's context focused and genuinely useful.
- Correct content handling ensures both text and binary resources are used appropriately.

### 9.2 Drawbacks

- Poorly designed selection logic can miss genuinely relevant resources or include irrelevant ones.
- Reading many resources adds latency before the AI model can actually respond.

### 9.3 Trade-offs

More thorough resource consumption gives richer context at the cost of added latency and context space.

### 9.4 Common mistakes

- Attaching every discovered resource indiscriminately instead of applying deliberate selection logic.
- Failing to check MIME type before processing content mishandling binary data as text.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice applies deliberate task-aware selection logic before reading and attaching any resource.

### 10.2 Optimization techniques

Read resources concurrently when selecting multiple relevant ones rather than sequentially waiting for each one.

### 10.3 Performance recommendations

Cache resource content and refresh it when the server sends notifications/resources/updated for a subscribed resource or notifications/resources/list_changed for the list. This avoids reading the same document again on every turn.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code lets users pull an MCP resource into a prompt with an @ mention of the server and the resource URI. The user picks the resource and the client reads it and attaches it. This is the application controlled model in practice.

### 11.2 Microsoft

VS Code lets users add resources from connected MCP servers to a chat as context through its context picker. Again the person chooses what to attach instead of the model.

### 11.3 MCP specification

The specification lists text and blob as the two content forms for a resource and defines subscriptions and list change notifications. Every compliant client has to handle both forms.

### 11.4 Production architecture

A typical production client lets the user or the application pick resources and applies a size budget. It caches content until the server signals a change and logs which URIs were attached to each request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that discovers selects and reads only relevant resources based on a keyword filter.

### 12.2 Step-by-step implementation

1. Build a server exposing several resources with varied names.
2. Write a client that discovers all of them.
3. Filter this list down to only resources matching a specific keyword.
4. Read and print the content of only the filtered relevant resources.

### 12.3 Production-ready approach

A production-ready approach applies deliberate task-aware selection logic consistently never attaching every discovered resource by default.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is attaching every discovered resource indiscriminately quickly consuming excessive context space.

### 13.2 Debugging techniques

When context seems bloated with irrelevant information review whether resource selection logic is actually filtering effectively.

### 13.3 Monitoring

Track how many resources get discovered versus actually selected and read useful for tuning selection logic.

### 13.4 Logging

Log which resources get selected and read for a given task making context composition easy to audit.

### 13.5 Security

Apply the resource security practices covered in Module 6 when consuming resources especially for sensitive data.

### 13.6 Cost optimization

Deliberate selection logic directly reduces token usage by keeping attached context focused and relevant.

---

## 14. Summary

### 14.1 Key takeaways

- Resource consumption discovers selects reads and attaches resource content as context.
- Deliberate selection logic keeps context focused on genuinely relevant resources.
- Correct content handling requires checking MIME type before processing text or binary data.

### 14.2 Important points to remember

- Never attach every discovered resource indiscriminately.
- Read resources concurrently when selecting multiple relevant ones.
- The next lesson covers prompt usage triggering prompts from a client.

### 14.3 Quick revision

Resource consumption discovers selects using deliberate relevance logic reads and attaches resource content as context keeping the AI model's context focused and useful. The next lesson covers prompt usage triggering prompts from a client.

