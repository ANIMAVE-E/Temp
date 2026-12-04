# RAG Architecture

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/rag-architecture

The previous lesson covered parametric versus non-parametric memory. This lesson covers RAG architecture. It puts together the full system that connects these two kinds of memory into one working pipeline.

![A query passed to a retriever producing relevant documents with a generator producing the final answer](../images/rag-architecture/1785844559027-120811576.png)

*This is exactly what RAG architecture looks like: a retriever finding relevant documents and a generator turning them into an answer.*

---

## 1. Introduction

### 1.1 What is it?

RAG architecture is the full set of components that turn a pile of documents and a language model into a system that gives grounded answers. It covers everything from loading the documents to generating the final reply. The core pieces are a document loader and chunker and an embedding model and a vector database and a retriever and a prompt builder and the language model itself.

### 1.2 Why does it exist?

This architecture exists because "just add retrieval" hides a lot of work. Documents must be split and converted into vectors before they can be searched. Questions must be converted the same way at query time. Retrieved text must be placed in a prompt that tells the model how to use it. Each of these jobs needs its own component.

### 1.3 Why should you learn it?

This architecture is the map for the rest of the RAG track. Every later module zooms into one box on this map: ingestion and chunking and embeddings and vector databases and retrieval and re-ranking and evaluation. Knowing the whole map first makes each module easier to place.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well run library needs more than just books. It needs a catalogue that is prepared in advance. It needs a way to search that catalogue. It needs librarians who read the right pages and answer your question. RAG architecture is the same complete system built for a language model. The catalogue is the vector index. The search desk is the retriever. The librarian is the model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team in Pune knows it needs retrieval for its support bot but is not sure what infrastructure to build. RAG architecture answers this directly. It lays out every component they need from document storage through to answer generation. It also shows which parts run once ahead of time and which run on every user request.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear architecture in mind it is easy to build a RAG system missing a critical piece like proper indexing or a retrieval step that never actually gets called.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chunk | A small piece of a document (often a few hundred tokens) that is indexed and retrieved on its own |
| Embedding model | A model that converts text into vectors so similar meanings get nearby vectors; covered in the Embeddings module |
| Vector database | A store that saves vectors and finds the nearest ones to a query vector quickly; covered in the Vector Databases module |
| Retriever | The component that takes a query and returns the most relevant chunks |
| Augmented prompt | The prompt sent to the model containing instructions and retrieved chunks and the question |
| Indexing pipeline | The offline path that loads and chunks and embeds and stores documents |
| Query pipeline | The online path that embeds the question and retrieves and generates the answer |

### 3.2 Fundamental principles

A user query is embedded and searched against a vector database and its top matches are retrieved. These matches are used to build an augmented prompt. A language model reads that prompt and generates the final answer.

![A user query being embedded searched against a vector database retrieving top matches building an augmented prompt and a language model generating the final answer](../images/rag-architecture/1785784955064-570564278.png)

*This full pipeline from raw query to final answer is exactly the complete RAG architecture this lesson introduces.*

### 3.3 Important components

- A document loader and chunker that turns PDFs and web pages and database rows into clean small chunks. This is covered in the next two modules.
- An embedding model that converts chunks and questions into vectors for similarity search.
- A vector database that stores these vectors and searches them efficiently.
- A retriever and prompt builder that pick the best chunks and place them in the prompt.
- A language model that generates the final grounded answer using the retrieved context.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Ahead of time (offline) load documents and split them into chunks and store their embeddings in a vector database.
> - At query time embed the incoming question with the same embedding model.
> - Search the vector database for the most relevant stored chunks.
> - Combine these chunks with the question in a prompt and generate a final grounded answer.

### 4.2 Internal processing

RAG architecture splits cleanly into two parts. Offline indexing chunks raw documents and embeds them into a vector database. Online query handling embeds a user query and retrieves matches and generates the answer. The two parts share one important rule: the same embedding model must be used for both. Vectors from two different models cannot be compared.

![Offline indexing chunking and embedding raw documents into a vector database and online query handling embedding retrieving and answering a user query](../images/rag-architecture/1785784956622-601361880.png)

*This split between preparing data ahead of time and handling queries live is one of the most important structural ideas in any RAG system.*

### 4.3 Data flow

Documents flow through offline indexing once before any query arrives and again whenever they change. A query flows through the online path every time a user asks a question.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A vector database and an embedding model and a retriever and a language model all feed into one complete RAG system. Each plays a distinct role.

![A vector database embedding model language model and retriever all feeding into one complete RAG system](../images/rag-architecture/1785784958095-813644035.png)

*This map of components is exactly what the rest of this category explores one module dedicated to each major piece.*

### 5.2 Component interaction

- Document ingestion and chunking covered in the next two modules build the raw material this architecture depends on.
- Embeddings and vector databases covered in their own modules power the retrieval step described here.
- RAG workflow covered in the next lesson walks through this same architecture from a step-by-step process angle.

### 5.3 Scalability considerations

The two halves scale differently. Indexing cost grows with the number of documents and is a batch job you can run overnight. Query cost grows with the number of users and must stay fast. So the vector database and the model serving layer usually scale on their own as traffic grows.

### 5.4 Where it fits in production

This basic shape of offline indexing plus online retrieval and generation sits underneath almost every production RAG system. Advanced variants later in the track add steps such as re-ranking and query rewriting but keep the same skeleton.

---

## 6. Examples

### 6.1 Beginner example

Draw the boxes for a bot that answers questions about five HR policy PDFs. Mark the loader and chunker and embedder and store as offline. Mark the question embedder and retriever and prompt and model as online.

### 6.2 Intermediate example

Build a small end-to-end pipeline with a real embedding model such as all-MiniLM-L6-v2 from Sentence Transformers and an in-memory store. Then swap the store for Chroma without changing the rest of the code. That swap shows why a modular architecture matters.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise search assistants follow this architecture at scale. They index millions of internal documents offline and serve retrieval grounded answers to employee questions in real time. Examples include Microsoft 365 Copilot and Glean.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example of a minimal RAG architecture. To keep it free and fast it uses TF-IDF vectors from scikit-learn as a stand-in for an embedding model. The structure is exactly the same as a production system: build the index once then retrieve and build the prompt for each question.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

documents = [
    "Customer support is available from 9 AM to 5 PM on weekdays.",
    "Refunds take 5 business days to reach your bank account.",
    "Orders above 499 rupees get free delivery.",
    "You can change your delivery address before the order is packed.",
]


def build_index(docs):
    vectorizer = TfidfVectorizer()
    doc_vectors = vectorizer.fit_transform(docs)
    return vectorizer, doc_vectors


def retrieve(question, vectorizer, doc_vectors, k=2):
    query_vector = vectorizer.transform([question])
    scores = cosine_similarity(query_vector, doc_vectors)[0]
    top = scores.argsort()[::-1][:k]
    return [(documents[i], round(float(scores[i]), 2)) for i in top]


def build_prompt(question, chunks):
    context = "\n".join(f"- {text}" for text, score in chunks)
    return (
        "Answer only from the context. If the answer is not there say you do not know.\n"
        f"Context:\n{context}\n"
        f"Question: {question}\n"
        "Answer:"
    )


vectorizer, doc_vectors = build_index(documents)

question = "When is customer support available?"
chunks = retrieve(question, vectorizer, doc_vectors)
print(chunks)
print(build_prompt(question, chunks))

```

Output:

```text
[('Customer support is available from 9 AM to 5 PM on weekdays.', 0.63), ('You can change your delivery address before the order is packed.', 0.1)]
Answer only from the context. If the answer is not there say you do not know.
Context:
- Customer support is available from 9 AM to 5 PM on weekdays.
- You can change your delivery address before the order is packed.
Question: When is customer support available?
Answer:
```

To use a real embedding model swap the TF-IDF part for Sentence Transformers. This finds matches by meaning even when the words differ. The model downloads on first run.

```python
from sentence_transformers import SentenceTransformer, util

embedder = SentenceTransformer("all-MiniLM-L6-v2")
documents = ["Customer support is available from 9 AM to 5 PM on weekdays.", "Refunds take 5 business days to reach your bank account."]
doc_embeddings = embedder.encode(documents)

query_embedding = embedder.encode("When can I talk to someone?")
scores = util.cos_sim(query_embedding, doc_embeddings)[0]
print(documents[int(scores.argmax())])

```

### 7.2 Code explanation

- build_index is the offline indexing step. It runs once and turns every document into a vector.
- retrieve is the online query path. It turns the question into a vector with the same vectorizer and returns the top k chunks with their similarity scores.
- build_prompt creates the augmented prompt. Sending it to any chat model is the final generation step.
- The second chunk scores only 0.1. A real system would drop chunks below a score threshold so weak matches do not distract the model.

### 7.3 Best coding practices

- Keep offline indexing and online query handling as separate functions or services.
- Always use the same embedding model for documents and questions.
- Use a real vector database instead of a plain list once the document count grows.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex which provide pre-built loaders and splitters and retrievers for this architecture.
- Sentence Transformers which is commonly used for the embedding model piece.

### 8.2 Frameworks

Full RAG frameworks bundle every component together so you can wire up a working system in a few lines. Haystack is another popular open source option besides LangChain and LlamaIndex.

### 8.3 Tools

Vector databases such as Pinecone and Chroma and Weaviate and Qdrant and pgvector handle the storage and search piece of this architecture at scale.

### 8.4 When to use each

Use a framework for quick development. Assemble the components yourself when you need fine control over each piece or want fewer dependencies.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a clear modular structure where each component can be improved independently.
- Separates expensive offline work from fast lightweight online query handling.

### 9.2 Drawbacks

- More moving parts than a plain language model adding operational complexity.
- A weakness in any single component like a poor embedding model can hurt the whole system.

### 9.3 Trade-offs

At query time only the online steps run. These are embedding the query and retrieving matches and augmenting the prompt and generating the answer. Generation is usually the slowest step. So keeping retrieval fast and the prompt short is key for good response speed.

![A new query arriving and only the query-time steps running: embed retrieve augment generate before returning the answer](../images/rag-architecture/1785784959581-363603721.png)

*This focus on a lean fast online path is exactly why offline indexing gets done ahead of time rather than on every request.*

### 9.4 Common mistakes

- Running expensive indexing work on every single query instead of doing it offline ahead of time.
- Neglecting one architectural piece like proper chunking while over-investing in another.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice keeps offline indexing and online querying as clearly separated concerns each optimized for its own goals.

### 10.2 Optimization techniques

Profile each architectural component separately to find out exactly where time or quality is being lost in the overall system.

### 10.3 Performance recommendations

Treat this architecture as a checklist ensuring every component from ingestion through generation is deliberately designed rather than assumed.

---

## 11. Real Company Usage

### 11.1 Google

Gemini on Vertex AI offers grounding with Google Search and with a company's own data through Vertex AI Search. Both follow the retrieve then generate pattern.

### 11.2 OpenAI

OpenAI's file search tool runs this architecture for you. It chunks and embeds uploaded files into a vector store and retrieves relevant chunks when the model answers.

### 11.3 Meta

The 2020 paper that introduced RAG came from Facebook AI Research (now Meta). It used a DPR retriever over a Wikipedia vector index and a BART generator which is the same retriever plus generator shape taught here.

### 11.4 LangChain and LlamaIndex

These open source frameworks are built around this exact architecture. They have separate components for loaders and splitters and embeddings and vector stores and retrievers.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases is a managed version of this architecture. It ingests documents from S3 and chunks and embeds them into a vector store and retrieves context at query time.

### 11.6 Microsoft

Azure AI Search is widely used as the retrieval layer in RAG systems built on Azure OpenAI. Microsoft 365 Copilot also retrieves work data before generating answers.

### 11.7 Production architecture

A typical production deployment keeps this separation. Offline indexing pipelines feed a vector database and a lean online service handles live queries.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a complete minimal RAG architecture clearly separating the offline indexing stage from the online query stage.

### 12.2 Step-by-step implementation

1. Write an offline function that chunks and embeds a small set of documents.
2. Store these embeddings in a simple in-memory structure standing in for a vector database.
3. Write an online function that embeds a query and retrieves the best matching chunk.
4. Combine the result with the query into a final prompt for a language model.

### 12.3 Production-ready approach

A production-ready approach replaces the in-memory structure with a real vector database and adds monitoring across every architectural component.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is re-running expensive indexing on every query which slows the system down a lot. Another is indexing with one embedding model and querying with another which silently returns poor matches.

### 13.2 Debugging techniques

If a RAG system is slow or gives poor answers then test each component on its own. First check whether the right chunk is retrieved at all. If it is then the problem is in the prompt or the model. If it is not then look at chunking and embeddings.

### 13.3 Monitoring

Monitor each stage separately. Track embedding latency and retrieval latency and retrieval scores and generation latency and token usage.

### 13.4 Logging

Log the output of each architectural stage for a sample of requests making the whole pipeline easier to inspect and debug.

### 13.5 Security

Secure every component. The vector database and document store hold the same sensitive information as the source documents. Apply access control so users only retrieve chunks they are allowed to see.

### 13.6 Cost optimization

Keeping offline indexing separate from online queries avoids paying repeated unnecessary compute costs on every single request.

---

## 14. Summary

### 14.1 Key takeaways

- RAG architecture connects an embedding model a vector database a retriever and a language model into one system.
- It splits cleanly into offline indexing and online query handling.
- Each component can be improved or scaled independently.

### 14.2 Important points to remember

- Offline indexing happens once well ahead of any user query.
- The online query path should stay as lean and fast as possible.
- The next lesson covers RAG workflow walking through this same architecture step by step.

### 14.3 Quick revision

RAG architecture connects a chunker and an embedding model and a vector database and a retriever and a language model into one system. It is split cleanly between offline indexing and online query handling. The next lesson covers RAG workflow and walks through this architecture one step at a time.

