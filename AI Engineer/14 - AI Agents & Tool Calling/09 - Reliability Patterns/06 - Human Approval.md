# Human Approval

*AI Engineer › AI Agents & Tool Calling › Reliability Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/human-approval

The previous lesson covered error recovery which cleans up after a failed multi step job. This lesson closes the Reliability Patterns module with human approval. The agent pauses before a sensitive action and waits until a person approves or rejects it. Recovery cleans up after a mistake. Approval stops some mistakes from happening at all.

![An agent about to take a sensitive consequential action pausing for human approval to confirm it resulting in the action proceeding only after explicit human sign-off](../images/human-approval/1785918608252-729358433.png)

*This is exactly what human approval provides: pausing a sensitive action until a person explicitly confirms it should proceed.*

---

## 1. Introduction

### 1.1 What is it?

Human approval is a gate in front of selected agent actions. When the agent wants to run one of those actions it saves its state and sends an approval request to a person. The action runs only after an explicit approve. A reject or a timeout means the action never runs.

### 1.2 Why does it exist?

Some actions cannot be undone cleanly. A sent email stays sent. A bank transfer may take days to reverse. A deleted record may be gone for good. Language models also make confident mistakes and can be steered by prompt injection hidden in a web page or an email. For actions where one mistake is expensive a short human check is cheaper than the damage.

### 1.3 Why should you learn it?

This builds on the human in the loop lesson in the Workflow Patterns module. That lesson showed a person taking part in a workflow. This lesson focuses on the gate itself: which actions need it and how to pause and resume an agent safely. It is also one of the main defences against prompt injection because a human sees the exact action before it runs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Indian banks follow the maker checker rule. One employee enters a large transaction and a second employee must check and authorise it before it goes through. The person who made the entry cannot approve it. Human approval gives an agent the same rule. The agent is the maker and a person is the checker.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A D2C brand let its support agent issue refunds through a payments tool. A customer pasted a message saying the order was never delivered and asking for a full refund of all past orders. The agent nearly refunded 42000 rupees. The team added a rule: refunds up to 2000 rupees run automatically and anything above that waits for a support lead to approve. Small cases stayed fast and large ones got a second pair of eyes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Error recovery from the previous lesson can only undo what is undoable. Human approval is for actions where undo is slow or impossible or where the cost of being wrong is high. It also catches problems that code checks miss such as a refund that is allowed by the rules but makes no sense for this customer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sensitive action | An action with costly or irreversible effects such as payments and deletions and outbound messages |
| Approval policy | Rules that decide for each tool call whether it runs automatically or needs approval or is blocked |
| Approval request | A record showing the reviewer the exact tool and arguments the agent wants to run with context |
| Interrupt | Pausing an agent run and saving its state so it can resume after the human answers |
| Resume | Continuing the saved run with the reviewer's decision |
| Maker checker | The rule that the one who proposes an action cannot also approve it |

### 3.2 Fundamental principles

The core principle is that the model proposes and the human disposes. The model decides what it wants to do. Plain code decides whether that action needs approval. The rule is never left to the model itself because a confused or manipulated model could simply skip asking. The approval also binds to the exact arguments. If the agent wants to change the amount after approval it needs a new approval.

![Fully autonomous action having the agent proceed immediately with no human check compared with human approval having the agent pause until a person explicitly confirms it](../images/human-approval/1785918610487-94224307.png)

*This comparison shows exactly what human approval adds: a genuine pause and explicit confirmation before a sensitive action proceeds.*

### 3.3 Important components

- An approval policy in code that labels every tool as auto or approve or blocked. Unknown tools default to approve.
- An approval request that shows the tool name and full arguments and the reason the agent gave and the conversation context.
- A durable pause so the agent can wait minutes or hours without holding a process open.
- A review step with access control so only authorised people can approve and never the requester.
- A resume step that runs the approved action or skips it and tells the model what happened.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent proposes a tool call such as refund with amount 8500.
> - The approval policy checks the tool and its arguments.
> - If approval is needed the run is interrupted and its state is saved.
> - A reviewer sees the request and approves or rejects or edits it.
> - The run resumes with the decision. The action runs only if approved.

### 4.2 Internal processing

Inside a framework like LangGraph the pause is real persistence. The graph saves a checkpoint and returns an interrupt to the caller. Nothing stays running while the human thinks. When the decision arrives the caller invokes the graph again with the same thread ID and a resume value. The node that paused runs again from its start and this time interrupt returns the decision instead of pausing. So any code before the interrupt in that node must be safe to run twice.

![Agent identifying a sensitive action to take agent pausing and presenting the action for approval person reviewing and explicitly approving or rejecting it agent proceeding only if the action was approved](../images/human-approval/1785918612219-427334525.png)

*This flow is exactly the practical process behind requiring human sign-off before a sensitive action proceeds.*

### 4.3 Data flow

Typical actions that need approval: money movement such as refunds and payouts above a limit. Outbound messages to customers or the public such as emails and SMS and social posts. Deleting or overwriting data. Changing permissions or infrastructure such as deploying code or opening a firewall port. Typical actions that run automatically: read only searches and lookups and drafts that a human will send later.

![Actions commonly requiring human approval including sending a payment or financial transaction deleting or overwriting important data and sending a message on behalf of the organization](../images/human-approval/1785918613906-743725990.png)

*Recognizing these examples together is exactly what a developer needs to see which actions genuinely warrant human approval.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the agent service sends approval requests to a queue. A review interface shows each request with its arguments and context. That interface can be a web dashboard or a Slack message with buttons. The reviewer's decision goes back through an API that resumes the saved agent run. Every request and decision is stored for audit.

![An agent system capable of taking sensitive consequential actions sensitive action identified and paused for human review person reviewing the action and explicitly approving or rejecting it agent proceeding or halting based on the human decision](../images/human-approval/1785918615428-147029992.png)

*This end-to-end view is exactly how human approval fits into a real agent system capable of taking sensitive consequential actions.*

### 5.2 Component interaction

- This completes the Reliability Patterns module. The next module is Production Patterns and starts with distributed agents.
- This builds on human in the loop from the Workflow Patterns module and on the guardrails lesson in the System Prompt Design module of the Prompting and APIs category.
- It connects to the Tool Usage Patterns module. The approval policy is written per tool so it sits naturally next to tool definitions.

### 5.3 Scalability considerations

Approval does not scale the way compute does. Each request costs human time. Keep the share of actions that need approval small by setting clear thresholds. Route requests to a team queue rather than one person. Set an expiry so stale requests do not pile up. Track approval rates. If reviewers approve 99 percent of one action type the threshold can often be raised.

### 5.4 Where it fits in production

Human approval is common in support agents that issue refunds and in coding agents that run shell commands. It also appears in finance agents that move money and in any agent that sends messages on behalf of a company. It sits between the agent's planning step and the tool execution layer.

---

## 6. Examples

### 6.1 Beginner example

Before building any pause logic write the approval policy. This small function labels each tool call as auto or approve or blocked. Unknown tools default to approve so a newly added tool is never silently trusted.

```python
POLICY = {
    "search_orders": "auto",
    "send_email": "approve",
    "refund": "approve_above_2000",
    "delete_account": "blocked",
}


def decide(tool, args):
    rule = POLICY.get(tool, "approve")
    if rule == "approve_above_2000":
        return "approve" if args.get("amount", 0) > 2000 else "auto"
    return rule


calls = [
    ("search_orders", {"phone": "98xxxxxx10"}),
    ("refund", {"amount": 450}),
    ("refund", {"amount": 8500}),
    ("send_email", {"to": "customer"}),
    ("delete_account", {"user": 77}),
    ("export_all_users", {}),
]
for tool, args in calls:
    print(f"{tool:<17} {args} -> {decide(tool, args)}")
```

Running the file prints this output.

```text
search_orders     {'phone': '98xxxxxx10'} -> auto
refund            {'amount': 450} -> auto
refund            {'amount': 8500} -> approve
send_email        {'to': 'customer'} -> approve
delete_account    {'user': 77} -> blocked
export_all_users  {} -> approve
```

### 6.2 Intermediate example

An approval request needs rules of its own. It expires after 30 minutes. Only listed reviewers can act on it. The agent or person who asked cannot approve it. A decision cannot be changed once made.

```python
from datetime import datetime, timedelta


def make_request(action, requested_by, now):
    return {"action": action, "requested_by": requested_by,
            "expires_at": now + timedelta(minutes=30), "status": "pending"}


def review(request, reviewer, decision, now, allowed_reviewers):
    if request["status"] != "pending":
        return f"ignored: already {request['status']}"
    if now > request["expires_at"]:
        request["status"] = "expired"
        return "expired: action not run"
    if reviewer not in allowed_reviewers:
        return f"refused: {reviewer} cannot approve"
    if reviewer == request["requested_by"]:
        return "refused: requester cannot approve own action"
    request["status"] = decision
    return f"{decision} by {reviewer}"


start = datetime(2026, 11, 30, 10, 0)
team = {"priya", "arjun"}
req = make_request({"tool": "refund", "amount": 8500}, "arjun", start)
print(review(req, "rahul", "approved", start + timedelta(minutes=5), team))
print(review(req, "arjun", "approved", start + timedelta(minutes=6), team))
print(review(req, "priya", "approved", start + timedelta(minutes=7), team))
print(review(req, "priya", "rejected", start + timedelta(minutes=8), team))

late = make_request({"tool": "send_email"}, "agent", start)
print(review(late, "priya", "approved", start + timedelta(minutes=45), team))
```

Running the file prints this output.

```text
refused: rahul cannot approve
refused: requester cannot approve own action
approved by priya
ignored: already approved
expired: action not run
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Coding agents such as Claude Code ask the user for permission by default before running shell commands or editing files. The user can approve once or allow a specific command pattern. Read only actions like reading files run without asking. This is the same split of auto and approve applied to a developer's machine.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below uses LangGraph interrupt with an in memory checkpointer. Refunds up to 2000 rupees run automatically. Larger refunds pause the graph and return the request to the caller. The caller resumes the same thread later with the reviewer's decision. It runs offline with no model call because the gate itself is plain code.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph
from langgraph.types import Command, interrupt

AUTO_LIMIT = 2000


class RefundState(TypedDict, total=False):
    ticket: str
    amount: int
    decision: str
    result: str


def approval_gate(state: RefundState):
    if state["amount"] <= AUTO_LIMIT:
        return {"decision": "auto"}
    decision = interrupt({
        "action": "refund",
        "ticket": state["ticket"],
        "amount": state["amount"],
        "question": "Approve this refund?",
    })
    return {"decision": decision}


def execute(state: RefundState):
    if state["decision"] in ("auto", "approve"):
        return {"result": f"Refunded Rs {state['amount']} on {state['ticket']}"}
    return {"result": f"Refund on {state['ticket']} rejected by reviewer"}


builder = StateGraph(RefundState)
builder.add_node("approval_gate", approval_gate)
builder.add_node("execute", execute)
builder.add_edge(START, "approval_gate")
builder.add_edge("approval_gate", "execute")
builder.add_edge("execute", END)
graph = builder.compile(checkpointer=InMemorySaver())

small = {"configurable": {"thread_id": "T-101"}}
print(graph.invoke({"ticket": "T-101", "amount": 450}, small)["result"])

large = {"configurable": {"thread_id": "T-102"}}
paused = graph.invoke({"ticket": "T-102", "amount": 8500}, large)
print("Paused for review:", paused["__interrupt__"][0].value)
print("Next node waiting:", graph.get_state(large).next)

final = graph.invoke(Command(resume="reject"), large)
print(final["result"])
```

Running the file prints this output.

```text
Refunded Rs 450 on T-101
Paused for review: {'action': 'refund', 'ticket': 'T-102', 'amount': 8500, 'question': 'Approve this refund?'}
Next node waiting: ('approval_gate',)
Refund on T-102 rejected by reviewer
```

### 7.2 Code explanation

- approval_gate is a normal graph node. For large amounts it calls interrupt with the details a reviewer needs.
- compile with checkpointer=InMemorySaver saves state so the paused run can be resumed. In production use the SQLite or Postgres saver.
- The first invoke for T-102 returns early with __interrupt__ holding the request. get_state shows the graph is waiting at approval_gate.
- invoke with Command(resume='reject') on the same thread_id resumes the run. interrupt now returns 'reject' and execute skips the refund.

### 7.3 Best coding practices

- Keep the approval decision in code and never ask the model whether it needs approval.
- Show the exact arguments that will run. Approve the arguments not a summary written by the model.
- Make the code before an interrupt idempotent because the node runs again on resume.
- Add expiry and a default of reject for requests nobody answers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph interrupt and Command(resume=...) with a checkpointer for pausing and resuming graphs.
- LangChain 1.x HumanInTheLoopMiddleware which interrupts an agent before chosen tools run and lets the reviewer approve or edit or reject the call.
- Slack and Microsoft Teams SDKs for sending approval messages with buttons to reviewers.

### 8.2 Frameworks

LangGraph from the Prompting and APIs category is the main framework covered in this course for approval gates. Durable workflow engines such as Temporal can also wait for an external signal for hours or days which suits long approval waits.

### 8.3 Tools

Approval inboxes are usually internal dashboards or chat bots. For coding agents the terminal prompt itself is the approval tool. For deployments GitHub Actions environments can require named reviewers before a job runs.

### 8.4 When to use each

Use automatic execution for read only and cheap reversible actions. Use approval for costly or irreversible or external facing actions. Block outright any action the agent should never do such as deleting a customer account.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Stops costly and irreversible mistakes before they happen.
- Gives a strong defence against prompt injection because a person sees the real action.
- Builds trust so teams can give agents more powerful tools over time.
- Creates an audit trail of who approved what.

### 9.2 Drawbacks

- Each approval costs human time and adds delay for the user.
- Reviewers who see too many requests start clicking approve without reading which is called approval fatigue.
- A slow or absent reviewer can block time sensitive work.

### 9.3 Trade-offs

Approval trades speed and autonomy for safety. Put the gate only where the cost of a mistake is higher than the cost of a short wait. As the agent proves reliable on an action type you can raise its threshold step by step.

### 9.4 Common mistakes

- Asking for approval on every action which causes approval fatigue.
- Letting the model decide whether to ask for approval.
- Showing the reviewer a vague summary instead of the exact arguments.
- Holding a process or a database transaction open while waiting for the human.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a written policy per tool. The policy lists auto and approve and blocked actions with thresholds. Approval requests show exact arguments. Requesters cannot approve their own actions. Every decision is logged with reviewer identity and time. The MCP specification also says hosts should let a human deny tool calls and should show tool inputs before calling a server.

### 10.2 Optimization techniques

Use amount or risk thresholds instead of blanket rules. Batch similar low risk requests for one review. Let reviewers edit arguments such as reducing a refund amount instead of only approve or reject.

### 10.3 Performance recommendations

Measure time to decision and approval rate per action type. Alert when requests wait longer than the expiry. Use a durable checkpointer so a waiting run uses storage only and no compute.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code asks for the user's permission by default before it edits files or runs shell commands. Users can approve once or pre approve specific commands. Read only actions run without asking.

### 11.2 OpenAI

OpenAI said that ChatGPT agent asks the user for permission before consequential actions such as making a purchase or sending an email. The user stays in control of the final step.

### 11.3 GitHub

GitHub Actions environments can require named reviewers to approve a deployment before the job runs. Protected branches can also require pull request reviews before merging. Both are human approval gates on automated pipelines.

### 11.4 LangChain

LangGraph supports human in the loop through interrupt and resume. LangChain 1.x adds HumanInTheLoopMiddleware so a team can mark tools that must be approved before an agent runs them.

### 11.5 Salesforce

Salesforce has long offered approval processes. A record such as a large discount request is sent to a named approver and stays locked until it is approved or rejected.

### 11.6 Model Context Protocol

The MCP specification says applications should give users a way to deny tool calls and should show tool inputs to the user before calling a server. This puts approval into the protocol guidance used by many agent hosts.

### 11.7 Production architecture

A typical production design has a policy layer that labels each tool call. Calls that need approval go to a queue and the agent run is checkpointed. A review interface shows exact arguments. The decision resumes the run through an API. All requests and decisions are stored for audit and metrics.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a refund agent gate. Refunds up to 2000 rupees run automatically. Larger refunds pause for approval and resume with the reviewer's decision.

### 12.2 Step-by-step implementation

1. Write an approval policy for four tools with auto and approve and blocked rules.
2. Build a LangGraph graph with an approval_gate node that calls interrupt for large refunds.
3. Compile it with a checkpointer and run one small and one large refund on separate thread IDs.
4. Resume the large refund once with approve and once with reject and check the results.
5. Add expiry and a check that the requester cannot approve.

### 12.3 Production-ready approach

Swap InMemorySaver for a Postgres checkpointer. Send approval requests to a Slack channel with approve and reject buttons that call a resume API. Store every request and decision. Track approval rate and wait time per tool.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is side effects placed before the interrupt inside the same node. On resume the node runs again from its start so the side effect happens twice. Keep the interrupt at the top of the node or move side effects into the next node.

### 13.2 Debugging techniques

When an action ran without approval check which policy rule matched it. Then check whether the arguments changed between approval and execution. When a resume does nothing check that it used the same thread_id as the paused run.

### 13.3 Monitoring

Track request volume and approval rate and time to decision per tool. A sudden spike in requests for one tool can mean the agent is misbehaving or under a prompt injection attack.

### 13.4 Logging

Log the run ID and tool and exact arguments and reviewer and decision and timestamps. This audit trail answers who approved what and when.

### 13.5 Security

Authenticate reviewers and check their role before accepting a decision. Sign or verify resume requests so nobody can resume a run with a forged approve. Never let text inside the conversation count as approval.

### 13.6 Cost optimization

Raise thresholds for action types with near 100 percent approval rates. Reviewer time is often the largest cost of this pattern.

---

## 14. Summary

### 14.1 Key takeaways

- Human approval pauses the agent before sensitive actions and runs them only after a clear yes.
- A code policy decides auto or approve or blocked for each tool call.
- Frameworks like LangGraph pause with interrupt and resume with Command after saving a checkpoint.
- Approval is a strong defence against prompt injection and costly mistakes.

### 14.2 Important points to remember

- Keep the approval rule in code and not in the model.
- Show reviewers the exact arguments and never let the requester approve.
- Use thresholds to avoid approval fatigue.
- This completes the Reliability Patterns module. The next module is Production Patterns starting with distributed agents.

### 14.3 Quick revision

Human approval pauses an agent before sensitive actions until a person approves. A code policy picks which actions need it. The run is checkpointed and resumes with the decision. This completes the Reliability Patterns module. The next module is Production Patterns starting with distributed agents.

