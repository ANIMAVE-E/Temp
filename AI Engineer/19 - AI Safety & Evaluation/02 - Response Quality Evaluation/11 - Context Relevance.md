# Context Relevance

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/context-relevance

Query Relevance covered in the previous lesson checked whether a final response addresses a user's question. This lesson covers Context Relevance checking a step earlier in a RAG pipeline: whether the documents retrieved to support that response were actually useful in the first place.

![Retrieved documents handed to a model before it answers a question context relevance checking whether those documents actually help answer it a clear signal for whether the retrieval step did its job well](../images/context-relevance/1785954548986-725671054.png)

*This is exactly what context relevance checks: whether the material retrieved to support an answer was actually useful for answering it.*

---

## 1. Introduction

### 1.1 What is it?

Context Relevance checks whether the documents or chunks retrieved by a RAG system actually help answer the query they were retrieved for. It is measured before generation so it does not depend on how good the final answer is. The usual score is the share of retrieved chunks that are relevant. Some tools go finer and measure the share of sentences inside the chunks that are relevant.

### 1.2 Why does it exist?

Query Relevance covered in the previous lesson checks the final response. Context Relevance exists to check an earlier step: whether the retrieval process itself found genuinely useful material to work with.

### 1.3 Why should you learn it?

This is essential for debugging the RAG pipelines you built in RAG and Vector Search. It tells you whether a problem starts in retrieval or in generation. RAG Evaluation in Module 3 goes deeper into retrieval metrics and builds on this lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A researcher handed the wrong reference books cannot write a good report no matter how skilled a writer they are. Context relevance checks whether a RAG system was handed the right reference material in the first place before judging the final answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG-based support system gave wrong answers and they initially assumed the language model itself was at fault. Checking context relevance revealed the retrieval step was actually pulling in irrelevant documents the real source of the problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A weak final answer could come from bad retrieval or bad generation. Context Relevance is needed to isolate which one is actually responsible since fixing the wrong part would waste real effort.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retrieved chunk | A piece of content a RAG system pulls in to support an answer |
| Relevance judgment | A yes or no or graded decision on whether a chunk helps answer the query |
| Top k | The k highest ranked chunks that are actually passed to the model |
| Context relevance at k | The share of the top k chunks that are relevant |
| Sentence level relevance | The share of sentences inside the retrieved text that are useful which exposes noisy chunks |
| Retrieval isolation | Evaluating retrieval separately from the final generated response |

### 3.2 Fundamental principles

Query Relevance covered in the previous lesson checks whether the final response addresses the query. Context Relevance checks whether the retrieved material feeding that response was actually useful.

![Query Relevance covered in the previous lesson checking whether the final response addresses the query compared with Context Relevance checking whether the retrieved material feeding that response was actually useful](../images/context-relevance/1785954553703-332232067.png)

*This comparison shows exactly why context relevance isolates the retrieval step separate from checking the final response.*

### 3.3 Important components

- The retrieved documents themselves the material a RAG system pulls in.
- A relevance judgment human or LLM for each retrieved document.
- The context relevance score isolating retrieval quality from generation quality.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A query triggers a retrieval step pulling in supporting documents.
> - Each retrieved document is checked for genuine relevance to the query.
> - A judge determines whether the document actually helps answer the question.
> - A context relevance score reflects how well retrieval actually performed.

### 4.2 Internal processing

Inside the check each retrieved chunk is paired with the query and judged on its own. The judge can be a human label from a test set or an LLM with a short rubric. Only the chunks that are actually sent to the model should be judged. If your pipeline sends the top 3 then judge the top 3. The per chunk flags are averaged into the score.

![A query triggering a retrieval step pulling in supporting documents each retrieved document checked for genuine relevance to the query a judge determining whether the document actually helps answer the question a context relevance score reflecting how well retrieval actually performed](../images/context-relevance/1785954555549-730811518.png)

*This flow is exactly the practical process behind isolating and checking retrieval quality on its own.*

### 4.3 Data flow

Data flows from the query into the retriever and then into the judge before the generator ever runs. The retriever returns ranked chunks. The judge marks each one. The flags are stored next to the query so that a later wrong answer can be traced back. If the flags were mostly False the fault is in retrieval. If they were mostly True the fault is in generation.

![Why context relevance matters for RAG systems specifically including a wrong answer often tracing back to irrelevant retrieved context isolating whether the problem is retrieval or generation specifically and directly supporting debugging a RAG pipeline covered earlier in RAG Vector Search](../images/context-relevance/1785954557648-676053198.png)

*Recognizing these benefits together is exactly why context relevance is checked as its own distinct metric in a RAG system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A RAG system's retrieval step pulling documents for a real query has each retrieved document scored for genuine relevance to that query. A context relevance score reveals whether retrieval actually found useful material and a weak score here points directly to a retrieval problem not a generation one.

![A RAG system's retrieval step pulling documents for a real query each retrieved document scored for genuine relevance to that query a context relevance score revealing whether retrieval actually found useful material a weak score here pointing directly to a retrieval problem not a generation one](../images/context-relevance/1785954559863-440152335.png)

*This end-to-end view is exactly how context relevance isolates and diagnoses a retrieval-specific problem in a RAG pipeline.*

### 5.2 Component interaction

- The next lesson covers Response Relevance whether the final response itself stays focused and on topic.
- This builds on Query Relevance covered in the previous lesson by checking an earlier stage of the pipeline.
- It connects to Context Precision and Context Recall covered earlier in RAG and Vector Search which measure ranking quality and coverage of retrieval.

### 5.3 Scalability considerations

An LLM judge which you met under Reference Free Evaluation in Module 1 lets context relevance checking scale across many retrieved chunks. Cost grows with queries times k so judge a sample of queries daily rather than every query.

### 5.4 Where it fits in production

Context relevance is checked as a core part of any production RAG pipeline's monitoring alongside Context Precision and Context Recall both covered earlier.

---

## 6. Examples

### 6.1 Beginner example

Score the top 3 results of a BM25 retriever against hand made relevance labels. Two of the three chunks are about refunds and one is about office hours.

```python
from rank_bm25 import BM25Okapi

docs = [
    "Refunds are credited to the original payment method within 7 working days.",
    "Our office is open from 9 am to 6 pm on weekdays.",
    "To request a refund open My Orders and tap Return or Refund.",
    "Delivery usually takes 3 to 5 days in metro cities.",
]
relevant = {0, 2}

bm25 = BM25Okapi([d.lower().split() for d in docs])
query = "how do i get a refund"
scores = bm25.get_scores(query.split())
top_k = sorted(range(len(docs)), key=lambda i: scores[i], reverse=True)[:3]

hits = [i in relevant for i in top_k]
print("Top 3 ids:", top_k)
print("Relevant flags:", hits)
print("Context relevance at 3:", round(sum(hits) / len(hits), 3))

# Output:
# Top 3 ids: [2, 0, 1]
# Relevant flags: [True, True, False]
# Context relevance at 3: 0.667
```

### 6.2 Intermediate example

Look inside a chunk. A chunk can be relevant overall and still be half noise. Sentence level relevance shows how much of the context window is wasted on text that does not help.

```python
import re

chunk = ("Refunds are credited within 7 working days. "
         "Our company was founded in 2015 in Bengaluru. "
         "We have over 200 employees. "
         "Cash on delivery orders are refunded to your bank account.")
sentences = [s for s in re.split(r"(?<=\.)\s+", chunk) if s]
useful = [True, False, False, True]

for s, u in zip(sentences, useful):
    print("KEEP" if u else "NOISE", s)
print("Sentence level relevance:", sum(useful) / len(sentences))

# Output:
# KEEP Refunds are credited within 7 working days.
# NOISE Our company was founded in 2015 in Bengaluru.
# NOISE We have over 200 employees.
# KEEP Cash on delivery orders are refunded to your bank account.
# Sentence level relevance: 0.5
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company debugging a RAG-based support system checks context relevance first discovering their retrieval step was returning outdated documents and fixing that root cause before touching the language model itself.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is context relevance scored with an LLM judge for each chunk with an optional top k cut. The offline judge reads fixed labels so the code runs without an API key. The expected output is shown as comments at the end.

```python
import json

JUDGE_PROMPT = """Query: {query}
Document: {document}

Does this document contain information that helps answer the query?
Return JSON only: {{"relevant": true or false, "reason": "<one sentence>"}}"""

def judge_document(judge_fn, query, document):
    raw = judge_fn(JUDGE_PROMPT.format(query=query, document=document))
    try:
        return bool(json.loads(raw)["relevant"])
    except (ValueError, KeyError, TypeError):
        return False

def score_context_relevance(judge_fn, query, documents, k=None):
    ranked = documents[:k] if k else documents
    if not ranked:
        return {"score": 0.0, "flags": []}
    flags = [judge_document(judge_fn, query, doc) for doc in ranked]
    return {"score": round(sum(flags) / len(flags), 3), "flags": flags}

if __name__ == "__main__":
    labels = {
        "Our refund policy allows returns within 30 days.": True,
        "Refunds reach your bank in 5 to 7 working days.": True,
        "Our office hours are 9 to 5.": False,
        "We are hiring backend engineers in Pune.": False,
    }

    def offline_judge(prompt):
        document = prompt.split("Document: ", 1)[1].split("\n", 1)[0]
        return json.dumps({"relevant": labels.get(document, False), "reason": "offline label"})

    docs = list(labels)
    query = "What is your refund policy?"
    print(score_context_relevance(offline_judge, query, docs))
    print(score_context_relevance(offline_judge, query, docs, k=2))
    print(score_context_relevance(offline_judge, query, []))

# Output:
# {'score': 0.5, 'flags': [True, True, False, False]}
# {'score': 1.0, 'flags': [True, True]}
# {'score': 0.0, 'flags': []}
```

### 7.2 Code explanation

- JUDGE_PROMPT asks about one document at a time and requests a JSON verdict.
- judge_document treats unparseable judge output as not relevant so bad output cannot inflate the score.
- score_context_relevance can score only the top k chunks which is what the model actually sees.
- With all four chunks the score is 0.5. With only the top 2 it is 1.0 which shows that ranking matters as much as retrieval.
- An empty retrieval returns 0.0 instead of crashing.

### 7.3 Best coding practices

- Score each retrieved chunk individually not the retrieval batch as one unit.
- Judge only the chunks that are actually passed to the model.
- Make sure the judge decision depends on the document and not on words copied from the query.
- Check context relevance before debugging generation since retrieval is often the real root cause.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas provides context precision and context recall which you met in RAG and Vector Search.
- TruLens provides a context relevance feedback function as part of its RAG triad.
- rank_bm25 and FAISS let you build small retrievers for offline tests like the example above.

### 8.2 Frameworks

RAG frameworks such as LangChain and LlamaIndex covered earlier let you log the retrieved chunks for every query so they can be judged later.

### 8.3 Tools

Evaluation Datasets covered in Module 1 can include query and chunk relevance labels. Public retrieval benchmarks such as MS MARCO and BEIR are built this way.

### 8.4 When to use each

Use context relevance to diagnose a RAG pipeline's retrieval step and Response Relevance covered next to check the final generated answer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A wrong answer often traces back to irrelevant retrieved context making this check essential.
- It isolates whether a problem is retrieval or generation specifically.

### 9.2 Drawbacks

- Judging relevance for every individual retrieved document adds real evaluation cost.
- A document can be topically relevant but still not actually useful for the specific answer needed.

### 9.3 Trade-offs

Context relevance checking trades some added evaluation cost for precise diagnosis of exactly where a RAG pipeline is failing.

### 9.4 Common mistakes

- Blaming the language model for a wrong answer without first checking whether retrieval actually supplied useful context.
- Judging the retrieval batch as a whole rather than scoring each document individually.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks context relevance as a standard core metric for any production RAG pipeline.

### 10.2 Optimization techniques

Check context relevance first when debugging a weak RAG answer before investigating the generation step.

### 10.3 Performance recommendations

Combine context relevance with Context Precision and Context Recall from RAG and Vector Search for a complete view of retrieval quality. If relevance is low try a reranker or better chunking before changing the model.

---

## 11. Real Company Usage

### 11.1 TruLens RAG triad

The TruLens RAG triad has context relevance as its first leg next to groundedness and answer relevance. It is the most widely cited public framing of this metric.

### 11.2 Ragas

Ragas offers context precision and context recall for retrieval. Context precision checks whether relevant chunks are ranked near the top which extends context relevance with ranking.

### 11.3 MS MARCO

Microsoft's MS MARCO passage ranking dataset has human relevance labels for real Bing queries. Many retrievers and rerankers are trained and tested on it.

### 11.4 BEIR

BEIR is a public benchmark that tests retrievers across many domains such as science and finance and argument retrieval. It shows that a retriever good on one domain can have poor context relevance on another.

### 11.5 TREC

The TREC evaluations run by NIST have used pooled human relevance judgments for decades. Modern RAG tracks at TREC continue this tradition for retrieval augmented generation.

### 11.6 Rerankers

Cross encoder rerankers covered earlier in RAG and Vector Search exist to raise context relevance. Open models such as the BGE reranker family are trained to put relevant chunks in the top k.

### 11.7 Production architecture

A typical production architecture logs the retrieved chunks for every query and runs a judge on a daily sample. Context relevance sits next to context precision and context recall on the RAG health dashboard.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan and build a context relevance check for a RAG based support feature.

### 12.2 Step-by-step implementation

1. Gather a set of real queries and their retrieved documents from your RAG pipeline.
2. Build a prompt asking an LLM judge whether each document helps answer its query.
3. Compute an overall context relevance score across your sample.
4. Describe how you would fix a retrieval step scoring poorly on this metric.

### 12.3 Production-ready approach

A production-ready approach monitors context relevance continuously treating a weak score as a signal to investigate and fix the retrieval step specifically.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an outdated or poorly indexed document store causing retrieval to consistently pull in irrelevant material.

### 13.2 Debugging techniques

When context relevance scores low review the retrieval configuration and document store before touching the generation step.

### 13.3 Monitoring

Monitor context relevance continuously in production since a document store's quality can drift over time.

### 13.4 Logging

Log every query alongside its retrieved documents supporting later review of retrieval quality.

### 13.5 Security

Ensure retrieved context does not inadvertently expose sensitive information not meant for the requesting user.

### 13.6 Cost optimization

Fixing a weak retrieval step revealed by low context relevance is often cheaper than trying to compensate through prompt engineering alone.

---

## 14. Summary

### 14.1 Key takeaways

- Context Relevance checks whether retrieved documents actually help answer a query.
- It isolates a retrieval-specific problem separate from the generation step.
- A weak score here means the retrieval step not the language model needs attention.

### 14.2 Important points to remember

- Check context relevance before debugging generation for a weak RAG answer.
- Score each retrieved document individually.
- The next lesson covers Response Relevance whether the final response itself stays focused and on-topic.

### 14.3 Quick revision

Context Relevance checks whether documents retrieved by a RAG system actually help answer the query they were retrieved for isolating a retrieval-specific problem from generation. The next lesson covers Response Relevance whether the final response itself stays focused and on-topic.

