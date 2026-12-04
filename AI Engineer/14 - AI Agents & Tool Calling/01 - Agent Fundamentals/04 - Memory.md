# Memory

*AI Engineer › AI Agents & Tool Calling › Agent Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/memory

The previous lesson covered reflection where the agent checks and improves its own output. This lesson covers memory. A language model forgets everything between API calls. Memory is the code around the model that decides what to keep and what to bring back so the agent can continue a conversation and remember a returning user.

![An agent storing information and recalling it later across a conversation or session](../images/memory/1785845285895-3120057.png)

*This is exactly what memory gives an agent: the ability to recall relevant information beyond just the immediate exchange.*

---

## 1. Introduction

### 1.1 What is it?

Agent memory is information the agent stores and later puts back into the model's context. The model itself is stateless. Every call only sees what you send in that call. So memory is really a storage and retrieval problem that your application solves.

There are two broad kinds. Short-term memory is the current conversation. It lives in the message list and must be trimmed or summarised when it gets long. Long-term memory survives across sessions. It is stored in a database and retrieved when relevant much like documents in RAG.

### 1.2 Why does it exist?

Without memory a user has to repeat themselves every time. A travel agent forgets that the family is vegetarian. A support agent asks for the order number again in the next chat. And because context windows are limited even a single long conversation eventually loses its early turns unless you manage them.

### 1.3 Why should you learn it?

Memory turns a one off RAG bot into an assistant people come back to. It is also where many privacy and correctness bugs hide such as one user's facts appearing in another user's chat or an old fact overriding a new one. Knowing how to scope and update memory is essential for any agent with logged in users.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A good kirana shopkeeper remembers that your family takes two litres of toned milk every morning and that you switched to a different atta brand last month. He does not remember every word you ever said. He remembers a few useful facts and updates them when they change. Good agent memory works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery assistant keeps suggesting chicken biryani to a vegetarian customer because each chat starts from zero. When the customer moves from Pune to Bengaluru the assistant still suggests Pune restaurants because an old note was never updated. The business needs memory that stores durable facts per user and replaces them when they change.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The model has no memory of its own between calls. Anything the agent should know about past turns or past sessions must be stored by your code and sent back in the prompt. Doing that well means choosing what to store and keeping it current and fetching only what is relevant.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Short-term memory | The current conversation kept in the message list. Also called thread or working memory |
| Long-term memory | Facts and past events stored outside the model and reused across sessions |
| Semantic memory | Durable facts about the user or world such as diet or home city |
| Episodic memory | Records of specific past events or task attempts and how they went |
| Procedural memory | Learned instructions or rules for how the agent should behave such as keep answers short for this user |
| Namespace | A key that scopes memories such as users then user id so one user never sees another user's memories |

### 3.2 Fundamental principles

Memory types are usually split into short-term and long-term. Long-term memory is further split into semantic facts and episodic events and procedural rules. This split comes from the CoALA paper (Cognitive Architectures for Language Agents 2023) which borrowed it from human memory research.

![Agent memory types including short-term current conversation only long-term persists across sessions and episodic specific past events and outcomes](../images/memory/1785795356359-863524352.png)

*Each of these memory types serves a different purpose together giving an agent a much richer sense of context than any single type alone.*

### 3.3 Important components

- A short-term store which is the message list for the current thread plus a trimming or summarising rule.
- A long-term store such as a database or a vector store with entries scoped by user id.
- A write path that decides what is worth remembering and updates old facts instead of adding duplicates.
- A read path that retrieves the few memories relevant to the current question and adds them to the prompt.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the current thread messages and trim them to fit the context budget.
> - Search long-term memory in the user's namespace for facts relevant to the new message.
> - Build the prompt from the system instructions and the relevant memories and the trimmed thread.
> - Generate the reply.
> - After the turn extract durable facts from the conversation. Add new ones and update changed ones using a stable key.
> - Store the updated thread for the next turn.

### 4.2 Internal processing

When a new message arrives the agent reads memory before calling the model. It searches the user's namespace with the message as the query and keeps only results above a minimum score. Those facts are added to the prompt in a clearly labelled section so the model treats them as background and not as the user's latest words.

![A new user message triggering retrieving relevant memories combining with current context producing an informed response](../images/memory/1785795357922-854499914.png)

*This recall-and-combine flow is exactly how memory lets an agent bring past experience into a current interaction.*

### 4.3 Data flow

Without memory every call starts blank and the user repeats preferences and context. With memory the prompt carries a few relevant facts and a trimmed thread. Writing memory happens after the reply. Many systems do it in a background job so the user does not wait for the extraction call.

![No memory meaning repeating mistakes and forgetting preferences and agent with memory meaning learning and adapting over time](../images/memory/1785795359552-822611670.png)

*This adaptive improvement is exactly the practical value memory adds to an agentic RAG system over purely stateless interactions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Long-term memory is often stored in a vector store so memories can be searched by meaning just like documents. Each entry is scoped by a namespace such as users then the user id then memories. Many systems also keep a small structured profile (diet and city and language) in a normal database because those facts are needed on every turn and do not need search.

![Memory storage relying on a vector database covered in earlier modules](../images/memory/1785795361219-4881148.png)

*This shared infrastructure is exactly why the retrieval techniques covered throughout this course apply just as well to memory retrieval as to document retrieval.*

### 5.2 Component interaction

- Memory can store useful reflections from the previous lesson. Reflexion keeps short lessons from failed attempts in memory for the next try.
- Long-term memory search uses the same embeddings and vector databases as document retrieval in earlier modules.
- Multi-agent systems in the next lesson often need shared memory so agents can read each other's results.

### 5.3 Scalability considerations

Long-term memory grows slowly if you store only durable facts and update by key. It grows fast if you store every message. Keep a cap per user and merge or delete old entries. Short-term memory is bounded by the context window so long threads need trimming or a running summary.

### 5.4 Where it fits in production

Memory fits assistants with logged in returning users such as shopping and travel and banking and learning apps. Anonymous single question bots need only short-term memory for the current chat.

---

## 6. Examples

### 6.1 Beginner example

Start with short-term memory. This function keeps the system message and as many recent messages as fit a budget. Real systems count tokens. Words keep the example simple.

```python
def trim_history(messages, max_words=40):
    system, turns = messages[0], messages[1:]
    kept, used = [], len(system["content"].split())
    for message in reversed(turns):
        words = len(message["content"].split())
        if used + words > max_words:
            break
        kept.insert(0, message)
        used += words
    return [system] + kept, len(turns) - len(kept)


history = [
    {"role": "system", "content": "You are a helpful travel assistant."},
    {"role": "user", "content": "I want to plan a weekend trip from Pune with my parents."},
    {"role": "assistant", "content": "Lonavala and Mahabaleshwar are both close. Do your parents prefer hills or the sea?"},
    {"role": "user", "content": "Hills please and we are vegetarian."},
    {"role": "assistant", "content": "Mahabaleshwar has many vegetarian restaurants and is about 120 km away."},
    {"role": "user", "content": "Book a hotel near the market."},
]
window, dropped = trim_history(history)
print(f"dropped {dropped} old messages")
for message in window:
    print(f"{message['role']}: {message['content']}")
```

Output:

```text
dropped 2 old messages
system: You are a helpful travel assistant.
user: Hills please and we are vegetarian.
assistant: Mahabaleshwar has many vegetarian restaurants and is about 120 km away.
user: Book a hotel near the market.
```

Notice what was lost. The trip starts from Pune and is with parents. Both facts were in the dropped messages. This is why long conversations also need a running summary or long-term memory for facts worth keeping.

### 6.2 Intermediate example

The write path decides what to remember. This function asks a model to extract durable facts from a conversation as structured items with a key and an action. The same key is reused for updates so the new city replaces the old one. It needs an API key so run it in your own project.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class MemoryItem(BaseModel):
    key: str
    text: str
    action: Literal["add", "update", "ignore"]


class MemoryUpdate(BaseModel):
    items: list[MemoryItem]


def extract_memories(conversation, existing):
    response = client.responses.parse(
        model=MODEL,
        instructions=(
            "Pick out durable facts about the user that will help in future chats such as "
            "preferences, home city, diet, language and ongoing goals. Ignore small talk and one time details. "
            "Use a short key such as diet or city. If a fact changes an existing memory use action update with the same key. "
            "Never store passwords, card numbers, Aadhaar numbers or health details."
        ),
        input=f"Existing memories: {existing}\nConversation:\n{conversation}",
        text_format=MemoryUpdate,
    )
    return [item for item in response.output_parsed.items if item.action != "ignore"]


conversation = "user: We shifted to Bengaluru last week.\nuser: Also please keep answers short."
for item in extract_memories(conversation, {"city": "Asha's home city is Pune."}):
    print(item.action, item.key, item.text)
```

The instructions also say what never to store. Memory is user data. Storing sensitive identifiers or health details without a clear reason is a privacy risk and under India's DPDP Act 2023 users can ask for their personal data to be erased.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> ChatGPT added a memory feature in 2024 that saves facts the user shares and lets users view and delete saved memories in settings. In 2025 OpenAI extended it so ChatGPT can also refer to past chats. The user controls are a key part of the design. People can see what is remembered and remove it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable long-term memory store built on LangGraph's InMemoryStore. Memories are scoped by a namespace per user and stored under a key so an update replaces the old value. Search is semantic through an embed function. To stay runnable offline this example uses a hashing bag of words embedding which only matches shared words. In production pass a real embedding model.

```python
from langgraph.store.memory import InMemoryStore
from sklearn.feature_extraction.text import HashingVectorizer

vectorizer = HashingVectorizer(n_features=256, alternate_sign=False, norm="l2", stop_words="english")


def embed(texts):
    return vectorizer.transform(texts).toarray().tolist()


store = InMemoryStore(index={"dims": 256, "embed": embed, "fields": ["text"]})


def remember(user_id, key, text):
    store.put(("users", user_id, "memories"), key, {"text": text})


def recall(user_id, query, k=2, min_score=0.1):
    hits = store.search(("users", user_id, "memories"), query=query, limit=k)
    return [(hit.key, hit.value["text"], round(hit.score, 2)) for hit in hits if hit.score >= min_score]


remember("asha", "city", "Asha's home city is Pune.")
remember("asha", "diet", "Asha is vegetarian and does not eat eggs.")
remember("asha", "language", "Asha prefers answers in simple English.")
remember("ravi", "diet", "Ravi eats non vegetarian food.")

remember("asha", "city", "Asha's home city is Bengaluru. She moved from Pune in November 2026.")

print(recall("asha", "plan a vegetarian dinner"))
print(recall("asha", "what is her home city", k=1))
print(recall("ravi", "plan a vegetarian dinner", k=1))
print(len(store.search(("users", "asha", "memories"))), "memories for asha")


def build_context(user_id, question):
    facts = recall(user_id, question)
    lines = "\n".join(f"- {text}" for _, text, _ in facts) or "- none"
    return f"Known facts about this user:\n{lines}\nQuestion: {question}"


print(build_context("asha", "plan a vegetarian dinner"))
```

Output:

```text
[('diet', 'Asha is vegetarian and does not eat eggs.', 0.26)]
[('city', "Asha's home city is Bengaluru. She moved from Pune in November 2026.", 0.45)]
[('diet', 'Ravi eats non vegetarian food.', 0.26)]
3 memories for asha
Known facts about this user:
- Asha is vegetarian and does not eat eggs.
Question: plan a vegetarian dinner
```

### 7.2 Code explanation

- The namespace users then user id then memories keeps each user's memories separate. Searching Ravi's namespace can never return Asha's facts.
- store.put with the same key replaces the old value. Asha's city was Pune and is now Bengaluru so she still has three memories not four.
- store.search with query runs a similarity search over the text field using the embed function. limit caps the results.
- min_score drops weak matches. Without it the vegetarian dinner query would also return the unrelated city memory with a score of 0.
- build_context puts the relevant memories in a labelled section of the prompt. In LangGraph you can pass the same store to graph.compile(store=store) and nodes read it through the runtime.

### 7.3 Best coding practices

- Always scope memories by user id and check that scope on the server not in the prompt.
- Use stable keys for facts that change so updates replace old values.
- Store only durable useful facts not every message.
- Apply a minimum score and a small limit when recalling.
- Give users a way to see and delete what is remembered.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph. Checkpointers such as InMemorySaver and the Postgres and SQLite savers give per thread short-term memory. Stores such as InMemoryStore and PostgresStore give long-term memory with namespaces and semantic search.
- LangMem. LangChain's library for extracting and updating long-term memories on top of the LangGraph store.
- Mem0. An open source memory layer with add and search and update and delete operations and a hosted version.
- Letta (formerly MemGPT). An agent framework built around memory blocks the agent can edit itself.
- Zep. A memory service that builds a temporal knowledge graph of user facts.

### 8.2 Frameworks

The old LangChain memory classes such as ConversationBufferMemory are legacy and live in langchain_classic in LangChain 1.x. New code uses LangGraph checkpointers for short-term memory and a store or a dedicated memory library for long-term memory. The OpenAI Agents SDK provides sessions for conversation history.

### 8.3 Tools

Benchmarks such as LongMemEval and LoCoMo test whether a system can recall facts from long multi session conversations. Tracing tools such as LangSmith and Langfuse show which memories were retrieved for each turn.

### 8.4 When to use each

Use a trimmed or summarised thread for short-term memory in every chat. Add a structured profile for facts needed every turn. Add a searchable long-term store when users have many facts or past episodes. Use a dedicated memory library when you need extraction and conflict handling without building it yourself.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users do not need to repeat preferences and context.
- Long conversations stay coherent after early turns are trimmed.
- Past outcomes and reflections can improve later attempts.

### 9.2 Drawbacks

- Stale or wrong memories can make answers worse.
- Memory leaks across users are serious privacy incidents.
- Extraction adds a model call per turn or a background job.
- Stored personal data brings consent and deletion duties.

### 9.3 Trade-offs

More memory is not always better. Every recalled memory uses context tokens and may distract the model. A few precise current facts beat a long list of old ones.

### 9.4 Common mistakes

- Storing every message as a memory.
- Adding a new memory for a changed fact instead of updating the old one.
- Scoping memories only by an instruction in the prompt instead of by namespace in code.
- Recalling memories with no minimum score.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is thread memory through checkpoints plus a per user long-term store with namespaces. Memories are extracted in the background and users can view and delete them.

### 10.2 Optimization techniques

Merge similar memories periodically and delete ones that have not been used for a long time. Keep a running summary of long threads instead of the full history. Cache the user profile for the session.

### 10.3 Performance recommendations

Keep recalled memories to a handful per turn. Index the store by user id. Run extraction asynchronously after the reply so it never adds latency for the user.

---

## 11. Real Company Usage

### 11.1 OpenAI

ChatGPT memory launched in 2024. It saves facts users share and lets them view and delete memories or use a temporary chat that does not use memory. In 2025 it gained the ability to reference past chats.

### 11.2 Google

Google added the ability for Gemini to remember user preferences and later to use past chats for more personal answers with settings to turn this off.

### 11.3 Anthropic

Anthropic added memory to Claude in 2025 so it can recall past project context. It also offers a memory tool in the API that lets an agent read and write files in a memory directory that persists across sessions.

### 11.4 MemGPT and Letta

The MemGPT paper from UC Berkeley (2023) treated the context window like computer RAM and an external store like disk with the agent moving information between them. The project became the Letta framework.

### 11.5 CoALA

Cognitive Architectures for Language Agents (Sumers and colleagues 2023) organised agent memory into working and episodic and semantic and procedural types. Most frameworks now use this vocabulary.

### 11.6 LangChain

LangChain's LangGraph store and LangMem library are open source building blocks for long-term memory with namespaces and semantic search and memory extraction.

### 11.7 Production architecture

A typical production design keeps thread history in a checkpointer and a small user profile in a database and searchable memories in a vector store with namespaces. A background job extracts and updates memories after each conversation and a settings page lets users manage them.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a travel assistant that remembers each user's home city and diet and travel companions across sessions and updates them when they change.

### 12.2 Step-by-step implementation

1. Keep the conversation in a message list and trim it with the function from 6.1.
2. Create a LangGraph store with a namespace per user as in section 7.
3. After each conversation extract memories with the function from 6.2 and apply add and update by key.
4. Start a new session and check that the assistant uses the stored diet and city.
5. Change the city in a later chat and check that the old city is replaced.
6. Log in as a second user and confirm none of the first user's memories appear.

### 12.3 Production-ready approach

A production ready version uses a persistent store such as PostgresStore and runs extraction in the background. It enforces namespaces on the server and lets users view and delete memories. It also deletes all of a user's memories when their account is deleted.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most serious bug is a missing or wrong namespace so one user's memories leak into another user's chat. Another common bug is duplicate facts with different values such as two home cities because updates add new entries instead of replacing old ones.

### 13.2 Debugging techniques

When personalisation looks wrong print the memories recalled for that turn with their scores. Check the namespace first and then whether the right fact exists and is current and then whether its score passed the threshold.

### 13.3 Monitoring

Monitor memories per user and recall hit rate and how often recalled memories are cited in answers. A growing store with falling usage means you are storing too much.

### 13.4 Logging

Log memory writes and recalls with the user id and keys but avoid logging sensitive values in plain text.

### 13.5 Security

Scope every read and write by user id in code. Encrypt stored memories and support deletion. Treat memories as untrusted too because a user or a document can plant text that later acts like an instruction when recalled.

### 13.6 Cost optimization

Store fewer and better memories. Run extraction with a small model in the background. Summarise long threads instead of sending them in full.

---

## 14. Summary

### 14.1 Key takeaways

- The model is stateless so memory is storage and retrieval your code manages.
- Short-term memory is the trimmed thread and long-term memory is a per user store searched by relevance.
- Scope memories by user and update changed facts by key.

### 14.2 Important points to remember

- Store durable facts not every message.
- Use a minimum score and a small limit when recalling.
- Let users see and delete what is remembered.
- The next lesson covers multi-agent systems where several agents coordinate on one task.

### 14.3 Quick revision

Memory lets an agent carry information across turns and sessions even though the model itself forgets everything between calls. Trim or summarise the thread for short-term memory and keep a per user store of durable facts for long-term memory. Update facts by key and recall only what is relevant. The next lesson covers multi-agent systems where several agents coordinate together.

