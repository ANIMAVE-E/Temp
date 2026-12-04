# Prompt Templates

*AI Engineer › LangGraph › Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/prompt-templates-2

Most LLM node examples so far in this course built prompts with plain Python f-strings like f"Classify this: {text}". That works for one-off prompts. LangChain's PromptTemplate adds structure on top: the prompt is defined once with named placeholders and filled in later with checked values. You already met its sibling ChatPromptTemplate briefly in the LLM Node topic.

This module goes deep into prompt engineering which is the craft of designing exactly what gets sent to a model. It starts here with the most basic building block: a reusable template with named placeholders that are filled in with real values at call time.

![A template with placeholders filled in with real values becoming a complete prompt sent to the model](../images/prompt-templates-2/1786084555944-439401952.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team at a shopping app had the same review summary prompt copy-pasted as f-strings in five different nodes. Over a few months the copies drifted apart. One copy still used a variable called text that happened to exist in the surrounding code from an earlier loop so it quietly summarised the wrong review for weeks. Nothing crashed. They moved the prompt into one shared PromptTemplate with clearly named placeholders. Every node now fills the same template and a missing value raises an error that names the missing placeholder.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An f-string is built the moment Python reaches it using whatever variables are in scope. You cannot define it once and reuse it later with different values. Copies multiply and drift. A wrong variable that happens to exist produces a wrong prompt silently and the only sign is a strange reply from the model.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> PromptTemplate turns a prompt into a reusable object with declared inputs. It checks that every placeholder gets a value and keeps one source of truth for the wording.

---

## 2. Core Concepts

### 2.1 Named placeholders in a template string

A PromptTemplate is usually built with PromptTemplate.from_template. You pass a string with named placeholders in curly braces such as {sentence}. LangChain reads the string and records the placeholder names in template.input_variables. Later you fill it with format(**values) to get a plain string or with invoke(dict) to get a prompt value that can be passed straight to a model.

Literal curly braces need escaping. If the prompt itself must contain braces such as a JSON example write them doubled as {{ and }}. Otherwise LangChain treats the text inside as another placeholder.

### 2.2 Validating required variables

When you call format without a value for every placeholder it raises a KeyError naming the missing one. When you call invoke the error message is even clearer: it lists the expected variables and the ones it received. Either way the bug shows up at once instead of as a broken prompt reaching the model.

### 2.3 Reusability across many inputs

One PromptTemplate defined once can be reused across many calls each with different values. partial lets you fix some placeholders ahead of time. For example a template with category and review_text can be turned into an electronics-only template that needs just review_text.

### 2.4 Integration with the rest of LangChain

A PromptTemplate is a LangChain Runnable. That means it supports invoke and batch and can be joined to a model with the pipe operator: chain = template | model and then chain.invoke({"review_text": "..."}) fills the template and calls the model in one step. A plain f-string is just text and has none of this.

| Approach | Reusable later | Checks for missing values | Works with the pipe operator |
|---|---|---|---|
| Plain f-string | No: built immediately from variables in scope | No: a wrong variable in scope goes unnoticed | No |
| PromptTemplate | Yes: define once and fill many times | Yes: KeyError naming the missing placeholder | Yes: template \| model |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using PromptTemplate**
> 
> - Import PromptTemplate from langchain_core.prompts.
> - Create it with from_template and a string with named placeholders.
> - Check input_variables to see which values it expects.
> - Fill it with format(**values) or join it to a model with template | model.
> - Send the filled prompt to the model.

![One template reused across many different inputs](../images/prompt-templates-2/1786084557917-594444454.png)

---

## 4. Architecture & System Design

### 4.1 PromptTemplate versus a plain f-string

A plain f-string is fine for a single throwaway prompt. Once a prompt is reused or shared between nodes or edited by several people PromptTemplate is the safer choice because it declares its inputs and checks them and plugs into the rest of LangChain.

![A plain f-string working but with no validation versus PromptTemplate checking variables and integrating with LangChain](../images/prompt-templates-2/1786084559577-152895428.png)

---

## 5. Examples

### 5.1 A simple example

A minimal PromptTemplate with one placeholder. It prints the variables it expects and then the filled prompt.

```python
from langchain_core.prompts import PromptTemplate

template = PromptTemplate.from_template("Translate this sentence into Hindi: {sentence}")

print(template.input_variables)
print(template.format(sentence="The train is late today"))

```

```text
['sentence']
Translate this sentence into Hindi: The train is late today
```

### 5.2 A slightly bigger example

A template with two placeholders. The first call forgets one value and gets a clear error. partial then fixes the category so the new template needs only the review text.

```python
from langchain_core.prompts import PromptTemplate

template = PromptTemplate.from_template(
    "You review {category} products. Summarise this review in one sentence: {review_text}"
)

try:
    template.format(category="electronics")
except KeyError as error:
    print("Missing variable:", error)

electronics = template.partial(category="electronics")
print(electronics.input_variables)
print(electronics.format(review_text="Great battery but the screen scratches easily"))

```

```text
Missing variable: 'review_text'
['review_text']
You review electronics products. Summarise this review in one sentence: Great battery but the screen scratches easily
```

And here is the brace escaping rule in action. The doubled braces become single braces in the output and are not treated as a placeholder.

```python
from langchain_core.prompts import PromptTemplate

template = PromptTemplate.from_template(
    'Classify the ticket. Reply only with JSON like {{"label": "billing"}}.\nTicket: {ticket}'
)

print(template.input_variables)
print(template.format(ticket="I was charged twice for my plan"))

```

```text
['ticket']
Classify the ticket. Reply only with JSON like {"label": "billing"}.
Ticket: I was charged twice for my plan
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A product review summarisation tool can use one shared PromptTemplate with product_name and review_text placeholders across every product category. The wording stays identical everywhere instead of drifting between copy-pasted f-strings and a change to the prompt is made in one place.

---

## 6. Code Implementation

A PromptTemplate used inside a LangGraph node filled in with real state values.

```python
from typing import TypedDict
from langchain_core.prompts import PromptTemplate
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")
template = PromptTemplate.from_template(
    "Summarize this {category} review in one sentence: {review_text}"
)

class State(TypedDict):
    category: str
    review_text: str
    summary: str

def summarize_node(state: State) -> dict:
    prompt = template.format(category=state["category"], review_text=state["review_text"])
    response = model.invoke(prompt)
    return {"summary": response.content}

builder = StateGraph(State)
builder.add_node("summarize_node", summarize_node)
builder.add_edge(START, "summarize_node")
builder.add_edge("summarize_node", END)

graph = builder.compile()
result = graph.invoke({
    "category": "electronics",
    "review_text": "The battery life is amazing but the screen scratches easily",
    "summary": "",
})
print(result["summary"])

```

---

## 7. Libraries & Ecosystem

- langchain_core.prompts.PromptTemplate: the class covered in this topic.
- Any LangChain chat model: accepts the filled string or the prompt value from invoke.
- The pipe operator: joins a template and a model into one runnable chain.
- LangGraph StateGraph: fills the template inside a node like any other computation.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches a missing value with an error that names the placeholder.
- Keeps prompt wording consistent and reusable across many call sites.
- partial pre-fills shared values and the pipe operator joins the template to a model.

### 8.2 Limitations

- A little more ceremony than an f-string for a one-off prompt.
- Literal braces must be doubled which surprises people pasting JSON examples.
- It builds one block of text. Prompts with separate system and human roles need ChatPromptTemplate from the Chat Prompts topic.

### 8.3 Alternatives to consider

When the prompt has to change shape at runtime and not just fill fixed placeholders look at Dynamic Prompts. It is the next topic in this module.

---

## 9. Best Practices

- Use PromptTemplate instead of an f-string for any prompt reused in more than one place.
- Name placeholders after the state fields that fill them such as review_text and category.
- Keep shared templates in one module so there is a single copy to review and update.
- Double any literal braces in the prompt text.

---

## 10. Real Company Usage

Production LangGraph applications commonly keep their prompt templates in a dedicated module. That makes prompt wording easy to review and update and keep consistent across the whole application.

Teams that iterate on prompt quality treat templates as version-controlled assets and review prompt changes in pull requests like code changes. Some go further and store prompts in a prompt registry such as the LangSmith prompt hub so they can be versioned and pulled at runtime.

Unit tests for templates are cheap: format the template with sample values and assert on the result. This catches broken placeholders before any model is called.

---

## 11. Hands-on Project

Here is a working graph for support ticket triage. The node joins the template and the model with the pipe operator so filling the prompt and calling the model happen in one invoke.

```python
from typing import TypedDict
from langchain_core.prompts import PromptTemplate
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")
template = PromptTemplate.from_template(
    "A customer with priority level {priority} wrote: {message}. "
    "In one sentence, suggest the best next action for support staff."
)
chain = template | model

class State(TypedDict):
    priority: str
    message: str
    suggestion: str

def suggest_action(state: State) -> dict:
    response = chain.invoke({"priority": state["priority"], "message": state["message"]})
    return {"suggestion": response.content}

builder = StateGraph(State)
builder.add_node("suggest_action", suggest_action)
builder.add_edge(START, "suggest_action")
builder.add_edge("suggest_action", END)

graph = builder.compile()
result = graph.invoke({
    "priority": "high",
    "message": "My payment failed three times and I need this resolved today",
    "suggestion": "",
})
print(result["suggestion"])

```

Run this script and check the printed suggestion. The same template works for any priority and message so every ticket gets the same prompt structure. Try removing the priority key from the chain.invoke call to see the missing variables error.

---

## 12. Production Tips & Debugging

- If format or invoke raises a missing variables error check the spelling of the keys first. That is exactly the bug PromptTemplate is designed to catch.
- If a placeholder you never meant to add shows up in input_variables you have an unescaped brace in the text. Double it.
- Print the filled prompt during development to check it reads correctly before sending it to the model.
- Keep templates in one shared place rather than duplicating similar strings across nodes.

> **Common mistake**
> 
> Pasting a JSON example into a template without doubling its braces. LangChain then treats the JSON keys as placeholders and either fails with a missing variables error or demands values you never meant to pass.

---

## 13. Summary

PromptTemplate turns a prompt into a reusable object with named placeholders and checks that every placeholder gets a value.

- It plugs into LangChain with invoke and partial and the pipe operator which a plain f-string cannot do.
- Centralising templates keeps prompt wording consistent across a growing codebase.
- The next topic Dynamic Prompts covers prompts that change shape based on runtime conditions.

