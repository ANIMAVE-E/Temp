# Cost Evaluation

*AI Engineer › AI Safety & Evaluation › RAG Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/cost-evaluation

Latency covered in the previous lesson measured how long a user actually waits for a RAG response. This lesson closes out the RAG Evaluation module with Cost Evaluation measuring exactly what running that same full pipeline actually costs a real essential concern alongside speed and accuracy.

![A full RAG pipeline running retrieval and generation for every real query cost evaluation measuring exactly what that full pipeline actually costs to run a clear trackable number showing whether a RAG system is genuinely sustainable](../images/cost-evaluation/1785963962651-611282687.png)

*This is exactly what cost evaluation measures: the real actual expense of running a full RAG pipeline and whether that expense is genuinely sustainable.*

---

## 1. Introduction

### 1.1 What is it?

Cost Evaluation measures what it costs to answer one query with a full RAG pipeline and what that adds up to at real traffic. The biggest part is usually the LLM call which is billed per token with separate prices for input tokens and output tokens. In RAG the input includes every retrieved chunk so input tokens often outnumber output tokens by ten to one.

### 1.2 Why does it exist?

Latency covered in the previous lesson measures how long a user actually waits. Cost Evaluation exists to measure the different equally real concern of how much money running that same response actually costs.

### 1.3 Why should you learn it?

This closes out the RAG Evaluation module connecting directly to Cost Monitoring covered earlier in Deployment and LLMOps applying that concept specifically to a full RAG pipeline.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant serving genuinely excellent food quickly can still go out of business if the actual cost of ingredients and preparation exceeds what customers pay. Cost evaluation checks a RAG system for that same real financial sustainability on top of quality and speed.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG system produced accurate fast answers confirmed by Answer Correctness and Latency both covered earlier but the real compute and API costs of running it at scale turned out to be unexpectedly high. Measuring cost evaluation revealed this real financial sustainability problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Latency covered in the previous lesson checks speed. Cost Evaluation is needed to check the equally real concern of whether running a RAG system at genuine production scale is actually financially sustainable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cost per query | Total variable and fixed expense of answering a single query |
| Input tokens | Tokens sent to the LLM: system prompt and question and every retrieved chunk |
| Output tokens | Tokens the LLM generates which are usually priced several times higher than input tokens |
| Cached input | Repeated prompt prefix tokens that providers bill at a discount when prompt caching applies |
| Retrieval cost | Query embedding plus vector database and reranker cost |
| Cost per correct answer | Total cost divided by the number of correct answers which links cost to quality |

### 3.2 Fundamental principles

Latency covered in the previous lesson measures how long a user waits. Cost Evaluation measures how much each answer costs. Prices are quoted per million tokens and differ for input and output. Embedding a short query costs almost nothing. The vector database is usually a fixed monthly bill that gets spread across all queries. So in most RAG systems the number of retrieved chunks and the choice of LLM decide the bill.

![Latency covered in the previous lesson measuring how long a real user actually waits for a response compared with Cost Evaluation measuring how much real money running that same response actually costs](../images/cost-evaluation/1785963964770-79656519.png)

*This comparison shows exactly why cost evaluation matters as a distinct financial concern separate from speed.*

### 3.3 Important components

- Retrieval cost the specific expense of vector search and document retrieval.
- Generation cost the specific expense of the language model call itself.
- Cost per query the total real expense of answering one single request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A real query runs through retrieval context assembly and generation.
> - Each stage's real compute and API usage costs are tracked.
> - Those per-stage costs are summed into a total cost per query.
> - Cost evaluation aggregates that per-query cost across real volume into an overall budget picture.

### 4.2 Internal processing

Every LLM API response reports token usage. The OpenAI and Anthropic SDKs return input tokens and output tokens on each response and also report how many input tokens were served from the prompt cache. Cost evaluation logs these counts per query. It multiplies them by the current price list and adds the embedding cost. Fixed infrastructure such as the vector database is divided by monthly query volume and added on top.

![A real query running through retrieval context assembly and generation each stage's real compute and API usage costs tracked those per-stage costs summed into a total cost per query cost evaluation aggregating that per-query cost across real volume into an overall budget picture](../images/cost-evaluation/1785963966394-41748823.png)

*This flow is exactly the practical process behind measuring the real total cost of running a RAG pipeline at genuine scale.*

### 4.3 Data flow

Each request logs its usage numbers with its trace id. A cost job joins those logs with a price table kept in configuration so price changes do not need code changes. It produces cost per query and splits it into LLM and retrieval and fixed costs. It then multiplies by expected volume for a monthly projection and divides by the correct answer count from Answer Correctness to get cost per correct answer.

![Why cost evaluation matters for a genuinely sustainable RAG system including a RAG system being able to be accurate and fast yet still be financially unsustainable revealing which specific stage retrieval or generation actually drives real spend and directly connecting to Cost Monitoring covered earlier in Deployment and LLMOps](../images/cost-evaluation/1785963968150-922779912.png)

*Recognizing these benefits together is exactly why cost evaluation is essential alongside accuracy and speed for a real sustainable RAG system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production RAG system handling real query volume continuously has retrieval and generation costs tracked separately for every real query. Per-stage costs are aggregated across real volume into an overall spend picture confirming whether the system is genuinely sustainable at real production scale.

![A production RAG system handling real query volume continuously retrieval and generation costs tracked separately for every real query per-stage costs aggregated across real volume into an overall spend picture cost evaluation confirming whether the system is genuinely sustainable at real production scale](../images/cost-evaluation/1785963969842-626052770.png)

*This end-to-end view is exactly how cost evaluation confirms whether a RAG system is genuinely sustainable at real production scale.*

### 5.2 Component interaction

- The next module covers Generation Metrics starting with ROUGE-1 a classic reference based metric for summaries.
- This connects directly to Cost Monitoring covered earlier in Deployment and LLMOps applying that concept to RAG specifically.
- It also relates to Latency covered in the previous lesson since cost and speed are often traded off directly against each other.

### 5.3 Scalability considerations

Cost per query multiplied by expected production volume shows whether the system is affordable at scale. Small per query changes matter a lot here. Adding five more chunks of 400 tokens each to every prompt adds 2000 input tokens per query which is millions of extra tokens a day at moderate traffic.

### 5.4 Where it fits in production

Cost evaluation runs continuously in production alongside Latency and Answer Correctness both covered earlier as a core essential RAG system health metric.

---

## 6. Examples

### 6.1 Beginner example

Start by counting tokens for one query. The prices below are example values per million tokens. Always use your provider's current price page. Notice that the retrieved chunks make the input cost more than twice the output cost.

```python
INPUT_PRICE_PER_M = 0.40
OUTPUT_PRICE_PER_M = 1.60

question_tokens = 40
system_prompt_tokens = 300
retrieved_chunks = 5
tokens_per_chunk = 400
output_tokens = 250

input_tokens = question_tokens + system_prompt_tokens + retrieved_chunks * tokens_per_chunk
input_cost = input_tokens / 1_000_000 * INPUT_PRICE_PER_M
output_cost = output_tokens / 1_000_000 * OUTPUT_PRICE_PER_M

print("Input tokens:", input_tokens)
print(f"Input cost:  ${input_cost:.6f}")
print(f"Output cost: ${output_cost:.6f}")
print(f"Cost per query: ${input_cost + output_cost:.6f}")

# Output:
# Input tokens: 2340
# Input cost:  $0.000936
# Output cost: $0.000400
# Cost per query: $0.001336
```

### 6.2 Intermediate example

Now compare configurations at a realistic volume of 20000 queries a day. Retrieving 8 chunks instead of 3 nearly doubles the bill and a larger model multiplies it about five times. Run Answer Correctness on each configuration before deciding whether the extra cost buys real quality.

```python
QUERIES_PER_DAY = 20_000
USD_TO_INR = 88

configs = {
    "small model, top 3 chunks": {"input_price": 0.40, "output_price": 1.60, "input_tokens": 1540, "output_tokens": 250},
    "small model, top 8 chunks": {"input_price": 0.40, "output_price": 1.60, "input_tokens": 3540, "output_tokens": 250},
    "large model, top 3 chunks": {"input_price": 2.00, "output_price": 8.00, "input_tokens": 1540, "output_tokens": 250},
}

for name, c in configs.items():
    per_query = (c["input_tokens"] * c["input_price"] + c["output_tokens"] * c["output_price"]) / 1_000_000
    monthly_usd = per_query * QUERIES_PER_DAY * 30
    print(f"{name:26} ${per_query:.5f}/query  ${monthly_usd:,.0f}/month  Rs {monthly_usd * USD_TO_INR / 100_000:.2f} lakh/month")

# Output:
# small model, top 3 chunks  $0.00102/query  $610/month  Rs 0.54 lakh/month
# small model, top 8 chunks  $0.00182/query  $1,090/month  Rs 0.96 lakh/month
# large model, top 3 chunks  $0.00508/query  $3,048/month  Rs 2.68 lakh/month
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company discovers through cost evaluation that generation not retrieval drives the vast majority of their real RAG system cost and switches to a smaller optimized model for a meaningful cost reduction without a significant accuracy loss.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a fuller cost evaluation built from logged usage. It includes cached input tokens billed at a discount. It also adds query embedding cost and a fixed vector database bill. It reports cost per query and cost per correct answer and a monthly projection.

```python
PRICES = {"input": 0.40, "cached_input": 0.10, "output": 1.60, "embedding": 0.02}
VECTOR_DB_MONTHLY = 70.0

logged_queries = [
    {"query_tokens": 30, "input": 2100, "cached_input": 1200, "output": 220, "correct": True},
    {"query_tokens": 25, "input": 2400, "cached_input": 1200, "output": 310, "correct": True},
    {"query_tokens": 40, "input": 3900, "cached_input": 1200, "output": 650, "correct": False},
    {"query_tokens": 35, "input": 2200, "cached_input": 1200, "output": 240, "correct": True},
]


def query_cost(q):
    uncached = q["input"] - q["cached_input"]
    llm = (uncached * PRICES["input"] + q["cached_input"] * PRICES["cached_input"] + q["output"] * PRICES["output"]) / 1_000_000
    embedding = q["query_tokens"] * PRICES["embedding"] / 1_000_000
    return llm, embedding


llm_total = sum(query_cost(q)[0] for q in logged_queries)
embed_total = sum(query_cost(q)[1] for q in logged_queries)
n = len(logged_queries)
variable_per_query = (llm_total + embed_total) / n

monthly_volume = 600_000
fixed_per_query = VECTOR_DB_MONTHLY / monthly_volume
per_query = variable_per_query + fixed_per_query
correct = sum(q["correct"] for q in logged_queries)

print(f"LLM share of variable cost: {llm_total / (llm_total + embed_total):.1%}")
print(f"Cost per query: ${per_query:.6f}")
print(f"Cost per correct answer: ${per_query * n / correct:.6f}")
print(f"Projected monthly cost: ${per_query * monthly_volume:,.2f}")

# Output:
# LLM share of variable cost: 99.9%
# Cost per query: $0.001385
# Cost per correct answer: $0.001847
# Projected monthly cost: $831.19
```

### 7.2 Code explanation

- logged_queries mirrors what an LLM API returns in its usage data along with the correctness verdict from evaluation.
- query_cost bills uncached input and cached input and output at their own prices and adds the query embedding cost.
- The LLM share is 99.9 percent of variable cost which is typical. Optimising embeddings would save almost nothing.
- The fixed vector database bill is spread over monthly volume and cost per correct answer shows the real price of a useful answer.

### 7.3 Best coding practices

- Read token counts from the API's usage data instead of estimating them from character counts.
- Keep prices in a configuration table because providers change them often.
- Track input and output and cached tokens separately to see which one drives spend.
- Report cost per correct answer so a cheaper but worse configuration is not mistaken for a win.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLM API usage fields from the OpenAI and Anthropic SDKs give exact input and output and cached token counts per request.
- Langfuse and LangSmith attach token usage and estimated cost to every trace.
- tiktoken counts tokens for OpenAI models before a call so prompt size can be estimated offline.

### 8.2 Frameworks

Cloud provider billing dashboards give the actual monthly bill for the vector database and any self hosted models.

### 8.3 Tools

Token counting tools such as tiktoken help estimate prompt size before a call while the API's usage data gives the exact billed count after the call.

### 8.4 When to use each

Use Cost Evaluation alongside Latency and Answer Correctness both covered earlier for a complete picture of a RAG system's real production viability.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A RAG system can be accurate and fast yet still be financially unsustainable.
- It reveals which specific stage retrieval or generation actually drives real spend.

### 9.2 Drawbacks

- Reducing cost aggressively can sometimes hurt accuracy or latency requiring a real trade-off.
- Accurately estimating real production cost requires realistic assumptions about actual query volume.

### 9.3 Trade-offs

Cost optimization sometimes trades against answer quality or latency requiring a genuine deliberate balance across all three.

### 9.4 Common mistakes

- Ignoring cost entirely while optimizing only for accuracy and speed missing a real sustainability problem.
- Cutting cost aggressively without checking the real impact on Answer Correctness covered earlier.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tracks cost per query continuously alongside latency and answer correctness both covered earlier for a complete production picture.

### 10.2 Optimization techniques

Track retrieval and generation costs separately targeting optimization effort at whichever stage actually drives the most real spend.

### 10.3 Performance recommendations

Balance cost optimization against Answer Correctness and Latency both covered earlier avoiding a cheap but genuinely worse or slower system.

---

## 11. Real Company Usage

### 11.1 Prompt caching

OpenAI and Anthropic both offer prompt caching where a repeated prompt prefix is billed at a discount on later calls. RAG systems benefit by keeping the long system prompt and instructions at the start of the prompt and the changing chunks and question at the end.

### 11.2 Batch APIs

OpenAI and Anthropic both offer batch APIs that process requests asynchronously at roughly half the normal price. Offline RAG evaluation runs over a golden set are a natural fit because nobody is waiting for the answers.

### 11.3 Langfuse cost tracking

Langfuse records token usage for each LLM call in a trace and calculates cost from model prices. Teams use it to see cost per request and per user and per feature.

### 11.4 Usage data in LLM APIs

Every response from the OpenAI Responses API and the Anthropic Messages API includes a usage object with input and output token counts. That object is the reliable source for per query cost evaluation.

### 11.5 Production architecture

A typical production architecture tracks cost per query continuously balancing it against latency and answer correctness for genuine sustainable production viability.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a cost evaluation process for a full RAG pipeline.

### 12.2 Step-by-step implementation

1. Identify the real cost drivers for your retrieval step and your generation step separately.
2. Calculate a realistic cost per query for your system.
3. Project total cost at your expected real production query volume.
4. Describe a specific optimization you would apply to reduce cost without hurting quality significantly.

### 12.3 Production-ready approach

A production-ready approach tracks cost per query and total projected spend continuously balancing optimization against real quality and latency requirements.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is retrieving far more chunks than the answer needs. Every extra chunk is billed as input tokens on every query and often adds noise rather than quality.

### 13.2 Debugging techniques

When real cost exceeds expectations compare logged input and output token counts against your estimates. Then check whether chunk count or prompt length grew after a recent change.

### 13.3 Monitoring

Monitor cost per query continuously similar to Cost Monitoring covered earlier catching a real spend increase quickly.

### 13.4 Logging

Log per-stage cost for every real query supporting later trend analysis and budget forecasting.

### 13.5 Security

Watch for an unusual cost spike that could indicate abuse or an unauthorized high-volume usage pattern.

### 13.6 Cost optimization

Use Conciseness covered earlier to encourage shorter generated answers directly reducing real token-based generation cost.

---

## 14. Summary

### 14.1 Key takeaways

- Cost Evaluation measures the real compute and API expense of running a full RAG pipeline.
- A RAG system can be accurate and fast yet still be financially unsustainable.
- It reveals which specific stage retrieval or generation actually drives real spend.

### 14.2 Important points to remember

- Track retrieval and generation costs separately for real diagnostic value.
- Balance cost against Answer Correctness and Latency both covered earlier.
- This completes the full RAG Evaluation module.

### 14.3 Quick revision

Cost Evaluation measures what each RAG answer costs from token usage and retrieval and fixed infrastructure and checks whether an accurate fast system is also affordable at real production scale. This completes the RAG Evaluation module. The next module covers Generation Metrics starting with ROUGE-1 a classic reference based metric for summaries.

