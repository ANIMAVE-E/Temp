# Resource Discovery

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resource-discovery

The previous lesson covered resource templates generating many related URIs. This lesson covers resource discovery examining exactly how a client learns what resources and templates a server actually exposes.

![A client sending a resources list request to a server and the server responding with a resource list](../images/resource-discovery/1785825403036-351869936.png)

*The client asks for the list and the server answers with its resources.*

---

## 1. Introduction

### 1.1 What is it?

Resource discovery is how a client learns what a server offers. It uses two separate requests: resources/list returns the concrete resources and resources/templates/list returns the URI templates. Clients usually run both right after the initialize handshake and run them again when the server says its list has changed.

### 1.2 Why does it exist?

Discovery exists so a host knows exactly what data is available from a server without needing that information hardcoded in advance.

### 1.3 Why should you learn it?

Understanding discovery clearly explains how a host decides which resources are even candidates for being attached as context.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Walking into a library and checking the catalog before looking for a specific book is far more efficient than wandering the shelves blindly. Resource discovery gives a client this same catalog a clear list of what is actually available before deciding what to read.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A host application connecting to an unfamiliar server has no way of knowing what data it exposes without asking and resource discovery is exactly the mechanism that answers this question.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without discovery a host would need every resource URI hardcoded in advance breaking the moment a server added or removed anything.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| resources/list | The request that returns concrete resources each with a URI and name and optional title description MIME type size and annotations |
| resources/templates/list | The separate request that returns URI templates such as support://tickets/{ticket_id} |
| listChanged | A flag in the server's resources capability saying it will send a notification when the list changes |
| notifications/resources/list_changed | The message a server sends when resources were added or removed |
| Annotations | Optional hints on a resource: audience (user or assistant) priority from 0 to 1 and lastModified |
| Selective attachment | The host choosing which discovered resources are actually relevant |

### 3.2 Fundamental principles

Each entry in a discovery response gives the URI and name and can add a title a description a MIME type a size in bytes and annotations. The host uses this metadata to decide relevance without reading the content. Good descriptions on the server side therefore make discovery far more useful.

![A discovery response made up of URI name description and MIME type](../images/resource-discovery/1785825404943-159248451.png)

*Each entry carries a URI a name a description and a MIME type.*

### 3.3 Important components

- The resources/list and resources/templates/list requests covered in this lesson.
- The metadata fields and annotations that each entry can carry.
- The list changed notification that tells a client to run discovery again.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - After initialize the client checks that the server declared the resources capability.
> - It sends resources/list and follows nextCursor until there are no more pages.
> - It sends resources/templates/list in the same way.
> - The host reviews the metadata and decides which resources are relevant to the task.
> - The host reads only the relevant ones.
> - If the server declared listChanged it may later send notifications/resources/list_changed and the client runs discovery again.

### 4.2 Internal processing

Discovery typically happens right after connect and initialize before any resources actually get read.

![Connect initialize discover resources and read as needed](../images/resource-discovery/1785825406679-639036038.png)

*Connect then initialize then discover then read only what is needed.*

### 4.3 Data flow

The host filters the discovered resource list attaching only the ones actually relevant to the current context rather than everything a server exposes.

![A host filtering discovered resources and attaching only relevant ones](../images/resource-discovery/1785825408255-657350080.png)

*The host filters the list and attaches only what is relevant.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The full discovery flow runs from host through client to server returning a resource list the host then decides how to use.

![A host connecting through a client to a server receiving a resource list and deciding what to use](../images/resource-discovery/1785825409737-68291319.png)

*Discovery runs from the host through the client to the server and back.*

### 5.2 Component interaction

- The next lesson covers reading resources the read operation that follows discovery.
- Resource pagination later in this module explains the nextCursor field used by both list requests.
- Resource templates covered in the previous lesson are discovered through resources/templates/list.

### 5.3 Scalability considerations

A server exposing many resources should page its list responses. Pagination is covered two lessons from now after reading resources.

### 5.4 Where it fits in production

Every production MCP client performs resource discovery typically once per session right after connecting to a server.

---

## 6. Examples

### 6.1 Beginner example

A school portal server with two resources. The client runs resources/list and prints the metadata a host would use to decide what to attach.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("school-portal")


@mcp.resource(
    "school://timetable/class-10",
    title="Class 10 timetable",
    description="Weekly period plan for class 10",
    mime_type="text/csv",
)
def timetable() -> str:
    return "day,period1,period2\nMon,Maths,Science"


@mcp.resource(
    "school://notices/latest",
    title="Latest notice",
    description="Most recent circular sent to parents",
)
def latest_notice() -> str:
    return "School closed on Friday for Diwali."


async def main():
    async with Client(mcp) as client:
        listing = await client.list_resources()
        for r in listing.resources:
            print(f"uri={r.uri}")
            print(f"  name={r.name} title={r.title}")
            print(f"  description={r.description} mime={r.mime_type}")


asyncio.run(main())
```

```text
uri=school://timetable/class-10
  name=timetable title=Class 10 timetable
  description=Weekly period plan for class 10 mime=text/csv
uri=school://notices/latest
  name=latest_notice title=Latest notice
  description=Most recent circular sent to parents mime=text/plain
```

The name defaults to the function name. title and description come from the decorator or the docstring. The second resource has no mime_type so the SDK reports text/plain.

### 6.2 Intermediate example

Resources and templates come from separate requests. This server also adds a new resource at runtime and sends a list changed notification. The client listens for it and runs discovery again.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer
from mcp.server.mcpserver.resources import TextResource

mcp = MCPServer("reports")


@mcp.resource("reports://sales/2026-10", mime_type="text/csv")
def october_sales() -> str:
    """October 2026 sales by city"""
    return "city,sales\nJaipur,410000"


@mcp.resource("reports://sales/{month}", mime_type="text/csv")
def sales_for_month(month: str) -> str:
    """Sales by city for any month written as YYYY-MM"""
    return f"city,sales\nJaipur,0 ({month})"


@mcp.tool()
async def publish_report(month: str, ctx: Context) -> str:
    """Publish a new monthly report and tell clients the resource list changed."""
    ctx.mcp_server.add_resource(
        TextResource(uri=f"reports://sales/{month}", name=f"sales-{month}", text="city,sales", mime_type="text/csv")
    )
    await ctx.notify_resources_changed()
    return f"published {month}"


async def main():
    async with Client(mcp) as client:
        resources = await client.list_resources()
        templates = await client.list_resource_templates()
        print("resources:", [r.uri for r in resources.resources])
        print("templates:", [t.uri_template for t in templates.resource_templates])

        async with client.listen(resources_list_changed=True) as sub:
            await client.call_tool("publish_report", {"month": "2026-11"})
            async for event in sub:
                print("event:", type(event).__name__)
                break

        resources = await client.list_resources()
        print("resources:", [r.uri for r in resources.resources])


asyncio.run(main())
```

```text
resources: ['reports://sales/2026-10']
templates: ['reports://sales/{month}']
event: ResourcesListChanged
resources: ['reports://sales/2026-10', 'reports://sales/2026-11']
```

client.listen is the SDK 2 way of receiving change events on the newest protocol version. Older protocol versions deliver the same notifications/resources/list_changed message without a listen request when the server declares listChanged.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant discovers a project's available resources at the start of a session then selectively attaches only the currently relevant files as context throughout the rest of that session.

---

## 7. Code Implementation

### 7.1 Complete implementation

A complete discovery helper for a support desk. It walks every page of both list requests and then picks text resources meant for the model using the audience and priority annotations.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.types import Annotations

mcp = MCPServer("support-desk")


@mcp.resource(
    "support://faq/refunds",
    description="Refund rules agents quote to customers",
    mime_type="text/markdown",
    annotations=Annotations(audience=["assistant"], priority=0.9),
)
def refund_faq() -> str:
    return "Refunds go back to the original UPI or card within 5 to 7 working days."


@mcp.resource(
    "support://faq/delivery",
    description="Delivery timelines by city tier",
    mime_type="text/markdown",
    annotations=Annotations(audience=["assistant"], priority=0.6),
)
def delivery_faq() -> str:
    return "Metro cities get delivery in 2 days and others in 4 days."


@mcp.resource(
    "support://dashboards/sla.png",
    description="SLA chart for managers",
    mime_type="image/png",
    annotations=Annotations(audience=["user"], priority=0.3),
)
def sla_chart() -> bytes:
    return b"\x89PNG\r\n\x1a\n"


@mcp.resource("support://tickets/{ticket_id}", mime_type="application/json")
def ticket(ticket_id: str) -> str:
    """One support ticket by id"""
    return '{"id": "%s", "status": "open"}' % ticket_id


async def discover(client: Client) -> tuple[list, list]:
    """Collect every resource and template, following nextCursor until it is empty."""
    resources, cursor = [], None
    while True:
        page = await client.list_resources(cursor=cursor)
        resources.extend(page.resources)
        cursor = page.next_cursor
        if not cursor:
            break
    templates, cursor = [], None
    while True:
        page = await client.list_resource_templates(cursor=cursor)
        templates.extend(page.resource_templates)
        cursor = page.next_cursor
        if not cursor:
            break
    return resources, templates


def pick_for_model(resources: list, min_priority: float = 0.5) -> list:
    """Keep text resources meant for the model, most important first."""
    chosen = []
    for r in resources:
        notes = r.annotations
        if not (r.mime_type or "").startswith("text/"):
            continue
        if notes and notes.audience and "assistant" not in notes.audience:
            continue
        priority = notes.priority if notes and notes.priority is not None else 0.5
        if priority >= min_priority:
            chosen.append((priority, r))
    return [r for _, r in sorted(chosen, key=lambda pair: pair[0], reverse=True)]


async def main():
    async with Client(mcp) as client:
        resources, templates = await discover(client)
        print(f"found {len(resources)} resources and {len(templates)} template(s)")
        for t in templates:
            print("template:", t.uri_template)
        for r in pick_for_model(resources):
            print(f"attach {r.uri} (priority {r.annotations.priority})")


if __name__ == "__main__":
    asyncio.run(main())
```

```text
found 3 resources and 1 template(s)
template: support://tickets/{ticket_id}
attach support://faq/refunds (priority 0.9)
attach support://faq/delivery (priority 0.6)
```

### 7.2 Code explanation

- discover follows next_cursor on both list calls so it works whether the server pages its results or not.
- Annotations let the server say who a resource is for. audience assistant means it is useful to the model and priority 1 means most important.
- pick_for_model skips the PNG because it is not text and skips anything whose audience excludes the assistant then sorts by priority.
- The template is reported separately. A host would show it to the user to fill in a ticket id rather than attach it.

### 7.3 Best coding practices

- Run discovery once per session and again only when a list changed notification arrives.
- Always follow nextCursor instead of assuming one response holds everything.
- Filter on metadata before reading anything so context stays focused.
- On the server write clear descriptions and set annotations so hosts can filter well.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official Python SDK where Client has list_resources() and list_resource_templates() both taking a cursor.
- The official TypeScript SDK whose Client has listResources() and listResourceTemplates().

### 8.2 Frameworks

Agent frameworks treat resources differently from tools. For example the langchain-mcp-adapters package can load resources from MCP servers as LangChain blob objects but your code still decides which ones to pass to the agent. Tools on the other hand are usually handed to the agent automatically.

### 8.3 Tools

MCP Inspector runs both list requests when you open its Resources tab and shows resources and templates separately with their metadata.

### 8.4 When to use each

Perform discovery once per session and cache the result re-discovering only when a relevant notification signals a change.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Discovery lets a host learn about available resources dynamically without hardcoding them in advance.
- It supports selective attachment keeping context focused on what is actually relevant.

### 9.2 Drawbacks

- A very large discovery response is slow to process without pagination which is covered later in this module.
- Re-running discovery without a reason adds avoidable overhead compared with caching the result.

### 9.3 Trade-offs

Discovery trades a small upfront cost for the flexibility of not needing every resource hardcoded in the client.

### 9.4 Common mistakes

- Re-running discovery before every single resource read instead of caching the result for the session.
- Attaching every discovered resource indiscriminately instead of filtering for actual relevance.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice performs discovery once per session and refreshes it only when a relevant change notification arrives.

### 10.2 Optimization techniques

Filter discovered resources by relevance before attaching any of them avoiding unnecessary context bloat.

### 10.3 Performance recommendations

Cache discovery results for the session and refresh them on a list changed notification. Servers with a very large number of resources should page their responses as the pagination lesson later in this module shows.

---

## 11. Real Company Usage

### 11.1 Claude Desktop

Claude Desktop runs discovery on each connected server and shows the resources in its attachment menu so the user can pick what to add to a chat.

### 11.2 VS Code

VS Code lists resources from all configured MCP servers in its MCP: Browse Resources command and in the chat context picker.

### 11.3 MCP Inspector

MCP Inspector's Resources tab has separate List Resources and List Templates buttons which map directly to the two discovery requests.

### 11.4 GitHub MCP server

GitHub's official MCP server mainly offers templates for repository contents so discovery returns patterns rather than one entry per file.

### 11.5 Everything reference server

The Everything test server returns its many sample resources in pages so it is a handy server to test that your discovery loop follows nextCursor.

### 11.6 Production architecture

A typical production host discovers resources once per session filters them for relevance and refreshes only when notified of a change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that discovers a server's resources and filters them by relevance before reading any.

### 12.2 Step-by-step implementation

1. Build a server exposing four different resources.
2. Write a client that discovers all four through resources/list.
3. Filter the discovered list down to only the resources relevant to a specific keyword.
4. Read only the filtered relevant resources.

### 12.3 Production-ready approach

A production-ready approach caches discovery results for the session and filters deliberately before attaching anything as context.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a client using a stale cached discovery result after a server has actually added or removed resources.

### 13.2 Debugging techniques

When an expected resource seems missing verify whether the client's discovery cache is actually up to date.

### 13.3 Monitoring

Track discovery response size over time watching for it growing large enough to need pagination.

### 13.4 Logging

Log every discovery response making it easy to audit exactly what resources were available at a given point in time.

### 13.5 Security

Ensure discovery itself does not leak information about resources a given client should not even know exist covered further in resource security.

### 13.6 Cost optimization

Caching discovery results avoids the redundant cost of repeatedly listing resources that have not actually changed.

---

## 14. Summary

### 14.1 Key takeaways

- Resource discovery lets a client learn what resources and templates a server exposes.
- A discovery response includes each resource's URI name description and MIME type.
- A host selectively attaches only relevant discovered resources as context.

### 14.2 Important points to remember

- Cache discovery results for the session and refresh them on a list changed notification.
- Resources and templates come from two separate requests.
- The next lesson covers reading resources the read operation that follows discovery.

### 14.3 Quick revision

Resource discovery lets a client learn what resources a server exposes through a resources/list request with the host then selectively attaching only relevant ones as context. The next lesson covers reading resources the actual read operation that follows discovery.

