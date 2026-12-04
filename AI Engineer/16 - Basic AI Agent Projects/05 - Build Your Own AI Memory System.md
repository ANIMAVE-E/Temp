# Build Your Own AI Memory System

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-ai-memory-system

Close a chat with an AI assistant open a new one and it treats you like a stranger. Every fact you mentioned last week your name your preferences the project you were working on is gone. The new conversation starts from zero.

The problem shows up inside a single conversation too. Once a chat gets long enough older messages fall out of the context window the model actually sees so even things said an hour ago can quietly stop mattering.

This project builds a small memory system that fixes both problems. A short-term buffer holds the current conversation. A long-term store holds facts worth keeping and those facts can be retrieved by relevance in any future conversation not just this one.

By the end you will have a working AgentMemory class that stores facts extracts them automatically from raw messages persists them to disk and retrieves the ones relevant to a new query. Every code sample below is real and has been run.

![A new message goes into a short-term buffer and if it is worth saving long term it moves into a long-term store. A later query retrieves from that store by relevance and the response uses the recalled context](images/build-your-own-ai-memory-system/1786046137411-367870122.png)

*What this project builds: a short-term buffer and a long-term store working together.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A user tells a support chatbot they are allergic to peanuts while asking for a recipe substitution. The bot answers correctly right there in that one conversation.
> 
> A week later the same user opens a brand new chat and asks for a snack recommendation. The bot starting from zero suggests a peanut butter granola bar.
> 
> Nothing broke inside either conversation. The system simply had no way to carry a fact from one session into the next.

This is not a rare edge case. Any assistant used across more than one sitting runs into it: a returning customer a developer picking up a project from yesterday a student continuing a tutoring session.

A memory system closes the gap by treating some facts as durable. The peanut allergy gets saved once as a fact and it shows up again automatically whenever it is relevant no matter how many separate conversations happen in between.

The rest of this topic builds exactly that: a place to store facts a way to decide which ones are worth storing and a way to find the right ones again later.

---

## 2. Core Concepts

A memory system for an agent is really just two things working together: somewhere to hold what is happening right now and somewhere to hold what should still matter later.

The short-term side is a buffer of recent turns. It is fast simple and gets wiped clean the moment a new conversation begins.

The long-term side is a persisted store of individual facts not full transcripts. It survives process restarts and new sessions because it lives outside the conversation itself.

Getting facts into long-term memory takes a decision step. Not every message is worth remembering so something has to separate a durable fact like a name or a preference from a throwaway remark like a greeting.

Getting facts back out takes a retrieval step. A new query should only pull in the handful of stored facts that are actually relevant to it not the entire history of everything the user has ever said.

- Short-term vs long-term memory: a fixed-size buffer for the current conversation plus a persisted store of facts that survives into every future session.
- Relevance retrieval: given a new query finding which saved facts actually apply to it instead of returning the entire store.
- Memory decay and eviction: letting older or less-used facts score lower over time so stale facts stop crowding out useful ones.
- Summarization: compressing a block of old short-term turns into a smaller long-term note instead of discarding it outright.
- Embedding-based recall: representing facts and queries as vectors so retrieval works even when the wording does not match exactly.
- Session vs persistent scope: knowing which data can safely disappear when a conversation ends and which data has to survive a restart.

### 2.1 Short-term vs long-term memory

![Turns move through the short-term buffer and the oldest one gets evicted once the buffer is full. A fact extracted from an early turn is saved separately to the long-term store](images/build-your-own-ai-memory-system/1786046139628-240299366.png)

*The buffer forgets on a schedule. The long-term store does not.*

### 2.2 Relevance-based retrieval

![A new query is scored against every saved fact and the top matches are injected into the prompt](images/build-your-own-ai-memory-system/1786046141225-363873034.png)

*Retrieval only surfaces the facts that actually match the current query.*

```python
from collections import deque


def main():
    buffer = deque(maxlen=3)
    turns = ["Hi, I am Sam", "I like hiking", "My favorite color is blue", "What's the weather today?"]
    for turn in turns:
        buffer.append(turn)
        print("Added:", turn, "| buffer size:", len(buffer))
    print("Final buffer contents:", list(buffer))


if __name__ == "__main__":
    main()

# Output:
# Added: Hi, I am Sam | buffer size: 1
# Added: I like hiking | buffer size: 2
# Added: My favorite color is blue | buffer size: 3
# Added: What's the weather today? | buffer size: 3
# Final buffer contents: ['I like hiking', 'My favorite color is blue', "What's the weather today?"]

```

---

## 3. How It Works

### 3.1 Storing and retrieving step by step

> 💡 **Step-by-step workflow**
> 
> - A new message arrives and gets added to the short-term buffer.
> - Check whether the message contains something worth remembering long term.
> - If it does extract the fact and save it to the long-term store.
> - If not it stays only in the short-term buffer and eventually ages out.
> - In any future conversation retrieve the long-term facts relevant to what is being asked.

![A new message is added to the short-term buffer then checked for whether it is worth remembering long term. If yes it is saved to the long-term store that the next conversation can retrieve from](images/build-your-own-ai-memory-system/1786046142902-19148754.png)

*Most messages only ever live in the short-term buffer. Only a few become long-term facts.*

### 3.2 Relevance-based retrieval in practice

Retrieval starts with a query whatever the user just asked or said. That query gets compared against every fact in the long-term store to find which ones are actually related.

A simple version scores relevance by counting overlapping words between the query and each fact. It is crude but it works well for exact or near-exact matches and it needs nothing beyond the standard library.

A production version replaces word overlap with embeddings and cosine similarity so a query about food allergies still matches a fact stored as allergic to peanuts even though the wording differs.

```python
def recall(query, facts, top_k=1):
    query_words = set(query.lower().split())
    scored = []
    for fact in facts:
        fact_words = set(fact.lower().split())
        overlap = len(query_words & fact_words)
        if overlap > 0:
            scored.append((overlap, fact))
    scored.sort(key=lambda x: x[0], reverse=True)
    return [text for _, text in scored[:top_k]]


def main():
    facts = ["Allergic to peanuts", "Prefers Python over Java", "Lives in Austin Texas"]
    result = recall("Is this person allergic to peanuts", facts, top_k=1)
    print("Query: Is this person allergic to peanuts")
    print("Recalled:", result)

    result2 = recall("What city do they live in", facts, top_k=1)
    print("Query: What city do they live in")
    print("Recalled:", result2)


if __name__ == "__main__":
    main()

# Output:
# Query: Is this person allergic to peanuts
# Recalled: ['Allergic to peanuts']
# Query: What city do they live in
# Recalled: ['Lives in Austin Texas']

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![The agent runtime keeps a short-term buffer in process memory and calls a retrieval layer that checks a vector or keyword index backed by a persistent store with periodic backups](images/build-your-own-ai-memory-system/1786046144528-621762368.png)

*A minimal architecture: in-process short-term memory plus a persisted indexed long-term store.*

### 4.2 Choosing where long-term memory lives

The short-term buffer can just live in process memory. It is small temporary and does not need to survive a restart.

The long-term store is a different decision. It needs to survive restarts so it has to be a file a database or a dedicated memory service not a plain Python list sitting in RAM.

Because both options can implement the same save and load interface the storage backend can change without touching the code that calls it. That separation is what lets a project start with a JSON file and move to a real database later without a rewrite.

```python
import json
import os


class InMemoryBackend:
    def __init__(self):
        self.facts = []

    def save(self, fact):
        self.facts.append(fact)

    def load_all(self):
        return list(self.facts)


class FileBackend:
    def __init__(self, path):
        self.path = path
        if not os.path.exists(path):
            with open(path, "w") as f:
                json.dump([], f)

    def save(self, fact):
        facts = self.load_all()
        facts.append(fact)
        with open(self.path, "w") as f:
            json.dump(facts, f)

    def load_all(self):
        with open(self.path) as f:
            return json.load(f)


def demo(backend, label):
    backend.save("User prefers dark mode")
    backend.save("User is on the free plan")
    print(label, "facts:", backend.load_all())


def main():
    demo(InMemoryBackend(), "In-memory backend")
    path = "arch_demo_facts.json"
    demo(FileBackend(path), "File backend")
    os.remove(path)


if __name__ == "__main__":
    main()

# Output:
# In-memory backend facts: ['User prefers dark mode', 'User is on the free plan']
# File backend facts: ['User prefers dark mode', 'User is on the free plan']

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A coding assistant embedded in an editor is asked to add a new API endpoint. Earlier in the week in a separate session the developer mentioned the project always validates input with a schema library and never uses raw dictionary access.
> 
> Because that preference was saved as a long-term fact the new endpoint comes back already using the schema library without the developer repeating the instruction.
> 
> Without memory the assistant would fall back to whatever is most common in general and the developer would correct the same thing again.

The pattern is the same whether the facts are user preferences project conventions or account details. Something worth remembering gets captured once and it keeps paying off in every later interaction.

The gain compounds over time. A single saved fact might feel minor but weeks of accumulated facts turn a stateless assistant into one that behaves like it actually knows the user.

The cost is real too. Every fact stored is something that has to be kept accurate retrieved correctly and eventually retired if it goes stale that is why decay and correction matter as much as storage.

---

## 6. Code Implementation

The first piece is the two stores themselves wired together in one class: a capped short-term buffer and a long-term list with keyword-overlap retrieval standing in for a real relevance search.

```python
from collections import deque


class AgentMemory:
    def __init__(self, buffer_size=3):
        self.short_term = deque(maxlen=buffer_size)
        self.long_term = []

    def add_message(self, role, text):
        self.short_term.append({"role": role, "text": text})

    def remember(self, fact):
        self.long_term.append(fact)

    def recall(self, query, top_k=1):
        query_words = set(query.lower().split())
        scored = []
        for fact in self.long_term:
            fact_words = set(fact.lower().split())
            overlap = len(query_words & fact_words)
            if overlap > 0:
                scored.append((overlap, fact))
        scored.sort(key=lambda x: x[0], reverse=True)
        return [text for _, text in scored[:top_k]]


def main():
    memory = AgentMemory()
    memory.add_message("user", "I'm allergic to peanuts")
    memory.remember("Allergic to peanuts")
    memory.add_message("user", "I prefer Python over Java")
    memory.remember("Prefers Python over Java")

    print("Short-term buffer size:", len(memory.short_term))
    print("Long-term facts:", memory.long_term)

    memory.short_term.clear()
    print("New session buffer size:", len(memory.short_term))
    print("Recalled:", memory.recall("is this person allergic to peanuts"))


if __name__ == "__main__":
    main()

# Output:
# Short-term buffer size: 2
# Long-term facts: ['Allergic to peanuts', 'Prefers Python over Java']
# New session buffer size: 0
# Recalled: ['Allergic to peanuts']

```

The short-term buffer holds two turns both long-term facts get saved regardless of buffer size and clearing the buffer to simulate a new session does not touch long-term memory at all.

The second piece is persistence. A real agent needs facts to survive a process restart not just live in a Python list that disappears the moment the program exits.

```python
import json
import os

MEMORY_FILE = "memory_baseline_demo.json"


def load_facts():
    if not os.path.exists(MEMORY_FILE):
        return []
    with open(MEMORY_FILE) as f:
        return json.load(f)


def save_facts(facts):
    with open(MEMORY_FILE, "w") as f:
        json.dump(facts, f)


def main():
    if os.path.exists(MEMORY_FILE):
        os.remove(MEMORY_FILE)

    facts = load_facts()
    print("Session 1 starts with", len(facts), "facts")
    facts.append("User's name is Priya")
    save_facts(facts)

    facts_reloaded = load_facts()
    print("Session 2 starts with", len(facts_reloaded), "facts:", facts_reloaded)

    os.remove(MEMORY_FILE)


if __name__ == "__main__":
    main()

# Output:
# Session 1 starts with 0 facts
# Session 2 starts with 1 facts: ["User's name is Priya"]

```

Session 1 starts with nothing on disk saves one fact and exits. Session 2 an entirely separate run loads that same fact back from the file before doing anything else.

### 6.1 Going further: automatic fact extraction

So far facts were remembered by calling remember directly. A more realistic agent pulls facts out of raw messages on its own using pattern rules or a small model.

```python
import re

FACT_PATTERNS = [
    (re.compile(r"my name is (\w+)", re.I), "The user's name is {}"),
    (re.compile(r"i work at (\w+)", re.I), "The user works at {}"),
]


def extract_facts(message):
    facts = []
    for pattern, template in FACT_PATTERNS:
        match = pattern.search(message)
        if match:
            facts.append(template.format(match.group(1)))
    return facts


def main():
    message = "Hi, my name is Sam and I work at Acme"
    facts = extract_facts(message)
    print("Extracted facts:", facts)


if __name__ == "__main__":
    main()

# Output:
# Extracted facts: ["The user's name is Sam", 'The user works at Acme']

```

Each pattern matches a common way of stating a fact and turns it into a clean sentence. A production system would use many more patterns or a small model prompted to extract facts but the shape stays the same.

![A raw message is passed through extract_facts decay is applied to existing facts everything is persisted to a JSON store and results are ranked by relevance before the top facts are returned](images/build-your-own-ai-memory-system/1786046146203-882009921.png)

*The full pipeline: extract decay persist rank return.*

### 6.2 Going further: relevance ranking with decay

Not every fact should count equally forever. A fact mentioned seconds ago should outrank one from weeks back even if both technically match a query.

```python
class DecayingFact:
    def __init__(self, text, saved_at):
        self.text = text
        self.saved_at = saved_at

    def score(self, now, base_score):
        age_seconds = now - self.saved_at
        decay = max(0.0, 1.0 - age_seconds / 100.0)
        return base_score * decay


def main():
    now = 1000.0
    fresh = DecayingFact("Recently mentioned deadline", saved_at=990.0)
    old = DecayingFact("Mentioned a preference weeks ago", saved_at=500.0)

    print("Fresh fact score:", round(fresh.score(now, base_score=1.0), 2))
    print("Old fact score:", round(old.score(now, base_score=1.0), 2))


if __name__ == "__main__":
    main()

# Output:
# Fresh fact score: 0.9
# Old fact score: 0.0

```

The fresh fact keeps most of its score while the old fact decays all the way to zero. Blending a decay factor like this into the relevance score from section 3 keeps outdated facts from dominating retrieval.

---

## 7. Testing Your Code

Testing a memory system means testing two separate behaviors: does the short-term buffer actually cap and evict and does retrieval actually return the right fact for a given query.

Both are easy to check with plain assertions. No mocking or test framework is required since everything here is pure in-memory logic.

The tests below reuse the same buffer and recall logic from earlier in this topic just wrapped in functions that check exact expected results.

```python
from collections import deque


def make_buffer(size):
    return deque(maxlen=size)


def recall(query, facts, top_k=1):
    query_words = set(query.lower().split())
    scored = []
    for fact in facts:
        fact_words = set(fact.lower().split())
        overlap = len(query_words & fact_words)
        if overlap > 0:
            scored.append((overlap, fact))
    scored.sort(key=lambda x: x[0], reverse=True)
    return [text for _, text in scored[:top_k]]


def test_buffer_evicts_oldest():
    buf = make_buffer(2)
    buf.append("a")
    buf.append("b")
    buf.append("c")
    assert list(buf) == ["b", "c"]


def test_recall_finds_relevant_fact():
    facts = ["Allergic to peanuts", "Prefers Python over Java"]
    result = recall("is this person allergic to peanuts", facts)
    assert result == ["Allergic to peanuts"]


def test_recall_returns_empty_when_nothing_matches():
    facts = ["Allergic to peanuts"]
    result = recall("completely unrelated query text", facts)
    assert result == []


def main():
    test_buffer_evicts_oldest()
    test_recall_finds_relevant_fact()
    test_recall_returns_empty_when_nothing_matches()
    print("All tests passed")


if __name__ == "__main__":
    main()

# Output:
# All tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| mem0 | A ready-made memory layer with extraction storage and retrieval built in | Adding memory to a real agent without writing the extraction rules by hand |
| Redis | Fast key-value storage with expiry a common home for short-term buffers | Short-term memory shared across multiple processes or servers |
| A vector database (Chroma Qdrant FAISS) | Semantic retrieval so recall works even without exact keyword overlap | Long-term memory once keyword matching starts missing relevant facts |
| SQLite or Postgres | Durable queryable long-term storage | Production long-term memory that needs to survive restarts and scale |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Short-term buffer | Simple fast needs no persistence layer | Disappears completely between sessions |
| Long-term store | Survives restarts works across every future conversation | Needs a clear policy for what to save and what to skip |
| Keyword-overlap retrieval | No dependencies easy to reason about works for exact matches | Misses facts stated with different wording than the query |
| Embedding-based retrieval | Matches meaning not just exact words | Adds a model dependency and extra compute cost per query |

---

## 10. Best Practices

- Cap the short-term buffer. An unbounded buffer eventually blows past the model context window.
- Save facts not raw messages. A raw message carries noise the next conversation does not need.
- Only retrieve what is relevant to the current query instead of injecting the entire long-term store into every prompt.
- Persist long-term memory to disk or a database from the start. An in-memory list disappears the moment the process restarts.
- Give every stored fact a decay or expiry policy so outdated facts stop outranking current ones.
- Let users see and delete what has been remembered about them. A memory system without a way to correct it becomes a liability.

---

## 11. Common Mistakes and How to Avoid Them

Most mistakes in a memory system come from treating it like unlimited storage instead of a curated retrievable set of facts.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Saving every message as a long-term fact | The store fills with noise and relevant facts get buried | Extract specific rememberable statements instead of storing raw messages |
| Keeping long-term memory only in a Python list | Everything is lost the moment the process restarts | Persist to a file or database as shown in section 6 |
| Injecting the whole memory store into every prompt | Wastes context window and slows every call | Retrieve only the facts relevant to the current query |

---

## 12. Real Company Usage

Assistants that remember your name preferences or past requests across sessions are running some version of this exact split: a short-term window plus a persisted long-term store.

Customer support tools use the same pattern to recall a customer history without re-reading every past ticket on every new conversation usually backed by a database keyed on the customer account.

---

## 13. Hands-on Project: Build and Extend It

Build the AgentMemory class from section 6 first then extend it and confirm your output matches what is shown above before adding anything new.

- Combine the two baseline code blocks into one class that both extracts facts automatically and persists them to disk.
- Replace keyword-overlap recall with real embeddings and cosine similarity for better relevance matching.
- Add a forget method that removes a fact by its index for when a saved fact turns out to be wrong.
- Add the decay scoring from section 6.2 directly into the recall method so old facts naturally rank lower.
- Support multiple users by keying the long-term store on a user id instead of one shared list.
- Add a summarize step that compresses old short-term turns into a single long-term note before they age out of the buffer.

![Starting from the AgentMemory class extensions branch out to embeddings a forget method score decay and support for multiple users or sessions](images/build-your-own-ai-memory-system/1786046148141-876261189.png)

*Four ways to extend the baseline class from section 6.*

---

## 14. Production Tips and Debugging

In production the two most common failures are silent: recall returning nothing because the store is empty and recall returning nothing because the query and the facts share no words.

Log every recall call with the query the number of candidate facts and how many were returned. That single log line answers most debugging questions before you have to reproduce anything.

Guard against bad input up front. An empty query or an empty fact store should return an empty result immediately with a clear reason instead of running the scoring logic on nothing.

```python
def safe_recall(facts, query, top_k=1):
    if not query or not query.strip():
        print("Warning: empty query, skipping recall")
        return []
    if not facts:
        print("Warning: no long-term facts stored yet")
        return []

    query_words = set(query.lower().split())
    scored = []
    for fact in facts:
        overlap = len(query_words & set(fact.lower().split()))
        if overlap > 0:
            scored.append((overlap, fact))
    scored.sort(key=lambda x: x[0], reverse=True)
    return [text for _, text in scored[:top_k]]


def main():
    facts = ["Allergic to peanuts"]
    print(safe_recall(facts, ""))
    print(safe_recall([], "any query"))
    print(safe_recall(facts, "is this person allergic to peanuts"))


if __name__ == "__main__":
    main()

# Output:
# Warning: empty query, skipping recall
# []
# Warning: no long-term facts stored yet
# []
# ['Allergic to peanuts']

```

---

## 15. Performance at Scale

Keyword-overlap recall scans every stored fact on every query. That is fine for a hundred facts and it is a real bottleneck once a store holds hundreds of thousands.

The fix is the same one every search system reaches for: build an index once then look things up in that index instead of scanning the raw data every time.

```python
def linear_scan(facts, key):
    comparisons = 0
    for fact_id, text in facts:
        comparisons += 1
        if fact_id == key:
            return text, comparisons
    return None, comparisons


def indexed_lookup(index, key):
    return index.get(key), 1


def main():
    facts = [(i, "fact number " + str(i)) for i in range(1000)]
    index = {fact_id: text for fact_id, text in facts}

    target = 999
    text, comparisons = linear_scan(facts, target)
    print("Linear scan comparisons:", comparisons)

    text2, comparisons2 = indexed_lookup(index, target)
    print("Indexed lookup comparisons:", comparisons2)


if __name__ == "__main__":
    main()

# Output:
# Linear scan comparisons: 1000
# Indexed lookup comparisons: 1

```

![As the long-term store grows a linear scan gets slower so an index gets added enabling approximate nearest neighbor search that keeps recall fast at scale](images/build-your-own-ai-memory-system/1786046149710-880331144.png)

*The same fix at every scale: stop scanning start indexing.*

---

## 16. Frequently Asked Questions

Q: Why not just save the entire conversation transcript as long-term memory?

A: A full transcript is mostly noise. Extracting specific facts keeps the store small and keeps retrieval accurate.

Q: Is keyword overlap good enough for real relevance search?

A: It works for a small demo but it misses paraphrases. A production system swaps it for embeddings and cosine similarity.

Q: How is this different from just having a bigger context window?

A: A bigger context window still resets between sessions. Long-term memory is about surviving past a single conversation not just holding more within one.

Q: Should short-term and long-term memory use the same storage?

A: Usually not. Short-term memory is temporary and fine in process memory while long-term memory needs to survive restarts so it belongs in a file or database.

Q: What happens if a saved fact turns out to be wrong?

A: The store needs a way to remove or update it the same way any database record can be corrected. A memory system without an edit path just accumulates errors.

---

## 17. Quick Reference: Memory Strategies at a Glance

Use this table as a quick lookup for which memory strategy fits a given situation rather than re-reading the full sections above.

| Situation | Strategy | Where it lives |
|---|---|---|
| Current conversation only | Fixed-size short-term buffer | In-process memory |
| Fact worth keeping across sessions | Extract and save to long-term store | File SQL database or dedicated memory service |
| Query needs exact or near-exact match | Keyword-overlap retrieval | Simple in-memory scoring no extra dependencies |
| Query needs to match by meaning | Embedding-based retrieval | Vector database such as Chroma Qdrant or FAISS |
| Store growing large and slow to scan | Add an index for fast or approximate lookups | Indexed database or vector index |

---

## 18. Self-Check: Test Your Understanding

1. What is the difference between short-term and long-term memory in an agent and which one survives a process restart?

2. Why does saving every raw message as a long-term fact usually make retrieval worse not better?

3. What does relevance-based retrieval actually compute in the simplest keyword-overlap version?

4. Why would a production system replace keyword overlap with embeddings?

5. What is one concrete failure that decay or eviction is meant to prevent?

---

## 19. Summary

A memory system is two stores working together: a short-term buffer for the current conversation and a long-term store that survives into every conversation after it.

Extraction decides what is worth keeping. Relevance-based retrieval decides what to bring back. Everything else in this topic persistence decay embeddings indexing is detail built around those two decisions.

Start with the simplest version: a capped buffer a list of facts and keyword overlap for retrieval. It is enough to prove the idea works before adding embeddings or a real database.

From there the extensions in the hands-on project section turn this from a demo into something closer to what a production agent actually runs.

