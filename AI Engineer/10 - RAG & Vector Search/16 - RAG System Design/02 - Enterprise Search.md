# Enterprise Search

*AI Engineer › RAG & Vector Search › RAG System Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/enterprise-search

The previous lesson covered chat with PDFs designing a complete system for document conversation. This lesson covers enterprise search extending that pattern to organization-wide knowledge spread across many content sources and users.

![Internal documents and knowledge bases with RAG applied across the whole organization helping employees find answers fast](../images/enterprise-search/1785845549100-195418980.png)

*This is exactly what enterprise search does: it applies RAG across an organization's own internal knowledge.*

---

## 1. Introduction

### 1.1 What is it?

Enterprise search is a RAG system that lets employees find and query information across all of an organization's content sources from one search box while respecting each person's access permissions. A single question such as what is our laptop replacement process can draw on Confluence pages SharePoint files Slack threads and Jira tickets at once.

### 1.2 Why does it exist?

Enterprise search exists because organizational knowledge is scattered across many systems wikis emails and shared drives and finding the right information manually is slow and difficult.

### 1.3 Why should you learn it?

Enterprise search combines nearly every technique covered in this course: connectors and incremental indexing for ingestion hybrid search for retrieval access control for safety and citations for trust. It is one of the most widely deployed RAG applications and a favourite RAG system design interview question.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new employee at a large company often struggles to find the right policy document or past project decision buried somewhere across many disconnected systems. Enterprise search gives them one unified place to ask and find answers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Company knowledge is scattered across wikis shared drives and email making it slow and frustrating for employees to find accurate up-to-date information. Enterprise search solves this by unifying access across these sources in one searchable system.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without enterprise search employees waste significant time hunting across disconnected systems for information that a unified permission-aware search tool could surface instantly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Enterprise search | A RAG system for organization-wide knowledge across many content sources |
| Content connector | An integration pulling content from a specific enterprise system into the search index |
| Permission-aware search | Search that respects each user's specific access rights across all sources |
| ACL sync | Copying sharing permissions from each source system and keeping them up to date in the index |
| Reciprocal rank fusion (RRF) | Merging keyword and vector result lists by adding 1 divided by (k + rank) for each list |
| Freshness | How quickly a change in a source system shows up in search results |

### 3.2 Fundamental principles

Enterprise content sources typically include wikis and documentation emails and chat history and shared drives and file systems.

![Enterprise content sources including wikis and documentation emails and chat history and shared drives and file systems](../images/enterprise-search/1785798591657-481129825.png)

*Handling this variety of sources together is exactly what distinguishes enterprise search from the single-document pattern covered in the previous lesson.*

### 3.3 Important components

- Content connectors pulling data from each distinct enterprise system into a unified index.
- Access control covered in an earlier module filtering results to what each specific user is authorized to see.
- Hybrid search covered in an earlier module combining semantic and keyword matching across all these diverse sources.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Connect to each relevant enterprise content source such as wikis drives and email.
> - Ingest chunk and index this content tagging it with appropriate access permissions.
> - When an employee searches filter results to only their authorized content.
> - Generate an answer using hybrid search across all these permission-filtered sources.

### 4.2 Internal processing

An employee query goes through an access control filter covered in an earlier module then hybrid search across all sources producing an answer from authorized content only.

![An employee query going through access control filter covered in earlier module hybrid search across all sources producing answer from authorized content only](../images/enterprise-search/1785798593229-643941000.png)

*This access-first flow is exactly why enterprise search treats permission filtering as a foundational requirement not an afterthought.*

### 4.3 Data flow

A small team wiki needs simple single-source search. An entire company with many systems needs complex multi-source permission-aware search.

![A small team wiki needing simple single-source search and entire company with many systems needing complex multi-source permission-aware search](../images/enterprise-search/1785798594670-164867039.png)

*This scale difference is exactly what makes enterprise search a genuinely more complex system design challenge than the single-document tool covered in the previous lesson.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multiple departments or business units within a company may need multi-tenancy covered in an earlier module to keep their content properly separated.

![Multiple departments or business units may needing multi-tenancy covered in earlier module](../images/enterprise-search/1785798596185-609169731.png)

*This connection shows exactly how multi-tenancy covered in an earlier module can apply even within a single company across different internal business units.*

### 5.2 Component interaction

- Enterprise search relies heavily on access control covered in an earlier module as a foundational non-negotiable requirement.
- It uses hybrid search covered in an earlier module to handle the diverse content types found across enterprise systems.
- Customer support bots covered in the next lesson often draw on a similar underlying knowledge base but serve external users instead.

### 5.3 Scalability considerations

Enterprise search has to cover millions of documents across many systems. Each connector is limited by the source system's API rate limits so a full re-crawl of a large Google Drive or SharePoint tenant can take days. Use change feeds or webhooks where the source offers them and re-index only what changed. Permission changes need the fastest path of all because a stale ACL is a security bug.

### 5.4 Where it fits in production

Enterprise search fits into organizations of any meaningful size becoming increasingly valuable as content volume and organizational complexity grow.

---

## 6. Examples

### 6.1 Beginner example

Every connector returns data in its own shape. The first job is to normalise all of them into one record schema with a stable id source title text link allowed groups and last updated time. Everything downstream such as chunking filtering and citation then works the same for every source.

```python
from datetime import datetime

def from_wiki(page):
    return {
        "doc_id": f"wiki:{page['page_id']}",
        "source": "wiki",
        "title": page["title"],
        "text": page["body"],
        "url": f"https://wiki.corp.in/pages/{page['page_id']}",
        "allowed_groups": page["space_groups"],
        "updated_at": page["last_modified"],
    }

def from_drive(file):
    return {
        "doc_id": f"drive:{file['id']}",
        "source": "drive",
        "title": file["name"],
        "text": file["content"],
        "url": file["web_link"],
        "allowed_groups": file["shared_with"],
        "updated_at": file["modified_time"],
    }

wiki_page = {"page_id": 12, "title": "Laptop replacement", "body": "Raise a ticket with IT", "space_groups": ["everyone"], "last_modified": "2026-10-02"}
drive_file = {"id": "a9x", "name": "Laptop budget.xlsx", "content": "Q1 budget 40 lakh", "web_link": "https://drive.corp.in/a9x", "shared_with": ["finance"], "modified_time": "2026-11-20"}

records = [from_wiki(wiki_page), from_drive(drive_file)]
for r in sorted(records, key=lambda r: datetime.fromisoformat(r["updated_at"]), reverse=True):
    print(r["doc_id"], r["source"], r["allowed_groups"], r["updated_at"])
```

```text
drive:a9x drive ['finance'] 2026-11-20
wiki:12 wiki ['everyone'] 2026-10-02
```

The url field lets each answer link back to the original document and updated_at lets the system prefer fresher content when two documents disagree.

### 6.2 Intermediate example

Enterprise queries mix exact identifiers like JIRA-4411 with natural language like how do I get a new laptop. Keyword search handles the first and vector search the second. Reciprocal rank fusion merges the two ranked lists without needing their scores to be on the same scale.

```python
def rrf(rankings, k=60):
    fused = {}
    for ranking in rankings:
        for rank, doc_id in enumerate(ranking, start=1):
            fused[doc_id] = fused.get(doc_id, 0) + 1 / (k + rank)
    return sorted(fused.items(), key=lambda x: x[1], reverse=True)

keyword_rank = ["JIRA-4411", "wiki:12", "drive:a9x"]
vector_rank = ["wiki:12", "slack:881", "JIRA-4411"]
for doc_id, score in rrf([keyword_rank, vector_rank]):
    print(doc_id, round(score, 4))
```

```text
wiki:12 0.0325
JIRA-4411 0.0323
slack:881 0.0161
drive:a9x 0.0159
```

wiki:12 ranks first because it sits near the top of both lists. k = 60 is the value from the original RRF paper and is the common default.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Large organizations commonly deploy enterprise search products that connect dozens of internal systems such as Microsoft 365 Google Workspace Confluence Jira Slack and Salesforce. Employees get one permission-aware answer with links to the original documents without needing to know which system holds them.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable pipeline: documents from several sources each carry their allowed groups. The search pre-filters by the user's groups then runs BM25 keyword search and a TF-IDF similarity search as a stand-in for embeddings and fuses both with RRF.

```python
import re
from rank_bm25 import BM25Okapi
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

DOCS = [
    {"id": "wiki-12", "source": "wiki", "groups": {"everyone"}, "text": "How to raise a laptop replacement request with IT"},
    {"id": "drive-7", "source": "drive", "groups": {"finance"}, "text": "Laptop purchase budget approved for next quarter"},
    {"id": "wiki-30", "source": "wiki", "groups": {"everyone"}, "text": "Travel reimbursement policy and claim limits"},
    {"id": "chat-91", "source": "chat", "groups": {"it-team"}, "text": "Laptop replacement backlog is three weeks right now"},
]

def tokens(text):
    return re.findall(r"[a-z0-9]+", text.lower())

def rrf(rankings, k=60):
    fused = {}
    for ranking in rankings:
        for rank, doc_id in enumerate(ranking, start=1):
            fused[doc_id] = fused.get(doc_id, 0) + 1 / (k + rank)
    return sorted(fused, key=fused.get, reverse=True)

def enterprise_search(query, user_groups, top_k=3):
    allowed = [d for d in DOCS if d["groups"] & user_groups]
    if not allowed:
        return []
    texts = [d["text"] for d in allowed]
    ids = [d["id"] for d in allowed]

    bm25 = BM25Okapi([tokens(t) for t in texts])
    kw_scores = bm25.get_scores(tokens(query))
    keyword_rank = [ids[i] for i in sorted(range(len(ids)), key=lambda i: -kw_scores[i]) if kw_scores[i] > 0]

    tfidf = TfidfVectorizer().fit(texts + [query])
    sims = cosine_similarity(tfidf.transform([query]), tfidf.transform(texts))[0]
    semantic_rank = [ids[i] for i in sims.argsort()[::-1] if sims[i] > 0]

    return rrf([keyword_rank, semantic_rank])[:top_k]

print(enterprise_search("laptop replacement", {"everyone"}))
print(enterprise_search("laptop replacement", {"everyone", "it-team"}))
print(enterprise_search("laptop replacement", {"everyone", "finance"}))
```

```text
['wiki-12']
['chat-91', 'wiki-12']
['wiki-12', 'drive-7']
```

### 7.2 Code explanation

- The permission filter runs first so restricted documents are never scored for users who cannot see them.
- keyword_rank comes from BM25 and semantic_rank from TF-IDF cosine similarity. In production replace TF-IDF with an embedding model and a vector index.
- rrf fuses the two rankings so a document that ranks well in either list rises to the top.
- The same query gives three different answers: a regular employee sees only the wiki page the IT team also sees the Slack thread about the backlog and finance also sees the budget file.

### 7.3 Best coding practices

- Tag content with accurate permission metadata at ingestion time not as an afterthought.
- Apply the permission filter inside the search rather than trimming results afterwards.
- Normalise every source into one schema with a link back to the original document.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Glean and similar enterprise search platforms providing built-in connectors and permission handling.
- Elasticsearch and OpenSearch which combine BM25 vector search and document level security in one engine.
- LangChain and LlamaIndex loaders for Confluence SharePoint Google Drive Slack and other common sources.
- Microsoft Graph connectors for bringing external content into the Microsoft 365 search index.

### 8.2 Frameworks

Dedicated enterprise search platforms provide pre-built connectors for common systems like wikis email and file storage.

### 8.3 Tools

Identity and access management integrations help keep permission data synchronized between enterprise systems and the search index.

### 8.4 When to use each

Build enterprise search for any organization where employees regularly struggle to find information scattered across multiple internal systems.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Unifies access to knowledge scattered across many disconnected enterprise systems.
- Significantly reduces time employees spend searching for information manually.

### 9.2 Drawbacks

- Requires meaningful integration effort to connect and maintain many distinct content sources.
- Access control complexity grows significantly with organizational size and system variety.

### 9.3 Trade-offs

Enterprise search trades significant integration effort for dramatically improved organizational knowledge accessibility.

### 9.4 Common mistakes

- Not keeping permission metadata synchronized with the actual source systems risking stale or incorrect access rules.
- Underestimating the effort needed to connect and maintain many diverse enterprise content sources.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice synchronizes permission metadata continuously with source systems and treats access control as foundational not optional.

### 10.2 Optimization techniques

Use hybrid search covered in an earlier module to handle the wide variety of content types and phrasing styles found across enterprise sources.

### 10.3 Performance recommendations

Use incremental indexing covered in an earlier module to keep the search index current as enterprise content changes constantly.

---

## 11. Real Company Usage

### 11.1 Microsoft 365 Copilot

Microsoft 365 Copilot grounds its answers in emails chats and files through Microsoft Graph and only uses content the user already has permission to access. Graph connectors bring in content from systems outside Microsoft 365.

### 11.2 Google Cloud

Google Cloud's Vertex AI Search provides enterprise search over connected data sources including Google Drive and third party systems with generated answers grounded in those sources.

### 11.3 Amazon Q Business

Amazon Q Business ships with dozens of connectors for sources such as SharePoint Confluence Slack and Salesforce and uses the access control lists it crawls to filter what each user can see.

### 11.4 Glean

Glean is built specifically for enterprise search. It connects to a large catalogue of workplace apps and mirrors their permissions so answers only use documents the employee could already open.

### 11.5 Atlassian Rovo

Atlassian launched Rovo in 2024 to search across Confluence Jira and connected third party tools and answer questions with links to the source pages.

### 11.6 Elastic

Elasticsearch offers document and field level security plus hybrid search that combines BM25 and vector results using reciprocal rank fusion. Many companies build their own internal search on it.

### 11.7 Production architecture

A typical enterprise search deployment connects many internal systems enforces access control rigorously and uses hybrid search for comprehensive coverage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small enterprise search tool connecting two simulated content sources with role-based access control.

### 12.2 Step-by-step implementation

1. Create two simulated content sources such as a wiki and a shared drive each with different documents.
2. Tag content with source and required access role metadata.
3. Implement permission-aware hybrid search across both sources.
4. Test with users of different roles and confirm results are correctly filtered.

### 12.3 Production-ready approach

A production-ready approach integrates with real enterprise identity systems synchronizes permissions continuously and applies the full production practices covered in an earlier module.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is stale permission metadata where a user's access changes in the source system but the search index does not reflect it.

### 13.2 Debugging techniques

If a user reports incorrect access verify whether permission metadata is actually synchronized with the current state of the source system.

### 13.3 Monitoring

Monitor content source connector health continuously catching cases where a source stops syncing correctly.

### 13.4 Logging

Log search queries and access decisions providing an audit trail for security and compliance review.

### 13.5 Security

Treat access control as the single most critical requirement for enterprise search given the sensitivity of organizational knowledge involved.

### 13.6 Cost optimization

Use incremental indexing covered in an earlier module to avoid the cost of fully reprocessing every content source repeatedly.

---

## 14. Summary

### 14.1 Key takeaways

- Enterprise search unifies organization-wide knowledge across many content sources into one searchable system.
- Access control is a foundational non-negotiable requirement filtering results per user permission.
- Hybrid search handles the diverse content types found across enterprise systems.

### 14.2 Important points to remember

- Keep permission metadata synchronized continuously with source systems.
- Plan for meaningful integration effort connecting diverse content sources.
- The next lesson covers customer support bots designing a system for automated customer help.

### 14.3 Quick revision

Enterprise search unifies organization-wide knowledge across many content sources with access control as a foundational requirement filtering results per user permission. The next lesson covers customer support bots exploring how to design a system for automated customer help using similar underlying techniques.

