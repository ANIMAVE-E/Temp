# Chunk Size Optimization

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/chunk-size-optimization

The previous lesson covered chunk overlap sharing content across chunk boundaries. This final lesson of the Chunking module covers chunk size optimization tuning chunk size itself to get the best possible retrieval results.

![Too small a chunk losing context and too large a chunk hurting retrieval precision tuned to a balanced optimal size](../images/chunk-size-optimization/1785844691398-9861837.png)

*This is exactly what chunk size optimization does: it finds the sweet spot between too small and too large.*

---

## 1. Introduction

### 1.1 What is it?

Chunk size optimization is the process of testing and adjusting chunk size to find the setting that produces the best actual retrieval quality for a specific application.

### 1.2 Why does it exist?

Chunk size optimization exists because the ideal chunk size varies by content type and use case and only real testing can reveal what actually works best for a specific situation.

### 1.3 Why should you learn it?

Chunk size optimization turns everything covered throughout this module into a concrete testable tunable process rather than a one-time guessed decision.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adjusting a recipe's ingredient amounts through repeated tasting and tweaking rather than guessing once and never revisiting it leads to a much better final result. Chunk size optimization applies this same iterative tested approach to tuning a RAG pipeline.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team picked a chunk size early in development without testing it and later discovers retrieval quality is mediocre. Chunk size optimization solves this by systematically testing different sizes against real representative queries.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without deliberate optimization a chunk size chosen by guesswork alone can quietly limit a RAG system's retrieval quality far below what it could actually achieve.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chunk size optimization | Testing and tuning chunk size for the best retrieval results |
| Evaluation query | A representative test question with a known correct answer used to measure retrieval quality |
| Hit rate at k | The share of evaluation queries where a chunk containing the right answer appears in the top k results |
| Max sequence length | The largest input an embedding model reads. Text beyond it is silently cut off |

### 3.2 Fundamental principles

A very small chunk size is precise but has little context so an answer can get split across chunks. A very large chunk size keeps context but mixes many topics into one vector so matching becomes blurry and the language model receives more noise. A balanced chunk size keeps one complete idea per chunk.

There is also a hard upper limit. Every embedding model has a maximum input length. For example all-MiniLM-L6-v2 reads at most 256 tokens and many newer models read 512 or 8192 tokens. Any text beyond that limit is silently truncated so the end of a long chunk never makes it into the vector at all. Your chunk size should always stay under the embedding model's limit.

![A very small chunk size being precise but with little context a very large chunk size being contextual but imprecise and a balanced chunk size achieving both](../images/chunk-size-optimization/1785787320232-992073731.png)

*Finding this balanced point is exactly what chunk size optimization sets out to do.*

### 3.3 Important components

- A range of candidate chunk sizes to test against.
- A set of representative evaluation queries reflecting real usage.
- A retrieval quality metric covered in more depth in a later module to measure results objectively.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a range of candidate chunk sizes to test.
> - Chunk the same document set using each candidate size.
> - Run a set of representative evaluation queries against each version.
> - Compare retrieval quality across sizes and adopt the one that performs best.

### 4.2 Internal processing

The optimization process tries a chunk size measures retrieval quality and checks if it is good enough. If not it tries another size and repeats until a satisfactory chunk size is found.

![Trying a chunk size measuring retrieval quality checking if good enough and repeating if not until finding a satisfactory chunk size](../images/chunk-size-optimization/1785787321600-939482084.png)

*This iterative loop is exactly how chunk size optimization systematically converges on the best setting for a specific application.*

### 4.3 Data flow

The same source documents flow through the chunking pipeline multiple times once per candidate chunk size and evaluation results flow back to guide the final choice.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered chunking splitting text into retrievable pieces from fixed chunking through this final optimization step. The next module covers embeddings converting these chunks into searchable vectors.

![This module covering chunking splitting text into retrievable pieces and the next module covering embeddings converting chunks into searchable vectors](../images/chunk-size-optimization/1785787326083-929571058.png)

*Embeddings covered next are exactly what turns the well-optimized chunks from this module into something a vector database can actually search.*

### 5.2 Component interaction

- Chunk size optimization ties together every chunking strategy covered throughout this module from fixed to hierarchical to contextual.
- It depends on the retrieval quality metrics covered in more depth in the Evaluation module later in this category.
- Embeddings covered in the next module are what most retrievers use to score chunks so the best chunk size can change when you switch embedding models. Rerun the experiment after such a switch.

### 5.3 Scalability considerations

Testing multiple chunk sizes at scale requires re-chunking and re-embedding the document set several times. To keep this affordable run the sweep on a representative sample such as a few hundred documents and 50 to 100 evaluation questions rather than the full corpus.

### 5.4 Where it fits in production

Production teams typically run chunk size optimization once during initial development and periodically revisit it as content or usage patterns evolve significantly.

---

## 6. Examples

### 6.1 Beginner example

Testing three different chunk sizes against a handful of test questions and comparing which one retrieves the most relevant results.

The full code for this experiment is in section 7.1. It uses TF-IDF as a simple stand in for a retriever so it runs offline in a second. Here are its results on a small e-commerce help document with eight test questions and 20 percent overlap:

| Chunk size | Chunks | Hit rate at 1 | Words sent to the LLM |
|---|---|---|---|
| 8 words | 26 | 0.25 | 8 |
| 16 words | 14 | 0.62 | 16 |
| 32 words | 7 | 0.50 | 31 |
| 64 words | 4 | 0.75 | 64 |

Read the result as a trade off. Eight words is too small: answers get cut and the hit rate is poor. Sixty four words finds the most answers but sends four times as much text as sixteen words for each question. Also note the dip at 32 words. Results are not always smooth which is exactly why you test instead of guessing.

### 6.2 Intermediate example

Running a systematic chunk size sweep across a real document set measuring retrieval quality with proper evaluation metrics.

In a real pipeline you swap the TF-IDF retriever for the embedding model you plan to use in production and usually look at the top 3 to 5 chunks instead of only the first. The function below is the embedding version. It downloads a small model the first time it runs.

```python
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("all-MiniLM-L6-v2")
print("max tokens per chunk:", model.max_seq_length)

def embedding_hit_rate(chunks, eval_set, k=3):
    chunk_vecs = model.encode(chunks, normalize_embeddings=True)
    hits = 0
    for question, answer in eval_set:
        q_vec = model.encode(question, normalize_embeddings=True)
        scores = chunk_vecs @ q_vec
        top_k = scores.argsort()[::-1][:k]
        if any(answer in chunks[i] for i in top_k):
            hits += 1
    return hits / len(eval_set)
```

Run it for each candidate chunk size such as 128, 256 and 512 tokens with the same evaluation set. Keep every other setting fixed so the only thing changing is the chunk size.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Public experiments show why testing matters. Microsoft's Azure AI Search team published retrieval tests in which 512 token chunks with 25 percent overlap performed better than smaller and larger sizes on their datasets. LlamaIndex published an evaluation where 1024 token chunks gave the best balance of faithfulness and relevancy on its test documents. The two results differ because the content and models differ. Your own data decides.

---

## 7. Code Implementation

### 7.1 Complete implementation

A common shortcut is to compare only the single best cosine score for each chunk size. That is misleading because a tiny chunk that repeats the question's words can score high without containing the answer. A proper test checks whether the retrieved chunk actually contains the known answer. Here is a complete version that does that and also tracks overlap.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

document = (
    "Refunds for prepaid orders are credited to the original UPI or card within 5 business days. "
    "Cash on delivery refunds go to your bank account after you share the account number and IFSC code. "
    "A return request must be raised within 7 days of delivery from the Orders page. "
    "Electronics can be returned only if the seal is unbroken. "
    "Our support team is available from 9 AM to 9 PM on all days including Sunday. "
    "You can reach support by chat in the app or by email at the help desk. "
    "Delivery is free for orders above 499 rupees and costs 40 rupees otherwise. "
    "Orders placed before 2 PM are shipped the same day from the Pune warehouse. "
    "Gift cards cannot be refunded or exchanged for cash. "
    "Prime members get early access to sales and free express delivery. "
    "Invoices can be downloaded as PDF from the order details screen. "
    "Damaged items must be reported with photos within 48 hours of delivery. "
    "EMI is available on credit cards for orders above 3000 rupees. "
    "Wallet balance expires one year after it is added."
)

eval_set = [
    ("How many days does a prepaid refund take?", "within 5 business days"),
    ("What details are needed for a cash on delivery refund?", "IFSC code"),
    ("Can I return a phone with a broken seal?", "seal is unbroken"),
    ("What are the support timings?", "9 AM to 9 PM"),
    ("Is delivery free?", "above 499 rupees"),
    ("When is my order shipped?", "before 2 PM"),
    ("How do I report a damaged item?", "within 48 hours"),
    ("Can I pay in EMI?", "above 3000 rupees"),
]

def chunk_words(text, size, overlap=0):
    words = text.split()
    step = size - overlap
    return [" ".join(words[i:i + size]) for i in range(0, len(words), step)]

def hit_rate(chunks, eval_set, k=1):
    vectorizer = TfidfVectorizer().fit(chunks)
    chunk_vecs = vectorizer.transform(chunks)
    hits, words_sent = 0, 0
    for question, answer in eval_set:
        scores = cosine_similarity(vectorizer.transform([question]), chunk_vecs)[0]
        top_k = scores.argsort()[::-1][:k]
        if any(answer in chunks[i] for i in top_k):
            hits += 1
        words_sent += sum(len(chunks[i].split()) for i in top_k)
    return hits / len(eval_set), words_sent / len(eval_set)

for size in [8, 16, 32, 64]:
    chunks = chunk_words(document, size, overlap=size // 5)
    rate, words = hit_rate(chunks, eval_set)
    print(f"size={size:>2} words  chunks={len(chunks):>2}  hit_rate@1={rate:.2f}  words_sent={words:.0f}")
```

Output:

```text
size= 8 words  chunks=26  hit_rate@1=0.25  words_sent=8
size=16 words  chunks=14  hit_rate@1=0.62  words_sent=16
size=32 words  chunks= 7  hit_rate@1=0.50  words_sent=31
size=64 words  chunks= 4  hit_rate@1=0.75  words_sent=64
```

### 7.2 Code explanation

- chunk_words splits by words with a 20 percent overlap so the sweep also respects what the previous lesson taught.
- eval_set pairs each question with a phrase that must appear in the right chunk. This turns retrieval quality into a number you can compare.
- hit_rate returns two numbers: how often the answer is retrieved and how many words the language model would receive. You need both to choose a size.
- TfidfVectorizer is fitted on the chunks themselves. Swap it for an embedding model to get results that match production.

### 7.3 Best coding practices

- Test chunk size against a diverse set of realistic queries not just a single example.
- Combine chunk size testing with the retrieval quality metrics covered in more depth in a later module.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ragas and DeepEval provide retrieval metrics such as context precision and context recall that you can compare across chunk sizes.
- LangChain text splitters (langchain_text_splitters) and LlamaIndex node parsers make it easy to rebuild chunks at different sizes.
- Token counters such as tiktoken or the embedding model's own tokenizer to measure chunk size in tokens rather than characters.

### 8.2 Frameworks

Evaluation frameworks help automate the process of testing multiple chunk sizes against a consistent set of evaluation queries.

### 8.3 Tools

Experiment tracking tools such as MLflow or a simple spreadsheet help you record each run with its chunk size, overlap, embedding model and scores so you can compare them later.

### 8.4 When to use each

Run chunk size optimization early in a project's development and revisit it whenever content type or usage patterns change significantly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces a chunk size genuinely tuned to real retrieval quality rather than guessed arbitrarily.
- Reveals how sensitive a specific application actually is to chunk size choices.

### 9.2 Drawbacks

- Requires meaningful compute to re-chunk and re-embed a document set across multiple candidate sizes.
- The optimal size found for one content type may not transfer well to a very different one.

### 9.3 Trade-offs

Short FAQ answers work well with smaller chunks while long narrative explanations need larger chunks to preserve the flow of connected ideas.

![Short FAQ answers working well with smaller chunks and long narrative explanations needing larger chunks to preserve flow](../images/chunk-size-optimization/1785787322920-60706974.png)

*This dependence on content type is exactly why chunk size optimization needs to happen for each specific application rather than relying on one universal answer.*

### 9.4 Common mistakes

- Assuming one chunk size found for one project will transfer perfectly to a very different content type.
- Skipping optimization entirely and relying on a default value without any real testing.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tests several candidate chunk sizes against representative queries before committing to one for production.

### 10.2 Optimization techniques

Combine chunk size testing with overlap testing covered in the previous lesson since both parameters interact with each other.

### 10.3 Performance recommendations

Check that the chosen chunk size multiplied by the number of retrieved chunks still fits comfortably within the language model's context window along with the system prompt and the question. For example 5 chunks of 512 tokens add about 2,560 tokens to every request.

A chosen chunk size needs to fit within the model's context window. If it fits it is safe to use. If not the chunk size or the number of retrieved chunks needs to be reduced.

![A chosen chunk size being checked against the model's context window being safe to use if it fits or needing reduction if it does not](../images/chunk-size-optimization/1785787324621-833251377.png)

*This final compatibility check ensures the optimized chunk size actually works within the practical limits of the language model being used.*

---

## 11. Real Company Usage

### 11.1 Google Vertex AI RAG Engine

Vertex AI RAG Engine exposes chunk_size and chunk_overlap when files are imported into a corpus so teams can rebuild a corpus with different settings and compare results.

### 11.2 OpenAI file search

OpenAI vector stores accept a static chunking strategy where max_chunk_size_tokens can be set between 100 and 4096 tokens. The default is 800 tokens with 400 tokens of overlap.

### 11.3 Microsoft Azure AI Search

Microsoft's Azure AI Search team published benchmark results comparing chunk sizes and overlaps and reported that 512 token chunks with 25 percent overlap worked best on their test sets.

### 11.4 LlamaIndex

LlamaIndex published a chunk size evaluation that compared sizes from 128 to 2048 tokens using faithfulness and relevancy scores and found 1024 tokens worked best for its documents.

### 11.5 Amazon Bedrock Knowledge Bases

Bedrock Knowledge Bases let you choose fixed size, hierarchical or semantic chunking with a configurable maximum token count so chunk size can be tuned per knowledge base.

### 11.6 Anthropic contextual retrieval

Anthropic's contextual retrieval write up reports results on chunks of a few hundred tokens and notes that chunk size, boundaries and overlap all affect retrieval performance, which is why it recommends evaluating these choices on your own data.

### 11.7 Production architecture

A typical production system documents and periodically revisits its chunk size choice retesting whenever content type or usage patterns shift meaningfully.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run a systematic chunk size optimization experiment on a real document set and select the best-performing size.

### 12.2 Step-by-step implementation

1. Choose three or four candidate chunk sizes to test.
2. Chunk the same document set using each candidate size.
3. Run a set of representative evaluation queries against each version.
4. Compare results and select the chunk size that performs best overall.

### 12.3 Production-ready approach

A production-ready approach documents the chunk size optimization process and results clearly making it easy to revisit and retest as the application evolves.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is choosing a chunk size larger than the embedding model's maximum input length. The model silently drops the extra text so facts at the end of each chunk can never be found. Another is measuring chunk size in characters while the model limit is in tokens.

### 13.2 Debugging techniques

If retrieval quality degrades over time consider whether the content has changed enough to warrant re-running chunk size optimization.

### 13.3 Monitoring

Monitor retrieval quality metrics continuously treating a sustained decline as a signal to revisit chunk size and overlap settings.

### 13.4 Logging

Log the chunk size and overlap settings used for each ingestion run supporting clear historical comparison over time.

### 13.5 Security

Ensure chunk size changes do not accidentally affect how access control metadata gets applied across the knowledge base.

### 13.6 Cost optimization

A well-optimized chunk size directly reduces wasted retrieval and generation costs by ensuring the language model receives focused relevant context.

---

## 14. Summary

### 14.1 Key takeaways

- Chunk size optimization tests and tunes chunk size for the best actual retrieval quality.
- The ideal chunk size depends heavily on the specific content type and use case.
- It should be revisited whenever content or usage patterns change significantly.

### 14.2 Important points to remember

- This wraps up the Chunking module covering why chunking matters through this final optimization step.
- Always verify the final chunk size fits comfortably within the language model's context window.
- The next module covers embeddings converting these optimized chunks into searchable vectors.

### 14.3 Quick revision

Chunk size optimization tests and tunes chunk size against real retrieval quality since the ideal size depends heavily on the specific content type and use case rather than any universal default. This wraps up the Chunking module. The next module covers embeddings exploring how these carefully chunked pieces get converted into searchable vectors.

