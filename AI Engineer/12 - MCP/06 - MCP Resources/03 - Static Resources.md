# Static Resources

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/static-resources

The previous lesson covered resource URIs the identifier scheme. This lesson covers static resources specifically the simplest kind of resource whose content stays fixed and rarely changes.

![A config://version resource with fixed content that rarely changes](../images/static-resources/1785825815787-215481282.png)

*config://version is a typical static resource.*

---

## 1. Introduction

### 1.1 What is it?

A static resource is one whose content is fixed. It is set once usually when the server starts and every read returns exactly the same bytes until the server is updated.

Be careful with one naming clash. The Python SDK documentation also uses static resource to mean a resource with a fixed URI as opposed to a template with placeholders. That is about the URI and not about the content. A fixed URI resource can still compute fresh content on every read. In this lesson static means fixed content.

### 1.2 Why does it exist?

Static resources exist for genuinely unchanging or rarely changing data like a version number or license text where recomputing the content on every read would be unnecessary.

### 1.3 Why should you learn it?

Recognizing when a resource is genuinely static helps you implement it more simply and efficiently than a dynamic resource would require.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A printed book's text never changes once it is published unlike a live news website that updates constantly. A static resource works like the printed book holding fixed content that does not change between reads.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Recomputing a server's version number or license text on every single read would be unnecessary work for data that never actually changes during the server's lifetime.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Distinguishing static from dynamic resources covered in the next lesson helps you choose the simplest most efficient implementation for each specific piece of data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Static resource | A resource whose content is fixed and rarely changes |
| Dynamic resource | A resource whose content is computed fresh on each read covered next |
| Fixed content | Data set once typically at server startup or build time |

### 3.2 Fundamental principles

A static resource has its content fixed at registration while a dynamic resource covered in the next lesson computes its content fresh on each read.

![A static resource with content fixed at registration compared with a dynamic resource with content computed on each read](../images/static-resources/1785824974979-647694669.png)

*Static content is fixed at registration. Dynamic content is computed on each read.*

### 3.3 Important components

- Fixed content covered in this lesson as the defining property of a static resource.
- Common static resource examples covered here as real practical use cases.
- The registration process covered here as when a static resource's content actually gets set.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The server loads or defines the content once at startup and registers it under a URI.
> - A client discovers the resource through a resources/list request.
> - Every resources/read for that URI returns exactly the same content.
> - The content changes only when the server is redeployed or restarted with new data.

### 4.2 Internal processing

Common static resource examples include an application version number license text and fixed configuration defaults.

![App version license text and fixed config defaults as static resource examples](../images/static-resources/1785824976590-929687340.png)

*Version numbers license text and default settings are common static resources.*

### 4.3 Data flow

A static resource's content is set once typically at server startup and every subsequent read returns that exact same content.

![Server startup setting static content once resulting in the same content every read](../images/static-resources/1785824978057-972616636.png)

*The content is set once at startup and every read returns the same value.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In the overall host client server architecture a static resource sits on the server returning the exact same content to every client that reads it.

![A host connecting through a client to a server exposing a static resource that returns the same content every time](../images/static-resources/1785824980355-247126480.png)

*A static resource returns the same content to every client.*

### 5.2 Component interaction

- The next lesson covers dynamic resources whose content is computed on each read in direct contrast with this lesson.
- Static content is naturally safe to cache on the client since it does not change between reads.
- Resource templates later in this module generate a family of related URIs whose content can be fixed or computed.

### 5.3 Scalability considerations

Static resources scale extremely well since serving the same fixed content repeatedly requires no meaningful additional computation per read.

### 5.4 Where it fits in production

Production servers commonly use static resources for version information licensing and other genuinely unchanging reference data.

---

## 6. Examples

### 6.1 Beginner example

The simplest static resource returns a constant. Reading it three times gives the same value every time.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

VERSION = "2.4.1"

mcp = MCPServer("info-server")


@mcp.resource("info://version")
def get_version() -> str:
    """The server's current version number"""
    return VERSION


async def main():
    async with Client(mcp) as client:
        for attempt in range(3):
            result = await client.read_resource("info://version")
            print(f"read {attempt + 1}: {result.contents[0].text}")


asyncio.run(main())
```

```text
read 1: 2.4.1
read 2: 2.4.1
read 3: 2.4.1
```

The decorated function still runs on every read. It is static only because it returns the same constant each time.

### 6.2 Intermediate example

Static content often comes from a file. There are two ways to expose it and they behave differently. TextResource stores the text in memory at startup. FileResource stores only the path and reads the file on every request. The demo changes the file after the server has started.

```python
import asyncio
import tempfile
from pathlib import Path

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.resources import FileResource, TextResource

folder = Path(tempfile.mkdtemp())
policy_file = folder / "refund-policy.md"
policy_file.write_text("Refunds within 7 days of delivery.")

mcp = MCPServer("policy-server")

mcp.add_resource(
    TextResource(
        uri="policy://refunds/snapshot",
        name="refund-policy-snapshot",
        text=policy_file.read_text(),
        mime_type="text/markdown",
    )
)
mcp.add_resource(
    FileResource(
        uri="policy://refunds/file",
        name="refund-policy-file",
        path=policy_file,
        mime_type="text/markdown",
    )
)


async def main():
    async with Client(mcp) as client:
        policy_file.write_text("Refunds within 10 days of delivery.")
        for uri in ["policy://refunds/snapshot", "policy://refunds/file"]:
            result = await client.read_resource(uri)
            print(f"{uri}: {result.contents[0].text}")


asyncio.run(main())
```

```text
policy://refunds/snapshot: Refunds within 7 days of delivery.
policy://refunds/file: Refunds within 10 days of delivery.
```

The snapshot still says 7 days because its text was captured at startup. The FileResource picked up the edit. Choose TextResource when the data must stay frozen for the life of the process and FileResource when edits on disk should show up without a restart. Note that FileResource needs an absolute path.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production API server exposes its current version and supported feature list as a static resource giving any connecting client a reliable unchanging reference without needing a separate dedicated tool call.

---

## 7. Code Implementation

### 7.1 Complete implementation

A complete server that registers all its static data at startup: a version string a license a JSON block of defaults and a small PNG logo. The resources list is passed straight to the MCPServer constructor.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.resources import BinaryResource, TextResource

APP_VERSION = "2.4.1"
LICENSE_TEXT = "MIT License. Copyright 2026 Sharma Kirana Tech."
DEFAULTS = {"currency": "INR", "gst_percent": 5, "language": "en-IN"}
LOGO_BYTES = bytes([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])

STATIC_RESOURCES = [
    TextResource(uri="info://version", name="version", text=APP_VERSION),
    TextResource(uri="info://license", name="license", text=LICENSE_TEXT),
    TextResource(
        uri="config://defaults",
        name="defaults",
        text=json.dumps(DEFAULTS),
        mime_type="application/json",
    ),
    BinaryResource(uri="assets://logo.png", name="logo", data=LOGO_BYTES, mime_type="image/png"),
]

mcp = MCPServer("store-info", resources=STATIC_RESOURCES)


async def main():
    async with Client(mcp) as client:
        listing = await client.list_resources()
        for r in listing.resources:
            print(f"{r.uri:<20} {r.mime_type}")

        first = await client.read_resource("config://defaults")
        second = await client.read_resource("config://defaults")
        print("same both times:", first.contents == second.contents)
        print(first.contents[0].text)

        logo = await client.read_resource("assets://logo.png")
        print("logo blob:", logo.contents[0].blob)


if __name__ == "__main__":
    asyncio.run(main())
```

```text
info://version       text/plain
info://license       text/plain
config://defaults    application/json
assets://logo.png    image/png
same both times: True
{"currency": "INR", "gst_percent": 5, "language": "en-IN"}
logo blob: iVBORw0KGgo=
```

### 7.2 Code explanation

- TextResource and BinaryResource hold their content in memory so no function runs on a read.
- mime_type tells clients the format. config://defaults is JSON and assets://logo.png is an image.
- Two reads of config://defaults return identical contents which is the defining property of a static resource.
- Binary content travels as base64 in the blob field. iVBORw0KGgo= is the base64 form of the eight byte PNG signature.

### 7.3 Best coding practices

- Use a static resource only for content that does not change while the server runs.
- Load files once at startup with TextResource when you want a frozen snapshot.
- Use FileResource or a function when the file may change and readers must see the change.
- If content might change without a full server restart use a dynamic resource instead as covered in the next lesson.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCPServer in the official Python SDK (called FastMCP in SDK 1.x) with TextResource BinaryResource and FileResource classes plus the @mcp.resource() decorator.
- The official TypeScript SDK where registerResource() takes a fixed URI and a read callback.

### 8.2 Frameworks

To a client a static resource and a dynamic one look identical. Both appear in resources/list and both are fetched with resources/read. The difference is only in how the server produces the content.

### 8.3 Tools

MCP Inspector can help confirm a resource is genuinely static by reading it multiple times and comparing the results.

### 8.4 When to use each

Use a static resource for genuinely fixed data and a dynamic resource whenever content needs to reflect current changing state.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Static resources are simple to implement and require no per-read computation.
- They are naturally well suited to caching since their content never changes between reads.

### 9.2 Drawbacks

- A static resource cannot reflect changing state without a full server restart.
- Using a static resource for data that actually needs to change can lead to stale incorrect information being served.

### 9.3 Trade-offs

Static resources trade the flexibility of a dynamic resource for simplicity and efficiency appropriate specifically for genuinely unchanging data.

### 9.4 Common mistakes

- Implementing a resource as static when its underlying data actually changes over time serving stale information.
- Overcomplicating a genuinely static resource with unnecessary dynamic computation logic.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses static resources specifically for data that is genuinely fixed for the server's runtime like version numbers and licensing text.

### 10.2 Optimization techniques

Take advantage of caching for static resources since their content is guaranteed not to change between reads.

### 10.3 Performance recommendations

Static resources already offer excellent performance by default requiring no special optimization beyond correct identification of what is genuinely static.

---

## 11. Real Company Usage

### 11.1 MCP Python SDK

The official Python SDK ships TextResource BinaryResource and FileResource classes for content that is known when the server starts. They are what the examples in this lesson use.

### 11.2 Everything reference server

The Everything test server in the modelcontextprotocol/servers repository exposes a set of numbered sample resources with fixed text and binary content. Client developers use it to check that their code handles both content types.

### 11.3 Documentation servers

Servers that expose product manuals or API references often load the documents once at startup. The text only changes when a new version of the server is deployed which is the static pattern.

### 11.4 Claude Desktop

In Claude Desktop a user can attach a fixed reference document from a connected server such as a style guide so the model sees the same text in every chat.

### 11.5 MCP Inspector

MCP Inspector can read the same resource several times so you can confirm that a resource meant to be static really returns identical content.

### 11.6 Production architecture

A typical production server clearly separates static resources safe to cache aggressively from dynamic ones that need fresh computation on every read.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server exposing a static resource and confirm its content stays identical across multiple reads.

### 12.2 Step-by-step implementation

1. Define a static resource returning a fixed version string.
2. Read this resource multiple times through MCP Inspector.
3. Confirm the content is identical on every single read.
4. Restart the server with an updated version string and confirm the new value is now consistently returned.

### 12.3 Production-ready approach

A production-ready approach correctly identifies which resources are genuinely static taking advantage of their simplicity and cacheability.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is loading a file into a TextResource at startup and then wondering why edits on disk never appear. The opposite bug is using FileResource for something meant to be a frozen snapshot so a half written file gets served during a deploy.

### 13.2 Debugging techniques

When a resource seems to serve outdated data verify whether it was implemented as static when it should actually be dynamic.

### 13.3 Monitoring

Static resources typically need minimal monitoring since their content and behavior stay consistent for the server's entire runtime.

### 13.4 Logging

Logging for static resources is usually lightweight mainly useful for confirming read frequency rather than debugging content issues.

### 13.5 Security

Even static resources should be access-controlled appropriately if their fixed content is sensitive.

### 13.6 Cost optimization

Static resources are inherently cost-efficient since they require no per-read computation and can be cached aggressively.

---

## 14. Summary

### 14.1 Key takeaways

- A static resource has content that is fixed and rarely if ever changes.
- Static resources are simple efficient and naturally well suited to caching.
- Use a static resource only for data that is genuinely fixed for the server's runtime.

### 14.2 Important points to remember

- A static resource cannot reflect changing state without a full server restart.
- Misidentifying a changing resource as static can lead to stale incorrect data being served.
- The next lesson covers dynamic resources content computed fresh on each read.

### 14.3 Quick revision

A static resource has fixed content set once and rarely changing making it simple efficient and well suited to caching for genuinely unchanging data. The next lesson covers dynamic resources content computed fresh on each read.

