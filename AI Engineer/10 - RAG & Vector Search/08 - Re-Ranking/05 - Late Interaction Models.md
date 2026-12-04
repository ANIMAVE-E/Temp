# Late Interaction Models

*AI Engineer › RAG & Vector Search › Re-Ranking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/late-interaction-models

The previous lesson covered ColBERT a specific model that sits between bi-encoders and cross encoders. This lesson zooms out to late interaction models as a family. You will see what all of them share and how newer members such as ColPali and XTR change the recipe.

![Query and document encoded separately with interaction happening after encoding but before scoring a middle ground between bi and cross encoders](../images/late-interaction-models/1785845041524-684401203.png)

*This is exactly what late interaction models do: they sit between bi-encoders and cross-encoders in both design and trade-offs.*

---

## 1. Introduction

### 1.1 What is it?

A late interaction model encodes the query and the document separately into many vectors (usually one per token or one per image patch). It only compares the two sets of vectors at query time with a cheap scoring function such as MaxSim. Because documents never need the query to be encoded their vectors can be computed and stored ahead of time.

### 1.2 Why does it exist?

They exist because of a real gap. Bi-encoders are fast but squeeze a whole document into one vector and lose detail. Cross encoders keep all the detail but must run a full transformer for every query and document pair. Delaying the interaction until after encoding keeps document encoding offline while still matching at the token level.

### 1.3 Why should you learn it?

New multi-vector models appear every few months for text code and even PDF page images. If you understand the shared pattern you can judge any of them quickly by asking three questions. What does each vector represent? How is the score computed? How much does it cost to store?

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Preparing detailed notes on a topic ahead of time then comparing those detailed notes against a specific question only when it is asked is more efficient than redoing all the research from scratch each time. Late interaction models work the same way with token vectors.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants the accuracy benefits of comparing text in fine-grained detail without paying the full cost of processing query and document together from scratch every time. Late interaction models solve this by comparing precomputed token representations instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding late interaction as a general category it would be easy to think ColBERT is a one-off trick rather than an example of a broader reusable architectural pattern.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Late interaction | Query and document are encoded independently into many vectors and compared only after encoding |
| Early interaction | Query and document are fed into the model together so every layer can attend across both as in cross encoders |
| No interaction | Each side is pooled into one vector and compared with a single dot product as in plain bi-encoders |
| Multi-vector retrieval | Another name for late interaction retrieval because each document is stored as many vectors |
| MaxSim | The most common late interaction score: best match per query vector summed over all query vectors |

### 3.2 Fundamental principles

Early interaction used by cross encoders mixes query and document from the start. Late interaction encodes first and compares after. No interaction used by bi-encoders relies on single vector comparison.

![Interaction timing including early interaction cross encoders mixed from the start late interaction encode first compare after and no interaction bi-encoders single vector comparison](../images/late-interaction-models/1785792409617-452411161.png)

*This spectrum of interaction timing is exactly the framework that positions ColBERT covered in the previous lesson within the broader landscape of re-ranking architectures.*

### 3.3 Important components

- An encoder that produces one vector per token or per image patch for the query and for the document independently.
- A store for document vectors that is built offline. It is often compressed because it holds many vectors per document.
- A late interaction scoring function such as MaxSim applied only after both sides are encoded.
- Optionally a candidate generation step such as PLAID centroids or a single vector search that limits how many documents get full scoring.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Encode document tokens into vectors ahead of time independently of any specific query.
> - Encode query tokens into vectors at query time.
> - Compare query and document token vectors only after both are already encoded.
> - Aggregate these comparisons into a final relevance score for ranking.

### 4.2 Internal processing

The family keeps the same encode separately then match pattern but changes what the vectors are and how scoring is made cheaper. The table below lists well known members.

| Model | Year | What it changes |
|---|---|---|
| ColBERT | 2020 | The original. One 128 dimensional vector per token and MaxSim scoring |
| COIL | 2021 | Only compares query and document tokens that are the same word which makes it work like an inverted index with contextual vectors |
| ColBERTv2 and PLAID | 2022 | Residual compression cuts storage 6 to 10 times and PLAID uses centroids to prune candidates |
| XTR (Google) | 2023 | Trains the model so that the token retrieval stage alone finds the right documents which makes scoring cheaper |
| ColPali | 2024 | Applies late interaction to PDF page images. Each image patch gets a vector so no OCR or chunking is needed |
| MUVERA (Google) | 2024 | Turns a set of vectors into one fixed size vector for fast candidate search and then re-scores with full MaxSim |

![The late interaction family including ColBERT ColBERTv2 and other token-level variants](../images/late-interaction-models/1785792411096-477819721.png)

*ColBERT covered in the previous lesson is one specific well-known example within this broader family of late interaction architectures.*

### 4.3 Data flow

Document token vectors get precomputed then late interaction happens at query time producing a fast yet detailed comparison.

![Precomputing document token vectors applying late interaction at query time producing fast yet detailed comparison](../images/late-interaction-models/1785792412603-700130430.png)

*This precompute-then-compare pattern is exactly what defines the late interaction category as a whole not just the specific ColBERT model.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When fine-grained accuracy is genuinely needed teams can consider late interaction models generally or a full cross encoder if speed constraints allow it.

![Needing fine-grained accuracy leading to considering late interaction models generally or a full cross encoder if speed allows](../images/late-interaction-models/1785792414081-774288781.png)

*This decision framework generalizes the specific ColBERT choice covered in the previous lesson to the broader category of late interaction models.*

### 5.2 Component interaction

- Late interaction models sit between bi-encoders and cross encoders on the speed and accuracy spectrum. Both were covered earlier in this module.
- ColBERT covered in the previous lesson is the best known member of this family.
- Top-K selection covered in the next lesson decides how many results any re-ranker including a late interaction model should pass on.

### 5.3 Scalability considerations

Storage grows with the number of tokens not the number of documents so a late interaction index can be 10 times larger than a single vector index before compression. Compression such as ColBERTv2 residuals and candidate pruning such as PLAID or MUVERA are what make these models practical on millions of documents.

### 5.4 Where it fits in production

In production most teams use a late interaction model as a second stage. A cheap first stage such as BM25 or a bi-encoder fetches 100 candidates and the late interaction model re-ranks them. Teams with very large collections and strict accuracy needs move to full multi-vector retrieval inside an engine that supports it.

---

## 6. Examples

### 6.1 Beginner example

Take three models from this module and place each one on the spectrum. A plain sentence-transformers bi-encoder such as all-MiniLM-L6-v2 is no interaction because it pools tokens into one vector. ColBERTv2 is late interaction because it keeps token vectors and uses MaxSim. A cross encoder such as ms-marco-MiniLM-L-6-v2 is early interaction because query and passage go through the model together.

### 6.2 Intermediate example

The code in section 7 includes a small calculator that estimates index size for a bi-encoder a raw ColBERT index a compressed ColBERTv2 index and a cross encoder on the same 2 million passages.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Teams that search scanned PDFs such as insurance policies or bank statements have started using ColPali style models. Each page image is split into patches. Each patch gets a vector and MaxSim matches query tokens against patches. This avoids an OCR and chunking pipeline that often breaks on tables and charts.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first program compares no interaction (mean pooled vectors) with late interaction (MaxSim) on random 128 dimensional token vectors. One long document hides 8 tokens that closely match the query among 150 tokens. Another is a short document that is only broadly about the same theme.

```python
import numpy as np

rng = np.random.default_rng(42)
DIM = 128


def normalise(x):
    return x / np.linalg.norm(x, axis=-1, keepdims=True)


def maxsim(query_vecs, doc_vecs):
    return float((query_vecs @ doc_vecs.T).max(axis=1).sum())


def mean_pool(query_vecs, doc_vecs):
    q = normalise(query_vecs.mean(axis=0))
    d = normalise(doc_vecs.mean(axis=0))
    return float(q @ d)


query = normalise(rng.normal(size=(8, DIM)))

needle = normalise(rng.normal(size=(150, DIM)))
needle[70:78] = normalise(query + 0.4 * rng.normal(size=(8, DIM)))

topical = normalise(query.mean(axis=0) + 0.12 * rng.normal(size=(30, DIM)))

unrelated = normalise(rng.normal(size=(60, DIM)))

docs = {"long doc with exact answer": needle, "short doc on same theme": topical, "unrelated doc": unrelated}
print(f"{'document':28s} {'tokens':>6s} {'mean pool':>10s} {'maxsim':>8s}")
for name, vecs in docs.items():
    print(f"{name:28s} {len(vecs):6d} {mean_pool(query, vecs):10.3f} {maxsim(query, vecs):8.3f}")
```

Output:

```text
document                     tokens  mean pool   maxsim
long doc with exact answer      150      0.009    2.303
short doc on same theme          30      0.820    2.004
unrelated doc                    60     -0.130    1.565
```

Mean pooling drowns the 8 matching tokens in 142 unrelated ones so the long document scores almost zero. MaxSim finds those tokens and ranks it first. This is exactly the detail that late interaction keeps and single vectors lose.

The second program estimates index size for 2 million passages of about 120 tokens each.

```python
def index_size_gb(num_passages, avg_tokens):
    setups = {
        "Bi-encoder 768 dim float32": num_passages * 768 * 4,
        "ColBERT 128 dim float16 per token": num_passages * avg_tokens * 128 * 2,
        "ColBERTv2 2 bit residuals per token": num_passages * avg_tokens * 36,
        "Cross encoder (no vectors stored)": 0,
    }
    for name, size in setups.items():
        print(f"{name:38s} {size / 1e9:6.2f} GB")


index_size_gb(num_passages=2_000_000, avg_tokens=120)
```

Output:

```text
Bi-encoder 768 dim float32               6.14 GB
ColBERT 128 dim float16 per token       61.44 GB
ColBERTv2 2 bit residuals per token      8.64 GB
Cross encoder (no vectors stored)        0.00 GB
```

### 7.2 Code explanation

- normalise scales every vector to length 1 so a dot product equals cosine similarity.
- maxsim multiplies the query matrix by the transposed document matrix which gives every query token against every document token similarity in one step. It then takes the best value in each row and sums them.
- mean_pool averages the token vectors first which is what no interaction models effectively do.
- index_size_gb shows the real cost of late interaction. An uncompressed token index is 10 times bigger than the bi-encoder index while ColBERTv2 compression brings it close to the bi-encoder size.

### 7.3 Best coding practices

- Compute MaxSim with matrix multiplication rather than Python loops because it is far faster.
- Normalise vectors and use the same query and document encoding modes the model was trained with.
- Precompute and compress document vectors ahead of time.
- Benchmark any late interaction model against both a bi-encoder and a cross encoder on your own queries.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- colbert-ai the official Stanford ColBERT implementation with PLAID indexing.
- RAGatouille an easy wrapper for ColBERT indexing search and re-ranking.
- PyLate from LightOn for training and running many ColBERT style models.
- byaldi from Answer.AI a simple wrapper for ColPali style document image retrieval.

### 8.2 Frameworks

Vespa Qdrant and Weaviate can store several vectors per document and score them with MaxSim so late interaction does not need a separate search system. LangChain and LlamaIndex integrate with RAGatouille.

### 8.3 Tools

The BEIR benchmark measures zero shot text retrieval and is widely used to compare late interaction models with bi-encoders. The ViDoRe benchmark was released with ColPali to compare document image retrievers.

### 8.4 When to use each

Consider late interaction models generally whenever a bi-encoder alone lacks sufficient accuracy but a full cross encoder is too slow for the application.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps token level detail so exact names numbers and rare terms inside long documents are not averaged away.
- Documents are encoded offline so query time cost stays far below a cross encoder.
- The same pattern works for text and for document images.

### 9.2 Drawbacks

- Requires more storage than plain bi-encoders across the entire family of models.
- Generally more complex to implement and operate than simpler alternatives.

### 9.3 Trade-offs

Late interaction models as a category trade additional storage and complexity for a favorable middle-ground position on the speed-accuracy spectrum.

### 9.4 Common mistakes

- Treating ColBERT as a one off trick rather than as one member of an evolving family.
- Comparing models only on accuracy and ignoring index size and query latency.
- Running full multi-vector retrieval over millions of documents without compression or candidate pruning.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice frames retrieval and re-ranking model choices explicitly along the early late and no interaction spectrum for clearer decision-making.

### 10.2 Optimization techniques

Use compressed token vectors and a candidate pruning step. Re-rank a short candidate list instead of scoring the whole collection with MaxSim.

### 10.3 Performance recommendations

Benchmark specific late interaction implementations against the application's actual accuracy and latency requirements before committing.

---

## 11. Real Company Usage

### 11.1 Stanford

Stanford researchers created ColBERT (2020) and ColBERTv2 with PLAID (2022) which defined the modern late interaction recipe.

### 11.2 Google

Google researchers published XTR (2023) and MUVERA (2024). Both aim to make multi-vector retrieval nearly as cheap as single vector search.

### 11.3 Illuin Technology

Researchers from Illuin Technology and CentraleSupélec introduced ColPali in 2024 together with the ViDoRe benchmark for retrieving PDF pages directly from images.

### 11.4 Vespa

Vespa supports ColBERT style embeddings and MaxSim ranking natively and publishes guides for running late interaction at scale.

### 11.5 Jina AI

Jina AI released jina-colbert-v2 a multilingual late interaction model.

### 11.6 Answer.AI

Answer.AI released answerai-colbert-small-v1 a small ColBERT model and byaldi a wrapper that makes ColPali easy to try.

### 11.7 Production architecture

A typical advanced production system chooses a specific late interaction model weighing its storage and complexity cost against the accuracy benefit it provides.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Categorize a set of known retrieval and re-ranking models by interaction type and justify each categorization.

### 12.2 Step-by-step implementation

1. List several models covered throughout this module such as plain bi-encoders ColBERT and cross encoders.
2. For each identify whether it uses early late or no interaction.
3. Explain the reasoning behind each categorization based on how query and document are processed.
4. Discuss which category best fits a specific hypothetical application's speed and accuracy needs.

### 12.3 Production-ready approach

A production-ready approach explicitly documents which interaction category its chosen re-ranking model falls into making future architecture decisions easier to reason about.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are encoding a query in document mode (ColBERT style models add different markers and padding for queries and documents) forgetting to normalise vectors and comparing scores from two different models as if they were on the same scale.

### 13.2 Debugging techniques

If results look wrong print the per token MaxSim breakdown for one query and one document. It shows which query token matched which document token and usually reveals tokenisation or encoding mode problems quickly.

### 13.3 Monitoring

Monitor storage growth over time for any late interaction model in production since this cost compounds with token-level storage.

### 13.4 Logging

Log which specific interaction category and model variant is in use making architectural decisions traceable for future review.

### 13.5 Security

Ensure any late interaction model in production respects the same access control and filtering rules as other retrieval methods.

### 13.6 Cost optimization

Periodically reassess whether a late interaction model remains the right choice since newer model variants continue to emerge in this space.

---

## 14. Summary

### 14.1 Key takeaways

- Late interaction models compare precomputed token-level representations after encoding balancing speed and accuracy.
- ColBERT covered in the previous lesson is one well-known specific implementation of this broader category.
- The category sits between no interaction used by bi-encoders and early interaction used by cross encoders.

### 14.2 Important points to remember

- Frame retrieval and re-ranking model choices along the interaction timing spectrum for clearer reasoning.
- Stay aware of newer late interaction variants as this area continues to evolve.
- The next lesson covers top-K selection choosing how many results to keep after re-ranking.

### 14.3 Quick revision

Late interaction models compare precomputed token-level representations after encoding occupying a useful middle ground between no interaction bi-encoders and early interaction cross encoders with ColBERT as one well-known example. The next lesson covers top-K selection exploring how to choose how many results to keep after re-ranking completes.

