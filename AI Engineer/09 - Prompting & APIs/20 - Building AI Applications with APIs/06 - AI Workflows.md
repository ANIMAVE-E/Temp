# AI Workflows

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/ai-workflows

The previous lesson covered code assistants. This lesson covers AI workflows. A workflow chains several focused LLM calls and normal code steps into a fixed process to finish a task that one call cannot do reliably. The key difference from an agent is that your code decides the order of steps not the model.

![A larger task needing several distinct AI steps chained together by an AI workflow into one pipeline resulting in a complete result produced through the whole chain](../images/ai-workflows/1785916004618-770139223.png)

*This is exactly what an AI workflow does: chaining several distinct AI steps together into one complete combined result.*

---

## 1. Introduction

### 1.1 What is it?

An AI workflow is a pipeline of steps where each step does one focused job such as classify extract check or write. Some steps are LLM calls and some are plain code such as validation or a database lookup. The output of one step becomes the input of the next and the path is defined in your code.

### 1.2 Why does it exist?

One giant prompt that classifies extracts checks and writes all at once is hard to debug and gives inconsistent results. Splitting the job into focused steps makes each step simpler to prompt test and improve. You can also add code checks between steps run independent steps in parallel and stop early when something goes wrong.

### 1.3 Why should you learn it?

Most LLM features in production are workflows not agents because workflows are predictable cheaper and easier to test. This lesson builds on prompt chaining from the Prompt Optimization module and routing prompts from the Agent Prompting module. It also prepares you for LangGraph in the Frameworks and Tools module which is built to run workflows like these.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of how a passport application is processed. One officer checks documents another verifies the address and another prints the passport. Each desk does one job and the file moves in a fixed order. If a document is missing the file goes back instead of moving forward. An AI workflow works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e commerce support team used one large prompt to read each customer email extract the order details decide the priority and draft a reply. Results were inconsistent and when the reply was wrong nobody could tell which part failed. Splitting it into classify extract validate prioritise and draft steps made each step testable and the replies far more reliable.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The AI Agents lesson showed a model choosing its own next step. Many tasks do not need that freedom because the steps are known in advance. A workflow gives you the same multi step power with fixed control flow so it is easier to test cheaper to run and safer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Workflow step | One focused part of the task: an LLM call or a plain code function |
| Prompt chaining | Running steps in sequence where each step uses the previous step's output |
| Gate | A code check between steps that stops or retries the workflow when an output is invalid |
| Routing | Choosing the next path based on an earlier step such as the category of a message |
| Parallelisation | Running independent steps at the same time and combining their results |
| Workflow vs agent | In a workflow your code fixes the path; in an agent the model decides the path |

### 3.2 Fundamental principles

A single API call asks one prompt to do the whole task. A workflow splits the task and puts code in charge of the order. Anthropic's Building Effective Agents guide lists the common patterns: prompt chaining routing parallelisation orchestrator and workers and evaluator and optimizer. The first three cover most real workflows and are shown in this lesson.

![Single API call having one model call handle the entire task compared with an AI workflow chaining several steps together each handling one part](../images/ai-workflows/1785916006554-526839407.png)

*This comparison shows exactly what makes an AI workflow more reliable: breaking a complex task into focused chained steps.*

### 3.3 Important components

- Focused steps each with its own short prompt or code function.
- Structured outputs such as JSON between steps so the next step can read them reliably.
- Gates that validate outputs and stop or retry when something is wrong.
- Routing logic and parallel execution where the task allows.
- A final step that assembles the result.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the task into focused steps and decide their order in code.
> - Run the first step and validate its output.
> - Route to the right next step based on earlier results.
> - Run independent steps in parallel.
> - Assemble the final result and log every step.

### 4.2 Internal processing

Inside a workflow each LLM step usually returns structured output such as JSON. Code parses it and checks it at a gate. If the check fails the workflow retries that step or stops and hands over to a human. Because the path is fixed you can test each step on its own with sample inputs just like normal functions.

![Breaking a larger task into distinct smaller steps running each step and passing its output to the next each step handling one specific part of the task final step producing the complete combined result](../images/ai-workflows/1785916008175-857288908.png)

*This flow is exactly the practical process behind chaining multiple AI steps into one reliable workflow.*

### 4.3 Data flow

Three patterns cover most needs. A sequential chain feeds each step into the next. Parallel steps run independent calls at the same time and combine them. Conditional branching or routing picks a path based on an earlier step such as sending complaints and questions to different handlers.

![AI workflow patterns including sequential chain each step feeds directly into the next parallel steps independent steps running at the same time and conditional branching choosing a path based on an earlier step](../images/ai-workflows/1785916009884-176122718.png)

*Recognizing these patterns together is exactly what a developer needs to design an effective AI workflow.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In an application the workflow is a function or a small service. It receives the input runs the steps in a defined order calls the LLM API for the AI steps and returns the final result. For long running workflows the state after each step is saved so a failure can resume from the last good step instead of starting again.

![An application needing to accomplish a task larger than a single API call task broken into a chain of smaller steps each step executed in sequence or in parallel application combining all step outputs into one final result](../images/ai-workflows/1785916011486-94514123.png)

*This end-to-end view is exactly how an AI workflow fits into a real application accomplishing a genuinely larger task.*

### 5.2 Component interaction

- The next lesson covers multi agent systems where several agents with different roles work together.
- This builds on prompt chaining from the Prompt Optimization module and routing prompts from the Agent Prompting module.
- LangGraph in the Frameworks and Tools module models workflows as graphs of steps with saved state.

### 5.3 Scalability considerations

Run independent steps in parallel with asyncio and the async SDK client. Use small cheap models for simple steps such as classification and a stronger model only for the hard steps. Cache step outputs for repeated inputs.

### 5.4 Where it fits in production

Production uses include email and ticket triage document processing pipelines content generation with review and data extraction followed by validation and storage.

---

## 6. Examples

### 6.1 Beginner example

A two step chain. Step one extracts facts from a customer email as JSON. A gate checks that an order ID was found. Step two writes the reply from those facts. It needs an OPENAI_API_KEY.

```python
import json
from openai import OpenAI

client = OpenAI()

def llm(prompt, json_mode=False):
    extra = {"response_format": {"type": "json_object"}} if json_mode else {}
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[{"role": "user", "content": prompt}],
        **extra,
    )
    return response.choices[0].message.content

email = "Hi, I ordered a Bluetooth speaker (order 48213) on 2 Nov. It arrived broken. I want a replacement."

facts = json.loads(llm(
    "Extract order_id, product, problem and wanted_action from this email as JSON.\n\n" + email,
    json_mode=True,
))
if not facts.get("order_id"):
    raise ValueError("Step 1 failed: no order ID found, send to a human")

reply = llm(f"Write a short polite reply to a customer. Facts: {json.dumps(facts)}")
print(facts)
print(reply)
```

If the gate fails the workflow stops before writing a reply that might quote a wrong order. That early stop is the main safety gain of a workflow over one big prompt.

### 6.2 Intermediate example

Parallel steps with the async client. Each review is summarised at the same time with asyncio.gather and a final step combines the summaries into a short report.

```python
import asyncio
from openai import AsyncOpenAI

client = AsyncOpenAI()

async def llm(prompt):
    response = await client.chat.completions.create(
        model="gpt-5-mini",
        messages=[{"role": "user", "content": prompt}],
    )
    return response.choices[0].message.content

async def review_report(reviews):
    summaries = await asyncio.gather(
        *(llm(f"Summarise this product review in one line:\n{r}") for r in reviews)
    )
    joined = "\n".join(f"- {s}" for s in summaries)
    return await llm(f"Write a 3 line report of common praise and complaints from:\n{joined}")

reviews = [
    "Battery lasts two days, very happy.",
    "Sound is great but the charging port feels loose.",
    "Stopped working after a week. Disappointed.",
]
print(asyncio.run(review_report(reviews)))
```

Three summaries run together so the step takes about as long as the slowest single call instead of the sum of all three.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A content team runs a workflow for product descriptions: generate a draft from product specs check it against the specs with a second prompt fix any mismatch and format it for the website. Each step is logged so an editor can see exactly which step changed a sentence.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete workflow that runs offline. A fake LLM with a short delay stands in for real calls. It shows routing a validation gate and parallel steps in one function.

```python
import asyncio
import json
import time

async def fake_llm(task, text):
    await asyncio.sleep(0.1)
    if task == "classify":
        return "complaint" if "broken" in text or "refund" in text else "question"
    if task == "extract":
        return json.dumps({"order_id": "48213", "product": "speaker", "problem": "arrived broken"})
    if task == "sentiment":
        return "negative"
    if task == "priority":
        return "high"
    if task == "draft":
        return "Sorry your speaker arrived broken. A replacement for order 48213 is on its way."
    return "Thanks for your question. Our team will reply soon."

def validate_extraction(raw):
    data = json.loads(raw)
    missing = [k for k in ("order_id", "product", "problem") if not data.get(k)]
    if missing:
        raise ValueError(f"extraction missing {missing}")
    return data

async def handle_email(email):
    steps = []
    category = await fake_llm("classify", email)
    steps.append(f"classify -> {category}")
    if category != "complaint":
        steps.append("route -> FAQ answer")
        return await fake_llm("faq", email), steps

    facts = validate_extraction(await fake_llm("extract", email))
    steps.append(f"extract -> {facts}")

    start = time.perf_counter()
    sentiment, priority = await asyncio.gather(
        fake_llm("sentiment", email), fake_llm("priority", email)
    )
    parallel_ms = int((time.perf_counter() - start) * 1000) // 100 * 100
    steps.append(f"parallel -> sentiment={sentiment} priority={priority} in about {parallel_ms} ms")

    reply = await fake_llm("draft", json.dumps(facts))
    steps.append("draft -> done")
    return reply, steps

if __name__ == "__main__":
    for email in ["My speaker from order 48213 arrived broken.", "Do you deliver to Nagpur?"]:
        reply, steps = asyncio.run(handle_email(email))
        print("\n".join(steps))
        print("reply:", reply)
        print("---")

# classify -> complaint
# extract -> {'order_id': '48213', 'product': 'speaker', 'problem': 'arrived broken'}
# parallel -> sentiment=negative priority=high in about 100 ms
# draft -> done
# reply: Sorry your speaker arrived broken. A replacement for order 48213 is on its way.
# ---
# classify -> question
# route -> FAQ answer
# reply: Thanks for your question. Our team will reply soon.
# ---
```

### 7.2 Code explanation

- classify is a routing step. Questions go to a simple FAQ path and complaints go through the full pipeline.
- validate_extraction is a gate. It parses the JSON and raises an error if any required field is missing so a bad extraction never reaches the reply step.
- asyncio.gather runs the sentiment and priority steps in parallel. Two calls of 100 ms each finish in about 100 ms not 200 ms.
- Every step adds a line to steps which is the simplest form of per step logging.

### 7.3 Best coding practices

- Keep each step focused with its own short prompt.
- Use structured JSON outputs between steps and validate them in code.
- Run independent steps in parallel.
- Set a timeout and a retry limit for every LLM step.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI and Anthropic SDKs including their async clients for parallel steps.
- Pydantic for validating step outputs.
- Tenacity for retries with backoff on failed steps.
- Temporal Prefect or Celery for long running workflows that must survive restarts.

### 8.2 Frameworks

LangGraph covered in the Frameworks and Tools module models a workflow as a graph of nodes with shared state and supports branching parallel steps and checkpoints. LlamaIndex Workflows offers a similar event based approach.

### 8.3 Tools

No code tools such as Zapier n8n and Make let teams connect AI steps to apps such as Gmail Sheets and Slack. Tracing tools such as LangSmith and Langfuse show each step of a workflow run with its inputs outputs and timing.

### 8.4 When to use each

Use a single call when one prompt does the job well. Use a workflow when the steps are known in advance. Use an agent only when the path depends on results that cannot be known ahead. Use a durable workflow engine when runs take minutes or hours.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each focused step is easier to prompt test and improve.
- Gates catch bad outputs before they spread to later steps.
- Predictable control flow makes cost and latency easy to estimate.

### 9.2 Drawbacks

- An error in an early step can spread to every later step unless gates catch it.
- Sequential steps add latency compared with one call.
- More steps mean more prompts to maintain.

### 9.3 Trade-offs

Workflows trade some latency and extra prompts for reliability testability and control. Compared with agents they give up flexibility in exchange for predictability.

### 9.4 Common mistakes

- Running independent steps one after another instead of in parallel.
- Passing free text between steps instead of structured JSON and then failing to parse it.
- No gate after an important step so one bad output breaks the rest silently.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to start with the simplest chain use structured outputs validate between steps add parallelism where possible and log each step with its input output and timing.

### 10.2 Optimization techniques

Use cheaper smaller models for simple steps such as classification and routing and save the strongest model for the step that needs it. Skip steps whose output is not needed for the current route.

### 10.3 Performance recommendations

Set a timeout on every step so one slow call cannot stall the whole pipeline and save state after each step in long workflows so they can resume after a failure.

---

## 11. Real Company Usage

### 11.1 Anthropic: Building Effective Agents

Anthropic's Building Effective Agents guide describes workflow patterns such as prompt chaining routing and parallelisation and recommends them before full agents when the steps are predictable.

### 11.2 OpenAI: Agents SDK

OpenAI's Agents SDK documentation shows how to orchestrate several LLM calls in code with chaining and parallel runs as well as letting agents decide.

### 11.3 Zapier

Zapier lets users build multi step automations that include AI steps such as classifying or summarising text between app actions.

### 11.4 n8n

n8n is a workflow automation tool with nodes for LLM calls and agents that teams use to build AI pipelines connected to their apps.

### 11.5 LangChain: LangGraph

LangChain's LangGraph is used to build stateful workflows and agents as graphs with branching and saved state.

### 11.6 Airtable

Airtable offers AI fields and automations that run LLM steps such as summarising or categorising records inside a base.

### 11.7 Production architecture

A typical production architecture runs each workflow as a function or service with focused steps structured outputs gates parallel steps retries and per step tracing. Long running workflows save state after every step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an email triage workflow that classifies each email extracts order details validates them and drafts a reply.

### 12.2 Step-by-step implementation

1. Write a classify step that returns complaint or question.
2. Write an extract step that returns JSON and a gate that checks required fields.
3. Run sentiment and priority steps in parallel with asyncio.gather.
4. Write a draft step that uses only the validated facts.
5. Log every step and test each one separately with sample emails.

### 12.3 Production-ready approach

A production ready version uses the async SDK client structured outputs with Pydantic validation retries with backoff timeouts per step saved state for long runs and tracing for every step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a step that returns text in a slightly different format so the next step fails to parse it. Use JSON mode or structured outputs and validate before moving on.

### 13.2 Debugging techniques

When a workflow produces an unexpected result check each individual step's output to isolate exactly where the issue occurred.

### 13.3 Monitoring

Monitor the success rate and latency of each step in a workflow especially the ones most likely to fail or run slowly.

### 13.4 Logging

Log each step's name input output duration and model under one run ID so a whole run can be replayed step by step.

### 13.5 Security

Validate data passed between steps not just the initial input. Text from the user can carry prompt injection into later steps so keep instructions and data clearly separated in every prompt.

### 13.6 Cost optimization

Avoid running a step unnecessarily when its output isn't actually needed for the final result.

---

## 14. Summary

### 14.1 Key takeaways

- An AI workflow chains focused steps in a fixed order defined by your code.
- Chaining routing and parallelisation cover most real workflows.
- Gates between steps stop bad outputs from spreading.

### 14.2 Important points to remember

- Prefer a workflow over an agent when the steps are known in advance.
- Use structured outputs and validate them between steps.
- The next lesson covers multi agent systems where several agents work together.

### 14.3 Quick revision

An AI workflow splits a task into focused steps connected by your code using chaining routing and parallel patterns with gates between steps. The next lesson covers multi agent systems where several agents with different roles work together.

