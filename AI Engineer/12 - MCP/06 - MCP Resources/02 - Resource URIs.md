# Resource URIs

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resource-uris

The previous lesson introduced resources at a high level. This lesson zooms into resource URIs specifically the identifier scheme that gives every resource a unique addressable name.

![file:// config:// and db:// as example resource URI schemes](../images/resource-uris/1785825813907-706966963.png)

*file config and db are three example URI schemes.*

---

## 1. Introduction

### 1.1 What is it?

A resource URI is the unique identifier of one resource on a server. MCP resource URIs follow the standard URI syntax from RFC 3986: a scheme such as file or docs then :// then an authority and a path. Examples are file:///home/asha/notes.md and docs://guide/getting-started and postgres://db.internal/orders/schema.

The scheme can be a well known one or one you invent for your server. The URI is only a name. It does not have to point to a real file or a real web address.

### 1.2 Why does it exist?

URIs give every resource a precise name. The client reads a resource by sending its exact URI in a resources/read request so a vague or reused identifier would make the client get the wrong data.

### 1.3 Why should you learn it?

Designing clear well-structured URIs is a key skill for building a server whose resources are easy for both humans and AI models to understand and use correctly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A street address uniquely identifies one specific building among millions of others. A resource URI works the same way uniquely identifying one specific piece of data among everything a server exposes.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A server exposing hundreds of files needs a systematic way to address each one individually rather than relying on vague ambiguous names that could refer to more than one thing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear URI scheme a client would have no reliable way to request one specific resource among many especially as a server's resource set grows.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Scheme | The part before :// such as file or docs or config that says what kind of resource this is |
| Authority | The first part after :// such as db.internal or guide. Python's urlparse calls it netloc |
| Path | Everything after the authority such as /orders/schema |
| Percent encoding | Writing unsafe characters as %XX so a space becomes %20 |
| Uniqueness | No two resources on the same server may share a URI |
| Custom scheme | A scheme you define for your own server such as crm:// or kitchen:// |

### 3.2 Fundamental principles

A URI is built from a scheme followed by :// then an authority and a path. Together they must be unique within the server. Note that for docs://guide/getting-started the word guide is technically the authority and /getting-started is the path. That matters when you parse URIs with a standard library as the example in section 6 shows.

![A URI composed of a scheme an authority or path and being unique within the server](../images/resource-uris/1785824888598-336934907.png)

*A URI is a scheme plus an authority or path and must be unique on the server.*

### 3.3 Important components

- The scheme covered in this lesson as the prefix identifying the resource type.
- Uniqueness covered here as a strict requirement for every resource URI on a server.
- Lookup by URI covered here as how a client actually requests a specific resource.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The server author picks a scheme that fits the data such as docs:// for documentation or file:// for files.
> - Each resource gets a unique URI under that scheme.
> - A client learns these URIs from the resources/list response.
> - The client sends a resources/read request with the exact URI and the server returns the matching content.

### 4.2 Internal processing

Two resources on the same server like file://a.txt and file://b.txt must always have distinct URIs never sharing the same identifier.

![Resource A at file://a.txt and resource B at file://b.txt as distinct URIs](../images/resource-uris/1785825582728-878338768.png)

*Two different resources always need two different URIs.*

### 4.3 Data flow

A client reads a resource by its URI and the server returns the matching content for that exact identifier.

![A client reading by URI and a server returning matching content](../images/resource-uris/1785824892039-136452793.png)

*The client reads by URI and the server returns the matching content.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The MCP specification lists a few common schemes. https:// is for resources on the web and servers should use it only when the client could fetch the resource from the web by itself. file:// is for resources that behave like a file system although they do not have to map to real files. git:// is for Git version control. Anything else is a custom scheme and must still follow RFC 3986.

### 5.2 Component interaction

- The next lesson covers static resources whose content stays fixed and which each have one fixed URI.
- Resource templates later in this module describe a whole family of URIs with placeholders such as crm://customers/{customer_id}.
- Resource discovery later in this module shows how a client learns the available URIs in the first place.

### 5.3 Scalability considerations

A clear hierarchical URI scheme scales well as a server's resource set grows keeping related resources logically grouped and easy to navigate.

### 5.4 Where it fits in production

Every production MCP server relies on a well-designed URI scheme to make its resources addressable discoverable and easy to reason about.

---

## 6. Examples

### 6.1 Beginner example

Python's standard library can build and take apart URIs. pathlib turns a file path into a file URI with the space percent encoded and urlparse splits any URI into scheme authority and path.

```python
from pathlib import PurePosixPath
from urllib.parse import unquote, urlparse

path = PurePosixPath("/home/asha/project/notes/meeting 12.md")
file_uri = path.as_uri()
print(file_uri)

uris = [
    file_uri,
    "docs://guide/getting-started",
    "postgres://db.internal/orders/schema",
    "https://example.com/report.pdf",
]
for uri in uris:
    parts = urlparse(uri)
    print(f"scheme={parts.scheme:<9} authority={parts.netloc:<14} path={unquote(parts.path)}")
```

```text
file:///home/asha/project/notes/meeting%2012.md
scheme=file      authority=               path=/home/asha/project/notes/meeting 12.md
scheme=docs      authority=guide          path=/getting-started
scheme=postgres  authority=db.internal    path=/orders/schema
scheme=https     authority=example.com    path=/report.pdf
```

Notice the three slashes in file:///home: a file URI for a local path has an empty authority. Also notice that guide became the authority of the docs URI. If your code needs the full hierarchy join the authority and the path or put a fixed word such as docs://pages/guide/getting-started first.

### 6.2 Intermediate example

This server registers documentation pages under one docs:// scheme with a hierarchical path. The last line tries to register the same URI a second time.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("docs-server")

PAGES = {
    "guide/getting-started": "Install the CLI and run init.",
    "guide/advanced": "Configure retries and timeouts.",
    "api/payments": "POST /v1/payments creates a payment.",
}


def register_page(key: str, body: str) -> None:
    def read_page() -> str:
        return body

    mcp.resource(f"docs://{key}", name=key.replace("/", "-"), mime_type="text/markdown")(read_page)


for key, body in PAGES.items():
    register_page(key, body)

register_page("guide/advanced", "A second page with the same URI")


async def main():
    async with Client(mcp) as client:
        listing = await client.list_resources()
        for r in listing.resources:
            print(r.uri)
        page = await client.read_resource("docs://guide/advanced")
        print(page.contents[0].text)


asyncio.run(main())
```

```text
docs://guide/getting-started
docs://guide/advanced
docs://api/payments
Configure retries and timeouts.
```

The second registration did not replace the first. The Python SDK keeps the resource that was registered first and logs a WARNING Resource already exists: docs://guide/advanced line to stderr. Other SDKs may behave differently so never rely on registration order. Treat a duplicate URI as a bug.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production documentation server uses a clear docs://section/page URI scheme making every page individually addressable and easy for both developers and AI models to reason about.

---

## 7. Code Implementation

### 7.1 Complete implementation

A complete server for an HR handbook. A small helper builds clean URIs from readable section and page names and a checker rejects URIs that break the scheme rules. The pages are registered as TextResource objects because their text is fixed.

```python
import asyncio
from urllib.parse import quote, urlparse

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.resources import TextResource

ALLOWED_SCHEMES = {"docs", "config"}


def make_uri(scheme: str, *segments: str) -> str:
    """Build a URI from readable names: lower case, hyphens, percent encoding."""
    clean = [quote(s.strip().lower().replace(" ", "-"), safe="") for s in segments]
    return f"{scheme}://" + "/".join(clean)


def check_uri(uri: str) -> str:
    """Return 'ok' or the reason a URI does not follow our scheme rules."""
    parts = urlparse(uri)
    if parts.scheme not in ALLOWED_SCHEMES:
        return f"unknown scheme '{parts.scheme}'"
    if " " in uri:
        return "contains a raw space"
    if ".." in uri.split("/"):
        return "contains a .. segment"
    return "ok"


mcp = MCPServer("handbook")

HANDBOOK = {
    ("leave policy", "earned leave"): "18 days of earned leave per year.",
    ("leave policy", "sick leave"): "12 days of sick leave per year.",
    ("payroll", "salary date"): "Salary is credited on the last working day.",
}

for (section, page), body in HANDBOOK.items():
    uri = make_uri("docs", section, page)
    mcp.add_resource(TextResource(uri=uri, name=f"{section}: {page}", text=body))


async def main():
    async with Client(mcp) as client:
        listing = await client.list_resources()
        for r in listing.resources:
            print(r.uri)
        page = await client.read_resource("docs://leave-policy/sick-leave")
        print("read:", page.contents[0].text)

    for uri in ["docs://payroll/salary-date", "doc://payroll", "docs://payroll/salary date", "docs://../secrets"]:
        print(f"{uri!r:35} -> {check_uri(uri)}")


asyncio.run(main())
```

```text
docs://leave-policy/earned-leave
docs://leave-policy/sick-leave
docs://payroll/salary-date
read: 12 days of sick leave per year.
'docs://payroll/salary-date'        -> ok
'doc://payroll'                     -> unknown scheme 'doc'
'docs://payroll/salary date'        -> contains a raw space
'docs://../secrets'                 -> contains a .. segment
```

### 7.2 Code explanation

- make_uri lower cases each segment turns spaces into hyphens and percent encodes anything else unsafe so every URI follows one predictable pattern.
- TextResource holds fixed text. mcp.add_resource registers it under its URI exactly like the decorator would.
- check_uri shows the kind of validation a server should apply when a URI comes from outside: a known scheme no raw spaces and no .. segments.
- The client reads docs://leave-policy/sick-leave by its exact URI. A URI that differs by even one character is a different resource.

### 7.3 Best coding practices

- Design URI schemes that are hierarchical and self-explanatory so the purpose is clear from the identifier alone.
- Build URIs with one helper function instead of string formatting scattered across the code.
- Percent encode user supplied parts and never put raw spaces in a URI.
- Never reuse a URI for two different pieces of content.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCPServer in the official Python SDK (called FastMCP in SDK 1.x) accepts any valid URI string in @mcp.resource() and in TextResource.
- Python's urllib.parse and pathlib for building parsing and percent encoding URIs.
- The official TypeScript SDK which takes the URI as an argument to registerResource().

### 8.2 Frameworks

Host applications display resource URIs to help users understand what data is being attached as context.

### 8.3 Tools

MCP Inspector displays every resource's URI clearly useful for reviewing a server's naming scheme during development.

### 8.4 When to use each

Design a clear hierarchical URI scheme upfront rather than adding structure retroactively once many resources already exist.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Clear URIs make a server's resources easy to understand and navigate.
- Unique addressable identifiers let a client request exactly the data it needs.

### 9.2 Drawbacks

- A poorly designed URI scheme can become confusing as a server's resource set grows.
- Renaming or restructuring URIs later can break clients that have already stored references to the old identifiers.

### 9.3 Trade-offs

Investing time in a clear URI scheme upfront trades a small amount of initial design effort for much better long-term maintainability.

### 9.4 Common mistakes

- Using vague unstructured URIs that give no indication of what the resource actually contains.
- Accidentally reusing the same URI for two logically different pieces of content.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice designs URI schemes that are hierarchical self-explanatory and stable over time.

### 10.2 Optimization techniques

Group related resources under a shared scheme prefix making a server's resource set easier to browse and reason about.

### 10.3 Performance recommendations

Keep URI lookups efficient on the server side especially as the number of exposed resources grows large.

---

## 11. Real Company Usage

### 11.1 MCP specification

The specification defines the common schemes https file and git and allows custom schemes as long as they follow RFC 3986. It also says servers should use https only when the client can fetch that URL directly.

### 11.2 GitHub MCP server

GitHub's official MCP server uses a repo:// scheme for repository contents with templates that include the owner the repository and the file path.

### 11.3 Postgres reference server

The archived Postgres reference server from the modelcontextprotocol/servers repository exposed each table's schema at a URI built from the database host and table name ending in /schema.

### 11.4 Everything test server

The Everything reference server uses a test:// scheme with numbered sample resources. It exists to exercise clients and shows how a custom scheme plus a numeric path gives each resource a unique URI.

### 11.5 Filesystem style servers

Servers that expose local files commonly use file:// URIs because hosts and users already understand them and because pathlib and similar libraries convert between paths and file URIs safely.

### 11.6 Production architecture

A typical production server documents its URI scheme clearly treating it as a stable versioned part of its public interface.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design and implement a clear hierarchical URI scheme for a small set of related resources.

### 12.2 Step-by-step implementation

1. Design a URI scheme for a documentation server with several related pages.
2. Implement each page as a resource with a URI following this scheme.
3. List all resources through MCP Inspector and confirm the scheme reads clearly.
4. Read one resource by its exact URI and confirm the correct content is returned.

### 12.3 Production-ready approach

A production-ready approach documents its URI scheme clearly and treats it as a stable contract avoiding breaking changes once clients depend on it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is two resources accidentally getting the same URI. In the Python SDK the second registration is ignored with only a warning in the logs so one of your resources silently never appears. Another common bug is building URIs with plain string formatting so a name with a space or a slash produces a broken or ambiguous URI.

### 13.2 Debugging techniques

List the server's resources in MCP Inspector and compare the count with what you expected to register. Check the server logs for Resource already exists warnings. Parse a suspicious URI with urlparse to see exactly which part became the authority and which became the path.

### 13.3 Monitoring

Track read frequency per URI useful for understanding which specific resources are genuinely valuable in practice.

### 13.4 Logging

Log every resource read by its exact URI making it easy to trace which specific piece of data was accessed.

### 13.5 Security

Validate URIs carefully on the server side rejecting any that could be used to access data outside the intended scope.

### 13.6 Cost optimization

A clear efficient URI scheme keeps lookup logic simple and fast even as a server's resource set grows.

---

## 14. Summary

### 14.1 Key takeaways

- A resource URI uniquely identifies one specific piece of data on a server.
- A URI is built from a scheme and a path or authority unique within the server.
- A clear hierarchical URI scheme makes a server's resources easy to understand and use.

### 14.2 Important points to remember

- Never reuse a URI for two logically different pieces of content.
- Design URI schemes as a stable versioned part of a server's public interface.
- The next lesson covers static resources fixed content that rarely changes.

### 14.3 Quick revision

A resource URI uniquely identifies a piece of data using a scheme and path and designing a clear hierarchical scheme keeps a server's resources easy to understand and use. The next lesson covers static resources fixed content that rarely changes.

