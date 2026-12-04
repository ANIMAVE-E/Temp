# Semantic Memory

*AI Engineer › AI Agents & Tool Calling › Memory Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/semantic-memory

The previous lesson covered episodic memory which remembers specific past events. This lesson covers semantic memory. It stores general facts and knowledge that stay true no matter which conversation or event they first came from.

![A general fact like a company policy or product detail stored by semantic memory as reusable general knowledge resulting in the fact being available for any future conversation needing it](../images/semantic-memory/1785917499076-908028607.png)

*This is exactly what semantic memory does: storing a general fact as reusable knowledge available across any future conversation.*

---

## 1. Introduction

### 1.1 What is it?

Semantic memory is the part of an agent's memory that holds general facts. Examples are a company's refund window or a user's stated preference such as "I am vegetarian". These facts are not tied to one specific event and the agent can reuse them in many different conversations. The term comes from the CoALA paper (Cognitive Architectures for Language Agents 2023). It borrows three words from human psychology. Episodic memory holds experiences. Semantic memory holds facts about the world and the user. Procedural memory holds how to do things such as the agent's prompts and code.

### 1.2 Why does it exist?

Semantic memory exists because some knowledge is useful in every conversation and not just the one where it was first learned. A model's weights cannot be updated every time a policy changes or a user shares a preference. Keeping such facts in an external store that the agent can read and update is the practical alternative.

### 1.3 Why should you learn it?

This builds directly on episodic memory from the previous lesson. In a real agent the two work together. Episodes are the raw record of what happened and semantic facts are the distilled knowledge you pull out of many episodes. Knowing which kind of memory a piece of information belongs to decides how you store it and how you update it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Knowing a store's return policy applies to every customer not just the one who asked about it yesterday is exactly the kind of general reusable knowledge semantic memory stores for an agent.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's support agent had to be told the company's refund policy fresh in every single conversation. Storing that policy in semantic memory let the agent reuse it consistently and accurately across every customer interaction.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Episodic memory covered in the previous lesson remembers a specific past conversation or event. Semantic memory instead stores general facts that apply regardless of which specific event they originated from.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| General fact | A piece of knowledge that is true regardless of the specific conversation |
| Reusable knowledge | Information stored once and applied across many future interactions |
| Knowledge base | The overall store of general facts an agent can draw from |
| Fact extraction | A step (often an LLM call) that pulls lasting facts out of a conversation |
| Upsert | Insert a fact if it is new or replace the old value if a fact with the same key already exists |
| Namespace | A label such as a user id or tenant id that keeps one group's facts separate from another's |

### 3.2 Fundamental principles

Episodic memory stores a specific past event such as "on 3 March the user asked to change the delivery address". Semantic memory stores a general fact such as "the user's delivery city is Pune". Many semantic facts are distilled from episodes. When several episodes point to the same lasting truth the agent saves it once as a fact and keeps it up to date. The key difference in practice is updating. A new episode is simply appended. A new semantic fact must replace any older fact that it contradicts.

![Episodic memory covered previously remembering a specific past event compared with semantic memory storing general facts not tied to one specific event](../images/semantic-memory/1785917501006-927419268.png)

*This comparison shows exactly what makes semantic memory different: general reusable knowledge instead of memory of one specific event.*

### 3.3 Important components

- A knowledge base storing general facts an agent can draw from.
- A storage step adding new general facts as they are learned.
- A retrieval step pulling relevant facts into a conversation whenever they are needed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Agent learns a general fact not tied to one specific event.
> - The fact is stored in semantic memory as reusable knowledge.
> - A later conversation needs that general fact.
> - The agent retrieves and uses the fact from semantic memory.

### 4.2 Internal processing

An agent learns a general fact not tied to one specific event that fact is stored in semantic memory a later conversation needs it and the agent then retrieves and uses it from semantic memory.

![Agent learning a general fact not tied to one specific event fact stored in semantic memory as reusable knowledge later conversation needing that general fact agent retrieving and using the fact from semantic memory](../images/semantic-memory/1785917502619-460796886.png)

*This flow is exactly the practical process behind storing and reusing general knowledge across many conversations.*

### 4.3 Data flow

Data moves through semantic memory in two paths. The write path runs after a conversation or a document change. A fact extraction step pulls out lasting facts. Each fact gets a key and is upserted so that a newer value replaces an older one. It is stored with its source and a timestamp and is usually embedded for search. The read path runs at question time. The agent searches the store with the user's question. It takes the top few facts and places them in the prompt as context before the model answers.

![Examples of semantic memory including a company refund policy true regardless of which conversation asks a product technical specifications reused across many questions and a definition or fact applicable anytime it is relevant](../images/semantic-memory/1785917504212-365004393.png)

*Recognizing these examples together is exactly what a developer needs to see what kind of knowledge belongs in semantic memory.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent needing reusable general knowledge across many conversations stores general facts in semantic memory independent of any one event. Relevant facts are retrieved whenever a new conversation needs them and the agent uses consistent accurate general knowledge across every interaction.

![An agent needing reusable general knowledge across many conversations general facts stored in semantic memory independent of any one event relevant facts retrieved whenever a new conversation needs them agent using consistent accurate general knowledge across every interaction](../images/semantic-memory/1785917505775-94201111.png)

*This end-to-end view is exactly how semantic memory fits into a real agent needing reusable general knowledge.*

### 5.2 Component interaction

- The next lesson covers shared memory which is memory that several agents can read and write.
- This builds directly on episodic memory covered in the previous lesson.
- It also connects to embedding generation and similarity search in the Prompting & APIs course. These are the usual way to find the right fact in a large knowledge base.

### 5.3 Scalability considerations

A large semantic memory benefits from the same vector storage and retrieval techniques used in a RAG system keeping fact lookup fast as the knowledge base grows.

### 5.4 Where it fits in production

Production agents use semantic memory for general company knowledge product details and any fact genuinely reusable across many different conversations.

---

## 6. Examples

### 6.1 Beginner example

Storing a company's refund window as a fact and retrieving it in a later and unrelated conversation. When the policy changes the same key is upserted so the old window disappears.

### 6.2 Intermediate example

Building a small knowledge base of several facts in a namespace and retrieving the most relevant one by meaning. LangGraph's store supports this directly. You give it an embedding function and it searches stored items by similarity. The example below uses a tiny hash based embedding so it runs offline. In a real app you would pass a proper embedding model instead.

```python
import hashlib
import math

from langgraph.store.memory import InMemoryStore

DIMS = 64
STOP = {"the", "a", "an", "is", "are", "of", "to", "do", "does", "what", "how", "for", "in", "on", "we", "our", "i", "my"}


def toy_embed(texts):
    vectors = []
    for text in texts:
        vec = [0.0] * DIMS
        for word in text.lower().replace("?", " ").replace(".", " ").split():
            if word in STOP:
                continue
            slot = int(hashlib.md5(word.encode()).hexdigest(), 16) % DIMS
            vec[slot] += 1.0
        norm = math.sqrt(sum(v * v for v in vec)) or 1.0
        vectors.append([v / norm for v in vec])
    return vectors


store = InMemoryStore(index={"embed": toy_embed, "dims": DIMS, "fields": ["fact"]})
namespace = ("acme_support", "facts")

store.put(namespace, "refund_window", {"fact": "Refunds are accepted within 15 days of delivery."})
store.put(namespace, "cod_limit", {"fact": "Cash on delivery is available for orders up to Rs 10000."})
store.put(namespace, "support_hours", {"fact": "Support is open 9 am to 9 pm IST all seven days."})

results = store.search(namespace, query="Is cash on delivery allowed for my order?", limit=2)
for item in results:
    print(item.key, round(item.score, 2), item.value["fact"])
```

Running it prints the cash on delivery fact first because it shares the most meaningful words with the question:

```text
cod_limit 0.38 Cash on delivery is available for orders up to Rs 10000.
refund_window 0.2 Refunds are accepted within 15 days of delivery.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support assistant stores every company policy and product specification in semantic memory retrieving the relevant fact instantly regardless of which customer or conversation is asking.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small semantic memory that does the two things a real one must do. It upserts facts by key so a changed policy replaces the old one. It finds facts by relevance to a question instead of needing the exact topic name. TF-IDF from scikit-learn stands in for real embeddings.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity


class SemanticMemory:
    def __init__(self):
        self.facts = {}

    def upsert(self, subject, attribute, value, source):
        key = (subject, attribute)
        old = self.facts.get(key)
        self.facts[key] = {"text": f"{subject} {attribute}: {value}", "source": source}
        return "updated" if old else "added"

    def search(self, question, top_k=2):
        keys = list(self.facts)
        texts = [self.facts[k]["text"] for k in keys]
        vectorizer = TfidfVectorizer(stop_words="english")
        matrix = vectorizer.fit_transform(texts + [question])
        scores = cosine_similarity(matrix[-1], matrix[:-1])[0]
        ranked = sorted(zip(keys, scores), key=lambda pair: pair[1], reverse=True)
        return [(self.facts[k]["text"], round(float(s), 2)) for k, s in ranked[:top_k] if s > 0]


if __name__ == "__main__":
    memory = SemanticMemory()
    print(memory.upsert("refund policy", "window", "refunds accepted within 30 days of delivery", "policy doc v1"))
    print(memory.upsert("shipping", "standard time", "3 to 5 business days inside India", "policy doc v1"))
    print(memory.upsert("Pro plan", "price", "Rs 499 per month", "pricing page"))
    print(memory.upsert("refund policy", "window", "refunds accepted within 15 days of delivery", "policy doc v2"))

    for text, score in memory.search("How many days do I have to ask for a refund?"):
        print(score, text)
```

Running the file prints:

```text
added
added
added
updated
0.27 refund policy window: refunds accepted within 15 days of delivery
0.11 shipping standard time: 3 to 5 business days inside India
```

### 7.2 Code explanation

- upsert stores each fact under a (subject, attribute) key. Writing the refund window again replaces the 30 day value with the 15 day value instead of keeping two facts that contradict each other.
- Each fact keeps its source (policy doc v1 or v2) so you can later tell where an answer came from.
- search turns all facts and the question into TF-IDF vectors with English stop words removed and ranks facts by cosine similarity.
- The refund question returns the updated 15 day fact first. The shipping fact comes second with a low score only because both texts share the word days. Real embeddings would separate them better.

### 7.3 Best coding practices

- Keep stored facts general and reusable. Leave one-off details of a single conversation in episodic memory.
- Give every fact a stable key and upsert it so a changed fact replaces the old one instead of piling up beside it.
- Store the source and a timestamp with every fact so you can audit and expire it later.
- Scope facts with a namespace such as the user id so one user's facts never reach another user.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph's store (InMemoryStore for development and PostgresStore for production) saves facts under namespaces and supports semantic search when you configure an embedding index.
- LangMem from LangChain adds ready made tools to extract and update semantic memories on top of that store.
- Mem0 and Zep are memory layers that extract facts from conversations and keep them in a searchable store.
- Vector databases such as Chroma or pgvector or Qdrant (covered in the RAG & Vector Search course) hold the embeddings when the knowledge base grows large.

### 8.2 Frameworks

LangGraph and CrewAI both provide long term memory that persists across conversations. They are introduced in the Frameworks & Tools module of the Prompting & APIs course and covered in depth in the LangGraph course.

### 8.3 Tools

Embedding models (from OpenAI or open source sentence-transformers models) turn each fact into a vector for search. A simple admin view or script that lists and edits stored facts is also worth building early because stale facts are the main failure mode.

### 8.4 When to use each

Use semantic memory for general reusable facts and episodic memory for details tied to one specific past event. If you would want to change the information when it stops being true it is a semantic fact. If you would want to keep it as a historical record it is an episode.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Semantic memory lets an agent reuse general knowledge consistently across every conversation.
- It avoids repeatedly re-teaching the same general fact in every new interaction.

### 9.2 Drawbacks

- Outdated facts in semantic memory can silently produce incorrect answers until updated.
- A very large knowledge base needs proper indexing to keep retrieval fast and relevant.

### 9.3 Trade-offs

Semantic memory trades some responsibility for keeping facts current for genuinely consistent reusable knowledge across every conversation.

### 9.4 Common mistakes

- Letting stored facts become outdated without a process for updating them.
- Storing conversation-specific details in semantic memory where they don't actually belong.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps semantic memory current through a clear update process and separates it clearly from conversation-specific episodic memory.

### 10.2 Optimization techniques

Use similarity search over embedded facts for a large knowledge base keeping retrieval fast and relevant as it grows.

### 10.3 Performance recommendations

Regularly audit stored facts for accuracy especially ones tied to policies or specifications that can change over time.

---

## 11. Real Company Usage

### 11.1 OpenAI ChatGPT

ChatGPT's memory feature saves lasting facts and preferences a user shares such as their profession or diet. It uses them in later chats. Users can view and delete what has been saved which is a good model for any semantic memory you build.

### 11.2 LangChain LangMem

LangChain's LangMem library describes semantic memory as facts and user profiles extracted from conversations. It stores them in LangGraph's store so an agent can search and update them in later threads.

### 11.3 Mem0

Mem0 is an open source memory layer for agents. It extracts candidate facts from each conversation and compares them with what is already stored. It then decides whether to add a new fact or update or delete an old one. This is the upsert idea from this lesson done by an LLM.

### 11.4 Letta

Letta (the team behind the MemGPT paper) keeps key facts about the user and the agent in memory blocks that stay in the prompt. Larger knowledge lives in archival memory that the agent searches with a tool.

### 11.5 Zendesk

Zendesk's AI agents ground their replies in a company's help center articles. Those articles act as shared semantic memory. Updating one article changes the answer for every customer.

### 11.6 GitHub Copilot

GitHub Copilot reads a repository's custom instructions file (.github/copilot-instructions.md) in every chat. It is a simple form of semantic memory that holds lasting facts such as the build command and coding conventions of that repository.

### 11.7 Production architecture

A typical production architecture stores general facts in an indexed knowledge base retrieves relevant ones by similarity and keeps the knowledge current through a defined update process.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool storing and retrieving general facts from a sample semantic memory.

### 12.2 Step-by-step implementation

1. Write an upsert function that stores a fact under a (subject, attribute) key with its source.
2. Write a search function that ranks stored facts by similarity to a question.
3. Store a few sample facts. Then upsert a changed version of one and confirm only the new value is returned.
4. Add a namespace per user and confirm one user's facts never appear in another user's search.

### 12.3 Production-ready approach

A production ready approach extracts facts with an LLM and upserts them by key. It stores them per namespace with source and timestamp and embeds them for semantic search. A review process removes or corrects stale facts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent confidently stating an outdated fact. This usually happens because the new value was appended as a second fact instead of replacing the old one. Search then returns both and the model picks the wrong one.

### 13.2 Debugging techniques

When an agent gives an incorrect general fact check semantic memory directly to confirm whether the stored fact is actually current.

### 13.3 Monitoring

Monitor how often stored facts are retrieved and flagged as incorrect supporting ongoing knowledge base maintenance.

### 13.4 Logging

Log which facts were retrieved for each conversation supporting debugging of incorrect or outdated answers.

### 13.5 Security

Ensure semantic memory doesn't inadvertently store sensitive information that should be scoped to a specific conversation instead.

### 13.6 Cost optimization

Reusing general facts from semantic memory avoids the cost of re-deriving or re-explaining the same knowledge repeatedly.

---

## 14. Summary

### 14.1 Key takeaways

- Semantic memory stores general facts reusable across many conversations.
- It differs from episodic memory that remembers one specific past event.
- Keeping stored facts current is essential for reliable accurate answers.

### 14.2 Important points to remember

- Keep general facts current through upserts and a clear review process.
- Keep semantic memory separate from conversation specific episodic memory.
- The next lesson covers shared memory which several agents can read and write.

### 14.3 Quick revision

Semantic memory stores general reusable facts that an agent can draw on in every conversation. It differs from episodic memory which records one specific event. Facts are upserted by key and found by similarity. The next lesson covers shared memory which several agents can read and write.

