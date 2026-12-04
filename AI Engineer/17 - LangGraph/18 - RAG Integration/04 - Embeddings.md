# Embeddings

*AI Engineer › LangGraph › RAG Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/embeddings-2

Vector Search and Retriever Node used OpenAIEmbeddings without looking inside it. Document Loading then gave you clean Document objects to index. This topic opens the box. It explains what an embedding is and how to pick an embedding model. It also covers the one rule that silently breaks RAG systems when it is ignored.

An embedding is a fixed length list of numbers called a vector. An embedding model is trained so that texts with similar meaning get vectors that point in similar directions. "How do I get a refund?" and "What is your money back policy?" share almost no words. Their vectors still land close together.

![Text an embedding model a list of numbers capturing meaning](../images/embeddings-2/1786089901677-592138287.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Pune indexed 40,000 support articles with one embedding model. Months later a developer upgraded the query path to a newer model to get better quality. Nobody re-indexed the articles. Search did not crash. It simply started returning unrelated articles and answer quality dropped overnight. It took two days to trace the cause. The query vectors and the stored vectors now came from two different models that place text in unrelated spaces. Re-embedding every article with the new model fixed it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Embedding mistakes do not raise errors. A wrong model or a mismatched model still returns a list of floats and the vector store still returns its top k results. The only symptom is worse answers. So teams need to understand what the numbers mean and guard the few rules that keep them meaningful.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Every retrieval step in this module depends on embeddings. Knowing their size and how they are compared and why both sides must use one model helps you choose a model with care. It also helps you plan re-indexing and debug retrieval that looks fine but is wrong.

---

## 2. Core Concepts

### 2.1 A fixed length vector per piece of text

Every embedding model outputs vectors of one fixed length called its dimensionality. A three word phrase and a full paragraph both become vectors of the same size. OpenAI's text-embedding-3-small returns 1536 numbers and text-embedding-3-large returns 3072. The popular open model all-MiniLM-L6-v2 from sentence-transformers returns 384. Your vector store index is created for one dimensionality. A pgvector column declared as vector(1536) cannot hold a 3072 number vector.

Each input also has a token limit. OpenAI embedding models accept up to 8191 tokens per input and many open models accept only 512. A long text squeezed into one vector also blurs many ideas together. That is why the next topic Chunking splits documents before they are embedded.

### 2.2 Similar meaning similar vectors

The model learns this property during training on pairs of related texts. Closeness is measured with cosine similarity as you saw in Vector Search. OpenAI embeddings are normalised to length 1. For normalised vectors the dot product equals cosine similarity so many stores use the cheaper dot product. Scores are relative and not percentages. Unrelated sentences often score well above zero. So compare a score with other scores from the same model and never with a fixed rule like 0.5 means relevant.

### 2.3 Choosing an embedding model

Models differ in quality and language coverage and vector size and cost. Hosted options include OpenAI text-embedding-3-small and text-embedding-3-large as well as models from Cohere and Google and Voyage AI. Open models such as BAAI's bge-m3 and the multilingual E5 models run on your own hardware and handle Hindi and other Indian languages. The MTEB leaderboard on Hugging Face compares models on public retrieval benchmarks. Treat it as a shortlist and then test the top few on your own documents. The text-embedding-3 models also accept a dimensions parameter. OpenAIEmbeddings(model="text-embedding-3-large", dimensions=1024) returns shorter vectors that are cheaper to store with a small loss in quality.

### 2.4 One model for indexing and querying

Each model defines its own space. Dimension 17 in one model means nothing in another model even when both have 1536 dimensions. So the documents and the queries must be embedded by the same model with the same settings including the dimensions value. LangChain's Embeddings interface has two methods for the two sides. embed_documents takes a list of texts for indexing and embed_query takes one question. Some open models such as the E5 family expect a query prefix on questions and a passage prefix on documents. The two methods let an integration handle that difference while still using one model.

| Property | What It Means | Example |
|---|---|---|
| Dimensionality | The fixed length of every vector a model produces | 1536 for text-embedding-3-small |
| Similarity | How close two vectors are usually by cosine | Refund and money back score high |
| Normalisation | Vectors scaled to length 1 so dot product equals cosine | OpenAI embeddings are normalised |
| Consistency | The same model and settings for indexing and querying | Store the model name with the index |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow working with embeddings correctly**
> 
> - Shortlist two or three models and test them on real questions from your users.
> - Pick one model and record its name and dimensions next to the index.
> - Embed every chunk with embed_documents using that model.
> - Embed every incoming question with embed_query using the same model.
> - If you ever change the model or its dimensions build a new index and re-embed every chunk before switching traffic.

![Refund and money back producing mathematically close vectors](../images/embeddings-2/1786089903814-707645811.png)

---

## 4. Architecture & System Design

### 4.1 Why embedding consistency is non-negotiable

In a LangGraph RAG system embeddings appear in two places. An offline indexing job loads documents and chunks them and embeds them. The online retriever node embeds each question at request time. These two paths often live in different files or even different services. That is where mismatches creep in. Create the embeddings object in one shared module and import it in both paths. Save the model name and dimensions with the index and check them when the retriever starts.

Plan model upgrades as a migration. Build a second index with the new model next to the old one. Compare retrieval quality on test questions and then switch the retriever to the new index in one step. Caching embeddings keyed by model name also keeps re-indexing runs cheap. Only new or changed chunks need to be embedded again.

---

## 5. Examples

### 5.1 A simple example

This shows what goes wrong when a query and the documents use different models. Two toy models know the same three concepts but store them in a different order. Model A is used for the documents. When the query also uses model A the refund document wins. When the query uses model B the wrong document wins with a perfect looking score. No error is raised.

```python
import numpy as np

CONCEPTS = {
    "money": {"refund", "money", "back", "return", "returns"},
    "account": {"password", "login", "reset", "account"},
    "app": {"app", "android", "install", "mobile"},
}


def embed(text: str, axis_order: list[str]) -> np.ndarray:
    words = {w.strip("?.,").lower() for w in text.split()}
    vector = np.array([len(words & CONCEPTS[axis]) + 0.01 for axis in axis_order])
    return vector / np.linalg.norm(vector)


MODEL_A = ["money", "account", "app"]
MODEL_B = ["app", "money", "account"]

documents = [
    "Our refund policy allows returns within 30 days",
    "Reset your password from the login page",
    "Install the mobile app from the Play Store",
]
query = "How do I get my money back?"

for label, query_model in [("same model", MODEL_A), ("mixed models", MODEL_B)]:
    q = embed(query, query_model)
    scores = [(float(q @ embed(doc, MODEL_A)), doc) for doc in documents]
    best_score, best_doc = max(scores)
    print(f"{label}: {best_doc} ({best_score:.2f})")
```

Output:

```text
same model: Our refund policy allows returns within 30 days (1.00)
mixed models: Reset your password from the login page (1.00)
```

Real models differ in far more complex ways than a swapped order. The lesson is the same. Vectors from two models cannot be compared.

### 5.2 A slightly bigger example

Re-indexing is expensive because every chunk must be embedded again. CacheBackedEmbeddings from langchain_classic stores each document vector under a hash of its text. The namespace keeps caches for different models apart. A counting toy model shows that the second run only embeds the one new chunk.

```python
from langchain_classic.embeddings import CacheBackedEmbeddings
from langchain_core.embeddings import Embeddings
from langchain_core.stores import InMemoryByteStore


class CountingEmbeddings(Embeddings):
    def __init__(self) -> None:
        self.calls = 0

    def embed_documents(self, texts: list[str]) -> list[list[float]]:
        self.calls += len(texts)
        return [[float(len(t)), float(t.count(" "))] for t in texts]

    def embed_query(self, text: str) -> list[float]:
        return self.embed_documents([text])[0]


base = CountingEmbeddings()
store = InMemoryByteStore()
cached = CacheBackedEmbeddings.from_bytes_store(base, store, namespace="toy-model-v1", key_encoder="sha256")

chunks = ["Refunds take 5 to 7 days", "Shipping is free above 500 rupees"]
cached.embed_documents(chunks)
print("after first indexing run:", base.calls, "texts embedded")

cached.embed_documents(chunks + ["Warranty lasts 12 months"])
print("after second run with one new chunk:", base.calls, "texts embedded")
print("cache keys stored:", len(list(store.yield_keys())))
```

Output:

```text
after first indexing run: 2 texts embedded
after second run with one new chunk: 3 texts embedded
cache keys stored: 3
```

In production you would use a persistent store such as LocalFileStore or Redis instead of InMemoryByteStore. Set the namespace to the real model name so a model change never reads old vectors from the cache.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A bank's support assistant answers questions in English and Hindi and Hinglish. The team took 200 real customer questions and marked the correct help article for each. They then compared an English focused model with two multilingual models by checking how often the right article appeared in the top 3. The multilingual model won clearly on Hindi questions. They recorded the model name and dimensions in their index config and added a startup check that refuses to serve if the query model does not match.

---

## 6. Code Implementation

Embedding three sentences with a real model. It prints the vector size and length and then compares meanings with cosine similarity.

```python
import numpy as np
from langchain_openai import OpenAIEmbeddings

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")

vector_a = embeddings.embed_query("How do I get a refund?")
vector_b = embeddings.embed_query("What is your money back policy?")
vector_c = embeddings.embed_query("What time does the store open?")

print("Dimensions:", len(vector_a))
print("Vector length:", round(float(np.linalg.norm(vector_a)), 3))


def cosine_similarity(v1, v2):
    v1, v2 = np.array(v1), np.array(v2)
    return float(np.dot(v1, v2) / (np.linalg.norm(v1) * np.linalg.norm(v2)))


print("Refund vs money back:", round(cosine_similarity(vector_a, vector_b), 3))
print("Refund vs store hours:", round(cosine_similarity(vector_a, vector_c), 3))
```

This needs an OPENAI_API_KEY. It prints Dimensions: 1536 and Vector length: 1.0 because OpenAI vectors are normalised. Your exact similarity values will vary a little. The refund and money back pair should score clearly higher than the refund and store hours pair. Notice that the unrelated pair still does not score zero.

---

## 7. Libraries & Ecosystem

- langchain_openai.OpenAIEmbeddings for OpenAI models with model and dimensions parameters.
- Other integration packages such as langchain_google_genai and langchain_cohere and langchain_huggingface. They all share the same embed_documents and embed_query interface.
- sentence-transformers for running open models such as all-MiniLM-L6-v2 and bge-m3 locally.
- CacheBackedEmbeddings in langchain_classic.embeddings to avoid paying twice for the same text.
- The MTEB leaderboard on Hugging Face for a first shortlist of models.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Embeddings match meaning and not only exact words so paraphrased questions still find the right chunk.
- One shared interface lets you swap providers in LangChain by changing one line.
- Hosted models need no hardware and open models keep data on your own servers.

### 8.2 Limitations

- General models can miss domain terms such as internal product codes or legal section numbers. Hybrid Search later in this module helps there.
- Quality varies a lot across languages so test on your own content.
- Changing the model means re-embedding every chunk and often rebuilding the index.
- Similarity scores are not calibrated so a fixed cutoff does not carry over between models.

### 8.3 Alternatives to consider

Keyword search with BM25 needs no embedding model at all and is strong on exact terms. Most production systems combine both and Hybrid Search later in this module shows how. Before any of that documents must be cut into well sized pieces. Chunking is the next topic in this module.

---

## 9. Best Practices

- Create the embeddings object in one shared module and import it in both the indexing job and the retriever node.
- Store the model name and dimensions with the index and check them at startup.
- Evaluate two or three models on real user questions before committing.
- Cache embeddings keyed by model name so re-runs only embed new or changed text.
- Treat a model change as a migration with a new index and a tested switch.

---

## 10. Real Company Usage

OpenAI's embeddings guide documents 1536 dimensions for text-embedding-3-small and 3072 for text-embedding-3-large. It also documents the dimensions parameter for shortening vectors. Many teams use it to cut vector storage costs.

Postgres teams using pgvector declare a fixed vector size per column such as vector(1536). So a change of model or dimensions is a schema change as well as a re-embedding job. This is one concrete reason the model choice is hard to reverse.

Hugging Face hosts the MTEB leaderboard which ranks embedding models on retrieval and other tasks across many languages. Teams commonly use it to shortlist candidates and then run their own evaluation on in house questions.

---

## 11. Hands-on Project

Here is a small search that ranks documents by meaning and guards against model mismatch. The index stores the model name it was built with and refuses queries from any other model.

```python
import numpy as np
from langchain_openai import OpenAIEmbeddings

EMBEDDING_MODEL = "text-embedding-3-small"
embeddings = OpenAIEmbeddings(model=EMBEDDING_MODEL)

documents = [
    "Our return window is 30 days from the date of purchase",
    "Free shipping is available on orders over 500 rupees",
    "You can reset your password from the account settings page",
]
doc_vectors = np.array(embeddings.embed_documents(documents))
index_info = {"model": EMBEDDING_MODEL, "dimensions": doc_vectors.shape[1]}


def search(query: str, model_name: str) -> list[tuple[float, str]]:
    if model_name != index_info["model"]:
        raise ValueError(f"Index was built with {index_info['model']} but the query uses {model_name}")
    query_vector = np.array(embeddings.embed_query(query))
    scores = doc_vectors @ query_vector
    return sorted(zip(scores.tolist(), documents), reverse=True)


for score, doc in search("How can I send this item back?", EMBEDDING_MODEL):
    print(f"{score:.3f}: {doc}")

try:
    search("How can I send this item back?", "text-embedding-3-large")
except ValueError as error:
    print("Blocked:", error)
```

Run this with an OPENAI_API_KEY set. The return policy document should rank first even though it shares almost no words with the query. Because the vectors are normalised the plain dot product gives cosine similarity. The last line prints Blocked: followed by the mismatch message. That guard turns a silent quality bug into a clear error.

---

## 12. Production Tips & Debugging

- When retrieval suddenly gets worse first check that the indexing job and the query path use the same model name and dimensions.
- Check len(vector) on both paths. A mismatch in size usually fails loudly but a mismatch in model with the same size does not.
- Keep a small set of test questions with known correct chunks and rerun it after any embedding change.
- Batch embed_documents calls during indexing and handle rate limit errors with retries.
- Budget the time and cost of a full re-embedding before you upgrade a model.

> **Common mistake**
> 
> Using two different embedding models or two different dimensions settings between the indexing pipeline and the live query path. Both produce valid looking vectors so nothing crashes. The similarity scores are simply meaningless and answers get worse with no error to point at the cause.

---

## 13. Summary

An embedding is a fixed length vector that places similar meanings close together. Every vector search in this module depends on it.

- Know your model's dimensionality and token limit and remember that scores are relative.
- Use the same model and settings for embed_documents and embed_query and record it with the index.
- Choose a model by testing a shortlist on your own content and language.
- The next topic Chunking covers splitting documents into well sized pieces before they are embedded.

