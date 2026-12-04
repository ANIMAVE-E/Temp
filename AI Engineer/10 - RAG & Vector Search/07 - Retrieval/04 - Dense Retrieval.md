# Dense Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/dense-retrieval

The previous lesson covered hybrid search combining semantic and keyword search together. This lesson looks more closely at dense retrieval the technique that powers the semantic side of that combination.

![A query matched using dense embedding vectors capturing semantic similarity](../images/dense-retrieval/1785844972223-464396038.png)

*This is exactly what dense retrieval does: it uses dense vectors to find results that are semantically similar.*

---

## 1. Introduction

### 1.1 What is it?

Dense retrieval represents every query and every document as a dense embedding vector and finds relevant documents by vector similarity. Dense means almost every position in the vector holds a non-zero learned value. A typical model outputs 384 768 or 1024 numbers per text and no single number means a specific word.

Semantic search from the start of this module is what the user experiences. Dense retrieval is the machinery underneath it: a trained encoder a vector index and a similarity function.

### 1.2 Why does it exist?

Sparse methods like BM25 can only match words that appear in both query and document. In 2020 the Dense Passage Retrieval paper (DPR) from Facebook AI showed that two BERT encoders trained on question and passage pairs could beat BM25 on open domain question answering. Since then trained dense retrievers have become the default first stage in most RAG pipelines.

### 1.3 Why should you learn it?

At this point you can already call an embedding model. To debug and improve a RAG system you also need to know how these models are trained why they fail on rare terms and when fine-tuning on your own data pays off. This lesson covers exactly that and prepares you for sparse retrieval in the next lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Describing a person using many small overlapping details like height tone of voice and posture together builds a full picture. Dense retrieval represents meaning the same way spreading it across every dimension of a vector.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A search system needs to capture subtle nuanced meaning that simple keyword matching cannot represent. Dense retrieval solves this by encoding rich meaning into dense embedding vectors.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without dense retrieval a system can only match shared words. Questions phrased the way people actually talk such as what to do if my parcel shows delivered but I never got it would rarely reach the right policy page. Dense retrievers learn these connections from millions of real question and answer pairs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dense retrieval | Finding results using dense embedding vectors and similarity search |
| Dense vector | A vector where most or all dimensions hold non-zero learned values |
| Dual encoder (bi-encoder) | Two encoders or one shared encoder that embed queries and documents separately so document vectors can be precomputed |
| Contrastive training | Training that pulls matching query and document vectors together and pushes non-matching ones apart |
| In-batch negatives | Using the other documents in the same training batch as wrong answers for each query |
| Hard negative | A wrong document that looks very similar to the right one and teaches the model fine distinctions |
| Asymmetric retrieval | Short queries matched against long passages. Some models need query and passage prefixes for this |

### 3.2 Fundamental principles

Text like comfortable running shoes passes through a dense embedding model producing a dense vector where every dimension holds part of the overall meaning.

![Text comfortable running shoes passing through a dense embedding model producing a dense vector where every dimension holds meaning](../images/dense-retrieval/1785791017216-992922407.png)

*This dense distributed representation is exactly what distinguishes dense retrieval from the sparse vectors covered in the next lesson.*

### 3.3 Important components

- A dense embedding model covered in an earlier module converting text into dense vectors.
- A dual encoder architecture often used to separately encode queries and documents.
- A similarity function such as cosine similarity comparing dense vectors for relevance.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Encode all documents into dense vectors ahead of time and store them in a vector database.
> - When a query arrives encode it into a dense vector using the same or a matching encoder.
> - Compare the query vector against stored document vectors using a similarity function.
> - Return the most similar documents as the retrieval results.

### 4.2 Internal processing

A dual encoder runs the query encoder once per query and the document encoder once per document at indexing time. Relevance is the dot product or cosine similarity of the two vectors. Because documents never see the query during encoding the whole corpus can be embedded in advance which is what makes dense retrieval fast enough for millions of documents.

The price is that all meaning must be squeezed into one fixed vector. Cross-encoders which read the query and document together are more accurate but too slow for first stage retrieval. You will meet them in the re-ranking module.

![A dual encoder architecture with a query encoder producing a query vector and a document encoder producing a document vector compared for similarity](../images/dense-retrieval/1785791018770-647837681.png)

*This dual encoder setup is a common architecture choice for dense retrieval allowing documents to be encoded once and reused across many queries.*

### 4.3 Data flow

Documents flow through chunking and the document encoder into the vector index. Queries flow through the query encoder and an ANN search over that index. The top results flow either to the user or to the next stage such as fusion or re-ranking.

Dense retrieval is the technical foundation of semantic search covered earlier in this module.

![Dense retrieval powering semantic search covered earlier](../images/dense-retrieval/1785791020706-263830316.png)

*This direct connection makes clear that semantic search and dense retrieval describe the same underlying idea from slightly different angles.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Dense retrievers are trained with a contrastive objective. Each training example is a query and a relevant passage. In a batch of B pairs every query has one correct passage and B minus 1 wrong ones taken from the other pairs. The loss is a softmax cross entropy over the similarity scores so the model learns to give the correct pair the highest score.

Adding hard negatives such as passages that BM25 ranks high but are not correct makes the model much sharper. The picture shows the effect of this objective.

![A training objective pulling relevant pairs closer together and pushing irrelevant pairs further apart](../images/dense-retrieval/1785791022324-180295561.png)

*This training objective is exactly what teaches a dense retrieval model to produce embeddings that are useful for finding genuinely relevant matches.*

### 5.2 Component interaction

- Dense retrieval relies on the embedding models covered in an earlier module to produce its vectors.
- It uses the vector databases and ANN algorithms both covered in earlier modules for efficient storage and search.
- Sparse retrieval covered in the next lesson offers a complementary approach using mostly-zero vectors instead.

### 5.3 Scalability considerations

Dense vectors cost memory. One million chunks with 768 float32 dimensions need about 3 GB before any index overhead. ANN indexes such as HNSW keep search fast and techniques such as quantization or Matryoshka embeddings that can be truncated to fewer dimensions cut memory further.

### 5.4 Where it fits in production

Dense retrieval sits at the core of nearly every modern semantic search and RAG system in production today.

---

## 6. Examples

### 6.1 Beginner example

Compare a sparse bag of words vector with a dense vector for the same pair of texts. The dense values below are hand written stand-ins for what a model would output.

```python
import numpy as np

vocab = ["shoes", "running", "jogging", "bicycle", "boots", "hiking", "training", "daily"]

def bag_of_words(text):
    words = text.lower().split()
    return np.array([words.count(w) for w in vocab], dtype=float)

sparse_doc = bag_of_words("running shoes for daily training")
sparse_query = bag_of_words("shoes for jogging")

dense_doc = np.array([0.42, -0.18, 0.33, 0.27, -0.51, 0.12, 0.39, -0.08])
dense_query = np.array([0.40, -0.21, 0.30, 0.22, -0.47, 0.15, 0.35, -0.02])

def cosine(a, b):
    return float(a @ b / (np.linalg.norm(a) * np.linalg.norm(b)))

print("Sparse non-zeros:", int((sparse_doc != 0).sum()), "of", len(vocab))
print("Dense non-zeros :", int((dense_doc != 0).sum()), "of", len(dense_doc))
print("Sparse cosine   :", round(cosine(sparse_doc, sparse_query), 3))
print("Dense cosine    :", round(cosine(dense_doc, dense_query), 3))

```

Output:

```text
Sparse non-zeros: 4 of 8
Dense non-zeros : 8 of 8
Sparse cosine   : 0.354
Dense cosine    : 0.995
```

The sparse vectors only overlap on the word shoes so their similarity is low. The dense vectors encode that jogging and running mean nearly the same thing so their similarity is high.

### 6.2 Intermediate example

Here is the in-batch contrastive loss that trains dual encoders. Row i of the score matrix holds the similarity of query i with every passage in the batch and the correct passage sits on the diagonal.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
queries = F.normalize(torch.randn(4, 8), dim=-1)
good_docs = F.normalize(queries + 0.1 * torch.randn(4, 8), dim=-1)
random_docs = F.normalize(torch.randn(4, 8), dim=-1)

def in_batch_loss(q, d, scale=20.0):
    scores = scale * q @ d.T
    labels = torch.arange(len(q))
    return F.cross_entropy(scores, labels), scores

loss_good, scores = in_batch_loss(queries, good_docs)
loss_random, _ = in_batch_loss(queries, random_docs)

print("Score matrix shape:", tuple(scores.shape))
print("Diagonal wins every row:", bool((scores.argmax(dim=1) == torch.arange(4)).all()))
print("Loss with well trained vectors:", round(loss_good.item(), 4))
print("Loss with random vectors      :", round(loss_random.item(), 4))

```

Output:

```text
Score matrix shape: (4, 4)
Diagonal wins every row: True
Loss with well trained vectors: 0.079
Loss with random vectors      : 6.3955
```

When each query vector is close to its own passage the loss is near zero. With random vectors the loss is high. Training lowers this loss over millions of real pairs. The scale of 20 sharpens the softmax and is the default in the Sentence Transformers version of this loss.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank support assistant starts with an open embedding model and measures recall at 5 on a few hundred real customer questions. Many misses involve internal product names and Hinglish phrasing. The team mines question and FAQ pairs from old chat logs and fine-tunes the model with in-batch negatives plus BM25 hard negatives. Then it measures recall at 5 again on the same test set before switching the production index to the new model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete dense retrieval function using a pretrained dual encoder. It downloads the small all-MiniLM-L6-v2 model on first run.

```python
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")

documents = [
    "Comfortable running shoes for daily training",
    "High performance racing bicycle",
    "Durable hiking boots for rough terrain",
]
doc_vectors = model.encode_document(documents, normalize_embeddings=True)
print("Vector shape:", doc_vectors.shape)

def dense_retrieval(query, top_k=2):
    query_vector = model.encode_query([query], normalize_embeddings=True)
    scores = model.similarity(query_vector, doc_vectors)[0]
    top = scores.argsort(descending=True)[:top_k]
    return [(documents[i], round(float(scores[i]), 3)) for i in top]

print(dense_retrieval("shoes for jogging"))

```

The first line printed is Vector shape: (3 384) because this model outputs 384 dimensions. The running shoes document ranks first for shoes for jogging. Exact similarity values depend on the library and model version.

### 7.2 Code explanation

- encode_document and encode_query embed both sides with the same model. For models such as E5 or BGE that expect a prefix like query: these methods add the correct prompt if the model defines one.
- normalize_embeddings=True makes the dot product equal to cosine similarity.
- model.similarity uses the similarity function stored with the model which is cosine for this one.
- Document vectors are computed once and reused for every query which is the main advantage of the dual encoder design.

### 7.3 Best coding practices

- Fine-tune the dense retrieval model on domain data when generic embeddings underperform on your evaluation set.
- Normalize embeddings consistently when using cosine similarity.
- Store the model name and version with every vector so you know when a re-index is needed.
- Chunk documents to fit the model's maximum sequence length because text beyond it is silently truncated.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers for loading using and fine-tuning dual encoders.
- Open embedding models such as BGE E5 GTE and Nomic Embed and multilingual variants for Indian languages.
- Hosted embedding APIs such as OpenAI text-embedding-3 Cohere Embed Google Gemini embeddings and Amazon Titan Text Embeddings.
- FAISS and vector databases such as Qdrant Milvus Weaviate and pgvector for storing and searching the vectors.

### 8.2 Frameworks

LangChain and LlamaIndex treat dense retrieval as the default retriever. Any embedding class plus a vector store gives you a retriever through as_retriever(). For multi-vector late interaction models such as ColBERT the RAGatouille and PyLate libraries are commonly used.

### 8.3 Tools

The MTEB leaderboard on Hugging Face compares embedding models on retrieval and other tasks and BEIR is a benchmark of 18 retrieval datasets across domains. Treat both as a shortlist and confirm the winner on your own queries.

### 8.4 When to use each

Use dense retrieval as the first stage whenever users ask natural language questions. Add sparse or keyword retrieval when exact codes and rare names matter. Fine-tune when your domain vocabulary such as legal medical or internal product names is far from general web text.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures nuanced meaning-based similarity that keyword matching cannot represent.
- Generalizes well across synonyms and related concepts.

### 9.2 Drawbacks

- Can struggle with exact terms rare words numbers and highly specific codes.
- Generalises less well to domains unlike its training data. BEIR showed several early dense models falling behind BM25 out of domain.
- Requires GPUs or paid APIs to embed large corpora and every model change means re-embedding everything.
- Hard to explain because no single dimension maps to a word.

### 9.3 Trade-offs

Dense retrieval excels at meaning-based matching but can miss exact terms. Sparse retrieval covered in the next lesson handles the opposite case well.

### 9.4 Common mistakes

- Using a generic embedding model on a highly specialized domain without fine-tuning.
- Comparing embeddings from two different models producing meaningless similarity scores.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to start with a strong pretrained model build a labelled evaluation set and fine-tune with contrastive loss and hard negatives only when the evaluation shows a clear gap.

### 10.2 Optimization techniques

Combine dense retrieval with sparse retrieval covered in the next lesson for cases needing both meaning-based and exact-term matching.

### 10.3 Performance recommendations

Pair dense retrieval with an efficient ANN algorithm covered in an earlier module to keep search latency low at scale.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers published GTR in 2021 showing that larger T5 based dual encoders generalise better across retrieval tasks. Google also offers Gemini embedding models for dense retrieval through its API.

### 11.2 OpenAI

OpenAI offers text-embedding-3-small and text-embedding-3-large which return dense vectors and support shortening them through a dimensions parameter.

### 11.3 Meta

Meta researchers introduced DPR in 2020 and Contriever in 2021 which is trained without labelled pairs. Meta also built FAISS which is widely used to search dense vectors.

### 11.4 BAAI

The Beijing Academy of Artificial Intelligence releases the open BGE embedding models including the multilingual BGE-M3 which are among the most used open dense retrievers.

### 11.5 Amazon

Amazon offers Titan Text Embeddings through Bedrock and published Semantic Product Search at KDD 2019 describing a dense query and product model for Amazon search.

### 11.6 Microsoft

Microsoft researchers released the E5 family of embedding models and the ANCE training method that mines hard negatives from an ANN index during training. Azure AI Search uses dense vectors for its vector and hybrid queries.

### 11.7 Production architecture

A typical production RAG system relies on dense retrieval as its primary method for finding relevant context often combined with sparse or keyword methods.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a dense retrieval system and test it against queries that use different wording than the underlying documents.

### 12.2 Step-by-step implementation

1. Collect a small set of documents covering a specific topic.
2. Encode all documents into dense vectors using a pretrained embedding model.
3. Embed a set of test queries using varied wording.
4. Confirm dense retrieval consistently surfaces relevant documents despite wording differences.

### 12.3 Production-ready approach

A production-ready approach fine-tunes the dual encoder on real query and passage pairs from your domain. The Sentence Transformers trainer with MultipleNegativesRankingLoss implements the in-batch loss from section 6.2.

```python
from datasets import Dataset
from sentence_transformers import SentenceTransformer, SentenceTransformerTrainer
from sentence_transformers.sentence_transformer import losses

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")

train_dataset = Dataset.from_dict({
    "anchor": [
        "how to reset upi pin",
        "refund not received for cancelled order",
    ],
    "positive": [
        "Steps to change your UPI PIN from the app settings",
        "Refunds for cancelled orders reach your bank in 5 to 7 working days",
    ],
})

loss = losses.MultipleNegativesRankingLoss(model)
trainer = SentenceTransformerTrainer(model=model, train_dataset=train_dataset, loss=loss)
trainer.train()
model.save_pretrained("support-retriever")

```

Use thousands of pairs rather than the two shown here. Evaluate before and after on a held out query set and re-embed the whole corpus with the new model before switching. In Sentence Transformers 5.x and older the losses module is imported directly from sentence_transformers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is mixing embedding models or versions between indexing time and query time which produces meaningless similarity scores. Another is forgetting the query and passage prefixes that E5 style models need.

### 13.2 Debugging techniques

If retrieval quality looks poor check the model name and version for both sides. Then look at failed queries one by one. If the correct chunk is missing from the top 50 the problem is the model or chunking. If it is in the top 50 but not the top 5 a re-ranker or hybrid search will help.

### 13.3 Monitoring

Monitor retrieval relevance using evaluation metrics covered later in the evaluation module to catch quality regressions early.

### 13.4 Logging

Log the embedding model version used for each vector making future migrations or debugging much easier.

### 13.5 Security

Ensure dense retrieval results respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

Cache document embeddings and only recompute them when content actually changes avoiding unnecessary embedding costs.

---

## 14. Summary

### 14.1 Key takeaways

- Dense retrieval represents text as dense embedding vectors and finds results through vector similarity.
- A dual encoder architecture is a common way to separately encode queries and documents.
- It forms the technical foundation of semantic search covered earlier in this module.

### 14.2 Important points to remember

- Use a consistent embedding model between documents and queries.
- Fine-tune on domain-specific data when generic embeddings underperform.
- The next lesson covers sparse retrieval using sparse mostly-zero vectors instead.

### 14.3 Quick revision

Dense retrieval embeds queries and documents with a dual encoder trained by contrastive loss and ranks documents by vector similarity. It captures meaning well but can miss rare terms and must be re-indexed when the model changes. The next lesson covers sparse retrieval which uses mostly zero vectors tied to vocabulary terms instead.

