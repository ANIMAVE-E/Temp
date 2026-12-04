# Resource Registration

*AI Engineer › MCP › Building MCP Servers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resource-registration

The previous lesson covered capability declaration. This lesson covers resource registration. You will see exactly how a developer adds resources to a real server and turns the ideas from Module 6 MCP Resources into working code.

![A function decorated with mcp resource becoming a registered resource](../images/resource-registration/1785829012824-733715291.png)

*Resource registration gives a function a URI so clients can discover and read its data.*

---

## 1. Introduction

### 1.1 What is it?

Resource registration is how you add a resource to a real MCP server. In the official Python SDK you write a function that returns the data and put the @mcp.resource(uri) decorator on it. The URI you pass decides two things. It is the address clients use to read the data. It also decides whether you registered a fixed resource or a template.

### 1.2 Why does it exist?

A client can only read resources it can find. Registration puts your function into the server's resource registry. Fixed resources then appear in resources/list. Templates appear in resources/templates/list. A resources/read request for a matching URI runs your function and returns its content.

### 1.3 Why should you learn it?

Resources are how a server hands context such as files, records or settings to the application. This lesson turns the resource and URI ideas from Module 6 into code you can ship. It also shows the safety checks you need when a URI carries user supplied parts.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adding a new book to a library catalog requires assigning it a catalog number and shelf location before anyone can actually find it. Resource registration works similarly giving a piece of data a URI and making it discoverable.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer with a Python function returning useful data needs a straightforward way to turn it into a genuine MCP resource without needing to hand-write low-level protocol handling.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a simple registration mechanism every resource would require significant boilerplate code discouraging developers from exposing genuinely useful data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| @mcp.resource(uri) | The decorator on MCPServer that registers a function as a resource |
| Resource registry | The server side collection of every registered resource and template |
| Static resource | A resource with a fixed URI such as docs://readme. It appears in resources/list |
| Resource template | A URI with a placeholder such as docs://pages/{page}. It appears in resources/templates/list |
| mime_type | The content type the client receives such as text/markdown or application/json |

### 3.2 Fundamental principles

The SDK looks at the URI to decide how to register the function. A URI with no placeholders becomes a static resource and the function must take no parameters. A URI with placeholders becomes a template and the placeholder names must exactly match the function's parameter names. If they do not match the SDK raises a ValueError at import time so the mistake shows up before any client connects.

![A Python function decorated with mcp resource added to the server resource registry](../images/resource-registration/1785829014815-99265408.png)

*A decorated function goes into the registry and becomes readable by any client.*

### 3.3 Important components

- The @mcp.resource() decorator which is the core registration mechanism.
- The URI which is both the address and the switch between static and template registration.
- The return value. A str becomes text, bytes become binary data and other values such as dicts and lists are converted to JSON.
- Optional name, title, description and mime_type which help clients show the resource.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer writes a function that returns the resource content.
> - They decorate it with @mcp.resource() and pass its URI and mime type.
> - When the module loads the SDK checks the URI against the function parameters and stores the resource or template in the registry.
> - A client discovers it through resources/list or resources/templates/list.
> - A resources/read for a matching URI calls the function and the content is returned to the client.

### 4.2 Internal processing

A vague URI like data://x1 gives no hint of what it holds. A clear URI like docs://readme reads like a path and tells the user and the model what they will get. Pick one scheme per domain such as docs:// or orders:// and keep the paths under it consistent.

![A vague data x1 URI compared with a clear docs readme URI](../images/resource-registration/1785829016523-49898229.png)

*A clear URI tells everyone what the resource holds.*

### 4.3 Data flow

A resource can be registered as static with a fixed URI or as a template with a placeholder in the URI. Use static for a single well known item like a config file. Use a template when there is a family of items such as one page per document or one record per customer.

![Static registration with a fixed URI compared with template registration with a placeholder URI](../images/resource-registration/1785829018254-715770201.png)

*Static resources have a fixed URI. Templates cover a whole family of items with one registration.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A server's resource registry holds every registered resource and template. It is filled when your module runs its decorators. That happens before the server starts answering requests. The resources capability is then declared automatically so clients know they can list and read resources.

![A server resource registry holding resource 1 and resource 2](../images/resource-registration/1785829020375-584888480.png)

*Where the resource registry sits inside a server.*

### 5.2 Component interaction

- The next lesson covers tool registration examining how to add tools to a server using this same practical approach.
- This connects directly to every lesson in Module 6 MCP Resources that this lesson turns into hands-on implementation.
- It also connects to resource discovery and reading resources both covered in Module 6 that depend entirely on correct registration.

### 5.3 Scalability considerations

Resource templates registered once but matching many underlying items scale far better than registering individual resources one at a time for a large data set.

### 5.4 Where it fits in production

Every production server's resources get added through this exact registration mechanism whether static dynamic or template-based.

---

## 6. Examples

### 6.1 Beginner example

A simple static resource registered with a fixed URI. It returns a dict so the SDK sends it as JSON text. Run it under MCP Inspector with npx @modelcontextprotocol/inspector python server.py and open the Resources tab to read config://app.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("config-server")


@mcp.resource("config://app", mime_type="application/json")
def app_config() -> dict:
    """Public settings of the app such as region and plan limits."""
    return {"region": "ap-south-1", "max_upload_mb": 25}


if __name__ == "__main__":
    mcp.run()
```

### 6.2 Intermediate example

A template backed by real files on disk. It also registers a static index so clients can see which pages exist. The template function checks that the resolved path stays inside the docs folder. The SDK also refuses suspicious values such as an encoded ../ before your function runs. The script creates a docs folder in the current directory.

```python
import asyncio
import json
from pathlib import Path

from mcp import Client
from mcp.server.mcpserver import MCPServer

DOCS_DIR = Path("docs").resolve()
DOCS_DIR.mkdir(exist_ok=True)
(DOCS_DIR / "install.md").write_text("Run pip install mcp")

mcp = MCPServer("docs-server")


@mcp.resource("docs://index", mime_type="application/json")
def doc_index() -> list[str]:
    """Names of every documentation page."""
    return sorted(p.stem for p in DOCS_DIR.glob("*.md"))


@mcp.resource("docs://files/{name}", mime_type="text/markdown")
def doc_file(name: str) -> str:
    """Read one markdown page from the docs folder."""
    path = (DOCS_DIR / f"{name}.md").resolve()
    if not path.is_relative_to(DOCS_DIR) or not path.exists():
        raise ValueError(f"No such page: {name}")
    return path.read_text()


async def main():
    async with Client(mcp) as client:
        index = await client.read_resource("docs://index")
        print("index:", json.loads(index.contents[0].text))

        page = await client.read_resource("docs://files/install")
        print("install:", page.contents[0].text)

        try:
            await client.read_resource("docs://files/%2E%2E%2Fsecret")
        except Exception as e:
            print("blocked:", e)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
index: ['install']
install: Run pip install mcp
blocked: Unknown resource: docs://files/%2E%2E%2Fsecret
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A documentation server registers one template docs://pages/{page} for hundreds of pages and one static docs://index that lists the page names. Adding a new page needs no code change because the template already covers it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that registers a static resource and a template and then lists and reads them through the SDK's in-process client. The pages live in a dict so the script runs anywhere.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("docs-server")

PAGES = {
    "install": "Run pip install mcp and then python server.py",
    "faq": "Q: Does it work on Windows? A: Yes",
}


@mcp.resource("docs://readme", mime_type="text/markdown")
def readme() -> str:
    """The project README."""
    return "# Docs Server\nServes product documentation pages."


@mcp.resource("docs://pages/{page}", mime_type="text/markdown")
def doc_page(page: str) -> str:
    """One documentation page by its name such as install or faq."""
    if page not in PAGES:
        raise ValueError(f"Unknown page: {page}")
    return PAGES[page]


async def main():
    async with Client(mcp) as client:
        static = await client.list_resources()
        print("static:", [str(r.uri) for r in static.resources])

        templates = await client.list_resource_templates()
        print("templates:", [t.uri_template for t in templates.resource_templates])

        result = await client.read_resource("docs://pages/install")
        print(result.contents[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
static: ['docs://readme']
templates: ['docs://pages/{page}']
Run pip install mcp and then python server.py
```

### 7.2 Code explanation

- MCPServer is the high level server class in version 2 of the Python SDK. In version 1 it was called FastMCP and lived in mcp.server.fastmcp.
- readme registers a static resource with the fixed URI docs://readme. It shows up in resources/list.
- doc_page registers a template. The {page} placeholder matches the page parameter so the SDK accepts it. It shows up in resources/templates/list and not in resources/list.
- Raising ValueError for an unknown page turns into an error response for the client instead of empty content.
- Client(mcp) connects in process which is handy for tests. A real host connects over stdio or Streamable HTTP.

### 7.3 Best coding practices

- Use clear structured URIs following the naming conventions from Module 6.
- Choose a template over many static registrations whenever a family of similar resources exists.
- Set mime_type so clients know how to display the content.
- Validate template values and keep file access inside one allowed folder.
- Add a small static index resource so clients can find what a template covers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK where MCPServer.resource() is the decorator used in this lesson. Older code uses FastMCP from mcp.server.fastmcp which is the version 1 name.
- The official TypeScript SDK where McpServer.registerResource() takes a name, a URI or a ResourceTemplate, metadata and a read callback.
- The low level Server class in the Python SDK where you write the list and read handlers yourself.

### 8.2 Frameworks

Standard file and data access libraries are commonly used inside registered resource functions to actually retrieve content.

### 8.3 Tools

MCP Inspector confirms newly registered resources appear correctly during discovery.

### 8.4 When to use each

Use the decorator on MCPServer for almost every server. Reach for the low level Server when the resource list itself comes from a database and changes often or when you need full control over the raw protocol responses.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Decorator-based registration makes adding a resource quick and straightforward.
- Templates let one registration cover an entire family of related resources.

### 9.2 Drawbacks

- Poorly named or organized resources can become hard to navigate as a server grows.
- Registering too many individual static resources instead of a template does not scale well.

### 9.3 Trade-offs

Decorator-based registration trades some low-level control for significant simplicity and speed of development.

### 9.4 Common mistakes

- Registering many nearly identical static resources instead of using a single template.
- Using unclear or inconsistent URI naming across a growing set of registered resources.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses clear consistent URI naming and prefers templates over many individual static registrations for related resources.

### 10.2 Optimization techniques

Group related resources under a shared URI scheme prefix keeping a growing resource set organized and easy to navigate.

### 10.3 Performance recommendations

Keep the underlying function behind each registered resource fast especially for resources expected to be read frequently.

---

## 11. Real Company Usage

### 11.1 Filesystem reference server

The Filesystem reference server in the modelcontextprotocol/servers repository gives access to files only inside directories the user allows. That is the same rule the intermediate example applies to its template.

### 11.2 Claude Code

Claude Code lets users mention MCP resources with @ in the prompt. It builds that menu from the resources each connected server registers so clear URIs and names show up directly in the user's view.

### 11.3 MCP Python SDK examples

The official Python SDK README shows resources registered with fixed URIs and with templates such as a greeting resource with a name placeholder. Most community servers follow this same pattern.

### 11.4 Production architecture

A typical production server registers resources using clear URI conventions and templates wherever a family of related items exists.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server registering both a static resource and a template resource and confirm both are discoverable.

### 12.2 Step-by-step implementation

1. Register a static resource with a fixed URI.
2. Register a template resource with a placeholder covering multiple items.
3. List both through MCP Inspector.
4. Read from both and confirm they return correct content.

### 12.3 Production-ready approach

A production-ready approach uses clear URI naming and templates deliberately avoiding an unorganized sprawling set of individually registered resources.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a template placeholder that does not match the function's parameter name. The SDK raises a ValueError naming both sets when the module loads. Another is giving a static URI a function with parameters which also fails at load time.

### 13.2 Debugging techniques

When a resource does not appear check which list it should be in. Static resources show in resources/list and templates show in resources/templates/list. Many people think a template failed to register when they were simply looking at the wrong list.

### 13.3 Monitoring

Track read frequency per registered resource useful for understanding which ones are genuinely valuable in practice.

### 13.4 Logging

Log the full set of registered resources at server startup making it easy to confirm what was actually registered.

### 13.5 Security

Apply the resource security practices covered in Module 6 during registration especially for template-based resources needing path validation.

### 13.6 Cost optimization

Using templates instead of many individual registrations reduces the maintenance cost of a growing resource library.

---

## 14. Summary

### 14.1 Key takeaways

- Resource registration uses the @mcp.resource() decorator to add a function as a discoverable resource.
- Resources can be registered as static or as templates matching the concepts covered in Module 6.
- Clear consistent URI naming makes a growing resource library easy to navigate.

### 14.2 Important points to remember

- Use templates instead of many individual static registrations for a family of related resources.
- Ensure template placeholder names exactly match the underlying function's parameters.
- The next lesson covers tool registration adding tools to a server.

### 14.3 Quick revision

Resource registration uses the @mcp.resource() decorator to turn a function into a discoverable resource whether static or template-based following the URI conventions covered in Module 6. The next lesson covers tool registration adding tools to a server.

