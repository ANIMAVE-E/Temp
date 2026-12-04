# RAG Systems

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/rag-systems

The previous lesson covered AI agents which plan and act toward a goal using tool calls. This lesson covers RAG systems. RAG stands for Retrieval Augmented Generation. A RAG system first retrieves relevant pieces of your own documents and then asks the model to answer using only those pieces.

![A question needing grounded up-to-date answers a RAG system retrieving relevant documents before answering resulting in an answer grounded in the retrieved content](../images/rag-systems/1785915700943-586847533.png)

*This is exactly what a RAG system does: retrieving relevant documents and grounding the answer in that retrieved content.*

---

## 1. Introduction

### 1.1 What is it?

A RAG system has two halves. The retrieval half turns your documents into embeddings stores them and finds the pieces most similar to the user's question. The generation half puts those pieces into the prompt and asks an LLM to answer from them and cite them.

### 1.2 Why does it exist?

A model only knows what was in its training data up to its cutoff date. It has never seen your company's refund policy last week's price list or your internal wiki. Fine tuning is slow and costly for facts that change often. RAG lets the model read the right facts at question time so answers stay current and can be checked against a source.

### 1.3 Why should you learn it?

RAG is the most common pattern in real LLM products: support bots internal search and document assistants all use it. This lesson joins the RAG Prompting module (grounding and citations) with the Embeddings APIs module (embedding generation and similarity search) into one working application. The later RAG and Vector Search sub course goes much deeper into chunking hybrid search and re ranking.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A good customer care executive does not answer from memory. They open the policy document find the right paragraph and read from it. If the policy changed yesterday they still give the right answer. A RAG system works the same way: look up first then answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online store's assistant kept telling customers that refunds were allowed within 15 days. The policy had changed to 30 days but the model had learned the old version from the web. Building a RAG system over the current policy pages fixed it. Updating a document now updates the answers within minutes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Agents from the previous lesson decide which actions to take. RAG solves a different problem: giving the model the right facts. The two often combine because retrieval can be one of an agent's tools.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retrieval | Finding the document pieces most relevant to a question |
| Chunk | A small piece of a document such as a paragraph that is embedded and retrieved on its own |
| Embedding | A vector of numbers that captures the meaning of a text so similar texts have similar vectors |
| Vector store | A database that stores embeddings and finds the nearest ones to a query vector |
| Top k | How many of the best matching chunks are returned for one question |
| Augmented prompt | The prompt with the retrieved chunks added as context |
| Grounded answer | An answer based on the retrieved context that cites which chunk it came from |

### 3.2 Fundamental principles

A model alone answers from what it memorised during training. A RAG system answers from text it reads at question time. This changes two things. Facts can be updated by changing documents not the model. Every answer can point to a source so users and testers can check it.

![Model alone answering only from what it learned during training compared with a RAG system answering using retrieved current content as well](../images/rag-systems/1785915704072-616304709.png)

*This comparison shows exactly what makes a RAG system valuable: grounding in current specific content beyond training data.*

### 3.3 Important components

- Ingestion: load documents split them into chunks and create an embedding for each chunk.
- A vector store that holds the chunk embeddings with their text and metadata such as source URL.
- Retrieval: embed the question and find the top k most similar chunks.
- Generation: put the chunks into a prompt that says answer only from this context and cite sources.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - User asks a question.
> - System retrieves relevant documents from a knowledge base.
> - Retrieved content is added to the model's context.
> - The model generates an answer grounded in that content.

### 4.2 Internal processing

There are two flows. Offline ingestion runs when documents change: load split embed and store. Online answering runs on every question: embed the question search the vector store build a prompt with the top chunks and call the LLM. The prompt usually also tells the model to say I do not know when the context does not contain the answer.

![User asking a question system retrieving relevant documents from a knowledge base retrieved content added to the model context model generating an answer grounded in that content](../images/rag-systems/1785915705743-800244543.png)

*This flow is exactly the practical process behind a RAG system producing a grounded accurate answer.*

### 4.3 Data flow

The embeddings API turns both chunks and questions into vectors in the same space. The vector store compares the question vector with stored vectors usually by cosine similarity. The generation model receives only the best chunks and writes the final grounded answer.

![Core components of a RAG system including embeddings API converting text into searchable vectors vector storage holding the searchable document collection and a generation model producing the final grounded answer](../images/rag-systems/1785915707418-557983503.png)

*Recognizing these components together is exactly what a developer needs to build a complete RAG system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In an application ingestion runs as a background job whenever documents are added or changed. The question answering path is part of your API: it embeds the question queries the vector store builds the prompt calls the LLM and returns the answer with its sources.

![An application needing answers grounded in a specific knowledge base documents embedded and stored for fast retrieval relevant documents retrieved for each incoming question model generating a grounded answer using the retrieved content](../images/rag-systems/1785915708970-331492911.png)

*This end-to-end view is exactly how a RAG system fits into a real application needing grounded accurate answers.*

### 5.2 Component interaction

- The next lesson covers document Q and A which applies RAG to files a user uploads such as PDFs.
- This lesson builds on grounding citations and hallucination reduction from the RAG Prompting module and on similarity search and vector storage from the Embeddings APIs module.
- Caching and observability from the API Production Concepts module apply directly: cache embeddings of repeated questions and trace retrieval and generation as separate spans.

### 5.3 Scalability considerations

A plain Python list with brute force cosine similarity works for a few thousand chunks. Beyond that use a vector index such as FAISS or a vector database with approximate nearest neighbour search. Embedding calls during ingestion should be batched as covered in the Batch Embeddings lesson.

### 5.4 Where it fits in production

Production applications use RAG systems for tasks like customer support grounded in documentation internal knowledge search and any question-answering feature needing current specific accuracy.

---

## 6. Examples

### 6.1 Beginner example

Retrieval only with TF IDF from scikit learn. It runs offline and shows how ranking by similarity works. It also shows the weakness of word matching.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

docs = [
    "Refunds are allowed within 30 days of delivery for unused items.",
    "Standard shipping takes 3 to 5 business days across India.",
    "Cash on delivery is available for orders below Rs 10,000.",
]

vectorizer = TfidfVectorizer(stop_words="english")
doc_vectors = vectorizer.fit_transform(docs)

def retrieve(question, top_k=1):
    scores = cosine_similarity(vectorizer.transform([question]), doc_vectors)[0]
    ranked = scores.argsort()[::-1][:top_k]
    return [(docs[i], round(float(scores[i]), 2)) for i in ranked]

for q in ["How many days do I have to get a refund?", "Can I pay cash on delivery?"]:
    print(q, "->", retrieve(q))
```

Output:
How many days do I have to get a refund? -> [('Standard shipping takes 3 to 5 business days across India.', 0.32)]
Can I pay cash on delivery? -> [('Cash on delivery is available for orders below Rs 10,000.', 0.49)]

The second question works. The first one fails because TF IDF treats refund and Refunds as different words and matches only on days. Embedding models compare meaning so they would match the refund question to the refund policy. This is why real RAG systems use embeddings.

### 6.2 Intermediate example

A full RAG answer using the OpenAI embeddings API for retrieval and a chat model for generation. Similarity is computed with numpy so no vector database is needed for a small set. It needs an OPENAI_API_KEY.

```python
import numpy as np
from openai import OpenAI

client = OpenAI()
docs = [
    "Refunds are allowed within 30 days of delivery for unused items.",
    "Standard shipping takes 3 to 5 business days across India.",
    "Cash on delivery is available for orders below Rs 10,000.",
]

def embed(texts):
    response = client.embeddings.create(model="text-embedding-3-small", input=texts)
    return np.array([item.embedding for item in response.data])

doc_vectors = embed(docs)

def answer(question, top_k=2):
    q = embed([question])[0]
    scores = doc_vectors @ q / (np.linalg.norm(doc_vectors, axis=1) * np.linalg.norm(q))
    top = scores.argsort()[::-1][:top_k]
    context = "\n".join(f"[{i + 1}] {docs[i]}" for i in top)
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[
            {"role": "system", "content": "Answer only from the context. Cite sources like [1]. "
                                          "If the context does not contain the answer, say you do not know."},
            {"role": "user", "content": f"Context:\n{context}\n\nQuestion: {question}"},
        ],
    )
    return response.choices[0].message.content

print(answer("Can I return a book after two weeks?"))
```

The model sees only the two best matching chunks numbered as sources. The system prompt makes it cite them and admit when the answer is missing which is the grounding technique from the RAG Prompting module.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A software company's support assistant indexes its documentation and help articles. When a page is updated a background job re embeds only that page. Each answer shows links to the pages it used so customers and support staff can check it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete small RAG pipeline that runs offline. It uses TF IDF in place of an embeddings API and a fake LLM so you can see every step. It also refuses to answer when nothing relevant is found.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

class SimpleRAG:
    def __init__(self, documents, min_score=0.1):
        self.documents = documents
        self.min_score = min_score
        self.vectorizer = TfidfVectorizer(stop_words="english")
        self.doc_vectors = self.vectorizer.fit_transform(documents)

    def retrieve(self, question, top_k=2):
        scores = cosine_similarity(self.vectorizer.transform([question]), self.doc_vectors)[0]
        ranked = scores.argsort()[::-1][:top_k]
        return [i for i in ranked if scores[i] >= self.min_score]

    def build_prompt(self, question, doc_ids):
        context = "\n".join(f"[{i + 1}] {self.documents[i]}" for i in doc_ids)
        return (
            "Answer only from the context below and cite sources like [1].\n"
            "If the answer is not in the context, say you do not know.\n\n"
            f"Context:\n{context}\n\nQuestion: {question}"
        )

    def ask(self, question, llm):
        doc_ids = self.retrieve(question)
        if not doc_ids:
            return "I do not know. No matching document was found."
        return llm(self.build_prompt(question, doc_ids))

def fake_llm(prompt):
    first_source = prompt.split("Context:\n")[1].splitlines()[0]
    return f"According to {first_source}"

if __name__ == "__main__":
    rag = SimpleRAG([
        "Refunds are allowed within 30 days of delivery for unused items.",
        "Standard shipping takes 3 to 5 business days across India.",
        "Cash on delivery is available for orders below Rs 10,000.",
    ])
    print(rag.build_prompt("How long does shipping take?", rag.retrieve("How long does shipping take?")))
    print("---")
    print(rag.ask("How long does shipping take?", fake_llm))
    print(rag.ask("Do you sell gift cards?", fake_llm))

# Answer only from the context below and cite sources like [1].
# If the answer is not in the context, say you do not know.
#
# Context:
# [2] Standard shipping takes 3 to 5 business days across India.
#
# Question: How long does shipping take?
# ---
# According to [2] Standard shipping takes 3 to 5 business days across India.
# I do not know. No matching document was found.
```

### 7.2 Code explanation

- retrieve ranks every document by cosine similarity to the question and keeps the top k that pass min_score. In a real system the vectorizer is replaced by an embeddings API and the matrix by a vector store.
- build_prompt numbers each chunk by its document position so the model can cite it and tells the model to say it does not know when the answer is missing.
- ask skips the LLM call entirely when nothing passes the score threshold. This saves cost and avoids a made up answer.
- fake_llm stands in for a real chat API call and simply quotes the first source.

### 7.3 Best coding practices

- Use an embeddings model and a vector index for real retrieval instead of word matching.
- Store the source and chunk position with every chunk so answers can cite them.
- Use the same embedding model for documents and questions. Vectors from different models cannot be compared.
- Keep retrieved context focused: a few highly relevant chunks beat many loosely related ones.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Embedding APIs such as OpenAI text-embedding-3-small or open source models through sentence-transformers.
- Vector stores such as FAISS Chroma pgvector Qdrant and Pinecone.
- LlamaIndex and LangChain which provide loaders splitters retrievers and RAG chains. Both are covered in the Frameworks and Tools module.

### 8.2 Frameworks

RAG frameworks such as LlamaIndex save you from writing loaders text splitters and retriever code by hand. Build one small pipeline yourself first as in this lesson so you understand what each framework step does.

### 8.3 Tools

Document loaders such as pypdf and Unstructured extract text from PDFs and web pages. Text splitters cut it into chunks. Evaluation tools such as Ragas measure whether answers are faithful to the retrieved context.

### 8.4 When to use each

Use RAG when answers must come from specific current or private content. Use fine tuning when you need a new style or format rather than new facts. Use a plain prompt when the whole document already fits comfortably in the context window.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers use current and private content the model was never trained on.
- Updating knowledge means updating documents not retraining the model.
- Answers can cite sources which makes them easy to check and reduces hallucination.

### 9.2 Drawbacks

- If retrieval returns the wrong chunks even the best model gives a wrong answer.
- Ingestion chunking and re indexing add moving parts that must be maintained.
- Each question adds an embedding call and a vector search to latency.

### 9.3 Trade-offs

RAG systems trade some added infrastructure complexity for meaningfully more accurate grounded answers.

### 9.4 Common mistakes

- Chunks that are too large dilute the context and chunks that are too small lose meaning.
- Forgetting to re index when documents change so answers stay stale.
- Not telling the model to say I do not know so it fills gaps from memory.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to chunk by structure such as headings or paragraphs keep source metadata with every chunk retrieve a small top k ask for citations and evaluate both retrieval and answers on a fixed set of real questions.

### 10.2 Optimization techniques

Chunks of a few hundred tokens with a small overlap are a common starting point. Tune chunk size and top k on your own test questions. Hybrid search that combines keyword and embedding scores often helps with product codes and names; it is covered in the RAG and Vector Search sub course.

### 10.3 Performance recommendations

Embed documents in batches during ingestion and cache the embedding of frequent questions. Measure retrieval quality separately from answer quality so you know which half to fix.

---

## 11. Real Company Usage

### 11.1 OpenAI: File Search

OpenAI offers a hosted file search tool in its Responses API. You upload files to a vector store and the model retrieves from them while answering.

### 11.2 Google: Vertex AI Search

Google Cloud's Vertex AI Search and the Vertex AI RAG Engine let companies ground Gemini answers in their own data.

### 11.3 Notion: Notion AI Q and A

Notion AI can answer questions using the pages in a user's workspace and links back to the pages it used.

### 11.4 Zendesk: AI agents

Zendesk's AI agents answer customer questions using a company's help centre articles before handing over to a human agent.

### 11.5 Perplexity

Perplexity is a well known RAG style product. It searches the web for each question and writes an answer with numbered citations to the pages it used.

### 11.6 GitHub: Copilot

GitHub Copilot Chat retrieves relevant code and files from a repository to ground its answers about that codebase.

### 11.7 Production architecture

A typical production architecture has an ingestion job that chunks and embeds documents into a vector store and an API that retrieves the top chunks builds a grounded prompt and returns the answer with source links. Both are traced and evaluated regularly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a FAQ bot for a small online shop. It should answer from a set of policy documents with citations and say it does not know for anything else.

### 12.2 Step-by-step implementation

1. Write 10 to 20 short policy paragraphs as your documents.
2. Embed them and store the vectors with their text and an ID.
3. Write a retrieve function that returns the top 3 chunks with scores.
4. Build a prompt that asks for citations and an I do not know fallback.
5. Test with questions that are answered not answered and phrased with different words than the documents.

### 12.3 Production-ready approach

A production ready approach uses a real vector database a re index job on every document change access control filters on retrieval and an evaluation set that is run after every change to chunking prompts or models.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a correct document that never gets retrieved. Typical causes are chunks cut in the middle of a sentence different embedding models used for ingestion and querying or a forgotten re index after an update.

### 13.2 Debugging techniques

When an answer is wrong first look at the retrieved chunks. If the right chunk is missing fix retrieval. If it is present but the answer is still wrong fix the prompt or the model.

### 13.3 Monitoring

Monitor retrieval relevance and answer accuracy over time especially as the document collection changes.

### 13.4 Logging

Log the retrieved documents alongside every generated answer supporting debugging of inaccurate responses.

### 13.5 Security

Apply the user's access rights during retrieval so the model never sees documents the user is not allowed to read. Treat retrieved text as untrusted because a document can contain prompt injection.

### 13.6 Cost optimization

Keep retrieved context focused and appropriately sized since a larger context adds directly to generation cost.

---

## 14. Summary

### 14.1 Key takeaways

- A RAG system retrieves relevant chunks of your documents and has the model answer from them with citations.
- Ingestion (chunk embed store) runs offline and answering (embed retrieve generate) runs per question.
- Retrieval quality sets the ceiling for answer quality.

### 14.2 Important points to remember

- Use the same embedding model for documents and questions.
- Tell the model to cite sources and say I do not know when the context lacks the answer.
- Re index whenever documents change.
- The next lesson covers document Q and A which applies RAG to files users upload.

### 14.3 Quick revision

A RAG system embeds and stores chunks of your documents retrieves the most relevant ones for each question and asks the model to answer only from them with citations. The next lesson covers document Q and A which applies the same idea to PDFs and other files a user uploads.

