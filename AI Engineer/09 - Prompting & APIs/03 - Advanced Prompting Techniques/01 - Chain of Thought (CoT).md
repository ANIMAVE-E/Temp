# Chain of Thought (CoT)

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/chain-of-thought-cot

This lesson starts a new module Advanced Prompting Techniques covering more sophisticated approaches built on top of the fundamentals from the previous module. It begins with chain of thought often called CoT one of the most influential prompting techniques for improving reasoning.

![A complex question asked directly compared with let us think step by step added to the prompt resulting in the model reasoning through steps before answering](../images/chain-of-thought-cot/1785879560169-928094389.png)

*This is exactly what chain of thought prompting does: encouraging the model to reason through intermediate steps before jumping to a final answer.*

---

## 1. Introduction

### 1.1 What is it?

Chain of thought prompting means encouraging a model to work through a problem step by step and write out its intermediate reasoning before giving a final answer. The idea was introduced in the 2022 paper "Chain-of-Thought Prompting Elicits Reasoning in Large Language Models" by Wei and colleagues at Google.

### 1.2 Why does it exist?

Chain of thought exists because models often make mistakes when asked to jump straight to a complex answer but perform noticeably better when guided to reason through the problem in smaller steps.

### 1.3 Why should you learn it?

Chain of thought is one of the most reliable widely used techniques for improving accuracy on multi-step reasoning tasks making it essential for anyone building on top of complex problem-solving.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student solving a tricky math word problem is far more likely to get it right by writing out each step than by trying to jump straight to the answer in their head. Chain of thought prompting encourages a model to work the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a financial calculation tool found that direct prompts made calculation errors on multi-step problems. Adding "let's think step by step" to the prompt noticeably improved accuracy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Self-consistency prompting and tree of thoughts covered next in this module both build directly on the basic idea introduced here: reasoning explicitly before answering.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chain of thought | A sequence of intermediate reasoning steps leading to a final answer |
| Reasoning path | The visible trail of steps a model took to reach its conclusion |
| Intermediate step | One piece of reasoning contributing to the final answer not the answer itself |

### 3.2 Fundamental principles

A direct answer has the model jump straight to a conclusion that can skip steps. Chain of thought instead has the model reason through intermediate steps first.

![A direct answer having the model jump straight to a conclusion and skip steps compared with chain of thought having the model reason through intermediate steps first](../images/chain-of-thought-cot/1785879562598-636854051.png)

*This comparison is exactly why chain of thought tends to catch errors that a direct jump-to-the-answer approach would miss.*

### 3.3 Important components

- A trigger phrase like "let's think step by step" encouraging explicit reasoning.
- Intermediate steps each building logically toward the final answer.
- A final answer clearly stated after the reasoning is complete.

### 3.4 Zero-shot CoT and few-shot CoT

There are two classic ways to trigger chain of thought. Few-shot CoT puts one or more worked examples in the prompt where each example shows the reasoning steps before the answer. This was the method in the original Google paper. Zero-shot CoT simply adds a trigger sentence such as "Let's think step by step" with no examples. Kojima and colleagues showed in 2022 that this one sentence alone gives large gains on arithmetic and logic benchmarks.

| Style | What goes in the prompt | When to use it |
|---|---|---|
| Zero-shot CoT | The question plus a trigger sentence | Quick improvement with no examples to write |
| Few-shot CoT | Worked examples that show reasoning then the new question | When you want a specific reasoning format or the task is domain specific |

### 3.5 CoT and reasoning models

Since late 2024 many models are trained to reason before they answer. OpenAI's o series and GPT-5 reasoning modes Anthropic's Claude with extended thinking and Gemini thinking models all produce a hidden or summarised chain of thought on their own. For these models adding "think step by step" adds little and OpenAI's reasoning guide advises against it. You control their reasoning with settings such as reasoning effort or a thinking budget instead. Explicit CoT prompting still matters for standard chat models smaller open models and any case where you want the reasoning written out in a fixed format.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Ask a question needing multiple reasoning steps.
> - Prompt the model to reason step by step.
> - The model works through intermediate steps explicitly.
> - A final answer is reached with a visible checkable reasoning path.

### 4.2 Internal processing

Why does writing steps help at all? A model produces one token at a time and every token it writes becomes part of the context for the next one. When the model writes "120 - 45 = 75" it can then use 75 as a fact in the next step. Without that written step it has to do the whole calculation inside a single prediction of the final number which is where errors creep in. Chain of thought gives the model more tokens and so more computation to spend on a hard question. The gains were largest in large models. Small models often wrote fluent but wrong reasoning.

![Asking a question needing multiple reasoning steps prompting step by step reasoning model working through intermediate steps final answer reached with a checkable reasoning path](../images/chain-of-thought-cot/1785879564521-241712982.png)

*This flow is exactly the practical structure behind chain of thought prompting from a complex question to a verifiable step-by-step answer.*

### 4.3 Data flow

Chain of thought helps most for multi-step math problems logic puzzles and deductions and complex decisions with several factors. In an application the flow is simple. The question goes into a prompt with a CoT trigger or worked examples. The model returns reasoning followed by a clearly marked final answer. Your code extracts the final answer for the user and stores the reasoning in logs for review.

![Tasks where chain of thought helps most including multi-step math problems logic puzzles and deductions and complex decisions with several factors](../images/chain-of-thought-cot/1785879566604-576129085.png)

*Recognizing these task types is exactly what helps decide when the extra reasoning steps of chain of thought are worth the added tokens.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application sending a complex reasoning task requests step by step reasoning in the prompt. The model generates intermediate reasoning then a final answer and the reasoning path stays available for review or debugging.

![An application sending a complex reasoning task prompt requesting step by step reasoning model generating intermediate reasoning then a final answer reasoning path available for review](../images/chain-of-thought-cot/1785879568486-727901588.png)

*This end-to-end view is exactly why chain of thought is valuable beyond just accuracy: it produces a reasoning trail that can be reviewed or debugged.*

### 5.2 Component interaction

- The next lesson covers self-consistency prompting checking reasoning by comparing several paths.
- This connects directly to instruction covered in an earlier module since the "think step by step" phrase is itself a specific kind of instruction.
- It also connects to multi-step reasoning covered later in this category as a broader technique building on this same foundation.

### 5.3 Scalability considerations

Chain of thought prompts produce longer responses using more tokens and taking more time than a direct answer that matters at high request volumes.

### 5.4 Where it fits in production

Production systems selectively apply chain of thought to genuinely complex tasks avoiding the extra cost and latency for simple ones that do not need it.

---

## 6. Examples

### 6.1 Beginner example

Adding "Let's think step by step" to the question "A store had 120 apples. It sold 45 in the morning and 30 in the afternoon. How many are left?" The model now writes 120 - 45 = 75 and then 75 - 30 = 45 before answering 45 instead of guessing a number in one go.

### 6.2 Intermediate example

Asking a model to compare three cloud hosting plans step by step by listing the monthly cost of each then the limits that matter for your traffic and only then recommending one. Each step is a checkpoint you can read and verify.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A financial analysis tool uses chain of thought prompting for multi-step calculations both improving accuracy and giving analysts a reviewable reasoning trail to verify the result.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below builds a zero-shot CoT prompt and a few-shot CoT prompt for the same question. It then parses the final answer out of a sample model response using the "Final answer:" marker that the prompt asks for.

```python
import re

COT_TRIGGER = (
    "Let's think step by step. Show each step of your reasoning, "
    "then give the result on a last line that starts with 'Final answer:'."
)

FEW_SHOT_EXAMPLE = """Q: A shop had 50 pens. It sold 12 and then received 20 more. How many pens does it have now?
A: The shop starts with 50 pens. After selling 12 it has 50 - 12 = 38. After receiving 20 it has 38 + 20 = 58.
Final answer: 58"""


def zero_shot_cot(question):
    return f"{question}\n\n{COT_TRIGGER}"


def few_shot_cot(question):
    return f"{FEW_SHOT_EXAMPLE}\n\nQ: {question}\nA:"


def extract_final_answer(response):
    match = re.search(r"Final answer:\s*(.+)", response)
    return match.group(1).strip() if match else None


if __name__ == "__main__":
    question = (
        "A store had 120 apples. It sold 45 in the morning and 30 in the afternoon. "
        "How many apples are left?"
    )
    print("--- zero-shot CoT prompt ---")
    print(zero_shot_cot(question))
    print("--- few-shot CoT prompt ---")
    print(few_shot_cot(question))

    sample_response = """The store starts with 120 apples.
In the morning it sells 45, so 120 - 45 = 75 remain.
In the afternoon it sells 30, so 75 - 30 = 45 remain.
Final answer: 45"""
    print("--- parsed answer ---")
    print(extract_final_answer(sample_response))

```

Running it prints the following output.

```text
--- zero-shot CoT prompt ---
A store had 120 apples. It sold 45 in the morning and 30 in the afternoon. How many apples are left?

Let's think step by step. Show each step of your reasoning, then give the result on a last line that starts with 'Final answer:'.
--- few-shot CoT prompt ---
Q: A shop had 50 pens. It sold 12 and then received 20 more. How many pens does it have now?
A: The shop starts with 50 pens. After selling 12 it has 50 - 12 = 38. After receiving 20 it has 38 + 20 = 58.
Final answer: 58

Q: A store had 120 apples. It sold 45 in the morning and 30 in the afternoon. How many apples are left?
A:
--- parsed answer ---
45
```

### 7.2 Code explanation

- zero_shot_cot appends a trigger sentence that also asks for a fixed "Final answer:" line so the answer is easy to find.
- few_shot_cot places one worked example before the new question. The model copies the pattern of showing steps and then the answer.
- extract_final_answer uses a regular expression to pull the text after "Final answer:". It returns None when the marker is missing so the caller can retry instead of using bad data.
- The sample response stands in for a real model reply so the parsing can be tested without an API key.

### 7.3 Best coding practices

- Reserve chain of thought for genuinely complex multi-step tasks since it adds tokens and latency unnecessarily for simple ones.
- Parse out the final answer from the reasoning trail programmatically if only the answer is needed downstream.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DSPy whose dspy.ChainOfThought module adds a reasoning field before the output field of any task signature.
- LangChain prompt templates and few-shot templates for storing worked CoT examples and filling in the new question.
- promptfoo for running a direct prompt and a CoT prompt over the same test set and comparing accuracy.

### 8.2 Frameworks

DSPy can also optimise which worked examples go into a few-shot CoT prompt by measuring task accuracy on a small labelled set.

### 8.3 Tools

Prompt playgrounds let you directly compare a direct-answer prompt against a chain of thought version for the same question.

### 8.4 When to use each

Use chain of thought for tasks with multiple reasoning steps and skip it for simple single-step tasks where it adds unnecessary length.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Chain of thought noticeably improves accuracy on multi-step reasoning and math tasks.
- It produces a reviewable reasoning trail useful for debugging or building trust in a result.

### 9.2 Drawbacks

- It increases response length adding to both cost and latency.
- A model can occasionally produce plausible-looking but flawed reasoning still arriving at a wrong answer.

### 9.3 Trade-offs

Chain of thought trades extra tokens and latency for meaningfully better accuracy on genuinely complex reasoning tasks.

### 9.4 Common mistakes

- Applying chain of thought to simple tasks that do not need it wasting tokens unnecessarily.
- Trusting the final answer without reviewing whether the reasoning steps actually support it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves chain of thought for tasks genuinely requiring multi-step reasoning testing it against direct prompting to confirm the benefit.

### 10.2 Optimization techniques

Ask the model to clearly separate its reasoning from its final answer making the final answer easy to extract programmatically.

### 10.3 Performance recommendations

Measure accuracy improvements from chain of thought on your specific task since the benefit varies depending on how reasoning-heavy the task actually is.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced chain of thought prompting in the 2022 paper by Wei and colleagues which showed large gains on math and reasoning benchmarks.

### 11.2 OpenAI

OpenAI's o series models were trained to produce a chain of thought internally before answering. Its reasoning best practices guide tells developers not to add "think step by step" to these models.

### 11.3 Meta

Meta's Llama prompting guide shows chain of thought as a way to improve reasoning on open models where there is no built-in thinking mode.

### 11.4 Anthropic

Anthropic documents both prompting Claude to think step by step inside tags and an extended thinking mode where the model reasons within a token budget that the developer sets.

### 11.5 Amazon

Amazon Bedrock prompt engineering guidance includes chain of thought examples for multi-step questions.

### 11.6 Microsoft

Microsoft's Azure OpenAI prompt engineering techniques page has a section on chain of thought prompting for breaking a task into steps.

### 11.7 Production architecture

A typical production architecture applies chain of thought selectively based on task complexity and extracts the final answer with a clear parsing step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool comparing direct-answer and chain of thought prompts on a set of multi-step math word problems.

### 12.2 Step-by-step implementation

1. Write a few multi-step math word problems.
2. Build both a direct-answer prompt and a chain of thought prompt for each.
3. Compare which version tends to produce more accurate final answers.
4. Note how much longer the chain of thought responses are.

### 12.3 Production-ready approach

A production-ready approach applies chain of thought selectively to genuinely complex tasks measures its accuracy benefit and parses out the final answer cleanly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is downstream code failing to correctly parse the final answer out of a longer chain of thought response.

### 13.2 Debugging techniques

When accuracy is still low even with chain of thought review the actual reasoning steps to see exactly where the logic breaks down.

### 13.3 Monitoring

Monitor both accuracy and response length over time since chain of thought responses can grow unexpectedly verbose for certain inputs.

### 13.4 Logging

Log the full reasoning trail alongside the final answer supporting debugging and building trust in results that need review.

### 13.5 Security

Do not show raw reasoning to end users without review since it can repeat sensitive input or internal rules. The reasoning text can also look convincing while not matching how the model actually reached its answer. Research from Anthropic and others has shown that stated reasoning is not always faithful so treat it as a debugging aid rather than proof.

### 13.6 Cost optimization

Apply chain of thought selectively only where it measurably improves results since the added token count applies to every single response.

---

## 14. Summary

### 14.1 Key takeaways

- Chain of thought prompts a model to reason through intermediate steps before answering.
- It noticeably improves accuracy on multi-step reasoning math and logic tasks.
- It adds cost and latency so it should be applied selectively to genuinely complex tasks.

### 14.2 Important points to remember

- Reserve chain of thought for genuinely multi-step tasks.
- Parse the final answer clearly out of the reasoning trail.
- The next lesson covers self-consistency prompting checking reasoning by comparing several paths.

### 14.3 Quick revision

Chain of thought prompts a model to reason through intermediate steps before answering meaningfully improving accuracy on multi-step reasoning tasks. The next lesson covers self-consistency prompting checking reasoning by comparing several paths.

