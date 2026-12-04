# Response Cache

*AI Engineer › RAG & Vector Search › Production RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/response-cache

The previous lesson covered embedding cache which avoids paying for the same vector twice. This lesson goes one level higher. A response cache stores the final answer so a repeated question can skip retrieval, reranking and generation completely.

![A repeated or similar query with a previously generated response cached and returned instantly](../images/response-cache/1785845475542-561143663.png)

*This is exactly what a response cache does: it returns a previously generated answer instantly instead of regenerating it.*

---

## 1. Introduction

### 1.1 What is it?

A response cache stores complete generated answers and returns one when a new question matches an earlier one. There are two kinds of match. An exact cache matches the normalised query text. A semantic cache embeds the query and returns a stored answer when an earlier query is similar enough, measured by cosine similarity above a threshold such as 0.9.

Do not confuse it with prompt caching offered by model providers such as OpenAI and Anthropic. Prompt caching reuses the model's internal computation for a repeated prompt prefix and makes the call cheaper, but the model still generates a fresh answer. A response cache skips the model call entirely.

### 1.2 Why does it exist?

In many products a small set of questions makes up a large share of traffic. Running retrieval and an LLM call for the hundredth copy of the same question costs the same as the first and typically takes a second or more. Returning a stored answer takes a few milliseconds.

### 1.3 Why should you learn it?

A response cache gives the biggest saving of any cache in a RAG system because it skips the whole pipeline on a hit. It also carries the biggest risk: a wrong match or a stale entry serves a wrong answer with full confidence. Learning to design keys, thresholds and expiry carefully is the real skill here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A college help desk keeps a printed sheet with answers to the twenty most common admission questions. Staff read from the sheet instead of researching each time. When the fee structure changes the sheet must be reprinted, or students get old fees. A response cache works the same way, including the need to refresh it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support bot gets thousands of questions a day and a large share are versions of where is my refund or what is the return window. Each one runs retrieval and an LLM call. A response cache answers repeats instantly and cuts LLM spend, as long as answers that depend on the user's own order are never cached and shared.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Even with an embedding cache, every request still pays for retrieval, reranking and generation. Generation is usually the largest cost. Only a response cache removes it for repeated questions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Response cache | A store of complete generated answers keyed by the question and its context |
| Exact cache | Matches only identical normalised query text |
| Semantic cache | Matches queries whose embeddings are similar above a threshold |
| Similarity threshold | Minimum cosine similarity for a semantic hit; higher means fewer but safer hits |
| TTL | Time to live; how long an entry stays valid |
| Scope | Context that must match for a hit, such as tenant, user permissions, index version and prompt version |
| False hit | Returning a cached answer for a question that only looked similar |

### 3.2 Fundamental principles

A query checks the response cache. On a hit the cached answer is returned and the pipeline is skipped. On a miss the full RAG pipeline runs, and the new answer is stored and returned.

![A query checking the response cache returning cached answer and skipping entire pipeline on hit running full RAG pipeline retrieve rerank generate on miss then caching and returning fresh answer](../images/response-cache/1785797317215-855959122.png)

*This complete pipeline skip on a hit is exactly what makes response cache the most impactful caching layer available saving far more than caching any single step alone.*

### 3.3 Important components

- The stored value: the final answer, often with its source citations.
- A key that combines the normalised query with its scope (tenant or permission group, index version, prompt and model version).
- For semantic caching, the query embedding and a similarity threshold.
- An expiry policy: a TTL plus invalidation when the index or prompt changes.
- Rules for what must never be cached, such as answers about a user's own account.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive a query and work out its scope (tenant, permissions, index version).
> - Check the exact cache using the normalised query and scope.
> - If there is no exact hit, embed the query and search the semantic cache within the same scope.
> - If the best similarity is above the threshold and the entry has not expired, return the cached answer.
> - Otherwise run the full RAG pipeline, store the answer with its scope and timestamp, and return it.

### 4.2 Internal processing

The embedding cache from the previous lesson skips only the embedding step. A response cache skips retrieval, reranking and generation. A semantic response cache still embeds the query to search for similar questions, so the two caches work together.

![Cache layers including embedding cache covered previously providing partial savings and response cache skipping the entire pipeline](../images/response-cache/1785797318762-953282295.png)

*This layered view shows exactly why response cache when applicable provides the largest possible efficiency gain compared to caching any single pipeline step.*

### 4.3 Data flow

A cached answer to a time sensitive question, such as today's train status or a stock price, goes stale quickly. A cached answer to a stable question, such as how to change a password, stays correct for weeks. Set TTLs per question type and invalidate entries when the documents behind them change.

![A cached response used for time-sensitive query risking serving outdated answer and cached response used for stable query being safe efficient reuse](../images/response-cache/1785797320246-251052908.png)

*This distinction is exactly why response caching needs to be applied thoughtfully considering how time-sensitive a given query and its answer actually are.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A similar but not identical query can hit through semantic matching. This raises hit rate but creates false hits. Refund policy for electronics and refund policy for clothes are very similar as vectors yet need different answers. Tune the threshold on real labelled pairs of same and different questions instead of guessing.

![A similar but not identical query still being able to hit through semantic cache matching](../images/response-cache/1785797322144-909663124.png)

*This semantic matching capability significantly increases the practical hit rate of a response cache catching paraphrased versions of the same underlying question.*

### 5.2 Component interaction

- Response cache applies the caching principles from two lessons ago at the highest level of the pipeline.
- A semantic response cache embeds each query, so the embedding cache from the previous lesson makes its lookups cheaper for repeats.
- Monitoring in the next lesson tracks hit rate, false hits and the age of served answers.
- Versioning later in this module gives you the index version to put in the cache scope.

### 5.3 Scalability considerations

Hit rate usually rises with traffic because popular questions repeat more. A semantic cache needs a vector search over cached queries; for large caches use a vector index such as Redis vector search instead of a linear scan. Keep the TTL bounded so the cache does not grow forever.

### 5.4 Where it fits in production

Response caching fits FAQ style assistants and public help bots with stable content. It fits poorly with personalised answers, rapidly changing data and multi turn chats where the answer depends on earlier messages. In those cases cache only the first turn or skip caching.

---

## 6. Examples

### 6.1 Beginner example

Add an exact match cache with a TTL to a small RAG app. Send the same five questions ten times each and count pipeline runs. You should see five runs instead of fifty.

### 6.2 Intermediate example

Add a semantic layer. Write 30 pairs of questions: 15 pairs that mean the same thing and 15 that look similar but need different answers. Embed them and find the threshold that accepts most same meaning pairs and rejects nearly all different ones. This is how teams set thresholds in practice.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Customer support RAG systems commonly cache answers to general policy questions while never caching anything that mentions an order number or account. The cache key includes the knowledge base version so that publishing a new policy document automatically makes old answers miss.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example with an exact layer, a semantic layer, a TTL and a scope made of tenant and index version. A stateless HashingVectorizer stands in for a real embedding model so it runs offline; in production you would use the same embedding model as your retriever.

```python
import hashlib
import time

import numpy as np
from sklearn.feature_extraction.text import HashingVectorizer

vectorizer = HashingVectorizer(n_features=2**12, alternate_sign=False, norm="l2", stop_words="english")


def embed(text):
    return vectorizer.transform([text]).toarray()[0]


class ResponseCache:
    def __init__(self, ttl_seconds=3600, threshold=0.8):
        self.ttl = ttl_seconds
        self.threshold = threshold
        self.exact = {}
        self.semantic = []

    def _scope(self, tenant, index_version):
        return f"{tenant}|{index_version}"

    def _exact_key(self, scope, query):
        normalized = " ".join(query.lower().split())
        return hashlib.sha256(f"{scope}|{normalized}".encode()).hexdigest()

    def get(self, query, tenant, index_version):
        now = time.time()
        scope = self._scope(tenant, index_version)
        entry = self.exact.get(self._exact_key(scope, query))
        if entry and now - entry["at"] < self.ttl:
            return entry["answer"], "exact", 1.0
        q = embed(query)
        best, best_score = None, 0.0
        for item in self.semantic:
            if item["scope"] != scope or now - item["at"] >= self.ttl:
                continue
            score = float(np.dot(q, item["vector"]))
            if score > best_score:
                best, best_score = item, score
        if best and best_score >= self.threshold:
            return best["answer"], "semantic", best_score
        return None, "miss", best_score

    def put(self, query, answer, tenant, index_version):
        scope = self._scope(tenant, index_version)
        entry = {"answer": answer, "at": time.time()}
        self.exact[self._exact_key(scope, query)] = entry
        self.semantic.append({"scope": scope, "vector": embed(query), **entry})


pipeline_runs = 0


def rag_pipeline(query):
    global pipeline_runs
    pipeline_runs += 1
    return f"[generated answer for: {query}]"


def answer(query, cache, tenant="acme", index_version="v7"):
    cached, kind, score = cache.get(query, tenant, index_version)
    if cached is not None:
        return cached, kind, score
    result = rag_pipeline(query)
    cache.put(query, result, tenant, index_version)
    return result, kind, score


cache = ResponseCache(threshold=0.8)
queries = [
    ("What is the refund policy for electronics?", "acme", "v7"),
    ("what is the refund policy for  electronics?", "acme", "v7"),
    ("Refund policy for electronics?", "acme", "v7"),
    ("What is the refund policy for clothes?", "acme", "v7"),
    ("What is the refund policy for electronics?", "globex", "v7"),
    ("What is the refund policy for electronics?", "acme", "v8"),
]
for query, tenant, version in queries:
    _, kind, score = answer(query, cache, tenant, version)
    print(f"{kind:8} {score:.2f}  {tenant}/{version}  {query}")
print("Pipeline runs:", pipeline_runs, "of", len(queries))
```

Output:

```text
miss     0.00  acme/v7  What is the refund policy for electronics?
exact    1.00  acme/v7  what is the refund policy for  electronics?
semantic 1.00  acme/v7  Refund policy for electronics?
miss     0.67  acme/v7  What is the refund policy for clothes?
miss     0.00  globex/v7  What is the refund policy for electronics?
miss     0.00  acme/v8  What is the refund policy for electronics?
Pipeline runs: 4 of 6
```

### 7.2 Code explanation

- The exact key hashes the scope with the lowercased, whitespace normalised query, so the second query is an exact hit.
- The third query is a paraphrase. It misses the exact layer but the semantic layer finds the earlier question with similarity above 0.8.
- The clothes question scores 0.67, below the threshold, so it correctly misses instead of returning the electronics answer.
- The same question from another tenant and after the index moves to v8 also misses, because scope is part of every lookup. This is how you stop cross tenant leaks and stale answers after re-indexing.

### 7.3 Best coding practices

- Put tenant or permission group, index version and prompt version in the cache scope.
- Tune the semantic threshold on labelled pairs and log the similarity of every semantic hit.
- Never cache answers that depend on the user's private data or on earlier turns in the conversation.
- Store citations with the answer so cached responses still show sources.
- Treat a cache read failure as a miss so a cache outage never breaks the app.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Redis is the common backend for response caches, with TTL support and vector search for semantic lookups. The RedisVL library provides a ready semantic cache.
- LangChain supports LLM caches including in memory, SQLite and Redis semantic caches through set_llm_cache.
- GPTCache is an older open source semantic cache library; check its maintenance status before adopting it.

### 8.2 Frameworks

LLM gateways and frameworks increasingly offer response caching built in. Whatever you use, check that it lets you control the key scope and TTL, since defaults often key only on the prompt text.

### 8.3 Tools

Analyse logs to find the most frequent questions. Caching the top few hundred questions often covers a large share of traffic in support products.

### 8.4 When to use each

Use exact caching almost everywhere it is safe because it has no false hits. Add semantic caching for high traffic FAQ style products after tuning the threshold. Skip response caching for personalised or real time answers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Skips the whole pipeline on a hit, saving both latency and LLM cost.
- Gives consistent answers to the same question.
- Most valuable for popular, stable questions.

### 9.2 Drawbacks

- Can serve stale answers if expiry and invalidation are not managed.
- Semantic matching can return a wrong answer for a question that only looks similar.
- Can leak information across users or tenants if the scope is missing from the key.

### 9.3 Trade-offs

A response cache trades some freshness and correctness risk for the largest possible speed and cost saving. Lower thresholds and longer TTLs raise hit rate but also raise the risk of wrong or stale answers.

### 9.4 Common mistakes

- No expiry, so outdated answers are served indefinitely.
- Caching time sensitive or personalised answers.
- Leaving tenant or permission scope out of the key.
- Setting a semantic threshold by guesswork.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is exact caching with a TTL for safe question types, semantic caching only where tested, scope in every key and automatic invalidation when the knowledge base changes.

### 10.2 Optimization techniques

Pre-warm the cache with answers to the most frequent questions after every knowledge base update, so the first users after a release do not pay the miss cost.

### 10.3 Performance recommendations

Monitor hit rate per question type and focus caching effort where hits are frequent and answers are stable.

---

## 11. Real Company Usage

### 11.1 Redis

Redis offers semantic caching for LLM apps through its RedisVL library, storing query vectors with answers and using a distance threshold to decide hits.

### 11.2 LangChain

LangChain documents several LLM cache backends, including Redis semantic caching, that return a stored model response for a repeated or similar prompt.

### 11.3 OpenAI and Anthropic

OpenAI and Anthropic offer prompt caching which discounts repeated prompt prefixes. It is a different layer from response caching because the model still generates an answer.

### 11.4 Content delivery networks

CDNs such as Cloudflare have cached HTTP responses with TTLs and cache keys for many years. Response caching for LLM apps applies the same ideas, plus semantic matching.

### 11.5 AI gateways

AI gateway products such as Cloudflare AI Gateway can cache identical model requests and serve them without calling the provider again.

### 11.6 Support assistants

Teams running customer support assistants commonly cache answers to general policy questions while excluding account specific questions. The exact design varies by company.

### 11.7 Production architecture

A typical production RAG system puts an exact cache and an optional semantic cache in Redis in front of the pipeline, keys every entry by tenant and index version, and pre-warms popular questions after each re-index.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add exact and semantic response caching to an existing RAG pipeline and measure cost, latency and false hits.

### 12.2 Step-by-step implementation

1. Implement an exact cache with TTL and scope in the key.
2. Add a semantic layer using your retriever's embedding model.
3. Tune the threshold on 30 labelled question pairs.
4. Replay a realistic query log and record hit rate, latency and pipeline runs.
5. Change the index version and confirm old answers stop being served.

### 12.3 Production-ready approach

A production ready approach stores entries in Redis with TTL, scopes every key by tenant, permissions and index version, logs the similarity of semantic hits and pre-warms popular questions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is caching an answer for one tenant and serving it to another because the key used only the query text. Another is updating documents without changing the cache scope so old answers live on until their TTL ends.

### 13.2 Debugging techniques

If users report outdated answers, check the age of the served entry and whether the index version in the key changed after the last update. If users report wrong answers, check whether the response came from a semantic hit and at what similarity.

### 13.3 Monitoring

Monitor hit rate, semantic hit similarity, the age of served answers and user thumbs down on cached responses. A rise in thumbs down on semantic hits means the threshold is too low.

### 13.4 Logging

Log for each request whether it was an exact hit, a semantic hit or a miss, along with the similarity score and the matched cached query.

### 13.5 Security

Include tenant and permission scope in every key so one user's answer is never served to someone who is not allowed to see its sources. Do not cache answers built from documents with per user access rules unless the key includes those rules.

### 13.6 Cost optimization

The response cache is usually the largest single saving because it removes the LLM call. Exact caching is nearly free to run; semantic caching adds an embedding and a vector search per miss, which is still far cheaper than generation.

---

## 14. Summary

### 14.1 Key takeaways

- A response cache stores full answers and skips the whole pipeline on a hit.
- Exact caching is safe; semantic caching raises hit rate but can produce false hits.
- Every key needs scope: tenant, permissions and index version.
- Prompt caching from providers is a different, lower layer.

### 14.2 Important points to remember

- Set TTLs by question type and invalidate when documents change.
- Tune semantic thresholds on labelled pairs.
- Never cache personalised or real time answers.
- The next lesson covers monitoring which tracks how a RAG system behaves in production.

### 14.3 Quick revision

A response cache stores complete answers so repeated questions skip retrieval and generation. Use exact matching wherever it is safe, add semantic matching only with a tuned threshold, and scope every key by tenant and index version. The next lesson covers monitoring and how to track a RAG system's health, cost and quality in production.

