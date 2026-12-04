# Batch Processing

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-batch-processing

Not every agent task has a person waiting for it. Checking thousands of forms overnight or tagging a month of chats or writing summaries for a weekly report can all wait a few hours. Sending such work through live calls one by one pays full price. It also uses the same rate limit that live users need. **Batch processing** groups such work and sends it in a way built for volume. Many providers offer a batch service that accepts thousands of requests in one job. Results come back within a set window at a lower price. For OpenAI and Anthropic that window is 24 hours and many jobs finish much sooner. Both charge about half the live price for batch requests. Each request keeps its own id so results can be matched and failures retried. Another form of batching puts several small items into one prompt but that brings its own risks.

![Work that can wait hours is grouped into batch jobs with ids. They are submitted to the batch service. Results are collected and failures retried. The cost is about half and the live quota stays free](../images/aad-batch-processing/overview.png)

*Group work that can wait.*

This lesson covers when to batch and how batch jobs work. It also compares batch services with packing. A Python example then prices three ways of checking thirty thousand scholarship forms.

---

## 1. Understanding Batch Processing

These words describe grouping work for volume.

- **Batch job:** A group of requests sent together and processed later.
- **Batch service:** A provider service that runs batch jobs at a lower price.
- **Custom id:** A label on each request so its result can be matched.
- **Turnaround:** The time until a batch job finishes.
- **Packing:** Sending several small items together in a single call.
- **Live quota:** The rate limit shared by requests that need quick replies.

> 💡 **Think of It Like This**
> 
> Think of the post office in Hingoli. Letters handed in during the day are not carried one by one to the railway station. They are sorted into bags and sent on the evening van.
> 
> Each letter keeps its own address so it reaches the right home. A speed post item for someone waiting goes by the fast route at a higher price.
> 
> **The evening van is the batch job. The address is the custom id. Speed post is a live call.**

---

## 2. A Real Story: Slow Chat on Form Day

Hingoli is a district in the Marathwada region of Maharashtra. It is known for its Dasara festival and the Aundha Nagnath temple nearby.

### 2.1 The Setup

A district scholarship cell in Hingoli used an agent for two jobs. It answered students on live chat and it checked scholarship forms for missing documents. Officer Sunita Bangar needed thirty thousand forms checked before the merit list. Developer Nikhil Sawant ran the form checks through the same live model calls as the chat.

### 2.2 What Went Wrong

The form job started in the morning and ran for five hours. It used most of the shared rate limit. Students on live chat waited minutes for replies and many gave up. The form checks were billed at full price even though nobody needed them before the next day.

The chat team asked why the agent was so slow on the busiest day.

![Thirty thousand forms were sent one by one. They used the shared rate limit. Live chat replies slowed to a crawl. Students waited and the bill was full price](../images/aad-batch-processing/daytime.png)

*Work that could wait got in the way of work that could not.*

### 2.3 Moving to Batch

Nikhil moved the form checks to the provider's batch service.

> 💡 **Step by Step**
> 
> - Forms were grouped into six jobs of five thousand.
> - Each request carried the form number as its custom id.
> - Jobs were sent in the evening and collected by morning.
> - Results were matched to forms by id.
> - Failed items were collected and sent again in a small job.
> - Live chat kept the whole rate limit during the day.

---

## 3. When to Batch

The question is whether someone is waiting.

![When someone is waiting use live calls at full price for a fast reply. When the result is needed by tomorrow use a batch job at a lower price hours later](../images/aad-batch-processing/choice.png)

*Waiting decides the route.*

| Task | Route | Why |
|---|---|---|
| Chat reply | Live | A person is waiting |
| Nightly form checks | Batch | Needed by morning |
| Tagging old chats | Batch | No deadline today |
| Weekly report summaries | Batch | Needed once a week |
| Fraud alert on a payment | Live | Must act at once |

> **Golden Rule**
> 
> Give every request in a batch its own id. Results may come back in any order and the id is the only safe way to match them.

---

## 4. Packing Items Into One Prompt

Packing sends the shared instructions once for a group of items. It also has risks.

- **Saves tokens:** Instructions are sent once for many items.
- **Mix ups:** The model may swap answers between items.
- **One failure hits all:** A bad item can spoil the whole call.
- **Harder retries:** You must split out the items that failed.
- **Use with care:** Ask for item ids in the output and check them.

---

## 5. Running Batch Jobs Well

Batch jobs need their own care.

- **Track job ids:** Store them so jobs can be checked after a restart.
- **Check status on a timer:** Poll every few minutes and not in a tight loop.
- **Plan for the deadline:** Turnaround can take hours so start early.
- **Retry only failures:** Send failed items in a smaller job.
- **Keep inputs:** Save what was sent so results can be checked.

Here is what a real batch job looks like with the OpenAI SDK. Each line of a JSONL file is one request with its `custom_id`. The file is uploaded with the purpose batch and then a job is created from it. Later a separate run checks the job and reads the output file. Requests that failed are listed in a separate file named by `error_file_id`. The code needs an API key so only run it on your own account. Use any current model name in place of the one shown. Anthropic offers the same idea through `client.messages.batches.create` where each request also carries a `custom_id`.

```python
import json

from openai import OpenAI

client = OpenAI()

forms = {"HGL-0001": "Name Ravi. Income proof missing. Caste certificate attached.",
         "HGL-0002": "Name Pooja. All documents attached."}

with open("forms.jsonl", "w") as f:
    for form_id, text in forms.items():
        line = {
            "custom_id": form_id,
            "method": "POST",
            "url": "/v1/responses",
            "body": {
                "model": "gpt-5-mini",
                "instructions": "List the missing documents in this scholarship form or reply none.",
                "input": text,
                "max_output_tokens": 60,
            },
        }
        f.write(json.dumps(line) + "\n")

batch_file = client.files.create(file=open("forms.jsonl", "rb"), purpose="batch")
job = client.batches.create(
    input_file_id=batch_file.id,
    endpoint="/v1/responses",
    completion_window="24h",
)
print("saved job id", job.id)


def collect(job_id):
    job = client.batches.retrieve(job_id)
    if job.status != "completed":
        return job.status
    for line in client.files.content(job.output_file_id).text.splitlines():
        row = json.loads(line)
        print(row["custom_id"], row["response"]["status_code"])
    return job.status
```

Notice that the script saves the job id and stops. It does not sit waiting for hours. A timer or a scheduled task calls `collect` every few minutes and the results are matched to forms by `custom_id` and not by line order.

---

## 6. Batch Processing in Python

This example prices three ways of checking 30000 forms. The first sends each form as a live call through a shared limit of 100 calls a minute. Plan two uses a batch service at half price in six jobs of five thousand with a small share of failed items retried. The third packs twenty forms into each prompt and counts forms lost to mix ups.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The half price batch discount follows a common provider pattern. Other figures are made up for teaching.

```python
import random

ITEMS = 30000
INSTR = 600
ITEM_TOKENS = 250
OUT_TOKENS = 40
PRICE_IN, PRICE_OUT = 3.0, 15.0
RATE_LIMIT_PER_MIN = 100


def rupees(tokens_in, tokens_out, discount=1.0):
    return (tokens_in * PRICE_IN + tokens_out * PRICE_OUT) / 1_000_000 * 85 * discount


def one_by_one():
    tin = ITEMS * (INSTR + ITEM_TOKENS)
    tout = ITEMS * OUT_TOKENS
    minutes = ITEMS / RATE_LIMIT_PER_MIN
    return rupees(tin, tout), minutes, 0, "eats the live chat quota for hours"


def provider_batch(rng, batch_size=5000):
    tin = ITEMS * (INSTR + ITEM_TOKENS)
    tout = ITEMS * OUT_TOKENS
    batches = ITEMS // batch_size
    failed = sum(1 for _ in range(ITEMS) if rng.random() < 0.004)
    retry_cost = rupees(failed * (INSTR + ITEM_TOKENS), failed * OUT_TOKENS, 0.5)
    hours = [rng.uniform(1.5, 6.0) for _ in range(batches)]
    return rupees(tin, tout, 0.5) + retry_cost, max(hours) * 60, failed, f"{batches} jobs of {batch_size} with ids"


def packed(rng, per_call=20):
    calls = ITEMS // per_call
    tin = calls * (INSTR + per_call * ITEM_TOKENS)
    tout = ITEMS * OUT_TOKENS
    mixups = sum(1 for _ in range(calls) if rng.random() < 0.03) * per_call
    return rupees(tin, tout), calls / RATE_LIMIT_PER_MIN, mixups, f"{calls} calls of {per_call} items"


def main():
    rng = random.Random(8)
    print(f"{ITEMS} scholarship forms to check before the 30 November list")
    print()
    print("plan                 cost Rs   time       items to redo  note")
    for name, (cost, minutes, redo, note) in (
        ("one by one live", one_by_one()),
        ("provider batch", provider_batch(rng)),
        ("20 forms per prompt", packed(rng)),
    ):
        hours = minutes / 60
        print(f"{name:<20} {cost:>7.0f}   {hours:>4.1f} h   {redo:>13}  {note}")


main()
```

### 6.2 What You Will See

Save the file as batch_processing.py and run `python batch_processing.py`.

```text
30000 scholarship forms to check before the 30 November list

plan                 cost Rs   time       items to redo  note
one by one live         8032    5.0 h               0  eats the live chat quota for hours
provider batch          4035    5.4 h             137  6 jobs of 5000 with ids
20 forms per prompt     3672    0.2 h             720  1500 calls of 20 items
```

### 6.3 How the Code Works

1. **rupees.** Prices input and output tokens with an optional discount.
2. **one_by_one.** Every form is its own live call within the shared limit.
3. **provider_batch.** Six jobs at half price with failed items retried.
4. **packed.** Twenty forms per prompt with the instruction sent once.
5. **main.** Prints cost and time and items to redo for each plan.

Look at the table. Live calls cost about Rs 8000 and used the shared quota for five hours. The batch service cost about half and finished within six hours with 137 items to retry. Packing was the cheapest and fastest. Yet 720 forms came back mixed up and had to be checked again.

### 6.4 Try These Changes Yourself

1. Pack ten forms per prompt with a lower mix up rate.
2. Raise the batch failure rate and see the retry cost.
3. Add a deadline and print whether each plan meets it.

---

## 7. Common Mistakes

These mistakes cost money or slow live users.

### 7.1 Mistakes Teams Make

- Running bulk work through live calls.
- Sharing one rate limit between bulk and live work.
- No custom ids on batch requests.
- Packing many items without checking for mix ups.
- Starting a batch too close to the deadline.
- Losing job ids after a restart.

> **Golden Rule**
> 
> Keep bulk work off the live quota. Users waiting on chat should never slow down because of a job that could run overnight.

---

## 8. Interview Questions

These questions check whether you understand batch processing.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When should work be batched? | When nobody is waiting for the result. |
| Why use a batch service? | Lower price and no load on live limits. |
| Why give each request an id? | Results may come back in any order. |
| What is packing? | Several small tasks sent in a single call. |
| What is the risk of packing? | Answers can get mixed between items. |
| How are batch failures handled? | Collect them and send a smaller job. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Batch work that can wait.
- Use ids on every request.
- Keep live quota for live users.
- Pack items only with checks.
- Start early and retry failures.

### 9.2 What Comes Next

Some work must be fast but has many independent parts. The next lesson **Parallel Tool Execution** covers running those parts at the same time at scale.

