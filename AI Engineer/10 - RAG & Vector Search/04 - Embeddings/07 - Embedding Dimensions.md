# Embedding Dimensions

*AI Engineer › RAG & Vector Search › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/embedding-dimensions

The previous lesson covered embedding models the specific tools that generate embeddings. This lesson covers embedding dimensions understanding exactly what the size of these resulting vectors means and why it matters.

![An embedding vector's length in numbers defining its dimensions](../images/embedding-dimensions/1785844766898-706758632.png)

*This is exactly what embedding dimensions are: the length of the numeric vector representing a piece of text.*

---

## 1. Introduction

### 1.1 What is it?

Embedding dimensions refer to how many individual numbers make up an embedding vector. all-MiniLM-L6-v2 gives 384 numbers, all-mpnet-base-v2 gives 768, BGE-M3 gives 1,024 and OpenAI text-embedding-3-large gives 3,072. The size is set by the model although some newer models let you ask for a shorter vector.

### 1.2 Why does it exist?

Dimension size exists as a fundamental design choice every embedding model makes balancing how much nuance a vector can capture against its storage and compute cost.

### 1.3 Why should you learn it?

Dimensions decide how much storage and memory your vector database needs and how fast every search runs. They also explain a common error: a vector database rejects vectors whose length does not match the collection. Keep in mind that matching length alone is not enough. Two different models that both output 768 numbers still cannot be compared because each learned its own space.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A detailed personality profile with 50 traits captures more nuance than one with only 5 traits but it also takes longer to fill out and compare. Embedding dimensions represent this same trade-off between nuance and practical cost.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to estimate storage costs for millions of embeddings and realizes dimension count directly determines this cost. Understanding embedding dimensions helps them plan capacity accurately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding dimensions it is easy to be surprised by storage costs or confused about why embeddings from two different models cannot be compared.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dimension | One individual number within an embedding vector |
| Dimension count | The total number of dimensions or length of an embedding vector |
| Fixed output size | The property that a given embedding model always produces vectors of the same length |

### 3.2 Fundamental principles

Text goes through an embedding model producing a vector with exactly 384 numbers or dimensions a size fixed by that specific model.

![Text going through an embedding model and producing a vector with exactly 384 dimensions](../images/embedding-dimensions/1785787898085-746748777.png)

*This fixed vector length is exactly what defines the dimension count for a given embedding model.*

### 3.3 Important components

- The embedding model itself determining the fixed dimension count of its output.
- The resulting vector containing exactly that many numeric values every single time.
- Storage and compute systems whose requirements scale directly with dimension count.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose an embedding model that comes with a fixed dimension count built in.
> - Every piece of text processed by this model produces a vector of exactly that size.
> - Store these fixed-size vectors consistently in the vector database covered in the next module.
> - Compare vectors of the same dimension count using similarity metrics covered in the next lesson.

### 4.2 Internal processing

Fewer dimensions mean faster processing less storage but less nuance captured. More dimensions mean slower processing more storage but more nuance captured.

![Fewer dimensions being faster with less storage and less nuance and more dimensions being slower with more storage and more nuance](../images/embedding-dimensions/1785787899486-812503245.png)

*This trade-off is exactly what embedding model designers balance when choosing a specific dimension count.*

Bigger is not automatically better. Each dimension has to be learned from training data so a well trained 768 dimension model can beat a poorly trained 3,072 dimension one. Past a point extra dimensions add storage cost with little gain in retrieval quality.

Many newer models are trained with Matryoshka Representation Learning. This packs the most important information into the first dimensions so you can keep only the first 256 or 512 numbers, normalise again and still get good results. OpenAI text-embedding-3 models accept a dimensions parameter, Gemini embeddings and Amazon Titan Text Embeddings V2 offer smaller output sizes and open models such as nomic-embed-text-v1.5 can be truncated with Sentence Transformers. Only do this with models trained for it. Cutting an ordinary model's vector in half throws away information at random.

```python
from openai import OpenAI
from sentence_transformers import SentenceTransformer

local = SentenceTransformer("nomic-ai/nomic-embed-text-v1.5", trust_remote_code=True, truncate_dim=256)
local_vec = local.encode("search_query: How long do refunds take?", normalize_embeddings=True)
print("local:", local_vec.shape)

client = OpenAI()
response = client.embeddings.create(
    model="text-embedding-3-large",
    input="How long do refunds take?",
    dimensions=1024,
)
print("hosted:", len(response.data[0].embedding))
```

This code needs a model download and an OpenAI API key so it is shown here without output. The first print shows a shape of (256,) and the second shows 1024.

### 4.3 Data flow

Text flows through a chosen embedding model and a vector of the model's output size flows out. Unless you request a shorter Matryoshka size every vector from that model has the same length. Whatever size you pick must then stay the same for every document and every query in that collection.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Model A outputs 384 dimensions. Model B outputs 1536 dimensions. Each model has its own default output size and the vector database collection is created for exactly one size.

![Model A always outputting 384 dimensions and model B always outputting 1536 dimensions with every model having a fixed output size](../images/embedding-dimensions/1785787900919-960425687.png)

*This fixed model-specific size is exactly why switching embedding models covered in the previous lesson requires re-embedding everything.*

### 5.2 Component interaction

- Dimension count is a fixed property of the embedding models covered in the previous lesson.
- Vector databases covered in the next module need to know a model's dimension count to configure storage correctly.
- Similarity metrics covered in the next lesson require comparing vectors of the exact same dimension count.

### 5.3 Scalability considerations

Storage grows linearly with dimensions. A float32 value takes 4 bytes so one vector needs dims x 4 bytes. Ten million chunks at 1,536 dimensions need about 61 GB for the raw vectors before any index overhead. Search cost also grows with dimensions because every similarity calculation touches every number. Compression techniques such as int8 or binary quantization covered in the vector database module cut this further.

### 5.4 Where it fits in production

Production systems configure their vector database storage based on the exact dimension count of their chosen embedding model.

---

## 6. Examples

### 6.1 Beginner example

Checking the dimension count of a few different popular embedding models.

Popular models and their default sizes: all-MiniLM-L6-v2 is 384, all-mpnet-base-v2 is 768, multilingual-e5-large and BGE-M3 are 1,024, text-embedding-3-small is 1,536 and text-embedding-3-large is 3,072. The example below shows what happens when vectors of different sizes meet in one Chroma collection. It runs fully offline.

```python
import chromadb

client = chromadb.EphemeralClient()
collection = client.create_collection("faq")
collection.add(ids=["a"], embeddings=[[0.1] * 384], documents=["Refunds take 5 days."])

try:
    collection.add(ids=["b"], embeddings=[[0.1] * 1536], documents=["Delivery is free."])
except Exception as error:
    print(type(error).__name__, "-", error)
```

Output:

```text
InvalidArgumentError - Collection expecting embedding with dimension of 384, got 1536
```

Chroma fixes the dimension of a collection on the first insert and rejects any vector of a different size after that. Other vector databases ask for the dimension when you create the index.

### 6.2 Intermediate example

Estimating total storage requirements for a large document collection based on a chosen model's dimension count.

```python
def vector_storage_gb(num_vectors, dims, bytes_per_value=4):
    return num_vectors * dims * bytes_per_value / 1e9

chunks = 10_000_000
for dims in [384, 768, 1024, 1536, 3072]:
    print(f"{dims:>5} dims  float32: {vector_storage_gb(chunks, dims):6.2f} GB   int8: {vector_storage_gb(chunks, dims, 1):5.2f} GB")
```

Output:

```text
  384 dims  float32:  15.36 GB   int8:  3.84 GB
  768 dims  float32:  30.72 GB   int8:  7.68 GB
 1024 dims  float32:  40.96 GB   int8: 10.24 GB
 1536 dims  float32:  61.44 GB   int8: 15.36 GB
 3072 dims  float32: 122.88 GB   int8: 30.72 GB
```

Ten million chunks at 3,072 dimensions need about 123 GB just for raw vectors which is eight times the 384 dimension figure. Indexes such as HNSW add more on top. Numbers like these often decide which model or which Matryoshka size a team picks.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Teams using OpenAI text-embedding-3-large often request 1,024 or 256 dimensions instead of the full 3,072 through the dimensions parameter. OpenAI reported that a shortened text-embedding-3-large vector of 256 dimensions still beat the older text-embedding-ada-002 at 1,536 dimensions on the MTEB benchmark.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example checking and comparing embedding dimension counts.

```python
from sentence_transformers import SentenceTransformer

small_model = SentenceTransformer("all-MiniLM-L6-v2")
large_model = SentenceTransformer("all-mpnet-base-v2")

text = "Refunds take 5 days."
small_embedding = small_model.encode(text)
large_embedding = large_model.encode(text)

print("Small model dimensions:", len(small_embedding))
print("Large model dimensions:", len(large_embedding))
```

Output:

```text
Small model dimensions: 384
Large model dimensions: 768
```

### 7.2 Code explanation

- all-MiniLM-L6-v2 always returns 384 numbers and all-mpnet-base-v2 always returns 768.
- The length does not depend on the input. A three word sentence and a long paragraph give vectors of the same size.
- You can also read the size without encoding anything using model.get_embedding_dimension(). Older Sentence Transformers versions call it get_sentence_embedding_dimension().

### 7.3 Best coding practices

- Confirm a model's dimension count before configuring vector database storage to match.
- Never mix vectors from different models in one collection. A length mismatch raises an error but two models with the same length fail silently with bad results.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers reporting each model's dimension with get_embedding_dimension and supporting truncate_dim for Matryoshka models.
- Vector databases such as Pinecone, Qdrant and pgvector that take the dimension when an index or column is created and Chroma that fixes it on the first insert.

### 8.2 Frameworks

Every RAG framework needs to know a chosen embedding model's dimension count to configure the rest of the pipeline correctly.

### 8.3 Tools

Storage estimation tools help calculate expected costs based on document count and embedding dimension size.

### 8.4 When to use each

Start with the model's default size. If storage or latency becomes a problem and the model supports Matryoshka truncation test a smaller size such as 512 or 256 on your evaluation set before switching.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Higher dimension counts can capture more nuanced meaning.
- Lower dimension counts reduce storage and compute costs significantly.

### 9.2 Drawbacks

- Higher dimensions increase storage and compute costs proportionally.
- Vectors of different dimension counts cannot be compared at all and vectors from different models cannot be compared meaningfully even when the counts match.

### 9.3 Trade-offs

Comparing a 384 dimension query vector against 1536 dimension stored vectors fails because the dot product needs both vectors to have the same length. NumPy raises a shape error and vector databases reject the query. This is the loud version of a model mismatch. The silent version is two different models with the same dimension count.

![A 384-dimension query vector being compared against 1536-dimension stored vectors failing or producing nonsense](../images/embedding-dimensions/1785787902551-353319228.png)

*This mismatch failure is exactly why dimension count consistency matters so much across an entire retrieval pipeline.*

### 9.4 Common mistakes

- Accidentally mixing vectors from models with different dimension counts in the same database.
- Choosing a very high dimension count without a genuine need for the extra nuance it provides.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice configures vector database storage explicitly to match the chosen embedding model's exact dimension count.

### 10.2 Optimization techniques

Balance dimension count against actual retrieval quality needs avoiding unnecessarily large vectors when a smaller size performs just as well.

### 10.3 Performance recommendations

Estimate storage and compute costs upfront based on expected document volume and chosen dimension count.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini embedding models default to 3,072 dimensions and support smaller output sizes for lower storage cost.

### 11.2 OpenAI

OpenAI's text-embedding-3-small defaults to 1,536 dimensions and text-embedding-3-large to 3,072 and both accept a dimensions parameter to return shorter vectors.

### 11.3 Nomic

Nomic's open nomic-embed-text-v1.5 model is trained with Matryoshka learning so it can be used at sizes from 768 down to 64 dimensions.

### 11.4 Cohere

Cohere's Embed v3 models output 1,024 dimension vectors and its API can also return compressed int8 and binary embeddings to save storage.

### 11.5 Amazon

Amazon Titan Text Embeddings V2 on Bedrock lets you choose 256, 512 or 1,024 output dimensions.

### 11.6 Microsoft

Microsoft Azure AI Search vector fields are declared with a fixed dimensions value and support compression options such as scalar and binary quantization.

### 11.7 Production architecture

A typical production system configures its vector database explicitly for the dimension count of its chosen embedding model planning storage capacity accordingly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare storage requirements and retrieval quality across embedding models with different dimension counts.

### 12.2 Step-by-step implementation

1. Choose two embedding models with noticeably different dimension counts.
2. Compute embeddings for the same document set using both models.
3. Estimate total storage requirements for each based on their dimension counts.
4. Compare retrieval quality between the two to see if the larger dimension count provides a meaningful benefit.

### 12.3 Production-ready approach

A production-ready approach chooses a dimension count deliberately balancing storage cost against measured retrieval quality for the specific application.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is misconfiguring a vector database with the wrong dimension count causing storage or comparison errors.

### 13.2 Debugging techniques

If vector storage or comparison fails unexpectedly verify the configured dimension count matches the actual embedding model's output size.

### 13.3 Monitoring

Monitor storage growth relative to document count confirming it aligns with the expected dimension count and document volume.

### 13.4 Logging

Log the dimension count alongside the embedding model version used supporting easier configuration verification.

### 13.5 Security

Treat stored embeddings as sensitive data. Research such as Vec2Text has shown that much of the original text can be reconstructed from some embeddings so vectors of private documents need the same access control as the documents themselves.

### 13.6 Cost optimization

Choose the smallest dimension count that still meets retrieval quality needs directly reducing storage and compute costs.

---

## 14. Summary

### 14.1 Key takeaways

- Embedding dimensions refer to the number of values in an embedding vector. Each model has a default size and Matryoshka models can be shortened.
- More dimensions capture more nuance but cost more in storage and compute.
- Vectors of different dimension counts cannot be compared and vectors from different models are not comparable even at the same size.

### 14.2 Important points to remember

- Dimension count is set by the embedding model and must stay the same for every vector in a collection.
- Vector database storage must be configured to match the exact dimension count.
- The next lesson covers similarity metrics how to actually compare two vectors.

### 14.3 Quick revision

Embedding dimensions refer to the number of values in a vector with more dimensions able to capture more nuance at the cost of more storage and compute. Matryoshka trained models let you shorten vectors to save cost. The next lesson covers similarity metrics exploring exactly how two vectors actually get compared to measure how similar they are.

