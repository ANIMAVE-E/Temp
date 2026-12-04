# Embedding Optimization

*AI Engineer › Prompting & APIs › Embeddings APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/embedding-optimization

The previous lesson covered vector storage keeping embeddings organized for fast search. This lesson covers embedding optimization deliberately improving embedding quality speed or cost rather than accepting the default setup.

![A raw unoptimized embedding setup improved by embedding optimization for quality speed or cost resulting in a faster cheaper more accurate embedding system](../images/embedding-optimization/1785913643863-120985749.png)

*This is exactly what embedding optimization does: deliberately improving an embedding system's quality speed or cost.*

---

## 1. Introduction

### 1.1 What is it?

Embedding optimization is the deliberate practice of making an embedding system better on three measurable axes. Quality means the right chunks come back for a query. Speed means search and embedding calls finish fast enough for your product. Cost means the money spent on embedding API calls and on storing and searching vectors. You improve these by changing how text is chunked, which model is used, how many dimensions each vector keeps and how many bytes each number takes.

### 1.2 Why does it exist?

A default setup is rarely the best fit. Teams often start with a popular model at full size and a chunk size copied from a tutorial. That works for a demo with a few thousand documents. At a few million chunks the same choices can mean gigabytes of RAM for the index and slow queries. A general model may also miss the meaning of domain words like GSTIN or KYC or a company's own product names.

A quick calculation shows why. One million chunks embedded with a 1536 dimension model stored as 32 bit floats need 1,000,000 x 1536 x 4 bytes which is about 6.1 GB before any index overhead. Cutting to 512 dimensions brings that to about 2 GB. Storing each number as a single byte (int8) on top of that brings it near 0.5 GB.

### 1.3 Why should you learn it?

Earlier lessons in this module covered embedding generation batch embeddings similarity search and vector storage. This lesson ties them together. Every optimization here changes one of those steps and the next lesson on embedding evaluation shows how to measure whether a change actually helped. Knowing these levers is what lets you take a RAG prototype to production without the bill or the latency growing out of control.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Tuning a car's engine for better fuel efficiency rather than driving it exactly as it came from the factory often yields real gains. Embedding optimization applies that same deliberate tuning mindset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support search tool at an Indian fintech started with 1536 dimension float32 vectors for 2 million help article chunks. The index needed over 12 GB of RAM and p95 search latency crept above 400 ms. The team re-chunked long articles with a small overlap. They then requested 512 dimension vectors and stored them as int8. The index shrank to about 1 GB and latency dropped. Their evaluation set showed the right article still appeared in the top 10 for almost every test query.
> 
> This is an illustrative scenario. The numbers follow directly from the storage maths in section 1.2.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Vector storage covered in the previous lesson keeps embeddings organized for search. Embedding optimization instead improves the embeddings themselves and the process generating them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chunking strategy | How a longer text is split before embedding: chunk size in tokens or words and the overlap between neighbouring chunks |
| Chunk overlap | Words repeated at the start of the next chunk so a sentence cut at a boundary still appears whole in one chunk |
| Dimension reduction | Keeping fewer numbers per vector to save storage and speed up search |
| Matryoshka embeddings | Models trained so the first N numbers of a vector are already a useful smaller embedding. OpenAI text-embedding-3 models work this way |
| Quantization | Storing each number with fewer bits: int8 uses 1 byte instead of 4 and binary uses 1 bit |
| Rescoring | Fetching a larger shortlist with cheap quantized vectors and then re-ranking it with full precision vectors |
| Domain fit | How well an embedding model captures meaning specific to a field such as law medicine or Indian finance |

### 3.2 Fundamental principles

A default setup uses whatever model and settings were picked first. Embedding optimization tunes four levers on purpose: chunking model choice dimension and precision. Each lever trades something. Smaller chunks give precise matches but lose context. Fewer dimensions and fewer bits save memory but can lose some ranking accuracy. A larger model can improve quality but costs more per call.

The rule that ties them together is simple. Never change a lever without measuring retrieval quality on the same test queries before and after the change.

![Default setup using whatever model and settings were picked first compared with embedding optimization deliberately tuning model chunking and dimension](../images/embedding-optimization/1785913645809-955206636.png)

*This comparison shows exactly what makes embedding optimization valuable: deliberate tuning instead of accepting default settings.*

### 3.3 Important components

- Text chunking decides what a single vector represents. Typical starting points are 200 to 500 tokens with 10 to 20 percent overlap.
- Model selection decides how well meaning is captured. Compare a few candidate models on your own queries rather than trusting a public leaderboard alone.
- Dimension configuration decides vector size. Only shorten vectors from models trained for it or by using the API's own dimensions option.
- Precision decides bytes per number. int8 usually keeps ranking almost unchanged while binary needs rescoring to stay accurate.
- Caching avoids paying twice. Store embeddings keyed by a hash of the text and model name so unchanged chunks are never re-embedded.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Evaluate current embedding quality speed and cost.
> - Identify the biggest bottleneck or weakness.
> - Apply a targeted optimization like chunking or model change.
> - Re-evaluate to confirm the change actually helped.

### 4.2 Internal processing

You evaluate current embedding quality speed and cost identify the biggest bottleneck or weakness apply a targeted optimization and then re-evaluate to confirm the change actually helped.

![Evaluating current embedding quality speed and cost identifying the biggest bottleneck or weakness applying a targeted optimization re-evaluating to confirm the change helped](../images/embedding-optimization/1785913647737-504603794.png)

*This flow is exactly the practical process behind deliberately improving an embedding system.*

### 4.3 Data flow

Data moves through the levers in order. Raw documents are chunked. Each chunk is embedded by the chosen model at the chosen dimension. Vectors are then quantized before they go into the index. A query follows the same path: it must use the same model the same dimension and the same quantization as the stored vectors or the scores become meaningless.

This is why a change to any lever upstream forces a full re-embed and re-index downstream. You cannot mix vectors from two models or two dimension settings in one index.

![Common embedding optimization techniques including better text chunking improving how content is split dimension reduction trading some accuracy for speed and cost and model selection choosing a model fit for the domain](../images/embedding-optimization/1785913649419-308420328.png)

*Recognizing these techniques together is exactly what a developer needs to meaningfully improve an embedding system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing faster cheaper or more accurate embeddings evaluates its current setup for weaknesses. Targeted optimizations are applied to chunking model or dimension and the application benefits from improved speed cost or accuracy.

![An application needing faster cheaper or more accurate embeddings current embedding setup evaluated for weaknesses targeted optimizations applied to chunking model or dimension application benefiting from improved speed cost or accuracy](../images/embedding-optimization/1785913650930-379233442.png)

*This end-to-end view is exactly how embedding optimization fits into a real application improving its embedding system.*

### 5.2 Component interaction

- The next lesson covers embedding evaluation measuring how well embeddings actually perform.
- This builds directly on embedding generation batch embeddings and vector storage all covered earlier in this module.
- It also connects to the cost optimization lesson in the Prompt Optimization module applying similar cost-conscious thinking specifically to embeddings.

### 5.3 Scalability considerations

Optimizations that matter little at small scale like dimension reduction can meaningfully reduce cost and latency once a collection grows very large.

### 5.4 Where it fits in production

Production applications apply embedding optimization when search quality latency or cost no longer meet requirements at real usage scale.

---

## 6. Examples

### 6.1 Beginner example

Ask the API for smaller vectors. OpenAI text-embedding-3 models accept a dimensions parameter. The model was trained with the Matryoshka method so you can also cut a full vector yourself and normalise it again. The code below needs an API key so it is shown for reading. The two printed lengths are 1536 and 512 and the cosine between the API's short vector and the locally shortened one should be very close to 1.

```python
import numpy as np
from openai import OpenAI

client = OpenAI()
text = "UPI refund not credited after 5 days"

full = client.embeddings.create(model="text-embedding-3-small", input=text)
short = client.embeddings.create(model="text-embedding-3-small", input=text, dimensions=512)
print(len(full.data[0].embedding), len(short.data[0].embedding))


def shorten(vector, dims):
    cut = np.asarray(vector[:dims], dtype=np.float32)
    return cut / np.linalg.norm(cut)


local_short = shorten(full.data[0].embedding, 512)
print(round(float(local_short @ np.asarray(short.data[0].embedding)), 3))

```

### 6.2 Intermediate example

Compare precision options on the same data. This runnable example builds 20,000 random unit vectors of 384 dimensions and 200 queries that are noisy copies of known answers. It checks how often the right answer lands in the top 10 with float32 int8 and binary vectors. It also shows binary search followed by rescoring the top 100 with the float vectors.

```python
import numpy as np

rng = np.random.default_rng(7)
n_docs, dim, k = 20000, 384, 10

docs = rng.standard_normal((n_docs, dim)).astype(np.float32)
docs /= np.linalg.norm(docs, axis=1, keepdims=True)
answers = rng.choice(n_docs, size=200, replace=False)
queries = docs[answers] + 0.13 * rng.standard_normal((200, dim)).astype(np.float32)
queries /= np.linalg.norm(queries, axis=1, keepdims=True)


def top_k(scores, k):
    return np.argsort(-scores, axis=1)[:, :k]


def hit_rate(found):
    return np.mean([answer in row for answer, row in zip(answers, found)])


float_hits = top_k(queries @ docs.T, k)

scale = 127 / np.abs(docs).max()
docs_int8 = np.round(docs * scale).astype(np.int8)
queries_int8 = np.round(queries * scale).astype(np.int8)
int8_hits = top_k(queries_int8.astype(np.int32) @ docs_int8.astype(np.int32).T, k)

docs_bits = np.packbits(docs > 0, axis=1)
queries_bits = np.packbits(queries > 0, axis=1)
hamming = np.unpackbits(queries_bits[:, None, :] ^ docs_bits[None, :, :], axis=2).sum(axis=2)
binary_hits = top_k(-hamming, k)

shortlist = top_k(-hamming, 100)
rescored = np.array([
    cand[np.argsort(-(docs[cand] @ q))[:k]] for cand, q in zip(shortlist, queries)
])

for name, size, hits in [
    ("float32", docs.nbytes, float_hits),
    ("int8", docs_int8.nbytes, int8_hits),
    ("binary", docs_bits.nbytes, binary_hits),
    ("binary+rescore", docs_bits.nbytes, rescored),
]:
    print(f"{name:<15} index={size / 1e6:6.2f} MB  hit@10={hit_rate(hits):.3f}")

```

Output:

```text
float32         index= 30.72 MB  hit@10=1.000
int8            index=  7.68 MB  hit@10=1.000
binary          index=  0.96 MB  hit@10=0.915
binary+rescore  index=  0.96 MB  hit@10=0.985

```

int8 keeps every answer at a quarter of the memory. Binary is 32 times smaller but drops some answers. Rescoring a binary shortlist recovers most of them. Rescoring needs the float vectors kept on disk which is how Qdrant and the sentence-transformers quantization guide recommend using binary vectors. Random data only shows the mechanics. Always repeat the test with your real model and queries.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's text-embedding-3 announcement reported that text-embedding-3-large shortened to 256 dimensions still scored higher on the MTEB benchmark than the older text-embedding-ada-002 at its full 1536 dimensions. That means a smaller vector from a newer model can beat a bigger vector from an older one. Teams use this to cut storage by several times while keeping or improving quality after checking it on their own evaluation set.

---

## 7. Code Implementation

### 7.1 Complete implementation

Chunking is usually the first lever to try because it changes what each vector means. The code below splits text into word chunks with optional overlap and reports how many chunks you get and how much extra text overlap makes you embed. More words embedded means a higher embedding bill.

```python
def chunk_words(text, chunk_size, overlap=0):
    if overlap >= chunk_size:
        raise ValueError("overlap must be smaller than chunk_size")
    words = text.split()
    step = chunk_size - overlap
    chunks = []
    for start in range(0, len(words), step):
        chunks.append(" ".join(words[start:start + chunk_size]))
        if start + chunk_size >= len(words):
            break
    return chunks


def chunk_report(text, settings):
    total_words = len(text.split())
    print(f"document has {total_words} words")
    for size, overlap in settings:
        chunks = chunk_words(text, size, overlap)
        lengths = [len(c.split()) for c in chunks]
        embedded = sum(lengths)
        print(
            f"size={size:<4} overlap={overlap:<3} chunks={len(chunks):<3} "
            f"avg_words={embedded / len(chunks):6.1f} "
            f"words_embedded={embedded} ({embedded / total_words:.2f}x)"
        )


if __name__ == "__main__":
    document = " ".join(f"w{i}" for i in range(1050))
    chunk_report(document, [(100, 0), (200, 0), (200, 50), (400, 100)])

```

Output:

```text
document has 1050 words
size=100  overlap=0   chunks=11  avg_words=  95.5 words_embedded=1050 (1.00x)
size=200  overlap=0   chunks=6   avg_words= 175.0 words_embedded=1050 (1.00x)
size=200  overlap=50  chunks=7   avg_words= 192.9 words_embedded=1350 (1.29x)
size=400  overlap=100 chunks=4   avg_words= 337.5 words_embedded=1350 (1.29x)

```

### 7.2 Code explanation

- chunk_words moves a window of chunk_size words forward by chunk_size minus overlap words each time so neighbouring chunks share overlap words.
- The loop stops once a window reaches the end so the last chunk is not a tiny duplicate of the previous one.
- chunk_report prints the chunk count the real average chunk length and the total words sent for embedding.
- The output shows the cost of overlap: 50 words of overlap on 200 word chunks means embedding 1.29 times the original text.
- This only measures cost. To know which setting gives better answers you must run the retrieval checks from the next lesson on each setting.

### 7.3 Best coding practices

- Test chunking changes against real search relevance and not just chunk count before adopting them.
- Re-embed and re-index all existing content whenever the chunking strategy the model or the dimension changes.
- Normalise vectors after shortening them so cosine and dot product scores stay comparable.
- Store the model name dimension and chunk settings with every vector so mixed indexes can be detected.
- Cache embeddings by a hash of the chunk text plus model name to avoid paying for unchanged text.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- langchain-text-splitters provides RecursiveCharacterTextSplitter and token based splitters with chunk_size and chunk_overlap settings.
- sentence-transformers runs open models locally and offers quantize_embeddings for int8 and binary vectors and MatryoshkaLoss for training shrinkable models.
- FAISS from Meta offers scalar quantization product quantization and HNSW indexes for fast compressed search.
- Vector databases such as Qdrant Milvus Weaviate and pgvector support quantized or reduced precision vectors in their own ways.

### 8.2 Frameworks

RAG frameworks such as LlamaIndex and LangChain expose chunk size chunk overlap and the embedding model as settings. That makes it easy to rebuild an index with different settings and compare the results. The RAG and Vector Search part of the course covers these frameworks in depth.

### 8.3 Tools

The MTEB leaderboard on Hugging Face compares embedding models on many public tasks and is a good place to shortlist candidates. Final choices should still come from your own test queries measured with recall and MRR which the next lesson explains.

### 8.4 When to use each

Start with chunking when answers are cut off or too vague. Change the model when domain words are misunderstood. Reduce dimension or precision when memory latency or storage cost is the problem. Add caching when the same text is embedded again and again.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Embedding optimization can meaningfully improve search relevance response speed and infrastructure cost.
- Targeted tuning often finds real gains a default setup would never capture.

### 9.2 Drawbacks

- Some optimizations like dimension reduction trade some accuracy for speed and cost.
- Changing chunking strategy or model requires re-embedding and re-indexing existing content.

### 9.3 Trade-offs

Embedding optimization trades some upfront tuning effort and re-indexing cost for meaningfully better long-term performance.

### 9.4 Common mistakes

- Applying an optimization without evaluating whether it actually improved results.
- Changing chunking or the embedding model without re-embedding and re-indexing existing content.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice evaluates embedding quality speed and cost regularly applying targeted optimizations as real usage patterns emerge.

### 10.2 Optimization techniques

Test chunking size model choice and vector dimension against real evaluation metrics before committing to a change at scale.

### 10.3 Performance recommendations

Re-evaluate after every significant optimization to confirm it delivered the expected improvement.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's text-embedding-3-small and text-embedding-3-large accept a dimensions parameter so developers can request shorter vectors and trade a little accuracy for lower storage and faster search.

### 11.2 Google

Google's Gemini embedding models accept an output dimensionality setting that returns smaller vectors from the same model.

### 11.3 Pinecone

Pinecone lets developers choose the vector dimension and distance metric per index and supports hybrid dense plus sparse search for better relevance.

### 11.4 Cohere

Cohere's Embed v3 and later models can return int8 and binary embeddings directly through an embedding types option which cuts storage without a separate quantization step.

### 11.5 Qdrant

Qdrant supports scalar product and binary quantization and documents an oversampling plus rescoring pattern that keeps accuracy close to full precision.

### 11.6 Hugging Face Sentence Transformers

The sentence-transformers library documents embedding quantization and Matryoshka training so open models can be made smaller for production use.

### 11.7 Production architecture

A typical production architecture evaluates embedding performance regularly applies targeted optimizations and re-indexes content as needed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small benchmark that compares chunking settings and precision options and reports both cost and retrieval quality.

### 12.2 Step-by-step implementation

1. Write a chunking function with chunk size and overlap like the one in section 7.1.
2. Embed a small document set at two chunk sizes with any local sentence-transformers model you already have.
3. Write 20 test questions and note the chunk that answers each one.
4. Measure how often the right chunk lands in the top 5 for each setting.
5. Repeat with int8 vectors and record memory use next to the hit rate.

### 12.3 Production-ready approach

A production-ready approach evaluates before and after every optimization and plans re-indexing whenever chunking or the embedding model changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is search relevance quietly collapsing after a change because queries and stored documents were embedded with different models or different dimensions. Another is forgetting to normalise vectors after cutting them which skews dot product scores.

### 13.2 Debugging techniques

When relevance drops check the model name and dimension stored with the vectors against the ones used at query time. Then rerun your fixed test queries and compare against the last good run.

### 13.3 Monitoring

Monitor search relevance latency and storage cost over time watching for the effects of any optimization applied.

### 13.4 Logging

Log which chunking strategy model and dimension configuration were used supporting debugging after a change.

### 13.5 Security

Ensure re-indexing after an optimization change does not accidentally expose or lose access controls applied to the original content.

### 13.6 Cost optimization

Dimension reduction quantization and caching reduce storage and API cost. As an example 1 million 1536 dimension float32 vectors take about 6.1 GB while 512 dimension int8 vectors take about 0.5 GB.

---

## 14. Summary

### 14.1 Key takeaways

- Embedding optimization deliberately improves quality speed or cost rather than accepting default settings.
- Chunking model choice dimension and precision are the main levers and caching avoids paying twice.
- Shorten vectors only from Matryoshka trained models or through the API dimensions option.
- int8 usually keeps ranking almost unchanged while binary needs rescoring.
- Every optimization should be measured on the same test queries before and after.

### 14.2 Important points to remember

- Evaluate before and after applying any optimization.
- Re-embed and re-index existing content after a chunking or model change.
- The next lesson covers embedding evaluation measuring how well embeddings actually perform.

### 14.3 Quick revision

Embedding optimization deliberately improves quality speed or cost through better chunking model selection or dimension tuning. The next lesson covers embedding evaluation measuring how well embeddings actually perform.

