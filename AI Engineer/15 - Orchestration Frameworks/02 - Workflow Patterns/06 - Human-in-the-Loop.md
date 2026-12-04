# Human-in-the-Loop

*AI Engineer › Orchestration Frameworks › Workflow Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/human-in-the-loop

The previous lesson covered conditional routing sending a request down the one branch that matches its condition. This lesson covers human in the loop a pattern where a workflow pauses and waits for a person to approve reject or edit an action before it continues.

![An agent proposing an action pausing for a human reviewer to approve or reject it then resuming execution or revising based on the decision](../images/human-in-the-loop/1785915441787-370160519.png)

*This pause review and resume cycle is the entire idea behind human in the loop: a person gets the final say before something consequential happens.*

---

## 1. Introduction

### 1.1 What is it?

Human in the loop is a pattern where a workflow pauses before a consequential action waits for a person to approve reject or edit it and only then resumes.

### 1.2 Why does it exist?

Human in the loop exists because some actions are too risky expensive or sensitive to leave entirely to an automated decision even a well-tested one. A person catches mistakes and edge cases the automation was never built to handle.

### 1.3 Why should you learn it?

Human in the loop is essential for any agent that takes real-world action such as sending money deleting data or emailing a customer. Learning it well is what separates a demo agent from one trusted in production.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A junior employee drafts an important email but a manager reads and approves it before it gets sent. The employee does the work but the manager's approval is what actually lets the action happen. This is exactly what human in the loop adds to an agent.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An agent that can issue refunds could occasionally misjudge a case and refund the wrong amount or refund a case that should have been denied. Requiring a human to approve refunds above a threshold catches these mistakes before money moves.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a human checkpoint an agent's mistake on a high-stakes action becomes a real-world consequence immediately with no chance for a person to catch it before it happens.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Checkpoint | The point in a workflow where execution pauses and waits for a human decision. |
| Approval | A human decision that lets a paused action proceed as proposed. |
| Edit | A human decision that changes the proposed action such as lowering a refund amount before it runs. |
| Rejection | A human decision that stops the proposed action from running. |
| Escalation | Sending a case to a human because it is too risky unclear or high-stakes for automation alone. |
| Interrupt | LangGraph's function that pauses a graph inside a node and returns a value to the caller until the run is resumed. |

### 3.2 Fundamental principles

A human in the loop workflow pauses execution at a defined checkpoint saves its state and only resumes once a human decision arrives. The wait can be long so the paused run must survive restarts and should have a timeout or escalation rule if nobody responds. A fully automated workflow never pauses: it runs the action the moment it decides to.

![An agent deciding and executing automatically compared to an agent proposing an action and waiting for human approval before executing](../images/human-in-the-loop/1785915444451-535712408.png)

*This is the core difference from full automation: a human in the loop workflow inserts a real pause where a person's decision is required.*

### 3.3 Important components

- A checkpoint the specific point where the workflow pauses for review.
- A notification mechanism alerting a human that a decision is needed.
- A decision interface letting the human approve reject or edit the proposed action.
- A resume mechanism continuing the workflow once the human decision arrives.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent generates a proposed action such as a refund an email or a code change.
> - Check whether this action meets the criteria for requiring human approval.
> - If it does pause the workflow and notify a human reviewer.
> - Wait for the human to approve reject or edit the proposed action.
> - Resume the workflow executing the action if approved or stopping and revising if rejected.

### 4.2 Internal processing

Internally a paused workflow needs to persist its state somewhere since a human review can take minutes or days. The workflow resumes from that saved state once a decision comes back rather than starting over.

![An agent generating an action checking whether it needs approval pausing and notifying a human waiting for a decision then executing or stopping](../images/human-in-the-loop/1785915447283-410207122.png)

*This check pause wait and resume sequence is what lets a workflow safely hand off a decision to a person without losing its place.*

### 4.3 Data flow

Data moves through three stages in human in the loop: the agent produces a proposal a human makes a decision on that proposal and the workflow resumes execution based on that decision.

![An agent proposal feeding a human decision that feeds resumed execution](../images/human-in-the-loop/1785915449499-911037926.png)

*These three stages proposal decision and resumed execution are what let a person safely sit in the middle of an otherwise automated workflow.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a full agent system a conditional router covered in the previous lesson sends high risk cases into a human in the loop checkpoint while low risk cases proceed automatically. Approved or rejected cases from the checkpoint often land in a queue connecting into the event-driven workflow pattern the next lesson covers.

![A user request going through an orchestrator and router that splits between an automated branch and human review with approvals feeding an event driven queue](../images/human-in-the-loop/1785915452000-144465642.png)

*This end-to-end shape shows routing decisions from the previous lesson feeding into human review whose outcomes then flow into the event queue covered next.*

### 5.2 Component interaction

- The next lesson covers event-driven workflow often what actually delivers a human's decision back into the paused workflow.
- This pattern builds on conditional routing from the previous lesson since routing is usually what decides which cases reach a human checkpoint.
- The state machine workflow covered later in this module models a paused human review as its own explicit state with clearly defined transitions out of it.

### 5.3 Scalability considerations

Human in the loop does not scale by adding more compute it scales by adding more reviewers or by narrowing which cases actually require review since a person's time is the real bottleneck.

### 5.4 Where it fits in production

Human in the loop fits any production action with real financial legal or safety consequences such as large refunds account changes content moderation decisions and any irreversible action an agent proposes.

---

## 6. Examples

### 6.1 Beginner example

An agent that drafts an email reply and shows it to a person for a one click approve or edit before sending. In LangChain 1.x this needs almost no code: HumanInTheLoopMiddleware can be added to an agent built with create_agent and configured so that calls to a send_email tool pause for approve edit or reject while other tools run freely.

### 6.2 Intermediate example

A refund agent built in LangGraph that pauses any refund above Rs 1000 for a support lead. The graph uses interrupt to pause inside the review node and a checkpointer to save the paused state under a thread_id. The reviewer's decision is sent back with Command(resume=...). This version runs locally without any API key.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph
from langgraph.types import Command, interrupt


class RefundState(TypedDict, total=False):
    order_id: str
    amount: int
    result: str


def review(state: RefundState) -> dict:
    if state["amount"] <= 1000:
        return {}
    decision = interrupt({"question": "Approve this refund?", "order_id": state["order_id"], "amount": state["amount"]})
    if decision["action"] == "edit":
        return {"amount": decision["amount"]}
    if decision["action"] == "reject":
        return {"amount": 0, "result": "Refund rejected by reviewer"}
    return {}


def execute(state: RefundState) -> dict:
    if state["amount"] == 0:
        return {}
    return {"result": f"Refunded Rs {state['amount']} for order {state['order_id']}"}


builder = StateGraph(RefundState)
builder.add_node("review", review)
builder.add_node("execute", execute)
builder.add_edge(START, "review")
builder.add_edge("review", "execute")
builder.add_edge("execute", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "refund-A123"}}
first = graph.invoke({"order_id": "A123", "amount": 2500}, config)
print("Paused with:", first["__interrupt__"][0].value)

final = graph.invoke(Command(resume={"action": "edit", "amount": 1500}), config)
print(final["result"])

```

Running it prints Paused with: {'question': 'Approve this refund?', 'order_id': 'A123', 'amount': 2500} and then Refunded Rs 1500 for order A123 because the reviewer edited the amount. Two details matter in real systems. First InMemorySaver loses everything on restart so production code uses a database backed checkpointer such as the Postgres one. Second when the run resumes LangGraph runs the review node again from the top and interrupt returns the resume value the second time. Any side effect placed before interrupt such as sending a Slack alert would therefore happen twice so keep side effects after the interrupt or in a separate node.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A financial services agent proposes loan approvals but any case above a risk threshold or above a set loan amount pauses for a licensed underwriter's review before the decision becomes final.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a human in the loop checkpoint.

```python
# A minimal human in the loop workflow: the agent proposes an action,
# and execution pauses until a human approves, rejects or edits it.

class PendingApproval(Exception):
    """Raised when an action needs human approval before it can run."""
    def __init__(self, action):
        self.action = action

def propose_refund(order_id, amount):
    """The agent's proposed action, not yet executed."""
    return {"type": "refund", "order_id": order_id, "amount": amount}

def needs_approval(action):
    """Only refunds above a threshold require a human checkpoint."""
    return action["type"] == "refund" and action["amount"] > 1000

def execute_action(action):
    """Actually perform the action, only called after approval."""
    return f"Executed {action['type']} of Rs {action['amount']} for order {action['order_id']}"

def run_with_human_in_the_loop(action, human_decision=None):
    """Run an action directly, or pause for approval if required."""
    if not needs_approval(action):
        return execute_action(action)
    if human_decision is None:
        raise PendingApproval(action)
    if human_decision["action"] == "approve":
        return execute_action(action)
    if human_decision["action"] == "edit":
        edited = {**action, **human_decision["changes"]}
        return execute_action(edited)
    return f"Rejected: {action['type']} of Rs {action['amount']} for order {action['order_id']}"


if __name__ == "__main__":
    print(run_with_human_in_the_loop(propose_refund("A100", 400)))

    action = propose_refund(order_id="A123", amount=2500)
    try:
        print(run_with_human_in_the_loop(action))
    except PendingApproval as pending:
        print(f"Paused: waiting for human approval on {pending.action}")
        decision = {"action": "edit", "changes": {"amount": 1500}}
        print(run_with_human_in_the_loop(pending.action, human_decision=decision))

```

Running it prints Executed refund of Rs 400 for order A100 because small refunds skip the checkpoint. The Rs 2500 refund pauses and prints the pending action. The reviewer then edits the amount to 1500 so the final line is Executed refund of Rs 1500 for order A123. This version keeps the paused action only in memory which is fine for learning but is exactly the bug section 13.1 warns about. The LangGraph version in section 6.2 shows durable pausing.

### 7.2 Code explanation

- needs_approval defines the exact criteria that determine whether a checkpoint is required.
- PendingApproval represents the paused state carrying the proposed action until a decision arrives.
- run_with_human_in_the_loop only calls execute_action once a decision has actually been provided and supports approve edit and reject.
- An edit merges the reviewer's changes into the proposed action so the reviewer can fix a detail without rejecting the whole action.

### 7.3 Best coding practices

- Persist the paused state somewhere durable since a human review can take far longer than a single process's lifetime.
- Set a clear timeout or escalation path for approvals that never arrive.
- Show the human reviewer enough context to make a good decision not just the raw proposed action.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph providing interrupt and Command(resume=...) with a checkpointer for pausing a graph at a human checkpoint and resuming it later even in another process.
- LangChain 1.x HumanInTheLoopMiddleware which adds approve edit or reject checks to selected tool calls of an agent built with create_agent.
- Durable workflow engines such as Temporal which can wait days for a signal carrying a human decision without losing state.

### 8.2 Frameworks

Most agent frameworks now ship a human in the loop primitive. The Claude Agent SDK lets you decide per tool call whether to allow it ask the user or deny it. The Model Context Protocol has elicitation so a server can ask the user for extra input in the middle of a tool call. Coding agents such as Claude Code ask for permission before running commands or editing files unless the user allows them in advance.

### 8.3 Tools

Approval dashboards and review queues give human reviewers a clear interface for seeing pending actions and making a decision.

### 8.4 When to use each

Use human in the loop for any action with real consequences if the agent gets it wrong. Skip it for low-stakes easily reversible actions where a pause would only add friction.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches mistakes an automated decision would have let through especially for high-stakes actions.
- Builds trust in a system since people can see and control what an agent does before it acts.
- Provides a natural point to collect feedback that can later improve the automated decision itself.

### 9.2 Drawbacks

- Adds latency since the workflow must wait for a human who may not respond quickly.
- Does not scale purely with compute since a person's available time becomes the real bottleneck.
- Requires building and maintaining a reliable pause and resume mechanism that adds engineering complexity.

### 9.3 Trade-offs

Human in the loop trades speed and full automation for safety and trust a good trade for any action where the cost of an automated mistake is high.

### 9.4 Common mistakes

- Requiring approval for far too many low-stakes actions burning out reviewers and slowing the whole system down.
- Not persisting the paused state durably losing a pending action if the process restarts.
- Giving reviewers too little context to make a confident correct decision.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reserves human checkpoints for genuinely high-stakes actions and keeps the review interface fast and well contextualized so reviewers are not the bottleneck they do not need to be.

### 10.2 Optimization techniques

Narrow the approval threshold over time as an automated decision proves reliable reducing how many cases genuinely need a human checkpoint.

### 10.3 Performance recommendations

Track how long approvals typically take and design the workflow to handle that wait gracefully rather than blocking other work while it waits.

---

## 11. Real Company Usage

### 11.1 GitHub

GitHub requires a human reviewer's approval before a pull request can merge into a protected branch.

### 11.2 OpenAI

ChatGPT agent asks the user to confirm before consequential actions such as completing a purchase or sending an email and hands control back to the user for steps like logging in or entering payment details.

### 11.3 Waymo

Waymo vehicles can ask a remote fleet response team for help in unusual situations such as a blocked road. The humans answer questions or suggest a path while the car itself stays in control of driving. This is a checkpoint for guidance rather than for approval.

### 11.4 Anthropic

Claude Code asks the user for permission before it runs shell commands or edits files by default. Users can allow specific commands in advance which is the threshold idea from this lesson: routine safe actions skip the checkpoint and everything else waits for a human.

### 11.5 Grammarly

Grammarly suggests edits but leaves the final accept or reject decision to the human writer.

### 11.6 GitHub Copilot coding agent

Pull requests opened by the GitHub Copilot coding agent must be reviewed by a human before they merge and GitHub Actions workflows on those pull requests need a human to approve them before they run.

### 11.7 Production architecture

A typical production human in the loop system pauses an agent's proposed action in durable storage notifies a reviewer through a queue or dashboard and resumes execution once a decision is recorded.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a content moderation assistant that flags questionable posts automatically but requires a human decision before anything gets removed.

### 12.2 Step-by-step implementation

1. Write an agent step that scores incoming posts for policy risk.
2. Define a threshold above which a post requires human review instead of an automatic decision.
3. Build a pause mechanism that stores the flagged post and waits for a reviewer.
4. Build a simple interface or function for a human to approve reject or edit the flagged decision.
5. Resume the workflow with the human's decision and log the outcome.

### 12.3 Production-ready approach

A production-ready version adds a timeout with automatic escalation for unanswered reviews durable storage for pending decisions and full audit logging of every human decision made.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is losing a paused action entirely because its state was only kept in memory and the process restarted before a human responded.

### 13.2 Debugging techniques

Trace a stuck workflow by checking whether it is genuinely waiting on a pending approval and whether that approval request actually reached a reviewer.

### 13.3 Monitoring

Monitor how long actions sit pending and alert when the queue of unreviewed actions grows faster than reviewers can clear it.

### 13.4 Logging

Log every proposed action every human decision and the exact timestamp of each creating a full audit trail for consequential actions.

### 13.5 Security

Restrict who can act as an approver and verify that an approval actually came from an authorized reviewer not from the same system proposing the action.

### 13.6 Cost optimization

Reserve human review for cases that genuinely need it since reviewer time is the most expensive resource in this pattern.

---

## 14. Summary

### 14.1 Key takeaways

- Human in the loop pauses a workflow before a consequential action and waits for a person's decision.
- It exists to catch mistakes an automated decision alone would miss especially for high-stakes actions.
- It trades speed and full automation for safety and trust.

### 14.2 Important points to remember

- Persist paused state durably since human review can take a long time.
- Reserve approval checkpoints for genuinely high-stakes actions.
- The next lesson covers event-driven workflow often what delivers a human's decision back into a paused agent.

### 14.3 Quick revision

Human in the loop pauses a workflow before a consequential action waits for a person to approve reject or edit it and resumes based on that decision trading speed for safety on the actions that need it most. The next lesson covers event-driven workflow showing how a system can react to events like that human decision arriving.

![This lesson Human in the Loop leading into the next lesson Event Driven Workflow](../images/human-in-the-loop/1785915454120-507617390.png)

*With a human decision now able to pause and resume a workflow the next lesson looks at reacting to events like that decision arriving.*

