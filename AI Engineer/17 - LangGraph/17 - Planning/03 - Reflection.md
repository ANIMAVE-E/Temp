# Reflection

*AI Engineer › LangGraph › Planning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/reflection-2

Module 16's Critic Agent used a separate agent to judge work. Reflection is a lighter technique. The same model looks back at its own answer and critiques it and then writes a revised version. No second agent is involved.

The pattern has three steps. Generate an answer. Ask the model to review that answer against the question with a specific checklist. Ask it to revise using the review. Published methods such as Self-Refine (Madaan et al. 2023) and Reflexion (Shinn et al. 2023) build on this idea. In this lesson you will build a reflection graph in LangGraph and learn when self review helps and when it does not.

![Generating an answer reflecting on it improving based on that reflection](../images/reflection-2/1786089322912-881361926.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A tutoring app found that a model answering maths questions in one shot sometimes used the wrong formula. A common slip was treating the perimeter of a rectangle as length plus width instead of twice that. Adding a reflection step that asked the model to check the formula and each arithmetic step caught many of these slips before the student saw the answer.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A first attempt can contain errors the model is able to spot when asked to check. Without a review step those errors go straight to the user.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Reflection adds a self review and a revision before the answer is final. It needs no second agent and fits into almost any existing graph.

---

## 2. Core Concepts

### 2.1 Self-review not external review

In reflection the same model or the same agent reviews its own output. That is the key difference from the Critic Agent which uses a separate prompt and often a separate model. Self review is cheaper but less independent. A model can repeat the same mistake when it checks its own work.

### 2.2 An explicit reflection prompt

"Check your work" is too vague. A good reflection prompt includes the original question and the answer and a checklist of the errors that are common for this task. For maths the list is formula and units and arithmetic. For code it is edge cases and error handling. Ask the model to list every error or reply with a fixed phrase such as NO ISSUES so your router can detect when to stop.

### 2.3 Revising based on the reflection

The revise step gets the question and the previous answer and the review and writes a corrected answer. Keep the question in every prompt. A reflect step that sees only the answer cannot tell whether the answer actually responds to the question.

### 2.4 Lighter weight than a separate critic

A single reflection adds two model calls. One to reflect and one to revise. That is still cheaper than a full critic agent with its own setup. It is also less reliable. Huang et al. 2023 showed that when models revise their reasoning with no outside signal the answer often does not improve and can get worse. Reflection works best when the review has something concrete to check against such as a test result or a checklist or a tool output.

| Pattern | Who reviews | Extra cost | Independence |
|---|---|---|---|
| Critic Agent (Module 16) | A separate agent with its own prompt | Critic call plus revision | Higher |
| Reflection (this topic) | The same model reviewing its own answer | Reflect call plus revise call | Lower |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using reflection**
> 
> - Generate an initial answer to the question.
> - Ask the model to check that answer against the question with a specific checklist.
> - If the review finds errors ask the model to revise using the review.
> - Repeat until the review says NO ISSUES or a round limit is reached.

![Critic Agent using a separate agent to evaluate versus reflection having the same agent evaluate itself](../images/reflection-2/1786089324770-757321580.png)

---

## 4. Architecture & System Design

### 4.1 A cheap lightweight self-improvement step

Reflection is a small loop. A generate node runs once. A reflect node and a revise node then alternate until the review is clean or the limit is reached. Most of the gain comes in the first round. After two or three rounds the model tends to approve its own work or make cosmetic changes so a limit of two or three rounds is usually enough.

| When reflection helps | When it helps little |
|---|---|
| There is a clear checklist such as formula and units | The question needs knowledge the model does not have |
| A tool result or test output can be included in the review | The review has no outside signal at all |
| Errors are slips the model can recognise | The model is confidently wrong in the same way each time |

---

## 5. Examples

### 5.1 A simple example

A reflection pass on a rectangle question. FakeListChatModel returns scripted replies so you can see the three steps without an API key. The draft uses the wrong formula and the review catches it.

```python
from langchain_core.language_models.fake_chat_models import FakeListChatModel

model = FakeListChatModel(responses=[
    "Width = 40 - 12 = 28 so area = 12 x 28 = 336",
    "Error: perimeter is 2 x (length + width) so width = 40 / 2 - 12 = 8 not 28",
    "Width = 20 - 12 = 8 so area = 12 x 8 = 96",
])

question = "A rectangle has a perimeter of 40 and a length of 12. What is its area?"
draft = model.invoke(question).content
review = model.invoke(
    f"Question: {question}\nAnswer: {draft}\n"
    "Check each step. Is the formula right? Is the arithmetic right? List every error."
).content
final = model.invoke(f"Question: {question}\nAnswer: {draft}\nReview: {review}\nWrite the corrected answer.").content

print("Draft: ", draft)
print("Review:", review)
print("Final: ", final)
```

Output:

```text
Draft:  Width = 40 - 12 = 28 so area = 12 x 28 = 336
Review: Error: perimeter is 2 x (length + width) so width = 40 / 2 - 12 = 8 not 28
Final:  Width = 20 - 12 = 8 so area = 12 x 8 = 96
```

### 5.2 A slightly bigger example

A reflection loop in LangGraph that stops when the review says NO ISSUES or after three rounds. The scripted model makes a percentage mistake first.

```python
from typing import TypedDict
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langgraph.graph import StateGraph, START, END

model = FakeListChatModel(responses=[
    "Simple interest on 10000 at 8 percent for 3 years is 10000 x 8 x 3 = 240000",
    "Error: the rate must be divided by 100",
    "Simple interest is 10000 x 8 x 3 / 100 = 2400",
    "NO ISSUES",
])

class State(TypedDict):
    question: str
    answer: str
    review: str
    rounds: int

def generate(state: State) -> dict:
    return {"answer": model.invoke(state["question"]).content}

def reflect(state: State) -> dict:
    prompt = f"Question: {state['question']}\nAnswer: {state['answer']}\nList errors or reply NO ISSUES."
    return {"review": model.invoke(prompt).content, "rounds": state["rounds"] + 1}

def revise(state: State) -> dict:
    prompt = f"Question: {state['question']}\nAnswer: {state['answer']}\nReview: {state['review']}\nFix it."
    return {"answer": model.invoke(prompt).content}

def route(state: State) -> str:
    if state["review"].strip() == "NO ISSUES" or state["rounds"] >= 3:
        return "done"
    return "revise"

builder = StateGraph(State)
builder.add_node("generate", generate)
builder.add_node("reflect", reflect)
builder.add_node("revise", revise)
builder.add_edge(START, "generate")
builder.add_edge("generate", "reflect")
builder.add_conditional_edges("reflect", route, {"revise": "revise", "done": END})
builder.add_edge("revise", "reflect")
graph = builder.compile()

result = graph.invoke({"question": "Simple interest on 10000 at 8 percent for 3 years?", "answer": "", "review": "", "rounds": 0})
print(result["answer"])
print("Reflection rounds:", result["rounds"])
```

Output:

```text
Simple interest is 10000 x 8 x 3 / 100 = 2400
Reflection rounds: 2
```

Round 1 found that the rate was not divided by 100. Round 2 replied NO ISSUES so the router ended the graph. The final answer of 2400 is correct.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A maths tutoring agent can solve a problem and then check each step against a short list of formula and units and arithmetic before showing the answer. Coding assistants use a stronger version where the review includes the output of running the tests. The outside signal is what makes the revision reliable.

---

## 6. Code Implementation

A reflection graph with generate and reflect and revise nodes. The reflect prompt includes the question and a checklist. You need an OpenAI API key to run it.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)

class State(TypedDict):
    question: str
    initial_answer: str
    reflection: str
    final_answer: str

def generate_answer(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"initial_answer": response.content}

def reflect(state: State) -> dict:
    prompt = (
        f"Question: {state['question']}\n"
        f"Answer: {state['initial_answer']}\n"
        "Check this answer step by step. Is the formula right? Are the units right? "
        "Is the arithmetic right? List every error you find or reply NO ISSUES."
    )
    response = model.invoke(prompt)
    return {"reflection": response.content}

def revise(state: State) -> dict:
    prompt = (
        f"Question: {state['question']}\n"
        f"Original answer: {state['initial_answer']}\n"
        f"Self-review: {state['reflection']}\n"
        "Give the final corrected answer."
    )
    response = model.invoke(prompt)
    return {"final_answer": response.content}

builder = StateGraph(State)
builder.add_node("generate_answer", generate_answer)
builder.add_node("reflect", reflect)
builder.add_node("revise", revise)
builder.add_edge(START, "generate_answer")
builder.add_edge("generate_answer", "reflect")
builder.add_edge("reflect", "revise")
builder.add_edge("revise", END)

graph = builder.compile()
result = graph.invoke({
    "question": "A train travels at 60 km/h for 2.5 hours. How far does it go?",
    "initial_answer": "", "reflection": "", "final_answer": "",
})
print(result["final_answer"])
```

---

## 7. Libraries & Ecosystem

- Module 8's Prompt Engineering topics for writing a specific reflection checklist.
- Module 4's Loop Edge for repeated reflect and revise rounds with a limit.
- Any LangChain chat model used for all three steps or a stronger model only for the reflect step.
- The Self-Refine and Reflexion papers for the research behind the pattern.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Cheap compared with a separate critic agent. One reflect call and one revise call per round.
- Catches slips the model can recognise when asked to check them.
- Easy to add to an existing single agent graph.

### 8.2 Limitations

- Less independent than Module 16's Critic Agent because the same model checks its own work.
- Without an outside signal such as a test result self revision may not improve the answer and can make a correct answer wrong.
- Each round adds two model calls and some latency.

### 8.3 Alternatives to consider

For important work that needs a truly independent check use Module 16's Reviewer Agent or Critic Agent. When the review should be driven by a concrete error such as a failing test the next topic Self-Correction covers fixing an identified error.

---

## 9. Best Practices

- Always include the question in the reflect and revise prompts.
- Give the reflection a checklist of common errors for the task.
- Use a fixed reply such as NO ISSUES so the router can stop early.
- Feed in outside signals such as test results or tool outputs whenever you have them.

---

## 10. Real Company Usage

Reflection style loops are common in maths and reasoning helpers and in coding assistants where the model reviews test failures and fixes its code.

Teams often use reflection broadly because it is cheap and add an independent reviewer from Module 16 only for the highest stakes outputs.

Reflection is cost effective when the review has a concrete target. Research such as Huang et al. 2023 is a reminder to measure whether it improves your task before assuming it does.

---

## 11. Hands-on Project

Here is a reflection loop that stops when the review says NO ISSUES or after two reflections. The reflect prompt checks formula and arithmetic and units.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
MAX_REFLECTIONS = 2

class State(TypedDict):
    question: str
    answer: str
    review: str
    reflections: int

def generate(state: State) -> dict:
    return {"answer": model.invoke(state["question"]).content}

def reflect(state: State) -> dict:
    prompt = (
        f"Question: {state['question']}\nAnswer: {state['answer']}\n"
        "Check the formula, each arithmetic step and the final unit. "
        "List every error. If there are none reply with exactly NO ISSUES."
    )
    return {"review": model.invoke(prompt).content, "reflections": state["reflections"] + 1}

def revise(state: State) -> dict:
    prompt = (
        f"Question: {state['question']}\nAnswer: {state['answer']}\n"
        f"Review: {state['review']}\nWrite the corrected full answer."
    )
    return {"answer": model.invoke(prompt).content}

def route(state: State) -> str:
    if "NO ISSUES" in state["review"].upper() or state["reflections"] >= MAX_REFLECTIONS:
        return "done"
    return "revise"

builder = StateGraph(State)
builder.add_node("generate", generate)
builder.add_node("reflect", reflect)
builder.add_node("revise", revise)
builder.add_edge(START, "generate")
builder.add_edge("generate", "reflect")
builder.add_conditional_edges("reflect", route, {"revise": "revise", "done": END})
builder.add_edge("revise", "reflect")

graph = builder.compile()
result = graph.invoke({
    "question": "A rectangle has a perimeter of 40 cm and a length of 12 cm. What is its area?",
    "answer": "", "review": "", "reflections": 0,
})
print(result["answer"])
print("Reflections:", result["reflections"])
print("Last review:", result["review"])
```

Run this script with an OpenAI API key set. Capable models usually get 96 square cm on the first try. Then the first review says NO ISSUES and Reflections prints 1. Try a harder question or a weaker model to see the revise step run. The printed last review shows why the loop stopped.

---

## 12. Production Tips & Debugging

- Write the reflection checklist from the real errors you see in logs.
- Cap reflection rounds at two or three because later rounds rarely help.
- Log the review text so you can see what reflection actually catches.
- Measure accuracy with and without reflection on a small test set before turning it on everywhere.

> **Common mistake**
> 
> Relying only on reflection for high stakes output. The same model reviewing its own work shares the blind spots that caused the mistake. A second common bug is a reflect prompt that leaves out the question so the model can only judge whether the answer sounds right.

---

## 13. Summary

Reflection asks a model to review its own answer with a specific checklist and then revise it. It is a cheap self improvement step inside one agent.

- It is less independent than Module 16's Critic Agent and works best with a checklist or an outside signal.
- Keep the question in every prompt and stop on NO ISSUES or a round limit.
- The next topic Self-Correction covers a model fixing a specific identified error in its own work.

