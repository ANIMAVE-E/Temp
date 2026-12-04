# Multi-Tenant Security

*AI Engineer › Security › Monitoring & Governance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/multi-tenant-security

Security Monitoring covered in the previous lesson watched a whole system for attacks. This lesson covers Multi-Tenant Security. Most SaaS and AI products serve many customer companies from one shared codebase and database and vector store. Each customer is a tenant. Multi-Tenant Security makes sure one tenant can never see or change another tenant's data even though they share the same machines.

![Many different customers sharing the same underlying application infrastructure multi-tenant security keeping every customer's data genuinely separate and isolated one customer can never see or touch another customer's data ever](../images/multi-tenant-security/1785997460764-459477132.png)

*This is exactly what multi-tenant security provides: keeping every customer's data genuinely separate even when many customers share the same underlying infrastructure.*

---

## 1. Introduction

### 1.1 What is it?

Multi-Tenant Security is the set of design choices and checks that keep every tenant's data and resources separate inside shared infrastructure. It decides where each tenant's data lives and how every request learns its tenant. It also makes sure every query and cache lookup and vector search and background job stays inside that tenant.

### 1.2 Why does it exist?

Running a separate copy of the whole stack for every customer is safe but very expensive. Sharing one stack is cheap but one missing filter can show Company A's invoices to Company B. Multi-Tenant Security exists so teams can get the cost benefit of sharing without that risk.

### 1.3 Why should you learn it?

Cross tenant leaks are among the most damaging bugs a B2B company can ship. They break customer contracts and can trigger regulatory reporting. AI products add new places to leak. Shared vector indexes and shared prompt caches and agents that call tools for many tenants all need tenant scoping. If you build AI features for business customers you will design for this.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a bank locker room. Hundreds of customers share one vault one guard and one CCTV system. Each customer has their own locker and their own key and the bank's master key alone cannot open it. The guard checks your identity before letting you into the room and only lets you near your own locker.
> 
> The vault is the shared infrastructure. The locker is the tenant's data. Checking identity and walking you to your locker is tenant scoping.

### 2.2 Business problem

> 💡 **Business problem**
> 
> On 20 March 2023 OpenAI took ChatGPT offline after some users saw the titles of other users' conversations. The cause was a bug in the redis-py client library that handled cancelled requests badly. A connection could return data meant for a different user. OpenAI found that payment related details of about 1.2 percent of ChatGPT Plus subscribers active in a nine hour window may have been visible to others. The data store itself was fine. The leak came from a shared layer between the app and the cache.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Security Monitoring tells you that something bad is happening. Multi-Tenant Security stops one very specific bad thing from happening in the first place. Every shared component from database to cache to vector index must know which tenant a request belongs to and refuse anything outside it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tenant | One customer organisation using a shared application |
| Tenant context | The verified tenant ID attached to a request from its auth token |
| Silo model | Each tenant gets its own database or stack. Strong isolation at higher cost |
| Pool model | All tenants share tables with a tenant_id column. Cheap but needs strict scoping |
| Bridge model | A mix such as shared app servers with a separate schema or database per tenant |
| Row Level Security | A database feature that filters rows by a policy such as tenant_id on every query |
| Noisy neighbour | One tenant using so much capacity that others slow down |
| IDOR | Insecure Direct Object Reference. Fetching an object by ID without checking that it belongs to the caller |

### 3.2 Fundamental principles

Four principles keep tenants apart. The tenant ID must come from the verified token and never from a request field the client controls. Scoping must be enforced in one shared layer rather than remembered in each query. Every shared store including caches queues files and vector indexes needs the tenant in its key or filter. Isolation must be tested with automated cross tenant tests just like any other feature.

![Security Monitoring covered in the previous lesson watching an entire system for real threats compared with Multi-Tenant Security keeping different customers sharing that same system genuinely separate](../images/multi-tenant-security/1785997463282-525231029.png)

*This comparison shows exactly how multi-tenant security addresses a specific distinct risk within a shared system.*

### 3.3 Important components

- **Identity layer.** The auth token carries a tenant claim that the server verifies.
- **Data access layer.** A repository or ORM filter that adds the tenant condition to every query.
- **Database guard.** Row Level Security or separate schemas as a second line of defence.
- **Shared services.** Tenant aware cache keys vector namespaces object storage prefixes and queues.
- **Quotas.** Per tenant rate limits and token budgets to stop noisy neighbours.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user logs in and gets a token that includes their tenant ID signed by the server.
> - Middleware verifies the token and builds a tenant context for the request.
> - Every repository call and vector search and cache lookup reads the tenant from that context.
> - The database applies Row Level Security as a backup so a missed filter still returns no foreign rows.
> - Logs and metrics record the tenant ID so monitoring can flag any cross tenant access.

### 4.2 Internal processing

Inside a pool model every table has a tenant_id column and every index starts with it. The data access layer builds queries that always include tenant_id equals the context value. With Postgres Row Level Security the app sets a session variable such as app.tenant_id at the start of each transaction and the database adds the policy condition to every query automatically. Lookups by object ID must also check the tenant or an attacker can guess IDs from another tenant.

![Multiple customers share the same underlying application and database infrastructure every request getting tagged and scoped to its own specific verified customer checking if every data access stays strictly confined to its own customer's scope every customer's data staying genuinely isolated from every other customer if yes a tenant isolation failure exposing one customer's data to another if no](../images/multi-tenant-security/1785997465412-390891027.png)

*This flow is exactly the practical process behind keeping every customer's data genuinely isolated on shared infrastructure.*

### 4.3 Data flow

A request carries a token. Middleware turns it into a tenant context. The context flows into the repository and the vector store client and the cache and any background job the request starts. Data returns already filtered. Logs carry the tenant ID so a later audit can prove which tenant touched which record.

![Why multi-tenant security matters for any system sharing infrastructure across many customers including a single isolation failure exposing one customer's sensitive data directly to another letting a company serve many customers efficiently on shared infrastructure without compromising privacy and applying Access Control covered earlier in Module 1 specifically to customer-level separation](../images/multi-tenant-security/1785997467148-283458670.png)

*Recognizing these benefits together is exactly why multi-tenant security deserves dedicated attention wherever infrastructure is shared across customers.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a typical pool design one API cluster serves all tenants. A gateway authenticates the request and adds a verified tenant claim. Services pass the tenant context to a shared data layer that scopes SQL queries and vector searches. Postgres Row Level Security and per tenant vector namespaces act as backups. Large or regulated tenants can be moved to a silo with their own database while still using the same code.

![Every incoming request getting authenticated and tagged with its specific customer identity every database query and data access getting automatically scoped to that same customer identity data from every other customer staying completely inaccessible regardless of the request itself genuine verified isolation holding even when many customers share the exact same infrastructure](../images/multi-tenant-security/1785997469099-558824973.png)

*This end-to-end view is exactly how multi-tenant security enforces genuine isolation across every layer of a shared system.*

### 5.2 Component interaction

- Compliance Basics in the next lesson often asks you to prove tenant isolation to auditors and customers.
- RBAC in Module 1 controls what a user may do inside a tenant. Tenant isolation controls which tenant's data they can reach at all.
- Access Control in RAG & Vector Search applies the same filtering idea to document permissions within retrieval.

### 5.3 Scalability considerations

Pool models scale to thousands of small tenants cheaply but need composite indexes that start with tenant_id so queries stay fast. Silo models isolate well but each new tenant adds a database to patch and back up. Many SaaS teams pool small tenants and silo the largest or most regulated ones. Per tenant rate limits keep one heavy tenant from slowing everyone else.

### 5.4 Where it fits in production

Tenant scoping runs on every request path including admin tools and background jobs and data exports and AI agent tool calls. Background jobs are a common gap because they run without a user request so the tenant must be stored in the job payload and checked again.

---

## 6. Examples

### 6.1 Beginner example

Postgres can enforce isolation inside the database. The statements below enable Row Level Security on a table and add a policy that compares tenant_id with a per transaction setting. FORCE makes the policy apply to the table owner too. Superusers and roles with BYPASSRLS still skip these policies so the app must connect as a normal role.

```sql
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON tickets
  USING (tenant_id = current_setting('app.tenant_id'))
  WITH CHECK (tenant_id = current_setting('app.tenant_id'));

BEGIN;
SET LOCAL app.tenant_id = 'acme';
SELECT id, subject FROM tickets WHERE status = 'open';
COMMIT;
```

### 6.2 Intermediate example

Vector databases need the same scoping. This runnable Chroma example stores documents for two tenants in one collection with a tenant_id metadata field and always filters by it during search. It passes embeddings directly so no model download is needed. Pinecone namespaces and Qdrant payload filters and pgvector with Row Level Security follow the same idea.

```python
import chromadb

client = chromadb.EphemeralClient()
docs = client.get_or_create_collection("support_docs", embedding_function=None)

docs.add(
    ids=["a1", "a2", "b1"],
    embeddings=[[0.9, 0.1], [0.8, 0.3], [0.9, 0.2]],
    documents=["Acme refund policy: 7 days", "Acme shipping policy", "Bharat Mart refund policy: 30 days"],
    metadatas=[{"tenant_id": "acme"}, {"tenant_id": "acme"}, {"tenant_id": "bharatmart"}],
)


def search(tenant_id, query_embedding, k=2):
    result = docs.query(query_embeddings=[query_embedding], n_results=k, where={"tenant_id": tenant_id})
    return result["documents"][0]


print("acme:", search("acme", [0.9, 0.2]))
print("bharatmart:", search("bharatmart", [0.9, 0.2]))
```

Running it prints this output. Bharat Mart gets only one result because the filter leaves only its own document.

```text
acme: ['Acme refund policy: 7 days', 'Acme shipping policy']
bharatmart: ['Bharat Mart refund policy: 30 days']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In August 2021 the cloud security firm Wiz reported a flaw they named ChaosDB in Azure Cosmos DB. A Jupyter Notebook feature added to the service let a user reach other customers' Cosmos DB primary keys. With a key an attacker could read and change another customer's database. Microsoft fixed the issue and told affected customers to rotate their keys. It showed that even a large cloud provider can break tenant isolation through one new shared feature.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below shows tenant isolation in application code with SQLite. The tenant comes from a server side session lookup instead of the request body. Every query goes through a TenantRepo that always adds the tenant filter. The cache also includes the tenant in its key. The first line shows what an unscoped query returns.

```python
import sqlite3
from dataclasses import dataclass

SESSIONS = {"tok_priya": "acme", "tok_arjun": "bharatmart"}


@dataclass(frozen=True)
class TenantContext:
    tenant_id: str


def tenant_from_token(token):
    tenant_id = SESSIONS.get(token)
    if tenant_id is None:
        raise PermissionError("invalid token")
    return TenantContext(tenant_id)


class TenantRepo:
    def __init__(self, conn, ctx):
        self.conn = conn
        self.ctx = ctx

    def tickets(self, status=None):
        sql = "SELECT id, subject FROM tickets WHERE tenant_id = ?"
        params = [self.ctx.tenant_id]
        if status:
            sql += " AND status = ?"
            params.append(status)
        return self.conn.execute(sql, params).fetchall()

    def ticket(self, ticket_id):
        row = self.conn.execute(
            "SELECT id, subject FROM tickets WHERE id = ? AND tenant_id = ?",
            (ticket_id, self.ctx.tenant_id),
        ).fetchone()
        if row is None:
            raise LookupError(f"ticket {ticket_id} not found")
        return row


class TenantCache:
    def __init__(self):
        self.store = {}

    def get_or_compute(self, ctx, key, compute):
        full_key = (ctx.tenant_id, key)
        if full_key not in self.store:
            self.store[full_key] = compute()
        return self.store[full_key]


def setup():
    conn = sqlite3.connect(":memory:")
    conn.execute("CREATE TABLE tickets (id INTEGER, tenant_id TEXT, subject TEXT, status TEXT)")
    conn.executemany(
        "INSERT INTO tickets VALUES (?, ?, ?, ?)",
        [(1, "acme", "Refund not received", "open"),
         (2, "acme", "Change delivery address", "closed"),
         (3, "bharatmart", "GST invoice missing", "open")],
    )
    return conn


if __name__ == "__main__":
    conn = setup()
    unsafe = conn.execute("SELECT id, subject FROM tickets WHERE status = 'open'").fetchall()
    print("Unscoped query leaks:", unsafe)

    acme = tenant_from_token("tok_priya")
    repo = TenantRepo(conn, acme)
    print("Acme open tickets:", repo.tickets(status="open"))
    try:
        repo.ticket(3)
    except LookupError as err:
        print("Acme asks for ticket 3:", err)

    cache = TenantCache()
    for token in ("tok_priya", "tok_arjun"):
        ctx = tenant_from_token(token)
        summary = cache.get_or_compute(ctx, "open_count", lambda: len(TenantRepo(conn, ctx).tickets("open")))
        print(f"{ctx.tenant_id} open count from cache:", summary)
```

Running the file prints this output.

```text
Unscoped query leaks: [(1, 'Refund not received'), (3, 'GST invoice missing')]
Acme open tickets: [(1, 'Refund not received')]
Acme asks for ticket 3: ticket 3 not found
acme open count from cache: 1
bharatmart open count from cache: 1
```

### 7.2 Code explanation

- tenant_from_token turns a token into a TenantContext using server side data. The client never sends tenant_id directly.
- TenantRepo adds WHERE tenant_id = ? to every query so a developer cannot forget it on a new code path.
- ticket(3) for Acme says not found instead of forbidden. This avoids confirming to an attacker that the ID exists in another tenant.
- TenantCache uses the pair of tenant and key so both tenants can cache open_count without reading each other's value.
- The unscoped query at the top returns ticket 3 from Bharat Mart. That single missing condition is the bug this whole lesson is about.

### 7.3 Best coding practices

- Read the tenant only from the verified token or session.
- Route all data access through a tenant scoped repository or ORM filter.
- Put the tenant ID first in every cache key queue message and object storage path.
- Add Row Level Security or separate schemas as a second layer.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- **PostgreSQL Row Level Security** enforces tenant policies inside the database.
- **django-tenants** gives Django apps a schema per tenant on Postgres.
- **SQLAlchemy** supports global query criteria through with_loader_criteria which can add a tenant filter to every ORM query.
- **Pinecone namespaces** **Qdrant payload filters** **Weaviate multi-tenancy** and **Chroma metadata filters** scope vector search.

### 8.2 Frameworks

Cloud providers publish reference designs. The AWS SaaS Lens and the AWS tenant isolation guidance describe silo pool and bridge models in detail. Azure's architecture guide for multitenant solutions covers the same choices for Azure services.

### 8.3 Tools

Identity providers such as Auth0 Organizations and Microsoft Entra ID can put a tenant or organisation claim in tokens. Policy engines such as OPA or Cedar can express rules that combine tenant and role. API gateways can apply per tenant rate limits.

### 8.4 When to use each

Start with a pool model plus a tenant scoped repository and Row Level Security for most B2B apps. Use schema per tenant when tenants need custom fields or easy per tenant backups. Use a silo for tenants with strict regulatory or contractual demands. For RAG use namespaces or filtered search on every query.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Serves many customers on shared infrastructure at low cost.
- One code path and one deployment for every tenant.
- Layered controls mean a single missed filter does not become a breach.
- Per tenant quotas give fair performance and clear usage billing.

### 9.2 Drawbacks

- One missing filter in a pool model can leak data across tenants.
- Silo models multiply operational work for every new tenant.
- Shared caches and connection pools can leak data in ways a database policy cannot catch.
- Proving isolation to enterprise customers takes testing and documentation effort.

### 9.3 Trade-offs

The main trade-off is cost against isolation strength. Pool is cheapest and needs the most discipline. Silo is strongest and most expensive. Bridge sits in between. Many teams start pooled and move big tenants to silos as they grow.

### 9.4 Common mistakes

- Trusting a tenant_id field sent in the request body or a header.
- Fetching records by ID without also checking the tenant.
- Cache keys without the tenant such as user_count instead of acme:user_count.
- One shared vector index searched without a tenant filter.
- Connecting the app to Postgres as a superuser so Row Level Security is skipped silently.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is defence in depth. Scope in the application layer and enforce again in the database. Put the tenant in every shared key. Run automated tests that log in as tenant A and try to read every resource type belonging to tenant B.

### 10.2 Optimization techniques

Add composite indexes that start with tenant_id. Partition very large tables by tenant. Move noisy or very large tenants to dedicated resources. Apply per tenant token budgets for LLM calls so one tenant cannot use up the shared model quota.

### 10.3 Performance recommendations

Tenant filters on indexed columns add almost no query cost. Row Level Security policies are cheap when the policy column is indexed. Filtered vector search can be slower for very small tenants in a huge index so namespaces or partitions per tenant often perform better.

---

## 11. Real Company Usage

### 11.1 AWS SaaS tenant isolation guidance

AWS publishes detailed guidance on SaaS tenant isolation that defines the silo pool and bridge models and shows how to scope IAM credentials per tenant at run time.

### 11.2 Salesforce multitenant architecture

Salesforce runs many customer organisations on shared infrastructure and documents that every record is tagged with an organisation ID which the platform uses to scope all access.

### 11.3 PostgreSQL and Supabase

PostgreSQL has supported Row Level Security since version 9.5. Supabase builds its data access model on it and its documentation teaches developers to write tenant and user policies for every table.

### 11.4 ChatGPT March 2023 incident

A redis-py bug caused some ChatGPT users to see other users' chat titles and exposed limited payment details for a small share of Plus subscribers. It is a clear example of a shared cache layer leaking across users.

### 11.5 Azure Cosmos DB ChaosDB

In 2021 Wiz showed that a notebook feature in Azure Cosmos DB exposed other customers' database keys. Microsoft fixed it and asked customers to rotate keys.

### 11.6 Pinecone namespaces

Pinecone's documentation recommends one namespace per tenant for multitenant RAG. Each query targets one namespace so a tenant's search never touches another tenant's vectors.

### 11.7 Production architecture

A typical production architecture authenticates at a gateway that adds a verified tenant claim. Services use a shared tenant scoped data layer with Postgres Row Level Security behind it. Vector search uses per tenant namespaces and caches and queues use tenant prefixed keys. Per tenant quotas protect shared LLM capacity and logs carry the tenant ID for auditing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small two tenant support ticket API and prove it is isolated.

### 12.2 Step-by-step implementation

1. Create a FastAPI app with two tenants and a tickets table with tenant_id.
2. Add middleware that reads the tenant from a verified token and a repository like TenantRepo in section 7.
3. Enable Postgres Row Level Security with the policy from section 6.1.
4. Add a RAG search endpoint using the Chroma filter from section 6.2.
5. Write tests where tenant A tries to list fetch update and search tenant B's data. Every test must fail to see foreign data.

### 12.3 Production-ready approach

A production-ready approach scopes every request from a verified tenant claim and enforces it in one data layer. Row Level Security backs it up. Every shared key carries the tenant. Cross tenant tests run in CI and monitoring alerts on any access where the record's tenant differs from the request's tenant.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a new endpoint written with a raw query that skips the scoped repository. Another is a background job that loads records by ID without the tenant because no request context exists. Ban raw queries outside the data layer in code review and store the tenant in every job payload.

### 13.2 Debugging techniques

When a leak is suspected compare the tenant in the request log with the tenant of every record returned. Search the code for queries that bypass the repository. Check cache keys and vector filters because they are often missed.

### 13.3 Monitoring

Emit a metric whenever a returned record's tenant does not match the request tenant. In a correct system this number is always zero so any non zero value deserves an immediate page.

### 13.4 Logging

Log the tenant ID on every request and data access. This lets you answer exactly which tenants were affected if a bug is found later.

### 13.5 Security

Admin and support tools need special care. Staff access across tenants should require a separate role and a reason and should be logged and reviewed. PII Protection in AI Safety & Evaluation explains how to handle personal data inside each tenant.

### 13.6 Cost optimization

Pool models keep cost per tenant low. Use per tenant usage metering for LLM tokens and storage so you can price fairly and spot tenants that need their own capacity.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-Tenant Security keeps each customer's data separate in shared infrastructure.
- The tenant must come from a verified token and be enforced in one shared data layer.
- Caches vector indexes queues and files need tenant scoping too.
- Use Row Level Security or silos as a second layer and test isolation automatically.

### 14.2 Important points to remember

- Never trust a tenant ID sent by the client.
- Check the tenant when fetching by object ID.
- Use per tenant namespaces or filters in vector search.
- The next lesson covers Compliance Basics which maps these controls to legal and contractual requirements.

### 14.3 Quick revision

Multi-Tenant Security keeps every customer's data isolated in a shared system by deriving the tenant from a verified token and scoping every query cache and vector search to it with database level backups. The next lesson covers Compliance Basics.

