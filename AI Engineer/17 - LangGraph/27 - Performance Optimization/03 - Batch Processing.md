# Batch Processing

*AI Engineer › LangGraph › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/batch-processing-2

Parallel Execution the previous topic reduced wall-clock time by running several separate independent LLM calls concurrently. Batch Processing takes a different approach combining many small items into fewer larger calls in the first place reducing the total number of round trips rather than just running existing round trips concurrently.

The two techniques are complementary not competing a graph can batch related items together and still run separate batches in parallel using the previous topic's pattern.

![Batch Processing many items processed in one call fewer total LLM round trips](../images/batch-processing-2/1786095098655-317141860.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team classifying customer feedback similar to Module 19's structured output sent one LLM call per individual piece of feedback hundreds of calls a day each with its own fixed per-request overhead beyond just the actual generation time. Restructuring the node to send twenty feedback items in a single call asking the model to classify all twenty at once and return a structured list cut the total number of calls by twenty times with minimal loss in per-item accuracy.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Sending one LLM call per small individual item even running them in parallel from the previous topic still pays each call's fixed per-request overhead many times over.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Batch processing combines many small items into fewer larger LLM calls reducing the total number of round trips and their fixed per-request overhead rather than just running existing calls concurrently.

---

## 2. Core Concepts

### 2.1 Batching similar independent items

Items suited to batching are similar in shape and independent of each other exactly this topic's feedback classification example each item processed the same way with no dependency on another item's result.

### 2.2 One prompt many items structured output

The batched call typically asks the model to process every item at once and return a structured list exactly Module 19's structured output pattern one result per input item.

### 2.3 Choosing a reasonable batch size

A batch that is too large can exceed the context window hit the model's output token limit because the answer must hold one result per item or lower per-item accuracy as the model loses track of items in the middle. A batch that is too small barely improves on one call per item. The right size is found by testing on your own data.

### 2.4 Combining with the previous topic's parallelism

Multiple batches can still run concurrently using the previous topic's fan-out pattern combining both optimizations for items too numerous to fit in a single batch.

| Technique | Reduces |
|---|---|
| Parallel Execution previous topic | Wall-clock time for existing separate calls |
| Batch Processing several items in one prompt this topic | The total number of calls and their fixed per-request overhead |
| Provider Batch APIs from OpenAI and Anthropic | Cost for work that can wait up to 24 hours since batch requests are billed at about half the normal price |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow batching many small items into one call**
> 
> - Collect several similar independent items needing the same processing.
> - Construct one prompt containing all of them requesting a structured list result exactly Module 19's pattern.
> - Send a single LLM call for the whole batch instead of one call per item.
> - Parse the structured response back into individual per-item results.

![Parallel execution running many separate calls concurrently versus batch processing combining many items into one call](../images/batch-processing-2/1786095101344-806587035.png)

---

## 4. Architecture & System Design

### 4.1 Fewer larger requests instead of many small ones

The graph collects items before processing rather than handling each individually trading a small amount of collection complexity for a real reduction in total LLM round trips.

---

## 5. Examples

### 5.1 A simple example

Splitting feedback into batches of two numbering every item with an id and checking which ids the model left out. The model call is replaced with a fixed result here so the bookkeeping is easy to follow and runs offline.

```python
def chunk(items: list[str], size: int) -> list[list[tuple[int, str]]]:
    numbered = list(enumerate(items))
    return [numbered[i:i + size] for i in range(0, len(numbered), size)]

def build_prompt(batch: list[tuple[int, str]]) -> str:
    lines = "\n".join(f"{item_id}: {text}" for item_id, text in batch)
    return f"Classify the sentiment of each feedback item. Return one result per id.\n{lines}"

def missing_ids(batch: list[tuple[int, str]], results: dict[int, str]) -> list[int]:
    return [item_id for item_id, _ in batch if item_id not in results]

feedback = [
    "Delivery was on time",
    "App crashes on login",
    "Okay product",
    "Great support team",
    "Refund still pending",
]

batches = chunk(feedback, size=2)
print(f"{len(feedback)} items -> {len(batches)} calls instead of {len(feedback)}")
print(build_prompt(batches[0]))

fake_model_results = {0: "positive"}
print("Ids the model skipped:", missing_ids(batches[0], fake_model_results))
```

Output:

```text
5 items -> 3 calls instead of 5
Classify the sentiment of each feedback item. Return one result per id.
0: Delivery was on time
1: App crashes on login
Ids the model skipped: [1]
```

Any skipped id can be sent again on its own so no item is silently lost.

### 5.2 A slightly bigger example

When results are not needed right away such as a nightly job that classifies the whole day's feedback the provider's own Batch API is often the best option. You upload a JSONL file with one request per line and the provider finishes the job within 24 hours at about half the normal price. Each line keeps its own custom_id so results map back to items. The code below needs an OpenAI API key. Anthropic offers the same idea as its Message Batches API.

```python
import json
from openai import OpenAI

feedback = ["Delivery was on time", "App crashes on login", "Okay product"]

with open("batch_input.jsonl", "w") as f:
    for i, text in enumerate(feedback):
        request = {
            "custom_id": f"feedback-{i}",
            "method": "POST",
            "url": "/v1/chat/completions",
            "body": {
                "model": "gpt-4o-mini",
                "messages": [
                    {"role": "system", "content": "Reply with one word: positive, negative or neutral."},
                    {"role": "user", "content": text},
                ],
            },
        }
        f.write(json.dumps(request) + "\n")

client = OpenAI()
with open("batch_input.jsonl", "rb") as f:
    uploaded = client.files.create(file=f, purpose="batch")
job = client.batches.create(
    input_file_id=uploaded.id,
    endpoint="/v1/chat/completions",
    completion_window="24h",
)
print(job.id, job.status)
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content moderation pipeline batched incoming posts into groups of fifty sending one classification call per batch instead of one per post reducing their total daily LLM call volume by roughly fifty times while keeping per-post classification accuracy within an acceptable range of their previous one-call-per-item approach.

---

## 6. Code Implementation

Batching several feedback items into one structured classification call with Module 19's structured output. The function checks that every id came back before returning the results in order.

```python
from pydantic import BaseModel
from typing import Literal
from langchain_openai import ChatOpenAI

class FeedbackClassification(BaseModel):
    feedback_id: int
    sentiment: Literal["positive", "negative", "neutral"]

class BatchResult(BaseModel):
    results: list[FeedbackClassification]

model = ChatOpenAI(model="gpt-4o-mini")
structured_model = model.with_structured_output(BatchResult)

def classify_batch(feedback_items: list[str]) -> list[FeedbackClassification]:
    numbered = "\n".join(f"{i}: {text}" for i, text in enumerate(feedback_items))
    result = structured_model.invoke(
        f"Classify the sentiment of each feedback item. Return one result per id:\n{numbered}"
    )
    returned_ids = {r.feedback_id for r in result.results}
    if returned_ids != set(range(len(feedback_items))):
        raise ValueError(f"model returned ids {sorted(returned_ids)} for {len(feedback_items)} items")
    return sorted(result.results, key=lambda r: r.feedback_id)
```

---

## 7. Libraries & Ecosystem

- pydantic from Module 19 for defining the batched structured output schema.
- model.batch() in LangChain which sends a list of prompts as separate requests run concurrently. It saves wall-clock time like the previous topic but it does not reduce the number of calls. Cap it with config={"max_concurrency": n}.
- The OpenAI Batch API and Anthropic's Message Batches API for large offline jobs at about half the normal price with results within 24 hours.
- Parallel Execution the previous topic for running multiple batches concurrently when item volume is large.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reduces total LLM round trips dramatically exactly this topic's twenty-times reduction example.
- Cuts fixed per-request overhead that the previous topic's parallel execution alone does not address.
- Combines naturally with the previous topic's parallelism for large item volumes.

### 8.2 Limitations

- A batch too large risks exceeding context limits or measurably reducing per-item accuracy.
- Unsuited to items needing different processing logic from each other batching fits only similar independent items.

### 8.3 Alternatives to consider

For items that are not similar enough to batch together the previous topic's parallel execution remains the right optimization running separate calls concurrently instead.

---

## 9. Best Practices

- Choose a batch size through genuine testing balancing round-trip reduction against context limits and per-item accuracy.
- Use Module 19's structured output to reliably parse a batched response back into individual results.
- Combine with the previous topic's parallel execution for item volumes too large for a single batch.

---

## 10. Real Company Usage

Teams processing large volumes of similar independent items exactly this topic's feedback classification example commonly batch them into fewer larger LLM calls specifically to cut total round trips.

Companies tune batch size empirically testing the tradeoff between fewer calls and maintained per-item accuracy directly against their real data.

Combining this topic's batching with the previous topic's parallel execution is considered standard practice for high-volume item processing.

---

## 11. Hands-on Project

Here is a working script comparing one-call-per-item against batched processing for classifying several pieces of feedback demonstrating the round-trip reduction this topic establishes.

```python
from pydantic import BaseModel
from typing import Literal
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-4o-mini")

class Sentiment(BaseModel):
    sentiment: Literal["positive", "negative", "neutral"]

class FeedbackClassification(BaseModel):
    feedback_id: int
    sentiment: Literal["positive", "negative", "neutral"]

class BatchResult(BaseModel):
    results: list[FeedbackClassification]

feedback_items = [
    "The product works great, very happy!",
    "Shipping was delayed and support was unhelpful.",
    "It's okay, does what it says.",
]

def classify_one_by_one(items: list[str]) -> tuple[list[str], int]:
    structured = model.with_structured_output(Sentiment)
    call_count = 0
    results = []
    for item in items:
        results.append(structured.invoke(item).sentiment)
        call_count += 1
    return results, call_count

def classify_batched(items: list[str]) -> tuple[list[str], int]:
    structured = model.with_structured_output(BatchResult)
    numbered = "\n".join(f"{i}: {text}" for i, text in enumerate(items))
    result = structured.invoke(f"Classify the sentiment of each item. Return one result per id:\n{numbered}")
    by_id = {r.feedback_id: r.sentiment for r in result.results}
    return [by_id.get(i, "missing") for i in range(len(items))], 1

one_by_one_results, one_by_one_calls = classify_one_by_one(feedback_items)
batched_results, batched_calls = classify_batched(feedback_items)

print(f"One-by-one: {one_by_one_calls} LLM calls -> {one_by_one_results}")
print(f"Batched: {batched_calls} LLM call -> {batched_results}")
print("Same labels:", one_by_one_results == batched_results)
```

The script prints three calls for the one-by-one approach and one call for the batched approach and then whether both gave the same labels. On three clear items they normally match but that is not guaranteed so on real data measure how often batched labels agree with one-by-one labels before switching. The saving grows quickly as item count reaches hundreds or thousands.

---

## 12. Production Tips & Debugging

- Test batch size empirically against real data finding the point where round-trip savings and per-item accuracy both remain acceptable.
- Use Module 19's structured output with an explicit item identifier exactly this topic's feedback_id field ensuring results map back correctly.
- Fall back to the previous topic's parallel execution for items that are not similar enough to batch together.

> **Common mistake**
> 
> Batching so many items into a single call that the model starts losing track of individual items partway through silently degrading per-item accuracy well below what a smaller more carefully sized batch would have achieved.

---

## 13. Summary

Batch processing combines many small items into fewer larger LLM calls reducing the total number of round trips and their fixed per-request overhead rather than just running existing calls concurrently.

- It suits similar independent items using Module 19's structured output to reliably parse results back per item.
- It combines naturally with the previous topic's parallel execution for large item volumes.
- The next topic Prompt Optimization addresses a complementary angle making each individual prompt itself faster and cheaper to process.

