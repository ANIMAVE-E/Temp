# Human Decision Node

*AI Engineer › LangGraph › Human in the Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/human-decision-node

Every earlier topic in this module built a human-in-the-loop pattern from scratch inside a specific node. Human decision node is the natural conclusion: packaging interrupt and Command into a clean reusable node shape so approval feedback and review do not need to be reinvented in every single graph.

This topic closes the Human in the Loop module by folding the six earlier topics into one pattern. Interrupt and Resume give the pause and the answer. Approval Workflow and User Feedback and Manual Review decide what kind of answer you ask for. Editable State lets that answer change values in state.

![A dedicated reusable node wrapping interrupt cleanly used consistently across many graphs](../images/human-decision-node/1786087025705-695507960.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building several different agents kept rewriting nearly identical interrupt-and-Command logic for approval steps in each one. Extracting a shared reusable human_decision helper function parameterized by the question and expected response shape let every graph drop in a consistent well-tested human-in-the-loop pattern instead of duplicating the logic each time.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Rewriting the same interrupt-and-Command pattern from scratch in every graph needing human input duplicates effort and risks small inconsistent bugs creeping into each separate implementation.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A reusable human decision node consolidates the interrupt-and-Command pattern into one well-tested shape used consistently across every graph that needs human input.

---

## 2. Core Concepts

### 2.1 Parameterizing a shared node function

A reusable human decision helper takes the question or payload as a parameter letting the same underlying function serve approval feedback or review needs across different graphs.

### 2.2 A consistent interrupt payload shape

Standardizing the shape of what gets sent to interrupt and what comes back through Command makes it easier to build one shared reviewer-facing interface across every graph using this pattern.

### 2.3 Composing this module's patterns together

A well-designed human decision node can support approval feedback and review needs through the same underlying shape differing only in the specific question and how the response gets used.

| Pattern from This Module | How the Reusable Node Supports It |
|---|---|
| Approval Workflow | A boolean or approve/reject response type |
| User Feedback | A free-form text response type |
| Manual Review | A structured pass/flag response type |
| Editable State | An edit response that carries the corrected values to write into state |

### 2.4 Testing the reusable node once thoroughly

Consolidating this logic into one well-tested reusable function means testing it thoroughly once rather than re-verifying similar logic separately in every graph that needs it.

### 2.5 What happens when the graph resumes

When you resume with Command(resume=...) LangGraph does not continue from the middle of the node. It runs the whole node again from its first line and this time interrupt returns the resume value instead of pausing. So any code above the human_decision call runs twice. Keep API calls and emails and database writes after the call or move them into the next node.

If one node calls the helper twice the resume values are matched to the calls by their order. Keep the calls in a fixed order and never inside a branch that might change between the first run and the rerun.

### 2.6 Validating the answer

The resume value comes from a person or a frontend so it can be anything. A good shared helper checks the shape it expects (for example a dict with a type key that is approve or edit or reject) and raises a clear error otherwise. Doing this once in the helper protects every graph that uses it.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a reusable human decision node**
> 
> - Write a shared function that takes a question or payload and returns the interrupt's result.
> - Call it inside any node that needs human input and pass the details for that case.
> - Standardise the resume value shape across different uses where practical and validate it inside the helper.
> - Keep side effects after the helper call because the node reruns from the top on resume.
> - Test the shared function thoroughly once and then reuse it with confidence everywhere.

![Approval feedback and review all built from one reusable node shape](../images/human-decision-node/1786087027751-384949998.png)

---

## 4. Architecture & System Design

### 4.1 Sharing across multiple graphs

A shared helper function defined once gets imported wherever any graph in a codebase needs a human decision point keeping the pattern consistent everywhere.

![A shared helper function imported wherever a human decision is needed](../images/human-decision-node/1786087029481-887520457.png)

---

## 5. Examples

### 5.1 A simple example

A minimal helper that asks a yes or no question and turns the reviewer's text answer into a boolean. The node using it stays one line long.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import MemorySaver

def ask_yes_no(question: str) -> bool:
    answer = interrupt({"kind": "approval", "question": question})
    return str(answer).strip().lower() in {"yes", "y", "approve", "approved"}

class State(TypedDict):
    refund_amount: int
    approved: bool

def check_refund(state: State) -> dict:
    ok = ask_yes_no(f"Refund Rs {state['refund_amount']} to the customer?")
    return {"approved": ok}

builder = StateGraph(State)
builder.add_node("check_refund", check_refund)
builder.add_edge(START, "check_refund")
builder.add_edge("check_refund", END)
graph = builder.compile(checkpointer=MemorySaver())

config = {"configurable": {"thread_id": "refund-1"}}
first = graph.invoke({"refund_amount": 2500, "approved": False}, config=config)
print(first["__interrupt__"][0].value)
final = graph.invoke(Command(resume="yes"), config=config)
print(final["approved"])
```

The first invoke stops at the interrupt and its result carries an __interrupt__ key. Printing its value shows the payload the reviewer sees: {'kind': 'approval', 'question': 'Refund Rs 2500 to the customer?'}. The second invoke resumes with yes and the script prints True.

### 5.2 A slightly bigger example

The same helper grows to support the Editable State pattern from the previous topic.

Here one helper returns a structured decision. The reviewer can approve the drafted email or edit it or reject it and the node turns that decision into a Command that updates state and picks the next node.

```python
from typing import Literal, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import MemorySaver

def human_decision(question: str, proposal: str, allowed=("approve", "edit", "reject")) -> dict:
    response = interrupt({"question": question, "proposal": proposal, "allowed": list(allowed)})
    if not isinstance(response, dict) or response.get("type") not in allowed:
        raise ValueError(f"Expected one of {list(allowed)}, got {response!r}")
    return response

class State(TypedDict):
    email: str
    status: str

def draft(state: State) -> dict:
    return {"email": "Hi Priya, your order ships on Monday."}

def review(state: State) -> Command[Literal["send", "__end__"]]:
    decision = human_decision("Send this email to the customer?", state["email"])
    if decision["type"] == "approve":
        return Command(goto="send")
    if decision["type"] == "edit":
        return Command(update={"email": decision["text"]}, goto="send")
    return Command(update={"status": "rejected by reviewer"}, goto=END)

def send(state: State) -> dict:
    return {"status": f"sent: {state['email']}"}

builder = StateGraph(State)
builder.add_node("draft", draft)
builder.add_node("review", review)
builder.add_node("send", send)
builder.add_edge(START, "draft")
builder.add_edge("draft", "review")
builder.add_edge("send", END)
graph = builder.compile(checkpointer=MemorySaver())

answers = {
    "t-edit": {"type": "edit", "text": "Hi Priya, your order ships on Tuesday."},
    "t-reject": {"type": "reject"},
}
for thread_id, answer in answers.items():
    config = {"configurable": {"thread_id": thread_id}}
    graph.invoke({"email": "", "status": ""}, config=config)
    result = graph.invoke(Command(resume=answer), config=config)
    print(thread_id, "->", result["status"])
```

The output is two lines: t-edit -> sent: Hi Priya, your order ships on Tuesday. and t-reject -> rejected by reviewer. The helper also validates the answer so a malformed resume value fails loudly with a clear message instead of silently taking the wrong branch.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Picture a fintech team with a dozen LangGraph agents that need approvals for refunds and feedback on drafted emails and review of flagged KYC documents. If they standardise on one shared human_decision module then every team gets the same tested behaviour. Their dashboard team can also build a single reviewer screen that reads the common payload shape instead of a dozen custom screens.

---

## 6. Code Implementation

A reusable human decision helper function used consistently for an approval-style decision.

```python
from langgraph.types import interrupt

def human_decision(question: str, context: dict | None = None):
    """A reusable helper for pausing on any human decision point."""
    payload = {"question": question}
    if context:
        payload["context"] = context
    return interrupt(payload)

# Used inside a node
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import Command
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    request: str
    decision: str

def review_node(state: State) -> dict:
    decision = human_decision(f"Approve this request: {state['request']}?", context={"priority": "high"})
    return {"decision": decision}

builder = StateGraph(State)
builder.add_node("review_node", review_node)
builder.add_edge(START, "review_node")
builder.add_edge("review_node", END)

checkpointer = MemorySaver()
graph = builder.compile(checkpointer=checkpointer)
config = {"configurable": {"thread_id": "reusable-1"}}
graph.invoke({"request": "New vendor contract", "decision": ""}, config=config)
result = graph.invoke(Command(resume="approved"), config=config)
print(result["decision"])
```

Running it prints approved. The first invoke pauses inside human_decision and the second invoke resumes the same thread so the helper returns the resume value to review_node.

---

## 7. Libraries & Ecosystem

- langgraph.types.interrupt and Command are the underlying mechanism this reusable pattern packages.
- HumanInTheLoopMiddleware in langchain.agents.middleware is LangChain's own packaged decision step for reviewing tool calls with approve or edit or reject answers.
- Agent Inbox is LangChain's open source reviewer interface that reads interrupts following one standard request shape.
- Every checkpointer covered in Module 11 works the same way underneath this reusable helper because interrupt needs a checkpointer to save the paused state.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Consolidates well-tested human-in-the-loop logic into one place reducing duplicated inconsistent implementations.
- Makes it easy to build one shared reviewer-facing interface across every graph using the same pattern.
- Keeps every graph's human-in-the-loop behavior consistent and predictable for both developers and reviewers.

### 8.2 Limitations

- A genuinely unique human-in-the-loop need might still require custom logic beyond what the shared helper covers.
- Over-abstracting too early before real patterns emerge across multiple graphs can add unnecessary complexity.

### 8.3 Alternatives to consider

For a genuinely one-off highly specific human-in-the-loop need that does not fit the common shape writing interrupt and Command directly as covered in the earlier topics of this module remains a perfectly valid choice.

---

## 9. Best Practices

- Extract a shared human decision helper once a genuine pattern emerges across two or more graphs and not earlier.
- Keep the interrupt payload shape consistent making a shared reviewer interface genuinely reusable.
- Test the shared helper thoroughly once reusing it with confidence rather than re-verifying similar logic repeatedly.
- Put API calls and database writes after the helper call or in the next node because the whole node runs again when the graph resumes.

---

## 10. Real Company Usage

The clearest public example comes from LangChain itself. In LangChain 1.x the HumanInTheLoopMiddleware in langchain.agents.middleware is a packaged human decision node for tool calls. You list which tools need review and which decisions are allowed (approve or edit or reject) and the middleware raises a standard interrupt before those tools run. Every agent built with create_agent can reuse it without writing its own interrupt logic.

LangChain also publishes Agent Inbox as an open source reviewer interface. It reads interrupts that follow one standard request shape (an action request plus the list of responses the reviewer is allowed to give) so any graph that pauses with that shape shows up in the same inbox. This is exactly the payoff of a consistent payload shape described in section 2.2.

The common thread is simple. Once a shared payload shape exists one reviewer screen can serve every graph and a new agent gets human review by importing a helper instead of writing it again.

---

## 11. Hands-on Project

Here is a working example of the same reusable human_decision helper used for both an approval need and a feedback need demonstrating genuine reuse across two different scenarios.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import MemorySaver

def human_decision(question: str, context: dict = None):
    payload = {"question": question}
    if context:
        payload["context"] = context
    return interrupt(payload)

class ApprovalState(TypedDict):
    request: str
    decision: str

class FeedbackState(TypedDict):
    draft: str
    feedback: str

def approval_node(state: ApprovalState) -> dict:
    decision = human_decision(f"Approve: {state['request']}?")
    return {"decision": decision}

def feedback_node(state: FeedbackState) -> dict:
    feedback = human_decision(f"Feedback on this draft: {state['draft']}?")
    return {"feedback": feedback}

approval_builder = StateGraph(ApprovalState)
approval_builder.add_node("approval_node", approval_node)
approval_builder.add_edge(START, "approval_node")
approval_builder.add_edge("approval_node", END)

feedback_builder = StateGraph(FeedbackState)
feedback_builder.add_node("feedback_node", feedback_node)
feedback_builder.add_edge(START, "feedback_node")
feedback_builder.add_edge("feedback_node", END)

checkpointer = MemorySaver()
approval_graph = approval_builder.compile(checkpointer=checkpointer)
feedback_graph = feedback_builder.compile(checkpointer=checkpointer)

config_a = {"configurable": {"thread_id": "approval-demo"}}
config_f = {"configurable": {"thread_id": "feedback-demo"}}

approval_graph.invoke({"request": "New budget", "decision": ""}, config=config_a)
feedback_graph.invoke({"draft": "Our Q3 roadmap focuses on growth", "feedback": ""}, config=config_f)

approval_result = approval_graph.invoke(Command(resume="approved"), config=config_a)
feedback_result = feedback_graph.invoke(Command(resume="add more detail on hiring plans"), config=config_f)

print("Approval graph:", approval_result["decision"])
print("Feedback graph:", feedback_result["feedback"])
```

Run this script and check both printed results. The exact same human_decision helper function powered both a completely different approval graph and a completely different feedback graph exactly demonstrating the genuine reuse this reusable node pattern provides.

---

## 12. Production Tips & Debugging

- Extract shared human-in-the-loop logic into its own well-tested module once the pattern genuinely recurs across multiple graphs.
- Keep the interrupt payload shape as consistent as practical easing the burden of building one shared reviewer interface.
- Document the reusable helper's expected resume value shape clearly since every graph using it needs to match that contract correctly.

> **Common mistake**
> 
> Building a shared human decision helper before any real repeated need exists. If only one graph ever uses it the extra layer just hides a plain interrupt call behind an abstraction nobody else needs.

---

## 13. Summary

A human decision node packages interrupt and Command into a clean reusable pattern consolidating this module's approval feedback and review patterns into one well-tested consistent shape.

- Extract this abstraction once a genuine repeated need emerges across multiple graphs and not before.
- A consistent payload shape enables building one genuinely reusable reviewer interface.
- This completes the Human in the Loop module. The next module Streaming covers sending a graph's output incrementally as it is produced rather than waiting for a full response.

