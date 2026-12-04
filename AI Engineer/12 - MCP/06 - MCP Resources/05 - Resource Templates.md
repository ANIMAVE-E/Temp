# Resource Templates

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resource-templates

The previous lesson covered dynamic resources content computed on each read. This lesson covers resource templates a pattern for generating many related resource URIs from a single reusable definition.

![A files://path template representing one template that produces many URIs](../images/resource-templates/1785825314080-956472926.png)

*One template with a placeholder stands for many concrete URIs.*

---

## 1. Introduction

### 1.1 What is it?

A resource template is a URI pattern with placeholders such as crm://customers/{customer_id}. It lets a server expose a whole family of related resources with one definition instead of registering each one. The pattern syntax is the URI Template standard RFC 6570 which is also used by many web APIs.

### 1.2 Why does it exist?

Resource templates exist because manually registering a separate resource for every single file record or item would be impractical once the number of items grows beyond a handful.

### 1.3 Why should you learn it?

Resource templates are essential for any server exposing a large or variable-sized set of related data a very common real-world scenario.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A single mailing address format street number and name works for describing any house on a street without needing a completely separate addressing system invented for each individual house. A resource template works the same way one pattern describing an entire family of related resources.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A file system server needs to expose potentially thousands of files as resources and manually registering a separate resource definition for each individual file would be completely impractical.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without templates a server exposing a variable or large set of related items would need constant manual updates every time an item was added or removed.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Resource template | A URI pattern with placeholders that describes a family of related resources |
| Placeholder | A variable part of the template such as {customer_id} that is filled in for one specific resource |
| Expansion | Turning a template plus values into one concrete URI |
| {+path} | Reserved expansion from RFC 6570. The value may contain slashes so it can match a nested path like src/app.py |
| {?status,limit} | Query expansion. The values come from the query string and can have defaults |
| resources/templates/list | The separate request a client sends to discover templates |

### 3.2 Fundamental principles

A fixed individually registered resource per file does not scale to many files while one template covering all files scales to any number without individual registration.

![A fixed resource per file not scaling to many files compared with one template for all files scaling to any number](../images/resource-templates/1785825315823-804650548.png)

*One resource per file does not scale. One template covers every file.*

### 3.3 Important components

- The template pattern covered in this lesson as the reusable URI definition.
- Placeholders covered here as the variable parts filled in for each specific resource.
- Expansion covered here as how a template and specific values become one concrete URI.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The server registers a template such as project://files/{+path}.
> - The client sends a resources/templates/list request and learns the pattern. Templates do not appear in the normal resources/list reply.
> - The client or the user fills in the placeholder and sends resources/read with a concrete URI such as project://files/src/app.py.
> - The server matches the URI against its templates extracts the values and passes them to the handler.
> - The handler validates the values and returns the content or an error.

### 4.2 Internal processing

One template like files://{path} can expand into many individual URIs such as files://a.txt files://b.txt and files://c.txt.

![A files://path template expanding into files://a.txt files://b.txt and files://c.txt](../images/resource-templates/1785825317406-492888603.png)

*A template expands into many concrete URIs.*

### 4.3 Data flow

A placeholder like {path} gets filled in at request time with the specific value the client actually wants.

![A path placeholder being filled in at request time](../images/resource-templates/1785825318877-431364401.png)

*The placeholder is filled in at request time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A resource template on the server matches many underlying files letting the host and client interact with an entire potentially large set of resources through one shared definition.

![A host connecting through a client to a server exposing a resource template matching many underlying files](../images/resource-templates/1785825320517-85192206.png)

*A single template on the server can serve a large set of files.*

### 5.2 Component interaction

- The next lesson covers resource discovery including the separate resources/templates/list request.
- Resource URIs covered earlier in this module explained the scheme and path that a template is built from.
- Resource pagination later in this module applies to resources/list and resources/templates/list. A template is listed once however many URIs it can match because the server never enumerates every expansion.

### 5.3 Scalability considerations

Resource templates scale extremely well since they let a server cover an unbounded or changing set of items without needing individual registration for each one.

### 5.4 Where it fits in production

Production servers exposing file systems database records or any other large variable-sized collection commonly rely on resource templates.

---

## 6. Examples

### 6.1 Beginner example

A CRM server with one template for customer profiles. The client lists templates reads two concrete URIs and also checks resources/list.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("crm")

CUSTOMERS = {
    "c101": {"name": "Priya Nair", "city": "Kochi", "plan": "gold"},
    "c102": {"name": "Arjun Mehta", "city": "Pune", "plan": "silver"},
}


@mcp.resource("crm://customers/{customer_id}", mime_type="application/json")
def customer(customer_id: str) -> str:
    """One customer's profile, looked up by id"""
    return json.dumps(CUSTOMERS[customer_id])


async def main():
    async with Client(mcp) as client:
        templates = await client.list_resource_templates()
        for t in templates.resource_templates:
            print("template:", t.uri_template, "|", t.name)

        listing = await client.list_resources()
        print("concrete resources:", len(listing.resources))

        for uri in ["crm://customers/c101", "crm://customers/c102"]:
            result = await client.read_resource(uri)
            print(uri, "->", result.contents[0].text)


asyncio.run(main())
```

```text
template: crm://customers/{customer_id} | customer
concrete resources: 0
crm://customers/c101 -> {"name": "Priya Nair", "city": "Kochi", "plan": "gold"}
crm://customers/c102 -> {"name": "Arjun Mehta", "city": "Pune", "plan": "silver"}
```

resources/list returned zero items. The template only appears in resources/templates/list and each customer URI exists only when someone reads it.

### 6.2 Intermediate example

Placeholders follow RFC 6570 rules and the difference matters. This demo registers a plain {path} template a reserved {+path} template a template with two placeholders and one with optional query parameters.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("templates-demo")


@mcp.resource("simple://{path}")
def simple(path: str) -> str:
    return f"simple got {path!r}"


@mcp.resource("repo://{+path}")
def reserved(path: str) -> str:
    return f"reserved got {path!r}"


@mcp.resource("db://{table}/rows/{row_id}")
def row(table: str, row_id: str) -> str:
    return f"row {row_id} from table {table}"


@mcp.resource("search://orders{?status,limit}")
def search(status: str = "any", limit: str = "10") -> str:
    return f"orders with status={status} limit={limit}"


async def main():
    async with Client(mcp) as client:
        uris = [
            "simple://readme.md",
            "simple://src/app.py",
            "repo://src/app.py",
            "db://invoices/rows/42",
            "search://orders?status=shipped&limit=5",
            "search://orders",
        ]
        for uri in uris:
            try:
                result = await client.read_resource(uri)
                print(f"{uri:40} {result.contents[0].text}")
            except Exception as e:
                print(f"{uri:40} ERROR {e}")


asyncio.run(main())
```

```text
simple://readme.md                       simple got 'readme.md'
simple://src/app.py                      ERROR Unknown resource: simple://src/app.py
repo://src/app.py                        reserved got 'src/app.py'
db://invoices/rows/42                    row 42 from table invoices
search://orders?status=shipped&limit=5   orders with status=shipped limit=5
search://orders                          orders with status=any limit=10
```

A plain {path} matched readme.md but not src/app.py because simple expansion stops at a slash. Use {+path} when the value is a nested path. Query parameters in {?status,limit} must have defaults in the Python function because the client may leave them out.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production file system server exposes a single files://{+path} template covering every file in a project directory including nested folders. The AI model or user can request any specific file without the server registering each one and the handler checks that every resolved path stays inside the project directory.

---

## 7. Code Implementation

### 7.1 Complete implementation

A complete template that serves any text file inside a project folder. It uses {+path} so nested paths work and it validates every value before touching the disk.

```python
import asyncio
import tempfile
from pathlib import Path

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ResourceError

ROOT = Path(tempfile.mkdtemp()).resolve()
(ROOT / "src").mkdir()
(ROOT / "README.md").write_text("# Ration Tracker\nTracks monthly ration for a family.")
(ROOT / "src" / "app.py").write_text("print('ration tracker')")

ALLOWED_SUFFIXES = {".md", ".py", ".txt"}

mcp = MCPServer("project-files")


@mcp.resource("project://files/{+path}", mime_type="text/plain")
def project_file(path: str) -> str:
    """Any text file inside the project folder, addressed by its relative path"""
    target = (ROOT / path).resolve()
    if not target.is_relative_to(ROOT):
        raise ResourceError("path escapes the project folder")
    if not target.is_file():
        raise ResourceError(f"no such file: {path}")
    if target.suffix not in ALLOWED_SUFFIXES:
        raise ResourceError(f"file type {target.suffix or 'none'} is not shared")
    return target.read_text()


async def main():
    async with Client(mcp) as client:
        templates = await client.list_resource_templates()
        print("template:", templates.resource_templates[0].uri_template)

        for uri in [
            "project://files/README.md",
            "project://files/src/app.py",
            "project://files/src/missing.py",
            "project://files/../../etc/passwd",
        ]:
            try:
                result = await client.read_resource(uri)
                first_line = result.contents[0].text.splitlines()[0]
                print(f"OK    {uri} -> {first_line}")
            except Exception as e:
                print(f"ERROR {uri} -> {e}")


if __name__ == "__main__":
    asyncio.run(main())
```

```text
template: project://files/{+path}
OK    project://files/README.md -> # Ration Tracker
OK    project://files/src/app.py -> print('ration tracker')
ERROR project://files/src/missing.py -> no such file: src/missing.py
ERROR project://files/../../etc/passwd -> Unknown resource: project://files/../../etc/passwd
```

### 7.2 Code explanation

- {+path} lets the placeholder hold a nested path like src/app.py. A plain {path} would only match a single segment.
- resolve() and is_relative_to(ROOT) make sure the final path is still inside the project folder even after symlinks and .. are resolved.
- ResourceError sends a clean error message to the client instead of a stack trace.
- The ../../etc/passwd request never reached the handler. SDK 2 checks template values for path traversal and absolute paths by default through ResourceSecurity so the URI matched no template. Keep your own check anyway because other SDKs and custom code may not do this.

### 7.3 Best coding practices

- Use templates whenever you expose more than a handful of similarly structured items.
- Pick the right expansion: {name} for one segment {+path} for nested paths and {?a,b} for optional query values.
- Validate every placeholder value because it comes straight from the client.
- Write a clear description for the template so the user or model knows what values to fill in.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCPServer in the official Python SDK (called FastMCP in SDK 1.x). Any @mcp.resource() URI with placeholders becomes a template and the placeholder names must match the function parameters.
- The official TypeScript SDK which has a ResourceTemplate class that can also provide a list callback and completions for placeholder values.

### 8.2 Frameworks

Hosts treat a filled in template URI exactly like any other resource URI. Many hosts also use the completion/complete request so the server can suggest valid placeholder values while the user types.

### 8.3 Tools

MCP Inspector displays available resource templates alongside individually registered resources useful for testing template expansion during development.

### 8.4 When to use each

Use a resource template for a family of similarly structured items and individual resources for a small fixed set of genuinely distinct items.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Resource templates scale to cover a large or changing set of items without individual registration.
- They keep server code concise defining one pattern instead of many nearly identical individual resources.

### 9.2 Drawbacks

- Placeholder values need careful validation since they come directly from client-provided input.
- A very broad template can be harder for an AI model to understand compared to a small set of explicitly named resources.

### 9.3 Trade-offs

Resource templates trade some explicitness for significant scalability appropriate specifically for large or variable-sized collections of similar items.

### 9.4 Common mistakes

- Failing to validate placeholder values allowing a client to request data outside the intended scope.
- Using a template when a small fixed explicitly named set of resources would actually be clearer.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses resource templates for file systems database records and any other naturally large or variable-sized collection.

### 10.2 Optimization techniques

Keep placeholder validation logic efficient since it runs on every single resource read using that template.

### 10.3 Performance recommendations

Ensure the underlying data lookup behind a template stays fast since it directly determines the resource read's overall latency.

---

## 11. Real Company Usage

### 11.1 GitHub MCP server

GitHub's official MCP server exposes repository contents through templates built from the owner the repository and a file path with variants for a branch a commit or a tag.

### 11.2 Postgres reference server

The archived Postgres reference server addressed each table schema through a URI containing the table name which is the template idea applied to a database.

### 11.3 MCP Python SDK

The SDK turns any resource URI with placeholders into a template. It validates the values against path traversal by default through its ResourceSecurity setting.

### 11.4 MCP Inspector

MCP Inspector lists templates in their own section of the Resources tab and lets you fill in the placeholders to read a concrete resource.

### 11.5 Claude Desktop and VS Code

Hosts that support resources can show templates so the user fills in a value such as a file path before the resource is attached as context.

### 11.6 Production architecture

A typical production server relies on resource templates for any naturally large or variable-sized data collection avoiding impractical individual resource registration.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server exposing a resource template covering multiple files and test requesting several different expansions.

### 12.2 Step-by-step implementation

1. Define a resource template with a path placeholder.
2. Create several files that this template should be able to serve.
3. Request several different expansions of the template through MCP Inspector.
4. Confirm each expansion returns the correct corresponding file content.

### 12.3 Production-ready approach

A production-ready approach validates every placeholder value carefully preventing a client from using a template to access data outside its intended scope.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two bugs come up again and again. The first is a template that uses {path} for nested paths so every URI with a slash fails with Unknown resource. The second is a handler that opens the client supplied path directly which lets a crafted URI read files outside the intended folder.

### 13.2 Debugging techniques

When a read fails with Unknown resource list the templates and compare the URI with the pattern character by character. Check the expansion type of each placeholder and check that the scheme matches exactly. Try the same URI in MCP Inspector to rule out the client.

### 13.3 Monitoring

Track which specific expansions of a template get requested most often useful for understanding real usage patterns.

### 13.4 Logging

Log the full expanded URI for every template-based resource read making it easy to trace exactly what was accessed.

### 13.5 Security

Strictly validate and sanitize placeholder values especially for file-based templates to prevent path traversal or other injection-style attacks.

### 13.6 Cost optimization

One well-designed template avoids the maintenance cost of registering and managing potentially thousands of individual resource definitions.

---

## 14. Summary

### 14.1 Key takeaways

- A resource template uses placeholders to describe a family of related resources with one definition.
- It scales to a large or changing set of items without individual registration.
- Placeholder values need careful validation since they come directly from client input.

### 14.2 Important points to remember

- Use templates for naturally large or variable-sized collections like files or database records.
- Always validate and sanitize placeholder values to prevent unintended data access.
- The next lesson covers resource discovery examining how a client learns what is available.

### 14.3 Quick revision

A resource template uses placeholders in its URI pattern to describe an entire family of related resources with one reusable definition scaling to any number of underlying items. The next lesson covers resource discovery examining how a client actually learns what resources and templates are available.

