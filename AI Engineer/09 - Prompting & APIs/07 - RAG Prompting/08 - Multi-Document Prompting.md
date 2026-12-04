# Multi-Document Prompting

*AI Engineer › Prompting & APIs › RAG Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/multi-document-prompting

The previous lesson on context compression showed how to shrink retrieved text so that it fits the context window. This lesson covers multi-document prompting. It is the skill of structuring one prompt around several retrieved documents at once when those documents may repeat each other or even disagree.

![Document A and document B combined and reconciled in one prompt resulting in a coherent answer drawing from both sources](../images/multi-document-prompting/1785883804722-178558406.png)

*This is exactly what multi-document prompting handles: combining and reconciling several retrieved documents into one coherent well-grounded answer.*

---

## 1. Introduction

### 1.1 What is it?

Multi-document prompting means placing several retrieved documents in one prompt so that each one is clearly separated and labelled. The prompt also tells the model exactly what to do when the documents repeat the same fact or contradict each other.

A document here is any retrieved unit of text. It can be a whole PDF page or a 300 token chunk from a vector store. What matters is that the model can tell where one source ends and the next begins and can refer to each one by a stable id.

### 1.2 Why does it exist?

Real questions rarely live in one place. Ask a company assistant "How many leaves do I get and can I carry them forward?" and the answer may sit in the HR policy PDF and a newer circular and an FAQ page. Retrieval usually returns the top 5 to 10 chunks for this reason. If you simply paste all of them one after another the model cannot see where one source stops. It may merge two different rules into one or quietly trust the wrong one.

### 1.3 Why should you learn it?

Most production RAG systems send several chunks per query. So multi-document prompting is not an edge case. It decides whether your bot gives one clean answer with the right source or a long repetitive reply that mixes an old policy with a new one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A researcher comparing several sources on the same topic has to actively notice where they agree where they overlap and where they contradict each other before writing a coherent summary. Multi-document prompting asks a model to do that same reconciliation work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance support bot retrieved three chunks for the question "What is the claim filing deadline?". Two chunks came from the 2023 policy and said 15 days. One came from the 2025 policy and said 30 days. With no labels and no rules the bot answered "15 days" because that number appeared twice. Labelling each chunk with its source and date and adding a rule to prefer the newer document fixed the answer and let the bot mention the change.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Retrieval prompting covered earlier in this module assumed a simpler case of grounding on retrieved context generally. Multi-document prompting addresses the specific complexity of combining several distinct sources well.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-document prompting | Structuring a prompt around several distinct retrieved documents |
| Document delimiter | Markup such as XML style tags that marks where each document starts and ends |
| Document metadata | Fields such as id source title and date attached to each document |
| Overlap | Two or more documents stating the same fact |
| Conflict | Two or more documents stating different values for the same fact |
| Reconciliation | Resolving overlap or conflict between multiple source documents |
| Source attribution | Tracking which specific document supports which part of an answer |

### 3.2 Fundamental principles

Single document prompting has one clear source and is simple to ground. Multi-document prompting has several sources that may overlap or conflict. Three principles handle that extra complexity.

- Separate clearly. Each document sits inside its own delimiter with an id so the model never blends two sources by accident.
- Carry metadata. A source name and a date give the model a fair basis to choose between conflicting documents instead of counting how often a number appears.
- State the rules. The prompt says what to do with repeats and with conflicts and what to do when no document answers the question.

![Single document prompting having one clear source simple to ground compared with multi-document prompting having several sources that may overlap or conflict](../images/multi-document-prompting/1785883806928-819201707.png)

*This comparison shows exactly why multi-document prompting needs more deliberate structure and instruction than grounding on a single source.*

### 3.3 Important components

- Clear labelling that marks each document distinctly with an id and useful metadata.
- A consistent format for all documents. XML style tags are a common and reliable choice.
- Explicit reconciliation instructions telling the model how to handle overlap or conflict.
- Placement. Put the long document block first and the question and instructions after it.
- Source attribution, covered in the last lesson of this module, so every claim points back to a document id.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retrieve multiple relevant documents.
> - Label each document clearly in the prompt.
> - Instruct the model to reconcile overlaps or conflicts.
> - A coherent answer gets synthesized from multiple sources.

### 4.2 Internal processing

Inside the model there is no special multi-document mode. All documents become one long token sequence and attention can link any token to any other. Labels and tags give the model anchors. When it writes "[2]" or "the 2025 policy" it can attend back to that exact block. Without labels the boundaries vanish and sentences from different sources look like one continuous text.

Position also matters. The paper "Lost in the Middle" by Liu and others (2023) found that many models use information at the start and end of a long context better than information buried in the middle. So the order of documents is part of the prompt design and not an accident of retrieval.

![Retrieving multiple relevant documents labeling each clearly instructing the model to reconcile overlaps or conflicts coherent answer synthesized from multiple sources](../images/multi-document-prompting/1785883808572-430036494.png)

*This flow is exactly the practical process behind handling several retrieved documents cleanly rather than confusing the model with an unstructured pile of context.*

### 4.3 Data flow

Data moves through four stages. The retriever returns ranked chunks with scores. A cleaning step removes near duplicates and attaches metadata. A formatter wraps each chunk in tags and orders them. Finally the prompt builder adds the rules and the question. The model returns an answer with document ids that you can map back to sources.

Each stage meets a specific challenge. Chunks can overlap in content. Chunks can directly conflict. And the system must keep track of which source says what all the way to the final answer.

![Challenges specific to multi-document prompting including documents that overlap in content documents that directly conflict and keeping track of which source says what](../images/multi-document-prompting/1785883810321-771127877.png)

*Recognizing these specific challenges is exactly what points toward the right structuring and instruction choices for a multi-document prompt.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A RAG system retrieving multiple relevant documents labels and structures them clearly in the prompt. The model reconciles overlaps and conflicts explicitly and the synthesized answer reflects all relevant sources coherently.

![A RAG system retrieving multiple relevant documents documents labeled and structured in the prompt model reconciling overlaps and conflicts explicitly synthesized answer reflecting all sources coherently](../images/multi-document-prompting/1785883811982-657385351.png)

*This end-to-end view is exactly how multi-document prompting fits into a real RAG system that retrieves more than one relevant document per query.*

### 5.2 Component interaction

- The next lesson covers answer synthesis prompting combining multiple pieces into one coherent answer.
- This connects directly to retrieval prompting and grounding techniques both covered earlier in this module applied here to the multi-source case specifically.
- It also connects to source attribution covered later in this module as the technique for tracking exactly which document supports which claim.

### 5.3 Scalability considerations

Every extra document costs input tokens on every request. Ten chunks of 400 tokens add 4,000 tokens per query. That is why the context compression and deduplication steps from earlier lessons matter most in the multi-document case. Retrieve generously and then keep only the distinct and relevant chunks.

### 5.4 Where it fits in production

Most production RAG systems retrieve and combine several documents per query making multi-document prompting a standard essential part of the pipeline.

---

## 6. Examples

### 6.1 Beginner example

Label two retrieved documents as "Document 1" and "Document 2" and ask the model to use both. The two documents here do not conflict. They cover different days so the answer needs both.

```python
docs = [
    "Our office opens at 9 AM on weekdays.",
    "On Saturdays the office opens at 10 AM.",
]

context = "\n\n".join(f"Document {i}:\n{text}" for i, text in enumerate(docs, start=1))
prompt = f"{context}\n\nUsing both documents answer: When does the office open?"
print(prompt)
```

```text
Document 1:
Our office opens at 9 AM on weekdays.

Document 2:
On Saturdays the office opens at 10 AM.

Using both documents answer: When does the office open?
```

### 6.2 Intermediate example

Clean the retrieved set before formatting it. The code below drops near duplicate chunks and then orders the rest so the strongest chunks sit at the start and the end of the context where models attend best.

```python
from difflib import SequenceMatcher


def drop_near_duplicates(chunks, threshold=0.9):
    kept = []
    for chunk in chunks:
        if all(SequenceMatcher(None, chunk["text"], k["text"]).ratio() < threshold for k in kept):
            kept.append(chunk)
    return kept


def order_for_long_context(chunks):
    ranked = sorted(chunks, key=lambda c: c["score"], reverse=True)
    front, back = [], []
    for i, chunk in enumerate(ranked):
        (front if i % 2 == 0 else back).append(chunk)
    return front + back[::-1]


chunks = [
    {"id": "A", "score": 0.91, "text": "The UPI daily limit is 1 lakh rupees for most banks."},
    {"id": "B", "score": 0.90, "text": "The UPI daily limit is 1 lakh rupees for most banks!"},
    {"id": "C", "score": 0.72, "text": "Some banks allow 2 lakh rupees for specific categories."},
    {"id": "D", "score": 0.65, "text": "UPI Lite payments have a separate smaller limit."},
    {"id": "E", "score": 0.80, "text": "New users may get a lower limit for the first 24 hours."},
]

unique = drop_near_duplicates(chunks)
print("after dedup:", [c["id"] for c in unique])
print("final order:", [c["id"] for c in order_for_long_context(unique)])
```

```text
after dedup: ['A', 'C', 'D', 'E']
final order: ['A', 'C', 'D', 'E']
```

Chunk B is almost a copy of A so it is removed. The ranked order is A then E then C then D. Alternating them puts A first and E last. The weakest chunk D ends up in the middle where a lapse in attention costs the least.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A research assistant retrieves several papers on the same topic. It wraps each one in a tag with its title and year and instructs the model to write one summary that notes where the papers agree and states clearly where they disagree with the paper ids for each side.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete multi-document prompt builder. Each document carries an id a source and an updated date. The rules cover repeats and conflicts and citations and missing answers.

```python
from html import escape


def build_multi_document_prompt(question, documents):
    labeled_docs = "\n".join(
        f'<document id="{i}" source="{escape(doc["source"])}" updated="{doc["updated"]}">\n'
        f'{escape(doc["text"])}\n'
        f"</document>"
        for i, doc in enumerate(documents, start=1)
    )
    return (
        "Answer the question using only the documents below.\n"
        "Rules:\n"
        "1. If documents repeat the same fact, state it once.\n"
        "2. If documents conflict, say so and name both document ids.\n"
        "3. When they conflict, prefer the document with the newer updated date and say why.\n"
        "4. Cite the document id in square brackets after every claim, like [2].\n"
        "5. If the documents do not answer the question, say you do not know.\n\n"
        f"<documents>\n{labeled_docs}\n</documents>\n\n"
        f"Question: {question}"
    )


if __name__ == "__main__":
    documents = [
        {"source": "returns-policy-2024.pdf", "updated": "2024-03-01",
         "text": "Product returns are accepted within 30 days of purchase."},
        {"source": "returns-policy-2025.pdf", "updated": "2025-07-15",
         "text": "Returns must be initiated within 45 days of delivery."},
        {"source": "faq.html", "updated": "2025-08-02",
         "text": "Refunds reach the original payment method in 5 to 7 working days."},
    ]
    prompt = build_multi_document_prompt("What is the return window?", documents)
    print(prompt)
```

Running it prints:

```text
Answer the question using only the documents below.
Rules:
1. If documents repeat the same fact, state it once.
2. If documents conflict, say so and name both document ids.
3. When they conflict, prefer the document with the newer updated date and say why.
4. Cite the document id in square brackets after every claim, like [2].
5. If the documents do not answer the question, say you do not know.

<documents>
<document id="1" source="returns-policy-2024.pdf" updated="2024-03-01">
Product returns are accepted within 30 days of purchase.
</document>
<document id="2" source="returns-policy-2025.pdf" updated="2025-07-15">
Returns must be initiated within 45 days of delivery.
</document>
<document id="3" source="faq.html" updated="2025-08-02">
Refunds reach the original payment method in 5 to 7 working days.
</document>
</documents>

Question: What is the return window?
```

### 7.2 Code explanation

- build_multi_document_prompt wraps each document in a document tag with an id source and updated attribute. The escape call stops a stray angle bracket inside a document from breaking the tags.
- The documents block comes first and the question comes last. Anthropic's long context guidance recommends this order for long inputs.
- Rule 3 gives the model a fair tie breaker. Documents 1 and 2 conflict on 30 days versus 45 days so the model should prefer document 2 and mention the change.
- Document 3 is relevant to returns but does not answer the question about the window. Rule 5 and the citation rule stop the model from padding the answer with it.
- The function only builds text. You send the returned string as the user message with whichever model SDK you use.

### 7.3 Best coding practices

- Always label documents distinctly with stable ids that you can map back to sources in your logs.
- Use one consistent format for every document. Do not mix JSON for some and plain text for others.
- Include metadata the model needs to resolve conflicts such as date and source type.
- Explicitly instruct the model on how to handle conflicting information rather than leaving it to guess.
- Escape or strip markup inside documents so a document cannot close your tags early.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LlamaIndex response synthesizers offer modes such as compact and refine and tree_summarize for combining many retrieved nodes into one answer.
- LangChain's create_stuff_documents_chain puts all documents into one prompt. In LangChain 1.x this older chain lives in the langchain_classic package and many teams now build the same prompt by hand as in this lesson.
- Haystack prompt builders use Jinja templates that loop over retrieved documents and format each one with its metadata.

### 8.2 Frameworks

RAG evaluation frameworks such as Ragas measure faithfulness and context use. You can build a small test set of conflicting document pairs and check that the answer flags the conflict.

### 8.3 Tools

Prompt evaluation tools covered in an earlier category module help test multi-document prompts against overlapping and conflicting test cases.

### 8.4 When to use each

Use the simple stuffing approach in this lesson whenever all chosen documents fit comfortably in the context window. Reach for a refine or map then combine approach only when the documents are too many or too long to fit in one call.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Multi-document prompting produces coherent answers drawing on more complete information than a single source alone.
- Explicit reconciliation instructions help the model handle overlap and conflict gracefully rather than confusingly.

### 9.2 Drawbacks

- Including multiple documents increases token usage and cost.
- Genuinely conflicting sources can still produce an ambiguous or unclear final answer even with good instructions.

### 9.3 Trade-offs

Multi-document prompting trades some added complexity and token cost for meaningfully more complete well-reconciled answers.

### 9.4 Common mistakes

- Including multiple documents without clear labels confusing the model about which source says what.
- Not giving explicit instructions for handling conflicting information leaving the model to guess.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice clearly labels every document in a multi-document prompt and gives explicit reconciliation instructions.

### 10.2 Optimization techniques

Retrieve and include only the most relevant distinct documents. Remove near duplicate chunks before formatting. Put the strongest chunks at the start and end of the documents block.

### 10.3 Performance recommendations

Test multi-document prompts specifically against cases with conflicting sources confirming the model handles disagreement transparently.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's prompting documentation for long context recommends wrapping each document in its own document tag with sub tags for the source and the content. It also recommends placing long documents at the top of the prompt above the query and instructions.

### 11.2 OpenAI

OpenAI's prompting guide for the GPT-4.1 models compared formats for passing many documents. It reported that XML style tags and a simple "ID | TITLE | CONTENT" format worked well while JSON performed worse for large document sets.

### 11.3 Perplexity

Perplexity answers questions from several web pages at once and shows numbered sources next to the answer. This is the visible result of labelled multi-document context plus attribution.

### 11.4 Amazon

Amazon Bedrock Knowledge Bases offers a RetrieveAndGenerate API that retrieves several chunks and returns the generated answer together with citations that point to the retrieved references.

### 11.5 Microsoft

Azure OpenAI On Your Data grounds answers on several retrieved documents from your own index and returns citations for the documents it used.

### 11.6 Production architecture

A typical production RAG architecture retrieves 5 to 20 chunks per query. It deduplicates and orders them. Then it wraps each one in tags with metadata and adds reconciliation rules before calling the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small multi-document prompt builder that labels several documents clearly and handles a deliberately conflicting pair of sources.

### 12.2 Step-by-step implementation

1. Prepare two or three retrieved documents on the same topic including one conflicting pair.
2. Build a prompt labeling each document distinctly.
3. Add explicit reconciliation instructions.
4. Test and review how the model handles the conflict.

### 12.3 Production-ready approach

A production-ready approach labels documents clearly gives explicit reconciliation instructions and tests against overlapping and conflicting cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model silently picking one of two conflicting sources without flagging the disagreement. Another is the model trusting the value that appears most often. Three copies of an outdated chunk can outvote one current chunk unless you deduplicate and give dates.

### 13.2 Debugging techniques

When conflicting sources produce an unexpectedly confident answer check whether the reconciliation instruction explicitly requires flagging disagreement.

### 13.3 Monitoring

Monitor how often multi-document answers actually reference multiple sources versus apparently relying on just one signaling whether reconciliation is working.

### 13.4 Logging

Log all retrieved documents alongside the generated answer supporting review of how well the model actually combined them.

### 13.5 Security

Be cautious combining documents from sources with different trust levels since a lower-trust document could otherwise inappropriately influence a high-trust answer.

### 13.6 Cost optimization

Deduplicate near-identical retrieved documents before including them avoiding wasted tokens on redundant content.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-document prompting structures a prompt around several retrieved documents handling overlap and conflict explicitly.
- Clear labeling and reconciliation instructions are essential for a coherent trustworthy answer.
- Most production RAG systems retrieve multiple documents making this a standard practical skill.

### 14.2 Important points to remember

- Always label multiple documents clearly and distinctly.
- Give explicit instructions for handling overlapping or conflicting content.
- The next lesson covers answer synthesis prompting combining multiple pieces into one coherent answer.

### 14.3 Quick revision

Multi-document prompting structures a prompt around several retrieved documents using clear labeling and explicit reconciliation instructions to produce a coherent trustworthy answer. The next lesson covers answer synthesis prompting combining multiple pieces into one coherent answer.

