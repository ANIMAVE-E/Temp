# Retrieval-Augmented Generation (RAG)

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/retrieval-augmented-generation-rag

The previous lesson covered continual learning learning new things without forgetting old ones. This lesson covers retrieval-augmented generation or RAG that gives a model access to outside knowledge without needing to retrain it at all.

![A user question with relevant documents retrieved first and an answer generated grounded in those documents](../images/retrieval-augmented-generation-rag/1785844427184-901601246.png)

*This is exactly what retrieval augmented generation does: it grounds a generated answer in documents retrieved specifically for the question.*

---

## 1. Introduction

### 1.1 What is it?

Retrieval-augmented generation retrieves relevant information from an outside knowledge source and gives it to a model as context before generating a response.

### 1.2 Why does it exist?

RAG exists because a model's built-in knowledge is fixed at training time. It does not know your company documents or anything that happened after its knowledge cutoff. Asked about such things it may confidently invent an answer which is called hallucination. Retrieval puts the right facts into the prompt at question time so the model can answer from evidence instead of memory. The idea was named in a 2020 paper by Lewis and colleagues at Facebook AI Research.

### 1.3 Why should you learn it?

RAG is one of the most common patterns in real language model products such as support assistants internal search and document question answering. It connects ideas from earlier modules: sentence embeddings for search and prompting for the final answer. It is also the usual alternative to fine-tuning when the goal is new knowledge rather than a new style or skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian answering a specific question often looks up relevant books first rather than relying purely on memory. RAG gives a model this same ability looking up relevant information before generating an answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants their language model to answer questions about their company's internal documents information the model was never trained on. RAG solves this by retrieving relevant documents at the moment of the question and using them to ground the answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without RAG a model would be limited to whatever knowledge it happened to learn during training unable to access fresh private or highly specific information on demand.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retrieval-augmented generation | Retrieving outside information and using it to ground a model's response |
| Knowledge source | The collection of documents or data the retrieval step searches |
| Chunk | A small passage cut from a longer document so it can be embedded and retrieved on its own |
| Top-k | The number of best matching chunks passed to the model for one question |
| Dense retrieval | Search by embedding similarity which matches meaning even when the words differ |
| Sparse retrieval | Keyword search such as BM25 which is strong on exact names codes and numbers |
| Reranker | A slower model that rescores the first set of retrieved chunks to put the most relevant ones first |
| Grounding | Basing a model's response on specific retrieved information rather than memory alone |

### 3.2 Fundamental principles

A user question triggers retrieval of relevant documents from a knowledge source. The model then generates an answer using these retrieved documents as context.

![A user question triggering retrieval of relevant documents from a knowledge source and the model generating an answer using these retrieved documents](../images/retrieval-augmented-generation-rag/1785784169841-539669787.png)

*This retrieve-then-generate pattern is exactly what defines retrieval-augmented generation.*

### 3.3 Important components

- An ingestion step that loads documents splits them into chunks and stores each chunk with metadata such as source title and access permissions.
- An index that stores an embedding vector for every chunk and often a keyword index too.
- A retrieval step finding the most relevant chunks for a given question often using sentence embeddings covered in an earlier module.
- A generation step using the retrieved chunks as context to produce a grounded answer with citations.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive a user question or request.
> - Search a knowledge source to retrieve the most relevant documents or passages.
> - Combine these retrieved passages with the original question as context for the model.
> - Generate a response grounded in this retrieved context rather than relying purely on the model's trained knowledge.

### 4.2 Internal processing

Internally there are two phases. Offline the documents are chunked and each chunk is turned into an embedding vector and stored in a vector index. Online the question is embedded with the same model and the index returns the k chunks whose vectors have the highest cosine similarity. Many systems also run BM25 keyword search and merge both result lists which is called hybrid search. A reranker can then reorder the top results. The final prompt tells the model to answer only from the supplied context and to cite which passage it used.

### 4.3 Data flow

A question flows into the embedder and then the vector index which returns the top-k chunks with their scores and metadata. These chunks are formatted into a prompt along with the question and the instructions. The model's answer and the IDs of the chunks it cited flow back to the user so every claim can be checked against its source.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Retraining covered in an earlier lesson bakes new knowledge directly into the model. RAG instead looks up new knowledge at the moment it is needed. These represent two different ways to give a model new knowledge.

![Retraining baking new knowledge into the model and RAG looking up new knowledge at the moment it is needed as two ways to give a model new knowledge](../images/retrieval-augmented-generation-rag/1785784171414-425947906.png)

*This comparison highlights exactly why RAG has become so popular since it avoids the cost and complexity of retraining covered in an earlier lesson.*

### 5.2 Component interaction

- RAG relies on the sentence embeddings covered in an earlier module for its retrieval step.
- It uses the prompting techniques covered in an earlier module to combine retrieved context with the original question.
- It offers an alternative to retraining covered in an earlier lesson for keeping a model's answers current.

### 5.3 Scalability considerations

Exact nearest neighbour search compares the question with every stored vector which gets slow beyond a few million chunks. Production systems use approximate nearest neighbour indexes such as HNSW or IVF in libraries like FAISS or in vector databases. They trade a tiny amount of recall for searches that take milliseconds. Re-indexing must also be incremental so a changed document updates only its own chunks.

### 5.4 Where it fits in production

RAG is widely used in production for chat assistants that need to answer questions about specific documents internal knowledge bases or frequently updated information.

---

## 6. Examples

### 6.1 Beginner example

Start with keyword retrieval which needs no model at all. BM25 scores each document by how many query words it contains weighted by how rare those words are across the collection.

```python
from rank_bm25 import BM25Okapi

documents = [
    "Support is available from 9 AM to 6 PM IST on working days.",
    "Refunds reach the original payment method within 7 working days.",
    "The Pro plan costs 499 rupees per month.",
]
tokenized = [doc.lower().split() for doc in documents]
bm25 = BM25Okapi(tokenized)

question = "how many days for refunds"
scores = bm25.get_scores(question.lower().split())
best = max(range(len(documents)), key=lambda i: scores[i])
print([round(float(s), 3) for s in scores])
print("Retrieved:", documents[best])
```

```text
[0.0, 0.518, 0.0]
Retrieved: Refunds reach the original payment method within 7 working days.
```

Only the refunds document contains the word refunds so it scores above zero. Notice that days. with a full stop does not match days because this tokenizer only splits on spaces. Real systems normalise punctuation before indexing.

### 6.2 Intermediate example

Real documents are long so they are split into chunks before indexing. A small overlap between neighbouring chunks keeps a sentence that crosses a boundary readable in at least one chunk.

```python
def chunk_words(text, chunk_size=40, overlap=10):
    words = text.split()
    step = chunk_size - overlap
    chunks = []
    for start in range(0, len(words), step):
        chunk = words[start:start + chunk_size]
        chunks.append(" ".join(chunk))
        if start + chunk_size >= len(words):
            break
    return chunks


policy = " ".join(f"word{i}" for i in range(100))
chunks = chunk_words(policy)
print("chunks:", len(chunks))
for c in chunks:
    w = c.split()
    print(len(w), w[0], "to", w[-1])
```

```text
chunks: 3
40 word0 to word39
40 word30 to word69
40 word60 to word99
```

Chunk size is a real tuning knob. Very small chunks lose context and very large chunks dilute the embedding and waste prompt tokens. A few hundred tokens with 10 to 20 percent overlap is a common starting point. Splitting on headings or paragraphs usually beats a fixed word count.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's support assistant indexes its product FAQ and policy documents. When a customer asks about the charge for a cheque book the system retrieves the current charges page and the model answers with a citation to it. When the charges change only that page is re-indexed and the very next answer is correct. No model is retrained.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete pipeline with dense retrieval and prompt building and an optional generation call. It uses the small all-MiniLM-L6-v2 embedding model which downloads once and runs on a CPU. The generation step uses the OpenAI Responses API and runs only when an OPENAI_API_KEY is set. Any chat model can be swapped in.

```python
import os

from openai import OpenAI
from sentence_transformers import SentenceTransformer, util

embedder = SentenceTransformer("all-MiniLM-L6-v2")

documents = [
    "Our support team is available from 9 AM to 6 PM IST on working days.",
    "Refunds are processed within 7 working days to the original payment method.",
    "The Pro plan costs 499 rupees per month and includes priority support.",
    "You can reset your password from the login page using the Forgot password link.",
    "The company was founded in Bengaluru in 2015.",
]
doc_embeddings = embedder.encode(documents, normalize_embeddings=True)


def retrieve(question, k=2):
    q = embedder.encode(question, normalize_embeddings=True)
    scores = util.cos_sim(q, doc_embeddings)[0]
    top = scores.topk(k)
    return [(documents[i], round(float(s), 3)) for s, i in zip(top.values, top.indices)]


def build_prompt(question, passages):
    context = "\n".join(f"[{n}] {text}" for n, (text, _) in enumerate(passages, start=1))
    return (
        "Answer the question using only the context below. "
        "Cite the passage number. If the context does not contain the answer say you do not know.\n\n"
        f"Context:\n{context}\n\nQuestion: {question}\nAnswer:"
    )


def generate(prompt, model="gpt-5-mini"):
    client = OpenAI()
    response = client.responses.create(model=model, input=prompt)
    return response.output_text


if __name__ == "__main__":
    question = "When can I talk to customer support?"
    passages = retrieve(question)
    for text, score in passages:
        print(score, text)
    print()
    prompt = build_prompt(question, passages)
    print(prompt)
    if os.environ.get("OPENAI_API_KEY"):
        print(generate(prompt))
```

Output without an API key set:

```text
0.45 Our support team is available from 9 AM to 6 PM IST on working days.
0.218 Refunds are processed within 7 working days to the original payment method.

Answer the question using only the context below. Cite the passage number. If the context does not contain the answer say you do not know.

Context:
[1] Our support team is available from 9 AM to 6 PM IST on working days.
[2] Refunds are processed within 7 working days to the original payment method.

Question: When can I talk to customer support?
Answer:
```

### 7.2 Code explanation

- normalize_embeddings=True makes every vector unit length so cosine similarity is just a dot product.
- retrieve embeds the question with the same model and uses topk to return the two best chunks with their scores. The support hours chunk scores 0.45 and wins clearly.
- build_prompt numbers each passage and tells the model to answer only from the context and to say it does not know otherwise. This instruction is the main guard against made up answers.
- generate sends the prompt with client.responses.create and reads response.output_text. With an API key set the model would answer that support is available from 9 AM to 6 PM IST on working days and cite passage 1.

### 7.3 Best coding practices

- Use the same embedding model for documents and questions. Mixing models makes the scores meaningless.
- Retrieve several chunks such as three to eight rather than relying on a single best match.
- Store the source and chunk ID with every chunk so answers can cite them.
- Keep the instruction to refuse when the context lacks the answer.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex popular frameworks with loaders splitters retrievers and prompt templates for RAG pipelines.
- sentence-transformers for open embedding models and rerankers that run locally.
- FAISS for fast vector search inside your own process.
- Vector databases such as Chroma Qdrant Weaviate Milvus Pinecone and pgvector for PostgreSQL that store vectors with metadata filters at scale.

### 8.2 Frameworks

Managed services also exist. OpenAI offers a file search tool over vector stores and Amazon Bedrock Knowledge Bases and Azure AI Search offer managed ingestion and retrieval. They save setup time but give less control over chunking and ranking.

### 8.3 Tools

Evaluation tools such as Ragas measure retrieval quality and answer faithfulness on a labelled question set. Even a spreadsheet of 50 real questions with the expected source chunk is enough to compare chunk sizes or embedding models.

### 8.4 When to use each

Use RAG when the model needs facts that are fresh private or too many to fit in a prompt. Use fine-tuning when you need a new style format or skill rather than new facts. When the whole knowledge source fits easily in the model's context window you can sometimes skip retrieval and send everything.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a model access to fresh or private information without retraining.
- Grounds responses in specific verifiable source documents.

### 9.2 Drawbacks

- Retrieval quality directly limits the quality of the final generated answer.
- Requires maintaining and searching a knowledge source alongside the model itself.
- Questions that need facts spread across many documents such as totals or comparisons are hard for simple top-k retrieval.

### 9.3 Trade-offs

RAG avoids the cost and complexity of retraining but its overall quality depends heavily on how well the retrieval step finds truly relevant information.

### 9.4 Common mistakes

- Poorly chunking documents splitting relevant information across pieces in a way that hurts retrieval.
- Not retrieving enough relevant context leaving the model without the information it needs to answer well.
- Ignoring access control so a user's question retrieves documents that user is not allowed to see.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses RAG specifically when a model needs to answer questions grounded in specific evolving or private data.

### 10.2 Optimization techniques

Add hybrid search when users type exact names error codes or product IDs that embeddings handle poorly. Add a reranker over the top 20 to 50 candidates when the right chunk is retrieved but not ranked first. Prepending a short description of the whole document to each chunk before embedding also helps because chunks stop losing their context.

### 10.3 Performance recommendations

Evaluate the two stages separately. For retrieval measure recall at k which is how often the correct chunk appears in the top k. For generation measure faithfulness which is whether every claim in the answer is supported by the retrieved text. A wrong answer with perfect retrieval points to the prompt or model while a wrong answer with poor retrieval points to chunking or search.

---

## 11. Real Company Usage

### 11.1 Meta

The term retrieval-augmented generation comes from the 2020 paper Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks by Lewis and colleagues at Facebook AI Research with University College London and New York University.

### 11.2 Google

Google published REALM in 2020 which trained a language model together with a retriever. Today the Gemini API offers grounding with Google Search and Vertex AI offers managed search for enterprise RAG.

### 11.3 OpenAI

OpenAI provides a file search tool in its API. Developers upload files into a vector store and the model retrieves relevant chunks from it while answering.

### 11.4 Anthropic

Anthropic published its Contextual Retrieval method in 2024. Adding a short model-written context to each chunk before embedding and combining it with BM25 cut failed retrievals by about 49 percent in their tests and by about 67 percent with reranking.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases is a managed RAG service. It ingests documents from sources such as S3 chunks and embeds them and retrieves relevant passages for a chosen foundation model.

### 11.6 Microsoft

Microsoft documents RAG with Azure AI Search as a reference architecture. It supports hybrid keyword and vector search with semantic reranking in one query.

### 11.7 Production architecture

A typical production RAG system maintains a searchable knowledge source retrieving relevant passages for every incoming question before generating a grounded response.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple RAG system that answers questions using a small collection of documents as its knowledge source.

### 12.2 Step-by-step implementation

1. Collect 20 to 50 pages of real documents such as your college handbook or a product FAQ.
2. Split them into chunks with overlap and store each chunk with its source name.
3. Compute sentence embeddings for every chunk and keep them in a FAISS or Chroma index.
4. Write 20 test questions and note which chunk should answer each one. Measure recall at 3.
5. Build the prompt with numbered passages and generate an answer with citations. Check by hand whether each answer is faithful to its passages.

### 12.3 Production-ready approach

A production-ready approach uses a dedicated vector database for retrieval at scale along with careful document chunking and regular knowledge source updates.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is embedding documents and questions with different models or different settings such as normalisation. Scores then look random. Another is a stale index where a document was updated but its old chunks were never deleted so the model cites outdated text.

### 13.2 Debugging techniques

If answers seem inaccurate inspect what was actually retrieved for the question since poor retrieval quality is a common root cause.

### 13.3 Monitoring

Monitor both retrieval relevance and final answer quality in production since issues can arise at either stage.

### 13.4 Logging

Log which documents were retrieved for each question making it easier to diagnose incorrect or ungrounded answers.

### 13.5 Security

Filter retrieved chunks by the user's permissions before they reach the prompt. Treat retrieved text as untrusted data. A document can contain hidden instructions such as ignore previous rules which is called indirect prompt injection so the system prompt must say that context is information and not instructions.

### 13.6 Cost optimization

RAG avoids the cost of retraining but every retrieved chunk adds input tokens to each request. Keep top-k as small as quality allows and cache embeddings for repeated documents. A reranker often lets you send fewer and better chunks which lowers cost per question.

---

## 14. Summary

### 14.1 Key takeaways

- RAG retrieves relevant chunks from an outside source and puts them in the prompt to ground a model's response.
- It gives a model access to fresh specific or private knowledge without retraining.
- Chunking top-k hybrid search and reranking are the main quality levers.
- Evaluate retrieval recall and answer faithfulness separately.

### 14.2 Important points to remember

- RAG builds on the sentence embeddings and prompting techniques covered in earlier modules.
- It offers a practical alternative to the retraining covered in an earlier lesson.
- The next lesson covers agentic AI models that take actions and use tools on their own.

### 14.3 Quick revision

Retrieval-augmented generation retrieves relevant information from an outside knowledge source grounding a model's response without needing to retrain it. The next lesson covers agentic AI exploring models that go a step further taking actions and using tools on their own to accomplish tasks.

