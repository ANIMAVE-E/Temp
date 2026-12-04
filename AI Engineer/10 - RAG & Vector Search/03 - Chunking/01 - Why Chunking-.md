# Why Chunking?

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/why-chunking

The previous module covered document ingestion preparing raw data for retrieval. This module covers chunking splitting that prepared text into smaller retrievable pieces. This lesson explains why chunking matters in the first place.

![A long document broken into smaller pieces fitting context limits and improving retrieval precision](../images/why-chunking/1785844675531-822831043.png)

*This is exactly why chunking matters: it breaks long documents into pieces small enough to retrieve and use effectively.*

---

## 1. Introduction

### 1.1 What is it?

Chunking splits a large document into smaller focused pieces each small enough to be embedded and retrieved meaningfully on its own. Each chunk keeps the metadata of its document (title source page) so it can still be filtered and cited.

### 1.2 Why does it exist?

Chunking exists for three concrete reasons.

- Input limits. Every embedding model has a maximum input length (for example 256 tokens for all-MiniLM-L6-v2 and 512 for many BERT based models). Text beyond that limit is usually cut off silently so most of a long document would never be embedded at all.
- Focus. One vector for a whole document blends every topic in it together so it matches no single question strongly.
- Prompt budget. Retrieved text goes into the LLM prompt. Sending three relevant paragraphs instead of three whole manuals is cheaper faster and gives the model less irrelevant text to get distracted by.

### 1.3 Why should you learn it?

Chunking strategy is one of the highest-impact decisions in a RAG system directly shaping how precise and relevant retrieval results actually turn out to be.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Finding a specific answer in a single well-organized paragraph is far easier than searching an entire book cover to cover for the same detail. Chunking gives a RAG system this same advantage breaking a big document down into smaller more precisely searchable pieces.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team embeds entire 50-page manuals as single vectors and finds retrieval consistently returns the whole manual instead of the one relevant paragraph. Chunking solves this by splitting the manual into smaller focused pieces first.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without chunking retrieval has no way to zero in on just the relevant part of a large document forcing a language model to sift through far more content than it actually needs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chunk | A smaller self-contained piece of a larger document |
| Token | The unit models count text in. One English word is roughly 1 to 1.5 tokens |
| Max sequence length | The most tokens an embedding model reads from one input. Anything longer is truncated |
| Chunking strategy | The specific method used to decide where to split text |
| Chunk size | How large or small each individual chunk is usually measured in tokens or characters |
| Chunk overlap | Text repeated at the end of one chunk and the start of the next so an idea on a boundary is not lost |

### 3.2 Fundamental principles

Embedding an entire 50-page document all at once causes its meaning to get diluted and blurry since one single vector must somehow represent everything the document covers.

![An entire 50-page document being embedded all at once causing its meaning to get diluted and blurry](../images/why-chunking/1785786330945-894211681.png)

*This blurring effect is exactly the core problem chunking is designed to solve.*

### 3.3 Important components

- The original document coming from the ingestion pipeline covered in the previous module.
- A chunking strategy deciding exactly how and where to split the text.
- The resulting chunks each small enough to embed and retrieve with a sharp focused meaning.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a cleaned normalized document from the ingestion pipeline.
> - Split it into smaller chunks using a chosen chunking strategy covered across this module.
> - Embed each chunk separately covered in the module after this one.
> - Store each chunk's embedding in the vector database ready for precise targeted retrieval.

### 4.2 Internal processing

An entire document splits into smaller chunks and each chunk gets embedded separately. This produces sharp focused meaning per chunk rather than one blurry meaning for the whole document.

![An entire document splitting into smaller chunks each embedded separately producing sharp focused meaning per chunk](../images/why-chunking/1785786332487-50410155.png)

*This split-then-embed approach is exactly what chunking contributes to a well-functioning RAG pipeline.*

### 4.3 Data flow

A single large document flows into the chunking step and multiple smaller independent chunks flow out each ready to be embedded and indexed on its own.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A chunk that is too small loses surrounding context while a chunk that is too large mixes multiple unrelated ideas together. The right chunk size stays focused while still covering a complete idea.

![Chunk size being too small losing surrounding context too large mixing multiple unrelated ideas and just right staying focused on a complete idea](../images/why-chunking/1785786333983-481935212.png)

*This balance is exactly what every chunking strategy covered throughout this module tries to strike in its own particular way.*

### 5.2 Component interaction

- Chunking works directly on the clean normalized text produced by document ingestion covered in the previous module.
- Chunks flow into embeddings covered in the module after this one one chunk at a time.
- Fixed chunking covered in the next lesson is the simplest of several chunking strategies covered across this module. Later lessons cover recursive semantic sentence parent-child and contextual chunking plus overlap and size tuning.

### 5.3 Scalability considerations

Good chunking directly reduces how much text needs scanning during retrieval since a well-chunked knowledge base lets a system search focused pieces rather than entire documents.

### 5.4 Where it fits in production

Every production RAG system chunks its documents before embedding since retrieval directly depends on having well-sized focused pieces to search over.

---

## 6. Examples

### 6.1 Beginner example

Counting tokens shows the input limit problem. A 300 section manual is over 5,000 tokens so a model that reads 512 tokens would embed only the first tenth of it. tiktoken is OpenAI's tokenizer and is used here as an approximation. Each embedding model has its own tokenizer so exact counts differ a little.

```python
import tiktoken

encoding = tiktoken.get_encoding("cl100k_base")
section = "Refunds are processed within 5 working days after the returned item passes a quality check. "
manual = section * 300

tokens = encoding.encode(manual)
print("manual tokens:", len(tokens))

limit = 512
print("Share a 512 token embedding model would see:", f"{limit / len(tokens):.0%}")
```

Output:

```text
manual tokens: 5401
Share a 512 token embedding model would see: 9%
```

### 6.2 Intermediate example

The same comparison with a real embedding model. This needs the sentence-transformers library and downloads the small all-MiniLM-L6-v2 model (about 90 MB) on first run. Embeddings themselves are explained properly in the module after this one. For now treat a vector as a list of numbers that captures meaning.

```python
from sentence_transformers import SentenceTransformer, util

embedder = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")
print("Max tokens per input:", embedder.max_seq_length)

whole_document = "Refund policy: refunds take 5 days. Shipping policy: orders ship in 2 days. Support hours: 9 to 5."
chunks = ["Refund policy: refunds take 5 days.", "Shipping policy: orders ship in 2 days.", "Support hours: 9 to 5."]

query = "How long do refunds take?"
query_vector = embedder.encode(query)
whole_score = util.cos_sim(query_vector, embedder.encode(whole_document))
chunk_scores = util.cos_sim(query_vector, embedder.encode(chunks))

print("Whole document similarity:", round(whole_score.item(), 2))
print("Best chunk similarity:", round(chunk_scores.max().item(), 2))
```

The first line prints 256 which is the most tokens this model reads from one input. Expect the best chunk score to be clearly higher than the whole document score. The exact numbers depend on the model version.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise documentation assistants chunk lengthy manuals into focused paragraph-sized pieces specifically so a user's question can retrieve just the one relevant section not an entire chapter.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that runs without downloading any model. It uses TF-IDF vectors from scikit-learn as a simple stand-in for embeddings to show the dilution effect. The question about refunds scores low against the whole five topic document but high against the refund chunk.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

chunks = [
    "Refund policy: refunds are credited to the original payment method within 5 working days.",
    "Shipping policy: orders ship within 2 days and metro cities get delivery in 3 days.",
    "Support hours: the help desk is open from 9 am to 6 pm Monday to Saturday.",
    "Warranty: electronics carry a one year manufacturer warranty against defects.",
    "Exchange policy: sizes can be exchanged once within 15 days of delivery.",
]
whole_document = " ".join(chunks)
query = "When will my refund be credited?"

vectorizer = TfidfVectorizer(stop_words="english").fit(chunks + [query])
query_vector = vectorizer.transform([query])
whole_score = cosine_similarity(query_vector, vectorizer.transform([whole_document]))[0, 0]
chunk_scores = cosine_similarity(query_vector, vectorizer.transform(chunks))[0]

print(f"Whole document similarity: {whole_score:.2f}")
print(f"Best chunk similarity: {chunk_scores.max():.2f}")
print("Best chunk:", chunks[chunk_scores.argmax()])
```

Output:

```text
Whole document similarity: 0.17
Best chunk similarity: 0.43
Best chunk: Refund policy: refunds are credited to the original payment method within 5 working days.
```

### 7.2 Code explanation

- The original example needed a model download used embeddings before the Embeddings module explains them and printed no expected output. It now sits in 6.2 as an optional real model version.
- TfidfVectorizer turns each text into a vector of word weights and cosine_similarity compares the query with the whole document and with each chunk.
- The whole document vector spreads its weight over shipping support warranty and exchange words so the refund question matches it weakly. The refund chunk carries only refund words so it matches strongly.
- Dense embedding models show the same pattern. On top of that they truncate long inputs which TF-IDF does not.

### 7.3 Best coding practices

- Always chunk documents before embedding rather than embedding entire large documents directly.
- Test chunk size and boundaries against real questions to confirm retrieval actually improves.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain text splitters (the langchain-text-splitters package) and LlamaIndex node parsers providing many built-in chunking strategies.
- tiktoken and Hugging Face tokenizers for measuring chunk size in tokens.
- Sentence Transformers commonly used to embed the resulting chunks afterward.

### 8.2 Frameworks

Every major RAG framework treats chunking as a standard essential step between ingestion and embedding.

### 8.3 Tools

Chunk visualization tools help inspect exactly how a document gets split revealing whether boundaries make sense.

### 8.4 When to use each

Always chunk documents of meaningful length before embedding reserving whole-document embedding only for very short pieces of text.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces sharper more precise embeddings than embedding entire documents at once.
- Enables retrieval to zero in on exactly the relevant part of a document.

### 9.2 Drawbacks

- Poorly chosen chunk boundaries can split a meaningful idea awkwardly across two chunks.
- Choosing the right chunk size and strategy requires experimentation.

### 9.3 Trade-offs

Searching chunks instead of whole documents lets a system retrieve only the specific relevant chunk for a query rather than an entire document's worth of content.

![A user query searching chunks instead of whole documents retrieving only the specific relevant chunk](../images/why-chunking/1785786335600-831483321.png)

*This precision is exactly the payoff that makes chunking such a foundational technique in RAG.*

### 9.4 Common mistakes

- Skipping chunking entirely and embedding whole documents leading to diluted imprecise retrieval.
- Choosing a chunk size without testing it against realistic representative queries.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always chunks documents before embedding treating this as a foundational non-optional step in any serious RAG pipeline.

### 10.2 Optimization techniques

Experiment with different chunking strategies covered across this module to find the one that best fits a specific type of content.

### 10.3 Performance recommendations

Evaluate chunking choices directly against real retrieval quality not just by inspecting chunk boundaries visually.

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI file search tool chunks uploaded files automatically. Its documented default is 800 token chunks with 400 tokens of overlap and the chunk size can be changed through a static chunking strategy.

### 11.2 Amazon

Amazon Bedrock Knowledge Bases let you pick a chunking strategy when creating a data source: default (about 300 token chunks) fixed size hierarchical semantic or no chunking.

### 11.3 Microsoft

The Azure AI Search team published retrieval experiments in 2023 in which 512 token chunks with 25 percent overlap gave the best results among the sizes they tested. Azure AI Search provides a Text Split skill to do this inside its indexing pipeline.

### 11.4 Anthropic

Anthropic published Contextual Retrieval in 2024. It adds a short model written description of where each chunk sits in its document before embedding and reported a large drop in failed retrievals. You will meet this idea again in the contextual chunking lesson.

### 11.5 Production architecture

A typical production system chunks every document before embedding stores chunk text metadata and a stable chunk id together and keeps the chunking settings versioned so the index can be rebuilt when they change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare retrieval quality between an unchunked document and the same document split into chunks.

### 12.2 Step-by-step implementation

1. Take a multi-section document covering several distinct topics.
2. Embed it as one whole document and test retrieval against a specific question.
3. Split the same document into smaller chunks and embed each one separately.
4. Compare retrieval precision between the whole-document and chunked approaches.

### 12.3 Production-ready approach

A production-ready approach chooses a chunking strategy deliberately testing it against real retrieval quality before committing to it at scale.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is skipping chunking entirely for large documents leading to diluted imprecise retrieval results.

### 13.2 Debugging techniques

If retrieval keeps returning overly broad unfocused results check whether documents are being chunked appropriately before embedding.

### 13.3 Monitoring

Monitor average chunk size and retrieval precision together since these two metrics are closely connected.

### 13.4 Logging

Log the chunking strategy and resulting chunk count for each ingested document supporting easier tuning and debugging.

### 13.5 Security

Every chunk must carry the access metadata of its source document. If a restricted document is split into twenty chunks and one of them loses its access field that chunk can be retrieved by anyone. Copy permissions onto chunks at creation time and test that filtered searches never return chunks from documents the user cannot open.

### 13.6 Cost optimization

Well-sized chunks reduce the amount of irrelevant text a language model has to process directly lowering generation costs.

---

## 14. Summary

### 14.1 Key takeaways

- Chunking splits a document into smaller focused pieces before embedding.
- Embedding an entire large document at once blurs and dilutes its meaning.
- Well-chosen chunk size directly determines retrieval precision.

### 14.2 Important points to remember

- Chunk size involves a real trade-off between too small and too large.
- Chunking strategy is one of the highest-impact decisions in a RAG pipeline.
- The next lesson covers fixed chunking the simplest way to split text.

### 14.3 Quick revision

Chunking splits a large document into smaller focused pieces before embedding directly improving retrieval precision by avoiding the diluted meaning of embedding an entire document at once. The next lesson covers fixed chunking the simplest possible strategy for splitting text into these pieces.

