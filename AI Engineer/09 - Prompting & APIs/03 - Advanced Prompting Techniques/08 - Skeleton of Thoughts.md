# Skeleton of Thoughts

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/skeleton-of-thoughts

The previous lesson covered least-to-most prompting which splits a hard problem into smaller sub problems and solves them in order. This lesson covers skeleton of thoughts (often written SoT). It is a technique for speeding up and organizing long answers. The model first drafts a short outline and then every point of that outline is expanded into full detail. Because the points are expanded separately they can be expanded at the same time.

![A skeleton outline with short placeholder points each point expanded independently resulting in a full response assembled from expanded points](../images/skeleton-of-thoughts/1785880336984-819445158.png)

*This is exactly what skeleton of thoughts does: drafting a short outline first then filling in each point with full detail before assembling the complete response.*

---

## 1. Introduction

### 1.1 What is it?

Skeleton of thoughts is a two stage prompting method. In the skeleton stage the model writes only a numbered list of very short points that together answer the question. In the point expanding stage the model is called once per point and each call writes a few sentences for that single point. The final answer is simply the points and their expansions joined together. The method was introduced in 2023 by researchers from Tsinghua University and Microsoft Research in the paper "Skeleton-of-Thought: Prompting LLMs for Efficient Parallel Generation" (Ning et al. published at ICLR 2024).

### 1.2 Why does it exist?

A language model writes its answer one token at a time and every new token needs the tokens before it. So a 600 token answer needs 600 decoding steps one after another and the waiting time grows with the length of the answer. Skeleton of thoughts breaks one long sequential answer into several short answers that do not depend on each other. Those short answers can be generated in parallel so the user waits for roughly one short answer instead of one long one. A second benefit is structure: the outline is fixed before any detail is written so the answer is less likely to wander.

### 1.3 Why should you learn it?

Long answers are common in AI products: explanations in a learning app or a support bot reply or a report section. Skeleton of thoughts is a simple way to cut the waiting time of such answers using nothing more than extra API calls. It also teaches an idea you will reuse often in AI engineering: split a job into independent pieces and run the pieces concurrently.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A writer often sketches a brief outline of an essay's main points before writing full paragraphs for each one rather than writing the whole essay from the very first sentence onward. Skeleton of thoughts has a model work the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An Indian edtech team had a doubt solving bot whose explanations ran to about 500 tokens. At roughly 50 tokens per second students waited around 10 seconds and many left before the answer finished. The team switched to a skeleton of 5 points followed by 5 parallel expansions of about 100 tokens each. The answer now appeared in about 3 seconds and it was also easier to scan because every explanation followed a clear numbered outline.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Plan and solve prompting covered earlier in this module shares the idea of planning before executing. Skeleton of thoughts applies that same idea specifically to long-form content structure.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Skeleton | A short numbered outline of 3 to 10 points with only a few words per point |
| Skeleton stage | The first model call which produces only the outline |
| Point expanding stage | One model call per point that writes the detail for that point only |
| Parallel expansion | Sending all point expanding calls at the same time instead of one after another |
| Router (SoT-R) | A check that decides whether a question suits skeleton of thoughts at all and falls back to normal generation when it does not |

### 3.2 Fundamental principles

Linear generation writes the full response top to bottom in one pass so its time is roughly the answer length divided by the decoding speed. Skeleton of thoughts adds one short call for the outline and then runs the expansions side by side. A worked example at 50 tokens per second makes the gain concrete. A single 500 token answer takes about 10 seconds. A 40 token skeleton takes about 0.8 seconds and five 100 token expansions running in parallel take about 2 seconds more. The total is close to 3 seconds instead of 10. The price is more input tokens because every expansion call repeats the question and the skeleton.

![Linear generation writing the full response top to bottom in one pass compared with skeleton of thoughts drafting an outline first then expanding each point](../images/skeleton-of-thoughts/1785880339051-797169592.png)

*This comparison shows exactly what skeleton of thoughts changes: separating the overall structure from the detailed content within it.*

### 3.3 Important components

- A skeleton outline a short list of brief points covering the response's overall structure.
- Independent expansion filling in each point with full detailed content.
- Final assembly combining all expanded points into one complete response.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Ask for a short skeleton outline first.
> - The model produces a few brief placeholder points.
> - Expand each point into full detail separately.
> - Assemble the expanded points into a complete response.

### 4.2 Internal processing

The skeleton prompt asks for a numbered list of short points and tells the model not to explain them. Your code then parses the numbered lines into a list. For each point it builds an expansion prompt that contains the original question and the full skeleton and the number of the point to expand. Sharing the whole skeleton with every call is important because it tells each call what the other calls are covering so it does not repeat them. The expansions come back in any order and are put back in skeleton order before being joined.

![Asking for a short skeleton outline first model producing brief placeholder points expanding each point into full detail assembling expanded points into a complete response](../images/skeleton-of-thoughts/1785880340987-904056666.png)

*This flow is exactly the two-stage process behind skeleton of thoughts structuring first and detailing second.*

### 4.3 Data flow

Data moves through the pipeline in a fixed order. The user question goes into the skeleton prompt. The skeleton text comes back and is parsed into a list of points. That list fans out into N expansion prompts which run concurrently. The N expansions fan back in and are joined in their original order to form the answer. Skeleton of thoughts helps most where this fan out is useful: long answers made of fairly independent points such as explanations and comparisons and advice.

![Where skeleton of thoughts helps most including long-form content generation tasks where sections can be expanded in parallel and reducing time to a usable first draft](../images/skeleton-of-thoughts/1785880343225-365708407.png)

*Recognizing these situations is exactly what tells you when separating structure from detail is worth the extra step.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application generating long-form content drafts a skeleton outline first. Each outline point gets expanded possibly in parallel and full content gets assembled from all expanded points.

![An application generating long-form content skeleton outline drafted first each outline point expanded possibly in parallel full content assembled from all expanded points](../images/skeleton-of-thoughts/1785880344933-408631542.png)

*This end-to-end view is exactly how skeleton of thoughts organizes long-form content generation into a structured potentially parallelizable process.*

### 5.2 Component interaction

- The next lesson covers reflection prompting having the model review and improve its own answer.
- This connects directly to plan and solve prompting covered earlier in this module sharing the idea of structuring before executing.
- It also connects to prompt chaining covered later in this category since expanding each skeleton point can itself be a separate chained prompt.

### 5.3 Scalability considerations

With a hosted API the expansions are simply concurrent HTTP requests so the speed gain depends on your rate limits. Ten points means ten requests per user question so a busy app can hit its requests per minute quota quickly. Cap the number of concurrent calls with a semaphore and keep the skeleton to a sensible number of points. With a self hosted model the expansions can be batched together on the GPU which is close to free because GPUs are underused when decoding a single sequence.

### 5.4 Where it fits in production

Production content generation tools use skeleton of thoughts to keep long outputs well organized and where infrastructure allows generate them faster.

---

## 6. Examples

### 6.1 Beginner example

Here is the skeleton prompt and one expansion prompt for a simple question. The first call returns only short numbered points. The second call is repeated once per point with a different point number.

```text
Skeleton prompt:
Question: What should a first year B.Tech student do to get an internship?
Write only the skeleton of the answer as a numbered list of 3 to 5 points.
Each point must be 3 to 5 words. Do not explain any point.

Model output:
1. Learn one language well
2. Build two real projects
3. Make a clean GitHub profile
4. Apply early and widely

Expansion prompt (sent once for each point):
Question: What should a first year B.Tech student do to get an internship?
Skeleton:
1. Learn one language well
2. Build two real projects
3. Make a clean GitHub profile
4. Apply early and widely
Expand only point 2 in one or two sentences. Do not repeat the other points.
```

### 6.2 Intermediate example

For a technical design document you can ask for a skeleton of section headings such as Problem then Requirements then Design then Risks. Each expansion prompt gets the headings and one heading to write. Because sections of a design document refer to each other you add one extra step at the end: a short review call that reads the assembled document and fixes repeated or conflicting statements. This keeps the speed of parallel expansion while repairing its main weakness.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A product description service for an online marketplace receives thousands of listings a day. For each product it asks for a skeleton of four fixed points (what it is then key features then who it suits then care instructions) and expands all four in parallel. The fixed outline keeps every description in the same shape for the website and the parallel calls keep the time per product low.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first program is fully runnable without an API key. A fake model sleeps for 0.5 seconds to imitate network delay and returns canned text. It runs the same question twice: once expanding the points one after another and once expanding them in parallel with asyncio.gather so you can see the time saved.

```python
import asyncio
import re
import time

SKELETON_PROMPT = (
    "Question: {question}\n"
    "Write only the skeleton of the answer as a numbered list of 3 to 5 points.\n"
    "Each point must be 3 to 5 words. Do not explain any point."
)

EXPAND_PROMPT = (
    "Question: {question}\n"
    "Skeleton:\n{skeleton}\n"
    "Expand only point {index} in one or two sentences. Do not repeat the other points."
)

CANNED = {
    "skeleton": "1. No card machine cost\n2. Money reaches bank instantly\n3. No change problems\n4. Automatic sales record",
    "1": "UPI needs only a printed QR code so the shop pays no rent for a card machine.",
    "2": "Each payment lands in the linked bank account within seconds.",
    "3": "The customer pays the exact amount so the shopkeeper never runs short of coins.",
    "4": "Every payment shows up in the UPI app history which helps at tax time.",
}


async def fake_model(prompt: str) -> str:
    await asyncio.sleep(0.5)
    if "Write only the skeleton" in prompt:
        return CANNED["skeleton"]
    index = re.search(r"Expand only point (\d+)", prompt).group(1)
    return CANNED[index]


def parse_skeleton(text: str) -> list[str]:
    return [m.group(2).strip() for m in re.finditer(r"^\s*(\d+)\.\s+(.+)$", text, re.MULTILINE)]


async def skeleton_of_thought(question: str, model, parallel: bool = True) -> str:
    skeleton = await model(SKELETON_PROMPT.format(question=question))
    points = parse_skeleton(skeleton)
    if not points:
        return await model(question)
    prompts = [
        EXPAND_PROMPT.format(question=question, skeleton=skeleton, index=i)
        for i in range(1, len(points) + 1)
    ]
    if parallel:
        details = await asyncio.gather(*(model(p) for p in prompts))
    else:
        details = [await model(p) for p in prompts]
    return "\n".join(f"{i}. {point}: {detail}" for i, (point, detail) in enumerate(zip(points, details), start=1))


async def main():
    question = "Why should a small kirana store accept UPI payments?"
    for parallel in (False, True):
        start = time.perf_counter()
        answer = await skeleton_of_thought(question, fake_model, parallel=parallel)
        elapsed = time.perf_counter() - start
        label = "Parallel" if parallel else "Sequential"
        print(f"{label} expansion took {elapsed:.1f} s")
    print()
    print(answer)


if __name__ == "__main__":
    asyncio.run(main())
```

Expected output (the timings are rounded so they come out the same on any normal machine):

```text
Sequential expansion took 2.5 s
Parallel expansion took 1.0 s

1. No card machine cost: UPI needs only a printed QR code so the shop pays no rent for a card machine.
2. Money reaches bank instantly: Each payment lands in the linked bank account within seconds.
3. No change problems: The customer pays the exact amount so the shopkeeper never runs short of coins.
4. Automatic sales record: Every payment shows up in the UPI app history which helps at tax time.
```

To use a real model add the function below to the same file and call skeleton_of_thought(question, openai_model). It uses the OpenAI Python SDK and the Responses API which you will study in the OpenAI APIs module. The semaphore allows at most five calls at the same time so a long skeleton cannot flood your rate limit. It needs the OPENAI_API_KEY environment variable and you can change the model name to any chat model you have access to.

```python
import asyncio

from openai import AsyncOpenAI

client = AsyncOpenAI()
limit = asyncio.Semaphore(5)


async def openai_model(prompt: str) -> str:
    async with limit:
        response = await client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text
```

### 7.2 Code explanation

- SKELETON_PROMPT asks only for short numbered points and EXPAND_PROMPT asks for one point while showing the whole skeleton so calls do not overlap.
- fake_model imitates a model call that takes 0.5 seconds. Any async function that takes a prompt and returns text can replace it.
- parse_skeleton pulls the numbered lines out of the skeleton text with a regular expression. If nothing parses the code falls back to answering the question directly.
- skeleton_of_thought makes one skeleton call and then either awaits each expansion in turn or starts them all together with asyncio.gather. gather returns results in the same order as the prompts so the points stay in order.
- Sequential time is 0.5 + 4 x 0.5 = 2.5 seconds while parallel time is 0.5 + 0.5 = 1.0 second. That gap is the whole point of skeleton of thoughts.

### 7.3 Best coding practices

- Keep skeleton points genuinely brief since a bloated skeleton undermines the benefit of the two stage approach.
- Always send the full skeleton inside each expansion prompt so each call knows what the others cover.
- Put a hard limit on the number of points and on concurrent calls to protect your rate limit.
- Parse the skeleton defensively and fall back to a normal single call when the model does not return a clean numbered list.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain covered later in this category offers RunnableParallel which runs several prompts on the same input at once and suits the expansion stage.
- Python's asyncio with any async SDK client (OpenAI or Anthropic or Gemini) is enough on its own as the code above shows.

### 8.2 Frameworks

LangGraph covered later in this category can model a skeleton-then-expand workflow as a graph of parallel expansion steps.

### 8.3 Tools

Batch APIs covered later in this category are a poor fit when the goal is speed because a batch job may take hours to finish. They do suit offline work such as generating thousands of articles overnight where the skeleton and expansion calls can be submitted in bulk at a lower price. For self hosted models a serving engine such as vLLM batches the parallel expansion calls on the GPU automatically.

### 8.4 When to use each

Use skeleton of thoughts for long answers made of fairly independent points such as explanations and comparisons and lists of tips. Do not use it for maths problems or code or any step by step reasoning where step 3 depends on the result of step 2 because independent expansion breaks that chain. Chain of thought fits those tasks better. The original paper handled this with a router (SoT-R) that sends only suitable questions through skeleton of thoughts and answers the rest normally. You can build a simple router with a short classification prompt or a few rules. Use a direct single call for short answers where the overhead is not worth it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Skeleton of thoughts keeps long content well organized around a clear upfront structure.
- It can cut the time to a full answer sharply when expansion calls run in parallel. The original paper reported speed ups of up to about 2.4 times across the 12 models it tested.
- It needs no model changes. It works with any chat model through plain prompts and concurrent calls.

### 9.2 Drawbacks

- Expanding points independently can produce sections that do not flow smoothly together or that repeat each other.
- It performs poorly on maths and coding and multi step reasoning where later points depend on earlier ones.
- It uses more input tokens and more requests because the question and skeleton are sent with every expansion.
- It adds implementation complexity compared to a simple single pass generation.

### 9.3 Trade-offs

Skeleton of thoughts trades some added complexity for better structural organization and potentially faster generation on long-form content.

### 9.4 Common mistakes

- Letting skeleton points grow too detailed which defeats the purpose of a lightweight initial outline.
- Sending only the point text to each expansion call without the question or the full skeleton which causes repeated and off topic sections.
- Using skeleton of thoughts on reasoning questions where the points are not independent.
- Not reviewing whether expanded sections flow well together after assembly.

---

## 10. Best Practices

### 10.1 Industry standards

Teams apply skeleton of thoughts selectively. A router or a simple rule decides which requests get the skeleton treatment and everything else is answered with one call. Teams also measure latency and answer quality on a fixed test set before and after switching so the speed gain is not bought with worse answers.

### 10.2 Optimization techniques

Expand independent skeleton points in parallel and stream the skeleton to the user first so they see the structure of the answer while the details are still being written. Keep expansion prompts short and ask for a fixed length such as one or two sentences so all calls finish at about the same time. The slowest expansion decides the total time.

### 10.3 Performance recommendations

Add a final review pass checking that expanded sections flow together smoothly since independent expansion can occasionally produce inconsistencies.

---

## 11. Real Company Usage

### Microsoft Research and Tsinghua University

Skeleton of thoughts comes from a 2023 paper by researchers at Tsinghua University and Microsoft Research. It was presented at ICLR 2024. The paper is public on arXiv and is the best primary source for the method and its limits.

### OpenAI and Anthropic

The paper tested API models from OpenAI (GPT-3.5 and GPT-4) and Anthropic (Claude) along with open models. With hosted APIs the parallel expansion is just several requests sent at the same time so the method works with any chat API that allows concurrent calls.

### Meta

Meta's open LLaMA 2 chat models were among the open source models evaluated in the paper. With an open model you can run the expansions as one batch on your own GPU.

### vLLM and other serving engines

Serving engines such as vLLM use continuous batching which means requests that arrive together are decoded together on the GPU. This makes parallel expansion calls cheap on self hosted infrastructure.

### Cloud AI platforms

Platforms such as Amazon Bedrock and Azure OpenAI and Google Vertex AI meter usage by requests and tokens per minute. Every expansion call counts against those quotas so a skeleton with 8 points uses 9 requests per question. Plan quotas with that multiplier in mind.

### Chat products

Outline first answers are a familiar pattern in chat products and documentation tools. Showing an outline early and then filling it in is good for perceived speed even when the underlying system does not run the expansions in parallel.

### 11.7 Production architecture

A typical production architecture for long-form content generation drafts a skeleton first then expands sections sometimes in parallel before final assembly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small long-form content generator that first drafts a skeleton outline then expands each point into full detail.

### 12.2 Step-by-step implementation

1. Pick a long-form content task like writing an article.
2. Generate a brief skeleton outline of main points.
3. Expand each point into full detail.
4. Assemble the expanded points into the final content.

### 12.3 Production-ready approach

A production-ready approach drafts a skeleton first expands points independently where infrastructure allows parallelism and reviews final assembly for flow.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two bugs show up most. First the expanded sections repeat content or contradict each other because each was written without seeing the others. Second the skeleton comes back in an unexpected format (bullets instead of numbers or a long paragraph) so the parser finds no points and the pipeline breaks or silently returns nothing.

### 13.2 Debugging techniques

When assembled content feels inconsistent check whether each expansion prompt contained the question and the full skeleton. When the parser fails log the raw skeleton text and tighten the skeleton prompt or switch to a structured output format such as JSON which you will learn in the next module.

### 13.3 Monitoring

Monitor generation time improvements from parallel expansion confirming the added complexity is actually delivering a real speed benefit.

### 13.4 Logging

Log both the original skeleton and each expanded section making it easy to trace an inconsistency back to a specific expansion step.

### 13.5 Security

Ensure sensitive context needed for consistency is properly shared across parallel expansion steps without unnecessarily duplicating sensitive data.

### 13.6 Cost optimization

Count the cost honestly. A 5 point skeleton means 6 calls and each expansion resends the question and skeleton as input tokens. Prompt caching (covered later in this category) can reduce the cost of that repeated prefix. Keep the skeleton prompt and expansion prompt short and skip skeleton of thoughts for questions a single short call can answer.

---

## 14. Summary

### 14.1 Key takeaways

- Skeleton of thoughts drafts a short numbered outline first then expands each point in a separate call.
- Running the expansion calls in parallel cuts waiting time because many short generations finish faster than one long one.
- Every expansion prompt should include the question and the full skeleton.
- It works best for long answers with independent points and poorly for maths and code and step by step reasoning.

### 14.2 Important points to remember

- Keep the skeleton itself genuinely brief.
- Review assembled content for flow and consistency across independently expanded sections.
- The next lesson covers reflection prompting having the model review and improve its own answer.

### 14.3 Quick revision

Skeleton of thoughts drafts a short outline first then expands each point in its own call (ideally in parallel) and joins the results in order. It speeds up and organizes long answers but suits only questions whose points do not depend on each other. The next lesson covers reflection prompting having the model review and improve its own answer.

