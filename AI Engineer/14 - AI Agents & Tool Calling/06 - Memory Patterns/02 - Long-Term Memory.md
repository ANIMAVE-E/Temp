# Long-Term Memory

*AI Engineer › AI Agents & Tool Calling › Memory Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/long-term-memory

The previous lesson covered short-term memory the bounded in-context information an agent keeps during a single conversation. This lesson covers long-term memory how an agent retains information across sessions instead of losing it the moment a conversation ends.

![A user states a preference in one session it is written to a durable store and a later session recalls it after a gap of weeks](../images/long-term-memory/1785915319399-435144829.png)

*Long-term memory survives across sessions unlike the context window*

---

## 1. Introduction

### 1.1 What is it?

Long-term memory is information an agent writes to a durable store so it survives after the current session ends and can be read back in a completely separate later session. It typically holds facts preferences and summaries rather than raw conversation transcripts.

### 1.2 Why does it exist?

Short-term memory covered in the previous lesson disappears once a session ends or the context window fills up. Long-term memory exists to keep the information that actually matters like a user's stated preferences or ongoing goals available the next time that user shows up even days or weeks later.

### 1.3 Why should you learn it?

Long-term memory is what makes an agent feel personalized instead of starting from zero every time. It is also the foundation for the more specific memory types covered later in this module episodic memory and semantic memory that are really two different ways of organizing what gets written to long-term storage.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **An assistant that forgot a stated preference**
> 
> A user told a cooking assistant they were vegetarian during one conversation. Two weeks later in a brand new session the assistant suggested a chicken recipe. Because nothing about the earlier conversation was ever written to a durable store the preference simply did not exist the next time the user showed up.

### 2.2 Business problem

> 💡 **Re-asking users the same questions is expensive**
> 
> Every time an agent forgets something a user already said the user has to repeat themselves that erodes trust and adds friction. Support teams in particular lose credibility when a customer has explained the same issue to an AI system three separate times.

### 2.3 Why this concept is needed

> 💡 **Some information is too valuable to lose**
> 
> Not everything needs to survive past one session but some facts like a user's name preferences or an unresolved issue are valuable enough that losing them at the end of a conversation actively hurts the experience. Long-term memory is the mechanism that decides what crosses that line and gets kept.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Persistent store | The durable database or index where long-term memories live |
| Memory record | One stored unit of information such as a fact or summary |
| Write policy | The rule deciding what is worth saving to long-term storage |
| Read policy | The rule deciding what to retrieve for a given new session |
| Consolidation | Merging or summarizing related memories over time |
| Decay | Reducing the weight or removing memories that are no longer relevant |

### 3.2 Fundamental principles

Long-term memory separates two concerns that short-term memory never has to worry about: deciding what to write since not everything is worth keeping forever and deciding what to read back since a durable store can grow far larger than any context window. Both decisions are policies that can be tuned independently of each other.

![Short-term memory lives only in the context window and disappears when the session ends while long-term memory is written to a durable store and persists across sessions](../images/long-term-memory/1785915321208-130278117.png)

*The core difference between short-term and long-term memory*

### 3.3 Important components

- A durable store such as a database or vector index that outlives any single session
- A write policy that filters which content is worth persisting
- A read policy that decides what to retrieve for a new session
- A consolidation process that merges or summarizes related memories over time
- A decay or eviction policy for memories that are no longer relevant

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a memory gets written and later recalled**
> 
> - A session ends or the system detects a fact worth remembering during the conversation.
> - A candidate memory is extracted often by asking the LLM to summarize what is worth keeping.
> - The write policy checks whether this candidate clears the bar for long-term storage.
> - If it does the memory is written to the durable store.
> - When a new session starts the read policy queries the store for anything relevant to the current user or task.
> - Retrieved memories are injected into the new session's context before the conversation continues.

### 4.2 Internal processing

Extraction usually runs as a separate step from the main conversation often an LLM call that reads the recent transcript and outputs a short list of facts worth saving. Those facts are written to storage with enough metadata like a user id and timestamp that the read policy can find them again later.

![A session ending triggers extraction and a write policy check while a new session triggers a read policy query against the durable store before injecting results into context](../images/long-term-memory/1785915322849-331606877.png)

*Step by step flow of writing and reading long-term memory*

### 4.3 Data flow

What actually gets stored in long-term memory usually falls into a few recognizable shapes each useful for a different kind of recall later.

| Shape | Example | Typical store |
|---|---|---|
| Facts and preferences | Is vegetarian. Prefers replies in Hindi | Key value rows or a JSON profile per user |
| Past interaction summaries | On 12 Nov we debugged a failing payment webhook | Text records with timestamps often embedded for search |
| Structured records | Open ticket T-77 status waiting for courier | Normal database tables owned by the business |

Facts change so they are usually updated in place under a stable key. Summaries pile up so they need search and pruning. Structured records already live in your own database so the agent should read them through a tool rather than copying them into memory.

![Long-term memory breaks into facts and preferences past interaction summaries and structured records](../images/long-term-memory/1785915324474-643024900.png)

*The three common shapes long-term memories take*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production the agent server hands off to a separate extraction worker that writes candidate memories to a durable store. When a new session begins a retrieval step queries that same store before the conversation continues. This store is also what episodic memory covered next and semantic memory covered later in this module both build on top of.

![The agent server writes through an extraction worker into a long-term memory store and a retrieval step reads from that same store at the start of a new session](../images/long-term-memory/1785915326032-351875027.png)

*End to end architecture of long-term memory in a live agent*

### 5.2 Component interaction

- Candidate memories come from the short-term buffer covered in the previous lesson. An extraction step reads the recent turns and proposes facts.
- The write policy filters candidates and decides whether each one is new or should update an existing memory. Updating matters because a user who moves from Pune to Bengaluru should not have both cities remembered as current.
- At the start of a session or before each answer the read policy queries the store with the user id and the current request. The top few memories are added to the system prompt.
- Episodic memory in the next lesson and semantic memory after it are two ways of organising what this store holds. Retrieval memory later in this module goes deeper into ranking at read time.

### 5.3 Scalability considerations

As the number of users and stored memories grows a flat list stops working. Production systems typically index memories often in a vector database for semantic lookup so retrieval stays fast even with millions of stored records.

### 5.4 Where it fits in production

Long-term memory usually runs as its own service separate from the main conversation loop since writes can happen asynchronously after a session ends and reads only need to happen once at the start of a new session.

---

## 6. Examples

### 6.1 Beginner example

A beginner example stores a simple key-value pair per user like a name or a stated preference and looks it up at the start of every new session. A JSON file is enough to show the idea. It survives a restart which short-term memory does not.

```python
import json
from pathlib import Path

STORE = Path("profiles.json")


def load_profile(user_id):
    data = json.loads(STORE.read_text()) if STORE.exists() else {}
    return data.get(user_id, {})


def save_fact(user_id, key, value):
    data = json.loads(STORE.read_text()) if STORE.exists() else {}
    data.setdefault(user_id, {})[key] = value
    STORE.write_text(json.dumps(data, indent=2))


save_fact("user_42", "diet", "vegetarian")
save_fact("user_42", "city", "Pune")

profile = load_profile("user_42")
system_prompt = "You are a cooking assistant. Known facts about this user: " + json.dumps(profile)
print(system_prompt)
```

Output:

```text
You are a cooking assistant. Known facts about this user: {"diet": "vegetarian", "city": "Pune"}
```

### 6.2 Intermediate example

An intermediate example uses the LangGraph store which is LangGraph's built in interface for long-term memory. Memories are grouped under a namespace such as users then user id then memories. Writing again under the same key replaces the old value which handles changed facts. InMemoryStore is for development and Postgres or Redis backed stores are used in production. Add an embedding index to the store to enable search by meaning.

```python
from langgraph.store.memory import InMemoryStore

store = InMemoryStore()
namespace = ("users", "user_42", "memories")

store.put(namespace, "diet", {"text": "Is vegetarian", "importance": 3})
store.put(namespace, "goal", {"text": "Training for a half marathon in March", "importance": 3})
store.put(namespace, "city", {"text": "Lives in Pune", "importance": 2})
store.put(namespace, "city", {"text": "Moved to Bengaluru", "importance": 2})

print(store.get(namespace, "city").value)
for item in store.search(namespace, limit=5):
    print(item.key, "->", item.value["text"])
```

Output:

```text
{'text': 'Moved to Bengaluru', 'importance': 2}
diet -> Is vegetarian
goal -> Training for a half marathon in March
city -> Moved to Bengaluru
```

### 6.3 Real-world production example

> 💡 **A personal assistant that remembers stated goals**
> 
> A production assistant stores goals a user mentions like training for a race in three months and surfaces them in later sessions without the user having to bring it up again. The assistant feels continuous across weeks instead of resetting every time.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation uses SQLite as a real durable store. It has a write policy that skips low importance chatter and an upsert that replaces changed facts. Reads rank memories by importance recency and word overlap with the current request. A forget method deletes everything for a user. Fixed timestamps keep the output repeatable. In production you would swap the word overlap for embedding similarity.

```python
import sqlite3
import time

DAY = 86400
STOPWORDS = {"a", "an", "the", "in", "for", "and", "me", "any", "to", "of", "is"}


class LongTermMemory:
    def __init__(self, path=":memory:", min_importance=2):
        self.db = sqlite3.connect(path)
        self.min_importance = min_importance
        self.db.execute(
            "CREATE TABLE IF NOT EXISTS memories ("
            "user_id TEXT, key TEXT, text TEXT, importance INTEGER, updated_at REAL, "
            "PRIMARY KEY (user_id, key))"
        )

    def write(self, user_id, key, text, importance, now=None):
        if importance < self.min_importance:
            return "skipped"
        self.db.execute(
            "INSERT INTO memories VALUES (?, ?, ?, ?, ?) "
            "ON CONFLICT(user_id, key) DO UPDATE SET text = excluded.text, "
            "importance = excluded.importance, updated_at = excluded.updated_at",
            (user_id, key, text, importance, now or time.time()),
        )
        self.db.commit()
        return "saved"

    def read(self, user_id, query, limit=3, now=None):
        now = now or time.time()
        rows = self.db.execute(
            "SELECT key, text, importance, updated_at FROM memories WHERE user_id = ?", (user_id,)
        ).fetchall()
        query_words = set(query.lower().split()) - STOPWORDS
        scored = []
        for key, text, importance, updated_at in rows:
            age_days = (now - updated_at) / DAY
            recency = 1 / (1 + age_days / 30)
            overlap = len(query_words & set(text.lower().split()))
            score = importance + recency + 2 * overlap
            scored.append((round(score, 2), text))
        return sorted(scored, reverse=True)[:limit]

    def forget(self, user_id):
        self.db.execute("DELETE FROM memories WHERE user_id = ?", (user_id,))
        self.db.commit()


if __name__ == "__main__":
    now = 1_790_000_000
    memory = LongTermMemory()
    print(memory.write("user_42", "diet", "is vegetarian and avoids eggs", 3, now - 60 * DAY))
    print(memory.write("user_42", "smalltalk", "said the weather is nice", 1, now - 2 * DAY))
    print(memory.write("user_42", "city", "lives in Pune", 2, now - 90 * DAY))
    print(memory.write("user_42", "city", "moved to Bengaluru", 2, now - 5 * DAY))
    print(memory.write("user_42", "goal", "training for a half marathon in March", 3, now - 10 * DAY))

    print("Recall for: suggest a high protein dinner recipe")
    for score, text in memory.read("user_42", "suggest a high protein dinner recipe", now=now):
        print(f"  {score:>5}  {text}")

    print("Recall for: any vegetarian places near me in Bengaluru")
    for score, text in memory.read("user_42", "any vegetarian places near me in Bengaluru", now=now):
        print(f"  {score:>5}  {text}")

    memory.forget("user_42")
    print("after forget:", memory.read("user_42", "anything", now=now))
```

Output:

```text
saved
skipped
saved
saved
saved
Recall for: suggest a high protein dinner recipe
   3.75  training for a half marathon in March
   3.33  is vegetarian and avoids eggs
   2.86  moved to Bengaluru
Recall for: any vegetarian places near me in Bengaluru
   5.33  is vegetarian and avoids eggs
   4.86  moved to Bengaluru
   3.75  training for a half marathon in March
after forget: []
```

### 7.2 Code explanation

- The table's primary key is user_id plus key so writing city again updates the row. Pune is replaced by Bengaluru instead of both being kept.
- write applies the write policy. The small talk memory has importance 1 and is skipped.
- read scores each memory as importance plus a recency term that halves after about a month plus a bonus for each meaningful word shared with the request.
- The two queries return the same memories in different orders. The read policy adapts to what the user is asking right now.
- forget supports a user's request to erase what the assistant remembers about them.

### 7.3 Best coding practices

- Always tag memories with a user or session identifier so reads never leak across users
- Keep the write policy explicit and testable rather than saving everything by default
- Store a timestamp on every record so decay and recency can factor into retrieval later
- Cap how many memories get injected into context since more is not automatically better

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- Mem0 an open source memory layer that extracts facts from conversations and decides whether to add update or delete existing memories
- Zep a memory service built on Graphiti its temporal knowledge graph that tracks how facts change over time
- LangMem from LangChain for extracting and managing memories on top of the LangGraph store
- Letta formerly MemGPT an agent framework where the agent edits its own memory blocks through tools

### 8.2 Frameworks

- LangGraph whose store interface (InMemoryStore PostgresStore and others) holds long-term memories under namespaces with optional semantic search
- LlamaIndex whose Memory class can combine chat history with long-term memory blocks such as extracted facts or a vector memory

### 8.3 Tools

- Vector databases like Pinecone Weaviate or Chroma for semantic lookup over stored memories
- Traditional databases like PostgreSQL for structured facts that do not need semantic search

### 8.4 When to use each

Use a plain database when memories are structured facts that get looked up by exact key like a user id. Use a vector database when memories need to be found by meaning such as retrieving anything relevant to a new question that becomes especially important in retrieval memory covered later in this module.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Lets an agent feel continuous and personalized across separate sessions
- Avoids forcing users to repeat information they already provided
- Enables long-running tasks that span more time than any single conversation

### 9.2 Drawbacks

- Adds real infrastructure a durable store extraction and retrieval that a stateless agent does not need
- Stale or outdated memories can actively mislead an agent if never decayed or corrected
- Raises privacy and data retention questions that short-term memory does not

### 9.3 Trade-offs

Saving more information makes an agent feel more personalized but it also increases storage cost retrieval latency and the risk of surfacing something outdated or irrelevant. A tight write policy keeps the store clean but risks forgetting something the user expected it to remember.

### 9.4 Common mistakes

- Writing every message to long-term storage instead of only what is actually worth keeping
- Never revisiting or decaying old memories so outdated facts linger indefinitely
- Skipping user identifiers letting memories bleed across different users

---

## 10. Best Practices

### 10.1 Industry standards

Production systems typically keep write and read policies as separate explicit rules log every write and read for auditability and give users a way to view or delete what has been remembered about them.

### 10.2 Optimization techniques

- Consolidate related memories periodically instead of storing every raw fact separately
- Rank retrieval by a mix of recency and importance rather than importance alone
- Batch extraction at the end of a session instead of writing to storage on every single turn

### 10.3 Performance recommendations

- Index memories for fast lookup by user before the store grows large
- Limit how many memories get injected into a new session's context
- Expire or archive memories that have not been relevant in a long time

---

## 11. Real Company Usage

### 11.1 OpenAI

ChatGPT's memory feature can save details a user shares and use them in later chats. It can also reference past chat history. Users can view and delete saved memories or turn memory off.

### 11.2 Anthropic

Claude apps offer a memory feature that carries context across conversations and users can view and edit what is remembered. On the API side Anthropic offers a memory tool that lets Claude store and read files in a memory directory that the developer controls.

### 11.3 Replika

The Replika companion app has a memory section where users can see facts the companion has saved about them and correct or remove them.

### 11.4 Google

Gemini can remember things a user asks it to save and can use past chats to personalise replies. Users can review saved info and turn the setting off.

### 11.5 Amazon

When Amazon announced Alexa+ in 2025 it described the assistant remembering personal details users share such as dietary preferences and using them in later requests.

### 11.6 Letta (MemGPT)

The 2023 MemGPT paper from UC Berkeley treated the context window like computer RAM and an external store like disk. The agent moves information between them with function calls. The project continues as the open source Letta framework.

### 11.7 Production architecture

Across these products the pattern is consistent. A durable per user store sits behind the conversation. An extraction step feeds it and a retrieval step reads from it. Users can see and delete what is stored.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a personal assistant that extracts stated preferences from each conversation writes the important ones to a durable store and recalls them automatically the next time the same user starts a new session.

### 12.2 Step-by-step implementation

1. At the end of each session prompt the LLM to extract a short list of facts worth remembering
2. Score each fact for importance and apply a write policy that filters out low-value ones
3. Store the surviving facts in a database keyed by user id with a timestamp
4. At the start of a new session query the store for that user's top facts
5. Inject the retrieved facts into the new session's system context
6. Test across multiple simulated sessions to confirm facts persist and stay accurate

### 12.3 Production-ready approach

For production run extraction asynchronously after a session ends rather than blocking the user add a way for users to view and delete their stored memories and periodically consolidate or decay memories that are no longer relevant.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Memories written under the wrong user id causing them to surface for a different user
- Write policy accidentally saving low-value chatter that clutters future retrieval
- Retrieved memories injected into context without checking if they are still accurate

### 13.2 Debugging techniques

- Inspect exactly which memories were retrieved and injected for a session that produced a bad response
- Replay the extraction step on a past transcript to check whether the write policy behaves as expected
- Audit the store for a single user to spot duplicate or contradictory memories

### 13.3 Monitoring

Track how many memories get written per session how often retrieval returns nothing useful and how large the store grows over time since unbounded growth usually signals a write policy that is too permissive.

### 13.4 Logging

Log every write with its source session and every read with which memories were retrieved and injected so any response can be traced back to what the agent actually remembered.

### 13.5 Security

Long-term memory often holds personal information so it needs the same access controls encryption at rest and deletion guarantees as any other store of user data. In India the Digital Personal Data Protection Act 2023 gives people the right to have their personal data corrected and erased so build view and delete features from day one. Also treat stored memories as untrusted input because text a user or web page planted earlier can carry prompt injection into a later session.

### 13.6 Cost optimization

Batch extraction at the end of a session instead of running it on every turn and consolidate related memories periodically so the store does not grow larger and more expensive to query than it needs to.

---

## 14. Summary

### 14.1 Key takeaways

- Long-term memory persists information across sessions using a durable store
- A write policy decides what is worth saving and a read policy decides what to retrieve later
- It is the foundation that episodic and semantic memory covered next in this module build on

### 14.2 Important points to remember

- Keep write and read policies explicit and testable not implicit defaults
- Give users visibility into and control over what has been remembered about them
- Next up is Episodic Memory that organizes long-term storage around specific past events

### 14.3 Quick revision

Long-term memory solves the problem short-term memory cannot: keeping information available after a session ends through a durable store governed by explicit write and read policies. Next we look at Episodic Memory that focuses specifically on how an agent stores and recalls individual past events rather than general facts.

![This lesson was Long-Term Memory the next lesson is Episodic Memory](../images/long-term-memory/1785915327577-775973585.png)

*Continue to the next lesson Episodic Memory*

