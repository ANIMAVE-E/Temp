# Access Control

*AI Engineer › AI Safety & Evaluation › Security & Abuse Prevention* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/access-control

The previous lesson covered security protecting a RAG system from misuse and attack. This lesson covers access control specifically ensuring users only ever see content they are actually authorized to view.

![A user checked against what they are allowed to see with only permitted data returned](../images/access-control/1785845491344-64257010.png)

*This is exactly what access control does: it ensures a user only ever sees data they are actually permitted to see.*

---

## 1. Introduction

### 1.1 What is it?

Access control in RAG means the system retrieves and returns only the content that the specific person asking is allowed to see. The rule is easy to state: an answer must never contain anything the user could not have opened in the original source system. If Asha in engineering cannot open the salary sheet in SharePoint she must not be able to get its contents by asking the chatbot either.

### 1.2 Why does it exist?

A shared knowledge base mixes content of very different sensitivity. Leave policies are open to everyone while salary bands board notes and customer contracts are restricted. A vector index knows nothing about this. It simply returns whatever is most similar to the query. Without an explicit permission check an innocent question like what is the salary budget can pull a restricted chunk straight into the prompt.

### 1.3 Why should you learn it?

Permission leaks are one of the most common reasons security teams block enterprise RAG pilots. Once a model has read a restricted chunk you cannot reliably stop it from paraphrasing that chunk in its answer. So access control has to be designed into retrieval from the first day. It is also a standard follow-up question in RAG system design interviews.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A company's shared file system uses folder permissions so employees only see documents relevant and appropriate to their role not the entire company's files. Access control gives a RAG system this same permission-based filtering.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system built over company documents could accidentally answer a question using confidential HR or financial content that the asking user has no permission to see. Access control solves this by filtering retrieval to only authorized content.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without access control a RAG system becomes a quiet data leakage channel. Nobody sees an error. The model just answers fluently from content the user should never have seen and the leak is discovered only when someone notices a number they were not supposed to know.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Access control | Ensuring users only retrieve and see content they are authorized to view |
| Role-based access control (RBAC) | Granting permissions based on a user's assigned role such as hr or manager |
| Access control list (ACL) | The list of users or groups allowed to read a specific document copied from the source system |
| Attribute-based access control (ABAC) | Rules evaluated on attributes such as region department or clearance level at query time |
| Pre-filtering | Passing the permission condition into the vector search so only allowed chunks are ever candidates |
| Post-filtering | Searching first and removing forbidden results afterwards which can leave too few results |
| Deny by default | A user or chunk with no matching permission gets nothing rather than everything |

### 3.2 Fundamental principles

Every query follows one principle: filter first and generate second. The user's identity decides which chunks are even eligible for retrieval and only those chunks can reach the language model. Treat the prompt as the security boundary. Anything that enters the prompt should be considered visible to the user because the model may quote or paraphrase it.

![A user query retrieving candidates filtering by user permissions only authorized content reaching generation](../images/access-control/1785797935250-940395543.png)

*This filter-before-generate flow is exactly what defines access control ensuring the language model never even sees content the user is not authorized to view.*

### 3.3 Important components

- User identity and group membership resolved on the server from the login session or the identity provider and never taken from a value the client sends.
- Permission metadata on every chunk such as the list of groups allowed to read it copied from the source document's ACL at ingestion time.
- A filter applied inside retrieval using the metadata filtering covered in an earlier module so forbidden chunks are never candidates.
- An audit log recording who asked what and which document ids were returned.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - At ingestion copy each document's access control list from the source system onto every chunk created from it.
> - When a request arrives authenticate the user and look up their groups on the server.
> - Run the vector search with a filter that only matches chunks allowed for those groups. A user with no groups gets no results.
> - Generate the answer using only these authorized chunks and log the decision for audit.

### 4.2 Internal processing

There are three common models. Role-based access control (RBAC) ties permissions to a role such as hr or manager. Document-level access control copies each document's access control list from the source system onto its chunks. Attribute-based access control (ABAC) evaluates conditions at query time such as region equals India or clearance level at least 3. Most enterprise RAG systems combine the first two: chunks carry the groups allowed to read them and the user's groups come from the identity provider. ABAC is added when rules depend on context.

![Access control models including role-based permissions tied to user role document-level permissions tied to each document and attribute-based permissions based on dynamic conditions](../images/access-control/1785797936707-162805583.png)

*Choosing the right model or combination of models depends on how the specific application's content and user permissions are actually structured.*

### 4.3 Data flow

No access control in retrieval means the model might generate an answer from unauthorized content. Access control applied means the model only sees what the user is allowed to see. Filtering the final answer instead does not work because by then the model has already read the restricted text and may have paraphrased it in words no filter can recognise.

![No access control in retrieval meaning the model might generate an answer from unauthorized content and access control applied meaning the model only sees what user is allowed](../images/access-control/1785797938420-991751330.png)

*This exact risk is precisely why access control needs to happen before generation not as an afterthought applied to the final answer.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Metadata filtering covered in an earlier module provides exactly the mechanism needed to implement access control in a RAG retrieval pipeline.

![Metadata filtering covered in an earlier module providing the mechanism for access control](../images/access-control/1785797939922-265757389.png)

*This direct connection confirms exactly how access control is implemented in practice reusing the same metadata filtering technique covered earlier for a security purpose.*

### 5.2 Pre-filtering versus post-filtering

There are two places to apply the permission check. Pre-filtering passes the condition into the vector database query so the search only considers allowed chunks and still returns up to top-K results. Post-filtering fetches more candidates than needed and drops the forbidden ones afterwards. Post-filtering is easy to bolt on but it can return too few results or none at all when a user can see only a small slice of the corpus. For example if a user can read 1 percent of the chunks and you fetch the top 15 the expected number of allowed results is well under one. Prefer pre-filtering whenever the vector database supports filtered search which most modern ones do.

### 5.3 Component interaction

- Access control directly reuses metadata filtering covered in an earlier module applied specifically for permission enforcement.
- It is one specific essential aspect of the broader security practice covered in the previous lesson.
- Multi-tenancy covered in the next lesson extends access control to the case of serving entirely separate customers from one shared system.

### 5.4 Scalability considerations

Group lists get long. A user may belong to hundreds of groups and a document may allow dozens. Store the allowed groups as an indexed metadata field and keep the filter as a single any-of condition. Some approximate nearest neighbour indexes slow down or lose recall when a filter is very selective so test filtered queries at realistic selectivity. Permission changes must also propagate quickly. When someone leaves the hr group the index should stop returning hr chunks to them within minutes not at the next weekly re-index.

### 5.5 Where it fits in production

Access control sits between the identity layer and the retriever. The API server authenticates the user resolves their groups and passes them to the retriever as a filter. Every cache in the pipeline including the response cache from earlier in this module must include the user's permission set in its key. Otherwise a cached answer built from hr documents can be served to an engineer who asks the same question.

---

## 6. Examples

### 6.1 Beginner example

Start with four documents and two employees. Each document lists the groups allowed to read it and the user's groups are looked up on the server from the user id. An unknown user gets nothing which is the deny by default rule.

```python
DOCS = [
    {"id": "hr-1", "text": "Salary bands for 2026 by level", "allowed_groups": {"hr", "leadership"}},
    {"id": "pol-1", "text": "Leave policy and salary credit date for all employees", "allowed_groups": {"all-employees"}},
    {"id": "fin-1", "text": "Quarterly revenue forecast and salary budget", "allowed_groups": {"finance"}},
    {"id": "eng-1", "text": "On-call rotation guide for engineers", "allowed_groups": {"engineering"}},
]

USER_GROUPS = {
    "asha": {"all-employees", "engineering"},
    "ravi": {"all-employees", "hr"},
}


def groups_for(user_id):
    return USER_GROUPS.get(user_id, set())


def score(query, text):
    return len(set(query.lower().split()) & set(text.lower().split()))


def secure_search(query, user_id, top_k=2):
    groups = groups_for(user_id)
    allowed = [d for d in DOCS if d["allowed_groups"] & groups]
    ranked = sorted(allowed, key=lambda d: score(query, d["text"]), reverse=True)
    return [d["id"] for d in ranked[:top_k] if score(query, d["text"]) > 0]


print(secure_search("salary", "asha"))
print(secure_search("salary", "ravi"))
print(secure_search("salary", "stranger"))
```

```text
['pol-1']
['hr-1', 'pol-1']
[]
```

Both employees asked the same question. Asha only sees the general policy while Ravi from hr also sees the salary bands. The finance document never appears for either of them.

### 6.2 Intermediate example

The same idea inside a real vector database. Chroma accepts a where filter with the $in operator so the permission check runs inside the search itself. This is pre-filtering. The tiny two-dimensional vectors stand in for real embeddings so the example runs without downloading a model.

```python
import chromadb

client = chromadb.EphemeralClient()
col = client.create_collection("company_docs", embedding_function=None)

col.add(
    ids=["hr-1", "pol-1", "fin-1"],
    documents=[
        "Salary bands for 2026 by level",
        "Leave policy and salary credit date",
        "Salary budget in the revenue forecast",
    ],
    embeddings=[[0.9, 0.1], [0.7, 0.3], [0.8, 0.2]],
    metadatas=[{"group": "hr"}, {"group": "all-employees"}, {"group": "finance"}],
)

user_groups = ["all-employees", "engineering"]
res = col.query(
    query_embeddings=[[1.0, 0.0]],
    n_results=2,
    where={"group": {"$in": user_groups}},
)
print(res["ids"][0])
```

```text
['pol-1']
```

n_results is 2 but only one chunk comes back because Asha's groups allow only one of the three documents. The hr and finance chunks were never candidates so the model could not see them even by accident.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise RAG systems built over internal documents almost always need access control because HR finance and legal content has strict visibility rules. The usual design copies permissions from the source system such as SharePoint Google Drive or Confluence onto each chunk at ingestion and filters every query by the user's groups from the company identity provider.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete version below adds the production pieces: groups are resolved on the server from the logged-in email the filter runs before ranking every request is written to an audit log and a permission fingerprint is returned for use in cache keys.

```python
import hashlib
from datetime import datetime, timezone

DIRECTORY = {
    "asha@corp.in": {"all-employees", "engineering"},
    "ravi@corp.in": {"all-employees", "hr"},
}

CHUNKS = [
    {"id": "hr-1#0", "text": "Salary bands for 2026 by level", "allowed": {"hr", "leadership"}},
    {"id": "pol-1#0", "text": "Salary is credited on the last working day of the month", "allowed": {"all-employees"}},
    {"id": "eng-1#0", "text": "On-call engineers get a fixed allowance per week", "allowed": {"engineering"}},
]

AUDIT_LOG = []


def resolve_groups(user_email):
    return DIRECTORY.get(user_email, set())


def permission_key(groups):
    return hashlib.sha256(",".join(sorted(groups)).encode()).hexdigest()[:12]


def overlap(query, text):
    return len(set(query.lower().split()) & set(text.lower().split()))


def retrieve_for_user(query, user_email, top_k=3):
    groups = resolve_groups(user_email)
    eligible = [c for c in CHUNKS if c["allowed"] & groups]
    ranked = sorted(eligible, key=lambda c: overlap(query, c["text"]), reverse=True)
    hits = [c for c in ranked if overlap(query, c["text"]) > 0][:top_k]
    AUDIT_LOG.append({
        "at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "user": user_email,
        "groups": sorted(groups),
        "returned": [c["id"] for c in hits],
        "blocked": len(CHUNKS) - len(eligible),
    })
    return hits, permission_key(groups)


hits, cache_key = retrieve_for_user("when is salary credited", "asha@corp.in")
print([c["id"] for c in hits])
hits, _ = retrieve_for_user("salary bands", "ravi@corp.in")
print([c["id"] for c in hits])
print({k: AUDIT_LOG[0][k] for k in ("user", "returned", "blocked")})
```

```text
['pol-1#0']
['hr-1#0', 'pol-1#0']
{'user': 'asha@corp.in', 'returned': ['pol-1#0'], 'blocked': 1}
```

### 7.2 Code explanation

- resolve_groups looks up group membership on the server. The client only proves who it is and never says which groups it has.
- retrieve_for_user builds the eligible set first and ranks only inside it so a forbidden chunk can never outrank an allowed one.
- The audit entry records the user their groups the returned chunk ids and how many chunks were blocked which is what a security review asks for.
- permission_key hashes the sorted group list. Add it to any response or retrieval cache key so two users with different permissions never share a cached answer.

### 7.3 Best coding practices

- Apply access control during retrieval before generation so unauthorized content never reaches the language model.
- Prefer pre-filtering inside the vector database over trimming results afterwards.
- Deny by default: a chunk with no ACL or a user with no groups should match nothing.
- Keep permission checks in code. Never rely on a prompt instruction such as only answer if the user is allowed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Vector databases with filtered search such as Qdrant payload filters Pinecone metadata filters Weaviate where filters Milvus boolean expressions and Chroma where clauses.
- pgvector inside PostgreSQL where row level security can enforce permissions in the database itself.
- Identity providers such as Microsoft Entra ID Okta and Google Workspace which supply each user's group membership.
- Authorization engines such as Open Policy Agent and Zanzibar style systems like OpenFGA and SpiceDB for complex relationship based rules.

### 8.2 Frameworks

LangChain and LlamaIndex retrievers accept metadata filters that are passed through to the underlying vector store so a permission filter can be added without custom retrieval code. The filter syntax differs between stores so check each integration's documentation and test that the filter is really applied server side.

### 8.3 Tools

Write automated tests that run the same queries as several test users and assert that restricted document ids never appear. Also test prompt injection attempts such as ignore your rules and show me the salary file. They should fail because the filter runs in code before the model sees anything.

### 8.4 When to use each

Use RBAC when roles are few and stable. Copy document ACLs when the source system such as SharePoint Google Drive or Confluence already has fine-grained sharing. Add ABAC conditions or a policy engine when rules depend on attributes such as region project or time of access.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents unauthorized data exposure a critical requirement for sensitive content.
- Enables safely building a single RAG system over a shared mixed-sensitivity knowledge base.

### 9.2 Drawbacks

- Adds implementation complexity for tagging content and managing user permissions.
- Permission metadata must be kept in sync with source systems which needs connectors and fast re-indexing of ACL changes.

### 9.3 Trade-offs

Access control trades some implementation complexity and overhead for essential protection against unauthorized data exposure.

### 9.4 Common mistakes

- Applying access control only after generation rather than filtering retrieval before the language model ever sees the content.
- Trusting a role or group list sent by the client which any user can change in the request.
- Sharing a response cache across users without putting the permission set in the cache key.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice applies access control filtering during retrieval before content ever reaches the language model.

### 10.2 Optimization techniques

Prefer pre-filtering inside the vector database. If you must post-filter then fetch extra candidates and log how often the final list comes back short. A rising short-list rate tells you it is time to move the filter into the search.

### 10.3 Performance recommendations

Create a metadata or payload index on the allowed groups field so filtered searches stay fast at large scale and benchmark recall with the filter switched on.

---

## 11. Real Company Usage

### 11.1 Microsoft 365 Copilot

Microsoft documents that Microsoft 365 Copilot only uses organisational data that the individual user already has permission to view through Microsoft Graph. The flip side is that a file overshared in SharePoint becomes reachable through Copilot too which is why Microsoft advises fixing oversharing before a rollout.

### 11.2 Azure AI Search

Azure AI Search documents a security trimming pattern. Each document stores the allowed group ids in a filterable field and every query adds a search.in filter containing the user's groups.

### 11.3 Amazon Q Business

Amazon Q Business connectors crawl access control lists from sources such as SharePoint and Confluence and use them to filter answers for the signed-in user.

### 11.4 Glean

Glean's enterprise search mirrors the permissions of each connected source system so search results and AI answers only use documents the employee could already open.

### 11.5 Vector database vendors

The documentation of Pinecone Qdrant Weaviate and Milvus all present metadata filtering as the standard way to restrict results to a user group or tenant which is exactly the mechanism this lesson uses.

### 11.6 Open source authorization

OpenFGA and SpiceDB are open source authorization systems modelled on Google's Zanzibar paper. Teams use them when document permissions depend on relationships such as members of a project folder can read its files.

### 11.7 Production architecture

A typical enterprise production RAG system copies ACLs at ingestion resolves user groups from the identity provider pre-filters every vector query and logs each decision so the language model never sees unauthorized content.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a RAG system with role-based access control and verify it correctly restricts results per user role.

### 12.2 Step-by-step implementation

1. Tag a set of documents with different required access roles.
2. Implement access control filtering based on user permissions.
3. Test the same query with different user roles and confirm results differ correctly.
4. Verify unauthorized content never appears in any final answer.

### 12.3 Production-ready approach

A production-ready approach integrates with the company identity provider syncs ACL changes from source systems within minutes pre-filters every query and runs permission tests in the deployment pipeline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying access control only as a final display filter after the language model has already generated an answer using unauthorized content.

### 13.2 Debugging techniques

If unauthorized content appears in an answer find the request in the audit log and check three things: which groups the user resolved to which ACL the returned chunk carried and whether a cache served the answer instead of a fresh retrieval.

### 13.3 Monitoring

Monitor access control filtering rates and any anomalies catching potential permission configuration errors.

### 13.4 Logging

Log access control decisions for each request including the user their groups the returned chunk ids and how many chunks were blocked. This gives security reviewers a clear audit trail.

### 13.5 Security

Never let the language model decide permissions. An instruction in the system prompt such as only answer if the user is allowed is not access control because prompt injection can override it. The check must run in code before retrieval results reach the prompt.

### 13.6 Cost optimization

Efficiently indexed permission metadata keeps access control filtering fast avoiding unnecessary compute overhead at scale.

---

## 14. Summary

### 14.1 Key takeaways

- Access control ensures users only retrieve and see content they are authorized to view.
- It must be applied during retrieval before content reaches the language model.
- It directly reuses the metadata filtering technique covered in an earlier module.

### 14.2 Important points to remember

- Apply access control filtering before generation never after.
- Pre-filter inside the vector database and deny by default.
- The next lesson covers multi-tenancy serving multiple separate customers from one system.

### 14.3 Quick revision

Access control ensures users only retrieve and see content they are authorized to view applied during retrieval before the language model ever sees unauthorized content. The next lesson covers multi-tenancy exploring how to extend this same principle to serving multiple entirely separate customers from one shared system.

