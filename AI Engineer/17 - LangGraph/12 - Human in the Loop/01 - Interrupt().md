# interrupt()

*AI Engineer › LangGraph › Human in the Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/interrupt

Module 3's Human Input Node used interrupt_before which pauses a graph before a whole node runs. This module goes deeper into human in the loop patterns. It starts with the interrupt() function which pauses from inside a node at the exact point where a person's input is needed.

Calling interrupt inside a node stops the run and saves a checkpoint. The value you pass to interrupt is handed to your application so it can show it to a person. When the graph is resumed the node runs again from its first line and this time the interrupt call returns the person's answer instead of pausing. Understanding that re-run is the single most important idea in this topic.

![Inside a node interrupt called execution pausing right there](../images/interrupt/1786086631022-893835494.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed a refund node that first checked the amount and only asked a human when the refund was large. With interrupt_before the graph would have paused before every refund including the small ones. With interrupt inside the node the small refunds were approved automatically and the graph only paused when the amount crossed the limit.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many steps mix automatic logic with a decision only a person should make. interrupt_before can only pause at node boundaries. It cannot pause conditionally halfway through a decision so you either ask a human every time or split one simple step into several awkward nodes.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> interrupt lets one node decide at runtime whether it needs a person. It sends that person a useful payload and continues with their answer. LangGraph's documentation recommends interrupt() for human in the loop work and keeps interrupt_before and interrupt_after mainly for debugging.

---

## 2. Core Concepts

### 2.1 Calling interrupt from inside a node

Import interrupt from langgraph.types and call it inside a node function. The call raises a special internal signal that stops the run. LangGraph catches it and saves a checkpoint. The invoke call then returns the state with an extra __interrupt__ key holding the payload you passed.

### 2.2 interrupt returns the resumed value

You resume by invoking the graph again on the same thread_id with Command(resume=value). The next topic covers this in full. The paused node then starts again from the top. When execution reaches the interrupt call again it does not pause. It returns the resume value and the node carries on with it.

### 2.3 Requires a checkpointer and a thread_id

Just like interrupt_before an interrupt needs a checkpointer to save state during the pause. You also need a thread_id in the config so that the resume call can find the paused run. The payload must be JSON serialisable such as a dict of strings and numbers because it is stored with the checkpoint.

### 2.4 More precise than interrupt_before but the node re-runs

interrupt_before pauses only at node boundaries and pauses every time. interrupt can pause conditionally at any point inside a node's logic. The price is that code before the interrupt call runs twice. It runs once before the pause and once again on resume. Keep that code cheap and free of side effects or move side effects after the interrupt.

| Mechanism | Where it pauses | Can be conditional | Best use |
|---|---|---|---|
| interrupt_before (Module 3) | Before an entire node runs | No | Debugging and simple breakpoints |
| interrupt() (this topic) | At the call inside a node | Yes | Human approval and input in real apps |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using interrupt**
> 
> - Compile the graph with a checkpointer and call it with a thread_id.
> - Inside a node run the automatic checks first.
> - Call interrupt with a JSON serialisable payload that tells the human what is needed.
> - Read result["__interrupt__"] in your app and show the payload to a person.
> - Resume with Command(resume=answer) on the same thread. The node re-runs from the top and interrupt returns the answer.

![interrupt_before pausing before a whole node versus interrupt pausing at an exact line inside a node](../images/interrupt/1786086636003-10655385.png)

---

## 4. Architecture & System Design

### 4.1 A node combining automatic and human steps

Because interrupt can sit behind an if statement one node can handle the clear cases on its own and pause only for the unclear ones. The application around the graph is the other half of the design. It must read the __interrupt__ payload and show it to a reviewer and later send the reviewer's answer back on the same thread.

---

## 5. Examples

### 5.1 A simple example

A minimal moderation node that pauses only for borderline content. The code is in section 6.

### 5.2 A slightly bigger example

A refund node that pauses for large amounts and is then resumed so you can watch the node run twice.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver


class State(TypedDict):
    amount: int
    decision: str


def check_refund(state: State) -> dict:
    print(f"  node started for refund of Rs {state['amount']}")
    if state["amount"] <= 500:
        return {"decision": "auto-approved"}
    answer = interrupt({"question": "Approve this refund?", "amount": state["amount"]})
    print(f"  got human answer: {answer}")
    return {"decision": answer}


builder = StateGraph(State)
builder.add_node("check_refund", check_refund)
builder.add_edge(START, "check_refund")
builder.add_edge("check_refund", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "refund-42"}}

print("First call:")
result = graph.invoke({"amount": 2500, "decision": ""}, config)
print("  paused with:", result["__interrupt__"][0].value)
print("  next node:", graph.get_state(config).next)

print("Resume call:")
result = graph.invoke(Command(resume="approved"), config)
print("  final state:", result)

# Output:
# First call:
#   node started for refund of Rs 2500
#   paused with: {'question': 'Approve this refund?', 'amount': 2500}
#   next node: ('check_refund',)
# Resume call:
#   node started for refund of Rs 2500
#   got human answer: approved
#   final state: {'amount': 2500, 'decision': 'approved'}
```

The line node started appears twice. That proves the node re-ran from its first line on resume. Only the second run got past the interrupt call and printed the human's answer. While paused get_state(config).next shows the node that will run again.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content moderation node approved clearly safe posts and rejected clearly harmful ones on its own. It called interrupt only for borderline scores where a moderator's judgement was needed. The interrupt payload carried the post id and score so the moderation dashboard could show everything the moderator needed.

---

## 6. Code Implementation

A node that decides automatically for clear scores and calls interrupt only for a borderline case. It runs without any API key.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    confidence: float
    decision: str

def moderate_content(state: State) -> dict:
    if state["confidence"] > 0.9:
        return {"decision": "auto-approved"}
    if state["confidence"] < 0.3:
        return {"decision": "auto-rejected"}
    human_decision = interrupt({"question": "Borderline content, approve or reject?", "confidence": state["confidence"]})
    return {"decision": human_decision}

builder = StateGraph(State)
builder.add_node("moderate_content", moderate_content)
builder.add_edge(START, "moderate_content")
builder.add_edge("moderate_content", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "moderation-1"}}
result = graph.invoke({"confidence": 0.55, "decision": ""}, config=config)
print("Paused with payload:", result["__interrupt__"][0].value)
print("State so far:", {k: v for k, v in result.items() if k != "__interrupt__"})

# Output:
# Paused with payload: {'question': 'Borderline content, approve or reject?', 'confidence': 0.55}
# State so far: {'confidence': 0.55, 'decision': ''}
```

With a confidence of 0.55 the node skipped both automatic branches and paused. invoke returned the state plus an __interrupt__ list. Each item is an Interrupt object with a value (your payload) and an id. Try confidence 0.95 and the graph finishes with auto-approved and no __interrupt__ key at all.

---

## 7. Libraries & Ecosystem

- langgraph.types.interrupt for pausing inside a node.
- A checkpointer such as InMemorySaver for local work or a durable backend from Module 11 for production. interrupt does not work without one.
- langgraph.types.Command for resuming with Command(resume=value) which the next topic covers.
- The __interrupt__ key in the invoke result and the interrupts field of get_state for reading pending pauses.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Pauses only when needed because the call can sit behind any condition.
- Lets automatic and human steps live in one readable node function.
- Sends a rich payload to the reviewer and gets a rich answer back such as a dict with edits.
- Builds on the same checkpointer mechanism covered in Module 11.

### 8.2 Limitations

- Requires a checkpointer and a thread_id.
- The node re-runs from the top on resume. Code before the interrupt executes twice.
- With several interrupt calls in one node LangGraph matches resume values by their order. Adding or removing an interrupt conditionally between runs can mix up the answers.
- Do not wrap interrupt in a bare try and except. Catching every exception also catches the pause signal and the graph will not stop.

### 8.3 Alternatives to consider

interrupt_before and interrupt_after at compile time are still useful as breakpoints while debugging. For the resume side Resume() the next topic covers Command(resume=...) in full detail including resuming several interrupts at once.

---

## 9. Best Practices

- Call interrupt only where a human decision is really needed and keep the automatic path for clear cases.
- Keep code before an interrupt call cheap and free of side effects because it runs again on resume.
- Put side effects like sending emails or charging cards after the interrupt or in a later node.
- Pass a small JSON serialisable payload with everything the reviewer needs such as ids and amounts and a question.
- Use a durable checkpointer for anything beyond local development so pauses survive a restart.

---

## 10. Real Company Usage

LangGraph's own documentation recommends interrupt() for human in the loop workflows. Prebuilt features such as LangChain's human in the loop middleware for agents are built on the same interrupt and resume mechanism.

The pattern of automatic handling for clear cases and human review for borderline ones is common in content moderation and loan approval and insurance claims. interrupt maps directly onto it.

Agent Inbox and LangGraph Studio from the LangChain team show pending interrupts and let a person respond to them. They work by reading the same interrupt payload your own app would read.

---

## 11. Hands-on Project

Here is a working loan graph that approves or rejects clear scores automatically and pauses only for the middle range.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    loan_score: int
    decision: str

def evaluate_loan(state: State) -> dict:
    if state["loan_score"] >= 750:
        return {"decision": "auto-approved"}
    if state["loan_score"] < 500:
        return {"decision": "auto-rejected"}
    review = interrupt({
        "message": f"Loan score {state['loan_score']} needs manual review",
        "score": state["loan_score"],
    })
    return {"decision": review}

builder = StateGraph(State)
builder.add_node("evaluate_loan", evaluate_loan)
builder.add_edge(START, "evaluate_loan")
builder.add_edge("evaluate_loan", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "loan-eval-1"}}
result = graph.invoke({"loan_score": 620, "decision": ""}, config=config)
print("Graph paused with:", result["__interrupt__"][0].value)
print("Current checkpointed state:", graph.get_state(config).values)
print("Waiting on node:", graph.get_state(config).next)

# Output:
# Graph paused with: {'message': 'Loan score 620 needs manual review', 'score': 620}
# Current checkpointed state: {'loan_score': 620, 'decision': ''}
# Waiting on node: ('evaluate_loan',)
```

A score of 620 sits in the middle range so the node paused. The checkpointed state still has an empty decision because the node never returned. next shows evaluate_loan which will run again from the top when you resume. A score of 800 or 450 would finish straight away without any pause.

---

## 12. Production Tips & Debugging

- Make node logic before an interrupt call safe to run twice because it always runs again on resume.
- Test both the automatic branch and the paused branch for every node that calls interrupt.
- Use a descriptive payload so whoever handles the pause has enough context to decide.
- If a graph never pauses check for a try and except around interrupt and for a missing checkpointer.

> **Common mistake**
> 
> Expecting the node to continue from the line after interrupt on resume. It restarts from the first line of the node. A database write or API call placed before the interrupt will happen twice.

---

## 13. Summary

interrupt pauses from inside a node at the exact point where a human is needed. It can be conditional and it hands a payload to your app. On resume the node re-runs and interrupt returns the human's answer.

- It needs a checkpointer and a thread_id.
- invoke returns the pending payload under __interrupt__.
- Code before the interrupt call runs again on resume so keep it free of side effects.
- LangGraph recommends interrupt() over interrupt_before for human in the loop work.
- The next topic Resume() covers Command(resume=...) for continuing past an interrupt with the human's response.

