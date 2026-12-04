# Reading Resources

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/reading-resources

The previous lesson covered resource discovery learning what is available. This lesson covers reading resources the actual operation that retrieves a specific resource's content once its URI is known.

![A client sending a resources read request with a uri to a server and the server returning content](../images/reading-resources/1785825598539-305512086.png)

*The client sends resources/read with a URI and the server returns the content.*

---

## 1. Introduction

### 1.1 What is it?

Reading a resource means sending a resources/read request with one URI and getting back its content. The URI can come from resources/list or be a concrete URI built from a template. The result holds a contents array and each item is either text content or binary content.

### 1.2 Why does it exist?

Reading exists as the final step that turns a discovered resource reference into real usable content the host can attach as context.

### 1.3 Why should you learn it?

Reading is the operation that actually delivers value from a resource making it essential to understand its exact structure and behavior.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Knowing a book's catalog number is only useful once you actually retrieve the book from the shelf and open it. Reading a resource is exactly this retrieval step turning a known URI into actual usable content.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A host that has discovered a file resource still needs its actual content before it can be useful to an AI model and the read operation is exactly what delivers that content.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Discovery alone only provides metadata names and URIs so reading is the necessary next step to actually get useful content.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| resources/read | The request used to fetch the content of one resource by URI |
| contents | The array in the result. It usually has one item but may have several for example when a URI stands for a folder |
| Text content | An item with a text field plus uri and mimeType |
| Blob content | An item with a blob field holding base64 encoded bytes plus uri and mimeType |
| Resource not found | The error a server returns for a URI it does not know |

### 3.2 Fundamental principles

Each item in the contents array carries its own uri and mimeType plus either a text field or a blob field. Never assume text. Check which field is present or check the MIME type before using the content.

![A read response made up of URI MIME type and text or binary content](../images/reading-resources/1785825600472-434029319.png)

*A read result has a URI a MIME type and text or binary content.*

### 3.3 Important components

- The resources/read method covered in this lesson as the request used to retrieve content.
- Text versus binary content covered here as the two content representations a read can return.
- Multi-resource reading covered here as reading several resources together for one task.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host decides a specific previously discovered resource is relevant.
> - The client sends a resources/read request with that resource's exact URI.
> - The server locates the matching resource and returns its current content.
> - The host attaches this content as context ready for the AI model's next turn.

### 4.2 Internal processing

A read response can carry either text content or binary content depending on what kind of data the resource actually represents.

![Text content and binary content as the two read response content types](../images/reading-resources/1785825601949-286559034.png)

*Text content and binary content are the two kinds of read result.*

### 4.3 Data flow

A host commonly reads several resources at once combining their content into one unified context set for the AI model.

![A host reading several resources and combining them into one context set](../images/reading-resources/1785825603486-630055490.png)

*A host often reads several resources and combines them into one context.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A read request flows from host through client to a server's resource handler that returns content that gets attached back on the host side.

![A host connecting through a client to a server resource handler with content returned and attached](../images/reading-resources/1785825606067-653343595.png)

*The full path of a read from host to server and back.*

### 5.2 Component interaction

- The next lesson covers resource pagination which splits very large resources/list responses into pages.
- Resource discovery covered in the previous lesson provides the URIs a read needs.
- Read content becomes model context. Module 9 on context management covers how that context is kept and shared through a session.

### 5.3 Scalability considerations

Reading many large resources at once can consume significant context space so a host needs to balance thoroughness against context limits.

### 5.4 Where it fits in production

Every production MCP host performs resource reads whenever it decides a piece of discovered data is relevant to the current task.

---

## 6. Examples

### 6.1 Beginner example

A client reading one text resource and printing every field of each content item.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("docs")


@mcp.resource("docs://readme", mime_type="text/markdown")
def readme() -> str:
    return "# Chai Corner POS\nRun `pos start` to open the billing screen."


async def main():
    async with Client(mcp) as client:
        result = await client.read_resource("docs://readme")
        for content in result.contents:
            print("uri:", content.uri)
            print("mime type:", content.mime_type)
            print("text:", content.text)


asyncio.run(main())
```

```text
uri: docs://readme
mime type: text/markdown
text: # Chai Corner POS
Run `pos start` to open the billing screen.
```

In SDK 2 the Python attribute is mime_type. On the wire the JSON field is called mimeType.

### 6.2 Intermediate example

Binary resources such as images or PDFs come back in a blob field as base64 text. The client must decode it before using the bytes.

```python
import asyncio
import base64
import tempfile
from pathlib import Path

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("assets")

PNG_HEADER = b"\x89PNG\r\n\x1a\n"


@mcp.resource("assets://logo.png", mime_type="image/png")
def logo() -> bytes:
    return PNG_HEADER + bytes(24)


async def main():
    async with Client(mcp) as client:
        result = await client.read_resource("assets://logo.png")
        item = result.contents[0]
        print("mime type:", item.mime_type)
        print("has text field:", hasattr(item, "text"))
        print("blob starts:", item.blob[:16])

        raw = base64.b64decode(item.blob)
        print("decoded bytes:", len(raw), "| looks like PNG:", raw.startswith(PNG_HEADER))

        out = Path(tempfile.mkdtemp()) / "logo.png"
        out.write_bytes(raw)
        print("saved:", out.name, out.stat().st_size, "bytes")


asyncio.run(main())
```

```text
mime type: image/png
has text field: False
blob starts: iVBORw0KGgoAAAAA
decoded bytes: 32 | looks like PNG: True
saved: logo.png 32 bytes
```

The blob item has no text attribute at all so code that blindly reads .text would crash. Decoding gave back the exact bytes the server returned.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant reads the currently open file's resource content every time the user asks a question ensuring the AI model always has the file's latest content available as context.

---

## 7. Code Implementation

### 7.1 Complete implementation

A complete reader that a host could use to build context. It reads several resources at the same time handles text and binary content differently caps very long text and turns read errors into a clear note instead of crashing the whole turn.

```python
import asyncio
import base64

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.shared.exceptions import MCPError
from mcp.types import BlobResourceContents, TextResourceContents

mcp = MCPServer("clinic")


@mcp.resource("clinic://patients/p7/summary", mime_type="text/markdown")
def summary() -> str:
    return "Patient p7: type 2 diabetes. On metformin 500 mg twice daily."


@mcp.resource("clinic://patients/p7/allergies", mime_type="application/json")
def allergies() -> str:
    return '{"allergies": ["penicillin"]}'


@mcp.resource("clinic://patients/p7/xray.png", mime_type="image/png")
def xray() -> bytes:
    return b"\x89PNG\r\n\x1a\n" + bytes(200)


MAX_TEXT_CHARS = 2000


async def read_one(client: Client, uri: str) -> str:
    """Read one resource and turn it into a labelled block for the prompt."""
    try:
        result = await client.read_resource(uri)
    except MCPError as e:
        return f"[{uri}] could not be read: {e.error.message} (code {e.error.code})"

    parts = []
    for item in result.contents:
        if isinstance(item, TextResourceContents):
            text = item.text[:MAX_TEXT_CHARS]
            parts.append(f"[{item.uri} | {item.mime_type}]\n{text}")
        elif isinstance(item, BlobResourceContents):
            size = len(base64.b64decode(item.blob))
            parts.append(f"[{item.uri} | {item.mime_type}] binary, {size} bytes, not sent as text")
    return "\n".join(parts)


async def main():
    uris = [
        "clinic://patients/p7/summary",
        "clinic://patients/p7/allergies",
        "clinic://patients/p7/xray.png",
        "clinic://patients/p7/prescriptions",
    ]
    async with Client(mcp) as client:
        blocks = await asyncio.gather(*(read_one(client, uri) for uri in uris))
    print("\n\n".join(blocks))


if __name__ == "__main__":
    asyncio.run(main())
```

```text
[clinic://patients/p7/summary | text/markdown]
Patient p7: type 2 diabetes. On metformin 500 mg twice daily.

[clinic://patients/p7/allergies | application/json]
{"allergies": ["penicillin"]}

[clinic://patients/p7/xray.png | image/png] binary, 208 bytes, not sent as text

[clinic://patients/p7/prescriptions] could not be read: Unknown resource: clinic://patients/p7/prescriptions (code -32602)
```

### 7.2 Code explanation

- asyncio.gather sends the four reads concurrently so the slowest read sets the total time rather than the sum of all four.
- isinstance checks on TextResourceContents and BlobResourceContents decide how each item is handled.
- Binary content is not pasted into the prompt as base64. The reader only notes its size. A host that supports images would pass it to the model as an image instead.
- MCPError carries the JSON-RPC error. Here the Python SDK returned code -32602 Invalid params for the unknown URI. Earlier versions of the specification suggested -32002 for resource not found so handle any error code rather than one fixed number.
- MAX_TEXT_CHARS stops one huge resource from filling the whole context window.

### 7.3 Best coding practices

- Check whether an item has text or blob before using it.
- Handle read errors per resource so one missing URI does not fail the whole request.
- Cap the size of text you add to the prompt.
- Read only resources that are relevant to the current task.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official Python SDK where Client.read_resource(uri) returns a result with a contents list of TextResourceContents or BlobResourceContents.
- The official TypeScript SDK whose Client has readResource({ uri }).
- Python's base64 module for decoding blob content.

### 8.2 Frameworks

Hosts usually read a resource when the user attaches it. Some hosts read it again when the server sends a resource updated notification. Agent frameworks generally leave the choice of which resources to read to your code.

### 8.3 Tools

MCP Inspector lets you manually read any discovered resource and view its returned content directly.

### 8.4 When to use each

Read a resource whenever its discovered metadata suggests it is relevant to the current task avoiding reading everything indiscriminately.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reading delivers actual usable content from a resource previously known only by its metadata.
- Supporting both text and binary content lets resources represent a wide variety of real data.

### 9.2 Drawbacks

- Reading many or very large resources can consume significant context space.
- Binary content requires additional handling like base64 decoding compared to simple text.

### 9.3 Trade-offs

Reading more resources gives an AI model richer context at the cost of consuming more of its available context window.

### 9.4 Common mistakes

- Reading a resource without first checking its MIME type mishandling binary content as if it were text.
- Reading every discovered resource indiscriminately instead of selecting only the relevant ones.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks MIME type before processing read content handling text and binary data appropriately for each.

### 10.2 Optimization techniques

Read only resources genuinely relevant to the current task keeping attached context focused and useful.

### 10.3 Performance recommendations

Keep resource read operations fast on the server side since the host and ultimately the user waits on this before proceeding.

---

## 11. Real Company Usage

### 11.1 Claude Desktop

When a user attaches a resource from a connected server Claude Desktop sends resources/read and adds the returned content to the conversation.

### 11.2 VS Code

VS Code reads an MCP resource when you add it as chat context and includes the content in the request to the model.

### 11.3 GitHub MCP server

Reading a repository contents URI from GitHub's official MCP server returns the file text or for binary files base64 blob content.

### 11.4 Everything reference server

The Everything test server returns plain text for some sample resources and base64 blobs for others which makes it a good target for testing that a reader handles both.

### 11.5 MCP Inspector

MCP Inspector shows the raw JSON of a read result so you can see the contents array and check the mimeType text and blob fields.

### 11.6 Production architecture

A typical production host reads only the resources it determines are relevant keeping context focused and the AI model's reasoning grounded.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server exposing both a text and a binary resource and a client that correctly reads and handles each.

### 12.2 Step-by-step implementation

1. Define a text resource and a binary resource like an image on the server.
2. Write a client that reads both and checks their MIME types.
3. Print the text resource's content directly.
4. Decode and save the binary resource's content to confirm it was handled correctly.

### 12.3 Production-ready approach

A production-ready approach always checks MIME type before processing content and reads only what is genuinely relevant to the current task.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is reading .text on every content item. It works until the first image or PDF arrives and then crashes with an AttributeError. Another is letting one failed read raise out of a gather call so a single missing resource drops all the others.

### 13.2 Debugging techniques

When resource content looks corrupted check whether the client correctly handled its MIME type text versus binary.

### 13.3 Monitoring

Track read latency and content size per resource useful for spotting unexpectedly slow or oversized resources.

### 13.4 Logging

Log every resource read including its URI and content size making it easier to audit exactly what context an AI model received.

### 13.5 Security

Validate that a requested URI is actually one the client is authorized to read covered further in resource security later in this module.

### 13.6 Cost optimization

Read only relevant resources and avoid re-reading unchanged content unnecessarily reducing wasted context space and processing.

---

## 14. Summary

### 14.1 Key takeaways

- Reading a resource retrieves its actual content using a specific URI.
- A read response includes the URI MIME type and text or binary content.
- A host should read only resources genuinely relevant to the current task.

### 14.2 Important points to remember

- Always check MIME type before assuming content is plain text.
- Reading many or large resources consumes context space so selectivity matters.
- The next lesson covers resource pagination handling very large resource sets.

### 14.3 Quick revision

Reading a resource retrieves its actual text or binary content by URI turning discovered metadata into usable context for the AI model. The next lesson covers resource pagination handling very large resource sets that a single discovery response cannot fully cover.

