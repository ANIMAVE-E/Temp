# What is RAG?

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/what-is-rag

This is the first lesson of the RAG and Vector Search sub course. It comes right after the Prompting and APIs sub course where you learned to call models and build prompts. This lesson introduces RAG short for retrieval augmented generation the idea that this whole sub course builds on.

![A user question with relevant documents retrieved first and an answer generated grounded in those documents](../images/what-is-rag/1785844551004-362823012.png)

*This is exactly what RAG is: retrieving relevant documents first then generating an answer grounded in them.*

---

## 1. Introduction

### 1.1 What is it?

RAG short for retrieval augmented generation is a pattern where your application first retrieves relevant information from an external source such as documents a database or the web and then puts that information into the prompt before the language model generates an answer.

The name comes from a 2020 research paper by Patrick Lewis and colleagues at Facebook AI Research titled Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks. Today the term is used more broadly for any system that looks things up and then asks a model to answer from what it found.

### 1.2 Why does it exist?

A language model only knows what was in its training data up to a cutoff date. It does not know your company's leave policy yesterday's price change or a customer's order history. Retraining the model for every change is slow and costly. Retrieval lets the model read fresh specific or private information at the moment it answers. The next two lessons look at these limits in detail.

### 1.3 Why should you learn it?

Most practical LLM products such as support bots document search over PDFs and internal knowledge assistants use RAG. It is also one of the most common topics in AI engineer interviews in India because it tests retrieval prompting and evaluation together.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian answering a specific question looks up the right book first rather than answering purely from memory. RAG gives a language model this same habit looking up real information before answering.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company wants a chat assistant that can answer questions about its own internal documents something no general language model was ever trained on. RAG solves this by retrieving those specific documents and using them to ground the assistant's answers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without RAG a language model would be stuck answering only from what it learned during training unable to reflect new information or private data it was never exposed to.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Knowledge source | The documents or data the system can search such as PDFs web pages or database rows |
| Chunk | A small piece of a document usually a few hundred words that is stored and retrieved on its own |
| Retrieval | Finding the chunks most relevant to the question |
| Augmentation | Adding the retrieved chunks into the model's prompt |
| Generation | The model producing a final answer using that added context |
| Grounding | Making the answer depend on the retrieved text so it can be checked against a source |

### 3.2 Fundamental principles

A user question triggers retrieval of relevant documents. The prompt gets augmented with these documents. The model then generates an answer using this added context.

![A user question leading to retrieving relevant documents augmenting the prompt generating an answer and producing a grounded response](../images/what-is-rag/1785784401637-423347839.png)

*This retrieve augment and generate sequence is exactly where RAG gets its name and its core structure.*

### 3.3 Important components

- A knowledge source holding the documents or data RAG can search.
- A retrieval step finding the pieces of information most relevant to a question.
- A language model generating the final answer using this retrieved information as context.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive a question from a user.
> - Search a knowledge source for documents relevant to that question.
> - Insert these retrieved documents into the model's prompt alongside the original question.
> - Let the model generate a final answer grounded in this retrieved information.

### 4.2 Internal processing

RAG does not change the model's weights. The model is the same one you would call without RAG. The only difference is the prompt: it now contains extra text that was selected for this question. This is why RAG is sometimes described as giving the model an open book exam instead of a closed book one.

Most systems have two phases. In the indexing phase done ahead of time documents are split into chunks and stored in a searchable index. In the query phase done for every question the system searches that index builds the prompt and calls the model.

### 4.3 Data flow

A question flows into the retrieval step which returns a few relevant chunks. The question and these chunks flow into the prompt template. The prompt flows to the model and a grounded answer flows out often with the source names attached so the user can check them.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A plain language model answers purely from memory that can be outdated or wrong. RAG looks up real documents first producing an answer grounded in actual data instead.

![A plain LLM answering from memory only and possibly being outdated or wrong versus RAG looking up real documents first and producing a grounded answer](../images/what-is-rag/1785784403130-239163157.png)

*This comparison is exactly why RAG has become such a widely used technique for building trustworthy AI applications.*

### 5.2 Component interaction

- RAG builds on the language models from the Deep Learning Fundamentals sub course and the prompting skills from Prompting and APIs.
- The knowledge source is built from documents processed through ingestion and chunking which are covered in later modules of this sub course.
- The retrieval step usually relies on embeddings and vector search which are covered in detail later in this sub course.

### 5.3 Scalability considerations

As a knowledge source grows large retrieval needs an efficient search mechanism that is exactly why vector databases covered later in this category become important.

### 5.4 Where it fits in production

RAG sits between a user's question and a language model in production quietly grounding every answer in real current and often private information.

---

## 6. Examples

### 6.1 Beginner example

You copy one paragraph from a company FAQ into the prompt by hand and ask the model a question about it. That is RAG with a human doing the retrieval.

### 6.2 Intermediate example

A small Python script stores three FAQ lines picks the best matching line for each question and builds the prompt automatically. The code below does exactly this.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's customer support assistant searches the bank's own policy documents for each question and answers only from the matching sections with links to them. When a policy changes the team updates the document and the assistant uses the new text the same day with no retraining.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example of the simplest RAG pattern: a tiny knowledge source a keyword based retriever and a prompt that tells the model to answer only from the context.

```python
import re

documents = [
    "The company was founded in 2015 in Pune.",
    "Our support hours are 9 AM to 6 PM IST Monday to Saturday.",
    "Refunds are processed within 5 to 7 working days.",
]

STOPWORDS = {"what", "are", "the", "is", "a", "an", "of", "to", "in", "our", "your", "how", "when", "do", "does"}


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOPWORDS}


def retrieve(question, documents, top_k=1):
    q = words(question)
    scored = [(len(q & words(doc)), doc) for doc in documents]
    scored.sort(key=lambda pair: pair[0], reverse=True)
    return [doc for score, doc in scored[:top_k] if score > 0]


def build_prompt(question, context_docs):
    context = "\n".join(f"- {doc}" for doc in context_docs)
    return (
        "Answer using only the context below. If the answer is not in the context say you do not know.\n"
        f"Context:\n{context}\n"
        f"Question: {question}\n"
        "Answer:"
    )


question = "What are the support hours?"
retrieved = retrieve(question, documents)
print("Retrieved:", retrieved)
print()
print(build_prompt(question, retrieved))
print()
print("Retrieved for an unknown question:", retrieve("Who is the CEO?", documents))
```

Output:

```text
Retrieved: ['Our support hours are 9 AM to 6 PM IST Monday to Saturday.']

Answer using only the context below. If the answer is not in the context say you do not know.
Context:
- Our support hours are 9 AM to 6 PM IST Monday to Saturday.
Question: What are the support hours?
Answer:

Retrieved for an unknown question: []
```

To finish the generation step add these lines to the end of the same file. They need the openai package and an OPENAI_API_KEY and the model's wording will vary.

```python
from openai import OpenAI

client = OpenAI()

prompt = build_prompt(question, retrieved)
response = client.responses.create(model="gpt-4o-mini", input=prompt)
print(response.output_text)
```

### 7.2 Code explanation

- words() lowercases the text splits it into words and drops common words like what and the so they do not cause false matches.
- retrieve() scores each document by how many question words it shares and keeps the best top_k with a score above zero.
- build_prompt() places the retrieved text under Context and tells the model to say it does not know when the answer is missing. This instruction reduces made up answers.
- For Who is the CEO? nothing matches so the list is empty and the model should reply that it does not know.
- Keyword overlap fails when the question uses different words from the document such as timings instead of hours. Embedding based retrieval later in this sub course fixes that.

### 7.3 Best coding practices

- Use a real embedding-based retrieval method in practice covered later in this category rather than simple keyword matching.
- Always include the retrieved context clearly in the prompt so the model can actually use it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex: widely used frameworks for building RAG pipelines.
- Vector databases such as Pinecone Chroma Weaviate Qdrant and FAISS for fast retrieval covered later in this sub course.
- rank-bm25 for classic keyword search which is often combined with vector search.

### 8.2 Frameworks

Frameworks like LangChain and LlamaIndex provide loaders splitters retrievers and prompt templates so you can build a full RAG pipeline in a few lines. Learn the plain version first so you know what each piece does.

### 8.3 Tools

Document parsing tools such as PDF and HTML loaders turn raw files into clean text. Managed services such as Amazon Bedrock Knowledge Bases and the file search tool in the OpenAI API run the whole retrieval side for you.

### 8.4 When to use each

Use RAG whenever a language model needs to answer questions grounded in specific current or private information beyond its training data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Grounds answers in real current or private information without retraining the model.
- Reduces the chance of a model confidently stating incorrect information.

### 9.2 Drawbacks

- The quality of the final answer depends heavily on how good the retrieval step is.
- Adds extra system complexity compared to using a language model on its own.

### 9.3 Trade-offs

RAG avoids the cost of retraining a model to learn new information but it requires building and maintaining a reliable retrieval system alongside it.

### 9.4 Common mistakes

- Assuming RAG automatically guarantees correct answers when poor retrieval can still lead to poor answers.
- Treating RAG as a replacement for a good language model rather than a complement to one.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses RAG as the default approach whenever an application needs to answer questions about specific evolving or private data.

### 10.2 Optimization techniques

Invest in a strong retrieval step first since the rest of this category shows how much the final answer quality depends on it.

### 10.3 Performance recommendations

Evaluate a RAG system by checking both what got retrieved and what the model finally answered since problems can arise at either stage.

---

## 11. Real Company Usage

### 11.1 Meta

The 2020 RAG paper came from Facebook AI Research now Meta AI. It combined a dense retriever over Wikipedia with a sequence to sequence generator.

### 11.2 Microsoft

Microsoft 365 Copilot grounds its answers in a user's own emails files and meetings retrieved through Microsoft Graph. Microsoft Copilot grounds many answers in Bing web search results with citations.

### 11.3 Google

Google offers Grounding with Google Search in the Gemini API and Vertex AI Search for grounding answers in a company's own data.

### 11.4 OpenAI

The OpenAI API has a file search tool that indexes uploaded files in vector stores and retrieves from them during a response.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases is a managed RAG service that ingests documents from sources such as S3 and retrieves from them for Bedrock models.

### 11.6 Perplexity

Perplexity is an answer engine built around RAG over the web. It searches retrieves pages and answers with numbered citations to those pages.

### 11.7 Production architecture

A typical production RAG system has an indexing pipeline that keeps the knowledge source up to date and a query service that retrieves relevant chunks for each question builds the prompt calls the model and returns the answer with source links.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a minimal RAG system that answers questions using a small hardcoded set of documents.

### 12.2 Step-by-step implementation

1. Create a list of ten FAQ lines about any product you know.
2. Reuse the retrieve function and print the top two matches for five questions.
3. Find one question where keyword matching fails and note why.
4. Send the built prompt to a model and check that the answer uses only the context.

### 12.3 Production-ready approach

A production-ready approach replaces simple keyword matching with real embedding-based retrieval and a proper vector database both covered later in this category.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is retrieving irrelevant documents causing the model to generate an answer not actually grounded in useful information.

### 13.2 Debugging techniques

If an answer seems wrong always check what was actually retrieved first since a bad retrieval step is a very common root cause.

### 13.3 Monitoring

Monitor both retrieval relevance and final answer quality in production since issues can arise at either stage.

### 13.4 Logging

Log which documents were retrieved for each question making it far easier to diagnose incorrect or ungrounded answers.

### 13.5 Security

Only index content that the user asking is allowed to see. A retrieved chunk can leak private data or carry hidden instructions so filter by user permissions and treat retrieved text as data not as instructions.

### 13.6 Cost optimization

RAG avoids the significant cost of retraining a model to incorporate new knowledge making it a cost-effective way to keep answers current.

---

## 14. Summary

### 14.1 Key takeaways

- RAG retrieves relevant information and gives it to a model before it generates an answer.
- It grounds answers in real current or private data without retraining the model.
- Its overall quality depends heavily on the quality of the retrieval step.

### 14.2 Important points to remember

- RAG has three core stages: retrieval augmentation and generation.
- RAG complements a language model rather than replacing the need for a good one.
- The next lesson covers why RAG is needed digging deeper into the specific problems it solves.

### 14.3 Quick revision

RAG retrieves relevant information from an external source and gives it to a language model before it answers grounding responses in real data rather than memory alone. The next lesson covers why RAG is needed exploring the specific problems with relying on a language model's training knowledge alone.

