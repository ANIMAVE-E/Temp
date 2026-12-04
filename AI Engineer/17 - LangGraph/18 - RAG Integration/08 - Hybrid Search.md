# Hybrid Search

*AI Engineer › LangGraph › RAG Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/hybrid-search-2

Vector Search opened this module by matching meaning instead of exact words. Embeddings later showed one of its weak spots. General embedding models handle exact identifiers such as error codes and SKUs and section numbers poorly. This final topic of the module fixes that with hybrid search. It runs vector search and keyword search together and fuses their rankings into one list.

No single retrieval method wins on every query. "Why is my app slow" needs meaning. "What is AUTH-9912" needs the exact code and must not return AUTH-9921 by mistake. Real users ask both kinds of questions so production RAG systems often use both methods.

![Vector search for meaning and keyword search for exact terms combined results giving the strengths of both](../images/hybrid-search-2/1786090152945-407599038.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A telecom support bot used only vector search. Customers pasted error codes such as ERR-4471 and often got the page for ERR-4472 or a general network article. To an embedding model the two codes look almost the same. The team added BM25 keyword search and merged both rankings with reciprocal rank fusion. Exact code questions started returning the right page first and conceptual questions kept working as before.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Vector search returns something close in meaning even when the user needed an exact match. For codes and IDs and names close is wrong. A wrong troubleshooting page or the wrong product spec leads to a wrong answer that looks confident.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Hybrid search covers both query types with one retrieval step. Vector search handles paraphrases and keyword search handles exact terms. Fusion lets each method lift the results it is good at.

---

## 2. Core Concepts

### 2.1 Where vector search excels

Vector search matches meaning. "My payment did not go through" finds a chunk about a declined UPI payment even with few shared words. It also handles synonyms and some spelling variation. Its weak spot is rare tokens such as codes and new product names that the embedding model never learned to tell apart.

### 2.2 Where keyword search excels

Keyword search scores documents by the query terms they contain. The standard scoring function is BM25. It gives more weight to rare terms through inverse document frequency and to terms that repeat in a document while limiting the effect of long documents. A rare code like AUTH-9912 gets a very high weight so the exact document wins. Keyword search misses paraphrases because it only sees the words. Results also depend on tokenization. If your tokenizer splits AUTH-9912 into AUTH and 9912 it may match other codes so keep codes as single tokens.

### 2.3 Fusing the two rankings

BM25 scores and cosine similarities are on different scales so you cannot simply add them. Reciprocal rank fusion or RRF avoids this by using only positions. Each document gets 1 divided by k plus its rank in each list and the totals are summed. k is usually 60 as in the original 2009 paper by Cormack and others. A document ranked well by both methods rises to the top. Another option is a weighted sum of normalised scores with a weight often called alpha as in Weaviate's hybrid search.

### 2.4 Reranking after fusion

Many systems add one more step. A cross encoder reranker such as Cohere Rerank or the open bge-reranker models reads the query and each candidate together and scores how relevant it is. Rerankers are more accurate than either search alone but slower so they run only on the top 20 to 50 fused candidates.

| Query Type | Best Handled By | Example |
|---|---|---|
| Conceptual or paraphrased question | Vector search | Why is the app so slow |
| Exact code or ID or name | Keyword search with BM25 | What is AUTH-9912 |
| Question that mixes both | Hybrid search with fusion | I keep getting AUTH-9921 after login |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Index each chunk twice. Once as an embedding in a vector store and once in a BM25 keyword index.
> - For a query run vector search and keyword search in parallel and get the top few ids from each.
> - Fuse the two rankings with reciprocal rank fusion.
> - Optionally rerank the fused top candidates with a cross encoder.
> - Pass the final chunks to Context Injection as before.

![An exact product code found precisely by keyword search versus a vague conceptual question understood by vector search](../images/hybrid-search-2/1786090155459-963921377.png)

---

## 4. Architecture & System Design

### 4.1 Running both searches in parallel

In LangGraph this is Module 14's Fan-Out pattern. Two edges from START run the vector node and the keyword node in the same step. Each writes its own state key so no reducer is needed. A fuse node waits for both and merges them as in Module 14's Merge Results topic. Give every chunk a stable id so the two lists can be matched. Document objects support an id field for this.

You can also push hybrid search into the database. Elasticsearch and OpenSearch and Weaviate and Qdrant and Pinecone all offer some form of combined keyword and vector search. Postgres can pair pgvector with its built in full text search. A database level hybrid query saves you from keeping two indexes in sync by hand.

---

## 5. Examples

### 5.1 A simple example

BM25 keyword scoring with rank_bm25. The tokenizer keeps codes such as ERR-4471 as one token so the near identical ERR-4472 gets no credit.

```python
import re
from rank_bm25 import BM25Okapi

documents = [
    "Restart the router by holding the power button for 10 seconds",
    "Error code ERR-4471 means the device lost its network connection",
    "Error code ERR-4472 means the firmware update failed",
    "Contact support if the problem continues after a restart",
]


def tokenize(text: str) -> list[str]:
    return re.findall(r"[a-z0-9]+(?:-[a-z0-9]+)*", text.lower())


bm25 = BM25Okapi([tokenize(doc) for doc in documents])

query = "What does ERR-4471 mean?"
scores = bm25.get_scores(tokenize(query))
for score, doc in sorted(zip(scores, documents), reverse=True):
    print(f"{score:.3f}  {doc}")
```

Output:

```text
0.828  Error code ERR-4471 means the device lost its network connection
0.000  Restart the router by holding the power button for 10 seconds
0.000  Error code ERR-4472 means the firmware update failed
0.000  Contact support if the problem continues after a restart
```

Only the exact code document scores. The words what and does are not in any document and BM25 does no stemming here so mean does not match means. Production keyword engines such as Elasticsearch add stemming and stopword handling.

### 5.2 A slightly bigger example

Reciprocal rank fusion of two rankings. Vector search put a general network article first and the exact error page third. Keyword search put the exact page first.

```python
def reciprocal_rank_fusion(ranked_lists: list[list[str]], k: int = 60) -> list[tuple[str, float]]:
    scores: dict[str, float] = {}
    for ranking in ranked_lists:
        for rank, doc_id in enumerate(ranking, start=1):
            scores[doc_id] = scores.get(doc_id, 0.0) + 1 / (k + rank)
    return sorted(scores.items(), key=lambda item: item[1], reverse=True)


vector_ranking = ["network-troubleshooting", "router-restart", "err-4471", "contact-support"]
keyword_ranking = ["err-4471", "err-4472"]

for doc_id, score in reciprocal_rank_fusion([vector_ranking, keyword_ranking]):
    print(f"{score:.4f}  {doc_id}")
```

Output:

```text
0.0323  err-4471
0.0164  network-troubleshooting
0.0161  router-restart
0.0161  err-4472
0.0156  contact-support
```

err-4471 appears in both lists so its two small scores add up and it moves to the top. No score scaling was needed because RRF uses only positions.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An electronics store's product search combines vector search for queries such as "quiet fridge for a small kitchen" with keyword search for model numbers that customers paste in. The two rankings are fused and the top 30 are reranked by a cross encoder. Model number queries return the exact product first and descriptive queries still find good matches.

---

## 6. Code Implementation

A hybrid search graph using Module 14's fan-out pattern. Vector and BM25 nodes run in parallel and a fuse node merges them with RRF. Each document has an id so the lists can be matched.

```python
import re
from typing import TypedDict
from langchain_core.documents import Document
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import OpenAIEmbeddings
from langgraph.graph import StateGraph, START, END
from rank_bm25 import BM25Okapi

documents = [
    Document("Restart the router by holding the power button for 10 seconds", id="restart"),
    Document("Error code ERR-4471 means the device lost its network connection", id="err-4471"),
    Document("Error code ERR-4472 means the firmware update failed", id="err-4472"),
    Document("Contact support if the problem continues after a restart", id="support"),
]
by_id = {doc.id: doc for doc in documents}

vector_store = InMemoryVectorStore(OpenAIEmbeddings(model="text-embedding-3-small"))
vector_store.add_documents(documents)


def tokenize(text: str) -> list[str]:
    return re.findall(r"[a-z0-9]+(?:-[a-z0-9]+)*", text.lower())


bm25 = BM25Okapi([tokenize(doc.page_content) for doc in documents])


class State(TypedDict):
    query: str
    vector_ids: list[str]
    keyword_ids: list[str]
    documents: list[Document]


def vector_search(state: State) -> dict:
    return {"vector_ids": [doc.id for doc in vector_store.similarity_search(state["query"], k=3)]}


def keyword_search(state: State) -> dict:
    scores = bm25.get_scores(tokenize(state["query"]))
    ranked = sorted(zip(scores, documents), key=lambda pair: pair[0], reverse=True)
    return {"keyword_ids": [doc.id for score, doc in ranked[:3] if score > 0]}


def fuse(state: State, k: int = 60, top_n: int = 2) -> dict:
    scores: dict[str, float] = {}
    for ranking in (state["vector_ids"], state["keyword_ids"]):
        for rank, doc_id in enumerate(ranking, start=1):
            scores[doc_id] = scores.get(doc_id, 0.0) + 1 / (k + rank)
    best = sorted(scores, key=scores.get, reverse=True)[:top_n]
    return {"documents": [by_id[doc_id] for doc_id in best]}


builder = StateGraph(State)
builder.add_node("vector_search", vector_search)
builder.add_node("keyword_search", keyword_search)
builder.add_node("fuse", fuse)
builder.add_edge(START, "vector_search")
builder.add_edge(START, "keyword_search")
builder.add_edge(["vector_search", "keyword_search"], "fuse")
builder.add_edge("fuse", END)
graph = builder.compile()

result = graph.invoke({"query": "What does ERR-4471 mean?", "vector_ids": [], "keyword_ids": [], "documents": []})
print("Vector ranking:", result["vector_ids"])
print("Keyword ranking:", result["keyword_ids"])
print("Fused:", [doc.id for doc in result["documents"]])
```

This needs an OPENAI_API_KEY for the embeddings. The keyword ranking should be ['err-4471'] because only that document contains the code. Vector search will likely rank both error code documents high. After fusion err-4471 should be first. The graph was tested offline with fake embeddings. add_edge with a list of two nodes makes fuse wait for both branches.

---

## 7. Libraries & Ecosystem

- rank_bm25 for a small in memory BM25 index in Python.
- Any vector store from the Vector Search topic for the semantic half.
- Elasticsearch and OpenSearch and Weaviate and Qdrant and Pinecone which offer built in hybrid search in different forms.
- Postgres with pgvector plus full text search when you already run Postgres.
- Cross encoder rerankers such as Cohere Rerank or bge-reranker for a final reranking step.
- Module 14's Fan-Out and Merge Results patterns for running both searches in one graph step.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles both paraphrased questions and exact codes or names.
- RRF needs no score tuning because it uses only ranks.
- Both searches run in parallel so latency is close to the slower of the two.

### 8.2 Limitations

- Two indexes must be kept in sync when documents change unless the database handles both.
- Keyword quality depends on tokenization and language. Hindi and mixed script text need suitable analyzers.
- RRF ignores how confident each method was so a weak match in one list still gets some credit.
- A reranker improves quality but adds latency and cost.

### 8.3 Alternatives to consider

If your queries are mostly conceptual and contain few codes or names plain vector search from the first topic may be enough. Learned sparse models such as SPLADE give keyword style matching with learned term weights. This completes the RAG Integration module. The next module Structured Output starts with Pydantic Output and covers getting the model to return data in a fixed shape.

---

## 9. Best Practices

- Build a test set with both conceptual and exact match questions before choosing a method.
- Keep codes and IDs as single tokens in the keyword index.
- Start with RRF and k set to 60 before trying weighted score fusion.
- Give every chunk a stable id shared by both indexes.
- Add a reranker only when measurements show the fused order still needs help.

---

## 10. Real Company Usage

Elasticsearch supports reciprocal rank fusion to combine a BM25 query with a kNN vector query. OpenSearch offers hybrid queries with score normalisation. Weaviate's hybrid search fuses BM25 and vector results with an alpha weight.

Pinecone supports sparse and dense vectors for hybrid retrieval. Qdrant can fuse dense and sparse results with RRF in one query. Microsoft's Azure AI Search also uses RRF for hybrid queries and adds an optional semantic reranker on top.

Anthropic's Contextual Retrieval write up reported that combining embeddings with BM25 retrieved more of the relevant chunks than embeddings alone and that adding a reranker helped further. It is a useful public reference for why hybrid search is common in RAG systems.

---

## 11. Hands-on Project

Here is a small retrieval comparison. It checks the top result of vector only and keyword only and hybrid search on four test questions. Two are conceptual and two contain error codes that differ by only two digits.

```python
import re
from langchain_core.documents import Document
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import OpenAIEmbeddings
from rank_bm25 import BM25Okapi

documents = [
    Document("To fix slow performance clear the app cache and restart the application", id="slow-app"),
    Document("Error AUTH-9921 means your session has expired so please log in again", id="auth-9921"),
    Document("Error AUTH-9912 means two factor verification failed", id="auth-9912"),
    Document("Error PAY-3301 means the bank declined the UPI payment", id="pay-3301"),
    Document("For general questions visit the help centre", id="help"),
]
by_id = {doc.id: doc for doc in documents}
vector_store = InMemoryVectorStore(OpenAIEmbeddings(model="text-embedding-3-small"))
vector_store.add_documents(documents)


def tokenize(text: str) -> list[str]:
    return re.findall(r"[a-z0-9]+(?:-[a-z0-9]+)*", text.lower())


bm25 = BM25Okapi([tokenize(doc.page_content) for doc in documents])


def vector_ids(query: str) -> list[str]:
    return [doc.id for doc in vector_store.similarity_search(query, k=3)]


def keyword_ids(query: str) -> list[str]:
    scores = bm25.get_scores(tokenize(query))
    ranked = sorted(zip(scores, documents), key=lambda pair: pair[0], reverse=True)
    return [doc.id for score, doc in ranked[:3] if score > 0]


def hybrid_ids(query: str, k: int = 60) -> list[str]:
    scores: dict[str, float] = {}
    for ranking in (vector_ids(query), keyword_ids(query)):
        for rank, doc_id in enumerate(ranking, start=1):
            scores[doc_id] = scores.get(doc_id, 0.0) + 1 / (k + rank)
    return sorted(scores, key=scores.get, reverse=True)


tests = {
    "why is the app running so slowly": "slow-app",
    "I keep getting AUTH-9921 after login": "auth-9921",
    "what is AUTH-9912": "auth-9912",
    "my upi payment did not go through": "pay-3301",
}

totals = {"vector": 0, "keyword": 0, "hybrid": 0}
for query, expected in tests.items():
    tops = {
        "vector": (vector_ids(query) or ["none"])[0],
        "keyword": (keyword_ids(query) or ["none"])[0],
        "hybrid": (hybrid_ids(query) or ["none"])[0],
    }
    for method, top in tops.items():
        totals[method] += top == expected
    print(f"{query!r}: expected {expected} | " + " | ".join(f"{m}={t}" for m, t in tops.items()))
print("Correct top result:", totals)
```

Run this with an OPENAI_API_KEY set. Expect vector search to do well on the slow app and UPI questions but it may confuse AUTH-9912 with AUTH-9921. Keyword search finds both codes. It can still miss paraphrases that share no words with the document. Hybrid search should get all or nearly all four right. If two methods each put a different document first RRF gives them equal scores. A reranker or a small weight in favour of keyword results for code like queries can settle such ties.

---

## 12. Production Tips & Debugging

- Log both rankings and the fused ranking for every query during development. It shows which method helped.
- When a code query fails check how the tokenizer split the code.
- Re-index both the keyword and vector sides together when documents change.
- Track retrieval hit rates separately for code like queries and natural language queries.

> **Common mistake**
> 
> Treating a substring match on the whole query as keyword search. A user who types "what does AUTH-9921 mean" will never match because that full sentence is not in any document. Use a real keyword scorer such as BM25 that scores individual terms.

---

## 13. Summary

Hybrid search runs vector search and keyword search together and fuses their rankings so both paraphrased questions and exact codes find the right chunk.

- BM25 is the standard keyword scorer and gives rare terms such as codes a high weight.
- Reciprocal rank fusion merges rankings by position and avoids score scaling problems.
- In LangGraph the two searches fan out in parallel and a fuse node merges them.
- A cross encoder reranker can refine the fused top candidates.
- This completes the RAG Integration module. The next module Structured Output starts with Pydantic Output.

