# Multi-Tenant Agent Architecture

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-multi-tenant-agent-architecture

Many agent products serve several customer firms from one deployment. Each firm is a tenant with its own documents and settings and users and bill. Sharing servers and databases keeps costs low. It also means one missed filter can show one firm's private price list to its rival. One firm's big batch can use up a shared model budget so others get nothing. **Multi-tenant agent architecture** keeps tenants apart while they share the system. Every request carries a tenant id that comes from authentication and never from the user's text. Every query and search and cache key is scoped by that id through one shared layer. Each tenant has its own limits and budget. Isolation tests run on every release to prove no data crosses over.

![A request carries a tenant id. A tenant scope is applied to every query. Cache keys and indexes are split by tenant. Budget and limits are per tenant. The answer comes from that tenant only](../images/aad-multi-tenant-agent-architecture/overview.png)

*Shared system with separate worlds inside.*

This lesson covers the ways to split tenant data and where leaks hide in agents. It also covers fair limits per tenant. A Python example then serves two marble firms from one store with and without a tenant scope.

---

## 1. Understanding Multi-Tenancy

These words describe serving many customer firms from one system.

- **Tenant:** One customer firm with its own data and users and settings.
- **Tenant id:** The value that marks which tenant a request or record belongs to.
- **Isolation:** Making sure no tenant can see or affect another's data.
- **Scoped access layer:** Shared code that adds the tenant filter to every query.
- **Noisy neighbour:** A tenant whose heavy use slows or blocks others.
- **Isolation test:** A test that tries every query as each tenant and looks for leaks.

> 💡 **Think of It Like This**
> 
> Think of a large warehouse in Kishangarh rented by several marble traders. Each trader has a locked cage with his own slabs and price sheets. The warehouse staff are shared but they only open the cage of the trader who shows his card.
> 
> Each trader also gets a fixed number of loading slots a day so one big order cannot block the gate for everyone.
> 
> **Each trader is a tenant. The locked cage is isolation. The card check is the scoped access layer. Loading slots are per tenant limits.**

---

## 2. A Real Story: The Rival's Price

Kishangarh is a town in Ajmer district of Rajasthan. It has one of the biggest marble markets in Asia with hundreds of trading yards.

### 2.1 The Setup

A software firm in Kishangarh sold a sales agent to marble trading firms. Each firm uploaded its price lists and policies and the agent answered buyer questions. Founder Sandeep Agarwal wanted to serve many firms from one setup to keep the price low. Developer Ankita Jain stored every firm's documents in one search table.

### 2.2 What Went Wrong

A buyer of Shree Granites asked for the price of Makrana white marble. The search found the price lists of two firms and the agent quoted the rival's lower price. In the same week one firm ran a large batch of questions and used the whole shared model budget by noon. Other firms got errors for the rest of the day.

Two firms cancelled and one asked for proof that its data was never shown to others.

![One search index held all firms. A rival price list appeared in the answer. One firm used up the shared budget. Firms lost trust and cancelled](../images/aad-multi-tenant-agent-architecture/leak.png)

*One missing filter crossed the line.*

### 2.3 Tenant Scope Everywhere

Ankita rebuilt the data layer around the tenant.

> 💡 **Step by Step**
> 
> - The tenant id came from the API key and never from the question.
> - All reads went through one scoped layer that added the tenant filter.
> - Search indexes and cache keys included the tenant id.
> - Each firm got its own daily token budget.
> - An isolation test ran every query as every tenant before release.
> - Logs recorded the tenant on every line.

---

## 3. Ways to Split Tenant Data

There are three common levels of separation.

![Shared tables with a tenant column are cheapest and need a strict scope. A schema or index per tenant is the middle ground. A database per tenant is the strongest split and the most work](../images/aad-multi-tenant-agent-architecture/models.png)

*Pick by risk and size.*

| Model | Good For | Watch Out |
|---|---|---|
| Shared tables | Many small tenants | Every query must filter |
| Schema or index per tenant | Medium tenants with private search | Many objects to manage |
| Database per tenant | Large or regulated tenants | Cost and migrations multiply |

With shared tables in PostgreSQL you can add row level security as a second guard. A policy such as `USING (tenant_id = current_setting('app.tenant'))` makes the database itself hide rows of other tenants even when one query forgets its filter. The app sets `app.tenant` at the start of each transaction from the authenticated tenant and never from the request text.

> **Golden Rule**
> 
> Take the tenant id from authentication and never from anything the user or the model writes. A prompt that says I am tenant B must change nothing.

---

## 4. Where Agents Leak

Agents have more places to leak than plain apps.

- **Retrieval:** A vector search without a tenant filter.
- **Caches:** Answers cached by question alone.
- **Memory:** Long term memory shared across tenants.
- **Prompts and examples:** One tenant's custom prompt used for another.
- **Logs and traces:** Shared dashboards showing other tenants' text.
- **Fine tuning:** Training on one tenant's data and serving all.
- **Tool calls:** A tool that uses one shared service account can act on another tenant's records. Pass the tenant to every tool and give each tenant its own credentials where the outside system allows it.

---

## 5. Fair Limits per Tenant

Shared capacity needs a share for each tenant.

- **Token budgets:** A daily or monthly cap per tenant plan.
- **Rate limits:** Requests per minute per tenant.
- **Queue lanes:** Fair queuing so one tenant cannot block others.
- **Cost tracking:** Tag every model call with the tenant for billing.

---

## 6. Multi-Tenancy in Python

This example keeps two marble firms' documents in one sqlite table. Shree Granites asks about Makrana white marble once through an unscoped search and once through the TenantScope layer. It then compares shared and scoped cache keys. Next it compares one shared token pool with a budget per tenant. Last it runs an isolation test and tries an unknown tenant.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import sqlite3

DOCS = [
    ("rk-marbles", "price list", "Makrana white marble Rs 210 per sq ft for RK Marbles dealers"),
    ("rk-marbles", "policy", "RK Marbles gives 2 percent off for cash"),
    ("shree-granites", "price list", "Makrana white marble Rs 245 per sq ft for Shree Granites buyers"),
    ("shree-granites", "policy", "Shree Granites delivers free within 50 km"),
]
PLANS = {"rk-marbles": 50_000, "shree-granites": 20_000}


def setup():
    db = sqlite3.connect(":memory:")
    db.execute("CREATE TABLE docs (tenant TEXT NOT NULL, kind TEXT, body TEXT)")
    db.execute("CREATE INDEX docs_tenant ON docs(tenant)")
    db.executemany("INSERT INTO docs VALUES (?, ?, ?)", DOCS)
    return db


def search_unscoped(db, query):
    rows = db.execute("SELECT tenant, body FROM docs WHERE body LIKE ?", (f"%{query}%",)).fetchall()
    return rows


class TenantScope:
    def __init__(self, db, tenant):
        if tenant not in PLANS:
            raise PermissionError(f"unknown tenant {tenant}")
        self.db = db
        self.tenant = tenant

    def search(self, query):
        return self.db.execute(
            "SELECT tenant, body FROM docs WHERE tenant = ? AND body LIKE ?", (self.tenant, f"%{query}%")
        ).fetchall()

    def cache_key(self, question):
        return f"answer:{self.tenant}:{question.lower()}"


class Budgets:
    def __init__(self):
        self.used = {t: 0 for t in PLANS}

    def spend(self, tenant, tokens):
        if self.used[tenant] + tokens > PLANS[tenant]:
            return False
        self.used[tenant] += tokens
        return True


def isolation_test(db):
    leaks = 0
    for tenant in PLANS:
        scope = TenantScope(db, tenant)
        for word in ("marble", "Makrana", "delivers", "cash", "Rs"):
            leaks += sum(1 for t, _ in scope.search(word) if t != tenant)
    return leaks


def main():
    db = setup()
    question = "Makrana"
    print("Shree Granites asks for the Makrana white price")
    print("  unscoped search returns:")
    for tenant, body in search_unscoped(db, question):
        flag = "  <- belongs to another tenant" if tenant != "shree-granites" else ""
        print(f"    {body}{flag}")
    print("  scoped search returns:")
    for tenant, body in TenantScope(db, "shree-granites").search(question):
        print(f"    {body}")
    print()

    print("Cache keys")
    shared = f"answer:{question.lower()}"
    print(f"  shared key for both tenants: {shared}")
    print(f"  scoped keys: {TenantScope(db, 'rk-marbles').cache_key(question)} and {TenantScope(db, 'shree-granites').cache_key(question)}")
    print()

    print("Token budgets per tenant per day")
    shared_pool, used = 70_000, 0
    shree_served = 0
    for n in range(40):
        if used + 2_000 <= shared_pool:
            used += 2_000
    for n in range(10):
        if used + 2_000 <= shared_pool:
            used += 2_000
            shree_served += 1
    print(f"  one shared pool: RK Marbles runs a 40 question batch first and Shree Granites gets {shree_served} of 10 answers")
    budgets = Budgets()
    rk = sum(budgets.spend("rk-marbles", 2_000) for _ in range(40))
    shree = sum(budgets.spend("shree-granites", 2_000) for _ in range(10))
    print(f"  own budgets: RK Marbles gets {rk} of 40 and Shree Granites gets {shree} of 10")
    print()

    print(f"Isolation test across every tenant and query word: {isolation_test(db)} leaks")
    try:
        TenantScope(db, "unknown-firm")
    except PermissionError as err:
        print(f"Unknown tenant: {err}")


main()
```

### 6.2 What You Will See

Save the file as multi_tenant.py and run `python multi_tenant.py`.

```text
Shree Granites asks for the Makrana white price
  unscoped search returns:
    Makrana white marble Rs 210 per sq ft for RK Marbles dealers  <- belongs to another tenant
    Makrana white marble Rs 245 per sq ft for Shree Granites buyers
  scoped search returns:
    Makrana white marble Rs 245 per sq ft for Shree Granites buyers

Cache keys
  shared key for both tenants: answer:makrana
  scoped keys: answer:rk-marbles:makrana and answer:shree-granites:makrana

Token budgets per tenant per day
  one shared pool: RK Marbles runs a 40 question batch first and Shree Granites gets 0 of 10 answers
  own budgets: RK Marbles gets 25 of 40 and Shree Granites gets 10 of 10

Isolation test across every tenant and query word: 0 leaks
Unknown tenant: unknown tenant unknown-firm
```

### 6.3 How the Code Works

1. **search_unscoped.** Searches every document with no tenant filter.
2. **TenantScope.** Refuses unknown tenants and adds the tenant to every search and cache key.
3. **Budgets.** Keeps a token budget per tenant plan.
4. **isolation_test.** Searches many words as every tenant and counts rows from others.
5. **main.** Runs the search and cache and budget comparisons.

Look at the unscoped search. It returned the RK Marbles price to a Shree Granites buyer. The scoped search returned only Shree Granites data. A shared cache key would also have mixed the two firms. With one shared pool RK Marbles used it all and Shree Granites got no answers. With its own budget Shree Granites got all ten. The isolation test found no leaks.

### 6.4 Try These Changes Yourself

1. Add a third tenant and run the isolation test again.
2. Make the unscoped search part of the isolation test and count leaks.
3. Add a per tenant requests per minute limit.

---

## 7. Common Mistakes

These mistakes break trust between tenants.

### 7.1 Mistakes Teams Make

- Tenant filters written by hand in each query.
- Tenant id taken from user input.
- Search indexes and caches shared without tenant keys.
- One budget for every tenant.
- No isolation tests.
- Logs that mix tenant text on shared screens.

> **Golden Rule**
> 
> Run an isolation test on every release. It is the only proof you can show a customer that their data stays theirs.

---

## 8. Interview Questions

These questions check whether you understand multi-tenant agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a tenant? | One customer firm with its own data and users. |
| Where should the tenant id come from? | Authentication and never user text. |
| Name two agent specific leak points. | Retrieval indexes and caches. |
| What is a noisy neighbour? | A tenant whose load hurts others. |
| When choose a database per tenant? | For large or regulated tenants. |
| How do you prove isolation? | Run every query as each tenant and check for foreign rows. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Tenant id from authentication.
- One scoped layer for all reads.
- Tenant in every index and cache key.
- Budgets and limits per tenant.
- Isolation tests on every release.

### 9.2 What Comes Next

Limits protect a shared system from overload. The next lesson **API Rate Limiting** covers how to cap requests fairly.

