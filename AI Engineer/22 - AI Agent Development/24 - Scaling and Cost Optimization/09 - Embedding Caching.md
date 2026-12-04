# Embedding Caching

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-embedding-caching

Agents that search documents turn text into vectors called embeddings. Every document chunk is embedded when it enters the library. Every search query is embedded before the search. Embedding calls are cheap one by one but they add up. A library of tens of thousands of chunks that is re-embedded every night pays again for text that did not change. Popular queries are embedded thousands of times a day. **Embedding caching** stores each vector under a key built from the text and the embedding model. When the same text comes again the vector is reused. Only new or changed text is embedded. When the embedding model changes the key changes too so old vectors are never mixed with new ones.

![A text chunk or query gets a key from the model name and a text hash. If the vector is already stored it is reused with no embed call. Otherwise it is embedded once and stored](../images/aad-embedding-caching/overview.png)

*Embed each text once per model.*

This lesson covers how to build keys for embeddings and when to reuse them. It also covers what to do after a switch to a newer model. A Python example then embeds a farm advice library for a week with and without a cache.

---

## 1. Understanding Embedding Caching

These words describe storing vectors for reuse.

- **Embedding:** A list of numbers that stands for the meaning of a text.
- **Embedding model:** The model that turns text into vectors.
- **Chunk:** A piece of a document embedded on its own.
- **Content hash:** A short fixed code computed from the text.
- **Re-embedding:** Computing vectors again for text that already had them.
- **Vector mixing:** Searching with vectors from two different models at once.

> 💡 **Think of It Like This**
> 
> Think of the library at the farm university in Parbhani. Each new advice booklet gets a catalogue card when it arrives. The librarian does not write fresh cards for every booklet every night.
> 
> She writes a card only for new or revised booklets. When the library adopts a new catalogue system she writes new cards for all and never mixes old and new cards in one drawer.
> 
> **The catalogue card is the embedding. Writing only new cards is caching. The new system is a new embedding model.**

---

## 2. A Real Story: Every Note Every Night

Parbhani is a district in the Marathwada region of Maharashtra. It is home to an agricultural university that advises farmers across the region.

### 2.1 The Setup

The extension team at an agriculture college in Parbhani ran an agent that answered farmer questions from twenty thousand advice notes. A nightly job embedded every note so search would stay current. Professor Anil Deshmukh wanted fresh advice in the search each morning. Developer Sayali Kadam wrote the job to embed the whole library every night because that was simplest.

### 2.2 What Went Wrong

Only a few hundred notes changed each night yet all twenty thousand were embedded again. The job grew slower and the bill grew each month. Then the team switched to a newer embedding model. For a week the search mixed vectors from both models and returned strange results.

Farmers asking about soybean pests got notes about sugarcane.

![Twenty thousand notes were embedded every night. Only a few hundred changed. The bill and job time kept growing. An upgrade mixed old and new vectors](../images/aad-embedding-caching/nightly.png)

*Paying again for text that never changed.*

### 2.3 Embedding Once

Sayali added a cache.

> 💡 **Step by Step**
> 
> - Each chunk got a key from the model name and a hash of its text.
> - The nightly job looked up each key before embedding.
> - Unchanged chunks reused their stored vectors.
> - Popular farmer queries were cached in the same way.
> - A new model name meant new keys and a full rebuild.
> - Search used only vectors from the current model.

---

## 3. Building the Key

The key decides when a stored vector can be reused.

![A cache key combines the embedding model name and the normalized text through a hash of the text](../images/aad-embedding-caching/keys.png)

*Model name plus text hash.*

| Part of Key | Why |
|---|---|
| Model name and version | Vectors from different models cannot be compared |
| Text hash | Same text gives the same key |
| Normalization | Extra spaces and case do not create new keys |
| Chunk settings | A change in chunk size changes the text itself |

> **Golden Rule**
> 
> Always put the embedding model name in the cache key. Without it an upgrade quietly serves old vectors to the new search.

LangChain ships this pattern as `CacheBackedEmbeddings`. In LangChain 1.x it lives in the `langchain_classic` package. It wraps any embedding model and a key value store. Its `namespace` argument is empty by default. Set it to the model name or the same text embedded by two models will share one key. The example below uses a fake embedder from `langchain_core` so it runs with no API key.

```python
from langchain_classic.embeddings import CacheBackedEmbeddings
from langchain_core.embeddings import DeterministicFakeEmbedding
from langchain_core.stores import InMemoryByteStore

base = DeterministicFakeEmbedding(size=8)
store = InMemoryByteStore()
embedder = CacheBackedEmbeddings.from_bytes_store(
    base,
    store,
    namespace="embed-v2:",
    key_encoder="sha256",
    query_embedding_cache=True,
)

notes = ["Soybean pest advice for Parbhani", "Cotton sowing advice for Parbhani"]
embedder.embed_documents(notes)
embedder.embed_documents(notes)
embedder.embed_query("soybean yellow leaves")
print("stored vectors", len(list(store.yield_keys())))
print("sample key", sorted(store.yield_keys())[0][:20])
```

```text
stored vectors 3
sample key embed-v2:10d28391b95
```

The two notes were embedded once even though `embed_documents` ran twice. The query got its own entry because `query_embedding_cache=True` was set. Every key starts with the namespace so a switch to a new model name starts clean.

---

## 4. Caching Queries

Queries repeat even more than documents.

- **Normalize before hashing:** Lowercase and collapse spaces.
- **Keep a size limit:** Drop rarely used queries first.
- **Fast store:** Keep query vectors in memory or a fast key value store.
- **Same key rules:** Include the model name as for documents.

---

## 5. Changing the Embedding Model

A model change needs a plan.

- **New keys:** The model name in the key forces new vectors.
- **Build alongside:** Fill a new index while the old one serves.
- **Switch at once:** Move search to the new index when it is complete.
- **Never mix:** Queries and documents must use the same model.
- **Check the vector size:** A new model often returns vectors of a different length. The old index cannot hold them so a new index is needed anyway.
- **Clean up later:** Delete old vectors after the new index is live. Also remove cache entries for chunks that were edited or deleted or the store keeps growing.

---

## 6. Embedding Caching in Python

This example uses a stand in embedder that counts calls. A library of 20000 chunks is embedded each night for seven nights. Without a cache every chunk is embedded every night. With a cache only the 300 chunks that change each night are embedded again. Two thousand farmer queries with repeats are cached too. Finally a new embedder replaces the old one and two caches are compared. One uses only the text as key and one includes the model name.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Vectors come from a hash so no model or key is needed. The price per call is made up.

```python
import hashlib
import random


class Embedder:
    def __init__(self, model):
        self.model = model
        self.calls = 0

    def embed(self, text):
        self.calls += 1
        h = hashlib.sha256((self.model + text).encode()).digest()
        return [b / 255 for b in h[:8]]


def key(text, model, with_model):
    norm = " ".join(text.lower().split())
    base = hashlib.sha256(norm.encode()).hexdigest()[:16]
    return f"{model}:{base}" if with_model else base


class Cache:
    def __init__(self, with_model=True):
        self.store = {}
        self.with_model = with_model
        self.hits = 0

    def get_or_embed(self, text, embedder):
        k = key(text, embedder.model, self.with_model)
        if k in self.store:
            self.hits += 1
            return self.store[k]
        vec = embedder.embed(text)
        self.store[k] = (embedder.model, vec)
        return self.store[k]


def make_chunks(rng, n=20000):
    crops = ["soybean", "cotton", "tur", "jowar", "sugarcane", "turmeric"]
    return [f"Advice note {i} on {rng.choice(crops)} pests and sowing and water in Marathwada" for i in range(n)]


def nightly(chunks, embedder, cache):
    for c in chunks:
        if cache is None:
            embedder.embed(c)
        else:
            cache.get_or_embed(c, embedder)


def main():
    rng = random.Random(4)
    chunks = make_chunks(rng)
    price_per_call = 0.002
    print(f"Chunks in the library: {len(chunks)}")
    print()

    plain = Embedder("embed-v2")
    for night in range(1, 8):
        nightly(chunks, plain, None)
    print(f"No cache for 7 nights        embed calls {plain.calls:>7}  cost Rs {plain.calls * price_per_call:>7.2f}")

    cached = Embedder("embed-v2")
    cache = Cache()
    for night in range(1, 8):
        for i in rng.sample(range(len(chunks)), 300):
            chunks[i] = chunks[i] + f" updated night {night}"
        nightly(chunks, cached, cache)
    print(f"Cache for 7 nights           embed calls {cached.calls:>7}  cost Rs {cached.calls * price_per_call:>7.2f}")

    queries = ["soybean yellow leaves", "Soybean  yellow leaves", "cotton pink bollworm", "soybean yellow leaves"] * 500
    q_embedder = Embedder("embed-v2")
    q_cache = Cache()
    for q in queries:
        q_cache.get_or_embed(q, q_embedder)
    label = f"Farmer queries {len(queries)}"
    print(f"{label:<28} embed calls {q_embedder.calls:>7}  cache hits {q_cache.hits}")
    print()

    print("Model upgrade to embed-v3")
    for with_model in (False, True):
        c = Cache(with_model=with_model)
        old = Embedder("embed-v2")
        for text in chunks[:1000]:
            c.get_or_embed(text, old)
        new = Embedder("embed-v3")
        mixed = sum(1 for text in chunks[:1000] if c.get_or_embed(text, new)[0] != "embed-v3")
        label = "key includes model" if with_model else "key is text only"
        print(f"  {label:<20} old vectors returned to v3 search {mixed:>4}  new embed calls {new.calls}")


main()
```

### 6.2 What You Will See

Save the file as embedding_caching.py and run `python embedding_caching.py`.

```text
Chunks in the library: 20000

No cache for 7 nights        embed calls  140000  cost Rs  280.00
Cache for 7 nights           embed calls   21800  cost Rs   43.60
Farmer queries 2000          embed calls       2  cache hits 1998

Model upgrade to embed-v3
  key is text only     old vectors returned to v3 search 1000  new embed calls 0
  key includes model   old vectors returned to v3 search    0  new embed calls 1000
```

### 6.3 How the Code Works

1. **Embedder.** Makes a vector from a hash and counts calls.
2. **key.** Normalizes the text and hashes it with or without the model name.
3. **Cache.get_or_embed.** Returns a stored vector or embeds and stores a new one.
4. **nightly.** Embeds the whole library with or without the cache.
5. **main.** Runs seven nights and repeated queries and a model upgrade.

Look at the counts. Without a cache seven nights took 140000 embed calls. With the cache it took 21800 which is the first full night plus 300 changes each night. Two thousand queries needed only two embed calls because they repeated. On the upgrade the text only key handed back a thousand old vectors to the new search. The key with the model name embedded them again.

### 6.4 Try These Changes Yourself

1. Change 3000 chunks a night and compare the counts.
2. Remove normalization and see how many query calls are needed.
3. Add a size limit to the query cache and drop the oldest entries.

---

## 7. Common Mistakes

These mistakes waste money or break search.

### 7.1 Mistakes Teams Make

- Re-embedding the whole library on every run.
- Keys without the model name.
- Mixing vectors from two models in one index.
- No normalization so tiny differences miss the cache.
- Forgetting to embed again when chunk settings change.
- Never caching frequent queries.

> **Golden Rule**
> 
> Embed just the chunks that are new or edited. A content hash tells you exactly which chunks need work.

---

## 8. Interview Questions

These questions check whether you understand embedding caching.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does an embedding cache store? | Vectors keyed by model and text hash. |
| Why include the model name in the key? | Vectors from different models cannot be compared. |
| What should a nightly job embed? | Only new or changed chunks. |
| Why cache queries? | Popular queries repeat many times. |
| What is vector mixing? | Searching with vectors from two models. |
| How do you change models safely? | Build a new index alongside and switch at once. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Key by model name and text hash.
- Embed only what changed.
- Cache frequent queries.
- Never mix models in one index.
- Rebuild alongside on upgrades.

### 9.2 What Comes Next

Some work does not need an answer right away. The next lesson **Batch Processing** covers grouping such work for lower cost.

