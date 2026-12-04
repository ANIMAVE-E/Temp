# Cost Optimization

*AI Engineer › Orchestration Frameworks › Production Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/cost-optimization

This lesson covers cost optimization for LLM applications such as chatbots and RAG systems and agents. It brings together techniques like prompt caching and token reduction and right sized model choice into one measure first strategy for reducing the overall expense of running the system.

![Operational cost reduced while keeping performance acceptable giving efficient sustainable operation](../images/cost-optimization/1785845496400-457751715.png)

*This is exactly what cost optimization does: it reduces spend without sacrificing the performance users actually need.*

---

## 1. Introduction

### 1.1 What is it?

Cost optimization systematically reduces the overall expense of running an LLM application without letting answer quality fall below an agreed level. It draws on techniques like caching and token reduction and right sized model selection and batching.

### 1.2 Why does it exist?

Cost optimization exists because LLM applications have real ongoing costs that grow with every user. A RAG system for example pays for embeddings and vector storage and retrieval and generation. Unmanaged cost can make a product unprofitable even when users love it.

### 1.3 Why should you learn it?

Cost optimization ties together the efficiency techniques from this module and from the rest of the course into a clear plan. Engineers who can explain what each request costs and how to cut it are trusted with production systems.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A household reviewing its monthly bills identifies which expenses are actually largest before deciding where to cut back rather than guessing. Cost optimization for an LLM application starts with this same measure-first approach.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support assistant's monthly bill keeps growing as usage scales. The team is unsure which part is actually driving the expense. Cost optimization solves this by measuring cost per component and per feature first and then applying targeted reductions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without deliberate cost optimization an LLM application's expense can grow faster than its revenue. This is common when every request goes to the largest model with the full context and no caching.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cost optimization | Systematically reducing the overall expense of running a system while keeping quality acceptable |
| Cost driver | A specific component or operation contributing significantly to total cost |
| Cost per request | Input tokens times input price plus output tokens times output price plus any fixed costs shared across requests |
| Model tiering | Using different sized models based on query difficulty to balance cost and quality |
| Model routing | The logic that decides which model tier handles each request |
| Batch processing | Sending non urgent jobs through a provider's batch API at a lower price in exchange for slower results |

### 3.2 Fundamental principles

LLM application costs come from a few sources. For a RAG system they are embedding API calls and vector database storage and compute and language model generation calls. Agents add the cost of many model calls and tool calls per task. In most apps generation is by far the largest share.

![RAG cost sources including embedding API calls vector database storage and compute and language model generation calls](../images/cost-optimization/1785798218290-900015528.png)

*Understanding these distinct cost sources is exactly the starting point for targeted effective cost optimization rather than guessing where to cut.*

The biggest levers are usually these. Pick the smallest model that passes your test set. Cache what repeats using prompt caching for shared prefixes and a response cache for repeated questions. Send fewer tokens by trimming context and history. Ask for shorter output since output tokens cost more. Move offline work such as nightly summaries to a batch API which OpenAI and Anthropic both offer at about half the normal price. Finally put limits in place such as per user quotas and budget alerts so one runaway loop cannot burn the monthly budget.

### 3.3 Important components

- Cost measurement that breaks down expense by component and by feature to find the biggest drivers.
- Optimization techniques such as caching and compression and batching.
- Model and retrieval sizing that matches resource use to actual query difficulty.
- A quality check on a fixed test set so every saving is proven not to hurt answers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Measure cost broken down by component such as embeddings and storage and retrieval and generation.
> - Identify the largest cost drivers specific to the application.
> - Apply targeted optimizations such as caching or model tiering to these specific drivers.
> - Re-measure regularly confirming optimizations actually reduce cost as expected.

### 4.2 Internal processing

Each lever cuts a different part of the bill. Prompt caching cuts the price of repeated input. A response cache removes the model call entirely for repeated questions. Compression and smaller retrieval cut input tokens. Right sized models lower the price per token for easy requests. Together these combine into a large overall reduction.

![Caching covered earlier cutting repeats compression covered in earlier module and right-sized models and retrieval combining into cost reduction](../images/cost-optimization/1785798219726-533359280.png)

*This combination of techniques covered throughout this course is exactly what a comprehensive cost optimization strategy draws upon.*

### 4.3 Data flow

A simple query gets routed to a cheaper smaller model while a complex query gets routed to a more capable more expensive model matching cost to actual need.

![A simple query routing to a cheaper smaller model and a complex query routing to a more capable more expensive model](../images/cost-optimization/1785798221392-219101827.png)

*This tiered routing directly applies the adaptive RAG concept covered in an earlier module specifically as a cost optimization strategy.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Measuring cost per component first lets a team optimize the actual biggest cost driver rather than guessing or optimizing something that barely matters.

![Measuring cost per component first to optimize the actual biggest cost driver](../images/cost-optimization/1785798222859-7210099.png)

*This measure-first principle is exactly what ensures cost optimization effort gets spent where it will actually make the largest difference.*

### 5.2 Component interaction

- Cost optimization draws on prompt caching and prompt compression and token optimization from this module.
- It uses routing ideas such as adaptive RAG to send easy queries to cheaper paths.
- Latency optimization covered in the next lesson often overlaps with cost optimization since fewer tokens and smaller models also make responses faster.

### 5.3 Scalability considerations

Cost optimization becomes increasingly important as usage scales since even small per-request savings compound significantly at high volume.

### 5.4 Where it fits in production

Cost optimization fits into every production LLM application as an ongoing practice and not a one time task. Prices and models change often so the numbers should be revisited every few months.

---

## 6. Examples

### 6.1 Beginner example

Measure the monthly cost breakdown of a simple RAG pipeline with 300,000 queries a month. The prices are example values in dollars per million tokens. Each query embeds about 20 tokens and sends about 3,000 input tokens and gets 300 output tokens back.

```python
queries_per_month = 300_000
embed_price = 0.02
input_price = 2.50
output_price = 10.00

costs = {
    "query embeddings": queries_per_month * 20 * embed_price / 1e6,
    "vector database": 70.00,
    "LLM input tokens": queries_per_month * 3_000 * input_price / 1e6,
    "LLM output tokens": queries_per_month * 300 * output_price / 1e6,
}
total = sum(costs.values())
for name, cost in sorted(costs.items(), key=lambda kv: kv[1], reverse=True):
    print(f"{name:18} ${cost:9,.2f}  {cost / total * 100:5.1f}%")
print(f"{'total':18} ${total:9,.2f}")
```

Output:

```text
LLM input tokens   $ 2,250.00   69.9%
LLM output tokens  $   900.00   27.9%
vector database    $    70.00    2.2%
query embeddings   $     0.12    0.0%
total              $ 3,220.12
```

Generation is about 98 percent of the bill while query embeddings cost almost nothing. Optimizing the embedding step first would be wasted effort. Input tokens are the biggest line here because each query carries 3,000 tokens of retrieved context.

### 6.2 Intermediate example

Model tiering sends simple queries to a small model and complex queries to a larger one. If 70 percent of traffic is simple the blended price drops sharply.

```python
PRICES = {
    "small": {"input": 0.15, "output": 0.60},
    "large": {"input": 2.50, "output": 10.00},
}


def request_cost(model, input_tokens, output_tokens):
    p = PRICES[model]
    return (input_tokens * p["input"] + output_tokens * p["output"]) / 1e6


requests = 100_000
simple_share = 0.7
in_tokens, out_tokens = 2_000, 250

all_large = requests * request_cost("large", in_tokens, out_tokens)
tiered = requests * (
    simple_share * request_cost("small", in_tokens, out_tokens)
    + (1 - simple_share) * request_cost("large", in_tokens, out_tokens)
)
print(f"Everything on the large model: ${all_large:,.2f}")
print(f"70% routed to the small model: ${tiered:,.2f}")
print(f"Saving: {(1 - tiered / all_large) * 100:.0f}%")
```

Output:

```text
Everything on the large model: $750.00
70% routed to the small model: $256.50
Saving: 66%
```

This saving is real only if the small model answers those simple queries well. Check it on your test set before routing live traffic.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Production LLM systems at scale commonly combine caching and token reduction and model tiering. Because each lever cuts a different part of the bill the savings multiply. A cache that removes 30 percent of calls plus routing that halves the price of the rest cuts the bill by about two thirds.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable example that compares a baseline against a version with a response cache and model routing. Every call is priced from a price table so you can see the saving. The router is a cheap rule and not another LLM call because paying a model to decide which model to pay would eat into the saving.

```python
import hashlib

PRICES = {
    "small": {"input": 0.15, "output": 0.60},
    "large": {"input": 2.50, "output": 10.00},
}
HARD_WORDS = ("compare", "why", "explain", "analyse", "analyze", "plan")


def pick_model(question):
    long_question = len(question.split()) > 25
    needs_reasoning = any(word in question.lower() for word in HARD_WORDS)
    return "large" if long_question or needs_reasoning else "small"


class CostTracker:
    def __init__(self):
        self.total = 0.0

    def add(self, model, input_tokens, output_tokens):
        p = PRICES[model]
        cost = (input_tokens * p["input"] + output_tokens * p["output"]) / 1e6
        self.total += cost
        return cost


def answer(question, tracker, cache, use_routing=True, use_cache=True):
    key = hashlib.sha256(question.strip().lower().encode()).hexdigest()
    if use_cache and key in cache:
        return "cache"
    model = pick_model(question) if use_routing else "large"
    tracker.add(model, input_tokens=2_000, output_tokens=250)
    cache[key] = f"answer from {model}"
    return model


questions = [
    "What is the refund window?",
    "What is the refund window?",
    "Do you deliver to Indore?",
    "Explain why my order was split into two shipments",
    "What is the refund window? ",
    "Compare the gold and silver plans for a family of four",
    "Do you deliver to Indore?",
    "How do I change my phone number?",
]

baseline, optimized = CostTracker(), CostTracker()
base_cache, opt_cache = {}, {}
routes = []
for q in questions:
    answer(q, baseline, base_cache, use_routing=False, use_cache=False)
    routes.append(answer(q, optimized, opt_cache))

print("Routes:", routes)
print(f"Baseline cost for {len(questions)} questions: ${baseline.total:.4f}")
print(f"With cache and routing: ${optimized.total:.4f}")
print(f"Saving: {(1 - optimized.total / baseline.total) * 100:.0f}%")
```

Output:

```text
Routes: ['small', 'cache', 'small', 'large', 'cache', 'large', 'cache', 'small']
Baseline cost for 8 questions: $0.0600
With cache and routing: $0.0163
Saving: 73%
```

### 7.2 Code explanation

- pick_model is a cheap rule that sends long questions or questions with words like why or compare to the large model and everything else to the small one.
- CostTracker prices each call from the PRICES table using input and output tokens.
- answer checks an exact match response cache first. The key is a hash of the trimmed lowercase question so the copy with a trailing space still hits the cache.
- The baseline sends all 8 questions to the large model. The optimized version makes only 5 calls and 3 of them use the small model so the cost drops by 73 percent.

### 7.3 Best coding practices

- Keep the routing decision cheap. Use rules or a small classifier rather than a large model.
- Only cache answers that do not depend on the user or on fresh data and set an expiry time.
- Measure cost savings and quality together on the same test set before and after each change.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LiteLLM covered in the Frameworks and Tools module gives one API across many providers and tracks spend per key with budget limits.
- Observability tools such as Langfuse and Helicone and LangSmith record cost per request and per feature.

### 8.2 Frameworks

Provider dashboards from OpenAI and Anthropic and Google Cloud and AWS show usage and spend by model and API key. Most of them also let you set budget alerts.

### 8.3 Tools

A simple spreadsheet or script like the examples in this lesson is often enough to estimate the savings of a change before building it.

### 8.4 When to use each

Apply cost optimization continuously in every production LLM application. Revisit it when usage grows or when providers change prices or release cheaper models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly reduces operating expense which matters most at scale.
- Uses well understood techniques such as caching and routing rather than entirely new approaches.
- Often makes the app faster as well since fewer tokens and smaller models respond sooner.

### 9.2 Drawbacks

- Overly aggressive cost cutting can hurt answer quality if not carefully balanced.
- Requires ongoing measurement and attention rather than being a one-time task.

### 9.3 Trade-offs

Cost optimization requires balancing expense reduction against maintaining acceptable answer quality a trade-off that needs careful ongoing measurement.

### 9.4 Common mistakes

- Optimizing a cost component that is not actually a significant driver wasting effort without meaningful savings.
- Cutting costs so aggressively that answer quality suffers noticeably ultimately hurting the product.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice measures cost per component first then applies targeted optimizations to the actual biggest drivers.

### 10.2 Optimization techniques

Combine caching and token reduction and model tiering and batching. Each one cuts a different part of the bill so their savings multiply.

### 10.3 Performance recommendations

Re-measure cost regularly after every optimization confirming actual savings match expectations before moving to the next optimization target.

---

## 11. Real Company Usage

### 11.1 Google

Google offers Gemini models in several sizes such as Pro and Flash and Flash Lite at very different prices. It also offers context caching and a batch mode at a lower price for non urgent requests.

### 11.2 OpenAI

OpenAI offers tiered model pricing with mini and nano models next to its larger ones. Its Batch API processes requests within 24 hours at about half the normal price and cached input tokens are billed at a discount.

### 11.3 Anthropic

Anthropic offers Haiku and Sonnet and Opus models at different price points. It also offers prompt caching and a Message Batches API at about half the normal price.

### 11.4 Research

The FrugalGPT paper from Stanford showed that a cascade which tries cheaper models first and escalates only when needed can match a large model's quality at a much lower cost on its benchmarks. RouteLLM from LMSYS released open source routers for the same idea.

### 11.5 Amazon

Amazon Bedrock offers batch inference at a lower price than on demand calls and Intelligent Prompt Routing which sends each request to a smaller or larger model within the same family.

### 11.6 Microsoft

Azure OpenAI offers provisioned throughput for steady high traffic and a batch option for offline jobs. Azure Cost Management can set budgets and alerts on AI spend.

### 11.7 Production architecture

A typical production RAG system combines caching compression and model tiering continuously measuring and optimizing its largest cost drivers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Measure the cost breakdown of a RAG pipeline and apply targeted optimizations to reduce it.

### 12.2 Step-by-step implementation

1. Measure and record the cost of embedding retrieval and generation for a batch of test queries.
2. Identify the largest cost driver among these components.
3. Apply a targeted optimization such as caching or model tiering to this specific driver.
4. Re-measure and confirm the resulting cost reduction.

### 12.3 Production-ready approach

A production-ready approach continuously monitors cost breakdown and applies optimization techniques from throughout this course as usage patterns evolve.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is optimizing based on assumption rather than actual measurement wasting effort on a component that is not really the biggest cost driver.

### 13.2 Debugging techniques

If costs seem unexpectedly high break down spending by component precisely to identify the actual driver before optimizing.

### 13.3 Monitoring

Monitor cost per component continuously catching unexpected increases before they become a major unmanaged expense.

### 13.4 Logging

Log per-request cost estimates where possible enabling detailed cost analysis and targeted optimization.

### 13.5 Security

Rate limiting and per user quotas are also cost controls. They cap the expense that a single misbehaving client or a looping agent can generate.

### 13.6 Cost optimization

Combine caching and compression and model tiering and batching and rate limits for the greatest compounded savings. Always confirm with your test set that quality has not dropped.

---

## 14. Summary

### 14.1 Key takeaways

- Cost optimization systematically reduces LLM application expense through measurement and targeted techniques.
- Generation tokens are usually the largest cost driver so model choice and token counts matter most.
- Caching and token reduction and model tiering and batching cut different parts of the bill and multiply together.

### 14.2 Important points to remember

- Measure cost precisely before optimizing rather than guessing.
- Balance cost reduction against maintaining acceptable answer quality.
- The next lesson covers latency optimization making an LLM application respond faster.

### 14.3 Quick revision

Cost optimization reduces LLM application expense by measuring cost per component and applying targeted techniques like caching and model tiering and batching. The next lesson covers latency optimization which explores how to make an LLM application respond faster. That goal often overlaps with cost optimization.

