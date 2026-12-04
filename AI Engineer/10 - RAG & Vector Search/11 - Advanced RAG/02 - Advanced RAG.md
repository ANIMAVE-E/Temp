# Advanced RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/advanced-rag

The previous lesson covered naive RAG the simplest possible retrieve-then-generate pattern. This lesson covers advanced RAG adding refinement steps like query rewriting re-ranking and context filtering around that basic pattern.

![A query rewritten then retrieved and re-ranked producing a refined generated answer as in advanced RAG](../images/advanced-rag/1785845207677-972318654.png)

*This is exactly what advanced RAG adds: extra refinement steps like rewriting and re-ranking around the basic pipeline.*

---

## 1. Introduction

### 1.1 What is it?

Advanced RAG adds refinement steps such as query rewriting re-ranking and context filtering around the basic retrieve-then-generate pattern of naive RAG.

In the Gao and others survey that named these stages advanced RAG keeps the same chain of index then retrieve then generate. It adds optimisation in two places. Pre-retrieval work improves the index and the query. Examples are better chunking and metadata on the index side and query rewriting and expansion and decomposition on the query side. Post-retrieval work improves what reaches the model. Examples are re-ranking and filtering and deduplication and context compression. Every one of these techniques has its own lesson earlier in this course. This lesson is about putting them together and deciding which ones you need.

### 1.2 Why does it exist?

Advanced RAG exists because naive RAG's simplicity leaves clear accuracy gaps that targeted refinements covered across earlier modules can directly address.

In the previous lesson naive RAG failed on a question that said GPay when the document said UPI and on a question that needed two facts at once. Those failures have known causes. Vocabulary mismatch is fixed before retrieval. Missing or noisy chunks are fixed during and after retrieval. Advanced RAG is the practice of finding which failure you have and adding the stage that fixes it.

### 1.3 Why should you learn it?

Advanced RAG represents how most real production systems actually work combining many of the individual techniques covered throughout this course into one cohesive pipeline.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled researcher does not just grab the first source they find. They refine their search terms double-check sources and organize their notes before writing an answer. Advanced RAG adds exactly these kinds of refinement steps.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A naive RAG prototype produces inconsistent sometimes inaccurate answers once real users start asking varied complex questions. Advanced RAG solves this by adding targeted refinements like query rewriting and re-ranking.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without advanced RAG techniques most production systems would struggle to meet the accuracy bar that real users expect from a reliable question-answering system.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Advanced RAG | A RAG architecture adding refinement steps around basic retrieve-then-generate |
| Pre-retrieval refinement | Techniques applied before search such as query rewriting |
| Post-retrieval refinement | Techniques applied after search such as re-ranking and filtering |
| Hybrid search | Running keyword search and vector search together and merging their rankings |
| Reciprocal rank fusion | A merging rule that scores each chunk by adding 1 divided by k plus its rank in every list |
| Candidate pool | The larger set of chunks retrieved first such as the top 20 that the re-ranker then narrows down |

### 3.2 Fundamental principles

A query goes through query rewriting retrieval re-ranking filtering and ordering and finally generation producing the final response through this longer refined pipeline.

![A query going through query rewriting retrieve re-rank filter and order generate producing a response](../images/advanced-rag/1785794022384-27252235.png)

*This extended pipeline is exactly what distinguishes advanced RAG from the simpler naive RAG pattern covered in the previous lesson.*

### 3.3 Important components

- Index side improvements such as better chunking and parent child chunks and metadata covered in the chunking and retrieval modules.
- Pre-retrieval query techniques such as query expansion and query transformation and multi-query retrieval covered in the retrieval module.
- Retrieval upgrades such as hybrid search that combines keyword and vector search.
- Post-retrieval techniques such as cross-encoder re-ranking and context filtering and ordering and deduplication covered in the re-ranking and context management modules.
- The same core generation step used in naive RAG covered in the previous lesson.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Refine the incoming query using techniques like rewriting or expansion both covered in an earlier module.
> - Retrieve candidates using this refined query.
> - Re-rank filter and order these candidates all covered in earlier modules.
> - Generate the final answer using this carefully refined context.

### 4.2 Internal processing

Advanced RAG refinements split into pre-retrieval techniques such as query rewriting and expansion and post-retrieval techniques such as re-ranking filtering and ordering.

![Advanced RAG refinements including pre-retrieval query rewriting and expansion and post-retrieval re-ranking filtering and ordering](../images/advanced-rag/1785794023872-58127585.png)

*This split shows exactly where advanced RAG adds value both before search happens and after results come back.*

### 4.3 Data flow

Naive RAG provides baseline accuracy. Advanced RAG usually achieves higher accuracy but only for the failures each stage targets. A re-ranker cannot fix a chunk that was never retrieved and query rewriting cannot fix a document that was chunked badly. Measure retrieval hit rate and answer quality before and after each stage so you know the gain is real.

![Naive RAG providing baseline accuracy and advanced RAG achieving measurably higher accuracy](../images/advanced-rag/1785794025348-456683217.png)

*This accuracy improvement is exactly the practical payoff that justifies the added complexity of advanced RAG over the naive pattern.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each added stage improves accuracy but also adds latency and cost. An LLM query rewrite adds one model call which is often a few hundred milliseconds. A cross-encoder re-ranking 20 candidates on a CPU can add a similar amount. Hybrid search adds a second index to keep in sync. Decide which stages earn their cost for your data.

![Each added stage improving accuracy but adding latency and cost](../images/advanced-rag/1785794026737-308579827.png)

*This trade-off is exactly why advanced RAG pipelines should be built thoughtfully adding only the refinements that genuinely improve results for the specific application.*

### 5.2 Component interaction

- Advanced RAG combines techniques covered across the retrieval re-ranking and context management modules into one pipeline.
- It builds directly on the naive RAG pattern covered in the previous lesson adding refinements rather than replacing the core structure.
- Modular RAG covered in the next lesson takes this idea further treating each refinement as a swappable configurable module.

### 5.3 Scalability considerations

Each additional refinement stage adds processing time so advanced RAG pipelines need careful latency budgeting especially at scale.

### 5.4 Where it fits in production

Advanced RAG represents the typical architecture for most serious production RAG systems balancing accuracy against complexity and cost.

---

## 6. Examples

### 6.1 Beginner example

Start with the stage that fixes the most common failure. Here a small glossary maps the words users type to the words the documents use. Many production systems keep a list like this for brand names and local terms and later replace or extend it with an LLM rewrite.

```python
import re

GLOSSARY = {
    "gpay": "UPI",
    "phonepe": "UPI",
    "paytm": "UPI",
    "phone": "electronics",
    "laptop": "electronics",
    "money back": "refund",
}


def rewrite_query(query):
    lowered = query.lower()
    extra = [term for word, term in GLOSSARY.items() if re.search(rf"\b{word}\b", lowered)]
    if not extra:
        return query
    return query + " " + " ".join(dict.fromkeys(extra))


for q in ["When will my GPay money come back?", "Can I return my phone?", "How do I track my order?"]:
    print(f"{q!r} -> {rewrite_query(q)!r}")
```

```text
'When will my GPay money come back?' -> 'When will my GPay money come back? UPI'
'Can I return my phone?' -> 'Can I return my phone? electronics'
'How do I track my order?' -> 'How do I track my order?'
```

Appending the document term instead of replacing the user words keeps the original meaning while giving retrieval the vocabulary it needs.

### 6.2 Intermediate example

The runnable pipeline in section 7 uses lightweight stand-ins so it runs anywhere. In a real system you swap them for stronger components. Here is a query rewrite by an LLM and a cross-encoder re-ranker. They need an API key and a model download so they are shown without output.

```python
from openai import OpenAI
from sentence_transformers import CrossEncoder

client = OpenAI()
cross_encoder = CrossEncoder("cross-encoder/ms-marco-MiniLM-L-6-v2")


def llm_rewrite(query):
    response = client.responses.create(
        model="gpt-5-mini",
        instructions="Rewrite the customer question as a short search query for an Indian e-commerce help centre. Replace app names like GPay with the payment method. Return only the query.",
        input=query,
    )
    return response.output_text.strip()


def cross_encoder_rerank(query, candidates, top_k=3, min_score=0.0):
    scores = cross_encoder.predict([(query, text) for text in candidates])
    ranked = sorted(zip(scores, candidates), key=lambda pair: pair[0], reverse=True)
    return [text for score, text in ranked if score >= min_score][:top_k]
```

The pipeline code does not change when you swap components as long as each function takes and returns the same things. That idea leads directly to modular RAG in the next lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An insurance company help bot starts as naive RAG. Logs show two main failures. Customers use words like cashless and network hospital that the policy PDFs phrase differently and the right clause often ranks sixth or seventh. The team adds a glossary based rewrite and hybrid search to fix the first problem and a cross-encoder re-ranker over the top 20 to fix the second. Each change is kept only after it improves the hit rate on a labelled set of 200 real questions.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable advanced RAG pipeline on the same five policy chunks used in the naive RAG lesson. One chunk is an exact duplicate to show deduplication. BM25 from rank_bm25 is the keyword retriever and TF-IDF stands in for embeddings. Reciprocal rank fusion merges their rankings. A character n-gram TF-IDF model stands in for a cross-encoder re-ranker so that returned and return still match. A score threshold and deduplication clean the final list.

```python
import re

from rank_bm25 import BM25Okapi
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

chunks = [
    "Refunds for UPI payments reach the customer in 3 to 5 working days.",
    "Card refunds can take up to 7 working days after pickup.",
    "Electronics can be returned within 7 days of delivery.",
    "Clothes and shoes can be returned within 30 days of delivery.",
    "Cash on delivery orders are refunded to the wallet within 24 hours.",
    "Refunds for UPI payments reach the customer in 3 to 5 working days.",
]

GLOSSARY = {"gpay": "UPI", "phonepe": "UPI", "phone": "electronics", "money": "refund"}
STOPWORDS = {"i", "my", "a", "the", "to", "for", "it", "and", "do", "how", "when", "will", "can", "of", "in", "is", "by", "get", "have"}


def tokenize(text):
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOPWORDS]


def rewrite_query(query):
    lowered = query.lower()
    extra = [term for word, term in GLOSSARY.items() if re.search(rf"\b{word}\b", lowered)]
    return query + " " + " ".join(dict.fromkeys(extra)) if extra else query


bm25 = BM25Okapi([tokenize(c) for c in chunks])
tfidf = TfidfVectorizer(tokenizer=tokenize, token_pattern=None)
tfidf_matrix = tfidf.fit_transform(chunks)


def hybrid_retrieve(query, top_n=4, k=60):
    bm25_rank = sorted(range(len(chunks)), key=lambda i: -bm25.get_scores(tokenize(query))[i])
    dense_scores = cosine_similarity(tfidf.transform([query]), tfidf_matrix)[0]
    dense_rank = sorted(range(len(chunks)), key=lambda i: -dense_scores[i])
    fused = {}
    for ranking in (bm25_rank, dense_rank):
        for position, i in enumerate(ranking):
            fused[i] = fused.get(i, 0) + 1 / (k + position + 1)
    return sorted(fused, key=fused.get, reverse=True)[:top_n]


reranker = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 5))
reranker.fit(chunks)


def rerank(query, candidate_ids):
    q = reranker.transform([query])
    scores = cosine_similarity(q, reranker.transform([chunks[i] for i in candidate_ids]))[0]
    scored = [(round(float(s), 2), i) for s, i in zip(scores, candidate_ids)]
    return sorted(scored, key=lambda pair: (-pair[0], pair[1]))


def filter_and_dedupe(scored, min_score=0.2, top_k=3):
    kept, seen = [], set()
    for score, i in scored:
        if score < min_score or chunks[i] in seen:
            continue
        seen.add(chunks[i])
        kept.append(i)
    return kept[:top_k]


def advanced_retrieve(query):
    rewritten = rewrite_query(query)
    candidates = hybrid_retrieve(rewritten)
    return filter_and_dedupe(rerank(rewritten, candidates))


def build_prompt(query, chunk_ids):
    context = "\n".join(f"[doc-{i}] {chunks[i]}" for i in chunk_ids)
    return f"Answer only from the context and cite doc ids.\n{context}\n\nQuestion: {query}"


tests = [
    ("How many days do I have to return shoes?", {3}),
    ("When will my GPay money come back?", {0}),
    ("I paid by card for a phone. How long to return it and get my money?", {1, 2}),
]
for question, needed in tests:
    rewritten = rewrite_query(question)
    print("reranked (score, id):", rerank(rewritten, hybrid_retrieve(rewritten)))
    found = advanced_retrieve(question)
    status = "PASS" if needed <= set(found) else "FAIL"
    print(f"{status} needed {sorted(needed)} got {found} | {question}")

print()
print(build_prompt(tests[2][0], advanced_retrieve(tests[2][0])))
```

```text
reranked (score, id): [(0.46, 3), (0.27, 2), (0.11, 1), (0.08, 0)]
PASS needed [3] got [3, 2] | How many days do I have to return shoes?
reranked (score, id): [(0.34, 0), (0.34, 5), (0.16, 1), (0.02, 2)]
PASS needed [0] got [0] | When will my GPay money come back?
reranked (score, id): [(0.54, 2), (0.21, 1), (0.2, 3), (0.16, 0)]
PASS needed [1, 2] got [2, 1, 3] | I paid by card for a phone. How long to return it and get my money?

Answer only from the context and cite doc ids.
[doc-2] Electronics can be returned within 7 days of delivery.
[doc-1] Card refunds can take up to 7 working days after pickup.
[doc-3] Clothes and shoes can be returned within 30 days of delivery.

Question: I paid by card for a phone. How long to return it and get my money?
```

All three questions now pass including the two that failed with naive RAG. The rewrite added UPI and electronics and refund. Hybrid search pulled in both needed chunks. Deduplication dropped the copy of doc-0. Notice that some noise remains such as doc-3 in the last answer. That is normal and is why the grounding instruction and the threshold still matter.

### 7.2 Code explanation

- rewrite_query is the pre-retrieval stage. It adds document vocabulary to the user query.
- hybrid_retrieve builds a candidate pool from two retrievers. Reciprocal rank fusion with k equal to 60 is the common default because it needs no score normalisation.
- rerank re-scores only the candidates with a different model. In production this is a cross-encoder which reads the query and chunk together and is far more accurate than the first stage.
- filter_and_dedupe drops weak and repeated chunks and caps the context at top_k so the prompt stays within the token budget.
- Each stage is a separate function so you can log its output and switch it off to measure its effect.

### 7.3 Best coding practices

- Add refinement stages incrementally measuring each one's actual contribution to accuracy before keeping it.
- Retrieve a larger candidate pool such as 20 to 50 chunks for the re-ranker and pass only the best 3 to 5 to the model.
- Keep the original user question in the final prompt even when you retrieve with a rewritten query.
- Monitor total pipeline latency carefully since each added stage contributes to overall response time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex both provide building blocks for advanced RAG such as multi-query retrievers and ensemble retrievers and node postprocessors.
- rank_bm25 for keyword search and sentence-transformers CrossEncoder for local re-ranking.
- Hosted re-rankers such as Cohere Rerank and Voyage rerank and the semantic ranker in Azure AI Search.

### 8.2 Frameworks

Several vector databases support hybrid search in one query such as Weaviate and Qdrant and Elasticsearch and OpenSearch. Using their built in hybrid mode saves you from merging two result lists yourself.

### 8.3 Tools

Evaluation tools such as Ragas and TruLens measure context precision and context recall and faithfulness for each pipeline version. The evaluation module later in this course covers them in depth.

### 8.4 When to use each

Use advanced RAG whenever naive RAG's accuracy proves insufficient for the application's real-world requirements.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly improves accuracy over naive RAG through targeted refinements.
- Draws on well-understood individually proven techniques covered throughout earlier modules.

### 9.2 Drawbacks

- Adds meaningful complexity latency and cost compared to naive RAG.
- Requires careful tuning of each stage for the best overall results.

### 9.3 Trade-offs

Advanced RAG trades simplicity and speed for significantly improved accuracy a worthwhile trade for most serious production applications.

### 9.4 Common mistakes

- Adding every possible refinement without measuring whether each one actually improves results.
- Not monitoring total pipeline latency as more stages get added over time.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice adds refinement stages incrementally measuring each one's actual contribution before committing to it long term.

### 10.2 Optimization techniques

Run independent stages in parallel where possible. Keyword and vector search can run at the same time and several rewritten queries can be searched concurrently.

### 10.3 Performance recommendations

Benchmark the full advanced RAG pipeline against naive RAG regularly confirming the added complexity remains worthwhile.

---

## 11. Real Company Usage

The points below come from published papers and public documentation that you can check.

### 11.1 Gao and others survey

The 2023 RAG survey by Gao and others defined advanced RAG as naive RAG plus pre-retrieval and post-retrieval optimisation and listed query rewriting and re-ranking and context compression as typical techniques.

### 11.2 Anthropic

Anthropic published its Contextual Retrieval research in 2024. It combined contextual chunk descriptions with BM25 and embeddings and then a re-ranker and reported that the combination cut retrieval failures far more than any single step.

### 11.3 Microsoft

Azure AI Search documents hybrid search with reciprocal rank fusion and an optional semantic ranker that re-ranks the top results. Microsoft recommends this combination for RAG workloads.

### 11.4 Cohere

Cohere offers Rerank as a hosted API designed to sit after any first stage search and re-order the candidates before they reach a language model.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases offers hybrid search and re-ranking models and query decomposition as options that can be switched on over a basic knowledge base.

### 11.6 Elastic

Elasticsearch supports combining BM25 and vector search with reciprocal rank fusion in one query and can call re-ranking models as part of retrieval.

### 11.7 Production architecture

A typical production RAG system is an advanced RAG system combining query refinement retrieval re-ranking and context management into one cohesive pipeline.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Upgrade a naive RAG pipeline into an advanced RAG pipeline measuring the accuracy improvement at each added stage.

### 12.2 Step-by-step implementation

1. Start with a naive RAG baseline pipeline and measure its accuracy on a test set.
2. Add query rewriting and measure the accuracy change.
3. Add re-ranking and measure the accuracy change.
4. Add filtering and ordering and measure the final combined accuracy improvement.

### 12.3 Production-ready approach

A production-ready approach adds each refinement stage based on measured evidence of its value avoiding unnecessary complexity.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is adding many refinement stages at once without isolating which ones actually contribute meaningfully to accuracy.

### 13.2 Debugging techniques

If an advanced RAG pipeline underperforms expectations disable stages one at a time to isolate where the issue originates.

### 13.3 Monitoring

Monitor latency and accuracy contribution for each individual stage not just the pipeline as a whole.

### 13.4 Logging

Log the output of each stage separately making it much easier to debug issues in a multi-stage pipeline.

### 13.5 Security

Ensure every stage in the pipeline consistently respects access control. Apply the permission filter in every retriever including the keyword index. A rewritten query or an extra retriever must never widen what the user is allowed to see.

### 13.6 Cost optimization

Remove refinement stages that do not measurably improve accuracy keeping the pipeline as lean as its actual requirements allow.

---

## 14. Summary

### 14.1 Key takeaways

- Advanced RAG adds refinement steps such as query rewriting and re-ranking around basic retrieve-then-generate.
- It significantly improves accuracy over naive RAG at the cost of added complexity and latency.
- It represents the typical architecture for most serious production RAG systems.

### 14.2 Important points to remember

- Add refinement stages incrementally measuring each one's actual contribution.
- Monitor total pipeline latency as complexity grows.
- The next lesson covers modular RAG arranging these components as flexible swappable modules.

### 14.3 Quick revision

Advanced RAG adds refinement steps like query rewriting re-ranking and filtering around the basic naive RAG pattern meaningfully improving accuracy at the cost of added complexity. The next lesson covers modular RAG exploring how to arrange these components as flexible swappable modules for even greater configurability.

