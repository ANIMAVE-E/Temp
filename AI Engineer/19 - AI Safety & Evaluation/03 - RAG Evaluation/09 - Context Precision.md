# Context Precision

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/context-precision

The previous lesson covered answer relevancy whether an answer actually addresses the question. This lesson covers context precision measuring whether the retrieved results themselves are actually useful and well-ranked.

![Retrieved context checked for how much of it is actually relevant giving context precision](../images/context-precision/1785845405018-856556120.png)

*This is exactly what context precision measures: how much of the retrieved context is actually useful not just present.*

---

## 1. Introduction

### 1.1 What is it?

Context precision measures whether the useful chunks in a retrieved list sit near the top. It looks at the ranked chunks the retriever returned for one question. Each chunk is judged useful or not. The score rewards lists where the useful chunks come first and punishes lists where they are buried under noise.

### 1.2 Why does it exist?

Context precision exists because retrieval covered throughout an earlier module can return a mix of relevant and irrelevant results and this metric directly measures that mix.

### 1.3 Why should you learn it?

Context precision helps diagnose whether retrieval quality rather than generation quality is the actual source of a RAG system's problems.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A search result page mixing genuinely useful links with irrelevant ones wastes a user's time. Context precision measures exactly this mix checking how many retrieved results actually turned out to be relevant.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system's final answer seems off but it is unclear whether retrieval or generation caused the problem. Context precision solves this by isolating and measuring retrieval quality specifically separate from the generated answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without context precision it would be hard to tell whether a poor final answer traces back to bad retrieval or bad generation making debugging much harder.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context precision | A measure of what fraction of retrieved results are actually relevant weighted by rank |
| Relevant result | A retrieved item that genuinely helps answer the question |
| Rank weighting | Giving more credit for relevant results appearing earlier in the ranking |

### 3.2 Fundamental principles

Start with plain precision which is relevant results divided by total results retrieved. Context precision builds on it by computing precision at every rank where a relevant chunk appears and then averaging those values.

![Retrieved results ranked checking each as relevant or not showing relevant results high in ranking and irrelevant results mixed in](../images/context-precision/1785796776934-720621171.png)

*This per-result relevance check is exactly the foundation of context precision examining not just what got retrieved but how well it was ranked.*

Written out it is the sum over k from 1 to K of Precision@k times v_k divided by the number of relevant chunks in the top K. Here v_k is 1 if the chunk at rank k is relevant and 0 if not. Precision@k is the share of relevant chunks among the first k. This is the same idea as average precision from the evaluation metrics module applied to one RAG query.

### 3.3 Important components

- The ranked retrieved results covered throughout the retrieval and re-ranking modules.
- A relevance judgment determining which results are actually useful for the question.
- A rank-weighted scoring formula rewarding relevant results that appear earlier.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retrieve a ranked set of chunks for a given question.
> - Judge each chunk as relevant or not using the question and the reference answer.
> - At every rank holding a relevant chunk compute precision so far.
> - Average those values to get the context precision for the question and then average across the test set.

### 4.2 Internal processing

Context precision is calculated from the ranked list and the relevance label of each chunk. The labels are the expensive part.

![Context precision calculated from relevant results retrieved total results retrieved and precision as relevant over total](../images/context-precision/1785796778407-49710117.png)

*This is the basic precision formula familiar from information retrieval applied specifically to a RAG system's retrieved context.*

> 💡 **How relevance is judged**
> 
> RAGAS offers more than one way to label each chunk. With a reference answer an LLM judge asks whether the chunk was useful in arriving at that reference. Without a reference it compares the chunk with the generated response instead. A non LLM variant compares retrieved chunks with a list of known reference chunks using string similarity.

### 4.3 Data flow

A relevant result ranked first produces a higher context precision score. A relevant result ranked last produces a lower context precision score.

![A relevant result ranked first producing higher context precision score and a relevant result ranked last producing lower context precision score](../images/context-precision/1785796779953-916330381.png)

*This rank sensitivity is exactly why context precision rewards not just finding relevant results but finding and ranking them well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Re-ranking covered in an earlier module directly improves context precision scores since it specifically works to move the most relevant results higher.

![Re-ranking covered in an earlier module directly improving context precision scores](../images/context-precision/1785796781399-919315940.png)

*This direct connection confirms exactly why re-ranking covered in an earlier module is such a high-value addition to a RAG pipeline measurably improving this specific metric.*

### 5.2 Component interaction

- Context precision directly measures the effectiveness of retrieval and re-ranking both covered in earlier modules.
- It complements faithfulness and answer relevancy covered in the previous two lessons that focus on the generated answer instead.
- Context recall covered in the next lesson measures a related but distinct property of retrieval completeness.

### 5.3 Scalability considerations

Judging relevance costs one LLM call per chunk. Ten chunks for each of 500 test questions is 5,000 judge calls per run. Use a small model as the judge and cache verdicts keyed by question and chunk text so only new chunks are judged after a change.

### 5.4 Where it fits in production

Context precision fits into every production RAG system's evaluation pipeline as a key diagnostic for retrieval quality specifically.

---

## 6. Examples

### 6.1 Beginner example

Five chunks come back for a question. Chunks 1 and 3 are relevant. Compute the score by hand.

| Rank | Relevant? | Precision@k | Counted? |
|---|---|---|---|
| 1 | Yes | 1/1 = 1.00 | Yes |
| 2 | No | 1/2 = 0.50 | No |
| 3 | Yes | 2/3 = 0.67 | Yes |
| 4 | No | 2/4 = 0.50 | No |
| 5 | No | 2/5 = 0.40 | No |

Average the counted values. (1.00 + 0.67) / 2 gives about 0.83. Plain precision for the same list is only 2/5 = 0.40.

### 6.2 Intermediate example

Take the same five chunks and reorder them with a cross encoder re-ranker from the re-ranking module. If both relevant chunks move to ranks 1 and 2 the score becomes 1.00 while plain precision stays 0.40. That gap is exactly what context precision is designed to show. The code in section 7 reproduces these numbers.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> RAGAS ships context precision in reference based and reference free and non LLM forms. TruLens measures context relevance as part of its RAG triad. Teams run these on a fixed test set before and after retriever or re-ranker changes and treat a drop as a retrieval regression even if answers still look fine.

---

## 7. Code Implementation

### 7.1 Complete implementation

The scoring part runs as is. It takes the 0 and 1 relevance labels in rank order and compares plain precision with context precision for three rankings.

```python
def context_precision(relevance):
    hits, total = 0, 0.0
    for k, is_relevant in enumerate(relevance, start=1):
        if is_relevant:
            hits += 1
            total += hits / k
    return total / hits if hits else 0.0


def plain_precision(relevance):
    return sum(relevance) / len(relevance)


rankings = {
    "relevant first": [1, 0, 1, 0, 0],
    "relevant last": [0, 0, 1, 0, 1],
    "after re-ranking": [1, 1, 0, 0, 0],
}

for name, relevance in rankings.items():
    print(f"{name:<17} plain={plain_precision(relevance):.2f} "
          f"context_precision={context_precision(relevance):.2f}")
```

Running it prints:

```text
relevant first    plain=0.40 context_precision=0.83
relevant last     plain=0.40 context_precision=0.37
after re-ranking  plain=0.40 context_precision=1.00
```

All three lists have two relevant chunks out of five so plain precision is always 0.40. Context precision separates them clearly. The labels come from an LLM judge like this one which needs an OPENAI_API_KEY.

```python
from openai import OpenAI
from pydantic import BaseModel


class Verdict(BaseModel):
    reason: str
    useful: bool


client = OpenAI()


def judge_chunk(question, reference_answer, chunk):
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=(
            "Decide whether the context was useful in arriving at the reference answer "
            "for the question. Give a one line reason first."
        ),
        input=f"Question: {question}\nReference answer: {reference_answer}\nContext: {chunk}",
        text_format=Verdict,
    )
    return response.output_parsed.useful


def judge_ranking(question, reference_answer, ranked_chunks):
    return [int(judge_chunk(question, reference_answer, c)) for c in ranked_chunks]
```

### 7.2 Code explanation

- context_precision walks the ranked list once. At each relevant rank it adds the precision so far.
- Dividing by the number of relevant chunks gives the average of those precision values. A list with no relevant chunk scores 0.
- judge_chunk asks for a reason before the verdict. Writing the reason first tends to make LLM judges more consistent.
- The pydantic Verdict model returns a real boolean so no fragile parsing of yes or no text is needed.

### 7.3 Best coding practices

- Use consistent relevance judgment criteria across evaluation runs for comparable scores over time.
- Track context precision alongside answer-focused metrics like faithfulness and answer relevancy.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- RAGAS provides LLMContextPrecisionWithReference and LLMContextPrecisionWithoutReference and NonLLMContextPrecisionWithReference.
- TruLens provides context relevance as part of its RAG triad.
- DeepEval provides ContextualPrecisionMetric which also rewards relevant chunks ranked higher.

### 8.2 Frameworks

Most RAG evaluation frameworks include context precision as a standard retrieval-focused metric.

### 8.3 Tools

Automated evaluation pipelines can measure context precision continuously alongside other RAG-specific metrics.

### 8.4 When to use each

Measure context precision whenever diagnosing whether retrieval quality specifically is a source of RAG system problems.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Isolates retrieval quality from generation quality aiding diagnosis.
- Rewards both finding relevant results and ranking them well matching real user experience.

### 9.2 Drawbacks

- Relevance judgments themselves rely on a language model that can occasionally misjudge.
- Does not capture whether retrieval found everything needed only whether what it found is relevant.

### 9.3 Trade-offs

Context precision adds evaluation cost but provides essential visibility into retrieval quality specifically separate from generation.

### 9.4 Common mistakes

- Only measuring answer-level metrics like faithfulness missing retrieval-specific issues context precision would catch.
- Not accounting for rank position treating a relevant result buried at the bottom the same as one ranked first.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice measures context precision alongside context recall covered in the next lesson for a complete picture of retrieval quality.

### 10.2 Optimization techniques

Use context precision specifically to evaluate whether re-ranking covered in an earlier module is actually improving result ordering.

### 10.3 Performance recommendations

Track context precision over time using drops as an early signal to investigate retrieval or re-ranking changes.

---

## 11. Real Company Usage

### 11.1 RAGAS

The open source RAGAS library popularised context precision as a standard RAG metric and documents its rank weighted formula publicly.

### 11.2 TREC and search engines

Rank aware precision metrics such as mean average precision have been used for decades in TREC evaluations of search systems. Context precision applies the same idea to RAG retrieval.

### 11.3 Confident AI (DeepEval)

DeepEval ships ContextualPrecisionMetric so teams can run rank aware retrieval checks as tests in CI.

### 11.4 Production architecture

A typical setup runs context precision and context recall on a fixed test set whenever the chunker or embedding model or re-ranker changes. Context precision is logged per query so the worst queries can be inspected one by one.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a context precision evaluator and measure how it changes with and without re-ranking applied.

### 12.2 Step-by-step implementation

1. Retrieve results for a set of test questions using semantic search.
2. Measure context precision on this raw retrieval order.
3. Apply re-ranking covered in an earlier module to the same results.
4. Measure context precision again and compare the improvement.

### 12.3 Production-ready approach

A production-ready approach tracks context precision continuously using it specifically to validate retrieval and re-ranking changes before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not accounting for rank position in scoring treating a relevant result at any position the same as one ranked first.

### 13.2 Debugging techniques

If a RAG system's answers seem poor despite good faithfulness check context precision to see if retrieval itself is the actual bottleneck.

### 13.3 Monitoring

Monitor context precision continuously watching for drops that signal retrieval or re-ranking regressions.

### 13.4 Logging

Log per-result relevance judgments making it easier to debug specific retrieval quality issues.

### 13.5 Security

Ensure relevance judgment does not require exposing sensitive content beyond what evaluation genuinely needs.

### 13.6 Cost optimization

Sample context precision checks across a representative subset of queries rather than evaluating every single production request.

---

## 14. Summary

### 14.1 Key takeaways

- Context precision measures what fraction of retrieved results are relevant weighted by rank.
- It isolates retrieval quality specifically separate from generation quality.
- Re-ranking covered in an earlier module directly improves this metric.

### 14.2 Important points to remember

- Use context precision to diagnose whether retrieval is the source of RAG system problems.
- Track it alongside answer-level metrics for a complete quality picture.
- The next lesson covers context recall whether retrieval found everything it needed to.

### 14.3 Quick revision

Context precision measures what fraction of retrieved results are actually relevant weighted by rank position isolating retrieval quality from generation quality. The next lesson covers context recall exploring a related question of whether retrieval actually found everything it needed to answer the question.

