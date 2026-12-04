# Prompt Caching

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-prompt-caching

Agent prompts are often very large. They carry thousands of tokens of rules and tool descriptions and examples. That part is the same in every call. Only the last part changes such as the user and the question. Many model providers offer **prompt caching** for this situation. When a new prompt starts with exactly the same text as a recent one the provider reuses its earlier work on that shared start. Those cached tokens are billed at a small part of the normal price and the reply starts sooner. The catch is that the match must be exact from the very first token. One changing word at the top breaks the cache for everything after it.

![Stable rules and tools go first. Changing details go at the end. The provider stores the shared start. The next call reads it at a low price. Long prompts become cheaper and faster](../images/aad-prompt-caching/overview.png)

*Same start means a cheaper call.*

This lesson covers how prompt caching works and how to lay out prompts so it can work. It also covers what breaks it. A Python example then sends 200 land record questions with two prompt layouts and compares the cost.

---

## 1. Understanding Prompt Caching

These words describe how providers reuse prompt work.

- **Prompt caching:** A provider reusing work on a prompt start it has seen recently.
- **Prefix:** The start of a prompt up to some point.
- **Cache write:** The first call that stores a prefix. Some providers price it a little above normal input and others charge nothing extra.
- **Cache read:** A later call that reuses it. Priced far below normal.
- **Cache lifetime:** How long an unused prefix stays stored. It is often a few minutes and some providers sell a longer option.
- **Cache breakpoint:** A marker some providers use to say where the stable part ends.

> 💡 **Think of It Like This**
> 
> Think of a clerk at the land records office in Dharashiv who explains the same long set of rules to every visitor before answering their question. A smart clerk prints the rules once and hands over the printed sheet. Then she only speaks about the visitor's own survey number.
> 
> If she wrote each visitor's name at the top of the sheet she would have to print a new sheet every time.
> 
> **The printed sheet is the cached prefix. The name at the top is the changing detail that breaks it.**

---

## 2. A Real Story: The Timestamp at the Top

Dharashiv is a district headquarters in the Marathwada region of Maharashtra. It was called Osmanabad until 2023 and is close to the Tuljapur temple.

### 2.1 The Setup

A setu centre in Dharashiv ran an agent that answered citizens about land records and mutation status. Its prompt held more than ten thousand tokens of rules and tool descriptions. Centre head Mahesh Shinde turned on prompt caching after reading that it could cut costs by ninety percent. Developer Priyanka Gore built the prompt with the current time and the citizen id as the first line so the model always knew them.

### 2.2 What Went Wrong

The bill went up instead of down. Every prompt began with a different time and id so the provider never found a shared start. Each call paid to store a new prefix and nothing was ever read back.

Mahesh asked whether caching was a trick.

![The clock time and citizen id sat at the very top. Every prompt started differently. The provider never found a shared start. Calls paid full price and extra write charges](../images/aad-prompt-caching/miss.png)

*One changing line broke the cache.*

### 2.3 Fixing the Layout

Priyanka reordered the prompt.

> 💡 **Step by Step**
> 
> - Rules went first and never changed between calls.
> - Tool descriptions came next in a fixed order.
> - Time and citizen id moved below them.
> - The question came last.
> - Usage reports showed cached tokens on almost every call.
> - The bill fell to about a tenth of the old one.

---

## 3. Laying Out a Cache Friendly Prompt

Order the prompt from most stable to most changing.

![System rules then tool descriptions then fixed examples then time and user details and finally the question](../images/aad-prompt-caching/layout.png)

*Stable parts first and changing parts last.*

| Part | Changes | Place |
|---|---|---|
| System rules | Rarely | First |
| Tool descriptions | When tools change | Second in a fixed order |
| Fixed examples | Rarely | Third |
| Retrieved documents | Per question | After stable parts |
| Time and user | Every call | Near the end |
| Question | Every call | Last |

> **Golden Rule**
> 
> Never put the time or the user id at the start of a prompt. Anything that changes per call belongs after the stable part.

Providers switch caching on in two ways. OpenAI caches long prompts automatically and reports the reused part in `usage.prompt_tokens_details.cached_tokens`. Anthropic asks you to mark the end of the stable part with a `cache_control` breakpoint. Its usage then shows `cache_creation_input_tokens` for a write and `cache_read_input_tokens` for a read. The sketch below marks the rules as the cached prefix. It needs an API key so run it only on your own account. Use any current model name in place of the one shown.

```python
import anthropic

RULES = "Rules for 7/12 extracts and mutation entries and fees. " * 400

client = anthropic.Anthropic()


def ask(citizen, question):
    response = client.messages.create(
        model="claude-sonnet-4-5",
        max_tokens=300,
        system=[
            {
                "type": "text",
                "text": RULES,
                "cache_control": {"type": "ephemeral"},
            }
        ],
        messages=[{"role": "user", "content": f"Citizen {citizen}. {question}"}],
    )
    usage = response.usage
    print("written to cache", usage.cache_creation_input_tokens)
    print("read from cache ", usage.cache_read_input_tokens)
    print("normal input    ", usage.input_tokens)
    return response.content[0].text


print(ask("C214", "Is the mutation for survey 214 approved?"))
```

Call `ask` twice within a few minutes. The first call shows the rules as written to cache. The second shows them as read from cache and only the short citizen line as normal input.

---

## 4. What Breaks the Cache

Small changes in the stable part cause misses.

- **Changing text at the top:** Time and ids and greetings.
- **Tools in a random order:** Building the tool list in a different order each time.
- **Small edits to rules:** Each edit starts a new cache.
- **Long gaps:** The stored prefix expires after a few minutes without use.
- **Short prompts:** Providers often cache only prompts above a minimum length.

---

## 5. Prompt Caching and Response Caching

The two ideas save money in different ways.

| Point | Response Caching | Prompt Caching |
|---|---|---|
| What is reused | The whole answer | Work on the prompt start |
| Model still called | No | Yes |
| Works for different questions | No | Yes |
| Where it lives | Your own store | At the provider |
| Main risk | Stale answers | Layout that never matches |

---

## 6. Prompt Caching in Python

This example builds a small stand in for a provider cache. It remembers each prompt prefix for five minutes and prices cached reads and cache writes and plain input differently. Two hundred questions arrive within one hour. The first layout puts the clock time and the id at the top. The second puts them after the rules and tools. A third line shows the cost with no caching at all.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The prices follow a common pattern where writes cost a little more than normal input and reads cost a tenth. They are made up for teaching.

```python
import hashlib
import random

RULES = "land record rules " * 3000
TOOLS = "tool schemas for 7/12 extract and mutation status and fee lookup " * 150
PRICE = {"input": 3.0, "cache_write": 3.75, "cache_read": 0.30}
TTL = 5


def tok(text):
    return len(text.split())


class Provider:
    def __init__(self):
        self.cache = {}

    def call(self, parts, minute):
        prefix = ""
        best = 0
        cut = 0
        for i, part in enumerate(parts):
            prefix += part
            key = hashlib.sha256(prefix.encode()).hexdigest()
            seen = self.cache.get(key)
            if seen is not None and minute - seen <= TTL:
                best = sum(tok(p) for p in parts[: i + 1])
                cut = i + 1
        total = sum(tok(p) for p in parts)
        prefix = ""
        for i, part in enumerate(parts[:-1]):
            prefix += part
            self.cache[hashlib.sha256(prefix.encode()).hexdigest()] = minute
        written = sum(tok(p) for p in parts[cut:-1])
        fresh = total - best - written
        cost = (best * PRICE["cache_read"] + written * PRICE["cache_write"] + fresh * PRICE["input"]) / 1_000_000
        return best, total, cost


def build(layout, minute, citizen, question):
    stamp = f"Time now 2026-11-27 10:{minute:02d}. Citizen {citizen}. "
    if layout == "changing first":
        return [stamp, RULES, TOOLS, question]
    return [RULES, TOOLS, stamp, question]


def main():
    rng = random.Random(2)
    calls = [(m, f"C{rng.randint(100, 999)}") for m in sorted(rng.choices(range(60), k=200))]
    print(f"Stable part {tok(RULES) + tok(TOOLS)} tokens  calls {len(calls)} in one hour")
    print()
    for layout in ("changing first", "stable first"):
        provider = Provider()
        cached = total = 0
        cost = 0.0
        for minute, citizen in calls:
            parts = build(layout, minute, citizen, "Is the mutation for survey 214 approved?")
            c, t, k = provider.call(parts, minute)
            cached += c
            total += t
            cost += k
        print(f"{layout:<15} cached share {cached / total:>4.0%}  input cost Rs {cost * 85:>6.2f}")
    no_cache = sum(tok(p) for p in build("stable first", 0, "C100", "x")) * len(calls) * PRICE["input"] / 1_000_000 * 85
    print(f"{'no caching':<15} cached share   0%  input cost Rs {no_cache:>6.2f}")


main()
```

### 6.2 What You Will See

Save the file as prompt_caching.py and run `python prompt_caching.py`.

```text
Stable part 10650 tokens  calls 200 in one hour

changing first  cached share   0%  input cost Rs 679.68
stable first    cached share  99%  input cost Rs  58.18
no caching      cached share   0%  input cost Rs 543.51
```

### 6.3 How the Code Works

1. **Provider.call.** Finds the longest stored prefix that is still fresh and prices the call.
2. **cache.** Stores a hash of each prefix with the minute it was last seen.
3. **build.** Makes a prompt with changing details first or after the stable parts.
4. **PRICE.** Plain input and cache write and cache read prices.
5. **main.** Sends 200 calls with each layout and prints cached share and cost.

Look at the three lines. With changing details first nothing was ever cached and the cost was about Rs 680. That is more than the Rs 544 with no caching because every call paid the write price. With stable parts first 99 percent of input tokens were cached and the cost fell to about Rs 58. On a provider with no write charge the bad layout would cost the same as no caching. It would still save nothing.

### 6.4 Try These Changes Yourself

1. Spread the calls over five hours and see the cached share fall.
2. Shuffle the tool text on each call and see what happens.
3. Change one word in the rules halfway through the hour.

---

## 7. Common Mistakes

These mistakes stop prompt caching from working.

### 7.1 Mistakes Teams Make

- Putting time and user details at the top.
- Building tool lists in a changing order.
- Editing rules often in small ways.
- Assuming caching works without checking the usage report.
- Expecting hits after long quiet periods.
- Confusing prompt caching with response caching.

> **Golden Rule**
> 
> Check the cached token count in the provider's usage data after every prompt change. It is the only proof that caching is working.

---

## 8. Interview Questions

These questions check whether you understand prompt caching.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is prompt caching? | Reusing provider work on a shared prompt start. |
| How must prompts match? | Exactly from the first token. |
| Where do changing details go? | After the stable parts. |
| Why can caching raise costs? | Writes cost extra when nothing is read back. |
| What makes a stored prefix expire? | Not being used for a few minutes. |
| How do you know caching works? | Check cached tokens in usage data. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Stable parts first and changing parts last.
- Keep tool order fixed.
- Avoid small edits to the stable part.
- Watch the cached token count.
- Prompt caching still calls the model.

### 9.2 What Comes Next

Agents that search documents also spend on embeddings. The next lesson **Embedding Caching** covers storing those vectors for reuse.

