# Multi-Tenant Isolation

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-multi-tenant-isolation

Many agent products serve several customers from one platform. Each customer is a tenant. A school group and a coaching institute and a clinic might all use the same agent code and the same servers. They must never see each other's data. In a quick build every document goes into one search index and every answer into one cache. One missing filter and a student of one institute reads another institute's answer key. **Multi-tenant isolation** means every piece of data and every request carries a tenant id that comes from the signed session and never from the prompt. Storage and search and caches are scoped by that id. Limits and budgets are set per tenant so one busy customer cannot slow the rest. Leak tests run on every release.

![The session token names the tenant. Every query is filtered by tenant id. Cache keys include the tenant. Limits are set per tenant. Leak tests run on every release](../images/aad-multi-tenant-isolation/overview.png)

*Shared servers and separate worlds.*

This lesson covers where tenants can leak into each other and the levels of isolation. It also covers how to test for leaks. A Python example then serves three coaching institutes from one database.

---

## 1. Understanding Tenant Isolation

These words describe serving many customers safely from one system.

- **Tenant:** One customer organisation with its own users and data.
- **Multi-tenant:** One platform serving many tenants at once.
- **Tenant id:** The label on every request and record that says which tenant it belongs to.
- **Cross-tenant leak:** One tenant seeing or changing another tenant's data.
- **Noisy neighbour:** One tenant using so much that others slow down.
- **Leak test:** A test that checks no request returns another tenant's data.

> 💡 **Think of It Like This**
> 
> Think of a building in Sasaram with lockers rented to several coaching institutes. Each institute has its own key and its own locker row. The guard checks the ID card and opens only that institute's row.
> 
> A teacher who says I am from Vidya Classes without a card is turned away. One institute filling the lift all day still cannot stop the others from using the stairs.
> 
> **The locker rows are tenant data. The ID card is the session token. The guard is the tenant filter.**

---

## 2. A Real Story: The Rival Answer Key

Sasaram is the headquarters of Rohtas district in Bihar. It is home to the tomb of Sher Shah Suri and to many coaching institutes for competitive exams.

### 2.1 The Setup

A small software company in Sasaram sold a study helper agent to coaching institutes. Each institute uploaded notes and fee details and test material. Founder Ravi Ranjan Pandey signed up eleven institutes in one season. Developer Shabnam Parveen put every document into one shared search index to save time.

### 2.2 What Went Wrong

Two days before a mock test a student of Vidya Classes asked for the mock test answer key. The search found the answer key of Gyan Academy as well. The student shared it in a group.

Gyan Academy cancelled its test and its contract. Two more institutes asked for proof that their data was safe.

![One shared index held all institutes. Search had no tenant filter. A rival answer key showed up in the results. The contract was lost and the exam cancelled](../images/aad-multi-tenant-isolation/leak.png)

*One missing filter crossed every wall.*

### 2.3 Walls Between Tenants

Shabnam made the tenant part of every request.

> 💡 **Step by Step**
> 
> - The tenant id was read from the login token and not from the question.
> - Every query added a tenant filter inside the data layer.
> - A request that claimed another tenant was refused.
> - Cache keys started with the tenant id.
> - Each tenant got its own request limit.
> - A leak test ran every tenant's questions and counted foreign rows.

---

## 3. Where Isolation Is Needed

Leaks happen wherever data is stored or reused.

![Tenant isolation covers data rows and the vector index and caches and memory and keys and secrets and limits and budgets](../images/aad-multi-tenant-isolation/levels.png)

*Every shared part needs its own wall.*

| Part | Risk | Fix |
|---|---|---|
| Database rows | Query without a filter | Filter added in the data layer |
| Vector index | Search across all documents | Separate index or a forced filter |
| Cache | Answer reused for another tenant | Tenant in every cache key |
| Agent memory | Facts carried between tenants | Memory stored per tenant |
| Secrets | One tenant's API keys used for another | Keys stored per tenant |
| Limits | Noisy neighbour | Quotas per tenant |

> **Golden Rule**
> 
> Take the tenant id only from the signed session. A tenant named in the prompt or the request body can be changed by anyone.

---

## 4. Levels of Isolation

Stronger isolation costs more. Pick by risk.

| Level | How | Suits |
|---|---|---|
| Shared with filters | Same tables with a tenant column | Many small tenants |
| Separate schemas or indexes | One per tenant on shared servers | Medium tenants with private files |
| Separate deployments | Own servers and database | Large or regulated tenants |

Common tools already support these levels so you seldom build the walls by hand. PostgreSQL row level security lets the database itself add the tenant filter to every query once the session sets the tenant. Vector databases offer the same idea for search. Pinecone has namespaces and Weaviate has a built in multi tenancy mode with one shard per tenant. Qdrant and Chroma let you attach a tenant field to every vector and filter on it. Whichever you pick the filter must be applied by the data layer from the session tenant and never from text the model wrote.

---

## 5. Testing for Leaks

Isolation must be proven and not assumed.

- **Seed look alike data:** Give two tenants documents with the same words.
- **Run every tenant's queries:** Count rows from any other tenant.
- **Try forged claims:** Send another tenant's id in the body.
- **Check caches:** Ask the same question from two tenants.
- **Repeat with each deploy:** One code change can remove a filter.

---

## 6. Tenant Isolation in Python

This example stores documents for three institutes in one SQLite table. A naive search without a tenant filter shows a Vidya student the Gyan answer key. A tenant store reads the tenant from the session token and filters every query. It refuses a forged tenant claim and an unknown token. It also caps requests per tenant and keeps cache keys per tenant. A leak test then runs every tenant's queries.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import sqlite3

DOCS = [
    ("vidya", "Mock test 7 answer key physics"),
    ("vidya", "Fee for the crash course is Rs 18000"),
    ("gyan", "Mock test 7 answer key chemistry"),
    ("gyan", "Fee for the crash course is Rs 15000"),
    ("pragati", "Hostel rules and timings"),
]

SESSIONS = {"tok-vidya-student": "vidya", "tok-gyan-student": "gyan", "tok-pragati-admin": "pragati"}


def make_db():
    db = sqlite3.connect(":memory:")
    db.execute("create table docs (tenant text, body text)")
    db.executemany("insert into docs values (?, ?)", DOCS)
    return db


def naive_search(db, query):
    words = query.lower().split()
    rows = db.execute("select tenant, body from docs").fetchall()
    return [(t, b) for t, b in rows if all(w in b.lower() for w in words)]


class TenantStore:
    def __init__(self, db):
        self.db = db
        self.cache = {}
        self.used = {}
        self.limit = {"vidya": 3, "gyan": 3, "pragati": 3}

    def search(self, token, query, claimed_tenant=None):
        tenant = SESSIONS.get(token)
        if tenant is None:
            return "refused: unknown session"
        if claimed_tenant and claimed_tenant != tenant:
            return f"refused: session is for {tenant} not {claimed_tenant}"
        if self.used.get(tenant, 0) >= self.limit[tenant]:
            return f"refused: {tenant} hit its request limit"
        self.used[tenant] = self.used.get(tenant, 0) + 1
        key = (tenant, query)
        if key in self.cache:
            return self.cache[key]
        words = query.lower().split()
        rows = self.db.execute("select tenant, body from docs where tenant = ?", (tenant,)).fetchall()
        result = [(t, b) for t, b in rows if all(w in b.lower() for w in words)]
        self.cache[key] = result
        return result


def leak_test(store):
    leaks = 0
    for token, tenant in SESSIONS.items():
        for query in ("mock test", "fee"):
            result = store.search(token, query)
            if isinstance(result, list):
                leaks += sum(1 for t, _ in result if t != tenant)
    return leaks


def main():
    db = make_db()
    print("Shared index with no tenant filter")
    for t, b in naive_search(db, "mock test answer key"):
        print(f"  vidya student sees [{t}] {b}")
    print()
    print("Tenant scoped store")
    store = TenantStore(db)
    print("  vidya asks mock test:", store.search("tok-vidya-student", "mock test answer key"))
    print("  gyan asks fee:       ", store.search("tok-gyan-student", "fee"))
    print("  gyan claims vidya:   ", store.search("tok-gyan-student", "fee", claimed_tenant="vidya"))
    print("  stolen guess token:  ", store.search("tok-vidya-admin", "fee"))
    for _ in range(3):
        store.search("tok-pragati-admin", "hostel")
    print("  pragati 4th request: ", store.search("tok-pragati-admin", "hostel"))
    print("  gyan still served:   ", store.search("tok-gyan-student", "mock test"))
    print()
    print("Leak test across all tenants:", leak_test(TenantStore(db)), "foreign rows returned")


main()
```

### 6.2 What You Will See

Save the file as tenant_isolation.py and run `python tenant_isolation.py`.

```text
Shared index with no tenant filter
  vidya student sees [vidya] Mock test 7 answer key physics
  vidya student sees [gyan] Mock test 7 answer key chemistry

Tenant scoped store
  vidya asks mock test: [('vidya', 'Mock test 7 answer key physics')]
  gyan asks fee:        [('gyan', 'Fee for the crash course is Rs 15000')]
  gyan claims vidya:    refused: session is for gyan not vidya
  stolen guess token:   refused: unknown session
  pragati 4th request:  refused: pragati hit its request limit
  gyan still served:    [('gyan', 'Mock test 7 answer key chemistry')]

Leak test across all tenants: 0 foreign rows returned
```

### 6.3 How the Code Works

1. **SESSIONS.** Maps each signed token to exactly one tenant.
2. **naive_search.** Searches all rows and ignores the tenant.
3. **TenantStore.search.** Takes the tenant from the token and filters the SQL query.
4. **limit.** Caps requests per tenant so one cannot crowd out others.
5. **leak_test.** Counts rows that belong to a different tenant.

Look at the first part. The naive search gave the Vidya student both answer keys. The tenant store returned only Vidya rows and refused the Gyan student who claimed to be Vidya. Pragati hit its limit on the fourth request while Gyan was still served. The leak test found zero foreign rows.

### 6.4 Try These Changes Yourself

1. Remove the tenant from the cache key and run the leak test.
2. Give each tenant its own table and compare the code.
3. Add an admin token that can read all tenants and log every use.

---

## 7. Common Mistakes

These mistakes open doors between tenants.

### 7.1 Mistakes Teams Make

- Trusting a tenant name in the prompt or request body.
- Tenant filters added in each query by hand and forgotten in one.
- Shared caches keyed only by the question.
- Agent memory shared across tenants.
- One rate limit for all tenants together.
- No leak tests in the release pipeline.

> **Golden Rule**
> 
> Add the tenant filter inside the data layer and not in each query. A filter every developer must remember is a filter someone will forget.

---

## 8. Interview Questions

These questions check whether you understand multi-tenant isolation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a tenant? | One customer organisation on a shared platform. |
| Where should the tenant id come from? | The signed session and never the prompt. |
| Name three places leaks happen. | Search indexes and caches and agent memory. |
| What is a noisy neighbour? | A tenant whose load slows the others. |
| When do you use separate deployments? | For large or regulated tenants. |
| How do you test isolation? | Run each tenant's queries and count foreign rows. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Tenant id from the session only.
- Filter in the data layer.
- Tenant in every cache key.
- Limits per tenant.
- Leak tests on every release.

### 9.2 What Comes Next

Inside one tenant people have different roles. The next lesson **Role-Based Tool Permissions** covers which roles may use which tools.

