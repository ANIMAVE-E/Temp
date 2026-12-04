# Embeddings API

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/embeddings-api

The previous lesson covered audio APIs converting between speech and text. This lesson covers embeddings API a different kind of conversion: turning text into a numeric vector that represents its meaning.

![Text input converted by an embeddings API into a numeric vector that is then stored or compared for similarity](../images/embeddings-api/1785911763759-833681330.png)

*This is exactly what the embeddings API does: converting text into a numeric vector representing its meaning.*

---

## 1. Introduction

### 1.1 What is it?

The embeddings API converts text into a numeric vector. A vector is just a list of numbers such as 1536 floats. Texts with similar meaning get vectors that point in similar directions so a computer can compare meaning with simple maths.

In the OpenAI Python SDK the call is client.embeddings.create. The current models are text-embedding-3-small (1536 numbers per vector) and text-embedding-3-large (3072 numbers per vector). The older text-embedding-ada-002 still works but the version 3 models are better and the small one is cheaper.

### 1.2 Why does it exist?

The embeddings API exists because comparing text by exact words is limited. Converting text into vectors lets an application compare meaning instead finding text that is similar even when the wording differs.

### 1.3 Why should you learn it?

Embeddings sit under semantic search and recommendations and duplicate detection and the retrieval step of RAG. You will study RAG and vector databases in depth in the RAG and Vector Search part of this course. This lesson gives you the API side you will use there.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian who groups books by topic rather than by title spelling performs a similar task to embeddings: organizing by meaning not exact wording.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team needed to find past tickets similar in meaning to a new customer question even when the wording was completely different. Using the embeddings API to compare vectors solved this reliably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Audio APIs covered in the previous lesson converted between speech and text. Embeddings API instead converts text into a numeric form that supports meaning-based comparison.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedding | A numeric vector representing the meaning of a piece of text |
| Vector dimension | The number of values in an embedding vector. 1536 for text-embedding-3-small and 3072 for text-embedding-3-large |
| Cosine similarity | A score from minus 1 to 1 showing how closely two vectors point in the same direction. Higher means more similar meaning |
| Normalized vector | A vector scaled to length 1. OpenAI embeddings come normalized so a plain dot product equals cosine similarity |
| dimensions parameter | An option on version 3 models that returns a shorter vector to save storage |
| Batch input | Sending a list of texts in one request instead of one call per text |

### 3.2 Fundamental principles

Text generation APIs produce new text as output. The embeddings API instead produces a numeric vector representing meaning. It never writes text. Its output is only useful when you compare it with other vectors from the same model.

Vectors from different models live in different spaces. A vector from text-embedding-3-small cannot be compared with one from text-embedding-3-large or from another provider. If you change the model you must re-embed everything.

![Text generation APIs producing new text as output compared with the embeddings API producing a numeric vector representing meaning](../images/embeddings-api/1785911765560-216014809.png)

*This comparison shows exactly what makes the embeddings API different: it produces a vector not new text.*

### 3.3 Important components

- An embeddings endpoint accepting text and returning a numeric vector.
- A vector store or database where embeddings are stored for later comparison.
- A similarity metric used to measure how close two embedding vectors are.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send text to the embeddings endpoint.
> - The model converts the text into a numeric vector.
> - The vector captures the text's semantic meaning.
> - The application stores or compares the vector for similarity.

### 4.2 Internal processing

Inside the API a transformer model reads the tokens of your text and produces one vector per token. These are pooled into a single vector for the whole text and scaled to length 1. The model was trained so that texts people consider similar end up close together. Each input can be up to 8192 tokens for the version 3 models. Longer documents must be split into chunks first.

![Sending text to the embeddings endpoint model converting text into a numeric vector vector capturing semantic meaning application storing or comparing the vector for similarity](../images/embeddings-api/1785911767153-881501199.png)

*This flow is exactly the practical process behind converting text into a meaningful comparable vector.*

### 4.3 Data flow

Your request carries model and input and optionally dimensions. input can be one string or a list of strings. The response has a data list with one item per input in the same order. Each item has an embedding list of floats and an index. The usage field reports how many tokens were processed which is what you pay for.

Common use cases are semantic search (find documents close to a query) and retrieval for RAG (fetch relevant context for an LLM) and clustering (group similar texts) and deduplication (flag near identical texts).

![Common embeddings use cases including semantic search finding similar meaning retrieval-augmented generation fetching relevant context and clustering grouping similar text together](../images/embeddings-api/1785911768718-343661726.png)

*Recognizing these use cases together is exactly what a developer needs to see how broadly embeddings apply across real applications.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing to compare text by meaning sends text to the embeddings endpoint. The model returns a numeric vector representing meaning and the application stores that vector in a database or compares it against other vectors.

![An application needing to compare text by meaning text sent to the embeddings endpoint model returning a numeric vector representing meaning vector stored in a database or compared against other vectors](../images/embeddings-api/1785911770261-551250128.png)

*This end-to-end view is exactly how the embeddings API fits into a real meaning-aware application.*

### 5.2 Component interaction

- The next lesson covers fine-tuning APIs for training a custom version of a model.
- It builds on the embeddings and sentence embeddings lessons in Deep Learning Fundamentals which explained how these vectors are learned.
- The Embeddings APIs module later in Prompting and APIs goes deeper into batching and optimising and evaluating embeddings.
- Semantic search and RAG and vector databases come later in the RAG and Vector Search part of the course and use this API as their foundation.

### 5.3 Scalability considerations

Comparing a query with every stored vector is fine for a few thousand items. For millions you need a vector database or an index such as FAISS that does approximate nearest neighbour search. Storage also grows fast. One million 1536 dimension float32 vectors take about 6 GB. Using the dimensions parameter to keep 512 numbers cuts that to about 2 GB.

### 5.4 Where it fits in production

Production applications use the embeddings API for tasks like semantic search recommendation deduplication and retrieval-augmented generation.

---

## 6. Examples

### 6.1 Beginner example

Embed one sentence and look at the size of the vector.

```python
from openai import OpenAI

client = OpenAI()

response = client.embeddings.create(
    model="text-embedding-3-small",
    input="The order shipped yesterday.",
)

vector = response.data[0].embedding
print(len(vector))
print(vector[:5])
print("Tokens used:", response.usage.total_tokens)
```

With text-embedding-3-small the first line prints 1536. The numbers themselves are small floats with no meaning on their own.

### 6.2 Intermediate example

Embed several sentences in one request and compare them all. The dimensions parameter asks for shorter 512 number vectors. These still come back normalized so the dot product matrix is a cosine similarity matrix. The two refund sentences should score much higher with each other than with the password sentence.

```python
import numpy as np
from openai import OpenAI

client = OpenAI()

sentences = [
    "My refund has not arrived yet",
    "Money not credited back after return",
    "How do I reset my password",
]

response = client.embeddings.create(
    model="text-embedding-3-small",
    input=sentences,
    dimensions=512,
)

vectors = np.array([item.embedding for item in response.data])
scores = vectors @ vectors.T
print(np.round(scores, 3))
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform embeds every past support ticket then compares a new ticket's embedding against stored ones to instantly surface similar past cases and their resolutions.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below shows the maths you run on embeddings once you have them. It uses tiny 4 number vectors as stand ins for real embeddings so it runs offline. It ranks tickets by similarity to a query and shows that normalized vectors make dot product equal cosine and shows how to shorten and renormalize a vector and splits a big list into requests of at most 2048 inputs which is the per request limit for the embeddings endpoint.

```python
import numpy as np


def normalize(vectors):
    vectors = np.asarray(vectors, dtype=float)
    return vectors / np.linalg.norm(vectors, axis=-1, keepdims=True)


def shorten(vector, dims):
    return normalize(np.asarray(vector)[:dims])


def top_k(query_vector, doc_vectors, k=2):
    scores = normalize(doc_vectors) @ normalize(query_vector)
    order = np.argsort(-scores)[:k]
    return [(int(i), round(float(scores[i]), 3)) for i in order]


def batches(items, size):
    for start in range(0, len(items), size):
        yield items[start:start + size]


if __name__ == "__main__":
    tickets = [
        "My refund has not arrived yet",
        "How do I reset my password",
        "Money not credited back after return",
    ]
    ticket_vectors = [
        [0.9, 0.1, 0.0, 0.2],
        [0.0, 0.2, 0.95, 0.1],
        [0.85, 0.2, 0.05, 0.25],
    ]
    query = "Where is my refund"
    query_vector = [0.88, 0.15, 0.02, 0.2]

    for index, score in top_k(query_vector, ticket_vectors):
        print(f"{score:.3f}  {tickets[index]}")

    unit = normalize(ticket_vectors)
    print("Lengths after normalize:", np.round(np.linalg.norm(unit, axis=1), 3))
    print("Dot product equals cosine:", round(float(unit[0] @ unit[2]), 3))

    short = shorten(ticket_vectors[0], 2)
    print("Shortened vector:", np.round(short, 3), "length", round(float(np.linalg.norm(short)), 3))

    chunks = [f"chunk {i}" for i in range(5000)]
    print("Requests needed:", [len(b) for b in batches(chunks, 2048)])
```

Output:

```text
0.998  My refund has not arrived yet
0.996  Money not credited back after return
Lengths after normalize: [1. 1. 1.]
Dot product equals cosine: 0.99
Shortened vector: [0.994 0.11 ] length 1.0
Requests needed: [2048, 2048, 904]
```

### 7.2 Code explanation

- normalize scales each vector to length 1 so that cosine similarity becomes a simple dot product.
- top_k scores every document against the query in one matrix multiplication and returns the best matches. Both refund tickets rank above the password ticket.
- shorten keeps the first numbers of a vector and renormalizes it. The API's dimensions parameter does the same job for you on version 3 models.
- batches splits 5000 chunks into requests of 2048 and 2048 and 904 so you stay under the input limit per request.
- With real data you would fill ticket_vectors from client.embeddings.create and store them instead of recomputing.

### 7.3 Best coding practices

- Use the same embeddings model for all text you plan to compare since vectors from different models are not comparable.
- Store the model name and dimensions next to every vector so a later model change is easy to detect.
- Send lists of texts in one request instead of one call per text.
- Store embeddings in a vector database when you have a large number of vectors rather than looping over them in Python.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python SDK for client.embeddings.create.
- NumPy for similarity maths on small sets and FAISS for fast search over large sets.
- sentence-transformers if you want to run open embedding models locally.
- Vector database clients such as Chroma and pgvector and Pinecone and Qdrant.

### 8.2 Frameworks

LangChain and LlamaIndex wrap the embeddings API behind a common interface (for example OpenAIEmbeddings in langchain_openai) so you can swap providers. You will use them in the RAG part of the course.

### 8.3 Tools

Vector databases store and search embeddings. Visualisation tools such as UMAP plots or the TensorFlow Embedding Projector help you see whether similar texts really cluster together.

### 8.4 When to use each

Use text-embedding-3-small as a sensible default. Use text-embedding-3-large when retrieval quality matters more than cost. Use the dimensions parameter when storage is the bottleneck. Use a local sentence-transformers model when data cannot leave your servers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Embeddings let an application compare text by meaning finding similar content even when the wording is different.
- They provide a compact numeric representation of text that is efficient to store and search.

### 9.2 Drawbacks

- Embeddings from different models are not comparable so changing the model means re-embedding everything.
- Large collections need extra infrastructure such as a vector database.
- Embeddings capture general meaning and can miss exact details such as order numbers. Keyword search is still useful alongside them.

### 9.3 Trade-offs

Embeddings trade some additional infrastructure complexity for genuinely powerful meaning-based text comparison.

### 9.4 Common mistakes

- Mixing embeddings from different models when comparing vectors and getting meaningless scores.
- Calling the API once per sentence in a loop instead of sending a list.
- Sending a whole long document as one input and hitting the 8192 token limit instead of chunking it.
- Not using a proper vector database for a large number of embeddings.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses a consistent embeddings model across an application and stores vectors in a purpose-built vector database at scale.

### 10.2 Optimization techniques

Batch many texts into a single request. For large offline jobs use the Batch API from a later lesson in this module which costs less. Cache embeddings keyed by a hash of the text so unchanged text is never embedded twice.

### 10.3 Performance recommendations

Choose a vector size that matches your needs. Larger vectors can be a little more accurate but cost more to store and search. Test a shortened size such as 512 on your own data before deciding.

---

## 11. Real Company Usage

### 11.1 Google

Google offers text embedding models through the Gemini API and Vertex AI for developers building search and RAG systems.

### 11.2 OpenAI

OpenAI's embeddings API powers semantic search and retrieval-augmented generation in many applications.

### 11.3 Meta

Meta open sourced FAISS which is one of the most widely used libraries for fast similarity search over embedding vectors.

### 11.4 Netflix

Netflix has written publicly about using learned representations of titles and members in its recommendation systems.

### 11.5 Amazon

Amazon Bedrock offers Amazon Titan and Cohere embedding models and Amazon OpenSearch supports vector search over them.

### 11.6 Microsoft

Microsoft's Azure OpenAI Service offers embeddings capability integrated across its cloud products.

### 11.7 Production architecture

A typical production architecture embeds text on ingestion stores vectors in a vector database and compares new text against stored vectors for search or retrieval.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small "similar ticket" finder. Embed twenty sample support tickets in one request and save the vectors. For a new ticket embed it and show the three most similar old tickets with their scores.

### 12.2 Step-by-step implementation

1. Write twenty short sample tickets in a Python list.
2. Embed them in one client.embeddings.create call and save the vectors with np.save.
3. Embed a new query and use top_k from section 7 to find the closest tickets.
4. Try dimensions=256 and check whether the top results change.
5. Discuss how you would move to FAISS or a vector database at a hundred thousand tickets.

### 12.3 Production-ready approach

A production-ready approach stores embeddings in a vector database uses a consistent model and batches requests where possible.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is comparing embeddings generated by two different models or two different dimensions settings. Another is losing the link between a vector and its text because the order of the data list was not kept. Use the index field to match them.

### 13.2 Debugging techniques

When similarity scores seem wrong check that all embeddings being compared came from the same model and were computed consistently.

### 13.3 Monitoring

Monitor embeddings request volume and vector database search latency especially as the number of stored vectors grows.

### 13.4 Logging

Log embeddings requests and their outcomes supporting debugging of unexpected similarity results.

### 13.5 Security

Treat embeddings of sensitive text as sensitive data themselves since vectors can sometimes be used to infer information about the original text.

### 13.6 Cost optimization

Embeddings are billed per input token. Batch requests and avoid re-embedding unchanged text. text-embedding-3-small costs much less than text-embedding-3-large so start with it.

---

## 14. Summary

### 14.1 Key takeaways

- The embeddings API converts text into a numeric vector representing its meaning through client.embeddings.create.
- OpenAI embeddings are normalized so dot product equals cosine similarity.
- Embeddings power semantic search and retrieval for RAG and clustering and deduplication.
- Vectors from different models are not comparable.

### 14.2 Important points to remember

- Use a consistent embeddings model across an application.
- Store embeddings in a proper vector database at scale.
- The next lesson covers fine-tuning APIs training a custom version of a model.

### 14.3 Quick revision

The embeddings API converts text into a numeric vector representing its meaning enabling meaning-based comparison for search retrieval and clustering. The next lesson covers fine-tuning APIs training a custom version of a model.

