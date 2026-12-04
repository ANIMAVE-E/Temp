# Context Filtering

*AI Engineer › RAG & Vector Search › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/context-filtering

The previous lesson covered token budgeting deciding how to spend limited context space. This lesson covers context filtering removing irrelevant content before it ever gets the chance to consume that budget.

![Retrieved chunks with irrelevant ones removed keeping only genuinely useful context](../images/context-filtering/1785845086280-703730511.png)

*This is exactly what context filtering does: it removes retrieved chunks that would not actually help answer the question.*

---

## 1. Introduction

### 1.1 What is it?

Context filtering removes retrieved chunks that should not reach the model before the prompt is built. A chunk can be dropped because its relevance score is too low because it is outdated because the user is not allowed to see it or because it is too short or malformed to help. Unlike top-K which always keeps K results a filter can return fewer than K or even none.

### 1.2 Why does it exist?

Retrievers always return something even when nothing in the index answers the question. A vector search for What is the leave policy for interns? will still return its nearest neighbours even if no intern policy exists. Filtering stops these weak matches from wasting tokens and from tempting the model into a confident but wrong answer.

### 1.3 Why should you learn it?

Filtering is cheap because it runs on a few dozen candidates and it often fixes real problems such as answers quoting an old 2023 policy or an assistant leaking HR only documents. It is also the step where you decide what the system should do when no good context exists.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reviewing a stack of job applications and discarding the ones that clearly do not meet the minimum requirements before spending time carefully reading the rest saves effort and keeps focus on genuine candidates. Context filtering works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A re-ranked result set includes a few candidates that are only weakly related to the query wasting context space that could go to more useful content. Context filtering solves this by dropping candidates below a relevance threshold.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without context filtering weak or irrelevant candidates would consume token budget that could otherwise go toward genuinely useful content.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context filtering | Dropping candidates that fail relevance freshness access or format rules before the prompt is built |
| Relevance threshold | A minimum score a candidate must reach. It only makes sense for one specific scoring model |
| Relative threshold | Dropping candidates whose score is far below the best score for the same query |
| Metadata filter | A rule on stored fields such as department date or language rather than on the text itself |
| Pre-filtering | Applying metadata rules inside the vector database query so excluded chunks are never returned |
| LLM relevance grading | Asking a small model whether each chunk is relevant and keeping only the yes answers |

### 3.2 Fundamental principles

Retrieved candidates get checked against a relevance threshold keeping those above it and dropping those below it.

![Retrieved candidates being checked against a relevance threshold keeping those above it and dropping those below it](../images/context-filtering/1785792875501-290980294.png)

*This threshold check is exactly the mechanism that lets context filtering separate genuinely useful candidates from weak marginal ones.*

### 3.3 Important components

- Relevance scores from the retriever or re-ranker covered in earlier modules.
- Metadata stored with each chunk such as updated date department access groups and source type.
- A set of rules or thresholds and a fallback for when nothing survives.
- The filtered set that moves on to token budgeting and prompt construction.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Apply access and hard metadata rules in the retrieval query itself so the vector database never returns forbidden or out of scope chunks.
> - Re-rank the candidates and drop any below an absolute or relative score threshold.
> - Drop stale duplicates and chunks that are too short or broken to be useful.
> - If nothing survives tell the model there is no relevant context or answer I could not find this instead of passing weak chunks.

### 4.2 Internal processing

Filters fall into four groups: relevance (score thresholds or an LLM judge) freshness (updated date or version) permissions (user groups tenant or region) and quality (length language or file type).

![Filtering criteria including relevance score threshold metadata rules such as date or access and content type or length constraints](../images/context-filtering/1785792877239-342225592.png)

*Combining several of these criteria together often produces a more precisely filtered context than relying on relevance score alone.*

### 4.3 Data flow

Without filtering irrelevant content consumes budget. With filtering applied only useful content consumes that same budget.

![No filtering resulting in irrelevant content consuming budget and filtering applied resulting in only useful content consuming budget](../images/context-filtering/1785792878783-279625816.png)

*This exact improvement in budget efficiency is the practical value context filtering adds on top of token budgeting covered in the previous lesson.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Re-ranked results are filtered before budgeting so only useful chunks enter the token budgeting step covered in the previous lesson. Hard rules such as permissions belong even earlier inside the retrieval query.

![Re-ranked results being filtered before budgeting with the filtered set entering token budgeting](../images/context-filtering/1785792880419-375934057.png)

*This pipeline ordering filtering before budgeting is exactly what ensures budget only gets spent on candidates worth including in the first place.*

### 5.2 Component interaction

- Context filtering operates on results from re-ranking covered in the previous module before token budgeting covered in the previous lesson.
- It uses relevance scores and metadata already available from earlier retrieval steps.
- Context ordering covered in the next lesson arranges whatever content survives filtering into the best final order.

### 5.3 Scalability considerations

Score filters run on a small candidate list so they add almost no latency. LLM relevance grading is more accurate for borderline cases but adds one model call per chunk or per batch so use a small fast model and grade only the top 10 to 20 candidates.

### 5.4 Where it fits in production

Context filtering fits into every production RAG pipeline as a simple low-cost quality gate before final context assembly.

---

## 6. Examples

### 6.1 Beginner example

The function in section 7 applies an absolute score threshold a relative gap from the best score an access check a freshness limit and a minimum length to six HR policy chunks. Read its output to see why each chunk was dropped.

### 6.2 Intermediate example

Score thresholds do not transfer between models. Cosine similarity from one embedding model may cluster between 0.7 and 0.9 for almost every document. Some cross encoders return raw scores that can be negative while others return values between 0 and 1. Tune the threshold on labelled queries for the exact model you use and retune it when you change models.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An internal HR assistant returned last year's leave policy because both versions scored almost the same. Adding a filter that keeps only the latest version of each policy and a pre-filter on the employee's access groups fixed both wrong answers and an HR only document leak. When no chunk passed the threshold the assistant replied that it could not find the policy and linked the HR portal.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete filtering function with sample data. It returns both the kept chunks and the reason for every dropped chunk which makes it easy to debug.

```python
from datetime import date


def filter_context(results, user_groups, today, min_score=0.5, relative_gap=0.35, max_age_days=365, min_chars=40):
    if not results:
        return [], []
    best = max(r["score"] for r in results)
    kept, dropped = [], []
    for r in results:
        age = (today - r["updated"]).days
        if not set(r["groups"]) & user_groups:
            reason = "no access"
        elif r["score"] < min_score:
            reason = f"score {r['score']} below {min_score}"
        elif best - r["score"] > relative_gap:
            reason = f"score {r['score']} too far below best {best}"
        elif age > max_age_days:
            reason = f"stale ({age} days old)"
        elif len(r["text"]) < min_chars:
            reason = "too short to be useful"
        else:
            kept.append(r)
            continue
        dropped.append((r["id"], reason))
    return kept, dropped


results = [
    {"id": "hr-leave-2026", "score": 0.92, "updated": date(2026, 4, 1), "groups": ["all"],
     "text": "Employees get 24 days of paid leave per year from April 2026."},
    {"id": "hr-leave-2023", "score": 0.88, "updated": date(2023, 4, 1), "groups": ["all"],
     "text": "Employees get 18 days of paid leave per year from April 2023."},
    {"id": "hr-salary-bands", "score": 0.71, "updated": date(2026, 1, 10), "groups": ["hr"],
     "text": "Salary bands for grades L1 to L7 with leave encashment rules."},
    {"id": "it-vpn", "score": 0.41, "updated": date(2026, 2, 5), "groups": ["all"],
     "text": "Connect to the office VPN before opening the leave portal from home."},
    {"id": "hr-leave-faq", "score": 0.64, "updated": date(2026, 3, 3), "groups": ["all"],
     "text": "See policy."},
    {"id": "hr-holiday-list", "score": 0.55, "updated": date(2026, 1, 2), "groups": ["all"],
     "text": "The 2026 holiday list includes Republic Day Holi Eid Diwali and Christmas."},
    {"id": "hr-carry-forward", "score": 0.78, "updated": date(2026, 4, 1), "groups": ["all"],
     "text": "Up to 10 unused leave days can be carried forward to the next year."},
]

kept, dropped = filter_context(results, user_groups={"all"}, today=date(2026, 11, 30))
print("Kept:", [r["id"] for r in kept])
for doc_id, reason in dropped:
    print(f"Dropped {doc_id}: {reason}")
```

Output:

```text
Kept: ['hr-leave-2026', 'hr-carry-forward']
Dropped hr-leave-2023: stale (1339 days old)
Dropped hr-salary-bands: no access
Dropped it-vpn: score 0.41 below 0.5
Dropped hr-leave-faq: too short to be useful
Dropped hr-holiday-list: score 0.55 too far below best 0.92
```

The same idea in LangChain uses a metadata filter in the retriever and an EmbeddingsFilter as a similarity threshold. The exact filter syntax depends on your vector store and the embedding model needs an API key.

```python
from langchain_classic.retrievers import ContextualCompressionRetriever
from langchain_classic.retrievers.document_compressors import EmbeddingsFilter
from langchain_openai import OpenAIEmbeddings


def build_filtered_retriever(vector_store):
    embeddings_filter = EmbeddingsFilter(embeddings=OpenAIEmbeddings(model="text-embedding-3-small"), similarity_threshold=0.5)
    base = vector_store.as_retriever(search_kwargs={"k": 20, "filter": {"department": "hr"}})
    return ContextualCompressionRetriever(base_compressor=embeddings_filter, base_retriever=base)
```

### 7.2 Code explanation

- The access check runs first so a restricted chunk is never kept by accident whatever its score.
- min_score is an absolute cutoff and relative_gap drops chunks much weaker than the best one for this query. The relative check helps when absolute scores drift between queries.
- The freshness rule drops the 2023 leave policy that scored 0.88 and would otherwise contradict the 2026 one.
- Each dropped chunk keeps a reason so you can log it and see whether the filter is too strict.

### 7.3 Best coding practices

- Tune thresholds on labelled queries for the exact retriever and re-ranker you use.
- Put permission rules in the retrieval query and keep a post filter only as a second safety check.
- Always handle the case where every candidate is filtered out.
- Log dropped chunks with their reasons.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain EmbeddingsFilter (similarity threshold) and LLMChainFilter (LLM relevance grading) used inside a ContextualCompressionRetriever.
- LlamaIndex SimilarityPostprocessor with a similarity_cutoff and metadata filters on retrievers.
- Vector databases such as Qdrant Pinecone Weaviate Chroma and pgvector which support metadata filters inside the search query.

### 8.2 Frameworks

LangGraph tutorials for corrective RAG grade each retrieved document with an LLM and fall back to web search or a rewritten query when no document passes.

### 8.3 Tools

RAG evaluation tools such as RAGAS measure context precision and context recall. Use them to see whether a threshold removes noise without removing chunks the answer needs.

### 8.4 When to use each

Apply context filtering whenever re-ranked results sometimes include marginally relevant or clearly irrelevant candidates.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Stops weak stale or forbidden chunks from wasting tokens or misleading the model.
- Can return no context at all which lets the system say it does not know instead of guessing.
- Uses metadata such as dates and access groups that pure relevance scores ignore.

### 9.2 Drawbacks

- An overly strict threshold risks filtering out genuinely useful borderline-relevant content.
- Requires reliable relevance scores from earlier retrieval and re-ranking steps to work well.

### 9.3 Trade-offs

A stricter filtering threshold improves context quality but risks losing borderline-useful content. A looser threshold preserves more content but risks including noise.

### 9.4 Common mistakes

- Setting a relevance threshold too strict accidentally filtering out content actually needed to answer correctly.
- Not combining relevance filtering with relevant metadata rules where they would genuinely help.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tunes filtering thresholds using evaluation metrics covered later in the evaluation module rather than an arbitrary guess.

### 10.2 Optimization techniques

Combine relevance-based filtering with metadata rules such as recency or content type for more precise results.

### 10.3 Performance recommendations

Monitor how often filtering removes candidates that later turn out to have been needed adjusting the threshold if this happens too often.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain provides EmbeddingsFilter and LLMChainFilter document compressors that drop documents below a similarity threshold or judged irrelevant by an LLM.

### 11.2 LlamaIndex

LlamaIndex provides SimilarityPostprocessor which removes nodes below a similarity_cutoff after retrieval.

### 11.3 Cohere

Cohere's Rerank API returns a relevance_score for each document that teams commonly threshold after testing on their own data.

### 11.4 Microsoft Azure AI Search

Azure AI Search supports filters on index fields inside the query and its semantic ranker returns a reranker score from 0 to 4 that can be used as a cutoff.

### 11.5 Corrective RAG research

The 2024 Corrective RAG (CRAG) paper adds a retrieval evaluator that judges whether retrieved documents are correct ambiguous or incorrect and only uses or refines the good ones.

### 11.6 Vector databases

Qdrant Pinecone Weaviate and Chroma all document metadata filtering inside the search request which is the recommended place to enforce tenant and permission rules.

### 11.7 Production architecture

A typical production RAG system applies context filtering right after re-ranking keeping only candidates that meet a tuned relevance and metadata standard.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a context filtering step and measure its effect on both context quality and final answer accuracy.

### 12.2 Step-by-step implementation

1. Retrieve and re-rank results for a set of test queries.
2. Apply a relevance threshold filter and observe which candidates get dropped.
3. Compare final answer accuracy with and without filtering applied.
4. Tune the threshold to find a good balance between recall and precision.

### 12.3 Production-ready approach

A production-ready approach continuously tunes filtering thresholds against real evaluation data and monitors for over-aggressive filtering.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is setting a relevance threshold too high silently filtering out content that was actually needed to answer a question.

### 13.2 Debugging techniques

If a RAG system misses information that was clearly retrieved check whether filtering dropped it before it reached the final context.

### 13.3 Monitoring

Monitor how many candidates get filtered out on average watching for a threshold that filters too aggressively or too loosely.

### 13.4 Logging

Log both the pre-filter and post-filter candidate sets making it easier to debug filtering-related issues.

### 13.5 Security

Enforce permissions in the retrieval query with metadata filters such as tenant id or access group so restricted chunks never leave the database. A post retrieval filter is a useful second check but should not be the only one because a bug there leaks data straight into the prompt.

### 13.6 Cost optimization

Filtering out irrelevant candidates before token budgeting directly reduces the amount of content a language model needs to process.

---

## 14. Summary

### 14.1 Key takeaways

- Context filtering removes candidates that fail a relevance or metadata threshold before inclusion.
- It operates upstream of token budgeting reducing what even competes for context space.
- Filtering criteria can include relevance score metadata rules and content constraints.

### 14.2 Important points to remember

- Tune filtering thresholds using real evaluation data.
- Combine relevance filtering with metadata rules for more precise results.
- The next lesson covers context ordering arranging kept content for best model attention.

### 14.3 Quick revision

Context filtering removes candidates that fail a relevance or metadata threshold before they ever consume token budget improving both efficiency and answer quality. The next lesson covers context ordering exploring how arranging the content that survives filtering can further improve how well a model uses it.

