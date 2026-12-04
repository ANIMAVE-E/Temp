# Contextual Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/contextual-retrieval

The previous lesson covered parent document retrieval which searches small chunks but returns larger context. This final lesson in the retrieval module covers contextual retrieval. Here the surrounding context is written into each chunk before it is embedded and indexed so the chunk can be found correctly in the first place.

![A chunk enriched with extra context matched more accurately against the query improving retrieval quality](../images/contextual-retrieval/1785844989046-653581211.png)

*This is exactly what contextual retrieval does: it improves matching by enriching chunks with additional context before search.*

---

## 1. Introduction

### 1.1 What is it?

Contextual retrieval adds a short piece of document level context to each chunk before indexing it. An LLM reads the whole document and the chunk and writes one or two sentences that place the chunk in its document. That context is prepended to the chunk and the combined text is embedded and also added to the BM25 keyword index.

Anthropic described this technique in September 2024 under the name Contextual Retrieval. It has two parts. Contextual Embeddings means embedding the contextualized chunk. Contextual BM25 means building the keyword index from the contextualized chunk too.

### 1.2 Why does it exist?

Contextual retrieval exists because chunking strips away information. A chunk that says revenue grew by 3 percent over the previous quarter does not say which company or which quarter. That information sat in the title or an earlier section of the document. Neither the embedding nor BM25 can match a query about that company's Q2 results to a chunk that never mentions them.

### 1.3 Why should you learn it?

It is one of the simplest changes that measurably improves retrieval in a RAG system. It needs no new retrieval algorithm and no new vector database. It changes only the text you index. Learning it also shows you a general idea that comes up again and again in RAG: what you index does not have to be exactly what you show the LLM.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reading the sentence it increased by 20 percent alone leaves out what actually increased. Adding a short preceding phrase like the quarterly revenue makes the meaning immediately clear. Contextual retrieval does this same clarifying work for chunks before embedding.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A chunk reading refunds processed in 30 days is ambiguous on its own since it does not say which policy or product it refers to. Contextual retrieval solves this by prepending relevant context before the chunk gets embedded.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without contextual retrieval ambiguous chunks could produce embeddings that fail to represent their true meaning hurting retrieval accuracy in ways that are hard to detect.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Contextual retrieval | Adding document level context to each chunk before embedding and indexing it |
| Contextualized chunk | A chunk with a short generated context prepended |
| Context generation | Asking an LLM to write a short context for a chunk using the full document |
| Contextual Embeddings | Embedding the contextualized chunk instead of the raw chunk |
| Contextual BM25 | Building the BM25 keyword index from the contextualized chunk |
| Prompt caching | Reusing the processed full document across many LLM calls so each chunk costs much less |

### 3.2 Fundamental principles

A raw chunk reading refunds processed in 30 days gets document context prepended. The result is a contextualized chunk such as this section of the electronics refund policy states refunds processed in 30 days. Anthropic's write-up suggests a context of about 50 to 100 tokens per chunk.

![A raw chunk refunds processed in 30 days having document context prepended producing a contextualized chunk this section on refund policy states refunds processed in 30 days](../images/contextual-retrieval/1785791967919-376643415.png)

*This added context is exactly what helps the resulting embedding capture the chunk's true unambiguous meaning.*

### 3.3 Important components

- The raw chunk produced by the chunking process covered in an earlier module.
- A context generation step where an LLM sees the full document and the chunk and writes a short situating context.
- The contextualized chunk which combines the generated context with the original text.
- The indexes. Both the embedding index and the BM25 index are built from the contextualized chunk.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split a document into chunks using the chunking techniques covered in an earlier module.
> - For each chunk send the full document and the chunk to an LLM and ask for a short context that situates the chunk.
> - Prepend this context to the original chunk text.
> - Embed the contextualized chunk and add it to the BM25 index.
> - At query time search as usual. You can show the LLM either the raw chunk or the contextualized chunk.

### 4.2 Internal processing

A raw chunk can be ambiguous without context. A contextualized chunk keeps its meaning because the missing names dates and section titles are written into it. The extra words also give BM25 new exact terms to match such as a product line or a company name.

![Chunk type comparison with raw chunks being ambiguous without context and contextualized chunks having clear meaning preserved](../images/contextual-retrieval/1785791969418-269414676.png)

*This clarity difference is exactly what makes contextual retrieval so effective at improving embedding quality.*

### 4.3 Data flow

Parent document retrieval covered in the previous lesson returns larger context after matching. Contextual retrieval instead embeds context directly into the chunk itself before matching ever happens.

![Parent document retrieval returning larger context after matching and contextual retrieval embedding context directly into the chunk itself](../images/contextual-retrieval/1785791970813-570159997.png)

*This distinction highlights exactly how contextual retrieval and parent document retrieval covered in the previous lesson solve a similar problem through different mechanisms.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A full document feeds into a language model that generates chunk context that then gets prepended to each individual chunk before embedding.

![A full document feeding into a language model generating chunk context prepended to each chunk](../images/contextual-retrieval/1785791972245-826107386.png)

*This generation step is the core mechanism that makes contextual retrieval work using the full document to inform each individual chunk's context.*

### 5.2 Component interaction

- Contextual retrieval builds directly on chunking covered in an earlier module adding a context generation step before embedding.
- It complements parent document retrieval covered in the previous lesson solving a related problem in a different way.
- This lesson closes out the retrieval module. The next module covers re-ranking refining retrieved results into a better final order.

### 5.3 Scalability considerations

Generating context for every chunk adds upfront cost because it means one LLM call per chunk. This cost is paid once during indexing and not at every query. Prompt caching makes it much cheaper. The full document is cached on the first call and every later chunk from the same document reuses it. Anthropic estimated about 1.02 US dollars per million document tokens with Claude 3 Haiku and prompt caching at the time of their write-up.

### 5.4 Where it fits in production

Contextual retrieval fits well in production RAG systems that can afford the upfront indexing cost in exchange for noticeably better retrieval accuracy.

---

## 6. Examples

### 6.1 Beginner example

The beginner example needs no LLM. The contexts are written by hand to show what an LLM would produce. It compares BM25 scores for the query refunds for laptops on raw chunks and on contextualized chunks.

```python
from rank_bm25 import BM25Okapi

raw_chunks = [
    "Refunds are processed in 30 days.",
    "Refunds are processed in 7 days.",
    "Delivery takes 3 to 5 working days.",
    "Orders can be cancelled before dispatch.",
]
contexts = [
    "From the ShopKart return policy for laptops and phones.",
    "From the ShopKart return policy for groceries and fresh food.",
    "From the ShopKart shipping policy for metro cities.",
    "From the ShopKart order policy for all products.",
]
contextual_chunks = [f"{c} {chunk}" for c, chunk in zip(contexts, raw_chunks)]

def tokenize(text):
    return text.lower().replace(".", "").split()

query = "refunds for laptops"
for name, chunks in [("raw", raw_chunks), ("contextual", contextual_chunks)]:
    scores = BM25Okapi([tokenize(c) for c in chunks]).get_scores(tokenize(query))
    print(f"{name:10}", [round(float(s), 2) for s in scores])
```

Output:

```text
raw        [0.0, 0.0, 0.0, 0.0]
contextual [0.91, 0.06, 0.06, 0.07]
```

With raw chunks every score is zero. The word laptops appears in no chunk and refunds appears in half of them so BM25 gives it no weight. The system cannot tell the electronics refund rule from the grocery one. After adding context only the first chunk mentions laptops and it wins clearly.

### 6.2 Intermediate example

The intermediate example in section 7 uses an LLM to generate the context automatically for every chunk of a longer document. It caches the document with prompt caching so that a 40 chunk document is not paid for 40 times in full.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic tested contextual retrieval on several datasets including codebases and papers. Contextual Embeddings alone cut the top 20 retrieval failure rate by 35 percent (5.7 to 3.7 percent). Adding Contextual BM25 cut it by 49 percent (to 2.9 percent). Adding a re-ranker on top cut it by 67 percent (to 1.9 percent).

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using the Anthropic Python SDK. It needs an ANTHROPIC_API_KEY and a text file of the document. The prompt follows the one Anthropic published for this technique. The document block is marked with cache_control so repeated calls for the same document reuse it.

```python
import anthropic

client = anthropic.Anthropic()

CONTEXT_PROMPT = """Here is the chunk we want to situate within the whole document
<chunk>
{chunk}
</chunk>
Please give a short succinct context to situate this chunk within the overall document for the purposes of improving search retrieval of the chunk. Answer only with the succinct context and nothing else."""

def generate_chunk_context(full_document, chunk):
    response = client.messages.create(
        model="claude-haiku-4-5",
        max_tokens=150,
        messages=[{
            "role": "user",
            "content": [
                {"type": "text", "text": f"<document>\n{full_document}\n</document>", "cache_control": {"type": "ephemeral"}},
                {"type": "text", "text": CONTEXT_PROMPT.format(chunk=chunk)},
            ],
        }],
    )
    return response.content[0].text.strip()

def contextualize_document(full_document, chunks):
    results = []
    for chunk in chunks:
        context = generate_chunk_context(full_document, chunk)
        results.append({"chunk": chunk, "context": context, "text_to_index": f"{context}\n\n{chunk}"})
    return results

full_doc = open("shopkart_return_policy.txt").read()
chunks = [p.strip() for p in full_doc.split("\n\n") if p.strip()]
for item in contextualize_document(full_doc, chunks)[:3]:
    print(item["text_to_index"], "\n---")
```

### 7.2 Code explanation

- generate_chunk_context sends two text blocks. The first holds the whole document and is cached. The second asks for a short context for one chunk.
- max_tokens=150 keeps the context short. The prompt also asks for the context and nothing else so no extra explanation is added.
- contextualize_document keeps the raw chunk and the context separately as well as the combined text_to_index. Store all three so you can rebuild indexes or show the raw chunk to the LLM later.
- Very short documents may be below the model's minimum cacheable length. They still work but are not cached.

### 7.3 Best coding practices

- Keep generated context short so chunks do not grow far beyond the size you tuned.
- Store the generated context next to the chunk and regenerate it only when the document changes.
- Index the contextualized text in both the vector index and the BM25 index because the gains add up.
- For documents longer than the LLM context window pass the relevant section instead of the whole document.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The Anthropic cookbook has a contextual retrieval notebook with the full pipeline and evaluation.
- LangChain and LlamaIndex let you transform chunk text before indexing so you can add a contextualization step to their ingestion pipelines.
- rank_bm25 and BM25 support in search engines such as Elasticsearch and OpenSearch for the Contextual BM25 half.

### 8.2 Frameworks

Any RAG framework that lets you run a transformation on chunks before indexing can do contextual retrieval. The step sits between the splitter and the embedder.

### 8.3 Tools

Measure retrieval with recall@k or failure rate at k on a labelled set of queries. Run the same queries on the raw index and the contextual index so you know the extra indexing cost is buying real accuracy.

### 8.4 When to use each

Use contextual retrieval when chunks are frequently ambiguous on their own and the upfront indexing cost is acceptable for the improved accuracy.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Improves embedding quality by resolving ambiguity in isolated chunks.
- Can meaningfully improve retrieval accuracy without changing the underlying retrieval algorithm.

### 9.2 Drawbacks

- Adds significant upfront cost since context generation runs for every chunk during indexing.
- Poorly generated context can sometimes introduce inaccuracies rather than clarity.

### 9.3 Trade-offs

Contextual retrieval trades upfront indexing cost for improved ongoing retrieval accuracy a worthwhile trade for systems queried far more often than they are re-indexed.

### 9.4 Common mistakes

- Generating overly long context that makes chunks exceed reasonable size limits.
- Not validating that generated context is actually accurate and relevant to its chunk.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice keeps generated context short and focused just enough to resolve ambiguity without significantly growing chunk size.

### 10.2 Optimization techniques

Batch context generation calls where possible reducing the overhead of processing many chunks during indexing.

### 10.3 Performance recommendations

Measure the actual retrieval accuracy improvement against the added indexing cost before deploying contextual retrieval broadly.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic introduced and named Contextual Retrieval in a September 2024 engineering post. It published the prompt the evaluation numbers and a cookbook notebook.

### 11.2 Late chunking

Jina AI proposed late chunking in 2024. It embeds the whole document with a long context embedding model first and splits the token vectors into chunks afterwards. It aims at the same problem without an LLM call per chunk.

### 11.3 Earlier practice

Before LLM generated context many teams simply prepended the document title and section headings to each chunk. This is a cheap baseline and you should compare against it.

### 11.4 Prompt caching

Prompt caching from Anthropic and other providers is what made per chunk context generation affordable. Without it every chunk would pay for the full document again.

### 11.5 Hybrid search engines

Search engines such as Elasticsearch and OpenSearch run BM25 and vector search side by side. Indexing contextualized text in both is how teams get the Contextual BM25 gain.

### 11.6 Re-rankers

Anthropic's best result combined contextual retrieval with a re-ranker. The next module covers re-ranking in detail.

### 11.7 Production architecture

A typical advanced production RAG system runs context generation in the ingestion job. It stores the raw chunk and its context and indexes the contextualized text in both a vector index and a BM25 index. At query time it fuses the two result lists and re-ranks them.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a contextual retrieval pipeline and measure its retrieval accuracy improvement over raw chunk embeddings.

### 12.2 Step-by-step implementation

1. Split a document with several ambiguous chunks into small pieces.
2. Generate short context for each chunk using a language model.
3. Embed both the raw chunks and the contextualized chunks separately.
4. Compare retrieval accuracy between the two versions on a set of test queries.

### 12.3 Production-ready approach

A production-ready approach batches context generation efficiently during indexing and caches results avoiding unnecessary regeneration on unchanged content.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is changing the embedded text without re-embedding the old chunks. Half the index then holds raw chunks and half holds contextualized chunks and scores are no longer comparable.

### 13.2 Debugging techniques

If retrieval quality does not improve as expected inspect a sample of generated context to check it is accurate and genuinely clarifying.

### 13.3 Monitoring

Monitor indexing time and cost closely since contextual retrieval adds meaningful overhead during this phase.

### 13.4 Logging

Log both the raw chunk and its generated context together making it easier to audit and debug context quality.

### 13.5 Security

Generated context is text that the LLM wrote from the full document. If a document mixes restricted and public sections the context for a public chunk may mention restricted details. Generate context per access level or strip sensitive sections before generation.

### 13.6 Cost optimization

Cache generated context and only regenerate it when the underlying chunk or document actually changes avoiding redundant language model calls.

---

## 14. Summary

### 14.1 Key takeaways

- Contextual retrieval adds surrounding context to a chunk before embedding resolving ambiguity.
- It trades upfront indexing cost for improved ongoing retrieval accuracy.
- This closes out the retrieval module covering semantic search through contextual retrieval.

### 14.2 Important points to remember

- Keep generated context short and focused avoiding excessive chunk growth.
- Cache generated context to avoid unnecessary regeneration cost.
- The next module covers re-ranking refining retrieved results into a better final order.

### 14.3 Quick revision

Contextual retrieval adds a short clarifying context summary to each chunk before embedding resolving ambiguity and improving retrieval accuracy at the cost of extra indexing effort. This completes the retrieval module. The next module covers re-ranking exploring how to refine retrieved results into a better final order.

