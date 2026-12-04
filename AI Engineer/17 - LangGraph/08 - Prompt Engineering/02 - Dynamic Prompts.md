# Dynamic Prompts

*AI Engineer › LangGraph › Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/dynamic-prompts-2

PromptTemplate fills fixed placeholders in an otherwise fixed template. Dynamic prompts go further. The structure and content of the prompt itself change at runtime: whole sections are added or dropped and instructions or tone change depending on the data in state.

In LangGraph this is plain Python inside a node function. You build the prompt text with if statements and loops the same way the router functions in the Conditional Routing module chose an edge. The only difference is that here the decision shapes the prompt instead of the path through the graph.

![A runtime condition producing different prompt content or structure not just filled-in placeholders](../images/dynamic-prompts-2/1786084611916-356054599.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support agent for a broadband company needed different prompts for first-time and returning customers. New customers needed a short explanation of how plans and billing work. Returning customers found that explanation annoying. A fixed PromptTemplate could only change values and not decide whether a whole section should exist. So the node checked an is_returning_customer flag in state and added the onboarding section only for new customers.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single fixed template cannot express prompts whose shape depends on the situation such as adding order details only when an order exists or showing more examples only to beginners. Stuffing every possible section into one template wastes tokens and confuses the model with irrelevant text.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Dynamic prompts send the model only what is relevant to the current case. That gives better answers and fewer wasted tokens and one node that can serve many kinds of users.

---

## 2. Core Concepts

### 2.1 Beyond filling placeholders

A dynamic prompt might include or exclude entire sections or change instructions or adjust tone based on data available at runtime. Filling a value into a fixed slot is a template. Deciding which slots and sections exist is a dynamic prompt.

### 2.2 Building the prompt inside a node function

A node is just a Python function so it can use ordinary logic to construct exactly the right prompt for the current situation. A clean habit is to build a list of parts and join them at the end. Each part is added only if its condition holds which keeps the final prompt free of empty headings or blank lines.

### 2.3 What commonly varies dynamically

Common things that vary dynamically: which instructions to include and how many examples to show and what tone to use and whether to add context such as the user's order or plan or history. Retrieved documents in RAG are another dynamic section because each question pulls in different text.

Dynamic sections can make prompts long. Put limits on them such as only the last two issues or only the top three documents so the prompt stays inside the model's context window and your token budget.

### 2.4 Keeping dynamic logic readable

As prompt-building logic grows break it into small well-named helper functions such as build_prompt. Keep the decision logic in one place and the fixed wording in PromptTemplate objects. A helper that returns a string is also easy to unit test without calling any model.

Be careful with text that comes from users or tools. Anything you paste into a prompt can contain instructions of its own. Label it clearly as data (for example Customer message: ...) and never let it change which rules are included.

| Static template | Dynamic prompt |
|---|---|
| Fixed structure with values filled in | Structure itself changes with conditions |
| One PromptTemplate | Python logic that assembles parts (which may themselves be templates) |
| Same length for every input | Length grows or shrinks with the context included |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a dynamic prompt**
> 
> - Identify which runtime conditions should change the prompt's content or structure.
> - Write a helper function that builds a list of prompt parts based on those conditions.
> - Use PromptTemplate for fixed wording inside the parts.
> - Join the parts into the final prompt and print it for each branch while developing.
> - Call the helper from the node and send the result to the model.

![What varies dynamically that instructions are included how many examples are shown](../images/dynamic-prompts-2/1786084613985-902991360.png)

---

## 4. Architecture & System Design

### 4.1 A node building the prompt conditionally

A plain node function reads state and calls a prompt-building helper and then sends the finished prompt to the model. The graph structure does not change at all. Only the text sent to the model differs from run to run.

![A plain node function building the prompt string conditionally sending it to the model](../images/dynamic-prompts-2/1786084615745-946958578.png)

---

## 5. Examples

### 5.1 A simple example

A helper that builds a different prompt depending on one boolean flag. It runs without any model so you can see both branches.

```python
def build_prompt(question: str, is_premium: bool) -> str:
    if is_premium:
        rules = "The user is a premium member. Offer a callback from a human agent if needed."
    else:
        rules = "The user is on the free plan. Point them to the help centre for complex issues."
    return f"{rules}\nQuestion: {question}"

print(build_prompt("My invoice is wrong", is_premium=True))
print("---")
print(build_prompt("My invoice is wrong", is_premium=False))

```

```text
The user is a premium member. Offer a callback from a human agent if needed.
Question: My invoice is wrong
---
The user is on the free plan. Point them to the help centre for complex issues.
Question: My invoice is wrong
```

### 5.2 A slightly bigger example

A helper that adds context sections only when the data exists and caps the history at the last two issues. The question itself comes from a small PromptTemplate.

```python
from langchain_core.prompts import PromptTemplate

question_part = PromptTemplate.from_template("Question: {question}")

def build_prompt(question: str, order: dict | None, past_issues: list[str]) -> str:
    parts = ["Answer the customer's question politely in two sentences."]
    if order:
        parts.append(f"Latest order: {order['id']} placed on {order['date']} with status {order['status']}.")
    if past_issues:
        recent = "; ".join(past_issues[-2:])
        parts.append(f"Recent issues from this customer: {recent}. Acknowledge them briefly.")
    parts.append(question_part.format(question=question))
    return "\n".join(parts)

order = {"id": "OD-4821", "date": "12 Nov", "status": "shipped"}
print(build_prompt("Where is my parcel?", order, ["late delivery", "wrong size", "refund delay"]))
print("---")
print(build_prompt("Do you deliver to Indore?", None, []))

```

```text
Answer the customer's question politely in two sentences.
Latest order: OD-4821 placed on 12 Nov with status shipped.
Recent issues from this customer: wrong size; refund delay. Acknowledge them briefly.
Question: Where is my parcel?
---
Answer the customer's question politely in two sentences.
Question: Do you deliver to Indore?
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A tutoring agent can adjust its prompt's tone and detail from a tracked difficulty_level field. Beginners get simpler language and more examples while advanced students get concise technical language. All of this comes from the same node and the hands-on project below builds exactly this.

---

## 6. Code Implementation

A node that builds a different prompt depending on whether a customer is returning.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")

class State(TypedDict):
    is_returning_customer: bool
    question: str
    answer: str

def build_prompt(state: State) -> str:
    if state["is_returning_customer"]:
        intro = "This is a returning customer. Skip onboarding basics and answer directly."
    else:
        intro = "This is a first-time customer. Briefly explain relevant basics before answering."
    return f"{intro}\n\nQuestion: {state['question']}"

def answer_node(state: State) -> dict:
    prompt = build_prompt(state)
    response = model.invoke(prompt)
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"is_returning_customer": False, "question": "How do refunds work?", "answer": ""})
print(result["answer"])
```

---

## 7. Libraries & Ecosystem

- Standard Python conditionals and string building: all that is needed for dynamic prompts.
- PromptTemplate from the previous topic: still useful for the fixed wording inside a dynamic prompt.
- LangGraph StateGraph: treats dynamic prompt construction as ordinary node logic.
- LangChain 1.x agents built with create_agent: offer a dynamic_prompt middleware that applies the same idea to an agent's system prompt.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles different situations with a different prompt structure and not just different values.
- Sends only relevant context which saves tokens and reduces confusion.
- Uses plain Python so no special framework mechanism is needed.

### 8.2 Limitations

- Deeply nested conditional prompt-building logic becomes hard to read and test.
- Every branch must be tested and a missed branch can send a broken or empty section.
- User or tool text inserted into the prompt can carry prompt injection if it is not clearly separated.

### 8.3 Alternatives to consider

When the goal is to set the model's overall role and behaviour for a whole conversation look at System Prompts. It is the next topic in this module and focuses on that common case.

---

## 9. Best Practices

- Put dynamic prompt logic in small well-named helper functions that return a string.
- Write a unit test for each meaningful branch that asserts the right sections appear.
- Combine dynamic logic with PromptTemplate for the fixed wording instead of rebuilding everything as raw strings.
- Cap the size of every dynamic section so the prompt cannot grow without limit.

---

## 10. Real Company Usage

Personalised assistants that adjust tone or detail or content to the user rely on dynamic prompt construction as a core technique. Retrieval-augmented generation is itself a dynamic prompt: the retrieved passages change for every question.

Teams commonly move prompt-building logic into its own tested module separate from the node's other work so prompt changes are easy to review.

A/B testing prompt variations is a common production use of this pattern. A flag in state such as an experiment group picks which instruction block the user gets and the results are compared on quality metrics.

---

## 11. Hands-on Project

Here is a working graph that adjusts a tutoring prompt based on a tracked difficulty level.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")

class State(TypedDict):
    difficulty_level: str
    topic: str
    explanation: str

def build_prompt(state: State) -> str:
    if state["difficulty_level"] == "beginner":
        style = "Explain in very simple terms with a real-world analogy. Avoid jargon."
    elif state["difficulty_level"] == "advanced":
        style = "Explain concisely and technically. Assume strong prior knowledge."
    else:
        style = "Explain clearly with moderate technical detail."
    return f"{style}\n\nExplain this topic: {state['topic']}"

def explain_node(state: State) -> dict:
    prompt = build_prompt(state)
    response = model.invoke(prompt)
    return {"explanation": response.content}

builder = StateGraph(State)
builder.add_node("explain_node", explain_node)
builder.add_edge(START, "explain_node")
builder.add_edge("explain_node", END)

graph = builder.compile()
result = graph.invoke({"difficulty_level": "beginner", "topic": "recursion", "explanation": ""})
print(result["explanation"])
```

Run this script and then change difficulty_level to advanced. The two explanations differ a lot even though the node and the graph are the same. Only the dynamic prompt construction changed.

---

## 12. Production Tips & Debugging

- Print the fully built prompt for every meaningful branch during development and check that each reads sensibly.
- Log which branch was taken with each model call. When a reply looks wrong you can then see which prompt produced it.
- If replies suddenly get slow or expensive check whether a dynamic section has grown too large.
- Keep the conditions that drive prompt changes simple and documented since they directly shape model behaviour.

> **Common mistake**
> 
> Letting prompt-building logic grow into a tangle of nested conditionals directly inside the node function. Nobody can then tell which combination of sections a given user actually received. Move it into a helper and test each branch.

---

## 13. Summary

Dynamic prompts change the structure and content sent to a model based on runtime conditions using ordinary Python logic inside a node.

- This goes beyond PromptTemplate's fixed placeholder filling though templates still help for the fixed parts.
- Build prompts from a list of parts and keep every dynamic section capped and tested.
- The next topic System Prompts covers setting a model's overall role and behaviour.

