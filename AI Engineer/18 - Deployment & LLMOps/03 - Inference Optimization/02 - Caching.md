# Caching

*AI Engineer › Deployment & LLMOps › Inference Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/caching

Caching means storing the result of expensive work and reusing it instead of recomputing it every time. This lesson covers caching for AI applications that call LLM and embedding APIs. It explains exact match response caches and semantic caches and embedding caches and the prompt caching that LLM providers now offer inside their APIs. The same lesson appears in the API Production Concepts and Production RAG and Inference Optimization modules because the ideas apply in all three places.

![The result of an expensive operation stored for reuse saving future recomputation](../images/caching/1785845470061-957196913.png)

*This is exactly what caching does: it stores results so an expensive operation does not need to be repeated.*

---

## 1. Introduction

### 1.1 What is it?

Caching stores the result of an expensive computation such as an embedding or a generated answer so it can be reused instead of recomputed for repeated requests. In an AI app there are four common layers. A response cache returns a saved answer for a repeated prompt. A semantic cache returns a saved answer for a prompt that means the same thing. An embedding cache stores vectors for text you have already embedded. Provider prompt caching reuses the processed start of a long prompt on the provider's side.

### 1.2 Why does it exist?

Caching exists because LLM and embedding calls are slow and billed per token. A typical chat call takes one to ten seconds while a Redis lookup takes about a millisecond. In real traffic many requests repeat. Support bots see the same twenty questions all day and RAG pipelines re-embed the same documents when they re-index.

### 1.3 Why should you learn it?

Caching is one of the simplest and highest leverage techniques for making an AI system faster and cheaper. It is also easy to get wrong. A badly designed key can leak one user's answer to another user or keep serving an answer after the facts changed. Interviewers often ask how you would cache LLM responses safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Keeping a frequently asked question's answer written down on a sticky note rather than looking it up again every single time saves significant repeated effort. Caching does this same thing for a RAG system's computations.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech company's doubt solving bot answered the same questions about exam dates and syllabus thousands of times a day. Each answer cost a full model call and took four seconds. A response cache keyed on the normalised question returned repeat answers in milliseconds and cut the model bill for those questions to almost nothing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without caching an AI system pays the full cost of embedding retrieval and generation for every request even when many requests are effectively identical. Caching is not free either. Cached answers can go stale and a cache key that ignores the user can serve private data to the wrong person. So you need to know what to cache and for how long and under which key.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Caching | Storing a computed result for reuse instead of recomputing it |
| Cache hit | A request that finds its result already stored in the cache |
| Cache miss | A request that requires full computation since no cached result exists |
| Cache key | The value that identifies a stored result such as a hash of model and prompt and settings |
| TTL | Time to live which is how long an entry stays valid before it expires |
| Semantic cache | A cache that matches new prompts to stored ones by embedding similarity instead of exact text |
| Prompt caching | A provider feature that reuses the processed prefix of a long prompt and bills those tokens at a lower rate |

### 3.2 Fundamental principles

An incoming request checks the cache. On a hit the cached result is returned. On a miss the system computes a fresh result and stores it and returns it. The key must include everything that changes the answer. For an LLM call that means the model name and the full prompt including the system prompt and settings such as temperature. If answers depend on the user's data then the user or tenant ID must be part of the key too.

![An incoming request checking cache returning cached result on hit computing fresh and storing in cache on miss then returning fresh result](../images/caching/1785797143957-454875084.png)

*This hit-or-miss branching is exactly the basic logic behind every caching system avoiding redundant work whenever a previous result is still valid.*

### 3.3 Important components

- A cache store holding previously computed results for fast lookup.
- A cache key uniquely identifying which request a stored result corresponds to.
- An invalidation strategy determining when a cached result is no longer valid.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive an incoming request and compute its cache key.
> - Check whether a result already exists in the cache for this key.
> - If found return the cached result immediately skipping computation.
> - If not found compute the result fresh store it in the cache and return it.

### 4.2 Internal processing

What gets cached in an AI system commonly includes final responses and embeddings and retrieval results. Embedding caches are the safest because the same text and model always give the same vector. Response caches are best for deterministic settings such as temperature 0 and for questions whose answer does not depend on the user. Embedding Cache and Response Cache each have their own lesson in the Production RAG module.

![What gets cached including embedding cache covered next response cache covered after and retrieval results cache](../images/caching/1785797145390-330970245.png)

*Each of these cache types targets a different expensive step in the RAG pipeline and combining several often produces the best overall efficiency.*

### 4.3 Data flow

A cache hit produces a fast nearly free response. A cache miss incurs the full computation cost as usual plus a tiny lookup cost. Your saving depends on the hit rate. With a 40 percent hit rate you avoid 40 percent of model calls. Provider prompt caching is different. It does not skip the call but it makes repeated long prefixes such as a big system prompt cheaper and faster to process.

![A cache hit producing a fast nearly free response and a cache miss incurring full computation cost as usual](../images/caching/1785797147436-403078947.png)

*This cost difference is exactly the practical value caching provides making repeated or similar requests dramatically cheaper and faster.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When underlying data changes a cached result becomes stale and needs invalidation otherwise the system risks serving outdated information.

![Underlying data changing causing a cached result to become stale needing invalidation](../images/caching/1785797149143-775899882.png)

*This invalidation concern is exactly why caching needs careful design balancing the speed benefit against the risk of serving stale data.*

### 5.2 Component interaction

- Embedding caching and response caching are covered in depth in their own lessons in the Production RAG module.
- Prompt caching covered in the Prompt Optimization module happens on the provider side and works together with your own caches.
- Invalidation must be coordinated with content updates. When a source document changes its cached answers and embeddings must be cleared or re-computed.

### 5.3 Scalability considerations

Caching becomes more valuable at scale because more traffic means more repeated requests. An in-process dict is not shared between servers and is lost on restart. So multi-server deployments use a shared cache such as Redis with a memory limit and an eviction policy like least recently used.

### 5.4 Where it fits in production

Caching fits into every production AI system as one of the first optimisations applied. Put the cache in front of the model call in your API layer so every client benefits.

---

## 6. Examples

### 6.1 Beginner example

Adding a simple in-memory cache for repeated identical queries and measuring the resulting speedup. Python's functools.lru_cache works for pure functions such as embedding a fixed string.

### 6.2 Intermediate example

Building a cache with a time based expiry so results are refreshed after a set period. The code in section 7 does this and also normalises the prompt and includes the user in the key.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Production AI systems commonly cache embeddings and answers to frequently asked questions. They rely on provider prompt caching for long shared system prompts. A semantic cache with a strict similarity threshold catches paraphrases such as 'how do I get a refund' and 'how can I get my money back'.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable cache with a time to live. The key includes the model and normalised prompt and temperature and user ID. A fake model function stands in for the real API.

```python
import hashlib
import json
import time


class TTLCache:
    def __init__(self, ttl_seconds):
        self.ttl = ttl_seconds
        self.store = {}
        self.hits = 0
        self.misses = 0

    def get(self, key):
        entry = self.store.get(key)
        if entry and entry[1] > time.monotonic():
            self.hits += 1
            return entry[0]
        self.store.pop(key, None)
        self.misses += 1
        return None

    def set(self, key, value):
        self.store[key] = (value, time.monotonic() + self.ttl)


def make_key(model, prompt, temperature, user_id):
    normalised = " ".join(prompt.lower().split())
    payload = json.dumps(
        {"model": model, "prompt": normalised, "temperature": temperature, "user": user_id},
        sort_keys=True,
    )
    return hashlib.sha256(payload.encode()).hexdigest()


llm_calls = 0


def fake_llm(prompt):
    global llm_calls
    llm_calls += 1
    time.sleep(0.05)
    return f"Answer to: {prompt.strip()}"


cache = TTLCache(ttl_seconds=0.3)


def ask(prompt, user_id, model="gpt-5-mini", temperature=0):
    key = make_key(model, prompt, temperature, user_id)
    cached = cache.get(key)
    if cached is not None:
        return cached
    answer = fake_llm(prompt)
    cache.set(key, answer)
    return answer


if __name__ == "__main__":
    ask("What is the refund policy?", user_id="u1")
    ask("  what is the REFUND policy? ", user_id="u1")
    ask("What is the refund policy?", user_id="u2")
    time.sleep(0.35)
    ask("What is the refund policy?", user_id="u1")
    print(f"hits={cache.hits} misses={cache.misses} llm_calls={llm_calls}")

```

### 7.2 Code explanation

- TTLCache stores each value with an expiry time and counts hits and misses.
- make_key lowercases and collapses spaces so small formatting differences hit the same entry. It hashes a JSON payload so the key has a fixed length.
- The second call differs only in case and spacing so it is a hit. The third call is from another user so it is a miss. The fourth call comes after the TTL expired so it is a miss again.
- Running the file prints hits=1 misses=3 llm_calls=3.

```text
hits=1 misses=3 llm_calls=3
```

### 7.3 Framework level caching

LangChain has a global LLM cache. With InMemoryCache the second identical invoke returns from the cache without calling the API. It needs an API key so it is shown without output.

```python
from langchain_core.caches import InMemoryCache
from langchain_core.globals import set_llm_cache
from langchain_openai import ChatOpenAI

set_llm_cache(InMemoryCache())

llm = ChatOpenAI(model="gpt-5-mini", temperature=0)
first = llm.invoke("Explain GST in one line")
second = llm.invoke("Explain GST in one line")

```

### 7.4 Best coding practices

- Include model and system prompt and settings and the user or tenant in the cache key whenever they change the answer.
- Use a cryptographic hash such as SHA-256 of a sorted JSON payload so keys are stable and fixed length.
- Set a TTL that matches how fast the underlying facts change.
- Do not cache responses generated with high temperature where users expect variety or answers that include personal data unless the key is per user.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Redis is the most widely used shared cache for production systems with TTLs and eviction built in.
- functools.lru_cache is a simple built-in Python option for in-memory caching of pure functions.
- LangChain offers set_llm_cache with in-memory and SQLite and Redis backed caches.
- GPTCache and RedisVL provide semantic caching on top of embeddings.

### 8.2 Frameworks

LangChain supports a global LLM cache. LlamaIndex supports caching in its ingestion pipeline so unchanged documents are not re-embedded. Provider SDKs expose prompt caching details in usage fields so you can see how many input tokens were served from cache.

### 8.3 Tools

Redis Insight or your metrics dashboard should show hit rate and memory use and evictions so you can see how much value the cache provides.

### 8.4 When to use each

Use embedding caches almost always. Use exact match response caches for repeated deterministic questions. Use semantic caches only with a strict threshold and careful testing. Rely on provider prompt caching whenever you send long repeated prefixes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically reduces latency and cost for repeated or similar requests.
- Simple to implement and provides immediate measurable performance benefits.

### 9.2 Drawbacks

- Risks serving stale results if invalidation is not handled carefully.
- Adds some memory or storage overhead for the cache itself.

### 9.3 Trade-offs

Caching trades some memory overhead and invalidation complexity for significant often dramatic gains in speed and cost efficiency.

### 9.4 Common mistakes

- Not implementing any invalidation strategy risking stale results being served indefinitely.
- Caching results that change frequently providing little benefit while adding unnecessary complexity.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always pairs caching with a clear invalidation strategy preventing stale data from being served indefinitely.

### 10.2 Optimization techniques

Monitor cache hit rates continuously tuning what gets cached and for how long based on real traffic patterns.

### 10.3 Performance recommendations

Use a dedicated high-performance caching backend like Redis for production deployments rather than simple in-memory structures.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI applies prompt caching automatically to prompts of 1024 tokens or more. Cached input tokens are billed at a lower rate and reported in the usage details of each response.

### 11.2 Anthropic

Anthropic's API lets you mark cache breakpoints with cache_control. Later requests that share that prefix read it from cache at a fraction of the normal input price.

### 11.3 Google

The Gemini API offers context caching so a large document or video can be cached once and reused across many requests.

### 11.4 Meta

Facebook published the paper Scaling Memcache at Facebook in 2013 describing how it used memcached as a huge shared cache in front of its databases.

### 11.5 Netflix

Netflix built and open sourced EVCache which is a distributed memcached based cache used across its services.

### 11.6 Redis

Redis offers RedisVL which includes a semantic cache for LLM responses built on its vector search features.

### 11.7 Production architecture

A typical production AI system checks an exact match cache first and optionally a semantic cache. On a miss it calls the model with a stable prompt prefix so provider prompt caching applies. It stores the answer with a TTL and clears related entries when source content changes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add caching to an existing RAG pipeline and measure the resulting speedup on repeated queries.

### 12.2 Step-by-step implementation

1. Implement the TTL cache from section 7 in front of a model or a fake model.
2. Run a list of 50 queries with some repeats and measure total time and model calls without caching.
3. Enable caching and run the same list again.
4. Add the user ID to the key and confirm two users never share personal answers.
5. Compare total time and calculate the speedup and hit rate.

### 12.3 Production-ready approach

A production-ready approach uses a dedicated caching backend with a well-tested invalidation strategy monitored continuously for hit rate and staleness.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not invalidating cached results after underlying content changes causing the system to serve outdated information.

### 13.2 Debugging techniques

If users report seeing outdated information check whether cache invalidation is actually triggering correctly after content updates.

### 13.3 Monitoring

Monitor cache hit rate and staleness continuously tuning cache size and expiration policy based on real usage.

### 13.4 Logging

Log cache hits and misses making it easier to understand and optimize caching effectiveness over time.

### 13.5 Security

Ensure cached results respect the same access control as live computation. Include the user or tenant in the key for any answer that depends on private data and never cache answers containing secrets.

### 13.6 Cost optimization

Caching directly reduces compute cost for repeated requests often one of the highest-value optimizations available in a RAG system.

---

## 14. Summary

### 14.1 Key takeaways

- Caching stores computed results for reuse and avoids repeated model and embedding calls.
- The key must include everything that changes the answer such as model and prompt and settings and user.
- Provider prompt caching cuts cost for long repeated prefixes but still makes a call.
- Every cache needs a TTL or an invalidation rule to avoid stale answers.

### 14.2 Important points to remember

- Always pair caching with a clear invalidation strategy.
- Monitor cache hit rates to understand and tune its actual value.
- Embedding Cache and Response Cache in the Production RAG module go deeper into the two most common AI caches.

### 14.3 Quick revision

Caching stores computed results for reuse instead of recomputing them. It makes repeated requests faster and cheaper as long as the key is complete and stale entries expire. Embedding caches and response caches are the most common in AI apps and provider prompt caching adds savings for long repeated prompts.

