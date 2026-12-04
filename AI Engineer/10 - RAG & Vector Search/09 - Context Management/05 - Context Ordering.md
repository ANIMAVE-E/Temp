# Context Ordering

*AI Engineer › RAG & Vector Search › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/context-ordering

The previous lesson covered context filtering removing irrelevant content before it uses budget. This lesson covers context ordering arranging whatever content survives filtering into the order most likely to get the model's attention.

![Retrieved chunks arranged in an order that helps the model use them with the most relevant placed strategically](../images/context-ordering/1785845087734-4063288.png)

*This is exactly what context ordering does: it arranges retrieved chunks so the model can make the best use of them.*

---

## 1. Introduction

### 1.1 What is it?

Context ordering decides the sequence in which the filtered chunks appear in the prompt and where the question and instructions sit around them. The same five chunks can give better or worse answers depending only on their order.

### 1.2 Why does it exist?

It exists because models do not read every position equally well. The lost in the middle problem showed that facts at the start and end of a long context are used more reliably than facts in the middle. Ordering also matters for meaning. Two chunks from the same policy read better in their original order than split apart by an unrelated FAQ.

### 1.3 Why should you learn it?

Ordering is free to change and easy to test. The lost in the middle lesson at the end of the Re-Ranking module explained the problem. This lesson turns it into concrete strategies you can choose between and measure.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Placing the most important point first and restating the key takeaway at the end of a presentation helps an audience remember both even if some middle details get forgotten. Context ordering applies this same idea to retrieved content.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system's truly best retrieved result happens to land in the middle of the assembled context where the model pays less attention. Context ordering solves this by deliberately placing the strongest results at the start or end.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without deliberate context ordering even a perfectly filtered highly relevant set of results could still underperform simply due to poor placement within the final context.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context ordering | Choosing the sequence of chunks and the placement of the question and instructions in the prompt |
| Relevance first | Highest scoring chunk first and the rest in descending score order |
| Sandwich ordering | Best chunk first second best last and the weakest in the middle. LangChain and LlamaIndex call this LongContextReorder |
| Logical grouping | Keeping chunks from the same source together in their original reading order |
| Query at the end | Placing the user question after all the context which long context guides from Anthropic and Google recommend |

### 3.2 Fundamental principles

Filtered chunks sorted by relevance are rearranged by a chosen strategy so the strongest content sits where the model uses it best.

![Filtered candidates by relevance being reordered for attention placing most relevant content at start and end](../images/context-ordering/1785792956169-916604544.png)

*This reordering is exactly the practical technique that turns awareness of model attention patterns into a concrete improvement.*

### 3.3 Important components

- The filtered chunk set from the previous lesson with relevance scores and source positions.
- An ordering strategy such as relevance first sandwich or grouped by source.
- A prompt layout that decides where the instructions and the question go relative to the chunks. Prompt construction later in this module builds on this.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from the filtered chunks with their scores source ids and positions inside their source document.
> - Pick a strategy. Use relevance first for short contexts sandwich for long lists of independent chunks and grouped by source when chunks from the same document should read in order.
> - Rearrange the chunks and number them so the model can cite them.
> - Place the question after the context and repeat key instructions after the context when it is long.

### 4.2 Internal processing

Relevance first is the simplest and works well when there are only a few chunks. Sandwich ordering protects the top two chunks in long contexts. Grouped by source keeps the story of a document intact which helps with step by step procedures and policies that span several chunks.

![Ordering strategies including relevance-first best result at the very top sandwich best results at both ends and logical grouping related content kept together](../images/context-ordering/1785792957773-744765992.png)

*Choosing between these strategies depends on the specific application and how the language model in use tends to behave with long context.*

### 4.3 Data flow

The lost in the middle problem from the previous module is the main reason for sandwich ordering. It also explains why many guides put the question after the documents so the model reads the question last just before it answers.

![The lost in the middle problem covered in an earlier module being directly addressed by context ordering](../images/context-ordering/1785792959170-761369299.png)

*This direct connection confirms context ordering as the practical applied solution to the theoretical problem covered earlier.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Unordered context risks key facts landing in weak attention positions. Ordered context ensures key facts land in strong attention positions.

![Unordered context risking key facts landing in weak positions and ordered context ensuring key facts land in strong positions](../images/context-ordering/1785792960660-89390685.png)

*This is exactly the practical outcome that makes context ordering worth the small extra effort in a RAG pipeline.*

### 5.2 Component interaction

- Context ordering is the practical fix for the lost in the middle problem covered at the end of the previous module.
- It works on the output of context filtering covered in the previous lesson.
- Context deduplication covered in the next lesson removes repeated chunks so they do not take up the strong start and end positions twice.

### 5.3 Scalability considerations

Ordering is a lightweight rearrangement of an already-small candidate set adding negligible overhead while improving effective context quality.

### 5.4 Where it fits in production

Context ordering fits into every production RAG pipeline as a near-free improvement applied right before final prompt assembly.

---

## 6. Examples

### 6.1 Beginner example

Take five chunks A to E with relevance scores. Chunks A and C come from the same refund policy with C appearing before A in the original document. The code in section 7 prints the order each strategy produces so you can compare them side by side.

### 6.2 Intermediate example

Ordering also covers the layout around the chunks. The function below numbers each document wraps it in tags with its source and puts the question after the documents with the instruction repeated at the end.

```python
def build_prompt(ordered_chunks, question):
    docs = "\n".join(
        f'<document index="{i}" source="{c["source"]}">\n{c["text"]}\n</document>'
        for i, c in enumerate(ordered_chunks, start=1)
    )
    return (
        "Answer the question using only the documents below. Cite document numbers.\n\n"
        f"<documents>\n{docs}\n</documents>\n\n"
        f"Question: {question}\n"
        "Answer using only the documents above and cite document numbers."
    )


ordered = [
    {"source": "refund-policy", "text": "Damaged items are refunded after photo proof is uploaded within 48 hours."},
    {"source": "refund-policy", "text": "Refunds reach the original payment method within 7 working days."},
]
print(build_prompt(ordered, "How long does a refund for a damaged item take?"))
```

Output:

```text
Answer the question using only the documents below. Cite document numbers.

<documents>
<document index="1" source="refund-policy">
Damaged items are refunded after photo proof is uploaded within 48 hours.
</document>
<document index="2" source="refund-policy">
Refunds reach the original payment method within 7 working days.
</document>
</documents>

Question: How long does a refund for a damaged item take?
Answer using only the documents above and cite document numbers.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's GPT-4.1 prompting guide reports that for long context it works better to place instructions both before and after the provided context than only above or below. Anthropic's long context tips recommend putting long documents at the top and the query at the end. Many production RAG prompts combine both ideas with relevance first or sandwich ordering of the chunks.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here are three ordering strategies on the same five chunks.

```python
def relevance_first(chunks):
    return sorted(chunks, key=lambda c: c["score"], reverse=True)


def sandwich(chunks):
    ranked = relevance_first(chunks)
    front, back = [], []
    for i, chunk in enumerate(ranked):
        if i % 2 == 0:
            front.append(chunk)
        else:
            back.insert(0, chunk)
    return front + back


def grouped_by_source(chunks):
    best = {}
    for c in chunks:
        best[c["source"]] = max(best.get(c["source"], 0), c["score"])
    return sorted(chunks, key=lambda c: (-best[c["source"]], c["position"]))


chunks = [
    {"id": "A", "source": "refund-policy", "position": 2, "score": 0.91},
    {"id": "B", "source": "cod-faq", "position": 1, "score": 0.74},
    {"id": "C", "source": "refund-policy", "position": 1, "score": 0.69},
    {"id": "D", "source": "shipping-faq", "position": 4, "score": 0.58},
    {"id": "E", "source": "cod-faq", "position": 3, "score": 0.52},
]

for name, strategy in [("relevance first", relevance_first), ("sandwich", sandwich), ("grouped by source", grouped_by_source)]:
    print(f"{name:18s}", " ".join(c["id"] for c in strategy(chunks)))
```

Output:

```text
relevance first    A B C D E
sandwich           A C E D B
grouped by source  C A B E D
```

### 7.2 Code explanation

- relevance_first simply sorts by score so A the best chunk comes first.
- sandwich puts ranks 1 3 5 at the front and ranks 4 2 at the back in reverse. A (best) is first and B (second best) is last while E the weakest sits in the middle. A naive version that alternates taking from the front and back of the ranked list does not do this because it puts the weakest chunk second.
- grouped_by_source orders sources by their best score and keeps each source's chunks in reading order. So C comes before A because C appears first in the refund policy.

### 7.3 Best coding practices

- Test different ordering strategies empirically since the ideal approach can vary by model and application.
- Preserve logical grouping where content genuinely relates together rather than reordering purely by score.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain LongContextReorder document transformer for sandwich ordering.
- LlamaIndex LongContextReorder node postprocessor which does the same inside query engines.

### 8.2 Frameworks

Most frameworks pass documents to the prompt in retrieval order by default. Add a reorder step explicitly when you want a different strategy.

### 8.3 Tools

Evaluation tools can help measure whether a specific ordering strategy actually improves answer accuracy for a given model.

### 8.4 When to use each

Use relevance first when you pass five or fewer short chunks. Use sandwich ordering for long lists of independent chunks. Use grouped by source for procedures policies and legal text where reading order matters. Always test with your own model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Improves how well a language model actually uses the strongest retrieved content.
- Nearly free to implement requiring only a reordering step with no added compute cost.

### 9.2 Drawbacks

- The ideal ordering strategy can vary between different language models.
- Reordering alone cannot fully compensate for an excessively long or poorly filtered context.

### 9.3 Trade-offs

Context ordering costs almost nothing to implement making its potential accuracy improvement essentially free compared to other mitigation strategies.

### 9.4 Common mistakes

- Assuming a single ordering strategy works equally well for every language model without testing.
- Ignoring logical grouping in favor of pure relevance-based reordering breaking up naturally related content.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice places the most relevant retrieved content near the start of the final context passed to a language model.

### 10.2 Optimization techniques

Combine sandwich ordering with logical grouping where content is naturally related avoiding unnecessary fragmentation.

### 10.3 Performance recommendations

Test different ordering strategies empirically against real evaluation questions for the specific language model in use.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's GPT-4.1 prompting guide advises placing instructions at both the beginning and the end of long provided context.

### 11.2 Anthropic

Anthropic's long context prompting tips recommend placing long documents near the top of the prompt with the query at the end and wrapping each document in tags with its source.

### 11.3 Google

Google's Gemini long context documentation recommends putting the query at the end of the prompt after the other context.

### 11.4 LangChain

LangChain provides LongContextReorder which places the most relevant documents at the start and end of the list.

### 11.5 LlamaIndex

LlamaIndex provides a LongContextReorder node postprocessor with the same behaviour for its retrieval pipelines.

### 11.6 Stanford research

The 2023 Lost in the Middle paper from Stanford and UC Berkeley measured the U-shaped accuracy curve that motivates these ordering strategies.

### 11.7 Production architecture

A typical production RAG system applies a tested ordering strategy right before final prompt construction maximizing the model's use of key retrieved content.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Test how different context ordering strategies affect answer accuracy for a set of test questions.

### 12.2 Step-by-step implementation

1. Retrieve and filter a set of candidates for a batch of test questions.
2. Test relevance-first ordering sandwich ordering and unordered as baselines.
3. Measure answer accuracy for each ordering strategy across the test set.
4. Identify which strategy performs best for the specific language model being used.

### 12.3 Production-ready approach

A production-ready approach adopts the empirically best-performing ordering strategy and continues monitoring it as the underlying language model changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a reorder function that alternates best and worst results instead of building a true sandwich. Always print the output order on a small example. Another is reordering chunks of one document so a procedure reads step 3 before step 1.

### 13.2 Debugging techniques

If answers seem to miss key retrieved facts check where that content landed in the final context order.

### 13.3 Monitoring

Monitor answer accuracy against context length and ordering strategy together watching for opportunities to improve.

### 13.4 Logging

Log the final context order used for each request making it easier to debug cases where key information gets missed.

### 13.5 Security

Ensure reordering never interferes with access control filtering already applied earlier in the pipeline.

### 13.6 Cost optimization

Context ordering adds essentially no additional compute cost making it one of the highest value-per-effort optimizations in a RAG pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Context ordering arranges final content to maximize how well a language model uses it.
- It directly addresses the lost in the middle problem covered in an earlier module.
- Sandwich ordering placing strong results at both ends is a common effective strategy.

### 14.2 Important points to remember

- Test ordering strategies empirically for the specific language model being used.
- Preserve logical grouping where content is naturally related.
- The next lesson covers context deduplication removing repeated information across sources.

### 14.3 Quick revision

Context ordering arranges the filtered chunks and the question so the model uses the strongest content. Relevance first suits short contexts. Sandwich ordering protects the top results in long contexts and grouping by source keeps documents readable. Put the question after the context. The next lesson covers context deduplication which removes repeated information across sources.

