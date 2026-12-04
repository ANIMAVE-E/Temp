# Long-Term Memory

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-long-term-memory

A good local shop knows its regular customers. It knows which family wants gingelly oil and which one buys 25 kg of rice at the start of every month. It knows whose father cannot have sugar. Customers do not repeat these things on every visit and they would be annoyed if they had to. An agent that serves the same people for months needs the same kind of memory. Long-term memory is what an agent keeps about a user after every chat and session has ended.

![Chats and orders give candidate facts. Each is checked for whether it was stated or repeated. If yes it goes to the long term store with its source and if no it is not saved. A new task pulls only the related memories and passes them to the model](../images/aad-long-term-memory/overview.png)

*Only stated or repeated facts are saved. Each task reads only the memories that relate to it.*

This lesson explains what deserves a place in long-term memory and what does not. You will learn a simple gate for writing memories and why every memory needs a source. You will also learn how to pick the memories that matter for the task in hand. At the end you will compare an eager memory writer with a careful one in Python.

---

## 1. Understanding Long-Term Memory

These words describe what an agent keeps about a user over months.

- **Long-term memory:** What the agent knows about a person after the chat and session end. They are read again in future chats.
- **Profile:** The set of long-term memories for one user. It grows slowly over time.
- **Stated fact:** Something the user said plainly. My father is diabetic is a stated fact.
- **Pattern:** A habit seen in many orders or chats. Rice every month is a pattern.
- **One off event:** Something that happened once for a special reason. A gift for a neighbour is one.
- **Source:** Where a memory came from and when. Chat on 4 Feb or orders from April to October.

> 💡 **Think of It Like This**
> 
> Think of an old jeweller in Thanjavur who has served the same families for thirty years. He keeps a ledger with a page for each family. The daughter's ring size is there and so is the family's wish for 22 carat gold. He writes these down because the family told him so.
> 
> Once the family bought a silver plate as a gift for a friend's housewarming. The jeweller did not write that they like silver. He knew it was a gift and nothing more.
> 
> **The ledger is long-term memory. What the family told him are stated facts. Their yearly visit before Deepavali is a pattern. The silver gift is a one off event that never goes into the ledger.**

---

## 2. A Real Story: The Plum Cake for Deepavali

Grocery delivery in smaller cities depends on regular households who order every week. Getting their habits right is the whole business.

### 2.1 The Setup

A grocery delivery service in Thanjavur runs a WhatsApp agent for about 3,000 households. Lakshmi Narayanan orders for her family almost every day. In February she told the agent that her father is diabetic and cannot have sugar sweets. The first version of the agent saved nothing and asked her the same things again and again. The team then turned on memory and let the model save whatever it learned from each chat.

### 2.2 What Went Wrong

In August Lakshmi sent a birthday cake to a neighbour's child. The agent saved that the family loves cakes. In October full cream milk was out of stock for a day and toned milk went as a substitute. The agent saved that she prefers toned milk. For the next two weeks her daily order came with toned milk. Before Deepavali the agent suggested a plum cake as the first sweet for the family. Lakshmi asked why it thought they liked cakes. Nobody could tell her because the memory had no source.

![Comparison of two memory writers. Store every guess turned one cake for a neighbour into loves cakes and one milk substitute into prefers toned milk and suggested plum cake to a family with a diabetic father and kept no sources. Store with care never saved one off events and saved habits only after three repeats and kept each source and read only memories related to the task](../images/aad-long-term-memory/memory-compare.png)

*Both agents remembered. Only the careful one kept memories that held up.*

### 2.3 A Careful Writer

The team put a gate in front of long-term memory. Only stated facts and habits seen at least three times get through. Every memory carries its source.

> 💡 **Step by Step**
> 
> - After each chat a small model call pulls out candidate facts and says how each was learned.
> - The diabetic father and the gingelly oil were stated plainly so they are saved with the chat date.
> - Ponni rice every month and full cream milk every day are habits seen many times. They are saved.
> - The cake and the toned milk are one off events. They are dropped.
> - Curd on Sundays has been seen only twice. It waits until it shows up a third time.
> - For the Deepavali task the agent loads just the sweets and delivery memories.
> - It suggests Mysore pak and adhirasam with sugar free kaju katli for her father.

---

## 3. What Belongs in Long-Term Memory

A memory earns its place when it will still be true and useful months from now.

| Kind | Example | Keep It? | Why |
|---|---|---|---|
| Stated preference | Only cold pressed gingelly oil | Yes | The user said it plainly |
| Health or safety fact | Father is diabetic | Yes | Getting it wrong can cause harm |
| Steady habit | Ponni rice 25 kg every month | Yes after repeats | Seen often enough to trust |
| One off event | A cake sent to a neighbour | No | It says nothing about the family |
| Substitute or mistake | Toned milk sent when stock ran out | No | The user did not choose it |
| Fact about the world | Today's price of rice | No | Fetch it fresh each time |

Health and safety facts deserve extra care. Save them when stated and show them in every related task. Never let a guess override them.

---

## 4. Writing Memories Carefully

Most long-term memory bugs come from the write side. A bad memory keeps causing harm until someone finds and deletes it.

![A candidate fact is checked for whether the user said it plainly. When it was it is saved with source and date. Otherwise it is checked for whether it is a habit seen three times or more and saved if so. Failing that it is checked for whether it is worth asking the user and either the user is asked before saving or the fact is dropped](../images/aad-long-term-memory/write-gate.png)

*Stated facts and steady habits are saved. Anything else is dropped or confirmed with the user first.*

- **Stated beats inferred:** What the user said plainly is far more reliable than what the model guessed.
- **Patterns need repeats:** One order is an event. Three or more in a row start to form a habit.
- **Ask when unsure:** A short question such as should I remember that you prefer toned milk settles it.
- **Keep the source:** Store where and when each memory was learned so anyone can check it.
- **Newer stated facts win:** If the user says they now use groundnut oil the old oil memory is replaced.

> **Golden Rule**
> 
> Save only what the user stated or what they did again and again. A single event is never a preference.

---

## 5. Reading the Right Memories

A profile can hold hundreds of memories after a year. Sending all of them with every task wastes space and confuses the model.

| Task | Memories Read |
|---|---|
| Suggest Deepavali sweets | Diabetic father and sweets the family buys and delivery time |
| Tomorrow's milk order | Daily milk habit and delivery time |
| Monthly rice order | Rice habit and delivery time |
| Complaint about a late order | Delivery time and past complaints |

Each memory is tagged with a topic when it is saved. Each task lists the topics it needs. In the code below the eager agent read ten memories for the milk order and picked the wrong milk. The careful agent read two. **Memory Storage and Retrieval** covers search by meaning for profiles too large to tag by hand.

Agent frameworks give you a store for this so you do not build it from scratch. In LangGraph a store keeps memories as JSON values under a namespace such as one per user. You can filter them by a field like topic and delete one when the user asks. The in memory store below is for learning. In production you would use a database backed store such as the Postgres one.

```python
from langgraph.store.memory import InMemoryStore

store = InMemoryStore()
user = ("memories", "lakshmi")

store.put(user, "father-diabetic", {"fact": "Father is diabetic so no sugar sweets for him", "topic": "sweets", "source": "chat 4 Feb"})
store.put(user, "milk-habit", {"fact": "Buys full cream milk 1 litre daily", "topic": "milk", "source": "orders Sep to Oct"})
store.put(user, "delivery-time", {"fact": "Wants delivery after 6 PM on weekdays", "topic": "delivery", "source": "chat 2 Jun"})

for item in store.search(user, filter={"topic": "milk"}):
    print(item.key, "->", item.value["fact"], "| from", item.value["source"])

store.delete(user, "milk-habit")
print(len(store.search(user)), "memories left after the user asked to forget one")
```

```text
milk-habit -> Buys full cream milk 1 litre daily | from orders Sep to Oct
2 memories left after the user asked to forget one
```

The namespace `("memories", "lakshmi")` keeps one household's memories apart from every other household. The source travels inside each value so the agent can always say where a memory came from.

> **Golden Rule**
> 
> Read only the memories that relate to the current task. More memories in the context means more ways to get it wrong.

---

## 6. Letting Users See and Change It

Long-term memory is personal data about a real person. Users should be able to see it and fix it.

- **Show:** A message such as what do you remember about me lists every memory with its source.
- **Correct:** The user can say that is wrong and the memory is replaced at once.
- **Delete:** The user can ask for one memory or all of them to be removed.
- **Explain:** When a reply uses a memory the agent can say why it believed it.

Indian law also gives people rights over their personal data. The Digital Personal Data Protection Act 2023 lets a person ask for their data to be corrected or erased. Consumer products already work this way. ChatGPT for example lets users view and delete the memories it has saved about them. Memory that has a source and a clear owner is far easier to correct or erase.

---

## 7. Build a Careful Memory Writer in Python

This example takes ten candidate facts about Lakshmi's household and writes them two ways. It then runs two tasks against each memory.

### 7.1 The Full Code

```python
CANDIDATES = [
    ("Father is diabetic so no sugar sweets for him", "sweets", "stated", 1, "chat 4 Feb"),
    ("Cooks only with cold pressed gingelly oil", "oil", "stated", 1, "chat 9 Mar"),
    ("Buys Ponni rice 25 kg each month", "rice", "pattern", 7, "orders Apr to Oct"),
    ("Wants delivery after 6 PM on weekdays", "delivery", "stated", 1, "chat 2 Jun"),
    ("Loves cakes", "sweets", "one_off", 1, "birthday cake sent to a neighbour 18 Aug"),
    ("Prefers toned milk", "milk", "one_off", 1, "substitute when full cream was out 3 Oct"),
    ("Buys jasmine flowers every Friday", "flowers", "pattern", 4, "orders Sep to Oct"),
    ("Likes Mysore pak", "sweets", "pattern", 3, "orders Jan and Apr and Aug"),
    ("Buys full cream milk 1 litre daily", "milk", "pattern", 40, "orders Sep to Oct"),
    ("Orders curd on Sundays", "curd", "pattern", 2, "orders 6 and 13 Oct"),
]
MIN_REPEATS = 3
TASKS = {"Deepavali sweets": {"sweets", "delivery"}, "Tomorrow's milk": {"milk", "delivery"}}


def eager_write(candidates):
    return [{"fact": f, "topic": t, "source": None} for f, t, _, _, _ in candidates]


def careful_write(candidates):
    kept, skipped = [], []
    for fact, topic, how, seen, source in candidates:
        if how == "stated" or (how == "pattern" and seen >= MIN_REPEATS):
            kept.append({"fact": fact, "topic": topic, "source": source})
        else:
            reason = "one off event" if how == "one_off" else f"seen only {seen} times"
            skipped.append((fact, reason))
    return kept, skipped


def eager_read(memory, task):
    return memory


def careful_read(memory, task):
    return [m for m in memory if m["topic"] in TASKS[task]]


def suggest_sweets(facts):
    text = " ".join(m["fact"] for m in facts)
    picks = []
    if "Loves cakes" in text:
        picks.append("plum cake")
    if "Mysore pak" in text:
        picks.append("Mysore pak")
    picks.append("adhirasam")
    if "diabetic" in text:
        picks.append("sugar free kaju katli for father")
    return picks


def milk_order(facts):
    milk = [m["fact"] for m in facts if "milk" in m["fact"]]
    return milk[0] if milk else "ask the customer"


for name, write, read in (("Store every guess", lambda c: (eager_write(c), []), eager_read), ("Store with care", careful_write, careful_read)):
    memory, skipped = write(CANDIDATES)
    print(name)
    print(f"  stored {len(memory)} memories")
    for fact, reason in skipped:
        print(f"    skipped: {fact} ({reason})")
    for task in TASKS:
        facts = read(memory, task)
        words = sum(len(m["fact"].split()) for m in facts)
        if task == "Deepavali sweets":
            result = ", ".join(suggest_sweets(facts))
        else:
            result = milk_order(facts)
        print(f"  {task}: read {len(facts)} memories ({words} words) -> {result}")
    why = next((m for m in memory if "cakes" in m["fact"]), None)
    if why:
        print(f"  Customer asks why we think she loves cakes. Source on record: {why['source']}")
    print()

kept, _ = careful_write(CANDIDATES)
print("What do you remember about me?")
for m in kept:
    print(f"  {m['fact']}  (from {m['source']})")
```

### 7.2 What You Will See

Save the file as `long_term_memory.py` and run `python long_term_memory.py`.

```text
Store every guess
  stored 10 memories
  Deepavali sweets: read 10 memories (54 words) -> plum cake, Mysore pak, adhirasam, sugar free kaju katli for father
  Tomorrow's milk: read 10 memories (54 words) -> Prefers toned milk
  Customer asks why we think she loves cakes. Source on record: None

Store with care
  stored 7 memories
    skipped: Loves cakes (one off event)
    skipped: Prefers toned milk (one off event)
    skipped: Orders curd on Sundays (seen only 2 times)
  Deepavali sweets: read 3 memories (19 words) -> Mysore pak, adhirasam, sugar free kaju katli for father
  Tomorrow's milk: read 2 memories (14 words) -> Buys full cream milk 1 litre daily

What do you remember about me?
  Father is diabetic so no sugar sweets for him  (from chat 4 Feb)
  Cooks only with cold pressed gingelly oil  (from chat 9 Mar)
  Buys Ponni rice 25 kg each month  (from orders Apr to Oct)
  Wants delivery after 6 PM on weekdays  (from chat 2 Jun)
  Buys jasmine flowers every Friday  (from orders Sep to Oct)
  Likes Mysore pak  (from orders Jan and Apr and Aug)
  Buys full cream milk 1 litre daily  (from orders Sep to Oct)
```

### 7.3 How the Code Works

1. **CANDIDATES.** Facts pulled out of past chats and orders. Each says how it was learned and how often it was seen and where it came from.
2. **eager_write.** Saves every candidate with no source.
3. **careful_write.** Saves stated facts and patterns seen at least `MIN_REPEATS` times. It drops one off events and keeps the source.
4. **eager_read and careful_read.** The first sends every memory. The second sends only memories whose topic the task needs.
5. **suggest_sweets and milk_order.** Stand in for the model. They act on whatever memories they are given.

### 7.4 Try These Changes Yourself

1. Set `MIN_REPEATS` to 2 and see which pattern now gets saved.
2. Change the toned milk candidate to a stated fact and see the milk order change for both agents.
3. Add a stated fact that the family has moved to groundnut oil and make the careful writer replace the old oil memory.

---

## 8. Common Mistakes

Long-term memory mistakes last for months. They are worth avoiding from the start.

### 8.1 Mistakes Teams Make

- Letting the model save every guess it makes.
- Turning one event or one substitute into a lasting preference.
- Saving memories without a source or a date.
- Sending the whole profile with every task.
- Keeping prices and stock in memory instead of fetching them.
- Giving users no way to see or fix what the agent remembers.
- Saving text from web pages or documents the agent read as if the user had said it. A hidden instruction in such text can plant a false memory that misleads every future chat.

> **Golden Rule**
> 
> Every memory must be able to answer where it came from. A memory with no source cannot be trusted or fixed.

---

## 9. Interview Questions

These questions test whether you can design memory that stays correct over months.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is long-term memory in an agent? | Facts on a person that last across chats and sessions for months. |
| What should be saved? | Stated facts and habits seen many times. Not one off events or guesses. |
| Why store a source with each memory? | So people can check it and the user can see why the agent believes it. |
| Why not read the whole profile every time? | It wastes space and gives the model more ways to use the wrong memory. |
| What rights do users have over it? | To see and correct and delete it. Indian law backs this for personal data. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Long-term memory keeps facts about a user across every chat.
- Save stated facts and repeated habits. Drop one off events.
- Every memory carries its source and date.
- Load just the memories tagged for the current task.
- Users can see and correct and delete what is remembered.

### 10.2 What Comes Next

Long-term memory has two very different kinds inside it. The next lesson **Episodic Memory** looks at memories of what happened and when.

