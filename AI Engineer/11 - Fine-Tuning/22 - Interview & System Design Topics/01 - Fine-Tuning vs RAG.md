# Fine-Tuning vs RAG

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/fine-tuning-vs-rag

The previous lesson compared fine-tuning with prompt engineering for shaping behaviour. This lesson compares fine-tuning with retrieval augmented generation or RAG. The question here is different: how should a model get access to knowledge that it did not learn in pretraining?

![Fine-tuning baking knowledge into the model's weights compared with RAG retrieving knowledge at query time](../images/fine-tuning-vs-rag/1785846139405-714988150.png)

*This is exactly the core difference between the two: one commits knowledge permanently into the model the other fetches it fresh each time.*

---

## 1. Introduction

### 1.1 What is it?

Fine-tuning trains the model on your documents or examples so some of that knowledge ends up inside its weights. RAG leaves the model unchanged. At question time it searches your documents finds the most relevant passages and pastes them into the prompt so the model answers from them.

### 1.2 Why does it exist?

Both approaches promise a model that knows your company data. They behave very differently in practice. Fine-tuned knowledge is frozen at training time and is hard to update or cite. Retrieved knowledge is as fresh as your document store and every answer can point to its source.

### 1.3 Why should you learn it?

Picking the wrong one is expensive. A bank that fine-tunes on its interest rate sheet must retrain every time the RBI changes the repo rate. A team that builds RAG only to make replies sound more formal adds a whole search system for a problem a small fine-tune or a prompt would solve.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who memorises last year's railway timetable can answer quickly but will be wrong when trains are rescheduled. A student who checks the live IRCTC app before answering is always current and can show you the screen. Fine-tuning is memorising. RAG is looking it up and showing the source.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance company has 4,000 policy PDFs that change every quarter. Agents need answers that quote the exact clause. If they fine-tune on the PDFs the model will mix up old and new versions and cannot say which clause it used. RAG lets them update the document index on the day a policy changes and show the clause with every answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson covered behaviour. Most real projects also need the model to know things such as product details and policies. This lesson gives you the rule for that second need so you do not reach for fine-tuning when retrieval is the better fit.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| RAG | Retrieval augmented generation: search a document store at question time and add the best passages to the prompt |
| Retriever | The search step that finds relevant passages using keyword search such as BM25 or vector search over embeddings or both |
| Chunk | A small piece of a document such as 300 to 800 tokens that is indexed and retrieved |
| Grounding | Making the model answer from supplied sources so the answer can be checked |
| Parametric knowledge | Knowledge stored in the model weights from pretraining or fine-tuning |
| Knowledge freshness | How up to date the information behind an answer is |
| Hallucination | A fluent answer that is not supported by any real source |

### 3.2 Fundamental principles

Fine-tuning is good at teaching how to answer such as format and tone and domain style. It is unreliable at teaching what to answer when the facts are many or change often because the model may blend or forget them and cannot cite them. RAG is the opposite. It is good at supplying exact current facts and weak at changing style.

![Fine-tuning's knowledge frozen at training time compared with RAG's knowledge staying as fresh as its source](../images/fine-tuning-vs-rag/1785846141337-111190816.png)

*This is exactly why RAG suits frequently changing information while fine-tuning suits knowledge that genuinely stays stable.*

### 3.3 Important components

- The document store and index that RAG searches. Updating a document here updates answers immediately.
- The retriever that decides which passages reach the model. Answer quality depends heavily on it.
- The fine-tuned or base model that writes the answer.
- The decision question: is the gap missing facts or wrong behaviour?

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Look at failing answers and label each one: is the model missing facts or behaving the wrong way?
> - Missing or changing facts point to RAG. Index the documents and retrieve at question time.
> - Wrong format or tone or domain style that a good prompt cannot fix points to fine-tuning.
> - If both problems exist combine them: fine-tune for behaviour and retrieve for facts.

### 4.2 Internal processing

The first question is always what kind of gap you have. Knowledge gaps and behaviour gaps need different tools and many teams waste effort because they never separate the two.

![A need for new knowledge checking whether it changes often or rarely choosing RAG or fine-tuning accordingly](../images/fine-tuning-vs-rag/1785846142875-116060819.png)

*This flow is exactly the practical decision process for choosing between the two approaches based on how the underlying knowledge behaves.*

### 4.3 Data flow

The two often work together. A fine-tuned model can learn to read retrieved passages well and to cite them in the house format while RAG keeps supplying the latest facts. Training a model specifically to use retrieved context is called retrieval augmented fine-tuning and has its own lesson in the Advanced Topics module.

![Fine-tuning for behavior and style combined with RAG for fresh specific factual knowledge often used together](../images/fine-tuning-vs-rag/1785846144528-926009527.png)

*This is exactly why the two are not always an either-or choice they frequently complement each other in a real system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a combined system the user question first goes to the retriever. The top passages are added to the prompt and a model that may be fine-tuned for tone and format writes the answer with citations.

![A query triggering RAG retrieval of fresh context and a fine-tuned model's baked in behavior combined into a grounded response](../images/fine-tuning-vs-rag/1785846146123-705091031.png)

*This end-to-end view is exactly how fine-tuning and RAG can work together within the broader model adaptation landscape covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers transfer learning which is the general idea that makes fine-tuning work at all.
- This builds on the RAG and Vector Search part of this course which covered chunking and embeddings and retrievers in depth.
- It also completes the comparison started in the previous lesson on fine-tuning versus prompt engineering.

### 5.3 Scalability considerations

RAG scales to millions of documents because only a few passages are sent per question and the index can be updated one document at a time. Fine-tuning does not scale with changing knowledge because each update needs a new training run and evaluation.

### 5.4 Where it fits in production

Most enterprise assistants in production use RAG as the default for company knowledge. Fine-tuning is added when the answers also need a special style or structure or when a smaller cheaper model must match a larger one on that task.

---

## 6. Examples

### 6.1 Beginner example

A shopping app wants a bot that answers questions about its catalogue of 50,000 products with prices that change daily. That is a pure knowledge need with constant change so RAG over the product database is the right choice.

### 6.2 Intermediate example

A hospital wants discharge summaries in its exact template and answers that use the latest drug guidelines. It fine-tunes a model on 2,000 approved summaries for the template and uses RAG over the current guideline documents for the medical facts.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A telecom support bot is fine-tuned on past chats so it replies in the brand's polite and short style. Plan prices and data limits change almost every month so they are never put in the training data. They live in a document index and are retrieved for every question so the bot quotes the current plan and links to it.

---

## 7. Code Implementation

### 7.1 Complete implementation

The runnable example below uses BM25 keyword search from the rank-bm25 package as a tiny retriever. It answers the same question before and after a policy change. The fine-tuned model is simulated by a value frozen at training time.

```python
from rank_bm25 import BM25Okapi

knowledge_base = [
    "Refund policy: a refund is allowed within 7 days of delivery.",
    "Delivery policy: orders above Rs 499 get free delivery.",
    "Cash on delivery is available for orders below Rs 10000.",
]

FROZEN_AT_TRAINING = {"refund": "a refund is allowed within 7 days of delivery."}


def tokenize(text):
    return text.lower().replace(":", " ").replace(".", " ").split()


def retrieve(question, docs, k=1):
    bm25 = BM25Okapi([tokenize(d) for d in docs])
    return bm25.get_top_n(tokenize(question), docs, n=k)


def answer_with_rag(question):
    context = retrieve(question, knowledge_base)[0]
    return f"Based on: '{context}'"


def answer_with_fine_tuned_model(question):
    topic = "refund" if "refund" in question.lower() else None
    return f"From memory: '{FROZEN_AT_TRAINING.get(topic, 'I do not know')}'"


if __name__ == "__main__":
    q = "How many days do I get for a refund?"
    print("Before update")
    print(" RAG       ->", answer_with_rag(q))
    print(" Fine-tuned->", answer_with_fine_tuned_model(q))

    knowledge_base[0] = "Refund policy: a refund is allowed within 10 days of delivery."

    print("After the policy changes")
    print(" RAG       ->", answer_with_rag(q))
    print(" Fine-tuned->", answer_with_fine_tuned_model(q))
```

```text
Before update
 RAG       -> Based on: 'Refund policy: a refund is allowed within 7 days of delivery.'
 Fine-tuned-> From memory: 'a refund is allowed within 7 days of delivery.'
After the policy changes
 RAG       -> Based on: 'Refund policy: a refund is allowed within 10 days of delivery.'
 Fine-tuned-> From memory: 'a refund is allowed within 7 days of delivery.'
```

### 7.2 Code explanation

- knowledge_base is the document store. In a real system it would be thousands of chunks in a vector or keyword index.
- retrieve builds a BM25 index and returns the best matching passage for the question.
- FROZEN_AT_TRAINING stands in for facts a model absorbed during fine-tuning. Nothing updates it without a new training run.
- After the refund window changes from 7 to 10 days the RAG answer changes at once while the fine-tuned answer stays wrong.

### 7.3 Best coding practices

- Keep facts that change in the index and out of fine-tuning data.
- Store the source id with every chunk so answers can cite it.
- Test the retriever on its own with a set of questions and the passages that should come back.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Vector databases and search libraries such as FAISS and Chroma and pgvector and Elasticsearch or OpenSearch for the RAG side.
- Embedding models such as those in sentence-transformers or provider embedding APIs to turn chunks into vectors.
- Hugging Face Transformers with PEFT and TRL or a provider fine-tuning API for the fine-tuning side.

### 8.2 Frameworks

Frameworks such as LlamaIndex and LangChain provide ready loaders and chunkers and retrievers and can call any model including a fine-tuned one so both approaches fit in the same app.

### 8.3 Tools

RAG evaluation tools such as Ragas measure whether retrieved passages are relevant and whether the answer is faithful to them. Use them before deciding that retrieval is not enough.

### 8.4 When to use each

| Need | Better choice |
|---|---|
| Facts that change weekly or monthly | RAG |
| Answers must cite a source | RAG |
| Thousands of documents | RAG |
| Fixed output format or tone | Fine-tuning or a prompt |
| Domain jargon and style | Fine-tuning |
| House style plus current facts | Fine-tuning plus RAG |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- RAG keeps knowledge current without retraining and can cite its sources.
- RAG lets you control access by filtering which documents a user may retrieve.
- Fine-tuning gives consistent behaviour with no extra retrieval step at question time.
- Fine-tuning can let a smaller cheaper model handle a narrow task well.

### 9.2 Drawbacks

- RAG adds retrieval latency and its answers are only as good as the passages it finds.
- RAG adds moving parts such as chunking and embeddings and an index to maintain.
- Fine-tuning needs a new run whenever the knowledge changes and cannot point to a source.
- Fine-tuning on facts can increase confident wrong answers when the model half remembers them.

### 9.3 Trade-offs

You trade retrieval complexity and a little latency against retraining effort and stale knowledge. How often the knowledge changes and whether answers must be traceable usually decides it.

### 9.4 Common mistakes

- Fine-tuning on documents to teach facts that change frequently and then wondering why answers are outdated.
- Building RAG to fix tone or format which retrieval cannot change.
- Blaming the model when the real problem is that the retriever returned the wrong passages.

---

## 10. Best Practices

### 10.1 Industry standards

A widely used rule is RAG for knowledge and fine-tuning for behaviour. Strong systems combine both when they need both.

### 10.2 Optimization techniques

Split every requirement into a knowledge part and a behaviour part. Send knowledge parts to the index and behaviour parts to prompts or fine-tuning.

### 10.3 Performance recommendations

Measure retrieval quality such as whether the right passage is in the top five results before tuning anything else. Most bad RAG answers start with bad retrieval.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud Vertex AI offers grounding with Google Search and Vertex AI Search for retrieval along with supervised tuning for Gemini models. The same platform covers both approaches.

### 11.2 OpenAI

OpenAI provides a file search tool backed by vector stores for retrieval in its API and a separate fine-tuning API. Its guidance points to retrieval for giving a model new knowledge and to fine-tuning for behaviour and format.

### 11.3 Meta

The term RAG comes from a 2020 paper by researchers at Facebook AI Research now Meta AI together with UCL and NYU which combined a retriever with a generator so answers could draw on Wikipedia passages.

### 11.4 Anthropic

Anthropic published a technique called contextual retrieval in 2024 which adds a short explanation of each chunk's context before indexing it. It is an example of improving the retrieval side rather than retraining the model.

### 11.5 Amazon

Amazon Bedrock offers Knowledge Bases for managed RAG over your documents and separate model customisation for fine-tuning so customers can use either or both.

### 11.6 Microsoft

Microsoft 365 Copilot grounds its answers in a user's own emails and files and meetings through Microsoft Graph. Azure AI Search is the retrieval service Microsoft offers for building RAG apps on Azure.

### 11.7 Production architecture

A typical production system has a document pipeline that chunks and indexes new content daily and a retriever with access filters and a model that writes cited answers. Fine-tuning is applied to that model only when style or structure needs it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small help desk bot over your college or company FAQ and show that updating a document changes the answer without any retraining.

### 12.2 Step-by-step implementation

1. Collect 20 to 50 FAQ answers and split them into short chunks with a source id.
2. Index them with BM25 as in the example or with sentence-transformers embeddings and FAISS.
3. Write 20 test questions and check that the right chunk comes back in the top three.
4. Change one FAQ answer and confirm the bot now gives the new answer.
5. Write down which parts of the bot would still benefit from fine-tuning such as reply tone.

### 12.3 Production-ready approach

A production ready approach keeps the index in sync with the source of truth and logs which chunks were used for every answer. Fine-tuning is kept for stable behaviour and never used as the store of changing facts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a fine-tuned model confidently giving an old fact such as last year's fee because that fact was in its training data.

### 13.2 Debugging techniques

When an answer is wrong check three things in order: was the right passage in the index then was it retrieved then did the model use it. This tells you whether to fix the data or the retriever or the prompt and model.

### 13.3 Monitoring

Track retrieval hit rate and answer faithfulness on a fixed test set and the age of the newest document in the index. A stale index looks just like a stale model to users.

### 13.4 Logging

Log the question and the retrieved chunk ids and the final answer for each request so any complaint can be traced to its source.

### 13.5 Security

Apply access control at retrieval time so a user only gets passages they are allowed to see. Remember that anything put into fine-tuning data can leak to every user of that model so keep private data out of training sets.

### 13.6 Cost optimization

Do not retrain repeatedly to keep facts current since updating an index is far cheaper. Keep retrieved context short by retrieving only the top few chunks so prompt costs stay low.

---

## 14. Summary

### 14.1 Key takeaways

- Fine-tuning stores knowledge in weights while RAG fetches it from documents at question time.
- Use RAG for facts that change or must be cited and fine-tuning for stable behaviour and style.
- The two are often combined: fine-tune for behaviour and retrieve for facts.

### 14.2 Important points to remember

- First ask whether the gap is knowledge or behaviour.
- Most bad RAG answers start with bad retrieval so measure the retriever first.
- The next lesson covers transfer learning which explains why fine-tuning works.

### 14.3 Quick revision

Fine-tuning bakes knowledge and behaviour into the weights while RAG retrieves current facts at question time and can cite them. Use RAG for knowledge and fine-tuning for behaviour and combine them when you need both. The next lesson covers transfer learning.

