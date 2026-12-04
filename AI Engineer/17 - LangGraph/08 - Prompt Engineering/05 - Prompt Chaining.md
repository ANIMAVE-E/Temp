# Prompt Chaining

*AI Engineer › LangGraph › Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/prompt-chaining-2

Every earlier topic in this module focused on building one well-structured prompt. Prompt chaining is different. It breaks a complex task into several smaller model calls and feeds each call's output into the next prompt instead of trying to do everything in one giant prompt.

This maps directly onto the multi-node LangGraph graphs you have already built in this course. A chain of LLM nodes where each node does one focused step is exactly this pattern. This topic names the pattern and shows why it beats one oversized prompt for many tasks and when it does not.

![A first prompt and model call its result feeding the next prompt a second model call producing refined output](../images/prompt-chaining-2/1786084783196-232812537.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team tried getting a single prompt to extract key facts from a document and write a polished summary in one model call and the results were inconsistent sometimes missing facts sometimes producing awkward prose. Splitting it into two chained prompts extract facts first then summarize those facts produced noticeably more reliable output.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single prompt that asks a model to extract facts and judge tone and format a reply all at once often gives uneven quality. The model has to juggle several goals in one pass and when the output is wrong you cannot tell which goal it failed on.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Prompt chaining splits a complex task into focused steps. Each step is easier to get right and easier to test on its own. You can also check the result between steps and stop early when something looks wrong.

---

## 2. Core Concepts

### 2.1 Breaking a task into focused steps

Instead of one prompt trying to do everything prompt chaining splits a complex task into a sequence of smaller focused prompts each with a clear narrow job.

### 2.2 One step's output becomes the next step's input

Each prompt in the chain takes the previous step's result as part of its own input building progressively toward the final desired output.

### 2.3 This maps directly onto LangGraph's node chain

A sequence of LLM nodes where each node calls a model with a focused prompt and writes its result into state is exactly prompt chaining. The state fields act as the hand-off between steps. Node one writes key_facts and node two reads key_facts. You have used this shape in earlier LangGraph topics without calling it by this name.

### 2.4 When chaining genuinely helps

Chaining helps most for tasks combining genuinely distinct sub-tasks like extraction then summarization or drafting then refining not for a task that is already simple enough for one focused prompt.

### 2.5 Gates between steps

A gate is a cheap check that runs between two model calls. It can be a word count or a JSON parse or a regex on the output. Gates catch a bad intermediate result early so the next step never sees it. They are a big reason chains are easier to trust than one large prompt.

| Approach | Best Fit |
|---|---|
| One prompt | A genuinely simple single-purpose task |
| Prompt chaining | A complex task combining distinct sub-tasks |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a prompt chain**
> 
> - Identify the distinct sub-tasks a complex goal actually breaks into.
> - Write a focused prompt for each sub-task.
> - Build a LangGraph node for each step passing results through state.
> - Connect the nodes with normal edges forming the chain.

![One giant complex prompt being hard to get right versus several small focused prompts each easier to control](../images/prompt-chaining-2/1786084785373-70105825.png)

---

## 4. Architecture & System Design

### 4.1 A two-step chain example

A first prompt produces an intermediate result. That result becomes part of the input to a second prompt that refines it. In LangGraph each prompt lives in its own node and the intermediate result lives in a named state field.

Between two steps you can add a gate. A gate is a small plain Python check that looks at the intermediate result and decides where to go next. If the extraction step found too few facts the graph can stop or ask for more input instead of passing weak data to the summary step. In LangGraph a gate is simply a routing function used with add_conditional_edges.

---

## 5. Examples

### 5.1 A simple example

A two-node chain that extracts key points from text and then turns those points into a polished summary. Section 6 builds this exact chain with a real model.

### 5.2 A slightly bigger example

A three-node chain that drafts a response then critiques it and then revises it based on the critique. Section 11 builds this one. The code below shows the gate idea from section 4 on the extraction chain. The two step functions are plain Python stand-ins for model calls so you can run it without an API key and focus on the routing.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    document: str
    key_facts: str
    summary: str

def extract_facts(state: State) -> dict:
    sentences = [s.strip() for s in state["document"].split(".") if s.strip()]
    return {"key_facts": "\n".join(sentences[:3])}

def check_facts(state: State) -> str:
    facts = [line for line in state["key_facts"].splitlines() if line.strip()]
    return "write_summary" if len(facts) >= 2 else "ask_for_more"

def write_summary(state: State) -> dict:
    facts = state["key_facts"].splitlines()
    return {"summary": "Summary: " + "; ".join(facts) + "."}

def ask_for_more(state: State) -> dict:
    return {"summary": "Not enough facts found. Please send a longer document."}

builder = StateGraph(State)
builder.add_node("extract_facts", extract_facts)
builder.add_node("write_summary", write_summary)
builder.add_node("ask_for_more", ask_for_more)
builder.add_edge(START, "extract_facts")
builder.add_conditional_edges("extract_facts", check_facts, ["write_summary", "ask_for_more"])
builder.add_edge("write_summary", END)
builder.add_edge("ask_for_more", END)
graph = builder.compile()

long_doc = "UPI handled billions of payments last month. Most payments were under 500 rupees. Weekend volume was highest."
short_doc = "UPI is popular"
print(graph.invoke({"document": long_doc, "key_facts": "", "summary": ""})["summary"])
print(graph.invoke({"document": short_doc, "key_facts": "", "summary": ""})["summary"])

```

```text
Summary: UPI handled billions of payments last month; Most payments were under 500 rupees; Weekend volume was highest.
Not enough facts found. Please send a longer document.
```

The first document passes the gate and reaches write_summary. The second has only one sentence so check_facts routes to ask_for_more and the summary step never runs. In a real chain the same gate saves one model call every time the first step fails.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common content pipeline uses three steps. An outline generator comes first. A section writer then fills each heading of that outline. A final polish step fixes tone and flow. Each step can be checked on its own. For example the pipeline can reject an outline with fewer than three headings before spending tokens on writing.

---

## 6. Code Implementation

A two-step prompt chain extracting key facts before writing a final summary.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    document: str
    key_facts: str
    summary: str

def extract_facts(state: State) -> dict:
    prompt = f"List the three most important facts from this text, one per line:\n{state['document']}"
    response = model.invoke(prompt)
    return {"key_facts": response.content}

def write_summary(state: State) -> dict:
    prompt = f"Turn these key facts into one polished summary sentence:\n{state['key_facts']}"
    response = model.invoke(prompt)
    return {"summary": response.content}

builder = StateGraph(State)
builder.add_node("extract_facts", extract_facts)
builder.add_node("write_summary", write_summary)
builder.add_edge(START, "extract_facts")
builder.add_edge("extract_facts", "write_summary")
builder.add_edge("write_summary", END)

graph = builder.compile()
result = graph.invoke({
    "document": "LangGraph is a framework for building stateful, multi-step AI applications. It represents workflows as graphs with nodes and edges. It supports branching, loops, and human review.",
    "key_facts": "",
    "summary": "",
})
print(result["summary"])
```

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph providing the node and edge structure that naturally implements prompt chaining.
- Any LangChain chat model called once per step in the chain.
- PromptTemplate or ChatPromptTemplate from earlier in this module for structuring each individual step's prompt.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Each focused step is easier to get right than one prompt handling multiple objectives at once.
- Easier to debug since an intermediate result at any step can be inspected directly.
- Maps naturally onto LangGraph's existing node and edge structure no new mechanism needed.

### 8.2 Limitations

- Each additional step means another model call adding latency and cost.
- Not every task genuinely benefits from chaining an unnecessarily long chain adds overhead without improving quality.

### 8.3 Alternatives to consider

For guiding a model's output format or reasoning style with concrete examples rather than sequential steps Few-Shot Prompting the next topic in this module is a different complementary technique.

---

## 9. Best Practices

- Only chain when a task genuinely breaks into distinct sub-tasks avoiding unnecessary extra steps.
- Keep each step's prompt genuinely focused on one clear job.
- Test each step's output independently confirming quality at every stage of the chain.

---

## 10. Real Company Usage

Anthropic's public guide Building Effective Agents lists prompt chaining as the first workflow pattern. It describes splitting a task into fixed steps with optional programmatic gates between them. The examples there include writing marketing copy and then translating it or writing an outline and checking it before writing the full document.

The LangGraph documentation has a Workflows and Agents page that builds a prompt chain as a graph with a gate function. It is the same structure shown in this topic.

In practice teams that debug inconsistent output often find one overloaded prompt trying to do too much. Splitting it into a chain with a check between steps is a standard fix once the pattern is recognised.

---

## 11. Hands-on Project

Here is a working three-step prompt chain drafting a reply critiquing it then producing a final revised version.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    question: str
    draft: str
    critique: str
    final: str

def write_draft(state: State) -> dict:
    response = model.invoke(f"Answer this question in two sentences: {state['question']}")
    return {"draft": response.content}

def critique_draft(state: State) -> dict:
    response = model.invoke(f"Point out one specific way to improve this answer: {state['draft']}")
    return {"critique": response.content}

def revise_answer(state: State) -> dict:
    prompt = f"Original answer: {state['draft']}\nFeedback: {state['critique']}\nWrite an improved final answer."
    response = model.invoke(prompt)
    return {"final": response.content}

builder = StateGraph(State)
builder.add_node("write_draft", write_draft)
builder.add_node("critique_draft", critique_draft)
builder.add_node("revise_answer", revise_answer)
builder.add_edge(START, "write_draft")
builder.add_edge("write_draft", "critique_draft")
builder.add_edge("critique_draft", "revise_answer")
builder.add_edge("revise_answer", END)

graph = builder.compile()
result = graph.invoke({
    "question": "Why do teams use LangGraph instead of writing custom orchestration code?",
    "draft": "", "critique": "", "final": "",
})
print("Draft:", result["draft"])
print("Critique:", result["critique"])
print("Final:", result["final"])
```

Run this script and compare all three printed stages. The final answer typically reads noticeably more polished than the initial draft thanks to the intermediate critique step guiding a genuine targeted revision.

---

## 12. Production Tips & Debugging

- Log every intermediate step's output making it easy to see exactly where a chain's quality breaks down if the final result is wrong.
- Measure the added latency and cost of each extra chained step confirming the quality improvement genuinely justifies it.
- Test whether combining two steps back into one prompt would work just as well before assuming more chaining is always better.

> **Common mistake**
> 
> Chaining an unnecessarily large number of small steps for a task that a single well-written prompt could have handled just as well adding latency and cost without any real improvement in output quality.

---

## 13. Summary

Prompt chaining breaks a complex task into a sequence of focused prompts each step's output feeding the next mapping naturally onto LangGraph's node and edge structure.

- It produces more reliable results than one prompt juggling multiple objectives at once.
- Use it only when a task genuinely breaks into distinct sub-tasks not by default.
- The next topic Few-Shot Prompting covers guiding a model with concrete examples rather than sequential steps.

