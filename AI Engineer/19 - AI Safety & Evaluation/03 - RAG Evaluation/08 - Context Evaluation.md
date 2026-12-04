# Context Evaluation

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/context-evaluation

Retrieval Evaluation in the previous lesson scored the ranked list the retriever returned. This lesson moves one step closer to the model. Context Evaluation checks the final context block that is actually placed in the prompt: is it relevant complete clean and well ordered?

![All the retrieved material handed to a model right before it answers context evaluation checking whether that whole package of material is actually good the second foundational pillar of RAG quality right after retrieval itself](../images/context-evaluation/1785958031118-540962653.png)

*This is exactly what context evaluation checks: the overall quality of the assembled material a model is actually given to work with.*

---

## 1. Introduction

### 1.1 What is it?

Context Evaluation measures the quality of the assembled context that the generator receives. Between retrieval and generation many things happen. Chunks are filtered reranked deduplicated trimmed to a token budget and joined in some order. Context Evaluation scores the result of all of that.

The common context metrics are context relevance (how much of the context is about the question) context precision (are the useful chunks ranked near the top) context recall (does the context contain every fact needed for a correct answer) redundancy (how much is repeated) and size in tokens.

### 1.2 Why does it exist?

Retrieval Evaluation checks the search step against labelled documents. But the model never sees the search results directly. It sees a context block built from them. A good retriever can still produce a poor context if a reranker drops the key chunk if the token limit cuts it off or if five near identical chunks crowd out the one with the missing detail. Context Evaluation exists to catch these assembly problems.

### 1.3 Why should you learn it?

Context quality is often where RAG failures hide. It is also where cheap fixes live: deduplication better ordering and a sensible token budget. The next lesson Context Utilization then checks how well the model used this context.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A researcher handed a stack of individually relevant but poorly organized and overlapping papers still struggles to write a good report even though each paper was technically found correctly. Context evaluation checks a RAG system's assembled material for that same overall usability.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's retrieval metrics looked healthy. Yet answers about return windows were often incomplete. Context evaluation showed that the top 5 chunks often contained three copies of the same refund paragraph from different PDF versions. The chunk with the exception for electronics was pushed out. Deduplicating before trimming to the top 5 raised context recall and fixed the answers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Retrieval Evaluation covered earlier checks the search step. Context Evaluation is needed to check the next distinct stage: whether the actual assembled package handed to generation is genuinely usable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Assembled context | The final block of retrieved text placed in the prompt |
| Context relevance | Share of the context that is relevant to the question |
| Context precision | Whether relevant chunks are ranked above irrelevant ones in the context |
| Context recall | Share of the facts needed for a correct answer that are present in the context |
| Context sufficiency | Whether the context alone contains enough information to answer the question at all |
| Redundancy | Repeated or near duplicate content across chunks |
| Lost in the middle | The finding that models often use information at the start or end of a long context better than information in the middle |

### 3.2 Fundamental principles

Retrieval Evaluation scores the search results. Context Evaluation scores what the model will actually read. Three principles guide it. The context must be sufficient: every needed fact should be present. It should be focused: irrelevant and repeated text wastes tokens and can distract the model. It should be well ordered: put the most useful chunks where the model is most likely to use them which is usually near the start.

Context recall needs a reference: either a reference answer split into facts or a list of required facts per test question. Tools such as Ragas use an LLM to check whether each sentence of the reference answer can be attributed to the retrieved context.

![Retrieval Evaluation covered earlier checking whether the search step found the right documents compared with Context Evaluation checking the quality of the assembled context actually handed to generation](../images/context-evaluation/1785958033276-445338499.png)

*This comparison shows exactly how context evaluation checks a distinct stage right after retrieval and right before generation.*

### 3.3 Important components

- Context relevance: is the text about the question.
- Context precision: are the useful chunks near the top.
- Context recall or sufficiency: is every needed fact present.
- Redundancy and size: is the token budget spent on unique useful text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retrieved documents get assembled into a single context block for the model.
> - The assembled context is checked for relevance precision and utilization.
> - Weak spots in the context like irrelevant filler are identified directly.
> - A context evaluation score reflects whether generation was given genuinely good material.

### 4.2 Internal processing

For each test question the pipeline runs retrieval and all assembly steps exactly as in production. The evaluator then labels each chunk as relevant or not using qrels or an LLM judge. It checks each required fact against the whole context. It measures similarity between chunks to find near duplicates. Finally it records the position of the first relevant chunk and the total size.

![Retrieved documents getting assembled into a single context block for the model the assembled context checked for relevance precision and utilization weak spots in the context like irrelevant filler identified directly a context evaluation score reflecting whether generation was given genuinely good material](../images/context-evaluation/1785958034913-263460246.png)

*This flow is exactly the practical process behind checking the overall quality of assembled context before it reaches generation.*

### 4.3 Data flow

Question goes to the retriever. Results pass through reranking deduplication and trimming. The final context block is logged exactly as sent to the model. The evaluator reads that logged block with the question and any reference answer and outputs the context metrics. Low recall points to retrieval or trimming. Low relevance and high redundancy point to assembly.

![Why context evaluation matters as its own distinct stage including generation only being able to be as good as the context it was actually given to work with combining Context Relevance Precision Recall and Utilization all covered nearby into one view and isolating a context-assembly problem from both retrieval and generation specifically](../images/context-evaluation/1785958036707-232044702.png)

*Recognizing these benefits together is exactly why context evaluation runs as its own dedicated stage within a RAG pipeline.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multiple retrieved documents combined into a single context block for generation have that assembled context evaluated for relevance precision and how well it actually gets used. Weak or irrelevant filler within the assembled context is identified directly producing a score confirming whether generation received genuinely high-quality material.

![Multiple retrieved documents combined into a single context block for generation the assembled context evaluated for relevance precision and how well it actually gets used weak or irrelevant filler within the assembled context identified directly a context evaluation score confirming whether generation received genuinely high-quality material](../images/context-evaluation/1785958038515-432553183.png)

*This end-to-end view is exactly how context evaluation confirms the assembled material handed to generation is genuinely good.*

### 5.2 Component interaction

- The next lesson covers Context Utilization checking how much of that context the model actually used meaningfully.
- It extends Context Relevance from the previous module and Retrieval Evaluation from the previous lesson.
- It also connects to Generation Evaluation covered later that checks the actual output produced from this context.

### 5.3 Scalability considerations

Relevance and recall judged by an LLM cost one or more calls per chunk or per fact so run them on an evaluation set and a production sample. Redundancy and size checks are cheap and can run on every request.

### 5.4 Where it fits in production

Context evaluation sits between retrieval evaluation and generation evaluation. Run it whenever you change reranking deduplication chunk size top k or the token budget and as the second diagnostic step when answers look weak.

---

## 6. Examples

### 6.1 Beginner example

Look at one assembled context by eye. Mark each chunk as relevant or not. Check whether any two chunks say the same thing. Check whether the fact needed for the answer is present at all. This manual review of 20 contexts often finds the biggest problems before you write any code.

### 6.2 Intermediate example

Exact string matching misses duplicates that are worded differently. TF-IDF cosine similarity from scikit-learn catches many of them without any API call.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

def near_duplicates(chunks, threshold=0.5):
    vectors = TfidfVectorizer(stop_words="english").fit_transform(chunks)
    sims = cosine_similarity(vectors)
    pairs = []
    for i in range(len(chunks)):
        for j in range(i + 1, len(chunks)):
            if sims[i, j] >= threshold:
                pairs.append((i, j, round(float(sims[i, j]), 2)))
    return pairs

chunks = [
    "Our refund policy allows returns within 30 days of delivery.",
    "Returns are accepted within 30 days of delivery under our refund policy.",
    "Shipping takes 3 to 5 business days within India.",
]
print(near_duplicates(chunks))
```

The two refund chunks score 0.76 similarity and are flagged as near duplicates. The shipping chunk is not. Embedding similarity works even better for paraphrases but needs an embedding model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Research on long contexts such as the 2023 paper "Lost in the Middle" by Liu and others found that models used relevant information best when it appeared at the start or end of the context. Teams use context evaluation to check where the key chunk lands after reranking and often place the strongest chunks first.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a context evaluator that reports relevance recall position of the first relevant chunk redundancy and size. The supports function is passed in. Here it is a simple substring check so the demo runs offline. In practice it would be an LLM judge or an entailment model.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

def redundancy(chunks, threshold=0.5):
    sims = cosine_similarity(TfidfVectorizer(stop_words="english").fit_transform(chunks))
    duplicate = set()
    for i in range(len(chunks)):
        for j in range(i + 1, len(chunks)):
            if sims[i, j] >= threshold:
                duplicate.add(j)
    return len(duplicate) / len(chunks)

def evaluate_context(chunks, relevant_flags, required_facts, supports):
    relevance = sum(relevant_flags) / len(chunks)
    context = "\n".join(chunks)
    covered = [fact for fact in required_facts if supports(fact, context)]
    first_relevant = next((i + 1 for i, flag in enumerate(relevant_flags) if flag), None)
    return {
        "context_relevance": round(relevance, 2),
        "context_recall": round(len(covered) / len(required_facts), 2),
        "missing_facts": [f for f in required_facts if f not in covered],
        "first_relevant_position": first_relevant,
        "redundancy": round(redundancy(chunks), 2),
        "words": len(context.split()),
    }

if __name__ == "__main__":
    question = "Can I return a phone after 20 days and how will I get my money?"
    chunks = [
        "Shipping takes 3 to 5 business days within India.",
        "Our refund policy allows returns within 30 days of delivery.",
        "Returns are accepted within 30 days of delivery under our refund policy.",
        "Gift cards cannot be exchanged for cash.",
    ]
    relevant_flags = [False, True, True, False]
    required_facts = ["returns within 30 days", "refund to original payment method"]

    def supports(fact, context):
        return fact.lower() in context.lower()

    print(evaluate_context(chunks, relevant_flags, required_facts, supports))
```

Half the chunks are relevant. One of two required facts is present so context recall is 0.5 and the missing fact is the refund method. The first relevant chunk is in position 2 behind a shipping chunk. One chunk in four is a near duplicate.

### 7.2 Code explanation

- relevant_flags would come from qrels or from an LLM judge that reads each chunk with the question.
- required_facts are the facts a correct answer needs. supports checks each against the whole context to compute context recall.
- missing_facts tells you exactly what to look for in the index or in the trimming step.
- first_relevant_position shows ordering problems that relevance alone would hide.
- redundancy uses TF-IDF similarity to count chunks that repeat an earlier chunk.

### 7.3 Best coding practices

- Evaluate the context exactly as sent to the model after every assembly step.
- Deduplicate before trimming to top k so duplicates do not push out unique chunks.
- Keep required facts per test question so recall is measured consistently.
- Log context size in tokens to watch cost and long context effects.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas provides context precision context recall and related metrics using an LLM judge.
- DeepEval provides contextual relevancy contextual precision and contextual recall metrics.
- TruLens includes a context relevance feedback function in its RAG triad.
- scikit-learn TF-IDF or sentence-transformers embeddings can detect near duplicate chunks.

### 8.2 Frameworks

RAG frameworks such as LangChain and LlamaIndex from the RAG and Vector Search course expose the assembly steps (retrievers rerankers and node postprocessors) that this evaluation checks.

### 8.3 Tools

Rerankers such as cross encoder models reorder chunks by relevance. Deduplication by similarity and maximal marginal relevance search reduce repeated content before it reaches the prompt.

### 8.4 When to use each

Use Retrieval Evaluation to judge the search step against labels. Use Context Evaluation to judge the final prompt context after assembly. Use Context Utilization next to judge whether the model actually used that context well.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It isolates assembly problems from retrieval and generation problems.
- It tells you exactly which fact was missing from the context.
- Redundancy and size checks directly reduce token cost.

### 9.2 Drawbacks

- Recall needs reference answers or required fact lists which take effort to write.
- LLM judged relevance adds cost and some noise.
- Semantic redundancy needs similarity tooling not just exact matching.

### 9.3 Trade-offs

A bigger context raises recall but lowers relevance adds cost and risks the lost in the middle effect. A smaller one is cheap and focused but may miss a needed fact. Context evaluation shows where the balance is for your data.

### 9.4 Common mistakes

- Checking only individual retrieved documents and never the final assembled block.
- Trimming to top k before removing duplicates.
- Missing semantic redundancy that exact matching cannot catch.
- Assuming a bigger context window removes the need for a focused context.

---

## 10. Best Practices

### 10.1 Industry standards

RAG evaluation commonly splits into a retrieval or context part and a generation part. The TruLens RAG triad uses context relevance groundedness and answer relevance. Ragas and DeepEval report context precision and recall alongside faithfulness and answer relevance.

### 10.2 Optimization techniques

Deduplicate near identical chunks rerank before trimming place the strongest chunks first and set a token budget based on measured recall rather than a guess.

### 10.3 Performance recommendations

Track context relevance recall redundancy and size per pipeline version on one dashboard so a change in one is not hidden by another.

---

## 11. Real Company Usage

### 11.1 Ragas

Ragas is an open source library whose context precision and context recall metrics are widely used to score retrieved context with an LLM judge.

### 11.2 TruLens RAG triad

TruLens describes RAG quality with three checks: context relevance groundedness and answer relevance. Context relevance is the context evaluation part of that triad.

### 11.3 Lost in the Middle

The 2023 research paper "Lost in the Middle: How Language Models Use Long Contexts" showed that position inside the context affects whether models use a fact. This is why ordering is part of context evaluation.

### 11.4 Production architecture

A typical setup logs the exact context sent to the model. It runs cheap redundancy and size checks on all traffic and LLM judged relevance and recall on an evaluation set and a sample. Results are reported per pipeline version next to retrieval and generation metrics.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a context quality report for a RAG bot.

### 12.2 Step-by-step implementation

1. Pick 30 test questions and write the required facts for each.
2. Log the final context your pipeline sends to the model for each question.
3. Run evaluate_context from section 7.1 with an LLM judge for relevance and supports.
4. List questions with low recall or high redundancy and find the cause in retrieval reranking deduplication or trimming.
5. Apply one fix and compare the report before and after.

### 12.3 Production-ready approach

A production version logs every final context runs cheap checks on all of them and judged checks on a sample and alerts when recall or relevance drops after a pipeline change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include duplicates from several versions of the same document a token limit that silently cuts the last chunk chunks joined without separators so the model cannot tell where one source ends and a reranker that is configured but never called.

### 13.2 Debugging techniques

When an answer is weak but retrieval scores are good open the logged context. Check whether the needed fact is present where it sits and how much of the context is repeated or off topic.

### 13.3 Monitoring

Monitor average context size redundancy and the share of requests that hit the token limit on all traffic. Monitor judged relevance and recall on a daily sample.

### 13.4 Logging

Log the exact context block with chunk ids source documents and positions. Mask personal data in logs that are kept for analysis.

### 13.5 Security

Assembled context can mix chunks from sources with different access rights or carry hidden instructions inside a document (indirect prompt injection). Evaluate that every chunk passes the user's access filter and scan context for instruction like text before it reaches the model.

### 13.6 Cost optimization

Removing redundant and irrelevant chunks directly cuts input tokens on every request. Measured recall tells you the smallest context size that still answers questions well.

---

## 14. Summary

### 14.1 Key takeaways

- Context Evaluation checks the final context block the model actually receives.
- Its main metrics are context relevance precision recall redundancy and size.
- Generation can only be as good as the context it was given.

### 14.2 Important points to remember

- Evaluate after every assembly step not just after retrieval.
- Deduplicate before trimming and put the strongest chunks first.
- Write required facts per test question to measure recall.
- The next lesson covers Context Utilization which checks how well the model used the context.

### 14.3 Quick revision

Context Evaluation scores the assembled context for relevance precision recall redundancy and size. It catches problems created between retrieval and generation. The next lesson covers Context Utilization.

