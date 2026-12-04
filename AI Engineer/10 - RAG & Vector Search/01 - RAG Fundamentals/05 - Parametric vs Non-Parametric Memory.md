# Parametric vs Non-Parametric Memory

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/parametric-vs-non-parametric-memory

The previous lesson covered hallucinations which are a specific risk of language models. This lesson covers parametric versus non-parametric memory. It is the deeper reason why a model's knowledge behaves the way it does in the first place.

![Parametric memory baked into model weights compared with non-parametric memory stored externally and retrieved](../images/parametric-vs-non-parametric-memory/1785844557545-69248368.png)

*This comparison is exactly what parametric versus non-parametric memory means: knowledge inside the model versus knowledge fetched from outside it.*

---

## 1. Introduction

### 1.1 What is it?

Parametric memory is knowledge stored in a model's parameters. These are the billions of weights learned during training. Non-parametric memory is knowledge kept outside the model in documents or a database and looked up at answer time. This is exactly what RAG provides. The terms were made popular by the 2020 paper that introduced RAG (Lewis and others at Facebook AI Research). It described RAG as a model that combines a parametric memory (a pretrained generator) with a non-parametric memory (a searchable index of Wikipedia).

### 1.2 Why does it exist?

The distinction exists because the two ways of storing knowledge have very different strengths. Weights are great at general skills like grammar and reasoning and common facts. But they are fixed after training and they blur rare details. An external store is exact and easy to edit and can hold private data. But it needs a search step. Knowing both explains why combining them works so well.

### 1.3 Why should you learn it?

This distinction is the foundation under everything else in the RAG track. It explains why retrieval complements a language model instead of replacing it. It also answers a common interview question: should we fine-tune the model or use RAG to teach it our company's facts?

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The multiplication tables you learned in school are parametric memory. They are baked in through years of practice and you recall them instantly. The contacts list on your phone is non-parametric memory. You look a number up when you need it and you can edit it the moment a friend changes their number. A language model has the same split between memorised knowledge and looked up knowledge.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online grocery company in Bengaluru changes prices and delivery slots every day. It wants its assistant to always quote the current values. Retraining the model daily is far too slow and costly. Non-parametric memory solves this. The company stores the current price list in a database and retrieves the right rows for each question.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this distinction it is easy to treat a model's knowledge as one single thing. Then teams cannot explain why some answers update the moment a document changes while other answers never change without retraining.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Parametric memory | Knowledge encoded in a model's trained weights |
| Non-parametric memory | Knowledge stored outside the model and retrieved at answer time |
| Model weights | The learned numeric values that make up a trained model as covered in the Deep Learning Fundamentals track |
| Knowledge cutoff | The date after which the training data stops so parametric memory knows nothing newer |
| Retriever | The component that searches the external store and returns the most relevant pieces |
| Why non-parametric | The amount of stored knowledge is not fixed by a set number of parameters and grows simply by adding documents |

### 3.2 Fundamental principles

Training data flows through the training process and slowly adjusts the model's weights. Knowledge ends up spread across millions of numbers rather than stored as readable sentences. This is exactly what parametric memory is. It is why you cannot open a model and edit one fact or check where a fact came from.

![Training data flowing through the training process baking knowledge into the model's weights](../images/parametric-vs-non-parametric-memory/1785784852733-952419178.png)

*This baked-in knowledge is fast to use but completely fixed once training finishes exactly the trade-off parametric memory makes.*

### 3.3 Important components

- The model's trained weights which hold all of its parametric memory.
- An external document store or database which holds the non-parametric memory.
- A retriever which connects the model to this external knowledge at answer time.
- A prompt that places the retrieved text next to the question so the model can use both kinds of memory together.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Parametric memory forms once during training and stays fixed afterward.
> - Non-parametric memory lives in an external store like a document collection entirely separate from the model.
> - At answer time retrieval searches this external store for relevant information.
> - The model combines its own parametric knowledge with this freshly retrieved non-parametric knowledge to answer.

### 4.2 Internal processing

At answer time the retriever searches the external document store and returns the passages that best match the question. These passages are pasted into the prompt. The model then reads them like an open book. The knowledge is looked up rather than recalled from weights. That is exactly the opposite of how parametric memory works.

![An external document store being searched through retrieval at answer time producing knowledge that is looked up rather than memorized](../images/parametric-vs-non-parametric-memory/1785784854283-557110318.png)

*This lookup process is exactly what gives non-parametric memory its key advantage: it can be updated instantly without touching the model at all.*

### 4.3 Data flow

Parametric knowledge flows in once during training and does not change again without more training. Non-parametric knowledge flows in fresh every time a question is asked. So it is always as current as the store it comes from.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Parametric memory is fast to use but hard to update. It cannot cite a source. Non-parametric memory is easy to update and can point to the exact document it used. But it needs a retrieval step and it is only as good as that step. Both have real trade-offs.

![Parametric memory being fast to use but hard to update and non-parametric memory being easy to update but needing a retrieval step](../images/parametric-vs-non-parametric-memory/1785784855768-826069794.png)

*These contrasting trade-offs are exactly why combining both the way RAG does gives the best of each approach.*

### 5.2 Component interaction

- Parametric memory comes from pretraining. It can be changed later with fine-tuning which has its own Fine-Tuning track after this one.
- Non-parametric memory is exactly what RAG adds on top of a model as introduced at the start of this module.
- The next lesson on RAG architecture shows how these two memory types fit together as one working system.

### 5.3 Scalability considerations

Non-parametric memory scales far more easily than parametric memory. Adding a million new documents to a store costs some embedding and storage. Putting the same knowledge into weights means another training run and a new evaluation.

### 5.4 Where it fits in production

Production systems rely on parametric memory for general language ability and reasoning. They use non-parametric memory through RAG for anything that is specific or current or private such as company policies and product catalogues and customer records.

---

## 6. Examples

### 6.1 Beginner example

Ask a model to fix the grammar of a sentence. It does this well from parametric memory alone. Now ask it what your company's leave policy says. It cannot know because that document was never in its training data. Only non-parametric memory can supply it.

### 6.2 Intermediate example

Add a new document to an application's retrieval store and ask a question about it. The answer changes at once without retraining anything. Then delete the document and the answer goes back to "I do not know".

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Assistants that must reflect daily changes such as prices or stock or policies rely almost entirely on non-parametric memory through RAG. Retraining a model every day would be far too slow and costly. Fine-tuning is also poor at reliably adding new facts. It is better at changing style and format and behaviour.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. A dictionary stands in for facts frozen in weights and a list of documents stands in for a retrieval store. We change one document and compare both answers.

```python
import re

parametric_memory = {
    "support hours": "Support hours are 9 AM to 5 PM.",
}

knowledge_store = [
    "Support hours are 9 AM to 5 PM on weekdays.",
    "Refunds are processed within 5 working days.",
]


def words(text):
    return set(re.findall(r"[a-z0-9]+", text.lower()))


def retrieve(question, store):
    scored = [(len(words(question) & words(doc)), doc) for doc in store]
    best_score, best_doc = max(scored)
    return best_doc if best_score > 0 else None


def answer_from_weights(question):
    for key, fact in parametric_memory.items():
        if key in question.lower():
            return fact
    return "I do not know."


def answer_with_rag(question):
    doc = retrieve(question, knowledge_store)
    return doc if doc else "I do not know."


question = "What are the support hours?"
print("Before update")
print("  weights only:", answer_from_weights(question))
print("  with RAG    :", answer_with_rag(question))

knowledge_store[0] = "Support hours are now 24/7 including Sundays."

print("After editing one document")
print("  weights only:", answer_from_weights(question))
print("  with RAG    :", answer_with_rag(question))

```

Output:

```text
Before update
  weights only: Support hours are 9 AM to 5 PM.
  with RAG    : Support hours are 9 AM to 5 PM on weekdays.
After editing one document
  weights only: Support hours are 9 AM to 5 PM.
  with RAG    : Support hours are now 24/7 including Sundays.
```

### 7.2 Code explanation

- parametric_memory plays the role of facts frozen into weights at training time. Nothing in the program can change it without "retraining".
- retrieve picks the document that shares the most words with the question. Real systems use embeddings and a vector database which you will meet later in this track.
- After one line edits knowledge_store the RAG answer changes at once. The weights only answer is still stale. This is exactly the update cost difference between the two memory types.

### 7.3 Best coding practices

- Store any frequently changing information as non-parametric memory retrievable through RAG.
- Keep a source ID with every stored document so answers can cite where a fact came from.
- Use fine-tuning for style and format and new skills and not for routine fact updates.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Vector databases such as FAISS and Chroma and pgvector which are covered later in this track. They provide the storage backbone for non-parametric memory.
- Fine-tuning tools such as Hugging Face PEFT which are covered in the Fine-Tuning track. They are used to change parametric memory when that is truly needed.

### 8.2 Frameworks

RAG frameworks like LangChain and LlamaIndex exist to load and index and query non-parametric memory with only a few lines of code.

### 8.3 Tools

Managed services such as Amazon Bedrock Knowledge Bases and the file search tool in the OpenAI API host a non-parametric store for you. You upload documents and they handle chunking and embedding and search.

### 8.4 When to use each

Rely on parametric memory for general language and reasoning ability. Use non-parametric memory for anything specific or private or frequently changing. Use fine-tuning when you need to change how the model behaves rather than what facts it knows.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Understanding this split explains when to fine-tune and when to use retrieval.
- Non-parametric memory makes keeping information current much cheaper and faster.
- Non-parametric memory can cite its sources and can be filtered per user for access control. Weights can do neither.

### 9.2 Drawbacks

- Parametric memory alone cannot be updated without retraining and it stops at the knowledge cutoff.
- Non-parametric memory alone provides no language or reasoning ability. It only provides raw retrievable text.
- If retrieval returns the wrong passage the model may answer wrongly or fall back on its parametric memory.

### 9.3 Trade-offs

When a new fact must be added there are two choices. Making it parametric means training the model again. Making it non-parametric means simply adding a document to the store.

![A new fact needing to be added requiring retraining the model if parametric or just adding a document to the store if non-parametric](../images/parametric-vs-non-parametric-memory/1785784857419-129015623.png)

*This stark difference in update cost is exactly why non-parametric memory through RAG has become the default choice for keeping information current.*

### 9.4 Common mistakes

- Trying to keep a model's knowledge current entirely through retraining when retrieval would be far cheaper.
- Assuming retrieval alone without a capable underlying model is enough to produce good answers.

---

## 10. Best Practices

### 10.1 Industry standards

Standard industry practice combines both memory types on purpose. Parametric memory provides general capability and non-parametric memory provides specific and current facts.

### 10.2 Optimization techniques

Keep the non-parametric knowledge store clean and current. Remove outdated and duplicate documents because the model will trust whatever the retriever gives it.

### 10.3 Performance recommendations

Decide between retrieval and fine-tuning by asking two questions. How often does this information change? Is it a fact to look up or a behaviour to learn? Changing facts belong in retrieval. Stable behaviours belong in training.

---

## 11. Real Company Usage

### 11.1 Google

Google DeepMind's RETRO model (2021) showed the value of non-parametric memory at scale. A 7.5 billion parameter model that retrieved from a database of about 2 trillion tokens performed comparably to GPT-3 on the Pile benchmark which has 175 billion parameters. Today Gemini offers grounding with Google Search to add fresh retrieved knowledge.

### 11.2 OpenAI

OpenAI's API offers a file search tool backed by vector stores. Developers use it to add non-parametric knowledge to a model without changing its weights.

### 11.3 Meta

The 2020 RAG paper by researchers at Facebook AI Research (now Meta) introduced the parametric and non-parametric memory framing used in this lesson. It paired a pretrained BART generator with a dense vector index of Wikipedia.

### 11.4 Perplexity

Perplexity's answer engine searches the web for a question and answers from the pages it finds with citations. It leans on non-parametric memory for facts and on the model's parametric memory for language and reasoning.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases is a managed RAG service. It connects foundation models to a company's own documents so answers can use current and private data.

### 11.6 Microsoft

Microsoft 365 Copilot grounds its answers in a user's work data such as emails and files and meetings which it retrieves through Microsoft Graph. The base model's weights stay unchanged.

### 11.7 Production architecture

A typical production system uses parametric memory for the base model's general ability and non-parametric memory through RAG for anything specific or frequently updated.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Show the difference between parametric and non-parametric memory with a small hands-on experiment using any chat model and a short document.

### 12.2 Step-by-step implementation

1. Ask a model a general language question that it can answer from parametric memory alone.
2. Ask it about a fact that exists only in your own document and note that it cannot answer.
3. Paste the document into the prompt (a manual form of retrieval) and ask the same question again.
4. Edit the fact in the document and ask once more. Confirm the answer updated instantly without retraining anything.

### 12.3 Production-ready approach

A production-ready approach clearly separates what belongs in parametric memory through training versus non-parametric memory through a retrieval store.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is expecting a model to know something recently added to a document store without actually wiring up retrieval to reach that store.

### 13.2 Debugging techniques

If updated information does not appear in answers check whether the retrieval step is actually querying the updated non-parametric store.

### 13.3 Monitoring

Monitor how current the non-parametric knowledge store is since stale documents undermine the whole benefit of this approach.

### 13.4 Logging

Log the IDs of the retrieved documents with every answer. Then you can tell whether an answer came from retrieved text or from the model's own parametric memory.

### 13.5 Security

Control access to the non-parametric knowledge store carefully since it is far easier to update and therefore easier to tamper with than parametric memory.

### 13.6 Cost optimization

Route frequently changing information through non-parametric memory avoiding the significant recurring cost of retraining for every small update.

---

## 14. Summary

### 14.1 Key takeaways

- Parametric memory is knowledge baked into a model's weights during training.
- Non-parametric memory is knowledge stored externally and retrieved at answer time.
- RAG combines both using parametric memory for general ability and non-parametric memory for specific current facts.

### 14.2 Important points to remember

- Parametric memory offers general language ability. Non-parametric memory offers specific up-to-date facts.
- Updating non-parametric memory is dramatically cheaper than retraining a model.
- The next lesson covers RAG architecture seeing how this fits together as a system.

### 14.3 Quick revision

Parametric memory holds knowledge baked into a model's weights during training. Non-parametric memory holds knowledge stored externally and retrieved at answer time. RAG combines both to get the best of each. The next lesson covers RAG architecture and shows how these two memory types fit together as one complete working system.

