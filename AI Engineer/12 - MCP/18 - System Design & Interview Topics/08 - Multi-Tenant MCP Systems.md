# Multi-Tenant MCP Systems

*AI Engineer › MCP › System Design & Interview Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/multi-tenant-mcp-systems

The previous lesson covered security challenges in MCP including authentication and authorization and the AI specific threats. This lesson applies those ideas to a common design problem: building an MCP server that safely serves many separate customers or tenants from the same shared infrastructure.

![Two different tenants both calling the same shared MCP server each only ever seeing their own data with a tenant boundary enforced in between](../images/multi-tenant-mcp-systems/1785840657463-884773091.png)

*The whole point of multi-tenancy is that tenant A and tenant B never see each other data even though they share the same server.*

---

## 1. Introduction

### 1.1 What is it?

A multi-tenant MCP system is a single MCP server or fleet of servers that serves many separate customers or organisations. Each tenant's data and permissions and usage stay completely isolated from every other tenant. Think of one Zoho or Freshworks style SaaS product exposing an MCP server that thousands of companies connect their AI assistants to.

### 1.2 Why does it exist?

It exists because running a separate server per customer is expensive and hard to operate at scale. Multi-tenancy lets one well-built system serve many customers as long as isolation between them is airtight.

### 1.3 Why should you learn it?

Almost every SaaS product that ships an MCP server has to solve this problem. It extends the authentication and authorization and scaling topics covered earlier in this module and in the Authentication and Security module. It is also a favourite follow up question after any MCP system design answer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A SaaS company adds MCP support for its customers**
> 
> A SaaS helpdesk company wants to expose an MCP server so that each customer's AI assistant can search that customer's own tickets. Deploying a separate server for every customer would be a huge operational burden. Instead they build one server that scopes every request to the calling customer's tenant.

### 2.2 Business problem

> 💡 **Data leaking between customers is an existential risk**
> 
> If tenant isolation has even one gap then one customer could see another customer's data through the shared server. For a SaaS business that kind of leak means lost trust and lost contracts and legal exposure under laws such as India's DPDP Act. That is why isolation has to be designed carefully rather than assumed.

### 2.3 Why this concept is needed

> 💡 **Shared infrastructure needs an explicit isolation boundary**
> 
> Nothing about sharing a server automatically isolates tenants. Every query and every rate limit and every cache and every vector index has to be deliberately scoped to a tenant. Otherwise isolation breaks the first time someone forgets a filter.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tenant | A single customer or organization using the shared system |
| Tenant isolation | Guaranteeing one tenant cannot access another tenant's data or resources |
| Tenant id | A value identifying which tenant a request belongs to |
| Per-tenant rate limiting | Limiting usage per tenant so one tenant cannot starve another |
| Noisy neighbor | A tenant whose heavy usage degrades service for other tenants on shared infrastructure |
| Data partitioning | The strategy used to physically or logically separate tenant data |
| Tenant claim | A field inside the verified access token such as tenant_id that says which tenant the caller belongs to |
| Row-level security | A database feature such as PostgreSQL RLS that filters rows by tenant inside the database itself so a missed WHERE clause cannot leak data |
| Namespace | A separate partition inside a vector database or cache used to keep one tenant's embeddings or entries apart from others |

### 3.2 Fundamental principles

Every request must be resolved to exactly one tenant as early as possible. That tenant id must then flow through every later step: every query and every cache lookup and every rate limit check. Nothing downstream should be trusted to infer the tenant on its own. The model itself must never choose the tenant. If tenant_id is a tool argument then a prompt injection or a confused model can simply pass another customer's id.

### 3.3 Important components

- Tenant resolver that reads the tenant from the verified access token
- Scoped data layer that adds the tenant filter to every query
- Per-tenant credentials for downstream systems so one tenant's secrets are never used for another
- Per-tenant rate limiter that isolates usage spikes
- Per-tenant cache keys and vector store namespaces so cached answers and retrieved documents never cross tenants
- Per-tenant audit log so activity for one tenant can be reviewed separately

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Handling a request in a multi-tenant MCP server**
> 
> - Authenticate the caller with an access token
> - Resolve the tenant id from a claim in that verified token and never from a tool argument
> - Check the caller's permissions within that tenant
> - Check the tenant's own rate limit
> - Scope every data query and cache lookup to that tenant id
> - Log the call with the tenant id attached
> - Return a response containing only that tenant's data

### 4.2 Internal processing

Internally the request path looks like any other MCP server and follows the request and response flow from the MCP Communication Protocol module. There is one addition. The tenant id is attached to the request context right after authentication and is threaded through every downstream call. With Streamable HTTP the Mcp-Session-Id header is not an identity. The MCP security guidance says sessions must not be used for authentication and session state should be bound to the authenticated user so a stolen or guessed session id cannot jump tenants.

### 4.3 Data flow

![A request going through the auth layer resolving a tenant id and being scoped so it can only query that specific tenant data](../images/multi-tenant-mcp-systems/1785840659649-298775763.png)

*Resolving the tenant id right after authentication and never trusting a client-supplied tenant field is the single most important step here.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![Three isolation model options: a separate database per tenant a shared database with a tenant column or a separate server instance per tenant](../images/multi-tenant-mcp-systems/1785840661424-997666397.png)

### 5.2 Component interaction

Whichever isolation model is chosen the auth layer and tenant resolver sit in front of everything else. The scoped data layer is the only component allowed to read or write tenant data. That keeps the isolation logic in one place instead of repeating it in every handler.

### 5.3 Scalability considerations

A shared database with a tenant column scales to thousands of small tenants cheaply. Large or regulated tenants can be moved to their own database or their own server instance later. Many SaaS teams run a mix: pooled for most tenants and siloed for a few big ones. Per-tenant rate limits keep the pool fair as it grows.

![Two tenants traffic hitting a per-tenant rate limiter each checked against its own limit independently](../images/multi-tenant-mcp-systems/1785840663209-421420914.png)

*Per-tenant rate limiting is what prevents one tenant traffic from starving another on shared infrastructure.*

### 5.4 Where it fits in production

Without per-tenant limits one customer running a bulk agent job can slow every other customer down. This is the noisy neighbour problem. In production the per-tenant limit usually follows the customer's plan so a free tenant gets fewer tool calls per minute than an enterprise tenant.

![One tenant traffic spike slowing down another tenant on a server with no limits compared to the same spike being contained by per-tenant limits](../images/multi-tenant-mcp-systems/1785840665007-675132539.png)

*This noisy neighbor problem is the practical reason per-tenant limits matter beyond just data isolation.*

---

## 6. Examples

### 6.1 Beginner example

The simplest multi-tenant setup adds a tenant_id column to every table and a tenant filter to every query. The danger is just as simple. Forget the filter in one query and one tenant reads another tenant's data. This example shows the bug and the fix side by side.

```python
import sqlite3

db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE notes (tenant_id TEXT, title TEXT)")
db.executemany("INSERT INTO notes VALUES (?, ?)", [
    ("acme", "Acme Q3 salary revision"),
    ("globex", "Globex merger plan"),
])


def search_notes_buggy(tenant_id: str, text: str):
    return db.execute("SELECT title FROM notes WHERE title LIKE ?", (f"%{text}%",)).fetchall()


def search_notes(tenant_id: str, text: str):
    return db.execute("SELECT title FROM notes WHERE tenant_id = ? AND title LIKE ?", (tenant_id, f"%{text}%")).fetchall()


print("buggy:", search_notes_buggy("acme", "plan"))
print("fixed:", search_notes("acme", "plan"))
print("fixed:", search_notes("globex", "plan"))
```

Output:

```text
buggy: [('Globex merger plan',)]
fixed: []
fixed: [('Globex merger plan',)]
```

### 6.2 Intermediate example

Data is not the only thing that must be scoped. Caches and rate limits are shared too. This example keys every cache entry by tenant so one tenant never receives another tenant's cached answer and gives each tenant its own rate limit window so one tenant's burst does not block others.

```python
import time


class TenantCache:
    def __init__(self, ttl_seconds: float = 60):
        self.ttl = ttl_seconds
        self.store = {}

    def get(self, tenant_id: str, key: str):
        hit = self.store.get((tenant_id, key))
        if hit and time.monotonic() - hit[0] < self.ttl:
            return hit[1]
        return None

    def put(self, tenant_id: str, key: str, value):
        self.store[(tenant_id, key)] = (time.monotonic(), value)


class TenantRateLimiter:
    def __init__(self, limits: dict[str, int], window_seconds: float = 60):
        self.limits = limits
        self.window = window_seconds
        self.calls: dict[str, list[float]] = {}

    def allow(self, tenant_id: str) -> bool:
        now = time.monotonic()
        recent = [t for t in self.calls.get(tenant_id, []) if now - t < self.window]
        if len(recent) >= self.limits.get(tenant_id, 10):
            self.calls[tenant_id] = recent
            return False
        self.calls[tenant_id] = recent + [now]
        return True


cache = TenantCache()
cache.put("acme", "open tickets", ["T-1", "T-2"])
print("acme sees:", cache.get("acme", "open tickets"))
print("globex sees:", cache.get("globex", "open tickets"))

limiter = TenantRateLimiter({"acme": 3, "globex": 3})
burst = [limiter.allow("acme") for _ in range(5)]
print("acme burst:", burst)
print("globex still allowed:", limiter.allow("globex"))
```

Output:

```text
acme sees: ['T-1', 'T-2']
globex sees: None
acme burst: [True, True, True, False, False]
globex still allowed: True
```

### 6.3 Real-world production example

> 💡 **A production multi-tenant MCP server for a B2B SaaS product**
> 
> A production B2B MCP server might use a shared PostgreSQL database with row-level security enforced inside the database itself. It adds per-tenant OAuth clients and per-tenant rate limits by plan and a separate vector store namespace per tenant for RAG and an audit log stream per tenant. Isolation then holds even if the application code has a bug.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a real multi-tenant MCP server built with the MCP Python SDK 2.x over Streamable HTTP. A demo token verifier stands in for your identity provider and each token carries a tenant_id claim. Tickets live in one shared SQLite table with a tenant_id column.

```python
import sqlite3
import time
from collections import defaultdict

from mcp.server.auth.middleware.auth_context import get_access_token
from mcp.server.auth.provider import AccessToken
from mcp.server.auth.settings import AuthSettings
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.types import ToolAnnotations

TOKENS = {
    "token-acme": AccessToken(token="token-acme", client_id="acme-bot", scopes=["tickets:read"], claims={"tenant_id": "acme"}),
    "token-globex": AccessToken(token="token-globex", client_id="globex-bot", scopes=["tickets:read"], claims={"tenant_id": "globex"}),
}
PLAN_LIMITS = {"acme": 100, "globex": 2}


class DemoTokenVerifier:
    async def verify_token(self, token: str) -> AccessToken | None:
        return TOKENS.get(token)


db = sqlite3.connect(":memory:", check_same_thread=False)
db.execute("CREATE TABLE tickets (tenant_id TEXT, id TEXT, title TEXT, PRIMARY KEY (tenant_id, id))")
db.executemany("INSERT INTO tickets VALUES (?, ?, ?)", [
    ("acme", "T-1", "Acme payroll export failing"),
    ("acme", "T-2", "Acme SSO login loop"),
    ("globex", "T-7", "Globex invoice PDF blank"),
])


class TenantTickets:
    def __init__(self, tenant_id: str):
        self.tenant_id = tenant_id

    def get(self, ticket_id: str):
        return db.execute("SELECT id, title FROM tickets WHERE tenant_id = ? AND id = ?", (self.tenant_id, ticket_id)).fetchone()

    def search(self, text: str):
        return db.execute("SELECT id, title FROM tickets WHERE tenant_id = ? AND title LIKE ?", (self.tenant_id, f"%{text}%")).fetchall()


calls = defaultdict(list)


def current_tenant() -> str:
    token = get_access_token()
    tenant_id = (token.claims or {}).get("tenant_id") if token else None
    if tenant_id is None:
        raise ToolError("no tenant on this token")
    now = time.monotonic()
    calls[tenant_id] = [t for t in calls[tenant_id] if now - t < 60] + [now]
    if len(calls[tenant_id]) > PLAN_LIMITS[tenant_id]:
        raise ToolError(f"rate limit reached for tenant {tenant_id}")
    return tenant_id


server = MCPServer(
    "tickets-saas",
    token_verifier=DemoTokenVerifier(),
    auth=AuthSettings(issuer_url="https://auth.example.com", resource_server_url="http://127.0.0.1:8772/mcp", required_scopes=["tickets:read"]),
)


@server.tool(annotations=ToolAnnotations(readOnlyHint=True))
def get_ticket(ticket_id: str) -> dict[str, str]:
    """Fetch one ticket of your organisation by id such as T-1."""
    row = TenantTickets(current_tenant()).get(ticket_id)
    if row is None:
        raise ToolError(f"ticket {ticket_id} not found")
    return {"id": row[0], "title": row[1]}


@server.tool(annotations=ToolAnnotations(readOnlyHint=True))
def search_tickets(text: str) -> list[dict[str, str]]:
    """Search ticket titles of your organisation."""
    return [{"id": r[0], "title": r[1]} for r in TenantTickets(current_tenant()).search(text)]


if __name__ == "__main__":
    server.run(transport="streamable-http", host="127.0.0.1", port=8772, stateless_http=True)
```

Run the server in one terminal. This client then calls it as two different tenants:

```python
import asyncio

import httpx2
from mcp import ClientSession
from mcp.client.streamable_http import streamable_http_client

URL = "http://127.0.0.1:8772/mcp"


async def call(token: str, tool: str, args: dict):
    headers = {"Authorization": f"Bearer {token}"}
    async with httpx2.AsyncClient(headers=headers, timeout=30) as http:
        async with streamable_http_client(URL, http_client=http) as (read, write):
            async with ClientSession(read, write) as session:
                await session.initialize()
                result = await session.call_tool(tool, args)
                if result.is_error:
                    print(token, tool, args, "->", result.content[0].text)
                else:
                    print(token, tool, args, "->", result.structured_content)


async def main():
    await call("token-acme", "search_tickets", {"text": ""})
    await call("token-globex", "search_tickets", {"text": ""})
    await call("token-globex", "get_ticket", {"ticket_id": "T-1"})
    await call("token-globex", "get_ticket", {"ticket_id": "T-7"})
    await call("token-acme", "get_ticket", {"ticket_id": "T-1"})


asyncio.run(main())
```

Output:

```text
token-acme search_tickets {'text': ''} -> {'result': [{'id': 'T-1', 'title': 'Acme payroll export failing'}, {'id': 'T-2', 'title': 'Acme SSO login loop'}]}
token-globex search_tickets {'text': ''} -> {'result': [{'id': 'T-7', 'title': 'Globex invoice PDF blank'}]}
token-globex get_ticket {'ticket_id': 'T-1'} -> Error executing tool get_ticket: ticket T-1 not found
token-globex get_ticket {'ticket_id': 'T-7'} -> Error executing tool get_ticket: rate limit reached for tenant globex
token-acme get_ticket {'ticket_id': 'T-1'} -> {'id': 'T-1', 'title': 'Acme payroll export failing'}
```

### 7.2 Code explanation

The tenant always comes from a claim inside the verified access token and is never a tool argument. That closes off the most common isolation bug: a client or a tricked model claiming to be a different tenant. TenantTickets is the scoped data layer. Every query it runs carries the tenant filter so a handler cannot forget it. All tenants share one table. When Globex asks for T-1 which belongs to Acme it simply gets not found. The error does not reveal that the ticket exists for someone else. The rate limit is tracked per tenant so Globex hitting its small plan limit does not affect Acme. In a real system the token verifier would validate a JWT from your identity provider and read the tenant claim from it.

### 7.3 Best coding practices

- Resolve the tenant id from a trusted source such as the verified access token and never from client supplied input or tool arguments
- Push tenant scoping into a shared data access layer instead of repeating filters in every handler
- Return not found for another tenant's ids so the error does not reveal that the record exists
- Write tests that specifically try to access one tenant's data using another tenant's credentials
- Include the tenant id in every log line for traceability

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PostgreSQL row-level security policies for enforcing tenant isolation inside the database
- ORM helpers such as django-tenants for schema per tenant or a SQLAlchemy session that adds the tenant filter automatically
- Vector database namespaces or collections per tenant such as Pinecone namespaces or a tenant filter in Qdrant or Weaviate multi-tenancy

### 8.2 Frameworks

- API gateways such as Kong or AWS API Gateway with per-key usage plans and rate limits
- Identity providers such as Auth0 Organizations or Microsoft Entra ID or Keycloak realms that put a tenant claim in each token
- Policy engines such as Open Policy Agent for expressing tenant scoped authorization rules centrally

### 8.3 Tools

- Load testing tools configured per tenant to verify isolation holds under concurrent multi-tenant load
- Security scanning tools that specifically probe for cross-tenant data access

### 8.4 When to use each

Use application-level tenant filtering like the code example for a smaller system. Add database-level row-level security once the system is large enough that a single missed filter in application code would be too costly to risk.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One shared system serves many customers without the cost of separate deployments per tenant
- Centralized tenant scoping logic is easier to audit than isolation scattered across many handlers
- Per-tenant rate limiting protects every tenant from any one noisy neighbor

### 9.2 Drawbacks

- A single isolation bug can expose data across every tenant at once
- Shared infrastructure means one tenant heavy usage can affect others without careful limits
- Multi-tenant systems are harder to reason about than fully separate single-tenant deployments

### 9.3 Trade-offs

- A shared database with a tenant column is cheaper to run but riskier if a filter is missed
- Separate databases per tenant are safer but far more expensive to operate at scale
- Application-level filtering is flexible but relies on every developer getting it right every time

### 9.4 Common mistakes

- Trusting a client-supplied tenant id instead of resolving it from authentication
- Forgetting a tenant filter on a new query added later in the project
- Sharing a rate limit across all tenants instead of enforcing limits per tenant

---

## 10. Best Practices

### 10.1 Industry standards

- Resolve tenant id from a trusted authenticated source on every request
- Enforce isolation at more than one layer application code and the database where possible
- Test cross-tenant access explicitly as part of the standard test suite

### 10.2 Optimization techniques

- Cache tenant resolution results per token to avoid repeated lookups
- Batch per-tenant rate limit checks efficiently rather than querying a limiter on every single field

### 10.3 Performance recommendations

- Index tenant id columns so scoped queries stay fast as tenant count grows
- Monitor per-tenant latency not just an overall average to catch tenant-specific slowdowns

---

## 11. Real Company Usage

### 11.1 Asana

In June 2025 Asana found a bug in its MCP server that could expose some data from one organisation to users of other organisations. It took the server offline and notified affected customers. It is the clearest public example of why tenant isolation in MCP must be tested and not assumed.

### 11.2 AWS

AWS publishes the SaaS Tenant Isolation Strategies whitepaper which describes the silo and pool and bridge models. These are the same three options shown in the architecture diagram of this lesson.

### 11.3 Salesforce

Salesforce has written publicly about its multitenant platform architecture where every customer's data lives in shared tables and every row carries an organisation id. It is one of the oldest large scale examples of the shared table model.

### 11.4 Microsoft

Microsoft Entra ID issues tokens with a tid claim that identifies the tenant. Multi-tenant apps read that claim to decide which customer a request belongs to. This is exactly the tenant claim pattern used in the code example.

### 11.5 Pinecone

Pinecone's documentation recommends one namespace per tenant for multi-tenant RAG apps so a query for one customer only searches that customer's vectors.

### 11.6 PostgreSQL and Supabase

PostgreSQL row-level security lets the database itself filter rows by tenant. Supabase builds its whole access model on RLS policies which shows how far a database enforced boundary can carry a product.

### 11.7 Production architecture

A typical production shape resolves tenant identity at the API gateway and attaches it to every downstream request. It enforces per-tenant rate limits at the gateway and enforces data isolation again at the database layer. No single component is then the only thing standing between tenants.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the ticket server from the code section into a small multi-tenant MCP server with two tools for create and read. Both must be correctly scoped per tenant.

### 12.2 Step-by-step implementation

1. Set up two mock tenants with separate access tokens that carry a tenant_id claim
2. Write a tenant resolver that reads the tenant from the verified token
3. Add a create_ticket tool that writes into that tenant's own data store
4. Add a read_ticket tool that only reads from that tenant's own data store
5. Add a per-tenant rate limiter that tracks calls independently per tenant
6. Write a test that tries to read tenant A's ticket using tenant B's token and confirms it fails

### 12.3 Production-ready approach

In production back this with a real database using row-level security as a second isolation layer. Issue tenant scoped tokens through a real identity provider. Route per-tenant audit logs into separate queryable streams.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A new endpoint or tool shipped without a tenant filter applied
- Cache keys that do not include the tenant id so one tenant sees another tenant's cached data
- A shared vector index with no tenant filter so RAG retrieves another customer's documents
- Rate limits accidentally shared across tenants instead of tracked independently

### 13.2 Debugging techniques

- Run a dedicated cross-tenant access test suite on every change to data access code
- Review cache key construction whenever a caching layer is added to a multi-tenant path
- Audit logs by tenant id to confirm activity patterns match expectations for each tenant

### 13.3 Monitoring

Track latency and error rate and usage per tenant and not just in aggregate. One tenant's problem can otherwise hide inside a healthy looking average.

### 13.4 Logging

Include tenant id in every log line without exception since it is often the first thing needed when investigating any incident in a multi-tenant system.

### 13.5 Security

Treat any gap in tenant isolation as a critical severity issue since it exposes customer data directly. Downstream credentials need the same care. Store each tenant's API keys for third party systems separately and never pass the client's token through to them.

### 13.6 Cost optimization

Shared infrastructure is the whole cost benefit of multi-tenancy but make sure per-tenant limits and monitoring are in place so that benefit does not come at the cost of unpredictable performance for well-behaved tenants.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-tenant MCP systems let one server serve many customers safely if isolation is designed deliberately
- Tenant id must come from the verified token and never from client input or tool arguments
- Scope data and caches and vector stores and rate limits per tenant
- Per-tenant rate limits prevent one tenant from degrading service for another

### 14.2 Important points to remember

- Isolation should be enforced in more than one layer where possible
- Test cross-tenant access explicitly and do not assume filters are correct
- The next lesson Enterprise MCP Architecture is the final lesson of the MCP category and brings servers and security and scaling and orchestration together into one architecture

### 14.3 Quick revision

- Resolve the tenant then scope every query then rate limit and log per tenant
- A single missed filter is the most common way isolation breaks
- Up next: enterprise MCP architecture which is the capstone lesson of this category

![A stadium node for this lesson pointing to a circle node for the next lesson](../images/multi-tenant-mcp-systems/1785840666844-39591766.png)

