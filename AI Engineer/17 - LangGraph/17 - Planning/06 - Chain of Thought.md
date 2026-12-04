# Chain of Thought

*AI Engineer › LangGraph › Planning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/chain-of-thought-2

Tree of Thoughts explored many partial solutions and cost many model calls. Chain of thought is the lightest reasoning technique in this module. You prompt the model to write out its intermediate steps before the final answer. It all happens inside one model call with no extra nodes or branches.

The technique was named in the 2022 Google paper "Chain-of-Thought Prompting Elicits Reasoning in Large Language Models" by Wei and others. A few months later Kojima and others showed that just adding "Let's think step by step" works even without examples. That version is called zero-shot chain of thought. On multi-step maths and logic problems both often gave large accuracy gains on big models.

![Prompting the model to think step by step showing reasoning explicitly producing a more reliable final answer](../images/chain-of-thought-2/1786089503141-374809077.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's pricing calculator agent was asked for the final price directly. It sometimes slipped on a multi-step calculation with a discount followed by GST. Adding an instruction to work step by step and end with an "Answer:" line fixed most of these slips. Nothing else in the agent changed. The written steps also made it easy to see where a wrong answer went off track.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a model is forced to jump straight to a number on a multi-step problem it has no room to work out the intermediate values. It often guesses something close but wrong. The error is also invisible because there are no steps to check.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Chain of thought is usually the cheapest reasoning improvement available. It costs one call with a longer output. It should be the first thing you try before reaching for loops or multiple agents.

---

## 2. Core Concepts

### 2.1 A simple prompt addition

Chain of thought needs no new graph structure. You add an instruction such as "think step by step" or "show your working" to an existing prompt. This is Module 8's Prompt Engineering in its simplest form. Always also ask for the final answer in a fixed format such as a last line starting with "Answer:". Your code can then extract it reliably.

### 2.2 Reasoning shown explicitly

The model writes its intermediate values before the conclusion. Each written step becomes context for the next one which is why accuracy improves. A reviewer can also follow how the answer was reached. Be careful with that trust though. Research such as Turpin and others in 2023 showed the written steps do not always reflect what actually drove the answer.

### 2.3 Few-shot chain of thought

Few-shot chain of thought shows one or two worked examples with full reasoning before the real question. This was the original method in the Wei paper and it builds on Module 8's Few-Shot Prompting. It helps most when you want a specific reasoning format such as always computing tax before discount.

### 2.4 The cheapest reasoning technique in this module

Chain of thought still uses one model call. Tree of Thoughts and Self-Correction need several. The output is longer though. A reasoning answer can easily be five or ten times the tokens of a bare number so cost and latency do grow.

### 2.5 Reasoning models already think

Reasoning models such as OpenAI's o-series and GPT-5 family and Claude with extended thinking and Gemini thinking models and DeepSeek-R1 are trained to produce a long hidden or visible reasoning trace on their own. For these models adding "think step by step" adds little. OpenAI's own guidance for reasoning models says to keep prompts simple and avoid such instructions. Control the amount of thinking with the provider setting instead. In LangChain's ChatOpenAI this is the reasoning_effort parameter. Explicit chain of thought prompts matter most for ordinary chat models like gpt-4o-mini or small local models.

| Technique | Model Calls | Output Size |
|---|---|---|
| Direct answer | 1 | Very short |
| Chain of thought | 1 | Several times longer |
| Self-consistency (several chains then vote) | N | N times chain of thought |
| Tree of Thoughts | Many | Many partial outputs plus evaluations |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using chain of thought**
> 
> - Add an explicit instruction to reason step by step.
> - Ask for the final answer on a fixed last line such as Answer: 72.
> - Optionally add a few-shot example with full worked reasoning.
> - Let the model write its reasoning and then the answer line.
> - Extract the answer line in code. Keep the reasoning for logs or for display if it is useful.

![Chain of Thought costing one prompt versus Tree of Thoughts costing several full generations](../images/chain-of-thought-2/1786089505535-913971450.png)

---

## 4. Architecture & System Design

### 4.1 No new graph structure needed

Chain of thought needs no new nodes or edges or loops. It is a prompt level change to any existing LLM node. The only structural decision is what goes into state. Store the full reasoning and the extracted answer in separate fields so later nodes use the clean answer.

---

## 5. Examples

### 5.1 A simple example

Building a zero-shot chain of thought prompt with a fixed answer format and extracting the answer from a sample reply. This part runs offline because it only handles text.

```python
import re

QUESTION = "A store had 84 items, sold 37, then received a shipment of 25 more. How many items now?"

direct_prompt = f"Answer with only the final number.\nQuestion: {QUESTION}"

cot_prompt = (
    "Think step by step. Write each step on its own line. "
    "Then write the final answer on a last line in the form 'Answer: <number>'.\n"
    f"Question: {QUESTION}"
)

sample_cot_reply = """Step 1: The store starts with 84 items.
Step 2: After selling 37 it has 84 - 37 = 47 items.
Step 3: After the shipment it has 47 + 25 = 72 items.
Answer: 72"""


def extract_answer(reply: str) -> str | None:
    match = re.search(r"^Answer:\s*(.+)$", reply, flags=re.MULTILINE)
    return match.group(1).strip() if match else None


print(direct_prompt, end="\n\n")
print(cot_prompt, end="\n\n")
print("Extracted answer:", extract_answer(sample_cot_reply))

```

Output:

```text
Answer with only the final number.
Question: A store had 84 items, sold 37, then received a shipment of 25 more. How many items now?

Think step by step. Write each step on its own line. Then write the final answer on a last line in the form 'Answer: <number>'.
Question: A store had 84 items, sold 37, then received a shipment of 25 more. How many items now?

Extracted answer: 72
```

### 5.2 A slightly bigger example

Self-consistency from Wang and others in 2022 builds on chain of thought. You sample several reasoning chains at a higher temperature and take a majority vote on the final answers. Here five sample replies to the train problem from the hands-on project are voted on. Two chains made mistakes but the majority answer is right.

```python
import re
from collections import Counter

samples = [
    "Head start is 50 km. Gap closes at 20 km/h. 50 / 20 = 2.5 hours after 3 PM.\nAnswer: 5:30 PM",
    "Train A covers 50 km by 3 PM. Relative speed 20 km/h. Time 2.5 h.\nAnswer: 5:30 PM",
    "Relative speed is 70 + 50 = 120 km/h. 50 / 120 is about 25 minutes.\nAnswer: 3:25 PM",
    "Gap of 50 km closes at 70 - 50 = 20 km/h so it takes 2 h 30 min.\nAnswer: 5:30 PM",
    "Second train needs 50 / 70 hours to cover the head start.\nAnswer: 3:43 PM",
]


def extract_answer(reply: str) -> str | None:
    match = re.search(r"^Answer:\s*(.+)$", reply, flags=re.MULTILINE)
    return match.group(1).strip() if match else None


votes = Counter(a for a in map(extract_answer, samples) if a)
answer, count = votes.most_common(1)[0]
print("Votes:", dict(votes))
print(f"Self-consistency answer: {answer} ({count} of {len(samples)} samples)")

```

Output:

```text
Votes: {'5:30 PM': 3, '3:25 PM': 1, '3:43 PM': 1}
Self-consistency answer: 5:30 PM (3 of 5 samples)
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A finance assistant computes EMIs and late fees. Every prompt that involves more than one arithmetic step asks for step by step working and a final "Answer:" line. The code reads only the answer line and then checks it with real Python arithmetic before showing it to the user. Chain of thought reduces the slips and the Python check catches the rest.

---

## 6. Code Implementation

A direct answer prompt compared with a chain of thought prompt that ends in an answer line. The correct answer is 84 − 37 + 25 = 72.

```python
import re
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)

question = "A store had 84 items, sold 37, then received a shipment of 25 more. How many items now?"


def extract_answer(reply: str) -> str:
    match = re.search(r"^Answer:\s*(.+)$", reply, flags=re.MULTILINE)
    return match.group(1).strip() if match else reply.strip()


direct = model.invoke(f"Answer with only the final number: {question}")
chain_of_thought = model.invoke(
    "Think step by step and show each step. "
    f"End with a final line in the form 'Answer: <number>'.\nQuestion: {question}"
)

print("Direct answer:", direct.content)
print("Chain of thought reasoning:\n" + chain_of_thought.content)
print("Extracted answer:", extract_answer(chain_of_thought.content))

```

This needs an OPENAI_API_KEY. Temperature 0 keeps runs repeatable. A strong model may answer 72 directly too because this sum is easy. The difference shows up on longer problems with more steps.

---

## 7. Libraries & Ecosystem

- Module 8's Prompt Templates and Few-Shot Prompting for adding reasoning instructions and worked examples.
- Python's re module or structured output for pulling the final answer out of the reasoning.
- The reasoning_effort setting on ChatOpenAI and similar thinking settings on other providers for reasoning models.
- Any LangChain chat model. No special library support is needed.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Usually the cheapest reasoning improvement in this module. It needs no extra model calls.
- Needs no new graph structure. It is a prompt change to an existing LLM node.
- Often improves accuracy on multi-step maths and logic and planning questions.
- Makes mistakes easier to locate because the steps are visible.

### 8.2 Limitations

- Longer output means more tokens and more latency. The cost can be several times that of a direct answer.
- Adds little for simple one step questions and for reasoning models that already think internally.
- The written steps can sound convincing but still be wrong or may not match how the answer was really reached.
- Free text answers need a fixed answer format or extra parsing.

### 8.3 Alternatives to consider

When one continuous chain of reasoning is not enough and the job has separate pieces that can be handed out Task Decomposition is the next topic in this module. It splits a task into sub tasks with their own nodes.

---

## 9. Best Practices

- Use chain of thought by default for multi-step reasoning or calculation on non reasoning chat models.
- Always ask for a fixed final answer line and extract it in code.
- Add few-shot worked examples from Module 8 when you need a specific reasoning format.
- Do not add step by step instructions to reasoning models. Tune their reasoning effort setting instead.
- Check numbers with real code when correctness matters instead of trusting the written arithmetic.

---

## 10. Real Company Usage

Chain of thought is one of the most widely documented prompting techniques. OpenAI's and Anthropic's and Google's prompting guides all recommend letting the model reason before answering on complex tasks for standard chat models. Anthropic's documentation also suggests separating the reasoning from the final answer with tags so code can extract the answer.

Teams commonly A/B test direct answer prompts against chain of thought prompts on their own evaluation set. They measure both accuracy and the extra token cost before making it the default.

The rise of reasoning models built the same idea into training. Models such as OpenAI's o-series and DeepSeek-R1 learn to reason at length before answering. For those models teams now control reasoning with effort settings rather than prompt wording.

---

## 11. Hands-on Project

Here is a LangGraph node that uses chain of thought on a multi-step word problem. It stores the full reasoning and the extracted final answer in separate state fields.

```python
import re
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)


class State(TypedDict):
    problem: str
    reasoning: str
    answer: str


def solve_with_reasoning(state: State) -> dict:
    prompt = (
        "Solve this problem. Think step by step and show each step of your reasoning clearly. "
        "Then give the final answer on its own last line in the form 'Answer: <answer>'.\n\n"
        f"Problem: {state['problem']}"
    )
    reply = model.invoke(prompt).content
    match = re.search(r"^Answer:\s*(.+)$", reply, flags=re.MULTILINE)
    answer = match.group(1).strip() if match else "Could not find a final answer line"
    return {"reasoning": reply, "answer": answer}


builder = StateGraph(State)
builder.add_node("solve_with_reasoning", solve_with_reasoning)
builder.add_edge(START, "solve_with_reasoning")
builder.add_edge("solve_with_reasoning", END)

graph = builder.compile()
result = graph.invoke({
    "problem": (
        "A train leaves Pune at 2 PM travelling at 50 km/h. Another train leaves the same station "
        "at 3 PM travelling at 70 km/h in the same direction. At what time does the second train catch up?"
    ),
    "reasoning": "",
    "answer": "",
})
print(result["reasoning"])
print("\nFinal answer only:", result["answer"])

```

Run this with an OPENAI_API_KEY set. The first train has a 50 km head start at 3 PM. The gap closes at 70 − 50 = 20 km/h. So it takes 50 / 20 = 2.5 hours and the correct final line is Answer: 5:30 PM. The wording of the reasoning steps changes between models but the answer field should always hold just the time.

---

## 12. Production Tips & Debugging

- Try chain of thought first before reaching for any more expensive pattern in this module.
- A/B test direct and chain of thought prompts on your own task and track accuracy and token cost together.
- Log the full reasoning but show users only the extracted answer unless the steps are useful to them.
- If the answer line is missing count it as a failure and retry. Do not guess the answer from the middle of the text.

> **Common mistake**
> 
> Two mistakes are common. The first is jumping to Tree of Thoughts or a multi-agent system for an accuracy problem that a chain of thought prompt would fix in one call. The second is adding "think step by step" to a reasoning model and paying for longer output with no gain.

---

## 13. Summary

Chain of thought asks a model to write its reasoning before the answer. It is the cheapest reasoning improvement in this module for standard chat models and often lifts multi-step accuracy a lot.

- It is a prompt level change with a fixed answer line that code can extract.
- Self-consistency votes over several chains when one chain is not reliable enough.
- Reasoning models already think internally so control them with effort settings instead.
- The next topic Task Decomposition breaks a task into separate pieces that can be handed to different nodes.

