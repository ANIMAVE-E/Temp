# Multi-Query Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/multi-query-retrieval

The previous lesson covered query transformation which restructures a query into a different form. This lesson covers multi-query retrieval. It generates several different phrasings of the same question runs a search for each and combines their results.

![An original query expanded into multiple variations with results from all of them combined together](../images/multi-query-retrieval/1785844981429-654389426.png)

*This is exactly what multi-query retrieval does: it generates several query variations and merges their results.*

---

## 1. Introduction

### 1.1 What is it?

Multi-query retrieval asks an LLM to write several alternative search queries for one user question. Each query is sent to the retriever separately. The result lists are then merged into one list with duplicates removed. The merge can be a simple unique union or a rank fusion method such as Reciprocal Rank Fusion (RRF).

### 1.2 Why does it exist?

Multi-query retrieval exists because retrieval is sensitive to wording. A user asks when will I get my money back while the help article says refunds are credited within 7 days. Keyword search sees no shared words and even embeddings may rank a less useful document higher. Several phrasings cast a wider net so at least one of them is likely to match how the document was written.

### 1.3 Why should you learn it?

It is one of the easiest ways to improve recall in a RAG system without touching the index. It works on top of any retriever. It also introduces rank fusion which the next lessons on ensemble retrieval and re-ranking build on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When you search for a train on a booking site you might try Mumbai to Pune then CSMT to Pune then Dadar to Pune. Each search shows a few trains the others missed. Multi-query retrieval does the same thing automatically by asking the same question in several ways.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user's exact phrasing happens to miss relevant documents that a slightly different phrasing would have found. Multi-query retrieval solves this by generating several phrasings automatically and combining their results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without multi-query retrieval a retrieval system's quality would depend heavily on the user happening to phrase their question in just the right way.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-query retrieval | Generating several phrasings of a question and combining their retrieval results |
| Query variation | One alternative phrasing generated for the same original question |
| Unique union | Merging result lists and keeping each document once |
| Reciprocal Rank Fusion (RRF) | Scoring each document by adding 1 divided by (k plus its rank) across all lists with k usually 60 and sorting by that score |
| Query drift | A generated variation that changes the meaning of the original question |

### 3.2 Fundamental principles

An original question produces Variation 1 Variation 2 and Variation 3. Each one is used to retrieve results separately. Keep the original question in the set too because the user's own words are often the best match.

![An original question producing Variation 1 Variation 2 and Variation 3 each used to retrieve](../images/multi-query-retrieval/1785791532649-564883149.png)

*This fan-out into multiple variations is exactly what lets multi-query retrieval catch documents that a single phrasing might miss.*

### 3.3 Important components

- An LLM that generates query variations from the original question.
- The retriever covered throughout this module which runs once for each variation.
- A merging step that removes duplicates and orders the final list. RRF rewards documents found by several queries.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the original user question.
> - Use a language model to generate several alternative phrasings of the same question.
> - Run retrieval separately for the original question and each variation.
> - Merge and deduplicate all the retrieved results into one final combined set.

### 4.2 Internal processing

Results from all the variations are merged and deduplicated into one combined result set. With RRF a document ranked first by one query gets 1/61 and a document ranked second by two queries gets 2/62. Documents that keep appearing across phrasings rise to the top which is a good sign that they are truly relevant.

![Results from Variation 1 Variation 2 and Variation 3 being merged and deduplicated into a combined result set](../images/multi-query-retrieval/1785791534299-276978789.png)

*This merge-and-deduplicate step is essential since the same document often gets found by multiple different query variations.*

### 4.3 Data flow

A single query gives narrower coverage limited to one phrasing. Multi-query retrieval gives broader coverage using several phrasings together.

![A single query giving narrower coverage with one phrasing only and multi-query giving broader coverage with several phrasings](../images/multi-query-retrieval/1785791535693-547014875.png)

*This coverage improvement is the primary reason multi-query retrieval is worth its added retrieval calls.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Generating more query variations improves coverage but increases cost and latency since each variation requires a separate retrieval call.

![More query variations giving better coverage but higher cost and latency](../images/multi-query-retrieval/1785791537136-638732840.png)

*This trade-off needs to be balanced carefully choosing a reasonable number of variations for the specific application.*

### 5.2 Component interaction

- Multi-query retrieval uses an LLM like query rewriting and query transformation covered in earlier lessons. The difference is that it keeps several rewrites instead of choosing one.
- It runs on top of whatever retrieval method such as semantic or BM25 search is already in place.
- Self-query retrieval covered in the next lesson takes a different approach and generates structured filters instead of phrasing variations.

### 5.3 Scalability considerations

Multi-query retrieval adds one LLM call and multiplies the number of retrieval calls. With 3 variations plus the original you make 4 searches per question. Run them in parallel so latency grows by roughly one LLM call and not by four searches. Cache variations for frequent questions.

### 5.4 Where it fits in production

Multi-query retrieval fits well in production RAG systems where recall matters more than minimizing the number of retrieval calls.

---

## 6. Examples

### 6.1 Beginner example

The beginner example uses BM25 with hand written variations so it runs without an LLM. A small stop word list removes words like when and my so that BM25 matches on meaningful words.

```python
import re
from rank_bm25 import BM25Okapi

documents = {
    "d1": "Refunds are credited to the original payment method within 7 days",
    "d2": "To return a product raise a request from the My Orders page",
    "d3": "Money is sent back to your UPI account after the pickup is done",
    "d4": "Store credit can be used on your next purchase",
    "d5": "Cancelled orders are not charged",
    "d6": "Delivery charges are not refunded for change of mind returns",
}
STOP = {"a", "an", "the", "to", "is", "are", "be", "i", "my", "your", "will", "when", "how", "for", "of", "on", "after", "does", "do", "get"}

def tokens(text):
    return [w for w in re.findall(r"\w+", text.lower()) if w not in STOP]

ids = list(documents)
bm25 = BM25Okapi([tokens(t) for t in documents.values()])

def search(query, k=2):
    scores = bm25.get_scores(tokens(query))
    return [ids[i] for i in sorted(range(len(ids)), key=lambda i: scores[i], reverse=True)[:k] if scores[i] > 0]

def reciprocal_rank_fusion(result_lists, k=60):
    fused = {}
    for results in result_lists:
        for rank, doc_id in enumerate(results, start=1):
            fused[doc_id] = fused.get(doc_id, 0) + 1 / (k + rank)
    return sorted(fused, key=fused.get, reverse=True)

question = "when will I get my money back"
variations = [
    "how many days until refunds are credited",
    "when is money sent back after a return",
    "refunds timeline for returned products",
]
print("Original only:", search(question))
result_lists = [search(q) for q in [question] + variations]
for q, r in zip([question] + variations, result_lists):
    print(f"  {q:40} -> {r}")
print("Fused:", reciprocal_rank_fusion(result_lists))
```

Output:

```text
Original only: ['d3']
  when will I get my money back            -> ['d3']
  how many days until refunds are credited -> ['d1']
  when is money sent back after a return   -> ['d3', 'd2']
  refunds timeline for returned products   -> ['d1']
Fused: ['d3', 'd1', 'd2']
```

The original question only finds d3. The document that actually gives the timeline is d1 and only the variations that use the word refunds find it. After fusion both are in the result list and d1 is found by two of the four queries.

### 6.2 Intermediate example

Take 30 test questions with known correct documents. Measure recall@5 for the original question alone then with 2 3 and 5 variations. Record the extra latency for each setting. Recall usually rises quickly for the first few variations and then flattens so pick the smallest number that gets most of the gain.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Customer support bots often face short informal questions in mixed Hindi and English such as paisa kab wapas aayega. A multi-query step can rewrite this into clear English variants such as refund timeline so the search matches the wording of the help articles.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example. The OpenAI Responses API with a Pydantic schema returns the variations as a clean list. The searches run in parallel with a thread pool and the lists are merged with RRF. It needs an OPENAI_API_KEY.

```python
import re
from concurrent.futures import ThreadPoolExecutor
from openai import OpenAI
from pydantic import BaseModel
from rank_bm25 import BM25Okapi

client = OpenAI()

documents = {
    "d1": "Refunds are credited to the original payment method within 7 days",
    "d2": "To return a product raise a request from the My Orders page",
    "d3": "Money is sent back to your UPI account after the pickup is done",
    "d4": "Store credit can be used on your next purchase",
    "d5": "Cancelled orders are not charged",
    "d6": "Delivery charges are not refunded for change of mind returns",
}
STOP = {"a", "an", "the", "to", "is", "are", "be", "i", "my", "your", "will", "when", "how", "for", "of", "on", "after", "does", "do", "get"}

def tokens(text):
    return [w for w in re.findall(r"\w+", text.lower()) if w not in STOP]

ids = list(documents)
bm25 = BM25Okapi([tokens(t) for t in documents.values()])

def search(query, k=3):
    scores = bm25.get_scores(tokens(query))
    ranked = sorted(range(len(ids)), key=lambda i: scores[i], reverse=True)[:k]
    return [ids[i] for i in ranked if scores[i] > 0]

class QueryVariations(BaseModel):
    queries: list[str]

def generate_variations(question, n=3):
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=(
            f"Write {n} different search queries for the user's question. "
            "Keep the same meaning. Use different words and synonyms a help article might use."
        ),
        input=question,
        text_format=QueryVariations,
    )
    return response.output_parsed.queries[:n]

def reciprocal_rank_fusion(result_lists, k=60):
    fused = {}
    for results in result_lists:
        for rank, doc_id in enumerate(results, start=1):
            fused[doc_id] = fused.get(doc_id, 0) + 1 / (k + rank)
    return sorted(fused, key=fused.get, reverse=True)

def multi_query_retrieval(question, top_n=3):
    queries = [question] + generate_variations(question)
    with ThreadPoolExecutor(max_workers=len(queries)) as pool:
        result_lists = list(pool.map(search, queries))
    for q, results in zip(queries, result_lists):
        print(f"{q!r} -> {results}")
    return [documents[doc_id] for doc_id in reciprocal_rank_fusion(result_lists)[:top_n]]

for doc in multi_query_retrieval("when will I get my money back"):
    print("-", doc)
```

The model's exact variations change from run to run. A typical run prints one line per query and ends with the UPI refund passage and the 7 day refund passage in the top results.

### 7.2 Code explanation

- generate_variations asks for a QueryVariations object so the reply is a real Python list. This is safer than splitting free text on new lines which breaks when the model adds numbering or a heading.
- The original question is kept as the first query.
- ThreadPoolExecutor runs all searches at the same time. With a vector database each search is a network call so this saves real time.
- reciprocal_rank_fusion merges the lists. Documents found by several queries score higher.

### 7.3 Best coding practices

- Run retrieval for all variations in parallel to keep the added latency small.
- Deduplicate by a stable document id and not by the text.
- Ask the LLM to keep the meaning and log the variations so you can spot query drift.
- Pass the fused list to a re-ranker when one is available.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain providing MultiQueryRetriever which generates variations with an LLM and returns the unique union. In LangChain 1.x it lives in langchain_classic.retrievers.
- LlamaIndex offering QueryFusionRetriever which generates extra queries and fuses results with modes such as reciprocal_rerank.
- RAG-Fusion an open source pattern that combines multi-query generation with RRF.

### 8.2 Frameworks

Any RAG framework that lets you call the retriever several times can do multi-query retrieval. The pattern is just generate then search then fuse.

### 8.3 Tools

Measure recall@k with and without variations on a labelled question set. Also log query drift by checking a sample of generated variations by hand.

### 8.4 When to use each

Use multi-query retrieval when recall matters significantly more than minimizing retrieval calls that is common in high-stakes RAG applications.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Improves recall by reducing sensitivity to exact query phrasing.
- Simple to implement on top of any existing retrieval method.

### 9.2 Drawbacks

- Increases cost and latency since each variation requires a separate retrieval call.
- Generated variations can sometimes drift from the original question's intent.

### 9.3 Trade-offs

More query variations improve coverage but increase cost and latency. Fewer variations reduce cost but provide less recall improvement.

### 9.4 Common mistakes

- Generating too many variations adding significant cost without proportional recall benefit.
- Not deduplicating results properly leading to redundant documents in the final list.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice limits query variations to a small reasonable number typically three to five balancing recall against cost.

### 10.2 Optimization techniques

Run all query variations in parallel rather than sequentially minimizing the added latency from multi-query retrieval.

### 10.3 Performance recommendations

Measure recall improvement against added cost and latency tuning the number of variations for the specific application.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain ships MultiQueryRetriever and documents it as a way to overcome the limits of distance based retrieval by generating several perspectives on the user question.

### 11.2 LlamaIndex

LlamaIndex ships QueryFusionRetriever which generates several queries and merges results with reciprocal rank fusion or score based fusion.

### 11.3 RAG-Fusion

RAG-Fusion was described by Zackary Rackauckas in 2024. It generates multiple queries and combines them with RRF and the paper reports more complete answers in a customer support setting.

### 11.4 Reciprocal Rank Fusion

RRF was introduced by Cormack Clarke and Büttcher at SIGIR 2009. It is now built into search engines such as Elasticsearch and OpenSearch for combining result lists.

### 11.5 OpenAI

OpenAI's file search tool documentation describes rewriting the user query and running several searches before ranking results which is the multi-query idea in a hosted product.

### 11.6 Search engines

Classic web search has long used query expansion with synonyms and spelling variants. Multi-query retrieval is the LLM era version of the same idea.

### 11.7 Production architecture

A typical advanced production RAG system uses multi-query retrieval selectively especially for high-stakes or recall-sensitive use cases.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi-query retrieval system and measure its recall improvement over single-query retrieval.

### 12.2 Step-by-step implementation

1. Collect a small set of documents and a set of test questions.
2. Implement a function generating three phrasing variations for each question using a language model.
3. Run retrieval for the original question and all variations merging and deduplicating results.
4. Compare recall between single-query and multi-query retrieval on the same test set.

### 12.3 Production-ready approach

A production-ready approach runs all query variations in parallel and caches generated variations for repeated or similar questions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is splitting the LLM's free text reply on new lines and getting lines like Here are three queries as search queries. Use structured output. Another is running variations one after another which multiplies latency.

### 13.2 Debugging techniques

If multi-query retrieval feels slow check whether variations are being retrieved in parallel rather than one after another.

### 13.3 Monitoring

Monitor recall improvement against added cost over time confirming multi-query retrieval remains worth its overhead.

### 13.4 Logging

Log all generated query variations alongside their individual results making it easier to debug unexpected retrieval behavior.

### 13.5 Security

Ensure all query variations still respect the same access control and filtering rules as the original query.

### 13.6 Cost optimization

Limit the number of variations generated per query balancing recall improvement against added language model and retrieval cost.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-query retrieval generates several phrasings of a question and combines their retrieval results.
- It improves recall by reducing sensitivity to exact query wording.
- It increases cost and latency requiring careful tuning of how many variations to generate.

### 14.2 Important points to remember

- Run query variations in parallel to minimize added latency.
- Deduplicate results carefully to avoid redundant documents in the final list.
- The next lesson covers self-query retrieval letting a model generate its own structured filters.

### 14.3 Quick revision

Multi-query retrieval generates several phrasings of the same question combining their retrieval results to improve recall and reduce sensitivity to exact wording. The next lesson covers self-query retrieval exploring how letting a model generate its own structured filters can further improve retrieval.

