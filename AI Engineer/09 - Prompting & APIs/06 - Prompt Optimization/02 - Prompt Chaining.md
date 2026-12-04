# Prompt Chaining

*AI Engineer › Prompting & APIs › Prompt Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-chaining

The previous lesson covered prompt iteration. This lesson covers prompt chaining connecting multiple focused prompts into one workflow where each step's output feeds into the next rather than trying to do everything in one giant complex prompt.

![Prompt 1 extracting key facts feeding into prompt 2 summarizing those facts resulting in final output built from chained steps](../images/prompt-chaining/1785882696073-454112790.png)

*This is exactly what prompt chaining does: breaking a complex task into smaller focused prompts each feeding its output into the next.*

---

## 1. Introduction

### 1.1 What is it?

Prompt chaining means breaking a complex task into a sequence of smaller focused prompts where each prompt's output becomes the input for the next.

### 1.2 Why does it exist?

Prompt chaining exists because a single overly complex prompt trying to do too much at once often performs worse than several smaller focused prompts each handling one clear step reliably.

### 1.3 Why should you learn it?

Prompt chaining is a practical widely used technique for breaking down genuinely complex tasks making each individual step easier to test debug and optimize.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An assembly line breaks a complex manufacturing process into distinct stations each handling one focused task well rather than one worker trying to build an entire product alone. Prompt chaining brings that same focused staged approach to a complex prompt-based task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's single complex prompt trying to extract analyze and summarize a document in one step performed inconsistently. Breaking it into three chained prompts each handling one stage dramatically improved reliability.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Least to most prompting in Module 3 breaks a problem into smaller pieces inside one prompt. Prompt chaining takes the same idea further. Each piece becomes its own model call so your code can check and log the result between steps.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt chain | A sequence of prompts where each step's output feeds the next |
| Stage | One focused step within a larger prompt chain |
| Handoff | Passing output from one stage of a chain into the next stage's input |
| Structured handoff | Asking a stage to return JSON or a fixed format so the next stage and your code can read it reliably |
| Gate | A plain code check between stages that stops the chain or retries when the output is wrong |

### 3.2 Fundamental principles

One giant prompt tries to do everything in a single complex step. Prompt chaining instead uses smaller focused steps each feeding the next.

![One giant prompt trying to do everything in a single complex step compared with prompt chaining using smaller focused steps each feeding the next](../images/prompt-chaining/1785882697946-235497267.png)

*This comparison shows exactly why breaking a complex task into a chain of focused steps often outperforms one overloaded prompt.*

Chains come in a few common shapes. A sequential chain runs stage after stage. A gated chain adds a code check between stages. A branching chain uses an early stage to classify the input and then picks the next prompt. A parallel chain runs several prompts on the same input and a final prompt merges their answers. Branching and parallel chains are where tools like LangGraph become useful.

### 3.3 Important components

- Individual stages each a simple focused prompt handling one clear part of the task.
- A handoff format such as JSON that passes output from one stage cleanly into the next.
- Gates in plain code that validate each handoff before the next model call.
- A final assembly step producing the complete result from the chained stages.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Break the task into smaller focused steps.
> - Write a simple prompt for each step.
> - Feed each step's output into the next prompt.
> - The final step produces the complete assembled result.

### 4.2 Internal processing

Between two model calls your own code is in control. It receives the text from stage 1 and parses it. It checks the result and only then builds the prompt for stage 2. This is the real advantage over one big prompt. You can retry a single failed stage and use a cheaper model for an easy stage. You can also skip a stage when its input is empty. Not every stage has to be a model call either. Steps such as maths or date checks or database lookups are better done in plain code.

![Breaking the task into smaller focused steps writing a simple prompt for each feeding output into the next prompt final step producing the complete assembled result](../images/prompt-chaining/1785882699676-666625605.png)

*This flow is exactly the practical process behind prompt chaining turning one hard task into several easier more reliable ones.*

### 4.3 Data flow

Prompt chaining helps most in three cases. The task is too complex for one focused prompt. The task has natural sequential stages. Or you need to check and improve reliability at each individual step.

![Where prompt chaining helps most including tasks too complex for one focused prompt tasks with natural sequential stages and improving reliability on each individual step](../images/prompt-chaining/1785882701320-196288066.png)

*Recognizing these situations is exactly what tells you when breaking a task into a chain is worth the added complexity.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application handling a multi-stage task has each stage handled by its own focused prompt. Output from one stage feeds into the next and the final stage produces the complete result.

![An application handling a multi-stage task each stage handled by its own focused prompt output from one stage feeding into the next final stage producing the complete result](../images/prompt-chaining/1785882703146-631151703.png)

*This end-to-end view is exactly how prompt chaining fits into a real application handling a genuinely complex multi-part task.*

### 5.2 Component interaction

- The next lesson covers prompt compression reducing a prompt's length without losing what matters.
- This connects to prompt iteration in the previous lesson since each stage in a chain needs its own test set and iteration.
- It also connects to skeleton of thoughts in Module 3 which uses a similar staged approach for long content.

### 5.3 Scalability considerations

A prompt chain adds a request per stage increasing overall latency compared to a single call so the number of stages should match genuine task complexity.

### 5.4 Where it fits in production

Production systems handling genuinely complex multi-part tasks commonly implement them as prompt chains rather than a single overloaded prompt.

---

## 6. Examples

### 6.1 Beginner example

A first prompt extracts key facts from a report. A second prompt turns only those facts into a short summary. Because stage 2 never sees the full report it cannot add details that were not extracted.

```text
Prompt 1 (extract):
Read the quarterly report below. List every number with what it measures.
Return one fact per line. Do not add opinions.

Report:
{report_text}

Prompt 2 (summarize):
Using only the facts below write a three sentence summary for a busy manager.
Lead with the most important number.

Facts:
{output_of_prompt_1}
```

### 6.2 Intermediate example

A three stage invoice chain extracts fields with a model and validates them against business rules and then formats a report. The validation stage does not need a model at all. A few lines of Python act as a gate.

```python
def validate_invoice(invoice):
    errors = []
    if invoice["amount"] <= 0:
        errors.append("amount must be positive")
    if len(invoice["gstin"]) != 15:
        errors.append("GSTIN must have 15 characters")
    if invoice["currency"] != "INR":
        errors.append("only INR invoices are supported")
    return errors


extracted = [
    {"amount": 11800, "gstin": "27AAPFU0939F1ZV", "currency": "INR"},
    {"amount": -500, "gstin": "27AAPFU0939F1Z", "currency": "INR"},
]

for invoice in extracted:
    errors = validate_invoice(invoice)
    if errors:
        print("Stop before formatting:", errors)
    else:
        print("Pass to formatting stage:", invoice["amount"])
```

Output:

```text
Pass to formatting stage: 11800
Stop before formatting: ['amount must be positive', 'GSTIN must have 15 characters']
```

The second invoice never reaches the formatting prompt. The chain stops early with a clear error instead of producing a neat looking report from bad data.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A document processing pipeline chains extraction and validation and formatting stages. Each stage is focused and tested on its own. When a bad result appears the team can see which stage produced it from the logs and fix only that prompt.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a two stage chain that runs offline. call_llm returns fixed text so you can see the flow without an API key. Stage 1 must return JSON with two keys and the code checks this before stage 2 runs.

```python
import json

EXTRACT_PROMPT = (
    "Extract the facts from the text as JSON with keys "
    "revenue_growth_percent (number) and launch_month (string). "
    "Return only JSON.\n\nText:\n{document}"
)
SUMMARY_PROMPT = (
    "Write a two sentence summary for a manager "
    "using only these facts:\n{facts}"
)


def call_llm(prompt):
    if prompt.startswith("Extract"):
        return '{"revenue_growth_percent": 12, "launch_month": "March"}'
    return "Revenue grew 12 percent this quarter. Demand after the March product launch drove most of it."


def extract_facts(document):
    raw = call_llm(EXTRACT_PROMPT.format(document=document))
    facts = json.loads(raw)
    missing = {"revenue_growth_percent", "launch_month"} - facts.keys()
    if missing:
        raise ValueError(f"stage 1 output is missing {sorted(missing)}")
    return facts


def summarize(facts):
    return call_llm(SUMMARY_PROMPT.format(facts=json.dumps(facts)))


def run_chain(document):
    facts = extract_facts(document)
    print("Stage 1 output:", facts)
    summary = summarize(facts)
    print("Stage 2 output:", summary)
    return summary


if __name__ == "__main__":
    document = (
        "This quarter revenue grew 12 percent compared to last year. "
        "Most of the growth came from strong demand after the new product launch in March."
    )
    run_chain(document)
```

Output:

```text
Stage 1 output: {'revenue_growth_percent': 12, 'launch_month': 'March'}
Stage 2 output: Revenue grew 12 percent this quarter. Demand after the March product launch drove most of it.
```

To use a real model replace call_llm with an API call. The rest of the chain stays the same. With the OpenAI Python SDK it looks like this.

```python
from openai import OpenAI

client = OpenAI()


def call_llm(prompt):
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text
```

### 7.2 Code explanation

- EXTRACT_PROMPT and SUMMARY_PROMPT are two separate focused prompts. Each one does a single job.
- extract_facts parses stage 1 output as JSON and raises an error if a key is missing. This gate stops bad data from reaching stage 2.
- summarize builds the second prompt from the checked facts only.
- run_chain prints the output of both stages so you can see exactly how information flows through the chain.

### 7.3 Best coding practices

- Keep each stage's prompt focused on one clear testable task rather than combining multiple concerns.
- Log the output of every stage making it easy to debug exactly where a chain produced an unexpected result.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain covered in the Frameworks and Tools module lets you pipe a prompt into a model and then into a parser as one runnable chain.
- LangGraph covered in the same module suits chains with branches and loops and retries.

### 8.2 Frameworks

DSPy covered in the Frameworks and Tools module can treat a prompt chain as a composed pipeline and optimise the prompts of every stage against one metric.

### 8.3 Tools

Prompt evaluation tools from Module 5 help test each stage of a chain on its own. Tracing tools such as LangSmith and Langfuse show the input and output of every stage in one view.

### 8.4 When to use each

Use prompt chaining for genuinely complex multi-stage tasks. Use a single focused prompt for simpler tasks where a chain would add unnecessary latency.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each focused stage is easier to test debug and optimize independently.
- Breaking a complex task into stages often produces more reliable overall results than one overloaded prompt.

### 9.2 Drawbacks

- Each additional stage adds latency and cost from an extra model call.
- A poor handoff between stages can propagate an early error through the rest of the chain.

### 9.3 Trade-offs

Prompt chaining trades some added latency and cost for meaningfully better reliability on genuinely complex multi-stage tasks.

### 9.4 Common mistakes

- Chaining a task that a single well-written prompt could actually handle well adding unnecessary latency.
- Not validating output at each stage letting an early error silently propagate through the rest of the chain.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice chains prompts for genuinely complex multi-part tasks keeping each stage focused and independently testable.

### 10.2 Optimization techniques

Validate output at each stage before passing it to the next catching errors early rather than letting them propagate.

### 10.3 Performance recommendations

Measure whether a chained approach genuinely outperforms a single well-optimized prompt for a given task before committing to the added complexity.

---

## 11. Real Company Usage

### 11.1 Google

Researchers from Google and the University of Washington published AI Chains at CHI 2022. The paper showed that splitting a task into chained LLM steps made results better and easier for users to control. Google's Gemini prompting guide also suggests chaining prompts for complex tasks.

### 11.2 OpenAI

OpenAI's prompt engineering guidance recommends splitting complex tasks into simpler subtasks where the output of one step is used in the next.

### 11.3 Anthropic

Anthropic's engineering post Building effective agents describes prompt chaining as a core workflow pattern. It recommends adding programmatic gates between steps to check that the process is on track.

### 11.4 LangChain

LangChain's expression language builds chains by piping a prompt template into a model and then into an output parser. Each piece is a separate step that you can test and swap.

### 11.5 Amazon

Amazon Bedrock Flows lets teams link prompts and knowledge bases and Lambda functions into one visual workflow where each node passes its output to the next.

### 11.6 Microsoft

Microsoft's open source prompt flow toolkit builds an executable flow from LLM nodes and Python nodes. Each node's output feeds the next node's input.

### 11.7 Production architecture

A typical production architecture implements a genuinely complex task as a chain of focused independently tested and monitored prompt stages.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small three-stage prompt chain that extracts validates and formats data from a piece of text.

### 12.2 Step-by-step implementation

1. Write a focused prompt for an extraction stage.
2. Write a focused prompt for a validation stage using the extracted output.
3. Write a focused prompt for a formatting stage using the validated output.
4. Chain the three stages together and test the full pipeline.

### 12.3 Production-ready approach

A production-ready approach keeps each chain stage focused and independently tested validates output at every handoff and logs each stage for debugging.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an early stage's subtle error silently propagating through the rest of the chain producing a confusing final result.

### 13.2 Debugging techniques

When a chain produces an unexpected final result inspect the output of each individual stage to find exactly where the problem first appeared.

### 13.3 Monitoring

Monitor each stage of a chain independently since a problem localized to one stage is easier to fix than debugging the whole chain as a black box.

### 13.4 Logging

Log the input and output of every stage in a chain making the full data flow visible for debugging.

### 13.5 Security

Validate data passed between stages especially if any stage processes untrusted user input before handing off to the next.

### 13.6 Cost optimization

Balance the number of chain stages against cost since each additional stage adds a full model call's worth of latency and expense.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt chaining breaks a complex task into a sequence of smaller focused prompts.
- Each stage's output feeds into the next with the final stage producing the complete result.
- It improves reliability on complex tasks at the cost of added latency and complexity.

### 14.2 Important points to remember

- Keep each stage focused on one clear testable task.
- Validate output at every handoff to catch errors early.
- The next lesson covers prompt compression reducing a prompt's length without losing what matters.

### 14.3 Quick revision

Prompt chaining breaks a complex task into a sequence of smaller focused prompts each feeding its output into the next improving reliability on genuinely complex tasks. The next lesson covers prompt compression reducing a prompt's length without losing what matters.

