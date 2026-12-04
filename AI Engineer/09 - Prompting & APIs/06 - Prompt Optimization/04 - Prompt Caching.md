# Prompt Caching

*AI Engineer › Prompting & APIs › Prompt Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-caching

The previous lesson covered prompt compression shrinking a prompt's length. This lesson covers prompt caching a complementary technique: reusing the processing already done for a repeated unchanged portion of a prompt rather than reprocessing it from scratch every time.

![The same long system prompt sent repeatedly cached by the provider after the first request resulting in later requests skipping reprocessing of that fixed content](../images/prompt-caching/1785882896370-177213275.png)

*This is exactly what prompt caching does: letting a provider skip reprocessing a fixed repeated portion of a prompt on every subsequent request.*

---

## 1. Introduction

### 1.1 What is it?

Prompt caching means a provider remembers and reuses the processing already done for a fixed repeated portion of a prompt. It avoids reprocessing that portion on every later request. What is stored is not your text but the model's internal attention state for those tokens. This is often called the KV cache.

### 1.2 Why does it exist?

Prompt caching exists because many applications send the same long fixed content like system instructions repeatedly. Reprocessing that identical content every single time wastes compute and money.

### 1.3 Why should you learn it?

For applications sending a long stable prefix repeatedly caching can meaningfully reduce both cost and latency with very little implementation effort.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher who has already explained the same standing classroom rules many times does not need to re-explain them from scratch every single day just refer back to what students already know. Prompt caching lets a provider skip re-processing familiar unchanged content the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's application sent a very long fixed system prompt with every request paying full processing cost for that identical content every single time. Enabling prompt caching cut their cost noticeably without any change to the actual prompt content.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Prompt compression covered in the previous lesson shrinks a prompt's length directly. Prompt caching instead avoids reprocessing content that is already as compressed as it needs to be but simply gets repeated often.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt caching | Reusing processing already done for a repeated unchanged prompt portion |
| Prefix | The fixed leading portion of a prompt that stays identical across requests |
| Cache hit | A request that reuses previously cached prompt content |
| Cache miss | A request whose prefix was not in the cache so it was processed fully |
| Cache write | The first request that processes the prefix and stores it. Some providers charge extra for this |
| TTL | Time to live. How long a cached prefix stays available without being used |

### 3.2 Fundamental principles

With no caching the full prompt gets reprocessed on every single request. With prompt caching the fixed portion is processed once and later requests only process the new content.

![No caching reprocessing the full prompt every single request compared with prompt caching caching the fixed portion and only processing new content](../images/prompt-caching/1785882900867-33046808.png)

*This comparison shows exactly why prompt caching produces real savings for any application sending repeated unchanged content.*

The match is exact and works from the start of the prompt. The provider compares your new prompt token by token with what it has stored. Reuse stops at the first token that differs. So one changed word near the top breaks the cache for everything after it. This is why tools and system instructions and long documents go first and the user's question goes last.

Providers handle this in two ways. OpenAI caches long prompts automatically once they cross a minimum length of about 1,024 tokens. Anthropic asks you to mark where the cacheable part ends with a cache_control setting. Gemini offers both implicit caching and explicit cached content objects. Cached tokens are billed at a discount. The exact discount and minimum length and TTL differ by provider and model so check the current docs before you plan savings.

### 3.3 Important components

- A stable prefix the fixed portion of a prompt that stays identical across requests.
- Provider-level caching support storing and reusing the processed version of that prefix.
- Variable content the part of the prompt that genuinely differs per request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the fixed repeated part of a prompt.
> - Structure the prompt so that part stays identical.
> - The provider caches it after the first occurrence.
> - Later requests reuse the cache cutting cost and latency.

### 4.2 Internal processing

When a request arrives the provider computes a key from the first part of the prompt and looks for stored attention state that matches. On a hit the model skips recomputing those tokens and starts work at the first new token. That saves compute and also cuts the time to the first output token for long prompts. On a miss the full prompt is processed and the prefix may be stored for the next request. Unused entries expire after their TTL. Anthropic's default is five minutes and each hit resets the timer.

![Identifying the fixed repeated part of a prompt structuring it to stay identical provider caching it after the first occurrence later requests reusing the cache](../images/prompt-caching/1785882902868-396177679.png)

*This flow is exactly the practical process behind getting real cost and latency savings from prompt caching support.*

### 4.3 Data flow

Prompt caching helps most for long fixed system instructions repeated reference documents or context and high-volume applications reusing the same prefix.

![Where prompt caching helps most including long fixed system instructions repeated reference documents or context and high-volume applications reusing the same prefix](../images/prompt-caching/1785882906605-333677437.png)

*Recognizing these situations is exactly what tells you when prompt caching is worth structuring a prompt around.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application sending many requests with a shared prefix has that shared unchanged portion cached by the provider. Only the varying part of each request gets freshly processed producing lower cost and latency across the whole request volume.

![An application sending many requests with a shared prefix provider caching the shared unchanged portion only the varying part freshly processed lower cost and latency across the whole volume](../images/prompt-caching/1785882908902-293423114.png)

*This end-to-end view is exactly how prompt caching produces real compounding savings for an application with a stable repeated prefix.*

### 5.2 Component interaction

- The next lesson covers token optimization which looks at reducing token usage overall.
- This connects to prompt compression in the previous lesson. Compression changes the text while caching keeps it fixed so a long stable prefix may be cheaper to cache than to cut.
- It also connects to the Anthropic APIs module later in this course where cache_control is used in real calls.

### 5.3 Scalability considerations

Prompt caching savings scale directly with request volume making it especially valuable for high-traffic applications with a stable repeated prefix.

### 5.4 Where it fits in production

Production applications with long stable system instructions commonly structure their prompts specifically to maximize caching benefits.

---

## 6. Examples

### 6.1 Beginner example

A chatbot sends the same long system instruction with every user message. The instruction sits at the start and the user message sits at the end. After the first call the instruction is read from the cache on every later call within the TTL.

### 6.2 Intermediate example

A document analysis tool puts a 50,000 token contract at the start of every prompt and only the question at the end changes. A user asks 20 questions within a few minutes. The code below uses Anthropic's published pricing multipliers for a five minute cache at the time of writing. A cache write costs 1.25 times the base input price and a cache read costs 0.1 times.

```python
doc_tokens = 50_000
questions = 20
write_multiplier = 1.25
read_multiplier = 0.10

no_cache = doc_tokens * questions
with_cache = doc_tokens * write_multiplier + doc_tokens * read_multiplier * (questions - 1)

print(f"Without caching: {no_cache:,.0f} token units billed")
print(f"With caching: {with_cache:,.0f} token units billed")
print(f"Saving on the document part: {(1 - with_cache / no_cache) * 100:.0f}%")
```

Output:

```text
Without caching: 1,000,000 token units billed
With caching: 157,500 token units billed
Saving on the document part: 84%
```

The first question pays a little extra to write the cache. Every later question reads the contract at a tenth of the price. If the user asked only one question caching would cost slightly more so caching pays off only when the same prefix is reused.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform puts its long system instruction and knowledge base excerpt first and the customer's question last. Its logs show the share of input tokens served from the cache for each request. When that share suddenly drops the team knows something in the prefix started changing.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script shows why prompt order matters. It builds prompts in two ways and counts how many leading tokens two different requests share. Only the shared leading tokens can come from the cache.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")

STABLE_PREFIX = (
    "You are a customer support assistant for a software company in Bengaluru. "
    "Follow the tone guidelines and the escalation policy below strictly.\n"
    + "\n".join(f"Rule {n}: handle case type {n} as described in the support handbook." for n in range(1, 41))
)


def cache_friendly_prompt(question):
    return f"{STABLE_PREFIX}\n\nCustomer question: {question}"


def cache_breaking_prompt(question, time_now):
    return f"Current time: {time_now}\n{STABLE_PREFIX}\n\nCustomer question: {question}"


def shared_prefix_tokens(first, second):
    a, b = enc.encode(first), enc.encode(second)
    shared = 0
    for x, y in zip(a, b):
        if x != y:
            break
        shared += 1
    return shared, len(a)


q1 = "How do I reset my password?"
q2 = "Why was I charged twice this month?"

shared, total = shared_prefix_tokens(cache_friendly_prompt(q1), cache_friendly_prompt(q2))
print(f"Stable prefix first: {shared} of {total} tokens shared")

shared, total = shared_prefix_tokens(
    cache_breaking_prompt(q1, "10:15:02"), cache_breaking_prompt(q2, "10:15:09")
)
print(f"Timestamp first: {shared} of {total} tokens shared")
```

Output:

```text
Stable prefix first: 667 of 674 tokens shared
Timestamp first: 8 of 684 tokens shared
```

Putting the timestamp first leaves only 8 shared tokens so almost nothing can be reused. With a real API this prefix would also need to cross the provider's minimum cacheable length. Here is how a cached call looks with the Anthropic Python SDK. The usage fields tell you how many tokens were written to or read from the cache.

```python
import anthropic

LONG_POLICY_TEXT = open("support_handbook.txt").read()

client = anthropic.Anthropic()

response = client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=500,
    system=[
        {
            "type": "text",
            "text": LONG_POLICY_TEXT,
            "cache_control": {"type": "ephemeral"},
        }
    ],
    messages=[{"role": "user", "content": "Why was I charged twice this month?"}],
)

print("Written to cache:", response.usage.cache_creation_input_tokens)
print("Read from cache:", response.usage.cache_read_input_tokens)
print("Not cached:", response.usage.input_tokens)
```

With the OpenAI SDK caching is automatic. You only read the cached token count from the usage object.

```python
from openai import OpenAI

LONG_POLICY_TEXT = open("support_handbook.txt").read()

client = OpenAI()

response = client.responses.create(
    model="gpt-5-mini",
    instructions=LONG_POLICY_TEXT,
    input="Why was I charged twice this month?",
)

print("Cached input tokens:", response.usage.input_tokens_details.cached_tokens)
```

### 7.2 Code explanation

- STABLE_PREFIX is the fixed instruction text. cache_friendly_prompt keeps it at the very start so every request shares it.
- cache_breaking_prompt puts a timestamp before the prefix. The first tokens now differ between requests so the cache cannot be reused.
- shared_prefix_tokens counts matching tokens from the start using a real tokenizer. This is the same rule providers use for cache matching.
- In the Anthropic example cache_control marks the end of the cacheable block. In the OpenAI example usage.input_tokens_details.cached_tokens shows how much was served from the cache.

### 7.3 Best coding practices

- Place fixed unchanging content at the start of a prompt and variable content at the end to maximize caching effectiveness.
- Avoid making small unnecessary changes to the stable prefix since any change invalidates the cache.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The Anthropic SDK with cache_control on system and tool and message blocks. This is covered in the Anthropic APIs module.
- The OpenAI SDK where caching is automatic and the usage object reports cached tokens. The prompt_cache_key parameter can help route requests that share a long prefix together.
- The Google Gen AI SDK for Gemini which can create explicit cached content with a TTL.

### 8.2 Frameworks

LangChain and similar frameworks covered in the Frameworks and Tools module pass provider options such as cache_control through to the underlying API. They do not cache on their own unless you add a separate response cache.

### 8.3 Tools

Observability tools such as Langfuse and LangSmith and the provider usage dashboards show cached token counts so you can measure the real saving.

### 8.4 When to use each

Use prompt caching for any application with a genuinely stable repeated prefix sent across many requests especially at high volume.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Caching directly reduces cost and latency for the cached repeated portion of a prompt.
- It requires minimal implementation effort beyond thoughtful prompt structuring.

### 9.2 Drawbacks

- Not every provider supports prompt caching in the same way limiting portability across providers.
- Any change to the cached prefix invalidates the cache requiring reprocessing.

### 9.3 Trade-offs

Prompt caching trades some prompt structuring discipline for meaningful cost and latency savings on high-volume repeated content.

### 9.4 Common mistakes

- Placing variable content before the stable prefix breaking the caching benefit entirely.
- Making frequent small tweaks to a supposedly stable prefix unintentionally invalidating the cache repeatedly.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice structures prompts with stable content first and variable content last specifically to take advantage of provider caching.

### 10.2 Optimization techniques

Keep the stable prefix genuinely stable changing it deliberately and infrequently since every change resets the cache.

### 10.3 Performance recommendations

Monitor cache hit rates where the provider exposes them confirming the caching strategy is actually delivering the expected savings.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini API supports implicit caching on recent models and explicit context caching where you create a cache with a TTL and pay a storage fee for it.

### 11.2 OpenAI

OpenAI's API automatically caches prompt prefixes of about 1,024 tokens or more and reports cached_tokens in the usage object. Cached input tokens are billed at a discount.

### 11.3 Anthropic

Anthropic's Messages API uses explicit cache_control breakpoints. Cache writes cost more than normal input and cache reads cost much less. A five minute TTL is the default and a one hour option is available.

### 11.4 vLLM and SGLang

Open source serving engines do the same thing for self hosted models. vLLM has automatic prefix caching and SGLang uses RadixAttention to share cached prefixes across requests.

### 11.5 Amazon

Amazon Bedrock supports prompt caching for supported models such as Claude and Amazon Nova using cache checkpoints in the request.

### 11.6 Microsoft

Azure OpenAI supports prompt caching on supported models in the same automatic way as OpenAI's API and reports cached tokens in the usage data.

### 11.7 Production architecture

A typical production architecture structures prompts deliberately to maximize caching placing stable content first and monitoring cache effectiveness.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small prompt builder structured to maximize caching with a stable prefix and variable content clearly separated.

### 12.2 Step-by-step implementation

1. Identify a stable reusable portion of a prompt for a chosen task.
2. Structure the prompt with that stable portion first.
3. Add variable content after the stable prefix.
4. Generate several prompts and confirm the prefix stays identical across all of them.

### 12.3 Production-ready approach

A production-ready approach structures prompts deliberately for caching keeps the stable prefix genuinely stable and monitors actual cost savings.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an unintentional small change to the stable prefix like a timestamp or dynamic value accidentally embedded early in the prompt silently breaking caching.

### 13.2 Debugging techniques

When caching benefits seem lower than expected review the prompt structure carefully for any accidental variability in what should be the stable prefix.

### 13.3 Monitoring

Monitor cache hit rates and actual cost over time confirming the caching strategy continues to deliver real savings as the prompt evolves.

### 13.4 Logging

Log whether each request achieved a cache hit where the provider exposes that information helping diagnose caching effectiveness.

### 13.5 Security

Cached attention state is kept on the provider side for the TTL. Providers state that caches are not shared across organisations. Still check your provider's data retention terms for sensitive content and remember that a cache hit can make a response slightly faster which is visible from timing.

### 13.6 Cost optimization

Prompt caching is one of the most direct cost levers for applications with a stable repeated prefix and often needs little code change. Watch the cache write cost though. A prefix that is rarely reused within the TTL can cost more with caching than without.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt caching reuses processing already done for a fixed repeated prompt portion.
- It reduces cost and latency significantly for applications sending a stable repeated prefix.
- Structuring prompts with stable content first and variable content last is essential for taking advantage of it.

### 14.2 Important points to remember

- Place stable content first variable content last to maximize caching.
- Keep the stable prefix genuinely unchanged to avoid invalidating the cache.
- The next lesson covers token optimization a broader look at reducing token usage overall.

### 14.3 Quick revision

Prompt caching reuses processing for a fixed repeated prompt portion reducing cost and latency significantly for high-volume applications with a stable prefix. The next lesson covers token optimization a broader look at reducing token usage overall.

