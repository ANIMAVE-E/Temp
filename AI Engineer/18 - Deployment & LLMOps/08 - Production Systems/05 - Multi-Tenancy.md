# Multi-Tenancy

*AI Engineer › Deployment & LLMOps › Production Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/multi-tenancy

The previous lesson covered access control ensuring users only see authorized content. This lesson covers multi-tenancy extending that same principle to serving multiple entirely separate customers from one shared RAG system.

![Tenant one's data and tenant two's data isolated on shared infrastructure](../images/multi-tenancy/1785845493108-176594606.png)

*This is exactly what multi-tenancy does: it lets multiple separate customers share infrastructure while keeping their data properly isolated.*

---

## 1. Introduction

### 1.1 What is it?

Multi-tenancy is an architecture where one shared RAG system serves many separate customers called tenants while keeping each tenant's data fully isolated. Every customer company is a tenant. Acme's HR policies must never answer a question from Zenith even though both companies' chunks live in the same vector database and pass through the same API servers.

### 1.2 Why does it exist?

A separate stack per customer means a separate database deployment monitoring setup and on-call rota for each one. For a SaaS product with 500 small customers that is unaffordable and slow to operate. Multi-tenancy shares the infrastructure so its cost is spread across all customers while isolation keeps each customer's data private.

### 1.3 Why should you learn it?

Multi-tenancy is essential for any B2B RAG product. Access control inside one company is about employees. Multi-tenancy is about entire customer companies where a single leak can end a contract and trigger legal obligations under data protection laws such as India's Digital Personal Data Protection Act 2023.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An apartment building shares infrastructure like plumbing and electricity across many separate units but each tenant's individual apartment remains fully private and separate. Multi-tenancy in software works the same way sharing infrastructure while isolating each customer's data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A SaaS company wants to offer a RAG-powered feature to many business customers without building and maintaining a completely separate system for each one. Multi-tenancy solves this by sharing infrastructure efficiently while keeping each customer's data fully isolated.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without careful multi-tenancy design sharing infrastructure across customers risks a serious business-critical failure: one customer accidentally seeing another customer's private data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-tenancy | Serving multiple separate customers from one shared system with full data isolation |
| Tenant | An individual customer or organization using a shared multi-tenant system |
| Tenant isolation | Ensuring one tenant can never access another tenant's data |
| Silo model | Each tenant gets its own index collection or database |
| Pool model | All tenants share one index and every query is filtered by tenant id |
| Bridge model | A mix: most tenants pooled while a few large or regulated tenants get silos |
| Noisy neighbour | One busy tenant slowing down every other tenant on shared infrastructure |

### 3.2 Fundamental principles

A shared RAG infrastructure holds Tenant A data Tenant B data and Tenant C data each fully isolated from the others despite sharing the same underlying system.

![Shared RAG infrastructure holding Tenant A data Tenant B data and Tenant C data each fully isolated](../images/multi-tenancy/1785798027624-294206008.png)

*This full isolation despite shared infrastructure is exactly what defines multi-tenancy distinguishing it from either fully separate systems or a genuinely shared unprotected dataset.*

### 3.3 Important components

- Tenant identification taken from the authenticated session or API key on the server and never from a field the client can edit.
- Isolation mechanisms such as a separate collection or namespace per tenant or a mandatory tenant id filter on a shared index.
- Shared infrastructure such as the vector database embedding service and LLM gateway used efficiently across all tenants.
- Per-tenant quotas and usage metering so one tenant cannot starve the others.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Authenticate the request and look up which tenant the user or API key belongs to on the server.
> - Route to that tenant's collection or namespace in the silo model or attach a tenant id filter in the pool model.
> - Retrieve only that tenant's content. A request with no tenant id is rejected rather than searched.
> - Generate the answer and tag the logs cache entries and usage metrics with the same tenant id.

### 4.2 Internal processing

There are three standard designs. In the silo model each tenant has its own collection namespace or even its own database. Isolation is strong and deleting a tenant is one operation but thousands of small collections add overhead. In the pool model every tenant shares one index and each chunk carries a tenant id that every query must filter on. It is cheap and simple to operate but a single missing filter leaks data. The bridge model mixes the two: small customers share a pool while large or regulated customers get their own silo.

![Separate indexes per tenant giving strong isolation with more infrastructure and shared index with tenant metadata filter being efficient but requiring careful filtering](../images/multi-tenancy/1785798029022-757734086.png)

*Choosing between these two strategies depends on the specific scale isolation requirements and cost constraints of the application.*

### 4.3 Data flow

A filtering bug or missing tenant check could allow Tenant A to see Tenant B's data. This usually happens in a side path that was added later such as an admin search a background re-ranking job or a cache lookup that does not include the tenant id.

![A filtering bug or missing tenant check allowing Tenant A to see Tenant B data](../images/multi-tenancy/1785798030460-579170241.png)

*This exact risk is precisely why multi-tenant isolation needs to be tested rigorously and defended in depth since a single bug here can be catastrophic.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Access control covered in the previous lesson is exactly what multi-tenancy applies at the customer level treating each tenant almost like its own highly restricted access group.

![Access control covered in previous lesson having multi-tenancy be access control applied at customer level](../images/multi-tenancy/1785798031993-55466695.png)

*This connection confirms exactly how multi-tenancy generalizes the access control principles covered in the previous lesson to an entire organization rather than just individual users.*

### 5.2 Component interaction

- Multi-tenancy directly extends access control covered in the previous lesson to the level of entire customer organizations.
- It relies on the same metadata filtering mechanism covered in an earlier module used for access control generally.
- Rate limiting covered in the next lesson often gets applied per tenant to ensure fair resource usage across customers.

### 5.3 Scalability considerations

Tenant sizes are very uneven. A few tenants may hold most of the data while hundreds hold a few hundred documents each. Collection per tenant does not scale well to tens of thousands of tiny tenants in many databases so pool them and give silos only to the large ones. Watch for noisy neighbours: one tenant bulk uploading five million documents can slow ingestion and search for everyone unless ingestion queues and query rate limits are per tenant.

### 5.4 Where it fits in production

Multi-tenancy fits into every RAG product serving multiple business customers from shared infrastructure. The tenant id must flow through every layer: ingestion jobs embedding and response cache keys vector queries logs evaluation sets and billing. Any layer that forgets it is a potential leak.

---

## 6. Examples

### 6.1 Beginner example

A pool model in plain Python. The tenant id is bound once from the authenticated session and every search uses it so request handlers cannot forget the filter.

```python
class TenantScopedStore:
    def __init__(self, rows, tenant_id):
        if not tenant_id:
            raise ValueError("tenant_id is required")
        self._rows = rows
        self.tenant_id = tenant_id

    def search(self, query, top_k=3):
        words = set(query.lower().split())
        own = [r for r in self._rows if r["tenant_id"] == self.tenant_id]
        scored = [(len(words & set(r["text"].lower().split())), r) for r in own]
        hits = [r for s, r in sorted(scored, key=lambda x: -x[0]) if s > 0][:top_k]
        return [r["text"] for r in hits]


ROWS = [
    {"tenant_id": "acme", "text": "Acme refund window is 30 days"},
    {"tenant_id": "acme", "text": "Acme support hours are 9 to 6 IST"},
    {"tenant_id": "zenith", "text": "Zenith refund window is 7 days"},
]

SESSIONS = {"token-a": "acme", "token-z": "zenith"}


def handle_request(auth_token, question):
    tenant_id = SESSIONS[auth_token]
    store = TenantScopedStore(ROWS, tenant_id)
    return store.search(question)


print(handle_request("token-a", "what is the refund window"))
print(handle_request("token-z", "what is the refund window"))
try:
    TenantScopedStore(ROWS, "")
except ValueError as e:
    print("blocked:", e)
```

```text
['Acme refund window is 30 days']
['Zenith refund window is 7 days']
blocked: tenant_id is required
```

Both tenants ask the same question and each gets only its own policy. Creating a store without a tenant id fails loudly instead of silently searching everything.

### 6.2 Intermediate example

The silo model with Chroma. Each tenant gets its own collection so a query cannot reach another tenant's data at all and offboarding a customer is a single delete. Small fixed vectors stand in for real embeddings so the example runs offline.

```python
import chromadb

client = chromadb.EphemeralClient()

def tenant_collection(tenant_id):
    return client.get_or_create_collection(f"kb_{tenant_id}", embedding_function=None)

tenant_collection("acme").add(
    ids=["a1"], documents=["Acme refund window is 30 days"], embeddings=[[1.0, 0.0]]
)
tenant_collection("zenith").add(
    ids=["z1"], documents=["Zenith refund window is 7 days"], embeddings=[[1.0, 0.0]]
)

res = tenant_collection("acme").query(query_embeddings=[[1.0, 0.0]], n_results=1)
print(res["documents"][0])

client.delete_collection("kb_zenith")
print(sorted(c.name for c in client.list_collections()))
```

```text
['Acme refund window is 30 days']
['kb_acme']
```

After Zenith leaves only Acme's collection remains. In a pool model the same offboarding needs a delete by tenant id filter and a check that nothing was missed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> B2B SaaS companies offering RAG features commonly use a bridge design. Most customers share pooled indexes with a mandatory tenant filter while large enterprise customers who ask for stronger isolation get dedicated collections or clusters. Automated isolation tests run on every deployment because a leak between customers is a trust destroying incident.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working pool model with a tenant-aware cache and an automated isolation test that uses canary documents: a unique string planted in each tenant that must never be retrievable by any other tenant.

```python
import re


class SharedVectorStore:
    def __init__(self):
        self.rows = []

    def add(self, tenant_id, doc_id, text):
        self.rows.append({"tenant_id": tenant_id, "doc_id": doc_id, "text": text})

    def search(self, query, top_k, where):
        q = set(re.findall(r"[a-z0-9]+", query.lower()))
        rows = [r for r in self.rows if all(r[k] == v for k, v in where.items())]
        scored = [(len(q & set(re.findall(r"[a-z0-9]+", r["text"].lower()))), r) for r in rows]
        return [r for s, r in sorted(scored, key=lambda x: -x[0]) if s > 0][:top_k]


class TenantRAG:
    def __init__(self, store):
        self.store = store
        self.cache = {}

    def retrieve(self, tenant_id, question, top_k=3):
        if not tenant_id:
            raise ValueError("tenant_id is required")
        return self.store.search(question, top_k, where={"tenant_id": tenant_id})

    def ask(self, tenant_id, question):
        key = (tenant_id, question.strip().lower())
        if key not in self.cache:
            hits = self.retrieve(tenant_id, question)
            self.cache[key] = [h["doc_id"] for h in hits]
        return self.cache[key]


def isolation_test(rag, tenants, probes):
    leaks = []
    for tenant in tenants:
        for probe in probes:
            for hit in rag.retrieve(tenant, probe):
                if hit["tenant_id"] != tenant:
                    leaks.append((tenant, probe, hit["doc_id"]))
    return leaks


store = SharedVectorStore()
store.add("acme", "acme-hr-1", "Acme leave policy gives 24 paid leaves a year")
store.add("acme", "acme-canary", "canary token acme 7f3k")
store.add("zenith", "zen-hr-1", "Zenith leave policy gives 18 paid leaves a year")
store.add("zenith", "zen-canary", "canary token zenith 9q2m")

rag = TenantRAG(store)
print(rag.ask("acme", "How many paid leaves do we get?"))
print(rag.ask("zenith", "How many paid leaves do we get?"))
print(isolation_test(rag, ["acme", "zenith"], ["canary token", "leave policy"]))
```

```text
['acme-hr-1']
['zen-hr-1']
[]
```

### 7.2 Code explanation

- retrieve refuses to run without a tenant id and always passes it to the store as a filter.
- The cache key includes the tenant id. Without it Zenith asking the same question as Acme would receive Acme's cached answer.
- isolation_test asks every probe question as every tenant and reports any hit owned by another tenant. The empty list in the output means no leaks.
- The canary documents give the test something unique to search for so a leak is easy to detect.

### 7.3 Best coding practices

- Make tenant_id a required non-optional parameter everywhere in the codebase preventing accidental omission.
- Put the tenant id in every cache key log line and metric.
- Run canary based isolation tests in CI and on a schedule in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pinecone namespaces: one namespace per tenant inside an index.
- Weaviate built-in multi-tenancy where each tenant gets its own shard inside a collection.
- Qdrant payload based partitioning with a tenant field indexed using the is_tenant option.
- Milvus partition keys and pgvector with PostgreSQL row level security for pooled designs.

### 8.2 Frameworks

The AWS Well-Architected SaaS Lens describes the silo pool and bridge isolation models and is a good reference when choosing a design. Application frameworks such as LangChain and LlamaIndex simply pass the namespace or filter through to the vector store so the isolation guarantee comes from the store and your code not from the framework.

### 8.3 Tools

Isolation testing should use canary documents and a matrix of tenant by query tests. Run it in the deployment pipeline and as a scheduled job in production so a bad config change is caught within hours.

### 8.4 When to use each

Use the pool model for many small tenants. Use silos for tenants with strict contracts data residency needs or very large data. Use the bridge model when you have both which is common once a product has a few enterprise customers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables efficient infrastructure sharing across many customers reducing overall cost.
- Provides a consistent well-tested architecture pattern for isolating customer data.

### 9.2 Drawbacks

- A single isolation bug can cause a serious business-critical data leak between customers.
- Requires careful rigorous testing to maintain confidence in isolation guarantees.

### 9.3 Trade-offs

Multi-tenancy trades some architectural complexity and isolation risk for significant infrastructure cost savings compared to fully separate systems per customer.

### 9.4 Common mistakes

- Making tenant_id an optional parameter risking accidental omission and cross-tenant data exposure.
- Not testing isolation rigorously enough before deploying a multi-tenant system to real customers.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice makes tenant identification mandatory everywhere and tests isolation rigorously before and after every deployment.

### 10.2 Optimization techniques

Use the bridge model: dedicated indexes for tenants with strict isolation requirements and a shared filtered pool for the majority of standard-tier customers.

### 10.3 Performance recommendations

Meter queries tokens and storage per tenant and enforce per-tenant quotas so performance stays fair and predictable across all customers sharing the infrastructure.

---

## 11. Real Company Usage

### 11.1 Pinecone

Pinecone's documentation recommends one namespace per tenant for multitenant applications. Each query targets a single namespace and deleting a namespace removes that tenant's data in one operation.

### 11.2 Weaviate

Weaviate added native multi-tenancy in version 1.20. Each tenant gets its own shard within a collection and inactive tenants can be deactivated to free memory.

### 11.3 Qdrant

Qdrant recommends a single collection with a tenant id payload field for most multitenant setups. Marking that field with is_tenant lets the storage keep each tenant's vectors together for faster filtered search.

### 11.4 Milvus

Milvus offers a partition key. Setting the tenant id as the partition key keeps tenants' data in separate partitions and lets queries filter on it efficiently.

### 11.5 Azure AI Search

Microsoft's guidance on multitenant SaaS applications with Azure AI Search compares an index per tenant a search service per tenant and mixed designs which map directly to the pool silo and bridge models.

### 11.6 Amazon Web Services

AWS documents the silo pool and bridge models in its SaaS Lens and has published guidance on building multi-tenant RAG with Amazon Bedrock Knowledge Bases using metadata filtering on a tenant attribute.

### 11.7 Production architecture

A typical B2B RAG SaaS product uses multi-tenant architecture rigorously testing isolation as a core non-negotiable requirement.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi-tenant RAG system and rigorously test that tenant isolation holds under a variety of scenarios.

### 12.2 Step-by-step implementation

1. Set up a shared vector index storing content for at least two separate simulated tenants.
2. Implement tenant-filtered retrieval requiring an explicit tenant identifier.
3. Test queries from each tenant and confirm results never include the other tenant's data.
4. Deliberately attempt to trigger a cross-tenant leak and confirm the system correctly prevents it.

### 12.3 Production-ready approach

A production-ready approach makes tenant identification mandatory throughout the codebase puts the tenant id in every cache key and log line and runs canary based isolation tests in every deployment pipeline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is a code path that forgets to apply the tenant filter silently allowing cross-tenant data exposure.

### 13.2 Debugging techniques

If a tenant reports seeing unexpected data treat it as a critical incident and immediately audit every retrieval code path for missing tenant filters.

### 13.3 Monitoring

Run the canary isolation test on a schedule in production and alert on any hit. Treat even a single detected leak as a critical incident.

### 13.4 Logging

Log tenant identifiers alongside every request and retrieval providing a clear audit trail for isolation verification.

### 13.5 Security

Treat tenant isolation as the single most critical security requirement in a multi-tenant system since a violation directly breaks customer trust.

### 13.6 Cost optimization

Shared infrastructure across tenants significantly reduces cost compared to fully separate systems the primary economic motivation for multi-tenancy.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-tenancy serves multiple separate customers from one shared system while fully isolating each tenant's data.
- It extends access control covered in the previous lesson to the level of entire customer organizations.
- Rigorous isolation testing is essential since a single bug can cause a serious data leak.

### 14.2 Important points to remember

- Make tenant identification mandatory everywhere in the codebase.
- Test isolation rigorously as a core non-negotiable requirement.
- The next lesson covers rate limiting preventing any single user from overwhelming the system.

### 14.3 Quick revision

Multi-tenancy serves multiple separate customers from one shared RAG system while fully isolating each tenant's data extending access control principles to the organizational level. The next lesson covers rate limiting exploring how to prevent any single user or tenant from overwhelming the shared system.

