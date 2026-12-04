# Prompt Optimization

*AI Engineer › LangGraph › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/prompt-optimization

Module 8's Prompt Engineering focused on correctness getting the model to produce the right answer at all. Prompt Optimization assumes a prompt already works and asks a different question: can it be made shorter and cheaper without losing that correctness? Every input token is billed on every call and adds a little processing time before the first output token. Output tokens cost more and are produced one at a time so they usually decide how long a call takes.

This is a distinct later-stage optimization pass applied once a prompt from Module 8 is already known to work not a substitute for getting the prompt right in the first place.

![Prompt Optimization shorter tighter prompts faster generation lower cost per call](../images/prompt-optimization/1786095156476-222331810.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's system prompt built carefully following Module 8's prompt engineering practices had grown to include several redundant examples and verbose explanations accumulated over months of iteration all correct but bloated. Trimming it down to only the instructions and examples that measurably affected output quality cut the prompt's token count by nearly half with zero change in the model's actual answers and a real reduction in per-call latency and cost.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A working prompt correct per Module 8's standards can still carry real unnecessary token bloat that adds genuine latency and cost to every single call without improving the actual answer.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Prompt optimization trims a working prompt to only what affects output quality reducing per-call latency and cost without changing Module 8's already-established correctness.

---

## 2. Core Concepts

### 2.1 Correctness first optimization second

This is the key difference from Module 8. Optimization only starts once a prompt is already verified correct. Trimming is never the way to get a prompt right in the first place.

### 2.2 Removing redundant examples

Module 8's few-shot prompting sometimes accumulates more examples than needed each additional example past the point of measurable improvement is pure token cost.

### 2.3 Tightening verbose instructions

Instructions that restate the same guidance in multiple ways common after iterative prompt development can often be condensed to a single clear statement without losing correctness.

### 2.4 Measuring before and after

Every trim should be checked against Module 26's test suite before you keep the shorter version. Measure the token count with tiktoken and the pass rate with your tests so both numbers move in the right direction.

### 2.5 Shorter answers save more time than shorter prompts

A model reads the whole prompt in one fast pass but writes its answer token by token. Cutting a 300 token answer to 30 tokens usually saves far more time than cutting the prompt by the same amount. Ask for the exact format you need such as one word or a JSON object and set max_tokens so a runaway answer cannot grow without limit.

### 2.6 Put fixed text first for provider prompt caching

OpenAI automatically caches the start of prompts that are 1,024 tokens or longer and Anthropic does the same when you mark blocks with cache_control. A cache hit bills those input tokens at a discount and speeds up the call but only when the start of the prompt is identical. So put the system prompt policies and examples first and the user's question last. The script below counts how many tokens two requests share from the start.

```python
import tiktoken

encoding = tiktoken.encoding_for_model("gpt-4o-mini")

policy = "Refunds are allowed within 7 days of delivery for unused items. " * 40

def shared_prefix_tokens(a: str, b: str) -> int:
    ta, tb = encoding.encode(a), encoding.encode(b)
    count = 0
    for x, y in zip(ta, tb):
        if x != y:
            break
        count += 1
    return count

q1, q2 = "Can I return my shoes?", "How long do refunds take?"

static_first = (f"{policy}\nQuestion: {q1}", f"{policy}\nQuestion: {q2}")
question_first = (f"Question: {q1}\n{policy}", f"Question: {q2}\n{policy}")

print("Static text first, shared prefix:", shared_prefix_tokens(*static_first), "tokens")
print("Question first, shared prefix:", shared_prefix_tokens(*question_first), "tokens")
```

Output:

```text
Static text first, shared prefix: 563 tokens
Question first, shared prefix: 2 tokens
```

With the question first the two prompts differ from the second token so nothing can be reused even though 98 percent of the text is the same.

| Concern | Addressed By |
|---|---|
| Getting the right answer at all | Module 8's Prompt Engineering |
| Getting that same right answer with fewer input tokens | Trimming instructions and examples this topic |
| Getting the answer back faster | Shorter output formats and max_tokens this topic |
| Paying less for a long fixed prompt | Ordering fixed text first for provider prompt caching this topic |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow optimizing a working prompt**
> 
> - Start from a prompt already verified correct exactly Module 8's standard.
> - Remove redundant examples or instructions one at a time.
> - Re-run Module 26's test suite after each trim to confirm output quality held.
> - Keep only the trims that preserved correctness while reducing token count.

![Module 8 focused on correctness this topic focused on the same right answer at a lower speed and cost](../images/prompt-optimization/1786095158863-96173983.png)

---

## 4. Architecture & System Design

### 4.1 An optimization pass not a rewrite

Prompt optimization changes only the prompt's wording and length the graph's structure nodes and routing from earlier modules stay entirely untouched.

---

## 5. Examples

### 5.1 A simple example

Trimming a verbose system prompt's restated instructions down to one clear statement. Section 6 measures this with tiktoken.

### 5.2 A slightly bigger example

Cutting a Module 8 few-shot prompt from five examples to three. Keep the cut only if your regression tests still pass with three.

```python
import tiktoken

encoding = tiktoken.encoding_for_model("gpt-4o-mini")

examples = [
    ("Loved the quick delivery", "positive"),
    ("Package arrived damaged", "negative"),
    ("It works as described", "neutral"),
    ("Best purchase this year", "positive"),
    ("Support never replied", "negative"),
]

def few_shot_prompt(shots: list[tuple[str, str]]) -> str:
    lines = [f"Feedback: {text}\nLabel: {label}" for text, label in shots]
    return "Label each feedback as positive, negative or neutral.\n\n" + "\n\n".join(lines)

five_shot = few_shot_prompt(examples)
three_shot = few_shot_prompt(examples[:3])

print(f"Five examples: {len(encoding.encode(five_shot))} tokens")
print(f"Three examples: {len(encoding.encode(three_shot))} tokens")
```

Output:

```text
Five examples: 62 tokens
Three examples: 41 tokens
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team ran their prompt through several trimming iterations each verified against Module 26's regression test suite eventually cutting their system prompt's token count by nearly half while keeping accuracy on their test set completely unchanged translating directly into a measurable reduction in their monthly LLM bill.

---

## 6. Code Implementation

Comparing token count before and after trimming a verbose prompt verified against a small regression test.

```python
import tiktoken

encoding = tiktoken.encoding_for_model("gpt-4o-mini")

verbose_prompt = """You are a helpful customer support assistant.
Please be helpful and courteous at all times.
Make sure to always be polite and professional in your responses.
Respond to the customer's question below."""

optimized_prompt = """You are a helpful, professional customer support assistant."""

print(f"Verbose: {len(encoding.encode(verbose_prompt))} tokens")
print(f"Optimized: {len(encoding.encode(optimized_prompt))} tokens")
```

Output:

```text
Verbose: 36 tokens
Optimized: 10 tokens
```

---

## 7. Libraries & Ecosystem

- tiktoken for measuring a prompt's token count before and after trimming. encoding_for_model("gpt-4o-mini") returns the o200k_base encoding.
- Module 26's pytest-based test suite for verifying a trimmed prompt still produces correct output.
- The max_tokens setting on ChatOpenAI or ChatAnthropic for capping answer length.
- Provider prompt caching which is automatic on OpenAI for long prompts and enabled with cache_control on Anthropic.
- Module 21's tracing tools for measuring the real latency and token difference a trimmed prompt produces.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reduces per-call latency and cost directly exactly this topic's real-life example's nearly fifty percent token reduction.
- Requires no change to Module 8's already-verified correctness only removing genuine redundancy.
- Compounds with every earlier optimization in this module applying to every single call the graph makes.

### 8.2 Limitations

- A trim applied without re-testing against Module 26's suite risks silently breaking correctness that took real effort to establish.
- Diminishing returns set in once a prompt is already reasonably tight further trimming risks more than it saves.

### 8.3 Alternatives to consider

For reducing tokens specifically in the conversation history or retrieved context rather than the fixed system prompt itself Token Reduction the next topic addresses a different part of the overall prompt.

---

## 9. Best Practices

- Only optimize a prompt already verified correct through Module 8's standards never as a substitute for getting it right first.
- Re-run Module 26's regression test suite after every trim confirming output quality held.
- Measure token count directly with tiktoken quantifying the real savings rather than trimming by feel alone.

---

## 10. Real Company Usage

Teams with a mature well-tested prompt commonly run a dedicated optimization pass specifically to trim accumulated redundancy exactly this topic's real-life example.

Companies treat Module 26's test suite as the safety net making this kind of trimming safe rather than a risky guess-and-check process.

Measuring real token count and latency before and after trimming rather than trimming by intuition alone is considered standard practice for this optimization.

---

## 11. Hands-on Project

Here is a script that trims a verbose prompt and runs a small regression check to confirm the model's labels stay correct. Both prompts ask for a one word answer so the check can compare the start of each reply. It needs an OpenAI API key.

```python
import tiktoken
from langchain_openai import ChatOpenAI

encoding = tiktoken.encoding_for_model("gpt-4o-mini")
model = ChatOpenAI(model="gpt-4o-mini")

verbose_prompt = """You are a helpful assistant that classifies customer feedback.
Please carefully read the feedback and think about the sentiment.
Make sure to be accurate and thoughtful in your classification.
Classify the following feedback as positive, negative, or neutral: {feedback}
Answer with one word."""

optimized_prompt = """Classify as positive, negative or neutral. One word.
{feedback}"""

test_cases = [
    ("This product is amazing, best purchase ever!", "positive"),
    ("Terrible experience, would not recommend.", "negative"),
    ("It's fine, does what it's supposed to.", "neutral"),
]

def run_regression_test(prompt_template: str, label: str):
    print(f"\n{label} ({len(encoding.encode(prompt_template))} tokens):")
    correct = 0
    for feedback, expected in test_cases:
        response = model.invoke(prompt_template.format(feedback=feedback)).content.strip().lower()
        if response.startswith(expected):
            correct += 1
    print(f"  Passed {correct}/{len(test_cases)} regression cases")

run_regression_test(verbose_prompt, "Verbose prompt")
run_regression_test(optimized_prompt, "Optimized prompt")
```

The verbose template is 54 tokens and the optimized one is 15. If both pass the same regression cases the shorter prompt is the one to keep. On a real product use dozens of cases from Module 26's suite rather than three since a small set can hide a regression.

---

## 12. Production Tips & Debugging

- Always re-run a regression test suite exactly Module 26's discipline after trimming never trust a trim by inspection alone.
- Trim incrementally one change at a time making it easy to identify exactly which cut if any actually hurt correctness.
- Track token count and cost over time as prompts naturally accumulate additions during ongoing development.

> **Common mistake**
> 
> Trimming several parts of a prompt at once without testing between each change then discovering a correctness regression with no way to tell which specific cut actually caused it.

---

## 13. Summary

Prompt optimization trims a working prompt to only what affects output quality reducing per-call latency and cost without changing Module 8's already-established correctness.

- It only ever applies to a prompt already verified correct never as a substitute for Module 8's prompt engineering.
- Every trim should be re-verified against Module 26's test suite before being kept.
- The next topic Token Reduction addresses a related but distinct concern managing the size of conversation history and retrieved context rather than the fixed prompt itself.

