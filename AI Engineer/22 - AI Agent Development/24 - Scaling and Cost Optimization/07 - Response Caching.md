# Response Caching

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-response-caching

Many questions to an agent repeat. Hundreds of people ask the same thing in slightly different words on the same day. Sending each one to a model costs tokens and time even though the answer is the same. **Response caching** stores the answer to a question and returns it when the same question comes again. The question is first turned into a key by removing case and punctuation and filler words. If a fresh answer is stored under that key it is returned at once with no model call. Freshness is the hard part. A cached answer must expire when the data behind it changes. Answers about one person must never be shared with another.

![A question arrives. It is normalized into a key. If a fresh answer is in the cache it is returned with no model call. Otherwise the model is asked and the answer is stored](../images/aad-response-caching/overview.png)

*Answer repeats from memory.*

This lesson covers how to build cache keys and how to keep cached answers fresh. It also covers what must never be cached. A Python example then caches market rate questions and shows how an old answer slips through without a version check.

---

## 1. Understanding Response Caching

These words describe storing and reusing answers.

- **Cache:** A store of answers kept for reuse.
- **Cache key:** The normalized form of a question used to look up an answer.
- **Hit:** A question answered from the cache.
- **Miss:** A question that needs a model call.
- **Time to live:** How long a stored answer counts as fresh.
- **Invalidation:** Removing or ignoring stored answers when data changes.

> 💡 **Think of It Like This**
> 
> Think of the notice board at the market yard in Barshi. The clerk writes the morning rate for each crop in chalk. Farmers read the board instead of asking him one by one.
> 
> When the rates change at noon he wipes the board and writes the new ones. Questions about a farmer's own payment he still answers at the window.
> 
> **The board is the cache. Wiping it at noon is invalidation. Payment questions at the window are personal answers that are never cached.**

---

## 2. A Real Story: The Morning Rate

Barshi is a town in Solapur district of Maharashtra. Its market yard trades jowar and tur and soybean from the farms around it.

### 2.1 The Setup

A farmer producer company in Barshi ran an agent that told members the day's market rates. Chairman Shivaji Raut noticed that most questions were the same few. Developer Ashwini Kshirsagar added a cache that kept each answer for eight hours to cut the model bill.

### 2.2 What Went Wrong

The bill dropped by almost ninety percent. Then one day the market rates were revised at noon. The cache kept giving the morning rate for hours. Some farmers sold to traders at the old lower price because the agent told them it was the rate.

The company had to explain why its own agent showed an old price.

![The cache saved the morning jowar rate. The market updated at noon. The cache kept the morning rate. Farmers sold on an old price](../images/aad-response-caching/stale.png)

*Cheap answers that were out of date.*

### 2.3 Fresh and Safe Caching

Ashwini kept the cache but made it aware of the data.

> 💡 **Step by Step**
> 
> - Questions were normalized so different wordings shared one key.
> - Each stored answer recorded the version of the rate table.
> - When the market updated the version changed.
> - Answers from an old version counted as misses.
> - Questions about a member's own payment were never cached.
> - Hit rate and stale answers were counted every day.

---

## 3. Keeping Answers Fresh

A cached answer can be used only when all checks pass.

![A cached answer is fresh only when it is younger than its time limit and comes from the same data version and is not a personal question](../images/aad-response-caching/fresh.png)

*All three checks must pass.*

| Method | How It Works | Weakness |
|---|---|---|
| Time to live | Expire after a set time | Stale until the time passes |
| Version check | Expire when data changes | Needs a version from the data |
| Event clear | Clear keys when an update event arrives | Missed events leave old answers |
| No cache | Always ask the model | Costly for repeats |

> **Golden Rule**
> 
> Tie cached answers to the version of the data behind them. A time limit alone will serve old answers whenever the data changes early.

---

## 4. Building Good Keys

The key decides which questions count as the same.

- **Lowercase and strip punctuation:** So Rate? and rate match.
- **Drop filler words:** Please and today and what is.
- **Sort words when order does not matter:** jowar rate and rate jowar match.
- **Include context that changes the answer:** Language and market and date.
- **Include the model and prompt version:** When you change the system prompt or the model the old answers were written under different rules. Put both in the key so a change starts a fresh cache.
- **Be careful with meaning based matching:** Jowar rate and bajra rate are close in meaning but have different answers.

Word based keys only match questions that use the same words. A **semantic cache** goes further. It turns each question into an embedding and returns a stored answer when a new question is close enough in meaning. This catches far more repeats such as bhav of jowar and jowar price. The risk is the similarity threshold. Set it too loose and a question about bajra gets the jowar answer. Start strict and check a sample of hits by hand before loosening it.

You rarely build the store yourself. A shared cache usually lives in Redis where each key can carry its own expiry time. LangChain also has a built in exact match cache that you switch on with `set_llm_cache(InMemoryCache())` from `langchain_core`. The rules in this lesson about keys and freshness and privacy still decide whether such a cache is safe.

---

## 5. What Never to Cache

Some answers must always be fresh or kept private to one person.

- **Personal answers:** Payments and orders and account details.
- **Answers from tools with side effects:** Bookings and payments.
- **Fast changing data:** Live prices or seat counts unless the time limit is tiny.
- **Answers that depend on who asks:** Permissions and roles.
- **Low quality answers:** Do not keep an answer that users marked wrong.

---

## 6. Response Caching in Python

This example sends 600 questions to a rate agent across one day. Most ask about six crops in four wordings and some ask about a member's own payment. The rates change at minute 300. Three setups are compared. These are no cache and a cache with an eight hour time limit and the same cache with a version check.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Each minute stands for one question and the cost per call is a made up figure.

```python
import random
import re

CROPS = ["jowar", "tur", "soybean", "gram", "wheat", "bajra"]
FORMS = ["what is today's {c} rate", "Today {c} rate?", "{c} rate today please", "rate of {c} today"]
PERSONAL = "when will my payment for lot {n} come"
COST_PER_CALL = 0.9


class Market:
    def __init__(self):
        self.version = 1
        self.rates = {c: 2000 + 150 * i for i, c in enumerate(CROPS)}

    def update(self):
        self.version += 1
        self.rates = {c: r + 40 for c, r in self.rates.items()}


def normalize(q):
    q = re.sub(r"[^a-z ]", "", q.lower())
    words = sorted(w for w in q.split() if w not in {"what", "is", "of", "please", "todays", "today", "the"})
    return " ".join(words)


def is_personal(q):
    return "my " in q.lower()


class Cache:
    def __init__(self, ttl, follow_version):
        self.ttl = ttl
        self.follow_version = follow_version
        self.store = {}
        self.hits = self.misses = self.stale = 0

    def ask(self, q, minute, market):
        if is_personal(q):
            self.misses += 1
            return "personal answer"
        key = normalize(q)
        entry = self.store.get(key)
        if entry:
            fresh = minute - entry["minute"] < self.ttl
            if self.follow_version and entry["version"] != market.version:
                fresh = False
            if fresh:
                self.hits += 1
                crop = next(c for c in CROPS if c in key)
                if entry["answer"] != market.rates[crop]:
                    self.stale += 1
                return entry["answer"]
        self.misses += 1
        crop = next(c for c in CROPS if c in key)
        answer = market.rates[crop]
        self.store[key] = {"answer": answer, "minute": minute, "version": market.version}
        return answer


def questions(rng, n=600):
    out = []
    for i in range(n):
        if rng.random() < 0.1:
            out.append(PERSONAL.format(n=rng.randint(100, 999)))
        else:
            crop = rng.choices(CROPS, weights=[40, 25, 15, 10, 6, 4])[0]
            out.append(rng.choice(FORMS).format(c=crop))
    return out


def run(name, cache):
    rng = random.Random(9)
    market = Market()
    qs = questions(rng)
    for i, q in enumerate(qs):
        minute = i
        if minute == 300:
            market.update()
        if cache is None:
            continue
        cache.ask(q, minute, market)
    if cache is None:
        print(f"{name:<28} model calls {len(qs):>4}  cost Rs {len(qs) * COST_PER_CALL:>6.1f}  stale answers 0")
        return
    print(
        f"{name:<28} model calls {cache.misses:>4}  cost Rs {cache.misses * COST_PER_CALL:>6.1f}"
        f"  stale answers {cache.stale}  hit rate {cache.hits / len(qs):.0%}"
    )


def main():
    print("600 questions in a day with a rate update at minute 300")
    print("Key examples:", normalize("What is today's jowar rate"), "|", normalize("rate of jowar today"))
    print()
    run("No cache", None)
    run("Cache 8 hours", Cache(ttl=480, follow_version=False))
    run("Cache 8 hours plus version", Cache(ttl=480, follow_version=True))


main()
```

### 6.2 What You Will See

Save the file as response_caching.py and run `python response_caching.py`.

```text
600 questions in a day with a rate update at minute 300
Key examples: jowar rate | jowar rate

No cache                     model calls  600  cost Rs  540.0  stale answers 0
Cache 8 hours                model calls   69  cost Rs   62.1  stale answers 164  hit rate 88%
Cache 8 hours plus version   model calls   69  cost Rs   62.1  stale answers 0  hit rate 88%
```

### 6.3 How the Code Works

1. **normalize.** Lowercases and strips punctuation and filler and sorts the words.
2. **is_personal.** Spots questions about the asker's own data.
3. **Cache.ask.** Returns a fresh stored answer or asks the market and stores the result.
4. **follow_version.** Makes answers from an older rate table count as misses.
5. **run.** Counts model calls and cost and stale answers for each setup.

Look at the results. Both caches cut model calls from 600 to 69 and the cost from Rs 540 to about Rs 62. Most of the remaining calls were the 57 personal questions which were never cached. The plain eight hour cache gave 164 stale rates after the rates changed at noon. With the version check it gave none for the same cost. The version cache spent its extra six calls right after the update while the plain cache spent them only when its eight hours ran out.

The `is_personal` check that looks for the word my is only a stand in. Members can ask about their own lot without that word. In a real agent decide by route instead. Any question that calls a tool with the member id or reads that member's records skips the shared cache.

### 6.4 Try These Changes Yourself

1. Add a second rate update at minute 450.
2. Remove the sorting of words and see the hit rate fall.
3. Cache personal questions by mistake and print what one member would see.

---

## 7. Common Mistakes

These mistakes turn savings into wrong answers.

### 7.1 Mistakes Teams Make

- Only a time limit with no link to data changes.
- Caching answers about one person and showing them to another.
- Keys so loose that different questions share an answer.
- Keys so strict that repeats never match.
- Caching answers from tools that book or pay.
- No count of hits and stale answers.

> **Golden Rule**
> 
> Never put personal answers in a shared cache. One mixed up key can show one member's payment to another.

---

## 8. Interview Questions

These questions check whether you understand response caching.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is response caching? | Reusing a stored answer for a repeated question. |
| What is a cache key? | A normalized form of the question. |
| Why is a time limit alone risky? | Data may change before it runs out. |
| What is a version check? | Treat answers from older data as misses. |
| What should never be cached? | Personal answers and side effect results. |
| Why be careful with meaning based keys? | Similar questions can need different answers. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Normalize questions into keys.
- Tie answers to data versions.
- Never cache personal answers.
- Count hits and stale answers.
- Keys must be neither too loose nor too strict.

### 9.2 What Comes Next

Even when answers differ the start of every prompt is often the same. The next lesson **Prompt Caching** covers reusing that shared part.

