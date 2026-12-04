# Resource Pagination

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resource-pagination

The previous lesson covered reading resources. This lesson covers resource pagination the mechanism that lets a server expose a very large number of resources without returning them all in one massive discovery response.

![A resource list split across page 1 page 2 and page 3 each with 50 resources](../images/resource-pagination/1785825686807-928612641.png)

*A long list split into pages.*

---

## 1. Introduction

### 1.1 What is it?

Resource pagination splits a long resources/list response into pages. The server returns one page plus a nextCursor string. The client sends that cursor back to get the next page and stops when a response has no nextCursor. The same mechanism works for resources/templates/list tools/list and prompts/list.

### 1.2 Why does it exist?

A server that lists every file in a large repository or every invoice in a billing system could have tens of thousands of concrete resources. Returning them all in one response would be slow and memory heavy for both sides. Paging keeps each response small.

### 1.3 Why should you learn it?

Every client must follow nextCursor or it will silently miss resources on servers that page. Every server with a large or growing list should page its responses. Getting either side wrong causes bugs that only appear once data grows.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A search engine returns results in pages of ten rather than dumping millions of matches onto one screen at once. Resource pagination works the same way returning a manageable page of resources at a time instead of everything at once.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A document management server lists every PDF in a company archive as its own resource with a name and description. With fifty thousand documents one resources/list response would be many megabytes and would stall the client on every connect.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without pagination a server with a large resource set would face a difficult choice between an impractically slow response or limiting what it can expose at all.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Page | One chunk of a longer list |
| Cursor | An opaque string from the server that marks where the next page starts |
| nextCursor | The field in a list result that holds the cursor for the next page. It is missing on the last page |
| Page size | How many items one page holds. The server decides it and the client must not assume a fixed number |
| Invalid cursor | A cursor the server did not issue or no longer accepts. Servers should reply with error -32602 Invalid params |

### 3.2 Fundamental principles

Without pagination a server with ten thousand resources would need to return one giant response that is slow and memory heavy for both sides.

![Ten thousand resources in one giant response that is slow and memory heavy](../images/resource-pagination/1785825688555-853282480.png)

*Ten thousand resources in one response is slow and memory heavy.*

### 3.3 Important components

- Pages covered in this lesson as manageable chunks of a longer list.
- The cursor covered here as an opaque token chosen by the server.
- The missing nextCursor covered here as the end of list signal.
- Cursor design on the server covered here: offset cursors versus cursors based on the last key seen.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client sends an initial resources/list request with no cursor.
> - The server returns the first page of resources along with a next cursor if more remain.
> - The client sends another request this time including that cursor.
> - This repeats until a response arrives with no next cursor signaling the full list has been retrieved.

### 4.2 Internal processing

A request with no cursor returns page one plus a next cursor and a follow-up request using that cursor returns page two plus its own next cursor.

![A request with no cursor returning page 1 plus a next cursor and a request with that cursor returning page 2 plus its own next cursor](../images/resource-pagination/1785825690160-544778077.png)

*Each page carries the cursor for the next one.*

### 4.3 Data flow

When a response arrives with no next cursor at all the client knows it has reached the last page and should stop requesting more.

![The last page having no next cursor in its response letting the client know to stop](../images/resource-pagination/1785825691702-865528768.png)

*No nextCursor means this is the last page.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A paginated resource list flows from the server through the client to the host fetched page by page rather than all at once.

![A host connecting through a client to a server exposing a paginated resource list fetched page by page](../images/resource-pagination/1785825693343-579134316.png)

*The host fetches a long list page by page.*

### 5.2 Component interaction

- The next lesson covers resource versioning which tracks changes to resource content over time.
- Resource discovery covered earlier in this module uses pagination for both resources/list and resources/templates/list.
- The same cursor rules apply to tools/list in Module 7 and prompts/list in Module 8.

### 5.3 Scalability considerations

Pagination is precisely what lets a server scale to an arbitrarily large resource set without ever needing to return everything in one response.

### 5.4 Where it fits in production

Any production server that lists a large or growing number of concrete resources such as files records or documents should page its list responses. Servers that expose a family of items through one template do not need to because the template is a single entry.

---

## 6. Examples

### 6.1 Beginner example

A small server fits in one page. The result simply has no next cursor.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("small-server")


@mcp.resource("info://version")
def version() -> str:
    return "1.0.0"


@mcp.resource("info://changelog")
def changelog() -> str:
    return "1.0.0: first release"


async def main():
    async with Client(mcp) as client:
        page = await client.list_resources()
        print("resources:", [r.uri for r in page.resources])
        print("next_cursor:", page.next_cursor)


asyncio.run(main())
```

```text
resources: ['info://version', 'info://changelog']
next_cursor: None
```

The high level MCPServer returns every registered resource in one response. To page a list yourself use the low level Server class as the next example does.

### 6.2 Intermediate example

A low level server with ten invoices and a page size of four. The cursor is base64 encoded JSON holding an offset. The client loops until next_cursor is empty and then sends a made up cursor to see the error.

```python
import asyncio
import base64
import json

from mcp import Client, types
from mcp.server import Server
from mcp.shared.exceptions import MCPError

INVOICES = [f"INV-2026-{n:04d}" for n in range(1, 11)]
PAGE_SIZE = 4


def encode_cursor(offset: int) -> str:
    return base64.urlsafe_b64encode(json.dumps({"o": offset}).encode()).decode()


def decode_cursor(cursor: str | None) -> int:
    if cursor is None:
        return 0
    try:
        offset = json.loads(base64.urlsafe_b64decode(cursor.encode()))["o"]
    except Exception:
        raise MCPError(code=types.INVALID_PARAMS, message="invalid cursor")
    if not isinstance(offset, int) or not 0 <= offset < len(INVOICES):
        raise MCPError(code=types.INVALID_PARAMS, message="invalid cursor")
    return offset


async def list_resources(ctx, params: types.PaginatedRequestParams | None) -> types.ListResourcesResult:
    start = decode_cursor(params.cursor if params else None)
    end = start + PAGE_SIZE
    page = [
        types.Resource(uri=f"billing://invoices/{inv}", name=inv, mime_type="application/json")
        for inv in INVOICES[start:end]
    ]
    next_cursor = encode_cursor(end) if end < len(INVOICES) else None
    return types.ListResourcesResult(resources=page, next_cursor=next_cursor)


server = Server("billing", on_list_resources=list_resources)


async def list_all(client: Client) -> list:
    everything, cursor, pages = [], None, 0
    while True:
        result = await client.list_resources(cursor=cursor)
        pages += 1
        everything.extend(result.resources)
        print(f"page {pages}: {[r.name for r in result.resources]} next={result.next_cursor}")
        cursor = result.next_cursor
        if not cursor:
            return everything


async def main():
    async with Client(server) as client:
        resources = await list_all(client)
        print("total:", len(resources))
        try:
            await client.list_resources(cursor="not-a-real-cursor")
        except MCPError as e:
            print("bad cursor:", e.error.code, e.error.message)


if __name__ == "__main__":
    asyncio.run(main())
```

```text
page 1: ['INV-2026-0001', 'INV-2026-0002', 'INV-2026-0003', 'INV-2026-0004'] next=eyJvIjogNH0=
page 2: ['INV-2026-0005', 'INV-2026-0006', 'INV-2026-0007', 'INV-2026-0008'] next=eyJvIjogOH0=
page 3: ['INV-2026-0009', 'INV-2026-0010'] next=None
total: 10
bad cursor: -32602 invalid cursor
```

The client never looked inside the cursor. It only passed it back. The bad cursor was rejected with -32602 which is the error the specification recommends for an invalid cursor.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production file system server exposing tens of thousands of files paginates its discovery response letting a client retrieve a manageable page at a time instead of one enormous slow response.

---

## 7. Code Implementation

### 7.1 Complete implementation

Offset cursors have a weakness: if items are inserted while a client is paging an item can be skipped or seen twice. This complete server uses a keyset cursor instead. The cursor stores the last id seen and the next page starts after it. It also handles resources/read so the listed invoices can be fetched.

```python
import asyncio
import base64
import json

from mcp import Client, types
from mcp.server import Server
from mcp.shared.exceptions import MCPError

PAGE_SIZE = 3
INVOICES = {f"INV-{n:04d}": {"amount_inr": 1000 * n} for n in (1, 2, 3, 5, 6, 7, 8)}


def encode_cursor(last_id: str) -> str:
    return base64.urlsafe_b64encode(json.dumps({"after": last_id}).encode()).decode()


def decode_cursor(cursor: str | None) -> str | None:
    if cursor is None:
        return None
    try:
        return json.loads(base64.urlsafe_b64decode(cursor.encode()))["after"]
    except Exception:
        raise MCPError(code=types.INVALID_PARAMS, message="invalid cursor")


async def list_resources(ctx, params: types.PaginatedRequestParams | None) -> types.ListResourcesResult:
    after = decode_cursor(params.cursor if params else None)
    ids = sorted(i for i in INVOICES if after is None or i > after)
    page = ids[:PAGE_SIZE]
    has_more = len(ids) > PAGE_SIZE
    return types.ListResourcesResult(
        resources=[
            types.Resource(uri=f"billing://invoices/{i}", name=i, mime_type="application/json") for i in page
        ],
        next_cursor=encode_cursor(page[-1]) if has_more else None,
    )


async def read_resource(ctx, params: types.ReadResourceRequestParams) -> types.ReadResourceResult:
    invoice_id = str(params.uri).removeprefix("billing://invoices/")
    if invoice_id not in INVOICES:
        raise MCPError(code=types.INVALID_PARAMS, message=f"unknown invoice {invoice_id}")
    return types.ReadResourceResult(
        contents=[
            types.TextResourceContents(
                uri=str(params.uri), mime_type="application/json", text=json.dumps(INVOICES[invoice_id])
            )
        ]
    )


server = Server("billing", on_list_resources=list_resources, on_read_resource=read_resource)


async def main():
    async with Client(server) as client:
        seen, cursor, page_no = [], None, 0
        while True:
            result = await client.list_resources(cursor=cursor)
            page_no += 1
            names = [r.name for r in result.resources]
            print(f"page {page_no}: {names}")
            seen.extend(names)
            if page_no == 1:
                INVOICES["INV-0004"] = {"amount_inr": 4000}
                INVOICES["INV-0000"] = {"amount_inr": 0}
                print("  (INV-0004 and INV-0000 were added while we were paging)")
            cursor = result.next_cursor
            if not cursor:
                break
        print("duplicates:", len(seen) - len(set(seen)))

        invoice = await client.read_resource("billing://invoices/INV-0004")
        print("read INV-0004:", invoice.contents[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

```text
page 1: ['INV-0001', 'INV-0002', 'INV-0003']
  (INV-0004 and INV-0000 were added while we were paging)
page 2: ['INV-0004', 'INV-0005', 'INV-0006']
page 3: ['INV-0007', 'INV-0008']
duplicates: 0
read INV-0004: {"amount_inr": 4000}
```

### 7.2 Code explanation

- Server is the low level class in SDK 2. Handlers are passed to the constructor as on_list_resources and on_read_resource.
- The cursor holds the last id returned. The next page takes ids greater than it so an insert earlier in the list cannot shift later pages.
- INV-0004 was added after page one and still appeared on page two. INV-0000 sorts before the cursor so this walk did not see it. A server that must report such changes sends a list changed notification so the client runs discovery again.
- The cursor is base64 so clients treat it as an opaque string. It is not a security feature so the server still validates it.
- Invalid cursors raise MCPError with INVALID_PARAMS which becomes JSON-RPC error -32602.

### 7.3 Best coding practices

- On the client always loop until nextCursor is missing and never assume a fixed number of pages or page size.
- Treat cursors as opaque and never build or edit them on the client.
- On the server prefer keyset cursors over offsets for data that changes.
- Validate every incoming cursor and reject anything you did not issue with -32602.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official Python SDK. Client.list_resources(cursor=...) returns next_cursor and the low level Server lets you implement paging in on_list_resources.
- The official TypeScript SDK where listResources takes a cursor and returns nextCursor.

### 8.2 Frameworks

Host frameworks commonly abstract pagination entirely exposing a simple way to iterate over an entire resource list.

### 8.3 Tools

MCP Inspector shows when a list response has a next cursor and lets you load the following page during manual testing.

### 8.4 When to use each

Implement pagination for any server whose resource set could realistically grow large and skip it for genuinely small fixed sets.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Pagination lets a server expose an arbitrarily large resource set efficiently.
- It keeps individual responses small fast and memory-friendly for both client and server.

### 9.2 Drawbacks

- Pagination adds implementation complexity compared to a single simple response.
- Walking through many pages to retrieve a full list takes more round trips than one large response would.

### 9.3 Trade-offs

Pagination trades some added round trip overhead for significantly better scalability and resource efficiency at large data set sizes.

### 9.4 Common mistakes

- Assuming a fixed number of pages instead of checking for the presence of a next cursor.
- Not implementing pagination at all for a resource set that later grows unexpectedly large.

---

## 10. Best Practices

### 10.1 Industry standards

Cursor based pagination is standard practice for large list APIs and MCP follows it. Servers pick the page size and keep cursors opaque. Clients loop until no cursor is returned.

### 10.2 Optimization techniques

Choose a reasonable page size that balances round trip count against response size for your specific use case.

### 10.3 Performance recommendations

Keep cursor generation and lookup efficient on the server side since it runs on every single paginated request.

---

## 11. Real Company Usage

### 11.1 MCP specification

The specification defines cursor based pagination for resources/list resources/templates/list tools/list and prompts/list. It says the server decides page size and clients must treat cursors as opaque.

### 11.2 Everything reference server

The Everything test server pages its list of sample resources so client developers can check that their loop follows nextCursor to the end.

### 11.3 MCP Python SDK

The low level Server in the official Python SDK passes the incoming cursor to your on_list_resources handler and sends back whatever next_cursor you return.

### 11.4 GitHub MCP server

GitHub's official MCP server avoids listing every repository file as its own resource. It uses templates instead which keeps its resources/list response small.

### 11.5 Web API practice

Large public APIs page lists the same way. Slack's Web API returns an opaque next_cursor and Stripe pages lists with a starting_after object id which is the keyset idea used in section 7.

### 11.6 Production architecture

A typical production server implements pagination for any resource set that could realistically grow beyond a single manageable response.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server that lists many concrete resources in pages and a client that walks every page.

### 12.2 Step-by-step implementation

1. Create a low level server that exposes a few hundred invoices as individual resources.
2. Implement on_list_resources with a page size of 50 and a keyset cursor.
3. Write a client that follows next_cursor until it is missing and counts the resources.
4. Send an invalid cursor and confirm the server returns error -32602.

### 12.3 Production-ready approach

A production-ready approach always checks for a next cursor rather than assuming a fixed page count and chooses a page size appropriate to the actual data set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a client that reads only the first page because it never checks next_cursor so resources past page one quietly disappear. On the server side an offset cursor over changing data can skip or repeat items when rows are inserted during a walk.

### 13.2 Debugging techniques

When a resource seems missing from a discovery result check whether the client actually walked through every available page.

### 13.3 Monitoring

Track the total number of pages fetched during discovery useful for understanding how large a server's resource set has actually grown.

### 13.4 Logging

Log each page request and its cursor making pagination-related issues easier to trace.

### 13.5 Security

Treat cursors as opaque tokens never accepting a client-supplied cursor that was not actually issued by the server itself.

### 13.6 Cost optimization

Choosing an appropriate page size balances round trip overhead against response size optimizing overall efficiency.

---

## 14. Summary

### 14.1 Key takeaways

- Pagination splits a long list response into pages linked by an opaque cursor.
- A missing nextCursor means the last page and the server decides the page size.
- Servers that list many concrete resources need pagination. A template is listed once and does not.

### 14.2 Important points to remember

- Always check for a next cursor rather than assuming a fixed number of pages.
- Treat cursors as opaque values never constructing or modifying them manually.
- The next lesson covers resource versioning tracking changes to resource content over time.

### 14.3 Quick revision

Resource pagination splits a large resource list into manageable pages using a cursor with a missing next cursor signaling the final page. The next lesson covers resource versioning tracking changes to resource content over time.

