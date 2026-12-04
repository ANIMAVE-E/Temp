# Human in the Loop Workflows in MCP

*AI Engineer › MCP › Advanced MCP Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/human-in-the-loop-workflows

The previous lesson covered agent to agent communication letting agents talk directly to each other. This lesson covers human in the loop workflows the practice of pausing an agent before a sensitive action so a person can review and approve it.

![An agent pausing before a sensitive action so a human can approve or reject it](../images/human-in-the-loop-workflows/1785832218116-76155996.png)

*This is exactly what human in the loop means: the agent stops at a meaningful decision point and waits for a person to weigh in before proceeding.*

---

## 1. Introduction

### 1.1 What is it?

A human in the loop workflow is one where an AI agent stops before a sensitive action and waits for a person to approve or reject or edit it. Routine actions still run on their own. In MCP this shows up in three places. The host can ask the user before running a tool call. A server can ask the user mid tool through elicitation. And the application can park a risky action in a review queue and resume later.

### 1.2 Why does it exist?

Models make confident mistakes and they can be steered by text hidden in documents or tool results. One wrong send_payment or delete_customer call can cost real money and cannot be undone. The MCP specification itself says there should always be a human in the loop with the ability to deny tool invocations.

### 1.3 Why should you learn it?

The skill is not asking for approval everywhere. Approving fifty prompts a day trains people to click yes without reading. The skill is choosing which actions need a person and showing that person enough context to decide well.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A junior employee can handle routine tasks independently but checks with a manager before making a large purchase or sending an important external email. Human in the loop gives an AI agent this same kind of judgment-based escalation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An agent that can autonomously delete records or send payments could cause serious harm from a single mistake human in the loop solves this by requiring explicit approval before such sensitive actions proceed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Agent to agent communication and permission management covered earlier let agents and tools act with real capability human in the loop is the safety layer ensuring the most consequential actions still get human review.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Approval gate | A point where an agent must wait for human approval before continuing |
| Approval queue | A holding area for actions awaiting review when the reviewer is not online right now |
| Risk tier | A classification of how sensitive an action is which decides if approval is required |
| Tool annotations | Hints such as readOnlyHint and destructiveHint and idempotentHint that a server attaches to a tool |
| Elicitation | An MCP feature where a server asks the user for input or confirmation through the client during a tool call |
| Accept decline cancel | The three possible answers to an elicitation request |

### 3.2 Fundamental principles

Autonomy and oversight are a dial and not a switch. Reads run freely. Reversible writes may run with a notification. Irreversible or costly actions need explicit approval. Tool annotations help a host place a tool on this dial. They are only hints though and a host should not trust them from a server it does not trust.

![A fully autonomous agent with no human check compared with a human in the loop agent requiring approval](../images/human-in-the-loop-workflows/1785832221220-865526266.png)

*This comparison is exactly why human in the loop matters: it introduces a deliberate pause exactly where a mistake would be most costly.*

### 3.3 Important components

- Approval gates covered in this lesson as the points where an agent pauses for review.
- The approval queue covered here as where pending actions wait for a human decision.
- Risk tiers covered here as what determines which actions actually need approval.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent reaches a decision point classified as sensitive.
> - It pauses and places the action into an approval queue.
> - A human reviewer examines the proposed action.
> - The agent proceeds only if the human approves it and stops otherwise.

### 4.2 Internal processing

The model proposes a tool call. The host checks its risk tier from annotations and its own policy. Low risk calls run. High risk calls show the user the tool name and the exact arguments. Inside a tool the server can also call elicitation to ask a focused question such as approve this payment of Rs 48000. The tool continues only when the answer is accept with approve set to true.

![An agent reaching a sensitive decision point pausing to request approval and proceeding only if approved](../images/human-in-the-loop-workflows/1785832223097-704308567.png)

*This flow is exactly the standard human in the loop pattern inserting a deliberate checkpoint before an agent takes a consequential action.*

### 4.3 Data flow

Unknown actions should default to the high risk tier. A tool that nobody has classified yet is exactly the one most likely to surprise you. Thresholds can also raise the tier such as an email to more than one hundred people.

![A low-risk action letting the agent proceed autonomously compared with a high-risk action requiring human approval first](../images/human-in-the-loop-workflows/1785832225047-871014919.png)

*This is exactly what makes human in the loop practical: not every action needs review only the ones classified as genuinely sensitive.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When no reviewer is available right now the agent stores the pending action with its arguments in a queue and stops. A reviewer approves or rejects it later and the workflow resumes from saved state. LangGraph does this with interrupt and a checkpointer. Every decision and the reviewer's name go to the audit log.

![An agent detecting a sensitive action placing it in an approval queue and a human reviewer approving or rejecting it](../images/human-in-the-loop-workflows/1785832226930-116613682.png)

*This end-to-end view is exactly how human in the loop workflows fit within the broader advanced MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next module covers MCP for AI agents starting with tool calling with MCP.
- This connects directly to permission-management and sandboxing covered in an earlier module as complementary layers of safety alongside human review.
- It also connects to auditing covered earlier since every approval decision should itself be recorded for later review.

### 5.3 Scalability considerations

As usage grows route each request to the right reviewer group and set a deadline after which the request expires as rejected. Never let a timeout turn into an automatic approval.

### 5.4 Where it fits in production

Production AI agents apply human in the loop approval specifically to high-risk actions letting routine low-risk work proceed autonomously.

---

## 6. Examples

### 6.1 Beginner example

An agent asks for explicit confirmation before deleting a file. The confirm function is passed in so the example can use scripted answers. In a terminal you would pass input instead.

```python
def delete_file(path, confirm):
    answer = confirm(f"Delete {path}? This cannot be undone. Type yes to continue")
    if answer.strip().lower() != "yes":
        return f"kept {path}"
    return f"deleted {path}"


scripted_answers = iter(["no", "yes"])
fake_prompt = lambda message: (print(message), next(scripted_answers))[1]

print(delete_file("invoices_2025.csv", fake_prompt))
print(delete_file("tmp_export.csv", fake_prompt))
```

Output:

```text
Delete invoices_2025.csv? This cannot be undone. Type yes to continue
kept invoices_2025.csv
Delete tmp_export.csv? This cannot be undone. Type yes to continue
deleted tmp_export.csv
```

### 6.2 Intermediate example

An agent classifies actions into risk tiers and sends only high risk ones to a review queue. Unknown actions default to high and a medium action becomes high when it reaches too many people.

```python
RISK_RULES = [
    ("read_", "low"),
    ("send_email", "medium"),
    ("delete_", "high"),
    ("transfer_", "high"),
]


def risk_tier(action, recipients=0):
    tier = next((t for prefix, t in RISK_RULES if action.startswith(prefix)), "high")
    if tier == "medium" and recipients > 100:
        tier = "high"
    return tier


queue = []


def route(action, **details):
    tier = risk_tier(action, details.get("recipients", 0))
    if tier == "high":
        queue.append((action, details))
        return f"{action}: {tier} risk, queued for review"
    return f"{action}: {tier} risk, runs now"


print(route("read_orders"))
print(route("send_email", recipients=20))
print(route("send_email", recipients=500))
print(route("delete_customer", id=42))
print(route("export_everything"))
print("review queue:", [a for a, _ in queue])
```

Output:

```text
read_orders: low risk, runs now
send_email: medium risk, runs now
send_email: high risk, queued for review
delete_customer: high risk, queued for review
export_everything: high risk, queued for review
review queue: ['send_email', 'delete_customer', 'export_everything']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production financial AI agent can autonomously answer questions and generate reports but any action that moves money requires explicit human approval through a dedicated review queue before it executes.

---

## 7. Code Implementation

### 7.1 Complete implementation

The server below uses the MCP Python SDK 2.x. It marks tools with annotations and uses elicitation inside send_payment to ask a reviewer before large payments. The client supplies an elicitation_callback that plays the reviewer so the example runs without a person. The in memory connection needs mode="legacy" here because elicitation is a request from the server to the client and the classic session handshake provides that back channel.

```python
import asyncio

from pydantic import BaseModel

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer
from mcp.types import ElicitResult, ToolAnnotations

app = MCPServer("payments")
AUDIT = []


class Approval(BaseModel):
    approve: bool
    reviewer: str


@app.tool(annotations=ToolAnnotations(readOnlyHint=True))
def get_balance(account: str) -> str:
    """Return the balance of an account."""
    return f"{account}: Rs 2,40,000"


@app.tool(annotations=ToolAnnotations(destructiveHint=True, idempotentHint=False))
async def send_payment(to: str, amount_rupees: int, ctx: Context) -> str:
    """Send money to a vendor after a human approves it."""
    if amount_rupees <= 5000:
        AUDIT.append(f"auto approved Rs {amount_rupees} to {to}")
        return f"sent Rs {amount_rupees} to {to}"
    answer = await ctx.elicit(f"Approve payment of Rs {amount_rupees} to {to}?", schema=Approval)
    if answer.action != "accept":
        outcome = "declined" if answer.action == "decline" else "cancelled"
        AUDIT.append(f"{outcome} Rs {amount_rupees} to {to}")
        return f"payment {outcome} by the user"
    decision = "approved" if answer.data.approve else "rejected"
    AUDIT.append(f"{decision} by {answer.data.reviewer}: Rs {amount_rupees} to {to}")
    if not answer.data.approve:
        return "payment rejected by reviewer"
    return f"sent Rs {amount_rupees} to {to}"


async def reviewer(context, params):
    print("  reviewer sees:", params.message)
    if "Rs 900000" in params.message:
        return ElicitResult(action="decline")
    approve = "Sharma Traders" in params.message
    return ElicitResult(action="accept", content={"approve": approve, "reviewer": "priya"})


async def main():
    async with Client(app, mode="legacy", elicitation_callback=reviewer) as client:
        tools = await client.list_tools()
        for tool in tools.tools:
            print(f"{tool.name}: destructive={tool.annotations.destructive_hint} read_only={tool.annotations.read_only_hint}")
        calls = [
            ("get_balance", {"account": "current-01"}),
            ("send_payment", {"to": "Chai Point", "amount_rupees": 450}),
            ("send_payment", {"to": "Sharma Traders", "amount_rupees": 48000}),
            ("send_payment", {"to": "Unknown Vendor", "amount_rupees": 75000}),
            ("send_payment", {"to": "Sharma Traders", "amount_rupees": 900000}),
        ]
        for name, args in calls:
            result = await client.call_tool(name, args)
            print(f"{name} -> {result.content[0].text}")
    print("audit:", AUDIT)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
get_balance: destructive=None read_only=True
send_payment: destructive=True read_only=None
get_balance -> current-01: Rs 2,40,000
send_payment -> sent Rs 450 to Chai Point
  reviewer sees: Approve payment of Rs 48000 to Sharma Traders?
send_payment -> sent Rs 48000 to Sharma Traders
  reviewer sees: Approve payment of Rs 75000 to Unknown Vendor?
send_payment -> payment rejected by reviewer
  reviewer sees: Approve payment of Rs 900000 to Sharma Traders?
send_payment -> payment declined by the user
audit: ['auto approved Rs 450 to Chai Point', 'approved by priya: Rs 48000 to Sharma Traders', 'rejected by priya: Rs 75000 to Unknown Vendor', 'declined Rs 900000 to Sharma Traders']
```

### 7.2 Code explanation

- ToolAnnotations marks get_balance as read only and send_payment as destructive so a host can decide how carefully to confirm each one.
- Payments up to Rs 5000 run without review which keeps small routine work fast.
- ctx.elicit sends the question with the Approval schema. The answer is accept with data or decline or cancel and the tool handles all three.
- reviewer stands in for the person. It approves a known vendor and rejects an unknown one and declines a huge amount.
- Every decision is added to AUDIT with the reviewer's name including rejections and declines.

### 7.3 Best coding practices

- Classify actions into risk tiers explicitly and default unknown actions to the highest tier.
- Show the reviewer the exact arguments that will run and not a summary written by the model.
- Handle accept and decline and cancel separately and never treat a timeout as approval.
- Record every decision with who made it and when.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP elicitation through the SDKs for confirmations inside a tool call.
- LangGraph interrupt with a checkpointer for pausing a workflow and resuming it after a review that may take hours.
- Slack or Microsoft Teams approval messages for sending review requests to the right people.

### 8.2 Frameworks

Workflow engines such as Temporal can wait days for a human signal without holding a server process open which suits approvals that need several sign offs.

### 8.3 Tools

Notification tools alert human reviewers promptly when an action is waiting for their approval.

### 8.4 When to use each

Use the host's built in tool confirmation for a personal assistant. Use elicitation when the server knows a specific action needs a specific answer. Use a queue with saved workflow state when reviewers are other people who answer later.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Human in the loop prevents a single agent mistake from causing serious irreversible harm.
- It builds trust in an agent system by keeping people involved in its most consequential decisions.

### 9.2 Drawbacks

- Approval steps add latency slowing down otherwise fast agent workflows.
- Requiring approval for too many actions can overwhelm reviewers and slow the whole system down.

### 9.3 Trade-offs

Human in the loop workflows trade some speed and autonomy for meaningfully reduced risk on sensitive actions.

### 9.4 Common mistakes

- Requiring approval for every single action causing reviewer fatigue and slow agent performance.
- Not requiring approval for a genuinely high-risk action defeating the purpose of the safety layer.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice classifies actions by risk tier reserving human approval specifically for genuinely high-risk actions.

### 10.2 Optimization techniques

Batch similar low-urgency approval requests together reducing the reviewing burden on a human.

### 10.3 Performance recommendations

Notify reviewers promptly and clearly minimizing the time an agent spends waiting on an approval decision.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini CLI asks the user to confirm before it runs shell commands or changes files unless the user explicitly turns on automatic approval.

### 11.2 OpenAI

In the OpenAI Responses API the remote MCP tool has a require_approval setting. When approval is required the API returns an approval request item and waits for the application to send the user's decision.

### 11.3 Anthropic

Claude Code asks for permission before editing files or running commands and lets users set allow and deny rules per tool so routine actions stop prompting while risky ones still do.

### 11.4 LangChain

LangGraph provides an interrupt function that pauses a graph and saves its state. The application resumes it with the human's answer which is how many teams build approval steps into agents.

### 11.5 Amazon

Amazon Bedrock Agents can be set to ask the user for confirmation before calling an action group function and can return control to the application so it handles the step itself.

### 11.6 Microsoft

GitHub Copilot agent mode in VS Code asks the user to confirm before running an MCP tool and lets them allow a tool for the session or always.

### 11.7 Production architecture

A typical production system classifies actions by risk routes high-risk ones through a human approval queue and logs every decision for audit.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small action router that requires human approval for high-risk actions and lets low-risk ones proceed directly.

### 12.2 Step-by-step implementation

1. Define a set of high-risk actions requiring approval.
2. Implement a simple approval function simulating human review.
3. Implement an action router checking risk before proceeding.
4. Test both a low-risk action proceeding directly and a high-risk one requiring approval.

### 12.3 Production-ready approach

A production-ready approach uses a real approval queue with reviewer notifications records every decision for audit and tunes risk tiers based on real-world impact.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is misclassifying a genuinely high-risk action as low-risk letting it bypass human approval entirely.

### 13.2 Debugging techniques

When investigating an action that should have required approval but did not check its risk classification directly.

### 13.3 Monitoring

Track approval queue backlog and reviewer response time since a growing backlog can stall agent workflows.

### 13.4 Logging

Log every approval request and its outcome including who reviewed it and when.

### 13.5 Security

Ensure only authorised reviewers can approve sensitive actions. Show the exact arguments because a prompt injected agent may describe a harmful action in harmless words. Never ask for passwords or card numbers through a form elicitation. Newer MCP versions add a URL mode for sensitive input that opens a trusted page instead.

### 13.6 Cost optimization

Keep the set of actions requiring approval tightly scoped to genuinely high-risk ones avoiding unnecessary reviewer overhead.

---

## 14. Summary

### 14.1 Key takeaways

- Human in the loop workflows pause an agent before sensitive actions for human review.
- Classifying actions by risk tier keeps approval requirements proportional to actual impact.
- This safety layer complements permission management sandboxing and auditing covered in earlier modules.

### 14.2 Important points to remember

- Reserve human approval for genuinely high-risk actions not every action.
- Always log approval decisions for later audit.
- The next module covers MCP for AI agents starting with tool calling with MCP.

### 14.3 Quick revision

Human in the loop workflows pause an agent at genuinely high-risk decision points requiring explicit human approval before proceeding. This closes out advanced MCP concepts and the next module covers MCP for AI agents starting with tool calling with MCP.

