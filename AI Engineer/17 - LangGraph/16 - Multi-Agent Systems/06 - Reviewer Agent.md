# Reviewer Agent

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/reviewer-agent

Coding Agent built a loop where one agent writes code and then tests its own work. A reviewer agent is a different design. A separate agent checks another agent's finished work against the original request. It is the same idea as a human code review where a teammate reads your pull request before it is merged.

Why bother with a second agent? A producer that checks its own work has a blind spot. The reasoning that created a mistake is often the same reasoning that approves it. A reviewer that starts fresh with only the requirement and the output in front of it catches problems a self check misses. In this lesson you will build a producer and reviewer pair in LangGraph with a typed review result and a capped revision loop.

![Finished work a reviewer agent approved or flagged with specific feedback](../images/reviewer-agent/1786088851543-954691532.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's coding agent from the previous topic passed its own tests but sometimes returned code that ran without errors and still did not solve the request. One example was a second largest function that returned the largest value when the list had duplicates. The self tests were written by the same agent so they shared the same wrong assumption. Adding a reviewer agent that compared the code with the original request caught these logic mismatches.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a producer agent checks only its own work it repeats its own assumptions. Errors such as a missed requirement or a wrong edge case pass straight through to users. A fresh second look with a different prompt and a clear checklist catches many of them before they ship.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A reviewer agent gives you a separate quality gate inside the graph. It checks the output against the requirement and returns either approval or specific feedback. The producer then fixes exactly what was flagged instead of guessing.

---

## 2. Core Concepts

### 2.1 Genuine independence from the producer

A reviewer should not see the producer's reasoning or its claims about how good the work is. Give it only the original requirement and the finished output. This is the same rule from Module 12's Manual Review topic where a human reviewer judges the work itself and not the author's confidence. Many teams also give the reviewer a different system prompt and a temperature of 0 so its judgement is steady from run to run.

### 2.2 Checking against the original requirement

A good reviewer compares the output with the original request point by point. Does the tagline mention every required word? Does the function handle an empty list? A reviewer that only asks whether the work looks reasonable will approve fluent text that misses the brief. Turning the requirement into a short checklist inside the reviewer prompt makes this comparison explicit.

### 2.3 Specific actionable feedback

A bare pass or fail tells the producer nothing about what to change. The reviewer should name the exact problem and if possible an example such as an input that breaks the code. Module 12's Manual Review topic gave the same advice for human reviewers. In code you get this reliably by asking for a typed result with an approved flag and a feedback field using with_structured_output instead of parsing free text.

### 2.4 Feeding review results back for revision

When the reviewer flags a problem the graph routes back to the producer with the feedback attached. This is the Loop Edge pattern from Module 4. The loop needs two exits. One is approval. The other is a maximum number of rounds so that a producer and reviewer who never agree cannot loop forever and burn tokens.

| Role | Sees | Returns |
|---|---|---|
| Producer agent | The request and any reviewer feedback | The draft or code |
| Reviewer agent | The original request and the finished output only | approved plus specific feedback |
| Router | The review result and the round count | revise or done |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a reviewer agent**
> 
> - The producer agent creates the work from the request.
> - A separate reviewer agent receives only the request and the output.
> - The reviewer returns a typed result with approved and feedback fields.
> - The router sends flagged work back to the producer with the feedback and stops on approval or when the round limit is reached.

![A producer agent creating the work a reviewer agent independently checking it](../images/reviewer-agent/1786088857918-807299479.png)

---

## 4. Architecture & System Design

### 4.1 Two genuinely independent perspectives

The pattern is valuable because the two roles are separated. In practice you separate them in three ways. Use a different prompt that tells the reviewer to judge and not rewrite. Keep the producer's reasoning out of the reviewer's context. Where the stakes are high use a different model for the reviewer so the two do not share every blind spot.

| Design choice | Weak version | Strong version |
|---|---|---|
| Reviewer input | Full chat history with the producer's reasoning | Requirement plus final output only |
| Reviewer output | Free text starting with approved | Typed object with approved and feedback |
| Loop exit | Only on approval | Approval or a round limit |
| Model choice | Same model and same prompt | Different prompt and temperature 0 or a different model |

---

## 5. Examples

### 5.1 A simple example

Before any LLM is involved it helps to see what a review result looks like. This reviewer checks a tagline against a brief with plain rules and returns approval or a list of specific problems.

```python
def review(brief: dict, draft: str) -> dict:
    problems = []
    words = draft.split()
    if len(words) > brief["max_words"]:
        problems.append(f"Too long: {len(words)} words but the brief allows {brief['max_words']}.")
    for word in brief["must_mention"]:
        if word.lower() not in draft.lower():
            problems.append(f"The brief asks to mention '{word}' but the draft does not.")
    if problems:
        return {"approved": False, "feedback": problems}
    return {"approved": True, "feedback": []}

brief = {"max_words": 8, "must_mention": ["steel", "plastic-free"]}
print(review(brief, "Stay cool all day with our stylish new bottle for every adventure"))
print(review(brief, "Steel bottle. Plastic-free. Cold for 24 hours."))
```

Output:

```text
{'approved': False, 'feedback': ['Too long: 12 words but the brief allows 8.', "The brief asks to mention 'steel' but the draft does not.", "The brief asks to mention 'plastic-free' but the draft does not."]}
{'approved': True, 'feedback': []}
```

Notice that the feedback names each problem. A producer reading this list knows exactly what to change. An LLM reviewer should give the same kind of output for checks that rules cannot express such as tone or correctness of logic.

### 5.2 A slightly bigger example

Now the same reviewer sits inside a LangGraph loop. The producer here returns scripted drafts so the run is repeatable. Streaming the graph shows each round of produce and review.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

DRAFTS = [
    "Stay cool all day with our stylish new bottle",
    "Our steel bottle keeps water cold",
    "Steel bottle. Plastic-free. Cold for 24 hours.",
]

class State(TypedDict):
    draft: str
    feedback: str
    approved: bool
    rounds: int

def producer(state: State) -> dict:
    return {"draft": DRAFTS[state["rounds"]], "rounds": state["rounds"] + 1}

def reviewer(state: State) -> dict:
    missing = [w for w in ["steel", "plastic-free"] if w not in state["draft"].lower()]
    if missing:
        return {"approved": False, "feedback": "Missing: " + ", ".join(missing)}
    return {"approved": True, "feedback": ""}

def route(state: State) -> str:
    if state["approved"] or state["rounds"] >= 3:
        return "done"
    return "revise"

builder = StateGraph(State)
builder.add_node("producer", producer)
builder.add_node("reviewer", reviewer)
builder.add_edge(START, "producer")
builder.add_edge("producer", "reviewer")
builder.add_conditional_edges("reviewer", route, {"revise": "producer", "done": END})
graph = builder.compile()

for step in graph.stream({"draft": "", "feedback": "", "approved": False, "rounds": 0}):
    print(step)
```

Output:

```text
{'producer': {'draft': 'Stay cool all day with our stylish new bottle', 'rounds': 1}}
{'reviewer': {'approved': False, 'feedback': 'Missing: steel, plastic-free'}}
{'producer': {'draft': 'Our steel bottle keeps water cold', 'rounds': 2}}
{'reviewer': {'approved': False, 'feedback': 'Missing: plastic-free'}}
{'producer': {'draft': 'Steel bottle. Plastic-free. Cold for 24 hours.', 'rounds': 3}}
{'reviewer': {'approved': True, 'feedback': ''}}
```

The loop needed three rounds. Each review narrowed what was missing until the draft passed. The round cap of 3 would have stopped the loop even if the last draft had failed.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Marketing teams often generate social posts with one model call and then run a second check against written brand guidelines such as banned words and tone rules. The producer is optimised to write engaging copy. The reviewer is told only to check the guidelines. Keeping the two prompts separate catches tone mismatches that the producer prompt by itself keeps missing.

---

## 6. Code Implementation

A producer and reviewer working together in a loop. The reviewer returns a typed Review object through with_structured_output so the router reads a real boolean instead of guessing from the first word of a reply. You need an OpenAI API key to run it. Any LangChain chat model that supports structured output works the same way.

```python
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

producer_model = ChatOpenAI(model="gpt-4o-mini", temperature=0.8)
reviewer_model = ChatOpenAI(model="gpt-4o-mini", temperature=0)

class Review(BaseModel):
    approved: bool = Field(description="True only if the draft meets every point of the brief")
    feedback: str = Field(description="Specific changes needed. Empty when approved")

reviewer = reviewer_model.with_structured_output(Review)

class State(TypedDict):
    brief: str
    draft: str
    review_feedback: str
    approved: bool
    rounds: int

def produce_draft(state: State) -> dict:
    prompt = f"Write a short product tagline for this brief: {state['brief']}"
    if state["review_feedback"]:
        prompt += f"\nPrevious draft: {state['draft']}\nReviewer feedback to fix: {state['review_feedback']}"
    response = producer_model.invoke(prompt)
    return {"draft": response.content, "rounds": state["rounds"] + 1}

def review_draft(state: State) -> dict:
    review = reviewer.invoke([
        ("system", "You are a strict reviewer. Judge the draft only against the brief. Do not rewrite it."),
        ("human", f"Brief: {state['brief']}\nDraft: {state['draft']}"),
    ])
    return {"approved": review.approved, "review_feedback": review.feedback}

def route_review(state: State) -> str:
    if state["approved"] or state["rounds"] >= 3:
        return "done"
    return "revise"

builder = StateGraph(State)
builder.add_node("produce_draft", produce_draft)
builder.add_node("review_draft", review_draft)
builder.add_edge(START, "produce_draft")
builder.add_edge("produce_draft", "review_draft")
builder.add_conditional_edges("review_draft", route_review, {"revise": "produce_draft", "done": END})

graph = builder.compile()
result = graph.invoke({
    "brief": "A tagline under 8 words for a steel water bottle brand. It must say plastic-free.",
    "draft": "", "review_feedback": "", "approved": False, "rounds": 0,
})
print(result["draft"])
print("Approved:", result["approved"], "| Rounds:", result["rounds"])
```

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph with add_conditional_edges powering the revise or done loop from Module 4's Loop Edge topic.
- with_structured_output on any LangChain chat model with a Pydantic schema so the review is a typed object.
- Module 12's Manual Review guidance for what a useful review should contain.
- Evaluation tools such as LangSmith evaluators or open source libraries like DeepEval use the same LLM as judge idea for offline checks of agent output.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches mistakes that the producer's own self check misses because the reviewer starts fresh.
- Gives specific feedback the producer can act on in the next round.
- Makes quality visible because every review result can be logged and counted.

### 8.2 Limitations

- Adds latency and cost because every round needs at least one extra model call.
- A reviewer on the same model as the producer can share some blind spots. It is still better than self checking but not a guarantee.
- LLM reviewers can be too lenient or too strict. You need to check a sample of their decisions by hand.

### 8.3 Alternatives to consider

If you need more than approve or reject the next topic Critic Agent returns a structured critique with strengths and weaknesses and a concrete suggestion. For checks that can be written as rules such as word limits or failing unit tests plain code is cheaper and more reliable than an LLM reviewer. Use the LLM reviewer for what rules cannot check.

---

## 9. Best Practices

- Give the reviewer only the requirement and the output so its judgement stays independent.
- Ask for a typed result with approved and feedback fields instead of parsing free text.
- Turn the requirement into a short checklist inside the reviewer prompt.
- Cap the number of revision rounds as in Module 4's Loop Edge topic.

---

## 10. Real Company Usage

Producer and reviewer pairs are common in content generation and in AI code review. Several AI code review tools post comments on pull requests that a human or a coding agent then fixes. That is the same producer and reviewer split you built here.

Teams track how often the reviewer flags work. A high flag rate usually means the producer prompt needs fixing. A flag rate near zero can mean the reviewer is too lenient and is worth checking by hand.

Evaluator and optimiser loops of this kind are described in public agent design guides from model providers including Anthropic's Building Effective Agents article. They are a standard way to raise output quality beyond a single call.

---

## 11. Hands-on Project

Here is a producer and reviewer pair for code. The reviewer is told to check edge cases such as empty input and duplicate values. The producer receives its previous code and the specific issue on each revision.

```python
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

coder = ChatOpenAI(model="gpt-4o-mini", temperature=0.2)

class CodeReview(BaseModel):
    approved: bool = Field(description="True only if the code meets the requirement including edge cases")
    issue: str = Field(description="The specific bug or missed case with an example input. Empty when approved")

reviewer = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(CodeReview)

class State(TypedDict):
    requirement: str
    code: str
    feedback: str
    approved: bool
    rounds: int

def produce_code(state: State) -> dict:
    prompt = f"Write only the Python code for: {state['requirement']}"
    if state["feedback"]:
        prompt += f"\nYour previous code:\n{state['code']}\nFix this issue: {state['feedback']}"
    response = coder.invoke(prompt)
    return {"code": response.content, "rounds": state["rounds"] + 1}

def review_code(state: State) -> dict:
    review = reviewer.invoke([
        ("system", "You review code against a requirement. Check edge cases such as empty input and duplicate values."),
        ("human", f"Requirement: {state['requirement']}\nCode:\n{state['code']}"),
    ])
    return {"approved": review.approved, "feedback": review.issue}

def route_review(state: State) -> str:
    if state["approved"] or state["rounds"] >= 3:
        return "done"
    return "revise"

builder = StateGraph(State)
builder.add_node("produce_code", produce_code)
builder.add_node("review_code", review_code)
builder.add_edge(START, "produce_code")
builder.add_edge("produce_code", "review_code")
builder.add_conditional_edges("review_code", route_review, {"revise": "produce_code", "done": END})

graph = builder.compile()
result = graph.invoke({
    "requirement": "a function second_largest(nums) that returns the second largest distinct number or None if there is none",
    "code": "", "feedback": "", "approved": False, "rounds": 0,
})
print(result["code"])
print("Approved:", result["approved"], "| Rounds:", result["rounds"])
```

Run this script with an OpenAI API key set and check the printed code and round count. The exact text will vary between runs. A typical first draft uses sorted(nums)[-2] which returns the wrong value for [5, 5, 3]. The reviewer names that case and the second round usually removes duplicates first. If the reviewer approves on round 1 try a harder requirement and watch how the feedback changes.

---

## 12. Production Tips & Debugging

- Log every review result with the round number so you can see where work gets stuck.
- Track the flag rate over time and review a sample of approvals and rejections by hand.
- Keep the reviewer prompt focused on the original requirement and not on style the requirement never asked for.
- Cap revision rounds and return the best draft with its last feedback when the cap is reached.

> **Common mistake**
> 
> Asking the producer to review its own output in the same conversation and calling it a review step. It shares the producer's reasoning and context so it gives almost none of the benefit of a separate reviewer. A second common mistake is deciding approval with text.startswith("approved") which breaks as soon as the model replies "Approved." with a capital letter or adds a sentence before it. Use a typed result instead.

---

## 13. Summary

A reviewer agent is a separate agent that checks finished work against the original requirement and returns approval or specific feedback for revision.

- Keep the reviewer independent by giving it only the requirement and the output.
- Return a typed review result and cap the producer and reviewer loop.
- The next topic Critic Agent goes beyond pass or fail with a structured critique of strengths and weaknesses and a concrete suggestion.

