# Fusion RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/fusion-rag

The previous lesson covered adaptive RAG which picks one strategy per question. This lesson covers fusion RAG which does the opposite. It runs several searches for the same question and merges all their rankings into one list before generation.

![Results from strategy one and strategy two fused together as in fusion RAG](../images/fusion-rag/1785845216835-218097760.png)

*This is exactly what fusion RAG does: it combines rankings from multiple retrieval strategies into one stronger result.*

---

## 1. Introduction

### 1.1 What is it?

Fusion RAG runs more than one retrieval for a single question and combines the ranked results with a fusion method. The searches can differ in two ways. They can use different retrievers such as keyword search and vector search. They can also use different versions of the question written by an LLM. The second form is known as RAG-Fusion and was popularised in 2023 by Adrian Raudaschl.

The usual fusion method is Reciprocal Rank Fusion or RRF. Each document gets a score from its rank in every list and the scores are added. Documents that appear near the top of many lists rise to the top of the fused list.

### 1.2 Why does it exist?

Each retriever has blind spots. Keyword search misses synonyms such as money back versus refund. Vector search can miss exact terms such as NEFT or an order id. A single phrasing of the question also misses documents that use different words. Running several searches and fusing them gives higher recall than any one search alone.

### 1.3 Why should you learn it?

RRF is the default way hybrid search is combined in many search engines and vector databases. Fusion RAG builds directly on hybrid search and multi query retrieval and ensemble retrieval from the Retrieval module. Knowing how fusion works lets you reason about and tune those built in features.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A selection panel of three interviewers each ranks ten candidates. One values coding and one values system design and one values communication. The panel does not average raw marks because each interviewer marks on a different scale. Instead a candidate who sits near the top of all three lists is chosen. RRF fuses search results the same way using positions rather than raw scores.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A customer types when do i get my money back. The help centre article is titled Refunds to UPI are credited within 5 to 7 working days. Keyword search misses it because no words match. Vector search finds it but ranks a cancellation article higher. Fusion RAG adds rewritten queries such as refund timeline and merges every list so the refund articles end up on top.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Scores from different retrievers are not comparable. A BM25 score of 7.2 and a cosine similarity of 0.81 cannot simply be added. RRF avoids this problem by using only ranks so any number of retrievers can be combined safely.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fusion RAG | A RAG design that runs several retrievals for one question and merges their ranked results |
| RAG-Fusion | A fusion RAG variant where an LLM writes several versions of the question and each is searched |
| Reciprocal Rank Fusion (RRF) | Score of a document is the sum over lists of 1 divided by k plus its rank |
| k constant | A smoothing value in RRF. The original paper used 60 and most tools default to 60 |
| Hybrid search | Combining keyword and vector search. RRF is a common way to merge the two |

### 3.2 Fundamental principles

The RRF score of a document d is the sum of 1 / (k + rank) over every list where d appears. Rank starts at 1. With k = 60 a first place is worth 1/61 and a tenth place is worth 1/70. Being found by many lists matters more than being first in one list.

![A query going through Strategy 1 semantic search Strategy 2 keyword search and Strategy 3 multi-query fused into final combined results](../images/fusion-rag/1785794453855-113201200.png)

*This parallel multi-strategy approach is exactly what defines fusion RAG running several methods together rather than choosing between them.*

### 3.3 Important components

- Two or more retrievers or two or more query variants or both.
- A query generator when using RAG-Fusion. This is usually a small LLM call.
- A fusion function such as RRF or a weighted RRF.
- A cut off that keeps the top fused results before optional re-ranking and generation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Optionally ask an LLM for two to four alternative phrasings of the question.
> - Run every query through every retriever in parallel.
> - Collect the ranked id lists.
> - Fuse them with RRF.
> - Keep the top few documents and optionally re-rank them with a cross encoder.
> - Generate the answer from the final documents.

### 4.2 Internal processing

RRF ignores raw scores completely. It only needs the order of ids in each list. That is why it works across BM25 and cosine similarity and even across different vector databases without any normalisation.

![Rankings from Strategy 1 Strategy 2 and Strategy 3 combined through reciprocal rank fusion producing a single fused ranking](../images/fusion-rag/1785794455569-189646318.png)

*This fusion mechanism is exactly what turns several independent rankings into one coherent combined result set.*

### 4.3 Data flow

Adaptive RAG from the previous lesson sends a question down one path. It is cheaper but it depends on the router making the right call. Fusion RAG sends the question down several paths and merges them. It costs more searches but no single bad path can sink the result.

![Adaptive RAG choosing one strategy being efficient but one perspective and fusion RAG combining multiple strategies being more costly but broader coverage](../images/fusion-rag/1785794457272-429092080.png)

*This contrast highlights exactly the trade-off between these two related but distinct approaches to handling retrieval strategy choice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When one retriever performs badly for a question its documents simply get low fused scores. The documents found by the other retrievers still rise to the top. This robustness is the main reason fusion often beats the best single retriever.

![One strategy being weak on a query with other strategies compensating in fusion](../images/fusion-rag/1785794458707-400928406.png)

*This robustness against any single strategy's weaknesses is the core reason fusion RAG can outperform relying on just one method.*

### 5.2 Component interaction

- Fusion RAG extends ensemble retrieval and hybrid search from the Retrieval module into the full RAG pipeline.
- The query variants come from the multi query retrieval technique in the same module.
- A cross encoder from the Re-Ranking module often runs after fusion to order the final few documents.
- Graph RAG in the next lesson is another retriever type whose results could also be fused with text search.

### 5.3 Scalability considerations

Three query variants across two retrievers means six searches per question plus one LLM call to write the variants. Run the searches in parallel so latency is close to the slowest single search. Keep the number of variants small because each extra one adds load on the vector store.

### 5.4 Where it fits in production

Fusion fits search heavy products where users phrase questions in many ways such as support bots and enterprise search. Hybrid keyword plus vector fusion is cheap enough to use almost everywhere. LLM generated query variants are worth it when recall matters more than latency.

---

## 6. Examples

### 6.1 Beginner example

Work out RRF by hand for two short rankings. Document d1 is second in one list and first in the other so it beats d3 which is first in only one list.

```python
k = 60
semantic = ["d3", "d1", "d4"]
keyword = ["d1", "d4", "d2"]

for doc in ["d1", "d4", "d3", "d2"]:
    score = sum(1 / (k + r.index(doc) + 1) for r in (semantic, keyword) if doc in r)
    print(doc, round(score, 4))
```

Output:

```text
d1 0.0325
d4 0.032
d3 0.0164
d2 0.0159
```

### 6.2 Intermediate example

For RAG-Fusion an LLM writes the query variants. This helper returns the original question plus three variants using structured output and then fuses the searches. It needs an API key so run it in your own project.

```python
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class Variants(BaseModel):
    queries: list[str]


def generate_queries(question: str, n: int = 3) -> list[str]:
    response = client.responses.parse(
        model=MODEL,
        instructions=f"Write {n} different search queries that would find documents answering the user's question. Use different words in each.",
        input=question,
        text_format=Variants,
    )
    variants = response.output_parsed.queries[:n] if response.output_parsed else []
    return [question] + variants


def rag_fusion(question, search_functions, fuse):
    rankings = [search(q) for q in generate_queries(question) for search in search_functions]
    return fuse(rankings)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Elasticsearch and OpenSearch and Azure AI Search and Qdrant all offer RRF to merge keyword and vector results in hybrid search. Weaviate offers ranked fusion and relative score fusion for the same job. When you turn on hybrid search in these systems you are already running a small fusion RAG retriever.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable fusion RAG retriever. BM25 handles keyword search. A character n-gram TF-IDF model stands in for vector search so the code runs offline. Three phrasings of the question are searched with both retrievers and the six rankings are fused with RRF.

```python
import re

from rank_bm25 import BM25Okapi
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

DOCS = {
    "d1": "Refunds to UPI are credited within 5 to 7 working days.",
    "d2": "To cancel an order open My Orders and tap Cancel before it ships.",
    "d3": "Money for a returned item goes back to the original payment method.",
    "d4": "Cash on delivery orders are refunded to your bank account via NEFT.",
    "d5": "Delivery usually takes 3 to 5 days in metro cities.",
}
ids = list(DOCS)
texts = [DOCS[i] for i in ids]



def tokenize(text):
    return [re.sub(r"(ed|s)$", "", w) for w in re.findall(r"[a-z0-9]+", text.lower())]


bm25 = BM25Okapi([tokenize(t) for t in texts])
tfidf = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 4)).fit(texts)
doc_vecs = tfidf.transform(texts)


def keyword_search(query, k=3):
    scores = bm25.get_scores(tokenize(query))
    return [ids[i] for i in scores.argsort()[::-1][:k] if scores[i] > 0]


def vector_search(query, k=3):
    scores = cosine_similarity(tfidf.transform([query]), doc_vecs)[0]
    return [ids[i] for i in scores.argsort()[::-1][:k] if scores[i] > 0]


def reciprocal_rank_fusion(rankings, k=60):
    scores = {}
    for ranking in rankings:
        for rank, doc_id in enumerate(ranking, start=1):
            scores[doc_id] = scores.get(doc_id, 0.0) + 1.0 / (k + rank)
    return sorted(scores.items(), key=lambda item: item[1], reverse=True)


question = "when do i get my money back"
variants = [question, "refund timeline", "refund to bank account after return"]

rankings = []
for q in variants:
    for name, search in [("bm25", keyword_search), ("vector", vector_search)]:
        ranking = search(q)
        rankings.append(ranking)
        print(f"{name:6} | {q:36} | {ranking}")

print()
for doc_id, score in reciprocal_rank_fusion(rankings)[:3]:
    print(doc_id, round(score, 4), DOCS[doc_id])
```

Output:

```text
bm25   | when do i get my money back          | ['d3', 'd2']
vector | when do i get my money back          | ['d3', 'd2', 'd4']
bm25   | refund timeline                      | ['d1', 'd4']
vector | refund timeline                      | ['d4', 'd1', 'd2']
bm25   | refund to bank account after return  | ['d4', 'd3', 'd1']
vector | refund to bank account after return  | ['d4', 'd3', 'd1']

d4 0.0812 Cash on delivery orders are refunded to your bank account via NEFT.
d3 0.065 Money for a returned item goes back to the original payment method.
d1 0.0643 Refunds to UPI are credited within 5 to 7 working days.
```

### 7.2 Code explanation

- tokenize lowercases words and strips a trailing s or ed so refunds and refunded match refund.
- keyword_search and vector_search each return up to three ids and drop zero score matches.
- The original question finds d3 and the cancellation article d2. The variants find the refund articles d1 and d4.
- reciprocal_rank_fusion adds 1 / (60 + rank) for each list. d4 appears in five lists and wins. d2 appears in only three lists and is never first so it drops out of the top three.

### 7.3 Best coding practices

- Use retrievers that fail differently such as keyword plus vector. Two similar embedding models add little.
- Run all searches concurrently with asyncio or a thread pool.
- Always include the original question among the variants so LLM rewrites cannot push the search off topic.
- Deduplicate by document id before fusing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain EnsembleRetriever which applies weighted RRF to several retrievers. In LangChain 1.x it lives in the langchain_classic package.
- LlamaIndex QueryFusionRetriever which generates query variants and fuses them with a reciprocal rerank mode.
- rank_bm25 for quick keyword search in Python as used in section 7.

### 8.2 Frameworks

Search engines and vector databases now do fusion on the server. Elasticsearch has an RRF retriever. Qdrant's Query API supports RRF fusion of prefetch queries. Pushing fusion into the database saves network round trips.

### 8.3 Tools

Measure recall at k and MRR on a labelled question set for each single retriever and for the fused list. Ragas context recall also shows whether fusion brings more of the needed facts into the prompt.

### 8.4 When to use each

Use keyword plus vector fusion as a default for most RAG systems. Add LLM query variants when users write short or vague questions. Use weighted RRF when one retriever is clearly stronger and should count more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Higher recall than any single retriever or single phrasing.
- No score normalisation needed because RRF uses ranks only.
- Robust to one retriever failing on a particular question.
- Simple to implement in a few lines.

### 9.2 Drawbacks

- More searches per question and an extra LLM call for RAG-Fusion.
- Generated query variants can drift off topic and pull in unrelated documents.
- RRF throws away score gaps so a very confident top match is treated like any first place.

### 9.3 Trade-offs

Fusion RAG trades extra retrieval cost for better recall and robustness. The trade is cheap for keyword plus vector fusion and more costly once you add LLM generated variants. Evaluate both against your single best retriever before deciding.

### 9.4 Common mistakes

- Adding raw BM25 and cosine scores together instead of using ranks.
- Fusing near identical retrievers and paying more for no gain.
- Generating too many query variants so off topic documents start to win.
- Starting rank at 0 in one place and 1 in another so scores do not match the formula.

---

## 10. Best Practices

### 10.1 Industry standards

The common default is hybrid search with RRF and k = 60 followed by a cross encoder re-ranker on the top 20 to 50 results. LLM query variants are added only where evaluation shows a clear gain.

### 10.2 Optimization techniques

Use weighted RRF to give a stronger retriever more say. Cache query variants for popular questions. Fetch a slightly deeper list from each retriever such as top 20 so fusion has enough candidates to work with.

### 10.3 Performance recommendations

Re-check every few months whether each retriever or variant still adds recall. Drop any that never change the fused top five.

---

## 11. Real Company Usage

### 11.1 Where the idea comes from

RRF was introduced by Cormack and Clarke and Buettcher at SIGIR 2009 where it beat more complex fusion methods. RAG-Fusion was shared as an open source project by Adrian Raudaschl in 2023. A 2024 paper by Zackary Rackauckas evaluated it on product questions at Infineon Technologies and found more complete answers but also some off topic answers when generated queries drifted.

### 11.2 Search engines and vector databases

Elasticsearch and OpenSearch and Azure AI Search and Qdrant document RRF for hybrid search. Weaviate documents its own ranked and relative score fusion. These are the places most teams first use fusion in production.

### 11.3 Production architecture

A typical production design runs keyword and vector search in parallel and fuses them with RRF inside the search engine. A cross encoder re-ranks the top results and the final few documents go to the LLM. Query variants are added for vague questions when budget allows.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a fusion retriever over a small help centre and measure whether it beats each single retriever.

### 12.2 Step-by-step implementation

1. Collect 30 help centre articles and write 40 questions with the correct article for each.
2. Implement BM25 search and embedding search.
3. Measure recall at 3 for each retriever on its own.
4. Fuse both with the RRF function from section 7 and measure again.
5. Add three LLM query variants per question and measure recall and latency once more.

### 12.3 Production-ready approach

A production ready version runs fusion inside the search engine where possible and caps variants at three. It re-ranks the fused list and tracks recall on a fixed test set after every index or model change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is fusing lists that use different ids for the same document such as chunk ids in one store and file ids in another. The same document then appears twice and never gets its combined score. Map everything to one id before fusing.

### 13.2 Debugging techniques

Print each retriever's ranking next to the fused ranking as section 7 does. If one retriever always agrees with the fused list the others add nothing. If a bad document wins check which variant brought it in.

### 13.3 Monitoring

Track how often each retriever contributes a document to the final top k. A retriever that never contributes is pure cost.

### 13.4 Logging

Log the query variants and every per retriever ranking and the fused top k for each question so bad answers can be traced to a specific search.

### 13.5 Security

Apply the same permission filter in every retriever. A single unfiltered retriever in the fusion leaks documents into the fused list even when the others are filtered correctly.

### 13.6 Cost optimization

Keyword plus vector fusion costs almost nothing extra. Spend on LLM variants only for short or vague questions and use a small model to write them.

---

## 14. Summary

### 14.1 Key takeaways

- Fusion RAG runs several searches for one question and merges the rankings.
- RRF scores a document by summing 1 / (k + rank) across lists with k usually 60.
- RAG-Fusion adds LLM written query variants on top of multiple retrievers.

### 14.2 Important points to remember

- Fuse ranks not raw scores.
- Choose retrievers that fail in different ways and keep the original question among the variants.
- The next lesson covers Graph RAG which retrieves through entities and relationships and community summaries instead of only text chunks.

### 14.3 Quick revision

Fusion RAG runs several retrievers or several query phrasings and merges the ranked lists with reciprocal rank fusion. This raises recall without score normalisation at the cost of more searches. The next lesson covers Graph RAG which builds a graph of entities and relationships from your documents and retrieves through it.

