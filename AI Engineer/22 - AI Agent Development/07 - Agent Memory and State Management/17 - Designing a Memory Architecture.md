# Designing a Memory Architecture

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-a-memory-architecture

Memory is usually added to an agent one piece at a time. First a chat history and then a profile. Later a cache and a search index and a shared board for a second agent. Each piece makes sense on its own. Together they often clash. One store keeps things forever and another keys data by the wrong ID. Two agents write the same field. A memory architecture is a single plan that says what the agent remembers and where each memory lives. It also says who can see each one and how long it stays. This lesson brings every idea from the module into that one plan.

![One agent turn reads from working memory in the call and session slots in a key value store and chat and facts in a database and episodes and guides in a vector store and a shared board with the production agent](../images/aad-designing-a-memory-architecture/overview.png)

*Each kind of memory has one home. The agent reads from all of them in a single turn.*

You will design the memory for a real agent step by step. First comes a list of needs and then a kind and a store and a scope and a keep period for each memory. After that come the rules for reading and writing it and a budget for a full turn. At the end you will build a design checker in Python that catches the mistakes from the earlier lessons before they reach users.

---

## 1. Understanding a Memory Architecture

These words describe a complete memory design.

- **Memory architecture:** The plan for every memory an agent keeps with its kind and store and scope and lifetime.
- **Memory map:** A table with one row per memory. It is the heart of the design.
- **Scope:** Who a memory belongs to. One task or one user or a team of agents or everyone.
- **Write rule:** When a memory is saved and what checks it must pass.
- **Read rule:** When a memory is loaded into the context and how much of it.
- **Design check:** An automatic test that the map follows the rules of good memory design.

> 💡 **Think of It Like This**
> 
> Think of an architect in Kannur drawing the plan for a family home. Every room has a purpose and a size and a place. The kitchen sits next to the dining room. A storeroom holds things used once a year. Valuables go in a room with a lock.
> 
> The plan also says who uses each room. The guest room is cleared after guests leave. A house built room by room with no plan ends up with the storeroom where the kitchen should be.
> 
> **The house plan is the memory architecture. Each room is a store with a purpose. Who may enter is the scope. Clearing the guest room is a keep period.**

---

## 2. A Real Story: The Cooperative That Built Memory Twice

Kannur is known for handloom bedspreads and furnishings. Its weavers' cooperatives now sell online and to buyers abroad.

### 2.1 The Setup

A handloom weavers' cooperative in Kannur launched an order agent for its online customers. A second production agent plans the looms. Volunteer engineer Nikhil Nambiar added memory to the order agent piece by piece over two months.

### 2.2 What Went Wrong

Carts were saved in the main database with no expiry and old carts came back weeks later. Customer facts went into a vector store and a search for one Lakshmi returned another. The cart was keyed by phone while the chat was keyed by chat ID so the two often did not match. The order agent and the production agent both edited the loom schedule. One loom was booked twice for the same week. Each problem was fixed on its own and each fix broke another part.

![Comparison of two memory designs. Draft 1 kept carts forever in the main database and found customer facts by similar text and keyed some memory by phone and some by chat and let two agents edit the loom schedule. Draft 2 put carts in a key value store with a two day expiry and looked up facts by customer ID and keyed every personal memory by the verified customer and let only the production agent write the loom schedule](../images/aad-designing-a-memory-architecture/draft-compare.png)

*Draft 1 used good ideas in the wrong places. Draft 2 passed every design check.*

### 2.3 A Design Review

The cooperative paused new features for a week. Nikhil wrote one memory map and ran it through a set of design checks.

> 💡 **Step by Step**
> 
> - Nikhil listed every memory the agent uses. There were seven.
> - Each memory got a kind and a store and a scope and a keep period in one table.
> - An automatic check found eight problems in the first map.
> - Carts moved to key value storage with a two day expiry.
> - Customer facts moved to the database keyed by verified customer ID.
> - Only one named writer now updates the loom schedule. The order agent asks the production agent for changes.
> - Every check passed on the second map. A sample turn fit well inside the context budget.

---

## 3. List What Must Be Remembered

Start from the agent's jobs and not from the stores. For each job ask what it needs to know that is not in the current message.

![Four design steps. List what must be remembered. Pick kind and store and scope. Set keep periods and rules. Budget a turn and run the checks](../images/aad-designing-a-memory-architecture/steps.png)

*Four steps take a list of needs to a design that passes its checks.*

| Need | Example From the Cooperative | Kind |
|---|---|---|
| Track the current task | Which bedspread sizes are being compared | Working |
| Follow the chat | Make it the blue one | Conversation |
| Hold a half finished order | Cart with two bedspreads and an address | Short-term |
| Know the customer | Prefers cotton and lives in Bengaluru | Long-term semantic |
| Learn from past orders | Last order was delayed by a week | Long-term episodic |
| Know the products | Washing guide for handloom cotton | Shared knowledge |
| Work with the production agent | Which looms are free next week | Shared memory |

---

## 4. Pick Kind and Store and Scope

Each need now gets a home. The lessons in this module give a default for every kind.

| Memory | Store | Scope | Keep For |
|---|---|---|---|
| Scratchpad | Inside the call | One task | Until the task ends |
| Chat messages | Database | One customer | 90 days |
| Cart and order form | Key value store | One customer | 2 days of no activity |
| Customer facts | Database | One customer | 3 years or until deleted |
| Past orders and complaints | Vector store with owner filter | One customer | 2 years |
| Loom schedule | Database board | Order and production agents | 30 days |
| Product and care guide | Vector store | Everyone | Until replaced |

Personal memories are keyed by the verified customer ID from **Memory Isolation Between Users**. Stores follow **External Memory Systems**. Keep periods follow **Memory Pruning and Expiration**.

> **Golden Rule**
> 
> Every row in the memory map needs a store and a scope and a keep period. A memory missing any of the three is not designed yet.

The same map works when a framework holds the memory for you. Each row still needs a home and a scope and a keep period. The framework only gives you the stores.

- **Per conversation state:** In LangGraph a checkpointer saves the state of one `thread_id`. The scratchpad and recent messages and the cart can live there.
- **Cross conversation memory:** A LangGraph store such as `InMemoryStore` for tests or `PostgresStore` for real use keeps items under a namespace such as `("customers", customer_id)`. That namespace is the scope column of your map.
- **Memory services:** Tools such as Mem0 and Letta extract and store long term facts for you. Check that they key data by your verified user ID and that you can set keep periods and delete a user fully.

---

## 5. Write and Read Rules

A store alone does not make good memory. Each memory also needs clear rules for when it is written and when it is read.

| Memory | Written When | Read When |
|---|---|---|
| Cart | Each message that changes the order | Every turn of the session |
| Customer facts | Stated plainly or seen three times with a source | Turns tagged with a matching topic |
| Past orders | Each order closes with its outcome | Top two by score when the question is about orders |
| Chat summary | History passes its share | Every turn with pinned facts |
| Loom schedule | Production agent only with a version | When a delivery date is asked |

These rules come from **Long-Term Memory** and **Episodic Memory** and **Shared Memory in Multi-Agent Systems**. Writing them down in one table makes gaps easy to see.

---

## 6. Budget a Full Turn

The last design step is to check that a real turn fits. Take a busy turn and add up every part that the read rules load.

- **Always loaded:** System rules and the cart and tagged customer facts and the question.
- **Loaded when needed:** Past orders and guide sections and the loom schedule.
- **Filled last:** Recent messages up to their share.
- **Kept free:** The reply reserve from **Context Window Management**.

In the code below a busy turn uses about 5,600 tokens of a 14,000 token input budget. That leaves room for longer chats and larger guide sections.

---

## 7. Check the Design

Good intentions fade as features are added. Turn the rules of this module into checks that run on the memory map every time it changes.

- **Isolation:** Every personal memory is keyed by the verified user ID.
- **Lifetime:** Every memory except shared knowledge has a keep period.
- **Right store:** Session memory sits in a store with expiry. Exact facts are looked up by ID.
- **Shared safety:** Every shared field has named writers.
- **Behaviour tests:** Two user tests and restart tests and deletion tests and long chat tests all pass.

> **Golden Rule**
> 
> Run design checks on the memory map in every release. A map that passed once can break the day a new memory is added.

---

## 8. Build a Design Checker in Python

This example checks two drafts of the cooperative's memory map. It then adds up the context for one busy turn of the second draft.

### 8.1 The Full Code

```python
DRAFT_1 = [
    {"name": "scratchpad", "kind": "working", "store": "in the call", "scope": "task", "keep_days": 0},
    {"name": "chat messages", "kind": "conversation", "store": "database", "scope": "user", "key": "chat_id", "keep_days": 90},
    {"name": "cart and order form", "kind": "short term", "store": "database", "scope": "user", "key": "phone", "keep_days": None},
    {"name": "customer facts", "kind": "semantic", "store": "vector store", "scope": "user", "keep_days": None},
    {"name": "past orders and complaints", "kind": "episodic", "store": "vector store", "scope": "user", "key": "customer_id", "keep_days": 730},
    {"name": "loom schedule", "kind": "shared", "store": "database", "scope": "shared", "keep_days": 30},
    {"name": "product and care guide", "kind": "knowledge", "store": "vector store", "scope": "global"},
]

DRAFT_2 = [
    {"name": "scratchpad", "kind": "working", "store": "in the call", "scope": "task", "keep_days": 0},
    {"name": "chat messages", "kind": "conversation", "store": "database", "scope": "user", "key": "customer_id", "keep_days": 90},
    {"name": "cart and order form", "kind": "short term", "store": "key value store", "scope": "user", "key": "customer_id", "keep_days": 2},
    {"name": "customer facts", "kind": "semantic", "store": "database", "scope": "user", "key": "customer_id", "keep_days": 1095},
    {"name": "past orders and complaints", "kind": "episodic", "store": "vector store", "scope": "user", "key": "customer_id", "keep_days": 730},
    {"name": "loom schedule", "kind": "shared", "store": "database", "scope": "shared", "writers": ["production agent"], "keep_days": 30},
    {"name": "product and care guide", "kind": "knowledge", "store": "vector store", "scope": "global"},
]


def check(design):
    problems = []
    for m in design:
        if m["scope"] == "user" and m.get("key") != "customer_id":
            problems.append(f"{m['name']}: personal memory must be keyed by the verified customer_id")
        if m["scope"] != "global" and m.get("keep_days") is None:
            problems.append(f"{m['name']}: no keep period")
        if m["kind"] == "short term" and m["store"] != "key value store":
            problems.append(f"{m['name']}: session memory belongs in a key value store with expiry")
        if m["kind"] == "semantic" and m["store"] == "vector store":
            problems.append(f"{m['name']}: exact facts need lookup by ID in a database")
        if m["scope"] == "shared" and not m.get("writers"):
            problems.append(f"{m['name']}: shared memory needs named writers")
    return problems


for name, design in (("Draft 1", DRAFT_1), ("Draft 2", DRAFT_2)):
    found = check(design)
    print(f"{name}: {len(found)} problems")
    for line in found:
        print(f"  {line}")
    print()

LIMIT, RESERVE = 16000, 2000
TURN = [
    ("system rules", 900, "always"),
    ("customer facts tagged for orders", 120, "always"),
    ("cart from the session", 80, "always"),
    ("top 2 past orders by score", 300, "if found"),
    ("care guide section for bedspreads", 400, "if asked"),
    ("loom schedule for next week", 150, "if delivery date asked"),
    ("last 12 messages", 3600, "up to a 4000 token share"),
    ("customer question", 60, "always"),
]
print(f"One turn in Draft 2 with a {LIMIT} token window and {RESERVE} kept for the reply")
used = 0
for part, tokens, rule in TURN:
    used += tokens
    print(f"  {part:<38} {tokens:>5} tokens  {rule}")
print(f"  total input {used} tokens  within the {LIMIT - RESERVE} token input budget: {'yes' if used <= LIMIT - RESERVE else 'no'}")
```

### 8.2 What You Will See

Save the file as `memory_design.py` and run `python memory_design.py`.

```text
Draft 1: 8 problems
  chat messages: personal memory must be keyed by the verified customer_id
  cart and order form: personal memory must be keyed by the verified customer_id
  cart and order form: no keep period
  cart and order form: session memory belongs in a key value store with expiry
  customer facts: personal memory must be keyed by the verified customer_id
  customer facts: no keep period
  customer facts: exact facts need lookup by ID in a database
  loom schedule: shared memory needs named writers

Draft 2: 0 problems

One turn in Draft 2 with a 16000 token window and 2000 kept for the reply
  system rules                             900 tokens  always
  customer facts tagged for orders         120 tokens  always
  cart from the session                     80 tokens  always
  top 2 past orders by score               300 tokens  if found
  care guide section for bedspreads        400 tokens  if asked
  loom schedule for next week              150 tokens  if delivery date asked
  last 12 messages                        3600 tokens  up to a 4000 token share
  customer question                         60 tokens  always
  total input 5610 tokens  within the 14000 token input budget: yes
```

### 8.3 How the Code Works

1. **DRAFT_1 and DRAFT_2.** Two memory maps with one row per memory.
2. **check.** Applies five rules from this module and returns every problem it finds.
3. **TURN.** Every part loaded in one busy turn with its token count and its read rule.
4. **The last loop.** Adds up the turn and checks it against the input budget.

### 8.4 Try These Changes Yourself

1. Add a delivery address memory to the second draft with no keep period and see the check catch it.
2. Add a rule that every vector store holding personal memory must say it filters by owner.
3. Raise the recent messages to 12,000 tokens and see the budget check fail.

---

## 9. Common Mistakes

Memory designs fail in the same ways that single memories fail. They just fail in many places at once.

### 9.1 Mistakes Teams Make

- Adding memory one feature at a time with no single map.
- Choosing the store before knowing how the memory will be found.
- Mixing keys such as phone and chat ID across stores.
- Leaving keep periods blank to decide later.
- Letting a second agent write shared fields with no owner.
- Never adding up a full turn until the context overflows in production.

> **Golden Rule**
> 
> Keep the memory map in the code next to the agent. A design that lives only in a document drifts away from what the agent really does.

---

## 10. Interview Questions

These questions check whether you can design memory for a complete agent.

### 10.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a memory architecture? | One plan for every memory an agent keeps with its kind and store and scope and lifetime. |
| Where do you start the design? | From the agent's jobs and what each job must know beyond the current message. |
| What must every memory map row have? | A store and a scope and a keep period plus write and read rules. |
| How do you know a turn fits? | Add up every part the read rules load and compare it with the input budget. |
| How do you keep the design correct over time? | Run automatic design checks on the map whenever it changes. |

---

## 11. Quick Revision

You have finished **Agent Memory and State Management**. Here is this lesson in short followed by all of its lessons on one page.

### 11.1 Points to Remember From This Lesson

- Design memory as one map and not one feature at a time.
- Start from what each job of the agent needs to know.
- Give every memory a kind and a store and a scope and a keep period.
- Write down when each memory is written and when it is read.
- Budget a busy turn and run design checks on each release.

### 11.2 Agent Memory and State Management on One Page

| Lesson | Key Idea |
|---|---|
| Why AI Agents Need Memory | The model keeps nothing between calls so your code builds all memory |
| Working Memory | A small scratchpad of goal and done steps and exact facts for one task |
| Conversation Memory | Recent messages plus pinned rules sent on each turn |
| Short-Term Memory | Named session slots with expiry that release their holds |
| Long-Term Memory | Stated facts and repeated habits kept for months with a source |
| Episodic Memory | Past cases with what worked and what failed recalled by score |
| Semantic Memory | General facts built from many episodes with support and history |
| External Memory Systems | Each store type for the way its data is found |
| Memory Storage and Retrieval | Tag and merge on write then filter and rank on read |
| Persistent Agent State | Checkpoints after each step and idempotency keys for safe resume |
| Context Window Management | A token budget with a reply reserve and the question placed last |
| Conversation Summarization | Figures copied exactly with message IDs while only the gist is rewritten |
| Memory Pruning and Expiration | Keep periods per memory type and deletion that follows lineage |
| Handling Stale Information | A seen time and a freshness window on every fact plus alerts |
| Memory Isolation Between Users | Identity from the session and every key scoped to one user |
| Shared Memory in Multi-Agent Systems | Named writers with versions and change alerts and a log |
| Designing a Memory Architecture | One memory map checked automatically in every release |

### 11.3 What Comes Next

Next comes **Agent Frameworks**. It starts with **Introduction to Agent Frameworks** where you will see what popular frameworks do for you and how they map onto the loop and tools and memory you have built by hand.

