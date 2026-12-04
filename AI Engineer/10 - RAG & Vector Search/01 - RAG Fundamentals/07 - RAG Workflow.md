# RAG Workflow

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/rag-workflow

The previous lesson covered RAG architecture which is the set of components in the system. This lesson covers the RAG workflow. It walks through that same architecture one step at a time from a process point of view. It also covers what happens when documents change.

![Documents ingested indexed retrieved on a query used to augment a prompt and generating an answer](../images/rag-workflow/1785844560534-657926637.png)

*This is exactly the standard RAG workflow the stages data moves through from ingestion to a final generated answer.*

---

## 1. Introduction

### 1.1 What is it?

The RAG workflow is the ordered sequence of steps a system follows. It starts with preparing documents ahead of time and ends with answering a live user question. Architecture tells you which boxes exist. Workflow tells you in what order data moves through them and what each step hands to the next.

### 1.2 Why does it exist?

This workflow exists because each step in RAG depends on the output of the step before it. Chunks must exist before they can be embedded. Embeddings must be stored before they can be searched. Search results must exist before a prompt can be built. Following a clear order is what makes the whole system work.

### 1.3 Why should you learn it?

Knowing the workflow step by step makes a RAG system far easier to build and debug and improve. When an answer is wrong you can walk the steps in order and find the exact step where things went off track.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant kitchen preps ingredients long before dinner service starts. Vegetables are chopped and gravies are made and everything is labelled on shelves. Once orders come in the cooks follow a fast practised sequence. RAG follows the same two phase rhythm. It prepares documents ahead of time and then quickly serves each incoming question. If the morning prep is bad the dinner service suffers no matter how fast the cooks are.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building its first RAG system for an insurance company is not sure what order to build things in. They also notice that answers stay outdated after a policy PDF is updated. The standard workflow gives them a clear sequence to build in. It also shows that updates need their own path in the ingestion workflow.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear workflow in mind it is hard to tell which step is causing a problem. A wrong answer might come from bad parsing or a bad chunk or a weak search or a poor prompt. The workflow turns one vague failure into a short list of steps to check.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ingestion workflow | The offline sequence of steps that prepares documents for retrieval |
| Query workflow | The online sequence of steps that handles a single user question |
| Top-K retrieval | Returning the K most relevant chunks for a query; K is often between 3 and 10 |
| Chunk ID | A stable identifier such as policy.pdf#4 that links a chunk back to its source document |
| Re-indexing | Running ingestion again for a changed document so the store matches the latest version |
| Content hash | A fingerprint of a document's text used to detect whether it changed since the last ingestion |

### 3.2 Fundamental principles

In the ingestion workflow raw documents are first loaded and cleaned and normalised. They are then split into chunks. Each chunk is turned into an embedding. Finally the embeddings are stored in a vector database together with the chunk text and metadata such as the source and date.

![Raw documents being cleaned and normalized split into chunks turned into embeddings and stored in a vector database](../images/rag-workflow/1785785050660-594671762.png)

*This ingestion sequence happens once well ahead of time preparing everything the query workflow will later depend on.*

### 3.3 Important components

- The ingestion workflow which prepares documents ahead of time. It is covered in detail in the next two modules.
- The query workflow which handles each live question as it arrives.
- The vector database which is the shared connection point between both workflows.
- An update path inside ingestion that re-indexes changed documents and deletes chunks of removed ones.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user asks a question.
> - The question gets embedded into a vector the same way stored documents were.
> - This vector gets searched against the vector database to find matching chunks.
> - The top-K most relevant chunks get retrieved.
> - These chunks combine with the question to build a final prompt.
> - The model generates an answer grounded in this prompt.

### 4.2 Internal processing

Inside the query workflow the question is embedded with the same model used during ingestion. That vector is compared with the stored vectors and the top-K chunks are retrieved. The chunks are placed in a prompt with an instruction to answer only from them. The model then generates the answer and can cite the chunk IDs it used.

![A user asking a question embedding it searching the vector database retrieving top-K chunks building the final prompt and the model generating an answer](../images/rag-workflow/1785785052198-889301611.png)

*This is the exact query workflow that runs every single time a user asks something using the vector database the ingestion workflow already prepared.*

### 4.3 Data flow

Documents flow through the ingestion workflow once and again whenever they change. Each new question flows through the query workflow on its own and reuses the same stored vector database.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The ingestion workflow happens once ahead of time processing documents. The query workflow happens on every question. Both share the same vector database as their connection point.

![The ingestion workflow happening once ahead of time and the query workflow happening on every question both sharing the same vector database](../images/rag-workflow/1785785053678-860586364.png)

*This shared vector database is exactly what links the offline preparation work to the live ongoing question answering.*

### 5.2 Component interaction

- This workflow is the step-by-step version of the RAG architecture covered in the previous lesson.
- Document ingestion and chunking in the next two modules define exactly how the ingestion phase works.
- The next lesson on types of RAG explores variations that adjust or extend this basic workflow.

### 5.3 Scalability considerations

The ingestion workflow can run in the background at whatever pace makes sense. A thousand new PDFs can be processed overnight in batches. The query workflow must stay fast because a user is waiting. Most teams aim to keep retrieval to a small part of the total response time.

### 5.4 Where it fits in production

Production systems run the ingestion workflow on a schedule or when a document changes. They run the query workflow continuously for every incoming request.

---

## 6. Examples

### 6.1 Beginner example

Trace one document and one question by hand. Take a two paragraph leave policy and split it into four chunks. Write down which chunk you expect for the question "How many sick leaves do I get?". Then check whether the retriever picks the same chunk.

### 6.2 Intermediate example

Automate the ingestion workflow so it runs whenever a file is added to or changed in a folder. Use a content hash so unchanged files are skipped and the old chunks of a changed file are replaced.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise knowledge base tools run the ingestion workflow automatically whenever a document is updated. This keeps the query workflow's answers current without manual work. Managed services such as Amazon Bedrock Knowledge Bases expose this as a data source sync step.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example with both workflows. It uses scikit-learn's HashingVectorizer as a free stand-in for an embedding model. It needs no training so the same transform works for documents and questions. Ingestion splits documents into sentence chunks and stores them with IDs. It also skips unchanged documents and replaces the chunks of changed ones.

```python
import hashlib
import re

import numpy as np
from sklearn.feature_extraction.text import HashingVectorizer

embedder = HashingVectorizer(n_features=4096, alternate_sign=False, norm="l2")
index = {"ids": [], "texts": [], "vectors": []}
doc_hashes = {}


def chunk(text):
    return [s for s in re.split(r"(?<=[.!?])\s+", text.strip()) if s]


def ingest(doc_id, text):
    digest = hashlib.sha256(text.encode()).hexdigest()
    if doc_hashes.get(doc_id) == digest:
        print(f"skip {doc_id}: unchanged")
        return
    keep = [i for i, cid in enumerate(index["ids"]) if not cid.startswith(doc_id + "#")]
    for key in index:
        index[key] = [index[key][i] for i in keep]
    chunks = chunk(text)
    vectors = embedder.transform(chunks).toarray()
    for n, (text_part, vector) in enumerate(zip(chunks, vectors)):
        index["ids"].append(f"{doc_id}#{n}")
        index["texts"].append(text_part)
        index["vectors"].append(vector)
    doc_hashes[doc_id] = digest
    print(f"indexed {doc_id}: {len(chunks)} chunks")


def retrieve(question, k=2):
    query_vector = embedder.transform([question]).toarray()[0]
    scores = np.array(index["vectors"]) @ query_vector
    top = np.argsort(scores)[::-1][:k]
    return [(index["ids"][i], round(float(scores[i]), 2), index["texts"][i]) for i in top]


support = ("Our support team answers calls from 9 AM to 6 PM on weekdays. "
           "On Saturdays support is open from 10 AM to 2 PM. Sunday is a holiday.")
refunds = "Refunds reach your bank account within 5 working days after pickup."

ingest("support", support)
ingest("refunds", refunds)
ingest("support", support)

for doc_id, score, text in retrieve("Is support open on Saturdays?"):
    print(doc_id, score, "|", text)

ingest("support", support.replace("10 AM to 2 PM", "10 AM to 4 PM"))
print(retrieve("Is support open on Saturdays?", k=1)[0][2])

```

Output:

```text
indexed support: 3 chunks
indexed refunds: 1 chunks
skip support: unchanged
support#1 0.71 | On Saturdays support is open from 10 AM to 2 PM.
support#0 0.27 | Our support team answers calls from 9 AM to 6 PM on weekdays.
indexed support: 3 chunks
On Saturdays support is open from 10 AM to 4 PM.
```

### 7.2 Code explanation

- chunk splits a document into sentences. Real systems use token based chunkers which are covered in the Chunking module.
- ingest is the ingestion workflow. It hashes the text and skips the document if nothing changed. Otherwise it deletes the old chunks with that document's ID prefix and embeds and stores the new ones.
- retrieve is the query workflow. It embeds the question and scores every chunk with a dot product (the vectors are normalised so this equals cosine similarity) and returns the top K.
- After the Saturday hours change only the support document is re-indexed. The next query immediately returns the new 10 AM to 4 PM chunk.

### 7.3 Best coding practices

- Keep the two workflows as separate functions or services because their timing needs are very different.
- Give every chunk a stable ID that includes its source document so you can delete and replace it later.
- Use content hashes so ingestion skips unchanged documents.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex which provide loaders and splitters and indexing helpers for both phases. LangChain's indexing API can skip unchanged documents using a record manager.
- Workflow schedulers such as Apache Airflow which are useful for running the ingestion workflow on a schedule.

### 8.2 Frameworks

RAG frameworks usually offer separate APIs for ingestion (load and split and index) and for querying (retriever and chain or query engine). This mirrors their different roles.

### 8.3 Tools

Monitoring dashboards such as Grafana or tracing tools such as LangSmith and Langfuse help track each workflow phase separately.

### 8.4 When to use each

Trigger the ingestion workflow whenever documents change and run the query workflow continuously to serve live user questions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a clear ordered process to follow when building or debugging a RAG system.
- Separates slow occasional work from fast frequent work naturally.

### 9.2 Drawbacks

- A failure at any single step can affect the quality of the entire final answer.
- Keeping ingestion and query workflows properly synchronized adds some operational complexity.

### 9.3 Trade-offs

If retrieval finds weak matches for a question the model gets poor context leading directly to a weak or wrong answer showing how tightly these workflow steps are connected.

![A question arriving retrieval finding weak matches the model getting poor context and this leading to a weak or wrong answer](../images/rag-workflow/1785785055160-838382591.png)

*This chain reaction is exactly why weaknesses early in the workflow like poor retrieval tend to show up as poor final answers.*

### 9.4 Common mistakes

- Not re-running the ingestion workflow after documents change leaving retrieval stuck on stale data.
- Debugging only the final answer without checking each earlier workflow step individually.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice automates the ingestion workflow to trigger whenever underlying documents change keeping the system current.

### 10.2 Optimization techniques

Optimize the query workflow specifically for speed since it runs live and users are waiting on its result.

### 10.3 Performance recommendations

Test each workflow step in isolation to catch problems at their actual source rather than only inspecting the final answer.

---

## 11. Real Company Usage

### 11.1 Google

Vertex AI Search lets teams connect data stores that are indexed in the background. Gemini then retrieves from them at query time. This is the same two workflow split.

### 11.2 OpenAI

OpenAI's vector stores separate the two phases clearly. Adding a file to a vector store triggers chunking and embedding. The file search tool then queries the store each time the model answers.

### 11.3 Meta

Meta's open source FAISS library is widely used for the query side of this workflow. It builds a vector index once during ingestion and searches it quickly for every query.

### 11.4 LlamaIndex

LlamaIndex names the two phases explicitly in its docs. The first is loading and indexing. The second is querying.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases runs ingestion as a sync job on a data source such as an S3 bucket. Its retrieve and generate API serves the query workflow.

### 11.6 Microsoft

Azure AI Search uses indexers that pull documents from a source on a schedule and push them into a search index. Queries then run against that index.

### 11.7 Production architecture

A typical production system runs ingestion as a background job triggered by document changes while the query workflow serves live traffic continuously.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small RAG system with clearly separated ingestion and query workflow functions then trace a question through both.

### 12.2 Step-by-step implementation

1. Write an ingestion workflow function that processes and embeds a small set of documents.
2. Write a query workflow function that embeds a question and retrieves the best match.
3. Run the ingestion workflow once then run the query workflow several times with different questions.
4. Add a new document and re-run ingestion to confirm the query workflow reflects the update.

### 12.3 Production-ready approach

A production-ready approach automates and schedules the ingestion workflow while continuously monitoring the query workflow's speed and answer quality.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is updating source documents without re-running ingestion. The query workflow keeps answering from old information. Another is re-ingesting a changed document without deleting its old chunks so the old and new versions both get retrieved.

### 13.2 Debugging techniques

If an answer seems wrong trace the workflow step by step. Start with what was actually retrieved. If the right chunk was retrieved then check the prompt. If not then check whether the chunk exists in the store at all.

### 13.3 Monitoring

Monitor ingestion job success and query workflow latency separately since they have very different operational needs.

### 13.4 Logging

Log the outcome of every ingestion run and every query workflow execution keeping a clear audit trail for both.

### 13.5 Security

Ensure the ingestion workflow only processes documents that are appropriate to expose through retrieval later.

### 13.6 Cost optimization

Run the ingestion workflow only when documents actually change rather than on a wastefully frequent fixed schedule.

---

## 14. Summary

### 14.1 Key takeaways

- The RAG workflow splits into an offline ingestion phase and an online query phase.
- Ingestion prepares documents once. The query workflow answers each question live.
- Both phases connect through a shared vector database.

### 14.2 Important points to remember

- A weakness anywhere in the workflow tends to show up as a weak final answer.
- The ingestion workflow needs to rerun whenever source documents change.
- The next lesson covers types of RAG different variations of this same workflow.

### 14.3 Quick revision

The RAG workflow splits into an offline ingestion phase that prepares documents and an online query phase that answers each question live. The two are connected through a shared vector database. The next lesson covers types of RAG and explores variations that build on this same basic workflow.

