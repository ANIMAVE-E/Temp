# External Memory Systems

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-external-memory-systems

Every kind of memory in this module has to live somewhere outside the model. Sessions need a place that is fast and forgets on time. Profiles and balances need exact lookups by ID. Policies and past case notes need search by meaning. Raw chat logs need cheap space for large files. No single store does all of these well. Teams that push everything into one store end up with an agent that finds the wrong things.

![The agent connects to four stores. A key value store for sessions and a database for profiles and balances. A vector store for policies and notes and a file store for raw chat logs](../images/aad-external-memory-systems/overview.png)

*One agent with four stores. Each store holds the kind of memory it finds best.*

This lesson compares the main kinds of external memory store and what each one is good at. You will learn a simple way to choose a store for each kind of memory. You will also see the two ways an agent reaches its memory. At the end you will run the same four requests against one shared vector store and against four separate stores in Python.

---

## 1. Understanding External Memory

These words describe where agent memory is kept.

- **External memory:** Any store outside the model where the agent keeps and finds information.
- **Key value store:** Saves a value under a key and returns it by that exact key. Fast and good with expiry. Redis is common.
- **Relational database:** Tables with rows and columns that can be queried exactly. Postgres and MySQL are common.
- **Vector store:** Saves text as embeddings and returns the items closest in meaning to a query.
- **Embedding:** A list of numbers that stands for the meaning of a piece of text.
- **File store:** Cheap space for large files such as chat logs and documents. Amazon S3 is common.

> 💡 **Think of It Like This**
> 
> Think of a well run cooperative office in Kollam. Cash is kept in a locker that is checked and cleared every day. Member files sit in cabinets sorted by member number. Government circulars are kept in a binder sorted by topic so a clerk can find the one about leave rules. Old ledgers go to a storeroom at the back.
> 
> Nobody looks up a member's balance by flipping through circulars. Nobody keeps old ledgers in the cash locker.
> 
> **The cash locker is the key value store. Member cabinets play the database. A binder sorted by topic works like the vector store and the storeroom is the file store.**

---

## 2. A Real Story: The Wrong Sheeba

Kollam is the centre of India's cashew processing trade. Its factories employ thousands of workers who often have questions about wages and leave and provident fund.

### 2.1 The Setup

A cashew company with fourteen factories around Kollam runs a WhatsApp helpline agent for about 9,000 workers. A vendor sold the team a single memory layer. Worker profiles and leave balances and policies and half filled forms all went into one vector store. The agent searched it with the worker's message for every request.

### 2.2 What Went Wrong

Sheeba S works in the peeling section. She asked for her leave balance and was told four days. She had eleven. The search had matched her question to the record of Sheeba K in packing because that record also said leave balance. She then asked to continue her PF withdrawal form. The agent described a form that belonged to Sheeba K. HR manager Mini Thomas found both answers in a complaint review. The store had found the text most similar to each question. It had no idea which worker was asking.

![A helpline chat. Sheeba S asks for her leave balance and is told 4 days. She asks to continue her PF form and is told her UAN is filled and only the bank passbook copy is pending. An alert says both answers came from the records of Sheeba K in packing](../images/aad-external-memory-systems/helpline-chat.png)

*Similar text is not the same person. Both answers came from another worker's records.*

### 2.3 The Right Store for Each Memory

The team split memory across four stores and looked up every personal record by the worker's ID.

> 💡 **Step by Step**
> 
> - The phone number on the WhatsApp message is mapped to a worker ID in the database.
> - Leave balance is read from the database by that ID. Sheeba S has eleven days.
> - The half filled PF form is read from the key value store by that phone number. It expires after two days of no activity.
> - Policy questions such as maternity leave go to a vector store that holds only policies and notes.
> - Requests for an old chat go to the file store under a key built from the date and the worker ID.
> - No personal record is ever found by searching for similar text.

---

## 3. The Main Kinds of Store

Each store finds things in its own way. That is what decides what it should hold.

| Store | Finds Things By | Good For | Example in the Helpline |
|---|---|---|---|
| Key value store | Exact key | Sessions and short lived state with expiry | Half filled PF form by phone number |
| Relational database | Exact query on fields | Profiles and balances and facts | Leave days by worker ID |
| Vector store | Closeness in meaning | Policies and case notes and episodes | The maternity leave rule |
| File store | Path or key | Large raw files | The full chat of 3 Nov |
| Graph database | Links between items | Relationships such as who reports to whom | Supervisor of each section |

Many teams start with Postgres alone because it can hold tables and also vectors through the pgvector extension. That is a fine start. What matters is that personal records are found by key and only shared knowledge is found by meaning.

---

## 4. Choosing a Store for Each Memory

Ask how each memory will be found and how long it must live. The answers point to a store.

![A kind of memory is checked for whether it is found by an exact key. When it is and it is short lived it goes to key value storage and when it is lasting it goes to a database. Otherwise it is checked for whether it is found by meaning. Such memory goes to a vector store while large files go to a file store](../images/aad-external-memory-systems/choose.png)

*Exact keys go to key value storage or a database. Search by meaning goes to a vector store. Large files go to a file store.*

- **Sessions and short-term memory:** Key value store with expiry.
- **Profiles and balances and semantic facts:** Database tables keyed by user ID.
- **Episodes and case notes:** A database for the fields plus a vector store for search by meaning.
- **Shared knowledge such as policies:** Vector store.
- **Raw logs and documents:** File store with a link saved in the database.

Sometimes you do need search by meaning over notes that belong to one person. A worker may ask what happened with my PF claim and the answer sits in their case notes. The fix is a metadata filter. Every note is saved with the worker ID and every search passes that ID as a hard filter. Vector stores such as Chroma and Qdrant and Postgres with pgvector all support this. The example below uses Chroma with tiny hand made embeddings so it runs offline.

```python
import chromadb

client = chromadb.EphemeralClient()
notes = client.get_or_create_collection("case_notes", embedding_function=None)

notes.add(
    ids=["n1", "n2", "n3"],
    documents=[
        "Asked about PF withdrawal and was told the passbook copy is pending",
        "Asked about PF withdrawal and the form was submitted on 2 Nov",
        "Asked about night shift allowance for October",
    ],
    embeddings=[[0.9, 0.1, 0.0], [0.88, 0.12, 0.0], [0.1, 0.2, 0.9]],
    metadatas=[{"worker_id": "W-3302"}, {"worker_id": "W-3317"}, {"worker_id": "W-3317"}],
)

result = notes.query(
    query_embeddings=[[0.9, 0.1, 0.0]],
    n_results=1,
    where={"worker_id": "W-3317"},
)
print(result["documents"][0][0])
```

```text
Asked about PF withdrawal and the form was submitted on 2 Nov
```

Without the `where` filter the closest note is the first one which belongs to Sheeba K. With the filter the search can only return notes of W-3317. The ID in the filter must come from the verified session just like any other personal lookup.

> **Golden Rule**
> 
> Find anything about a person by their ID. Never find a person's own record by searching for similar text.

---

## 5. How the Agent Reaches Its Memory

Memory gets into the model's context in one of two ways. Most agents use both.

| Way | How It Works | Use It For |
|---|---|---|
| Loaded before the call | Code reads memory and adds it to the context before the model runs | Things every turn needs such as the profile and session |
| Memory tools | The model calls tools such as search_policy when it decides it needs them | Things only some turns need such as an old chat or a policy |

Identity must never come from the model. A memory tool takes the worker ID from the verified session and not from the model's arguments. If the model could pass any ID it could be talked into reading another worker's data. **Memory Isolation Between Users** covers this in depth.

> **Golden Rule**
> 
> Memory tools must take the user's identity from the session. The model chooses what to look up but never whose data it reads.

---

## 6. Compare Store Designs in Python

This example runs four requests from Sheeba S against one shared vector store and then against four separate stores. It uses a real SQLite database and a simple word count embedding.

### 6.1 The Full Code

```python
import math
import re
import sqlite3
from collections import Counter

WORKERS = [
    ("W-3302", "9847011102", "Sheeba K", "packing", 4),
    ("W-3317", "9847011177", "Sheeba S", "peeling", 11),
    ("W-3341", "9847011341", "Anitha R", "grading", 7),
]
POLICIES = [
    "Maternity leave is 26 weeks with full wages for workers with 80 days of service in the last year",
    "Leave balance is shown on the monthly wage slip and resets every April",
    "PF withdrawal needs the worker's UAN and bank passbook and takes about 20 days",
]
CHAT_LOGS = {"log-2025-11-03-W3317": "Full chat of 3 Nov with 42 messages about a PF withdrawal form"}


def vec(text):
    return Counter(re.findall(r"[a-z0-9-]+", text.lower()))


def cosine(a, b):
    dot = sum(a[k] * b[k] for k in a)
    return dot / (math.sqrt(sum(v * v for v in a.values())) * math.sqrt(sum(v * v for v in b.values())) or 1)


class VectorStore:
    def __init__(self):
        self.items = []

    def add(self, text, data=None):
        self.items.append((vec(text), text, data))

    def search(self, query, k=1):
        q = vec(query)
        ranked = sorted(self.items, key=lambda it: cosine(q, it[0]), reverse=True)
        return [(round(cosine(q, v), 2), text, data) for v, text, data in ranked[:k]]


class KeyValueStore:
    def __init__(self):
        self.data = {}

    def put(self, key, value, ttl_min):
        self.data[key] = (value, ttl_min)

    def get(self, key):
        return self.data.get(key, (None, 0))[0]


db = sqlite3.connect(":memory:")
db.execute("create table workers (id text primary key, phone text unique, name text, section text, leave_days int)")
db.executemany("insert into workers values (?, ?, ?, ?, ?)", WORKERS)

one_store = VectorStore()
for wid, phone, name, section, days in WORKERS:
    one_store.add(f"{name} works in {section} and has {days} days leave balance left", {"id": wid, "leave": days})
for text in POLICIES:
    one_store.add(text)
one_store.add("Session for a PF withdrawal form with UAN filled and bank passbook pending", {"session": "W-3302"})

policy_store = VectorStore()
for text in POLICIES:
    policy_store.add(text)
sessions = KeyValueStore()
sessions.put("9847011177", {"form": "PF withdrawal", "uan": "filled", "passbook": "pending"}, ttl_min=2880)

REQUESTS = [
    ("9847011177", "What is my leave balance?", "leave"),
    ("9847011177", "How long is maternity leave?", "policy"),
    ("9847011177", "Continue my PF form", "session"),
    ("9847011177", "Send me the full chat from 3 Nov", "log"),
]

print("Design A: one vector store for everything")
for phone, text, kind in REQUESTS:
    results = one_store.search(text, k=3)
    score, found, data = results[0]
    print(f"  {text:<36} -> best match {score}: {found[:52]}")
    if kind == "leave":
        rank, (score, found, data) = next((i, r) for i, r in enumerate(results, 1) if r[2] and "leave" in r[2])
        print(f"  {'':<36}    first worker record at rank {rank} is {found.split(' works')[0]} with {data['leave']} days")
    if data and "session" in data:
        print(f"  {'':<36}    that session belongs to {data['session']} and the caller is W-3317")
print()
print("Design B: the right store for each kind of memory")
for phone, text, kind in REQUESTS:
    if kind == "leave":
        name, days = db.execute("select name, leave_days from workers where phone = ?", (phone,)).fetchone()
        answer = f"SQL by phone: {name} has {days} days"
    elif kind == "policy":
        score, found, _ = policy_store.search(text)[0]
        answer = f"vector search {score}: {found[:48]}"
    elif kind == "session":
        answer = f"key value by phone: {sessions.get(phone)}"
    else:
        wid = db.execute("select id from workers where phone = ?", (phone,)).fetchone()[0]
        key = f"log-2025-11-03-{wid.replace('-', '')}"
        answer = f"file store key {key}: {CHAT_LOGS[key][:40]}"
    print(f"  {text:<36} -> {answer}")
```

### 6.2 What You Will See

Save the file as `memory_stores.py` and run `python memory_stores.py`.

```text
Design A: one vector store for everything
  What is my leave balance?            -> best match 0.37: Leave balance is shown on the monthly wage slip and 
                                          first worker record at rank 2 is Sheeba K with 4 days
  How long is maternity leave?         -> best match 0.29: Maternity leave is 26 weeks with full wages for work
  Continue my PF form                  -> best match 0.28: Session for a PF withdrawal form with UAN filled and
                                          that session belongs to W-3302 and the caller is W-3317
  Send me the full chat from 3 Nov     -> best match 0.15: Maternity leave is 26 weeks with full wages for work

Design B: the right store for each kind of memory
  What is my leave balance?            -> SQL by phone: Sheeba S has 11 days
  How long is maternity leave?         -> vector search 0.29: Maternity leave is 26 weeks with full wages for 
  Continue my PF form                  -> key value by phone: {'form': 'PF withdrawal', 'uan': 'filled', 'passbook': 'pending'}
  Send me the full chat from 3 Nov     -> file store key log-2025-11-03-W3317: Full chat of 3 Nov with 42 messages abou
```

### 6.3 How the Code Works

1. **vec and cosine.** A tiny stand in for embeddings. Words become counts and closeness is the cosine of two count lists.
2. **VectorStore.** Saves text with optional data and returns the closest items to a query.
3. **KeyValueStore.** Saves a value under a key with an expiry in minutes.
4. **db.** A real SQLite table of workers with a unique phone number.
5. **Design A.** Searches one vector store for every request and shows whose data came back.
6. **Design B.** Sends each request to the store that suits it and looks up personal data by phone number.

### 6.4 Try These Changes Yourself

1. Change the phone on the requests to Sheeba K's number and check that design B follows it.
2. Add a policy about night shift allowance and ask about it in both designs.
3. Add a session for another phone and check that design B never returns it for Sheeba S.

---

## 7. Common Mistakes

Store choices are hard to change once data piles up. These mistakes are worth avoiding early.

### 7.1 Mistakes Teams Make

- Putting personal records in a vector store and finding them by similar text.
- Keeping sessions in a database with no expiry.
- Storing large raw logs in the database next to small records.
- Letting the model pass the user ID to memory tools.
- Mixing policies and personal notes in one search index.
- Searching personal notes by meaning without a filter on the user ID.
- Choosing a store because a vendor sells it rather than because of how the data is found.

> **Golden Rule**
> 
> Choose each store by how its data will be found. The access pattern decides the store.

---

## 8. Interview Questions

These questions check whether you can pick storage for agent memory with care.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where should sessions live? | In a key value store with expiry such as Redis. |
| Why not keep profiles in a vector store? | It finds similar text and not the right person. Profiles need exact lookup by ID. |
| What is a vector store good for? | Finding policies and notes and episodes by meaning. |
| What are the two ways memory reaches the model? | Loaded by code before the call or fetched by the model through memory tools. |
| Who decides whose memory a tool reads? | The verified session. Never the model. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Different memories need different stores.
- Key value for sessions and a database for profiles and facts.
- Vector stores for search by meaning and file stores for large raw files.
- Personal records are found by ID and never by similar text.
- Memory tools take identity from the session and not from the model.

### 9.2 What Comes Next

Choosing a store is the first step. The next lesson **Memory Storage and Retrieval** covers how memories are written and how the best ones are found when the agent needs them.

