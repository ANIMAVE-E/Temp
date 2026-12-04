# Bi-Encoder

*AI Engineer › RAG & Vector Search › Re-Ranking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/bi-encoder

The previous lesson covered cross encoders which read the query and a document together in one pass. That joint reading is accurate but it cannot be done in advance. This lesson covers bi-encoders. A bi-encoder encodes the query and each document separately so the document side can be computed once and stored before any user ever types a question.

![A query and document each encoded separately then compared afterward fast but less precise](../images/bi-encoder/1785845038497-260164308.png)

*This is exactly what a bi-encoder does: it encodes query and document independently trading some precision for speed.*

---

## 1. Introduction

### 1.1 What is it?

A bi-encoder is a model that turns a piece of text into one fixed length vector. The query goes through the encoder on its own and each document goes through the encoder on its own. The two vectors are then compared with a cheap similarity function such as cosine similarity or a dot product. The query and the document never see each other inside the model. All the interaction happens in that final vector comparison.

The name comes from the two encoder paths. In a symmetric bi-encoder such as Sentence-BERT both paths share the same weights. In an asymmetric bi-encoder such as DPR the query encoder and the passage encoder are two different networks trained together. Both designs are called bi-encoders or dual encoders.

### 1.2 Why does it exist?

Bi-encoders exist because of a cost problem. A cross encoder must run the full model once for every query and document pair. A bi-encoder runs the model once per document at indexing time and only once per query at search time. The document vectors are reused for every future query. That is what makes search over millions of documents possible in milliseconds.

### 1.3 Why should you learn it?

The embedding models you used for dense retrieval in an earlier module are bi-encoders. Knowing how they are built and trained explains why they sometimes miss obvious matches. It also explains why production pipelines add a re-ranking stage on top of them and why the same model must be used for queries and documents.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Preparing a summary card for every book in a library ahead of time then just comparing a new request against these pre-made cards is much faster than rereading every book each time someone asks. Bi-encoders work the same way with document embeddings.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A search system needs to compare a query against millions of documents in milliseconds that a cross encoder simply cannot do fast enough. Bi-encoders solve this by precomputing document embeddings ahead of time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without bi-encoders fast large scale semantic search would not be practical. Comparing every query against every document jointly would cost one full model pass per document per query. Bi-encoders turn that into one model pass per query plus a vector search.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bi-encoder (dual encoder) | A model that encodes query and document separately into vectors that are compared with a fast similarity function |
| Independent encoding | The query and the document pass through the model without seeing each other |
| Pooling | Turning the per token outputs of a transformer into one vector usually by taking the mean of token vectors or the CLS token vector |
| Precomputation | Computing document embeddings once at indexing time and reusing them for every future query |
| Symmetric vs asymmetric | Symmetric models share one encoder for both sides. Asymmetric models use two encoders or add different prefixes for queries and documents |
| Contrastive training | Training that pulls a query vector towards its correct passage and pushes it away from wrong passages |
| In-batch negatives | Using the other passages in the same training batch as wrong answers for each query which makes contrastive training cheap |

### 3.2 Fundamental principles

A query goes through a query encoder producing a query vector. A document goes through a document encoder producing a document vector that is stored ahead of time. The two are compared afterwards. Inside each encoder a transformer produces one vector per token and a pooling step squeezes them into a single vector. Because everything about the document must fit into that one vector the model cannot focus on the parts of the document that matter for this particular query. This single vector bottleneck is the main reason bi-encoders are less precise than cross encoders.

![A query going through a query encoder producing a query vector and a document going through a document encoder producing a precomputed document vector compared afterward](../images/bi-encoder/1785792238736-468379896.png)

*This separate encoding is exactly what allows document vectors to be computed once and reused unlike the joint processing used by cross encoders covered in the previous lesson.*

### 3.3 Important components

- A query encoder and a document encoder. They are either one shared model or two models trained together.
- A pooling layer that turns token vectors into one embedding. Mean pooling and CLS pooling are the common choices.
- Precomputed document embeddings stored in a vector database covered in an earlier module.
- A fast similarity function such as cosine similarity or dot product. Use the one the model was trained with.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Encode all documents into vectors ahead of time and store them in a vector database.
> - When a query arrives encode it into a vector using the same or a matching encoder.
> - Compare the query vector against the precomputed document vectors using a fast similarity function.
> - Return the most similar documents as the ranked results.

### 4.2 Internal processing

Document vectors get computed once and stored ahead of time then reused for every future query. For 1 million documents a model with 384 dimensional float32 vectors needs about 1,000,000 × 384 × 4 bytes which is roughly 1.5 GB of vectors. That is small enough to fit in memory on one server. Only a document that changes needs to be encoded again.

Training is what makes the two vectors land close together for relevant pairs. Models are trained on pairs of a query and its correct passage. The loss rewards a high similarity for the correct passage and a low similarity for every other passage in the batch. In Sentence Transformers this loss is called MultipleNegativesRankingLoss. Larger batches give more negatives and usually better embeddings.

![Document vectors being computed once and stored ahead of time reused for every future query](../images/bi-encoder/1785792240294-911142131.png)

*This precomputation advantage is exactly what makes bi-encoders so much faster than cross encoders at query time.*

### 4.3 Data flow

A bi-encoder is very fast but slightly less precise. A cross encoder covered in the previous lesson is slower but more precise. In a typical pipeline the bi-encoder fetches the top 50 to 100 candidates from the whole collection and the cross encoder re-ranks only those.

![A bi-encoder being very fast but slightly less precise and a cross encoder being slower but more precise](../images/bi-encoder/1785792241779-824999607.png)

*This exact trade-off is why bi-encoders are typically used for fast initial retrieval while cross encoders are reserved for re-ranking a smaller pool.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Bi-encoder architecture is exactly what dense retrieval covered in an earlier module relies on. Dense retrieval is the task of finding relevant documents with embeddings. The bi-encoder is the model architecture that produces those embeddings.

![Dense retrieval covered in an earlier module relying on bi-encoder architecture](../images/bi-encoder/1785792243369-135112536.png)

*This connection confirms that dense retrieval and bi-encoders describe closely related ideas one focused on the retrieval task and the other on the model architecture that powers it.*

### 5.2 Component interaction

- Bi-encoders power dense retrieval covered in an earlier module and semantic search more broadly.
- They are typically used for fast first stage retrieval while cross encoders covered in the previous lesson handle more precise re-ranking.
- ColBERT covered in the next lesson keeps one vector per token instead of one per document. That gives a middle ground between these two architectures.

### 5.3 Scalability considerations

Bi-encoders scale extremely well to large datasets since document embeddings only need to be computed once and can be searched efficiently using ANN algorithms covered in an earlier module.

### 5.4 Where it fits in production

Bi-encoders fit into the first fast retrieval stage of nearly every production RAG pipeline often followed by cross encoder re-ranking.

---

## 6. Examples

### 6.1 Beginner example

The example below builds a toy bi-encoder with hand made 3 dimensional word vectors so you can run it without downloading a model. The dimensions roughly stand for money and damage and store. Each text is encoded on its own by averaging its word vectors which is mean pooling. The document matrix is built once and every query is scored with a single matrix product.

```python
import numpy as np

WORD_VECTORS = {
    "refund": [0.9, 0.1, 0.0], "refunds": [0.9, 0.1, 0.1], "money": [0.8, 0.0, 0.1],
    "back": [0.6, 0.1, 0.2], "processed": [0.5, 0.0, 0.3], "damaged": [0.3, 0.8, 0.0],
    "broken": [0.3, 0.9, 0.0], "items": [0.2, 0.5, 0.1], "packaging": [0.1, 0.6, 0.2],
    "store": [0.0, 0.0, 0.9], "hours": [0.0, 0.1, 0.9], "open": [0.0, 0.0, 0.8],
}

def encode(text):
    words = [w for w in text.lower().split() if w in WORD_VECTORS]
    vector = np.mean([WORD_VECTORS[w] for w in words], axis=0)
    return vector / np.linalg.norm(vector)

documents = ["Refunds processed in 7 days", "Damaged items need packaging", "Store hours 9 to 5"]
doc_matrix = np.stack([encode(d) for d in documents])
print("Stored matrix shape:", doc_matrix.shape)

for query in ["money back", "broken items", "when is the store open"]:
    scores = doc_matrix @ encode(query)
    best = int(np.argmax(scores))
    print(f"{query:24} -> {documents[best]:30} score={scores[best]:.3f}")
```

Output:

```text
Stored matrix shape: (3, 3)
money back               -> Refunds processed in 7 days    score=0.998
broken items             -> Damaged items need packaging   score=0.996
when is the store open   -> Store hours 9 to 5             score=0.998
```

Notice that money back matched the refund document with no shared word. The match comes from the vectors not from keywords. Also notice that encode is never called on a query and a document together.

### 6.2 Intermediate example

This example estimates model time for a bi-encoder and a cross encoder over one million documents. It assumes one forward pass costs about 2 ms. Real numbers depend on the model and the hardware but the ratio is what matters.

```python
num_docs = 1_000_000
ms_per_forward_pass = 2

bi_encoder_indexing_hours = num_docs * ms_per_forward_pass / 1000 / 3600
bi_encoder_query_ms = 1 * ms_per_forward_pass
cross_encoder_query_hours = num_docs * ms_per_forward_pass / 1000 / 3600
rerank_top_100_ms = 100 * ms_per_forward_pass

print(f"Bi-encoder one time indexing : {bi_encoder_indexing_hours:.2f} hours")
print(f"Bi-encoder per query         : {bi_encoder_query_ms} ms of model time plus a vector search")
print(f"Cross encoder over all docs  : {cross_encoder_query_hours:.2f} hours per query")
print(f"Cross encoder on top 100     : {rerank_top_100_ms} ms per query")
```

Output:

```text
Bi-encoder one time indexing : 0.56 hours
Bi-encoder per query         : 2 ms of model time plus a vector search
Cross encoder over all docs  : 0.56 hours per query
Cross encoder on top 100     : 200 ms per query
```

The bi-encoder pays the half hour once. The cross encoder would pay it on every single query. That is why the cross encoder is only used on the small candidate list that the bi-encoder returns.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Large scale semantic search systems use bi-encoders for their first retrieval stage. Document embeddings are computed in a batch job and stored in an approximate nearest neighbour index. At query time only the query is encoded and the index returns the closest vectors in a few milliseconds even across millions of documents.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using the Sentence Transformers library. The first run downloads the all-MiniLM-L6-v2 model which is about 90 MB. encode_document and encode_query are used so that the code stays correct if you later switch to a model that needs different prompts for queries and documents.

```python
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("all-MiniLM-L6-v2")

documents = [
    "Refunds are processed within 30 days",
    "Store hours are 9 AM to 5 PM",
    "Damaged items require the original packaging",
]
doc_vectors = model.encode_document(documents, normalize_embeddings=True)

def bi_encoder_search(query, top_k=2):
    query_vector = model.encode_query(query, normalize_embeddings=True)
    scores = model.similarity(query_vector, doc_vectors)[0]
    top = scores.argsort(descending=True)[:top_k]
    return [(documents[i], round(float(scores[i]), 3)) for i in top]

print(doc_vectors.shape)
for doc, score in bi_encoder_search("refund policy"):
    print(score, doc)
```

This prints (3, 384) because the model produces 384 dimensional vectors. The refunds document comes first with the highest score followed by a lower scoring second document. Exact scores can vary slightly across library versions.

### 7.2 Code explanation

- Document vectors get computed once outside the search function. This is the precomputation advantage of bi-encoders.
- The query gets encoded separately at search time. model.similarity uses the similarity function the model was configured with which is cosine similarity for this model.
- normalize_embeddings=True makes every vector unit length so cosine similarity and dot product give the same ranking.
- In a real system doc_vectors would live in a vector database and the argsort would be replaced by an ANN search.

### 7.3 Best coding practices

- Precompute and store document embeddings once and update them only when the underlying content changes.
- Pair bi-encoders with an efficient ANN algorithm covered in an earlier module for fast search at scale.
- Follow the model card for query and document prefixes. E5 models expect query: and passage: prefixes and many newer models use prompts that encode_query and encode_document apply for you.
- Encode documents in batches on a GPU when indexing large collections.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers providing widely used pretrained bi-encoder models and training losses.
- Hugging Face hosts open bi-encoder models such as the E5 BGE and GTE families. The MTEB leaderboard compares them.
- OpenAI Cohere and Google offer embedding APIs that work as bi-encoders. You send text and get one vector back.

### 8.2 Frameworks

Vector databases such as FAISS Qdrant Milvus and pgvector store and search bi-encoder embeddings. Frameworks such as LangChain and LlamaIndex wrap embedding models behind a common interface so you can swap one bi-encoder for another.

### 8.3 Tools

Benchmarks like BEIR and MTEB help compare bi-encoder model quality across domains and tasks. Always confirm the result on a small labelled set of your own queries because leaderboard rank does not always carry over to your data.

### 8.4 When to use each

Use bi-encoders for fast initial retrieval across large datasets. Use cross encoders covered in the previous lesson for precise re-ranking of a smaller pool.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely fast at query time since document embeddings are precomputed.
- Scales well to millions or billions of documents when paired with efficient ANN search.

### 9.2 Drawbacks

- Less precise than cross encoders since query and document never interact directly during encoding.
- Can miss subtle relevance signals that only emerge from jointly comparing query and document.

### 9.3 Trade-offs

Bi-encoders trade some accuracy for dramatic speed gains making them ideal for fast retrieval but less ideal for final precise ranking.

### 9.4 Common mistakes

- Using a bi-encoder alone for final ranking when accuracy matters and skipping re-ranking entirely.
- Encoding queries and documents with different models or different versions of the same model. The vectors then live in different spaces and the scores mean nothing.
- Forgetting the query and passage prefixes that asymmetric models such as E5 were trained with.
- Feeding documents longer than the model's maximum sequence length. The extra text is silently cut off so chunk long documents first.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice pairs bi-encoders for fast retrieval with cross encoders covered in the previous lesson for precise re-ranking. Teams usually start with a strong open or API embedding model and fine-tune it on their own query and passage pairs only if evaluation shows a gap.

### 10.2 Optimization techniques

Precompute and cache document embeddings updating them only when content actually changes to keep search fast and efficient.

### 10.3 Performance recommendations

Pair bi-encoders with an efficient ANN algorithm covered in an earlier module keeping search latency low at large scale.

---

## 11. Real Company Usage

### 11.1 Meta

Facebook AI Research published Dense Passage Retrieval (DPR) in 2020. DPR uses two BERT encoders one for questions and one for passages trained with in-batch negatives. It beat BM25 on several open domain question answering benchmarks and became a standard bi-encoder baseline.

### 11.2 Sentence-BERT

The Sentence-BERT paper from UKP Lab at TU Darmstadt (2019) showed that finding the most similar pair among 10,000 sentences took about 65 hours with BERT used as a cross encoder and about 5 seconds with a siamese bi-encoder. The Sentence Transformers library grew out of that work.

### 11.3 Google

Google released dual encoder models such as the Universal Sentence Encoder and GTR. Its Gemini and Vertex AI embedding APIs accept a task type such as RETRIEVAL_QUERY or RETRIEVAL_DOCUMENT so the same model can encode each side the way it was trained.

### 11.4 Microsoft

Microsoft researchers released the E5 family of open embedding models. E5 is an asymmetric bi-encoder in practice because queries must start with query: and documents with passage:.

### 11.5 OpenAI

OpenAI's embedding models such as text-embedding-3-small return one vector per input text. They are used as bi-encoders for semantic search and RAG with the vectors stored in a vector database.

### 11.6 Cohere

Cohere's Embed models take an input_type of search_query or search_document. Cohere also sells a separate Rerank model which reflects the same bi-encoder then cross encoder pipeline taught in this module.

### 11.7 Production architecture

A typical production RAG system uses a bi-encoder for fast initial retrieval of 50 to 100 candidates. A cross encoder then re-ranks them and the top few go into the LLM prompt.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a bi-encoder based search system and measure its speed compared to a cross encoder scoring the same candidates.

### 12.2 Step-by-step implementation

1. Precompute embeddings for a set of one thousand documents using a bi-encoder.
2. Implement fast search using cosine similarity against these precomputed embeddings.
3. Time how long it takes to search versus scoring the same documents with a cross encoder.
4. Compare the resulting rankings for accuracy differences.

### 12.3 Production-ready approach

A production-ready approach uses a bi-encoder for fast retrieval across the full dataset then applies cross encoder re-ranking only to the top candidates.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is re-embedding queries with a newer model while the stored document vectors still come from the old model. Search keeps returning results but their quality quietly drops.

### 13.2 Debugging techniques

If search results look poor first verify that the same model version and the same prefixes are used for documents and queries. Then look at the top results for a few failing queries. If the right document is in the top 100 but not in the top 5 add a re-ranker. If it is not in the top 100 at all try hybrid search or a better embedding model.

### 13.3 Monitoring

Monitor embedding computation time and search latency separately identifying where bottlenecks actually occur.

### 13.4 Logging

Log the bi-encoder model version used for stored embeddings making future migrations and debugging much easier.

### 13.5 Security

Ensure bi-encoder search results respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

Precomputing document embeddings once rather than recomputing them per query significantly reduces compute cost at scale.

---

## 14. Summary

### 14.1 Key takeaways

- A bi-encoder encodes query and document separately enabling fast comparison using precomputed embeddings.
- It powers dense retrieval and fast semantic search both covered in earlier modules.
- It trades some accuracy for dramatic speed gains compared to cross encoders.

### 14.2 Important points to remember

- Precompute and cache document embeddings for efficient fast search.
- Pair bi-encoders with cross encoder re-ranking for the best overall accuracy.
- The next lesson covers ColBERT a middle ground between bi-encoders and cross encoders.

### 14.3 Quick revision

A bi-encoder encodes query and document separately allowing document embeddings to be precomputed and reused making search extremely fast at some cost to precision. The next lesson covers ColBERT exploring a middle ground architecture that balances the speed of bi-encoders with the accuracy of cross encoders.

