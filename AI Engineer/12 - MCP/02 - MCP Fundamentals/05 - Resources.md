# MCP Resources

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resources

The previous lesson covered tools the model controlled action primitive. This lesson covers resources the application controlled data primitive that gives an AI model access to context without requiring a tool call.

![A host application attaching a resource as context for the AI model](../images/resources/1785824518041-85692436.png)

*This diagram shows a resource as application controlled data attached as context.*

---

## 1. Introduction

### 1.1 What is it?

A resource is a piece of application controlled data that a server exposes identified by a URI that the host application can choose to attach as context for the AI model.

### 1.2 Why does it exist?

Resources exist to provide data as context without needing the AI model to explicitly decide to call a tool for every piece of information it might need.

### 1.3 Why should you learn it?

Many real MCP servers use resources heavily for data access so understanding when to use a resource instead of a tool is an important design skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A reference book left open on a desk provides background information without anyone needing to actively look something up in it. A resource works similarly providing background data that the application can attach as context without the AI model needing to explicitly request it through a tool call.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI coding assistant benefits from having the current file's content available as context automatically rather than needing the model to call a read_file tool for every single file it might reference. Resources solve this by letting the application attach relevant data directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without resources every piece of contextual data would need to flow through an explicit tool call adding unnecessary round trips for information the application already knows is relevant.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Resource | Application controlled data exposed by a server |
| URI | The unique identifier used to reference a specific resource |
| MIME type | The format of the content such as text/plain or application/json or image/png |
| Resource template | A URI pattern with placeholders such as notes://{name} listed by resources/templates/list |
| resources/read | The request a client sends to fetch the content of one URI |
| Blob | Binary content sent as base64 text |
| Subscription | A client asking to be told with notifications/resources/updated when a resource changes |

### 3.2 Fundamental principles

The host application decides what data to attach as context and a resource provides that data giving the AI model useful context automatically.

![A host application deciding what data to attach as context a resource providing that data and the result becoming context for the AI model](../images/resources/1785800702941-839151612.png)

*This application controlled flow is exactly what distinguishes a resource from a tool that is instead controlled by the AI model's own decision.*

### 3.3 Important components

- The URI. The unique address of the resource such as config://app-settings or file:///home/user/report.txt.
- The name and optional title and description. Labels the host shows to the user.
- The mimeType. The format of the content such as text/plain or application/json or image/png.
- The content. Either text or a base64 encoded blob for binary data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A server registers resources (fixed URIs) and resource templates (URIs with placeholders) and declares the resources capability.
> - A client discovers them with resources/list and resources/templates/list.
> - The host application or the user decides which ones are relevant to the current task.
> - The client sends resources/read with a URI and the host attaches the returned text or blob as context for the model.
> - If the client subscribed to a URI the server sends notifications/resources/updated when it changes.

### 4.2 Internal processing

A resource definition has a uri and a name. It can also have a title and a description and a mimeType and a size. When it is read each content item carries the uri and the mimeType and either text or a base64 blob. Resources can also carry annotations such as audience and priority that help the host decide what to include.

![A resource composed of a URI a name and a MIME type](../images/resources/1785800704570-457358654.png)

*This three part structure is exactly what every resource definition needs giving both the client and the host enough information to use it correctly.*

### 4.3 Data flow

Common resource examples include a file a configuration setting or a database schema each identified by its own distinct URI.

![file report pdf config settings and db schema as resource examples](../images/resources/1785800705989-141699854.png)

*These examples are exactly the kind of application controlled data a resource is meant to represent each addressable through its own URI.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A resource is application controlled meaning the host decides what to attach while a tool is model controlled meaning the AI model decides when to call it.

![A resource where the application decides what to attach compared with a tool where the model decides when to call](../images/resources/1785800707458-900685634.png)

*This contrast is exactly the same control model distinction introduced in the previous lesson now seen from the resource side.*

### 5.2 Component interaction

- The next lesson covers prompts (the user controlled template primitive) which complete the three core primitives.
- Module 6 MCP Resources covers URIs and templates and discovery and subscriptions and pagination in much more depth.
- Module 9 Context Management looks at how resource data flows into the model's context.

### 5.3 Scalability considerations

resources/list supports cursor based pagination so a server with thousands of items can return them page by page. Templates avoid listing every item at all. Module 6 covers both.

### 5.4 Where it fits in production

Production servers commonly use resources for file access configuration data and read-only reference information the AI model benefits from having available.

---

## 6. Examples

### 6.1 Beginner example

The simplest resource is one fixed value. This script reads it and prints the contents part of the resources/read result. Each item has the uri and a mimeType and either text or blob. The SDK chose text/plain because none was given.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("support")


@mcp.resource("config://support-hours")
def support_hours() -> str:
    """Hours when the support team is online"""
    return "Monday to Saturday 9 AM to 7 PM IST"


async def main():
    async with Client(mcp) as client:
        result = await client.read_resource("config://support-hours")
        contents = [c.model_dump(mode="json", by_alias=True, exclude_none=True) for c in result.contents]
        print(json.dumps({"contents": contents}, indent=2))


asyncio.run(main())
```

Output:

```text
{
  "contents": [
    {
      "uri": "config://support-hours",
      "mimeType": "text/plain",
      "text": "Monday to Saturday 9 AM to 7 PM IST"
    }
  ]
}
```

### 6.2 Intermediate example

Here the host side is shown. The host (not the model) chooses which resources to attach. It lists the repository files and picks the README and the file the user has open. It reads them and puts them in the system message. The model never had to call a tool.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("repo")

FILES = {
    "README.md": "Billing service for the Kirana app",
    "billing.py": "def gst(amount): return round(amount * 0.18, 2)",
    "tests.py": "assert gst(100) == 18.0",
}


@mcp.resource("repo://README.md", mime_type="text/markdown")
def readme() -> str:
    """Project readme"""
    return FILES["README.md"]


@mcp.resource("repo://billing.py", mime_type="text/x-python")
def billing() -> str:
    """Billing module"""
    return FILES["billing.py"]


@mcp.resource("repo://tests.py", mime_type="text/x-python")
def tests() -> str:
    """Unit tests"""
    return FILES["tests.py"]


async def build_context(client, open_file):
    listed = (await client.list_resources()).resources
    chosen = [r for r in listed if str(r.uri) in ("repo://README.md", f"repo://{open_file}")]
    parts = []
    for r in chosen:
        content = (await client.read_resource(r.uri)).contents[0].text
        parts.append(f"<file uri=\"{r.uri}\">\n{content}\n</file>")
    return "\n".join(parts)


async def main():
    async with Client(mcp) as client:
        context = await build_context(client, open_file="billing.py")
    messages = [
        {"role": "system", "content": "Use these files as context.\n" + context},
        {"role": "user", "content": "What GST rate does this code use?"},
    ]
    print(messages[0]["content"])


asyncio.run(main())
```

Output:

```text
Use these files as context.
<file uri="repo://README.md">
Billing service for the Kirana app
</file>
<file uri="repo://billing.py">
def gst(amount): return round(amount * 0.18, 2)
</file>
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant attaches the currently open file and the project README as resources when the user asks a question. The model gets that context without spending a tool call. If the user saves the file the server sends a resource updated notification and the host reads the new version before the next question.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete server with a static JSON resource and a resource template and a binary resource. The in memory client lists and reads them the way a host would. It runs with the MCP Python SDK 2.x.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

SETTINGS = {"theme": "dark", "language": "hi-IN", "max_upload_mb": 25}
NOTES = {"standup": "Ship the invoice fix by Friday", "ideas": "Add UPI autopay reminders"}

mcp = MCPServer("config")


@mcp.resource("config://app-settings", name="app-settings", mime_type="application/json")
def get_app_settings() -> str:
    """Current application settings as JSON"""
    return json.dumps(SETTINGS)


@mcp.resource("notes://{name}", mime_type="text/plain")
def get_note(name: str) -> str:
    """One team note by name"""
    return NOTES.get(name, "no such note")


@mcp.resource("images://logo", mime_type="image/png")
def get_logo() -> bytes:
    """The product logo as PNG bytes"""
    return b"\x89PNG\r\n\x1a\n"


async def main():
    async with Client(mcp) as client:
        for r in (await client.list_resources()).resources:
            print("resource:", r.uri, "|", r.name, "|", r.mime_type)
        for t in (await client.list_resource_templates()).resource_templates:
            print("template:", t.uri_template, "|", t.name)

        settings = await client.read_resource("config://app-settings")
        print("settings:", json.loads(settings.contents[0].text))

        note = await client.read_resource("notes://standup")
        print("note:", note.contents[0].text)

        logo = await client.read_resource("images://logo")
        print("logo blob (base64):", logo.contents[0].blob)


asyncio.run(main())
```

Output:

```text
resource: config://app-settings | app-settings | application/json
resource: images://logo | get_logo | image/png
template: notes://{name} | get_note
settings: {'theme': 'dark', 'language': 'hi-IN', 'max_upload_mb': 25}
note: Ship the invoice fix by Friday
logo blob (base64): iVBORw0KGgo=
```

### 7.2 Code explanation

- config://app-settings is a static resource with an explicit name and a JSON mime type.
- notes://{name} has a placeholder so the SDK registers it as a resource template. It appears in resources/templates/list and not in resources/list. The name in the URI is passed to the function.
- Returning bytes makes the content a blob. The SDK sends it as base64 text in the JSON message.
- list_resources and list_resource_templates and read_resource map to resources/list and resources/templates/list and resources/read.
- When no name is given the SDK uses the function name (get_logo) as the resource name.

### 7.3 Best coding practices

- Use clear structured URIs (for example config://app-settings or notes://{name}) that make it obvious what data a resource holds.
- Set mime_type so the host knows how to show or parse the content.
- Keep resource reads fast and free of side effects. They give context and must not trigger actions.
- Use a template for a family of similar items instead of registering each one by hand.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK. In 2.x the @mcp.resource() decorator lives on MCPServer. A URI with {placeholders} becomes a resource template. In 1.x the class was FastMCP.
- The official TypeScript SDK with server.registerResource and a ResourceTemplate class. Other languages have SDKs too.

### 8.2 Frameworks

Hosts decide how resources appear. Claude Desktop lets the user attach resources from its menu. Claude Code uses @ mentions. VS Code lets the user add them as chat context. The protocol leaves this choice to the host. LangChain's langchain-mcp-adapters package can also load MCP resources as documents.

### 8.3 Tools

MCP Inspector lets you browse and read a server's resources directly during development.

### 8.4 When to use each

Use a resource when the AI model needs read-only data as context and a tool when it needs to trigger an action or computation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Resources let an application attach relevant context automatically without an explicit tool call.
- Resource URIs give every piece of data a clear addressable identity.

### 9.2 Drawbacks

- Too many attached resources can consume significant context space unnecessarily.
- A server with many resources needs pagination covered in Module 6 to stay efficient.

### 9.3 Trade-offs

Resources trade the AI model's explicit decision-making present in tools for the host application's more predictable application-driven context selection.

### 9.4 Common mistakes

- Using a resource for something that actually needs to trigger an action that fits a tool better.
- Attaching too many resources as context crowding out space needed for the actual conversation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses resources for read-only reference-style data and reserves tools for anything with a side effect.

### 10.2 Optimization techniques

Use resource templates for large structured sets of related data instead of registering each individually.

### 10.3 Performance recommendations

Keep resource content reasonably sized since very large resources can consume excessive context space when attached.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Desktop lets the user attach resources from connected MCP servers to a chat in the same way as attaching a file. Claude Code lets the user mention a resource with the @ symbol to pull it into context.

### 11.2 Microsoft

VS Code supports MCP resources in Copilot Chat. The user can add a resource from a connected server as chat context.

### 11.3 GitHub

The GitHub MCP server exposes repository content as resource templates such as repo://{owner}/{repo}/contents{/path*} so a host can read files directly.

### 11.4 Reference servers

The Everything reference server in the modelcontextprotocol servers repository exposes many sample text and binary resources and supports subscriptions. It is useful for testing a client.

### 11.5 Database servers

Database MCP servers often expose table schemas as resources and keep queries as tools. The model sees the schema as context and calls a tool only when it needs rows.

### 11.6 Documentation servers

Teams often wrap internal docs and runbooks as resources so an on call assistant can attach the right runbook when an alert fires.

### 11.7 Production architecture

A typical production server exposes a curated set of resources for the data an AI model most commonly needs as background context.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server exposing two resources and test reading each one through MCP Inspector.

### 12.2 Step-by-step implementation

1. Define a static resource exposing a fixed piece of configuration data.
2. Define a second resource exposing dynamic computed data.
3. List both resources through MCP Inspector.
4. Read each resource and confirm its content matches what the server provides.

### 12.3 Production-ready approach

A production-ready approach curates which resources exist carefully avoiding an overwhelming set that could crowd out useful context space.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is stale data. The host read a resource once and cached it but the underlying file changed. If the client subscribed with resources/subscribe the server should send notifications/resources/updated for that URI so the host reads it again. If the server never sends it the host keeps old context.

### 13.2 Debugging techniques

When a resource seems outdated open it in MCP Inspector and read it twice. If the content changes there the server is fine and the host is caching. If it does not change the server's read function is returning cached data.

### 13.3 Monitoring

Track how often each resource gets read useful for identifying which ones are genuinely valuable context versus rarely used.

### 13.4 Logging

Log every resource read request making it easier to trace exactly what context an AI model had access to during a given interaction.

### 13.5 Security

Resources can expose sensitive data just as easily as tools. Check permissions on every read and not only on list. For file based resources validate the URI so a template such as file://{path} cannot be used to read ../../ paths outside the allowed folder (the Python SDK rejects path traversal in template values by default). Also remember that resource content goes into the model's context. Text inside a document can carry prompt injection.

### 13.6 Cost optimization

Keep resource content focused and reasonably sized since every attached resource adds to the context the AI model must process.

---

## 14. Summary

### 14.1 Key takeaways

- A resource is application controlled data exposed by a server and identified by a URI.
- A resource has a uri and a name and can have a title and a description and a mimeType.
- Clients find resources with resources/list and resources/templates/list and fetch them with resources/read. Content is either text or a base64 blob.
- The host application (or the user) decides which resources to attach as context for the model.

### 14.2 Important points to remember

- Resources are application controlled while tools are model controlled.
- Use resources for read only context and tools for anything with a side effect.
- Servers can tell clients about changes with list_changed and with updated notifications for subscribed resources.
- The next lesson covers prompts (the user controlled template primitive) which complete the three core primitives.

### 14.3 Quick revision

A resource is application controlled data identified by a URI. The host lists it with resources/list and reads it with resources/read and attaches it as context for the model without a tool call. The next lesson covers prompts which complete the three core MCP primitives.

