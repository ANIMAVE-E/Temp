# Contextual Chunking

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/contextual-chunking

The previous lesson covered hierarchical chunking organizing chunks across multiple levels. This lesson covers contextual chunking a technique that adds explanatory context directly into each chunk to make it understandable on its own.

![A raw chunk enriched with surrounding context or a summary before being embedded](../images/contextual-chunking/1785844688343-309286070.png)

*This is exactly what contextual chunking does: it adds extra context to a chunk before embedding it making it more useful on its own.*

---

## 1. Introduction

### 1.1 What is it?

Contextual chunking adds a short piece of context to each chunk before it is embedded and indexed. The context says where the chunk comes from and what it refers to. It can be as simple as the document title and section heading or it can be one or two sentences written by a language model that has read the whole document. Anthropic calls the language model version Contextual Retrieval.

### 1.2 Why does it exist?

Contextual chunking exists because a chunk retrieved on its own can be ambiguous or confusing without knowing what section or document it originally came from.

### 1.3 Why should you learn it?

Contextual chunking fixes a weakness that every other strategy in this module shares. Once a chunk is cut out its pronouns and short references lose their meaning. Anthropic's published tests showed that adding generated context cut failed retrievals by about a third and by about half when BM25 was also run on the contextual text.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A single sentence from the middle of a phone call heard without any context about who is speaking or what the topic is can be confusing on its own. A chunk without context creates this same confusing ambiguous experience for a retrieval system.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices retrieved chunks like It takes 5 days are technically accurate but confusing without knowing what it refers to. Contextual chunking solves this by adding a short explanatory phrase like This section covers refund policy directly into the chunk.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without contextual chunking even a well-chunked well-organized document can produce individual chunks that are ambiguous once separated from their original surroundings.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Contextual chunking | Adding a short context to a chunk before it is embedded and indexed |
| Chunk context | The added title or heading path or generated sentence that says what the chunk is about |
| Self-contained chunk | A chunk that makes sense fully on its own without external context |
| Contextual embeddings | Embeddings computed on the context plus chunk text instead of the chunk alone |
| Contextual BM25 | A keyword index built on the same context plus chunk text |
| Prompt caching | Reusing the processed document across many model calls so generating context for every chunk stays cheap |

### 3.2 Fundamental principles

A chunk read alone like It takes 5 days raises the question of what it refers to since this is ambiguous without any surrounding context.

![A chunk alone saying It takes 5 days raising the question of what it refers to being ambiguous without surrounding context](../images/contextual-chunking/1785787123103-182401415.png)

*This exact ambiguity is the core problem contextual chunking is designed to solve.*

### 3.3 Important components

- The original chunk text produced by any of the chunking strategies covered earlier in this module.
- Added context like a summary or section heading explaining the chunk's origin.
- The final enriched chunk combining both pieces into one self-contained unit.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split a document into chunks using any standard chunking strategy.
> - For each chunk generate or gather a short piece of explanatory context like its section heading.
> - Prepend this context to the beginning of the chunk's text.
> - Embed and store this enriched context-aware chunk instead of the raw isolated version.

### 4.2 Internal processing

A document summary like This section covers refund policy gets prepended to a chunk. The result reads clearly: This section covers refund policy. It takes 5 days.

![A document summary being prepended to a chunk producing a clear combined result explaining what the chunk is about](../images/contextual-chunking/1785787124625-444609564.png)

*This simple prepending is exactly what turns an ambiguous isolated chunk into a clear self-contained one.*

### 4.3 Data flow

A chunk and its generated context flow together into one combined piece of text that then flows into embedding and storage as a single enriched unit.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A simple way to build chunk context uses the document title and heading path that you already have from metadata extraction. A more advanced way sends the whole document and one chunk to a language model and asks for a short context of about 50 to 100 tokens. The same document is sent once per chunk so prompt caching is what makes this affordable.

![A simple approach using the document title or section heading and a more advanced approach using a language model to summarize surrounding context](../images/contextual-chunking/1785787126056-916346873.png)

*Choosing between these approaches is exactly the practical decision to make when implementing contextual chunking for a specific project.*

### 5.2 Component interaction

- Contextual chunking can enhance chunks produced by any strategy covered earlier in this module from fixed to hierarchical.
- It relies on the metadata extraction covered in the Document Ingestion module to supply titles and headings.
- The breadcrumb from hierarchical chunking in the previous lesson is a ready made context string.
- Chunk overlap in the next lesson keeps text from the neighbouring chunk while contextual chunking adds a description of the whole document. They solve different gaps and are often used together.

### 5.3 Scalability considerations

Generating context using a language model adds meaningful compute cost per chunk making simpler approaches like using existing headings more practical at very large scale.

### 5.4 Where it fits in production

Production RAG systems increasingly use contextual chunking especially for content where chunks are likely to be ambiguous when read in isolation.

---

## 6. Examples

### 6.1 Beginner example

Index short chunks from four policy documents twice. Once as plain text and once with the document title and section prepended. Then ask about food delivery refunds.

```python
import re
from rank_bm25 import BM25Okapi

chunks = [
    {"doc": "Credit Card Terms", "section": "Refunds", "text": "Refunds take 7 to 10 days to show on the statement."},
    {"doc": "Food Delivery Terms", "section": "Refunds", "text": "The money reaches your wallet in 2 days."},
    {"doc": "Food Delivery Terms", "section": "Delivery", "text": "Orders arrive in about 30 minutes."},
    {"doc": "Credit Card Terms", "section": "Fees", "text": "Late payment costs Rs 500."},
    {"doc": "Train Booking Terms", "section": "Cancellation", "text": "Tickets can be cancelled up to 4 hours before departure."},
    {"doc": "Mobile Plan Terms", "section": "Data", "text": "Unused data does not carry over to the next month."},
    {"doc": "Train Booking Terms", "section": "Tatkal", "text": "Tatkal bookings open one day before the journey."},
    {"doc": "Mobile Plan Terms", "section": "Roaming", "text": "Roaming within India is free on all plans."},
]

def contextualize(c):
    return f"{c['doc']} > {c['section']}. {c['text']}"

tok = lambda s: re.findall(r"[a-z0-9]+", s.lower())
query = "how long do food delivery refunds take"

for name, texts in [("plain     ", [c["text"] for c in chunks]),
                    ("contextual", [contextualize(c) for c in chunks])]:
    scores = BM25Okapi([tok(t) for t in texts]).get_scores(tok(query))
    best = max(range(len(chunks)), key=lambda i: scores[i])
    print(name, "->", chunks[best]["doc"], "|", chunks[best]["text"])

# Output:
# plain      -> Credit Card Terms | Refunds take 7 to 10 days to show on the statement.
# contextual -> Food Delivery Terms | The money reaches your wallet in 2 days.
```

The right chunk never says refund or food. Plain search picks the credit card chunk because it has the word refunds. With the context prepended the chunk carries Food Delivery Terms and Refunds and search finds it.

### 6.2 Intermediate example

Generate context with a language model. The prompt below follows the one Anthropic published for Contextual Retrieval. The document block is marked for prompt caching so each later chunk from the same document reuses it. This code needs an API key so it is shown without output.

```python
import anthropic

client = anthropic.Anthropic()

CONTEXT_PROMPT = """Here is the chunk we want to situate within the whole document
<chunk>
{chunk}
</chunk>
Please give a short succinct context to situate this chunk within the overall document for the purposes of improving search retrieval of the chunk. Answer only with the succinct context and nothing else."""

def situate_chunk(document, chunk):
    response = client.messages.create(
        model="claude-haiku-4-5",
        max_tokens=150,
        messages=[{
            "role": "user",
            "content": [
                {"type": "text", "text": f"<document>\n{document}\n</document>",
                 "cache_control": {"type": "ephemeral"}},
                {"type": "text", "text": CONTEXT_PROMPT.format(chunk=chunk)},
            ],
        }],
    )
    return response.content[0].text.strip()

with open("annual_report.txt", encoding="utf-8") as f:
    document = f.read()
chunk = "Revenue grew 3 percent over the previous quarter."
context = situate_chunk(document, chunk)
print(context + " " + chunk)
```

For a quarterly report the model might return something like This chunk is from the Q2 report of the company and the previous quarter revenue was Rs 314 crore. The chunk now says which company and which quarter which plain chunking had lost.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic published Contextual Retrieval in September 2024. A language model wrote 50 to 100 tokens of context for every chunk and that context was added before embedding and before BM25 indexing. Across their test sets the top 20 retrieval failure rate fell by 35 percent with contextual embeddings alone and by 49 percent with contextual embeddings plus contextual BM25. Adding a reranker took the reduction to 67 percent. With prompt caching they estimated a one time cost of about 1 US dollar per million document tokens.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete pipeline. It splits each section into sentence chunks and builds context from the document title and section. It keeps the raw chunk and the context separately and indexes the combined text. You can pass a language model function like situate_chunk from 6.2 as make_context.

```python
import re
from rank_bm25 import BM25Okapi

def heading_context(doc_title, section, chunk):
    return f"From {doc_title}, section {section}."

def build_contextual_chunks(doc_title, sections, make_context=heading_context):
    records = []
    for section, body in sections.items():
        for n, chunk in enumerate(re.split(r"(?<=[.!?])\s+", body.strip())):
            context = make_context(doc_title, section, chunk)
            records.append({
                "id": f"{doc_title}/{section}/{n}",
                "chunk": chunk,
                "context": context,
                "indexed_text": f"{context} {chunk}",
            })
    return records

docs = {
    "Home Loan Policy": {
        "Prepayment": "There is no charge on floating rate loans. It is 2 percent on fixed rate loans.",
        "Interest": "The rate is linked to the repo rate. It resets every 3 months.",
    },
    "Car Loan Policy": {
        "Prepayment": "It is 5 percent in the first year. It drops to 3 percent after that.",
        "Interest": "The rate is fixed for the full tenure.",
    },
}
records = []
for title, sections in docs.items():
    records += build_contextual_chunks(title, sections)

tok = lambda s: re.findall(r"[a-z0-9]+", s.lower())
bm25 = BM25Okapi([tok(r["indexed_text"]) for r in records])
query = "car loan prepayment charge in first year"
scores = bm25.get_scores(tok(query))
for i in sorted(range(len(records)), key=lambda i: scores[i], reverse=True)[:2]:
    print(f"{scores[i]:.2f}", records[i]["id"], "|", records[i]["indexed_text"])

# Output:
# 4.84 Car Loan Policy/Prepayment/0 | From Car Loan Policy, section Prepayment. It is 5 percent in the first year.
# 1.72 Home Loan Policy/Prepayment/0 | From Home Loan Policy, section Prepayment. There is no charge on floating rate loans.
```

### 7.2 Code explanation

- heading_context builds the cheap metadata context. Any function with the same arguments can replace it.
- Each record keeps chunk and context apart so you can log them separately and show the raw chunk to users.
- indexed_text is context plus chunk. This is what goes into BM25 here and what you would embed in a vector index.
- Without context It is 5 percent in the first year and There is no charge on floating rate loans would give no clue about which loan they belong to. With context the car loan chunk scores 4.84 and the home loan chunk only 1.72.

### 7.3 Best coding practices

- Keep added context concise avoiding overwhelming the actual chunk content with excessive surrounding text.
- Use available metadata like titles and headings as an efficient source of context before resorting to language model generation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Anthropic's Contextual Retrieval cookbook in the anthropic-cookbook repository with the prompt and evaluation code.
- LlamaIndex DocumentContextExtractor which adds a generated context to each node as metadata.
- LangChain MarkdownHeaderTextSplitter which stores heading paths that you can prepend as cheap context.
- Jina AI late chunking which embeds the whole document first and then pools token vectors per chunk so each chunk vector carries document context without any extra text.

### 8.2 Frameworks

More advanced RAG frameworks increasingly support contextual chunking as a standard enhancement option.

### 8.3 Tools

Retrieval evaluation tools help measure exactly how much contextual chunking improves matching accuracy for a specific dataset.

### 8.4 When to use each

Use simple metadata-based context for most cases reserving language model generated context for especially ambiguous or complex content.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes individual chunks understandable even when retrieved in isolation.
- Improves retrieval matching by making the chunk's actual content clearer to the embedding model.

### 9.2 Drawbacks

- Language model generated context adds compute cost per chunk.
- Overly long added context can dilute the chunk's own specific content.

### 9.3 Trade-offs

A chunk without added context often produces ambiguous matches and weaker retrieval while a chunk with added context produces clearer matches and stronger retrieval.

![A chunk without context producing ambiguous matches and weaker retrieval and a chunk with context producing clearer matches and stronger retrieval](../images/contextual-chunking/1785787127637-389476058.png)

*This improvement in retrieval strength is exactly the practical payoff that makes contextual chunking worth the small added cost.*

### 9.4 Common mistakes

- Adding so much context that it overwhelms the chunk's actual content.
- Using language model generated context everywhere even when simple metadata would work just as well at much lower cost.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice adds concise relevant context to chunks using available metadata first before resorting to more expensive generation methods.

### 10.2 Optimization techniques

Test retrieval quality with and without added context directly confirming the improvement justifies any added generation cost.

### 10.3 Performance recommendations

Keep added context short and focused avoiding overwhelming the embedding with excessive surrounding text.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic introduced Contextual Retrieval in 2024 and published the prompt and the results and a cookbook so other teams can reproduce it.

### 11.2 Jina AI

Jina AI proposed late chunking in 2024. It gets a similar benefit by running a long context embedding model over the whole document before splitting the token vectors into chunks.

### 11.3 LlamaIndex

LlamaIndex added DocumentContextExtractor so pipelines can generate and attach per chunk context with any supported language model.

### 11.4 Production architecture

A typical production system adds heading path context to every chunk for free and uses language model context only for long documents full of pronouns and references. It runs generation once at ingestion with prompt caching and stores the context next to the raw chunk.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a contextual chunking pipeline and measure how it improves retrieval accuracy compared to plain chunks.

### 12.2 Step-by-step implementation

1. Take a set of chunks that are ambiguous when read in isolation.
2. Add relevant context like section headings to each chunk.
3. Embed both the plain and context-enriched versions.
4. Compare retrieval accuracy on a set of realistic test queries between the two versions.

### 12.3 Production-ready approach

A production-ready approach adds context efficiently using available metadata reserving language model generation for cases that genuinely benefit from it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is adding overly long or irrelevant context diluting the chunk's actual content and hurting embedding quality.

### 13.2 Debugging techniques

If retrieval accuracy does not improve after adding context review whether the added context is actually relevant and concise.

### 13.3 Monitoring

Monitor retrieval accuracy before and after adding context confirming the enhancement provides a measurable real benefit.

### 13.4 Logging

Log both the original chunk and its added context separately supporting easier review and adjustment later.

### 13.5 Security

Ensure added context does not accidentally leak sensitive information from a different unrelated part of the document.

### 13.6 Cost optimization

Use simple metadata-based context generation wherever possible reserving costly language model generation for genuinely ambiguous content.

---

## 14. Summary

### 14.1 Key takeaways

- Contextual chunking adds explanatory context directly into each chunk.
- It makes chunks understandable even when retrieved in isolation.
- It can noticeably improve both retrieval accuracy and final answer quality.

### 14.2 Important points to remember

- Simple metadata-based context is often sufficient and much cheaper than language model generated context.
- Keep added context concise to avoid diluting the chunk's actual content.
- The next lesson covers chunk overlap a closer look at overlapping chunk boundaries.

### 14.3 Quick revision

Contextual chunking adds explanatory context like a summary or heading directly into each chunk making it understandable and easier to match even when retrieved in isolation. The next lesson covers chunk overlap in more depth taking a closer look at overlapping chunk boundaries first introduced with sliding window chunking earlier in this module.

