# Critic Agent

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/critic-agent

Reviewer Agent gave a pass or fail decision with feedback. A critic agent goes further. It returns a structured critique with strengths and weaknesses and one concrete suggestion and often a score. This is closer to how an expert editor or design lead reviews work.

The richer output changes how revision works. A producer that knows what is good keeps it. A producer that knows the one most important change makes it. Without this the producer rewrites everything and often breaks the parts that were already working. In this lesson you will define a Critique schema in Pydantic and use it to drive a writer and critic loop in LangGraph.

![Finished work a critic agent a structured critique across several dimensions](../images/critic-agent/1786088917867-224464183.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A creative writing agent had a reviewer that only replied approved or not approved. On a rejection the writer agent had nothing to go on so it rewrote the whole story and often lost the best lines. Switching to a critic that named what worked and what did not and gave one concrete change let the writer make targeted edits. Fewer rounds were needed to reach an acceptable draft.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A binary review tells the producer that something is wrong but not what. The producer guesses and each guess costs another model call. Over many runs this wastes tokens and still produces uneven quality.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A structured critique gives the producer clear direction. Strengths tell it what to keep. Weaknesses tell it what to fix. One concrete suggestion tells it what to do next. A score gives the graph a clear number to stop on.

---

## 2. Core Concepts

### 2.1 Structured critique over binary approval

Instead of approve or reject the critic fills a fixed schema. In LangChain you define the schema as a Pydantic model and call with_structured_output on the chat model. The model is then constrained to return that shape and you receive a validated Python object. This builds on Module 8's Structured Prompts topic and Module 19 covers structured output in full.

### 2.2 Naming both strengths and weaknesses

A useful critique names what is working as well as what is wrong. This matters more than it seems. If the producer is only told the problems it tends to rewrite everything. Passing the strengths back into the revision prompt tells it which parts to keep.

### 2.3 One concrete specific suggestion

The most useful field is usually one concrete suggestion. "Improve the hook" is vague. "Start with the 5 hours saved per week" is concrete. Asking for exactly one suggestion per round also keeps revisions focused. The producer fixes the most important issue first and the next critique picks the next one.

### 2.4 Feeding the critique into targeted revision

The producer's next prompt includes its previous draft plus the strengths to keep and the suggestion to apply. The critic then scores the new version. A score threshold such as 8 out of 10 or a satisfactory flag tells the router when to stop. A round limit stops the loop if the score never reaches the threshold.

| Critique field | Type | Purpose |
|---|---|---|
| strengths | list of strings | What to keep during revision |
| weaknesses | list of strings | What needs to change |
| suggestion | string | One concrete next step |
| score | integer 1 to 10 | A number to track progress and stop on |
| satisfactory | boolean | The stop signal for the router |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a critic agent**
> 
> - The producer agent writes a draft.
> - The critic agent returns a Critique object with strengths weaknesses suggestion score and satisfactory.
> - The producer revises using its previous draft plus the strengths to keep and the suggestion to apply.
> - The loop stops when the critique is satisfactory or a maximum round count is reached.

![A critique covering strengths weaknesses and a concrete suggestion](../images/critic-agent/1786088919956-592737613.png)

---

## 4. Architecture & System Design

### 4.1 Richer feedback more targeted revision

The structured critique is what makes targeted revision possible. Because every critique has the same fields you can also store them and plot the score per round. If scores stop rising after round two your round limit is too high. If they never rise the critic prompt or the producer prompt needs work.

| Aspect | Reviewer Agent | Critic Agent |
|---|---|---|
| Output | approved plus feedback | strengths weaknesses suggestion score |
| Best for | Checking a requirement is met | Improving quality of open ended work |
| Stop signal | approved is true | score reaches a threshold |
| Typical use | Code and factual answers | Writing pitches designs and plans |

---

## 5. Examples

### 5.1 A simple example

Here is a Critique schema in Pydantic filled by a simple rule based critic so you can see the shape before using an LLM. The ge=1 and le=10 limits on score mean Pydantic rejects any score outside 1 to 10.

```python
from pydantic import BaseModel, Field

class Critique(BaseModel):
    strengths: list[str] = Field(description="What works and must be kept")
    weaknesses: list[str] = Field(description="What does not work yet")
    suggestion: str = Field(description="One concrete change for the next draft")
    score: int = Field(ge=1, le=10)
    satisfactory: bool

def critique_pitch(pitch: str) -> Critique:
    strengths, weaknesses = [], []
    if "students" in pitch.lower():
        strengths.append("Names the target user clearly")
    if not any(ch.isdigit() for ch in pitch):
        weaknesses.append("No concrete number or result to make the benefit believable")
    if len(pitch.split()) > 25:
        weaknesses.append("Too long for a one line pitch")
    score = 10 - 3 * len(weaknesses)
    return Critique(
        strengths=strengths,
        weaknesses=weaknesses,
        suggestion="Add one measurable result such as hours saved per week" if weaknesses else "Keep it as it is",
        score=score,
        satisfactory=score >= 8,
    )

print(critique_pitch("StudyFlow helps college students plan their week better.").model_dump())
print(critique_pitch("StudyFlow helps college students save 5 hours a week on planning.").model_dump())
```

Output:

```text
{'strengths': ['Names the target user clearly'], 'weaknesses': ['No concrete number or result to make the benefit believable'], 'suggestion': 'Add one measurable result such as hours saved per week', 'score': 7, 'satisfactory': False}
{'strengths': ['Names the target user clearly'], 'weaknesses': [], 'suggestion': 'Keep it as it is', 'score': 10, 'satisfactory': True}
```

### 5.2 A slightly bigger example

Now a writer and critic loop in LangGraph. The writer is scripted to apply whichever suggestion it receives so the run is repeatable. Each critique names the single most important gap.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    pitch: str
    critique: dict
    rounds: int

REWRITES = {
    "": "StudyFlow is an app.",
    "Name who it is for": "StudyFlow helps college students plan their week.",
    "Add one measurable result": "StudyFlow helps college students save 5 hours a week on planning.",
}

def writer(state: State) -> dict:
    suggestion = state["critique"].get("suggestion", "")
    return {"pitch": REWRITES[suggestion], "rounds": state["rounds"] + 1}

def critic(state: State) -> dict:
    pitch = state["pitch"].lower()
    if "students" not in pitch:
        return {"critique": {"weakness": "No target user", "suggestion": "Name who it is for", "satisfactory": False}}
    if not any(ch.isdigit() for ch in pitch):
        return {"critique": {"weakness": "No proof of benefit", "suggestion": "Add one measurable result", "satisfactory": False}}
    return {"critique": {"weakness": "", "suggestion": "", "satisfactory": True}}

def route(state: State) -> str:
    return "done" if state["critique"]["satisfactory"] or state["rounds"] >= 4 else "revise"

builder = StateGraph(State)
builder.add_node("writer", writer)
builder.add_node("critic", critic)
builder.add_edge(START, "writer")
builder.add_edge("writer", "critic")
builder.add_conditional_edges("critic", route, {"revise": "writer", "done": END})
graph = builder.compile()

result = graph.invoke({"pitch": "", "critique": {}, "rounds": 0})
print(result["pitch"])
print("Rounds:", result["rounds"])
```

Output:

```text
StudyFlow helps college students save 5 hours a week on planning.
Rounds: 3
```

Round 1 had no target user. Round 2 had no proof of benefit. Round 3 passed. Each round fixed exactly one named weakness which is the behaviour you want from a real critic loop.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Slide and pitch generation tools commonly run a critique step on each slide's message before showing it to the user. The critique names what is compelling and what feels weak and suggests one rewrite. The generator then revises only that slide instead of regenerating the whole deck.

---

## 6. Code Implementation

A writer and critic loop where the critic returns a typed Critique object. The writer receives the strengths to keep and the suggestion to apply. You need an OpenAI API key to run it.

```python
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

writer = ChatOpenAI(model="gpt-4o-mini", temperature=0.8)

class Critique(BaseModel):
    strengths: list[str] = Field(description="What works and must be kept")
    weaknesses: list[str] = Field(description="What does not work yet")
    suggestion: str = Field(description="One concrete change for the next draft")
    score: int = Field(ge=1, le=10, description="Overall quality from 1 to 10")
    satisfactory: bool = Field(description="True when the score is 8 or more")

critic = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(Critique)

class State(TypedDict):
    topic: str
    draft: str
    critique: dict
    rounds: int

def write_draft(state: State) -> dict:
    prompt = f"Write a two sentence pitch for: {state['topic']}"
    if state["critique"]:
        prompt += (
            f"\nPrevious draft: {state['draft']}"
            f"\nKeep these strengths: {state['critique']['strengths']}"
            f"\nApply this suggestion: {state['critique']['suggestion']}"
        )
    response = writer.invoke(prompt)
    return {"draft": response.content, "rounds": state["rounds"] + 1}

def critique_draft(state: State) -> dict:
    critique = critic.invoke([
        ("system", "You are an expert pitch critic. Judge clarity, target user and proof of benefit."),
        ("human", f"Pitch: {state['draft']}"),
    ])
    return {"critique": critique.model_dump()}

def route_critique(state: State) -> str:
    if state["critique"]["satisfactory"] or state["rounds"] >= 3:
        return "done"
    return "revise"

builder = StateGraph(State)
builder.add_node("write_draft", write_draft)
builder.add_node("critique_draft", critique_draft)
builder.add_edge(START, "write_draft")
builder.add_edge("write_draft", "critique_draft")
builder.add_conditional_edges("critique_draft", route_critique, {"revise": "write_draft", "done": END})

graph = builder.compile()
result = graph.invoke({"topic": "a productivity app for college students", "draft": "", "critique": {}, "rounds": 0})
print(result["draft"])
print(result["critique"])
```

---

## 7. Libraries & Ecosystem

- Pydantic models with Field descriptions to define the critique schema.
- with_structured_output on a LangChain chat model to get a validated Critique object instead of raw JSON text.
- LangGraph conditional edges from Module 4's Loop Edge topic for the revise or done loop.
- Module 8's Structured Prompts topic and Module 19 Structured Output for more on reliable typed responses.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives the producer specific direction instead of a bare approve or reject.
- Naming strengths helps the producer keep what already works.
- A numeric score makes progress measurable across rounds and runs.

### 8.2 Limitations

- A structured critique is a bigger prompt and output so each round costs more than a simple review.
- The loop is only as good as the critic. A vague or inconsistent critic leads to aimless revisions.
- LLM scores are noisy. The same draft can get a 7 on one call and an 8 on the next so do not treat one score as exact.

### 8.3 Alternatives to consider

If the task is a simple requirement check the Reviewer Agent from the previous topic is cheaper. If you need one agent to coordinate a whole team of workers over many steps rather than critique one piece of work the next topic Manager Agent covers that role.

---

## 9. Best Practices

- Ask for exactly one concrete suggestion per round so revisions stay focused.
- Pass strengths back into the revision prompt so good parts are kept.
- Use with_structured_output and a Pydantic schema instead of asking for JSON in the prompt and calling json.loads.
- Stop on a score threshold or a round limit and keep the best scoring draft.

---

## 10. Real Company Usage

Critique and revise loops are common in writing tools and content pipelines where quality is subjective and a pass or fail check is not enough.

Teams treat critique quality as something to test. They keep a small set of drafts with known problems and check that the critic names those problems. A critic that always says "make it more engaging" is replaced or reprompted.

The approach is closely related to published self refinement methods such as Self-Refine (Madaan et al. 2023) where a model generates feedback on its own output and then revises. The critic agent version uses a separate prompt or model for the feedback step. The Planning module's Reflection topic covers the single agent version.

---

## 11. Hands-on Project

Here is a writer and critic loop for a product description that also records the score from every round. The scores list uses an operator.add reducer so each critique appends its score.

```python
import operator
from typing import Annotated, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

writer = ChatOpenAI(model="gpt-4o-mini", temperature=0.8)

class Critique(BaseModel):
    strengths: list[str] = Field(description="What works and must be kept")
    weaknesses: list[str] = Field(description="What does not work yet")
    suggestion: str = Field(description="One concrete change for the next version")
    score: int = Field(ge=1, le=10, description="Overall quality from 1 to 10")
    satisfactory: bool = Field(description="True when the score is 8 or more")

critic = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(Critique)

class State(TypedDict):
    product: str
    description: str
    critique: dict
    scores: Annotated[list, operator.add]
    rounds: int

def write_description(state: State) -> dict:
    prompt = f"Write a one sentence product description for: {state['product']}"
    if state["critique"]:
        prompt += (
            f"\nPrevious description: {state['description']}"
            f"\nKeep these strengths: {state['critique']['strengths']}"
            f"\nApply this suggestion: {state['critique']['suggestion']}"
        )
    response = writer.invoke(prompt)
    return {"description": response.content, "rounds": state["rounds"] + 1}

def critique_description(state: State) -> dict:
    critique = critic.invoke([
        ("system", "You are an expert e-commerce copy critic. Judge clarity, the main benefit and whether a buyer would trust it."),
        ("human", f"Description: {state['description']}"),
    ])
    return {"critique": critique.model_dump(), "scores": [critique.score]}

def route_critique(state: State) -> str:
    if state["critique"]["satisfactory"] or state["rounds"] >= 3:
        return "done"
    return "revise"

builder = StateGraph(State)
builder.add_node("write_description", write_description)
builder.add_node("critique_description", critique_description)
builder.add_edge(START, "write_description")
builder.add_edge("write_description", "critique_description")
builder.add_conditional_edges("critique_description", route_critique, {"revise": "write_description", "done": END})

graph = builder.compile()
result = graph.invoke({"product": "a quiet desk fan for small hostel rooms", "description": "", "critique": {}, "scores": [], "rounds": 0})
print("Final description:", result["description"])
print("Rounds used:", result["rounds"])
print("Score per round:", result["scores"])
```

Run this script with an OpenAI API key set. The text will differ on each run but the printed scores show whether the loop is improving. A typical run shows scores such as [6, 8] and stops once the critic marks the description satisfactory. If the score stays flat try making the critic prompt more specific about what a good description needs.

---

## 12. Production Tips & Debugging

- Read a sample of critiques every week and check that suggestions stay concrete.
- Log the score per round and set the round limit from real data.
- Keep the best scoring draft instead of the last one because a revision can make things worse.
- Pin the critic to temperature 0 so the same draft gets similar scores.

> **Common mistake**
> 
> Letting the critic give vague feedback such as "make it better". The producer then has no more direction than with a binary review. Another common bug is wrapping json.loads in a try block that treats a parse failure as satisfactory. Models often wrap JSON in markdown fences so the parse fails and the loop silently stops after one round. Structured output avoids this.

---

## 13. Summary

A critic agent returns a structured critique with strengths weaknesses one concrete suggestion and a score so the producer can make targeted revisions.

- It goes beyond the Reviewer Agent's pass or fail and suits open ended work like writing and pitches.
- Define the critique as a Pydantic schema and stop on a score threshold or a round limit.
- The next topic Manager Agent moves from critiquing one piece of work to coordinating a team of workers over a longer effort.

