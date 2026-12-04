# Retrieval Memory

*AI Engineer › AI Agents & Tool Calling › Memory Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/retrieval-memory

The previous lesson covered shared memory which several agents can read and write. This lesson closes the Memory Patterns module with retrieval memory. It pulls only the relevant pieces of a large memory store into context at the moment they are needed.

![A large store of past memory too big to fit in context with retrieval memory pulling only the relevant pieces when needed resulting in the agent using exactly the memory relevant to the current moment](../images/retrieval-memory/1785917689116-946253161.png)

*This is exactly what retrieval memory does: pulling only the relevant pieces of a large memory store into context exactly when needed.*

---

## 1. Introduction

### 1.1 What is it?

Retrieval memory is the read path of an agent's memory. Before the model answers the agent searches its memory store with the current question. It picks the top few matching memories (the top k) and places only those in the prompt. Relevance is usually measured with embeddings and similarity search. Many systems also add how recent and how important a memory is to the score.

### 1.2 Why does it exist?

Retrieval memory exists because a memory store can grow far larger than any context window. Even when everything technically fits it costs money on every call and irrelevant memories distract the model. Retrieving only what is relevant keeps a large memory store usable and cheap.

### 1.3 Why should you learn it?

This builds directly on similarity search in the Prompting & APIs course and on long-term memory from earlier in this module. Long-term memory decides what to keep. Retrieval memory decides what to bring back for this particular question. The same ideas appear again in RAG where the store holds documents instead of memories.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian who pulls only the specific books relevant to your question rather than handing you the entire library gives you exactly what you need. Retrieval memory works the same way for an agent's stored memory.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's agent had accumulated so much long-term memory that including all of it in every request became impossible. Adding retrieval memory pulling only relevant pieces let the agent keep growing its memory without hitting context limits.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Shared memory covered in the previous lesson makes information accessible across agents. Retrieval memory instead solves a different problem: making a large memory store usable within limited context.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Memory store | The full collection of stored memories which can be very large |
| Query | The current task or question used to search the memory store |
| Retrieved context | The relevant subset of memory pulled in for the current task |
| Top k | How many of the best scoring memories are retrieved |
| Similarity threshold | A minimum score below which a memory is not used even if it is in the top k |
| Recency and importance | Extra scores that favour newer memories and memories marked as significant |

### 3.2 Fundamental principles

Always included memory sends every stored memory with every request. Retrieval memory only pulls in the relevant pieces. The quality of the whole agent then depends on the scoring. If the score only matches exact words the agent misses a memory that says the same thing in different words. If it ignores time the agent may bring back an old fact that a newer memory has replaced.

![Always-included memory sending every stored memory with every request compared with retrieval memory only pulling in relevant pieces when needed](../images/retrieval-memory/1785917691162-769694443.png)

*This comparison shows exactly what makes retrieval memory scalable: pulling only relevant memory instead of including everything at once.*

### 3.3 Important components

- A memory store holding potentially many stored memories over time.
- A search step using the current task to find relevant stored memories.
- A retrieval step adding the most relevant memories into context.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Agent faces a current task or question.
> - Query is used to search the full memory store.
> - Most relevant memories are retrieved by similarity.
> - Retrieved memories are added to context for the current task.

### 4.2 Internal processing

The agent faces a current task uses it to search the full memory store retrieves the most relevant memories by similarity and adds them into context for the current task.

![Agent facing a current task or question query used to search the full memory store most relevant memories retrieved by similarity retrieved memories added to context for the current task](../images/retrieval-memory/1785917692711-451682242.png)

*This flow is exactly the practical process behind pulling relevant memory into context exactly when needed.*

### 4.3 Data flow

A typical read path has five steps. The question is embedded into a vector. The store is searched only inside the right namespace such as the current user's memories. Results below a similarity threshold are dropped. The rest are optionally re-scored with recency and importance. The final list is trimmed to a token budget and formatted into the prompt.

![Reasons to use retrieval memory including fitting within context window limits even with a huge memory store keeping only genuinely relevant memory in context and scaling to a growing memory store over time](../images/retrieval-memory/1785917694782-881362956.png)

*Recognizing these benefits together is exactly what a developer needs to see why retrieval memory matters for a growing agent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent with a memory store too large to include entirely uses the current task to search that store by similarity. The most relevant memories are retrieved and added to context and the agent reasons using exactly the relevant memory for this moment.

![An agent with a memory store too large to include entirely current task used to search the memory store by similarity most relevant memories retrieved and added to context agent reasoning using exactly the relevant memory for this moment](../images/retrieval-memory/1785917696435-53779200.png)

*This end-to-end view is exactly how retrieval memory fits into a real agent with a memory store too large to include entirely.*

### 5.2 Component interaction

- This completes the Memory Patterns module. The next module covers Tool Usage Patterns starting with single tool calling.
- This builds directly on similarity search in the Prompting & APIs course.
- It also connects to long-term memory covered earlier in this module and gives that stored memory a practical way to be used.

### 5.3 Scalability considerations

An indexed vector store covered in the Prompting & APIs category is essential for keeping retrieval fast as a memory store grows very large.

### 5.4 Where it fits in production

Production agents use retrieval memory whenever accumulated memory grows too large to include directly letting the agent scale its memory indefinitely while staying within context limits.

---

## 6. Examples

### 6.1 Beginner example

Retrieving the most relevant memories from a small collection for one question. The code in section 7 does exactly this.

### 6.2 Intermediate example

Scoring memories by relevance plus recency plus importance. This is the retrieval rule from the Generative Agents paper (Park et al. 2023). Here two memories mention the Goa trip. The newer one wins because the user changed the dates. A relevance only score would treat them almost equally.

```python
import math
import re

STOP = {"the", "a", "an", "is", "are", "was", "of", "to", "for", "on", "in", "what", "which", "does", "do", "user", "user's"}


def words(text):
    return {w for w in re.findall(r"[a-z']+", text.lower()) if w not in STOP}


def relevance(query, text):
    q, t = words(query), words(text)
    return len(q & t) / math.sqrt(len(q) * len(t)) if q and t else 0.0


def recency(hours_ago, decay=0.99):
    return decay ** hours_ago


def score(query, memory, w_rel=1.0, w_rec=0.5, w_imp=0.5):
    return (w_rel * relevance(query, memory["text"])
            + w_rec * recency(memory["hours_ago"])
            + w_imp * memory["importance"] / 10)


if __name__ == "__main__":
    memories = [
        {"text": "User booked a Goa trip for December.", "hours_ago": 720, "importance": 8},
        {"text": "User changed the Goa trip to January.", "hours_ago": 5, "importance": 8},
        {"text": "User said the hotel wifi was slow.", "hours_ago": 2, "importance": 2},
    ]
    query = "When is the user's Goa trip?"
    ranked = sorted(memories, key=lambda m: score(query, m), reverse=True)
    for m in ranked:
        print(round(score(query, m), 2), m["text"])
```

Running it prints:

```text
1.45 User changed the Goa trip to January.
0.98 User booked a Goa trip for December.
0.59 User said the hotel wifi was slow.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A long-running personal assistant retrieves only the handful of memories genuinely relevant to a new request from months of accumulated history keeping every interaction fast and focused.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is retrieval memory with a real relevance score. TF-IDF with English stop words removed stands in for embeddings. The function returns the top k memories above a minimum score and builds the context block that would go into the prompt.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity


def retrieve_relevant_memories(query, memory_store, top_k=2, min_score=0.1):
    vectorizer = TfidfVectorizer(stop_words="english")
    matrix = vectorizer.fit_transform(memory_store + [query])
    scores = cosine_similarity(matrix[-1], matrix[:-1])[0]
    ranked = sorted(zip(memory_store, scores), key=lambda pair: pair[1], reverse=True)
    return [(round(float(score), 2), memory) for memory, score in ranked[:top_k] if score >= min_score]


def build_prompt(query, memories):
    lines = "\n".join(f"- {memory}" for _, memory in memories) or "- (no relevant memory)"
    return f"Relevant memory:\n{lines}\n\nUser: {query}"


if __name__ == "__main__":
    memory_store = [
        "The user prefers email notifications over SMS notifications.",
        "The user's favourite colour is blue.",
        "The user asked about the refund policy last month.",
        "The user works night shifts and sleeps until noon.",
        "The user wants notifications muted before 12 pm.",
    ]
    query = "How should we send notifications to this user?"
    memories = retrieve_relevant_memories(query, memory_store, top_k=2)
    for score, memory in memories:
        print(score, memory)
    print()
    print(build_prompt(query, memories))
```

Running the file prints:

```text
0.39 The user prefers email notifications over SMS notifications.
0.24 The user wants notifications muted before 12 pm.

Relevant memory:
- The user prefers email notifications over SMS notifications.
- The user wants notifications muted before 12 pm.

User: How should we send notifications to this user?
```

### 7.2 Code explanation

- retrieve_relevant_memories turns the memories and the query into TF-IDF vectors and ranks memories by cosine similarity.
- Common words such as the and user are ignored as stop words. The old version of this lesson counted raw shared words. It returned the favourite colour memory for a notification question only because both shared the words the and user's.
- min_score drops weak matches so unrelated memories never enter the prompt even when top_k asks for more.
- TF-IDF still needs the same word forms. Notification and notifications do not match. Real embeddings fix this which is why production systems use them.

### 7.3 Best coding practices

- Use embeddings and similarity search rather than raw keyword overlap in a real system.
- Filter by namespace before ranking so one user's memories never reach another user.
- Use a similarity threshold as well as top k so weak matches stay out of the prompt.
- Add recency when memories can be replaced by newer ones.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Vector databases such as Pinecone or Chroma or pgvector (covered in the RAG & Vector Search course) store memory embeddings at scale.
- Embeddings APIs (covered in the Prompting & APIs course) turn memories and questions into vectors.
- Memory layers such as Mem0 and Zep and the LangGraph store provide a search call that returns relevant memories for a user.

### 8.2 Frameworks

LangGraph's store offers store.search(namespace, query=...) once you configure an embedding index. LlamaIndex and LangChain retrievers can also be pointed at a memory collection.

### 8.3 Tools

Memory management dashboards are commonly used to review and curate a large growing memory store.

### 8.4 When to use each

Use retrieval memory whenever an agent's accumulated memory grows too large to include directly in every request.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Retrieval memory keeps an agent usable even as its total accumulated memory grows very large.
- It keeps context focused on genuinely relevant information rather than everything at once.

### 9.2 Drawbacks

- Poor retrieval quality can miss genuinely relevant memory weakening the agent's response.
- Building and maintaining a proper retrieval pipeline adds infrastructure complexity.

### 9.3 Trade-offs

Retrieval memory trades some added infrastructure complexity for genuinely scalable focused use of a growing memory store.

### 9.4 Common mistakes

- Retrieving too few or too many memories either missing important context or diluting it.
- Using simple keyword matching instead of proper embeddings for meaningful similarity-based retrieval.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses embeddings and an indexed vector store for retrieval memory tuning how many memories are retrieved per request.

### 10.2 Optimization techniques

Periodically prune or summarize old rarely relevant memories keeping the retrieval store efficient and focused over time.

### 10.3 Performance recommendations

Evaluate retrieval quality regularly against real tasks confirming genuinely relevant memories are consistently surfaced.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's embeddings models are widely used to embed memories for search. ChatGPT itself can draw on relevant past chats when answering which needs exactly this kind of selection from a long history. OpenAI has not published the internals.

### 11.2 Pinecone

Pinecone is commonly used as the vector store backing retrieval memory for AI agents.

### 11.3 Stanford Generative Agents

The Generative Agents paper (Park et al. 2023) gave each simulated character a memory stream. Retrieval scored every memory by recency and importance and relevance and passed the top results to the model. It is the basis of the intermediate example above.

### 11.4 Letta

Letta (from the MemGPT paper) lets the agent search its own recall memory (past messages) and archival memory (stored facts and documents) through tools. Only the results it asks for enter the context window.

### 11.5 Mem0

Mem0's search call takes a query and a user id and returns the most relevant stored memories for that user. The app then places them in the prompt.

### 11.6 LangChain LangGraph

LangGraph's long term memory store supports semantic search over items in a namespace. A node can fetch the few memories relevant to the latest message before calling the model.

### 11.7 Production architecture

A typical production architecture embeds and indexes a growing memory store retrieves the most relevant memories per task and periodically prunes or summarizes older less relevant memories.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool retrieving the most relevant memory from a sample store for a given query.

### 12.2 Step-by-step implementation

1. Write a function that scores relevance between a query and each stored memory using TF-IDF or embeddings.
2. Return the top k memories above a minimum score.
3. Add a recency score and show that a newer memory beats an older one that it replaced.
4. Format the retrieved memories into a context block and keep it under a token budget.

### 12.3 Production-ready approach

A production-ready approach uses proper embeddings and an indexed vector store tunes retrieval count and periodically prunes or summarizes old memory.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a genuinely relevant memory being missed because retrieval relied on simple keyword matching instead of meaning-based similarity.

### 13.2 Debugging techniques

When an agent seems to miss relevant past context check exactly which memories were retrieved and whether the retrieval method genuinely captured meaning.

### 13.3 Monitoring

Monitor retrieval relevance and latency over time especially as the underlying memory store continues to grow.

### 13.4 Logging

Log which memories were retrieved for each task supporting debugging of missed or irrelevant context.

### 13.5 Security

Ensure retrieval respects the same access controls as the underlying memory never surfacing memory a requesting agent or user shouldn't see.

### 13.6 Cost optimization

Retrieve only as many memories as genuinely needed since a larger retrieved context adds directly to processing cost.

---

## 14. Summary

### 14.1 Key takeaways

- Retrieval memory pulls only relevant pieces of a large memory store into context when needed.
- It lets an agent's memory scale far beyond what any context window could hold directly.
- Proper embeddings and an indexed vector store are essential for meaningful retrieval.

### 14.2 Important points to remember

- Use embeddings and similarity search not simple keyword matching.
- Retrieve only as many memories as genuinely needed.
- This completes the Memory Patterns module. The next module covers Tool Usage Patterns covering single tool calling multi-tool orchestration and more.

### 14.3 Quick revision

Retrieval memory pulls only the genuinely relevant pieces of a large memory store into context letting an agent's memory scale indefinitely within context limits. This completes the Memory Patterns module. The next module covers Tool Usage Patterns covering single tool calling multi-tool orchestration and more.

