# Agent Workflows in MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/agent-workflows

The previous lesson covered agent planning where the model writes a fresh plan for each goal. Many business tasks do not need a fresh plan. A support ticket or an invoice goes through the same steps every time. This lesson covers agent workflows: sequences of MCP tool calls and model calls that are fixed in code with branches and parallel steps and approval gates where the business needs them.

![A trigger starting a fixed workflow that runs through step one step two and step three in order](../images/agent-workflows/1785832709874-654237922.png)

*This is exactly what an agent workflow is: a predictable repeatable sequence of steps triggered the same way each time rather than freshly planned from scratch.*

---

## 1. Introduction

### 1.1 What is it?

An agent workflow is a predefined path through tools and model calls. Your code decides the order of steps. The model is used inside individual steps such as classifying a ticket or drafting a reply but it does not choose what happens next. Each tool step is an ordinary MCP tools/call so the same servers serve both workflows and free planning agents.

Anthropic's widely read guide Building effective agents draws this line clearly. Workflows are systems where models and tools are orchestrated through predefined code paths. Agents are systems where the model directs its own process and tool use. Both are useful and most production systems use workflows far more than fully free agents.

### 1.2 Why does it exist?

When a task always has the same shape a fresh plan adds cost and risk for no benefit. The model might skip the policy check one time in fifty. A workflow makes that check a line of code that always runs. It is cheaper and faster and much easier to test.

### 1.3 Why should you learn it?

Most AI features shipped in Indian product companies today are workflows: KYC document checks and ticket triage and invoice processing and lead qualification. Knowing when a workflow is enough and how to build one cleanly on MCP servers will save you from overbuilding autonomous agents that are hard to control.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A passport application in India follows a fixed path: apply online and book a slot and verify documents at the Passport Seva Kendra and police verification and printing and dispatch. The officer uses judgement inside a step such as checking a document but cannot reorder the steps. An agent workflow works the same way: model judgement inside steps and fixed order between them.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support team gets thousands of tickets a day. A free planning agent sometimes refunds an 18,999 rupee phone without approval and sometimes forgets to look up the order. A workflow fixes the order: classify then fetch order and policy then refund only below a limit and otherwise escalate to a human. Every ticket follows the same audited path.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Agent planning in the previous lesson is the right tool for new and varied goals. Workflows are the right tool for repeated ones. Server chaining from the Advanced MCP Concepts module showed how one server's output can feed another. A workflow is where that chaining is written down as reusable business logic.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Workflow definition | The fixed steps and branches for one recurring task written in code or a workflow tool |
| Trigger | The event that starts a run such as a new ticket or a webhook or a cron schedule |
| Prompt chaining | Passing one step's output as the next step's input in a fixed order |
| Routing | A step that classifies the input and sends it down one of several branches |
| Parallelisation | Running independent steps at the same time and combining their results |
| Gate | A check such as an amount limit or human approval that must pass before a risky step |

### 3.2 Fundamental principles

A planning agent writes its own path each time. A workflow follows a path you wrote once. Use the model where judgement is needed and use code for everything that must always happen the same way.

![An ad hoc plan generated fresh each time compared with a workflow using a fixed reusable sequence of steps](../images/agent-workflows/1785832712209-316402655.png)

*This comparison is exactly why workflows matter for recurring tasks: they trade the flexibility of fresh planning for the speed and predictability of a known tested sequence.*

### 3.3 Important components

- Trigger: starts a workflow run with an input such as an order id and the ticket text.
- Steps: MCP tool calls and model calls with clear inputs and outputs.
- Branches and gates: plain if statements on step outputs such as category or amount.
- Run state: what each step returned so far which is needed for retries and audits.
- MCP prompts: a server can publish a prompt template such as triage_ticket that the user starts from the host. Many hosts show these as slash commands.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A trigger starts the run with its input.
> - A routing step classifies the input. This is often a small model call.
> - Independent lookups run in parallel through the MCP client.
> - Code checks the gates such as an amount limit.
> - The run takes the action tool or escalates to a human.
> - The run records every step result for the audit log.

### 4.2 Internal processing

Each step is an await on client.call_tool. The workflow code reads structured results and decides the next call with ordinary Python. Because the control flow is code you can unit test each branch with fixed inputs which is hard to do with a free agent.

![A trigger event starting a workflow steps running in fixed order and the workflow completing with a predictable outcome](../images/agent-workflows/1785832713876-640322129.png)

*This flow is exactly the standard agent workflow pattern giving a recurring task a reliable repeatable execution path.*

### 4.3 Data flow

A routing step turns free text into a small set of labels. Everything after it branches on those labels. A gate in the refund branch then checks the amount before the money moving tool is called.

![A condition being checked within a workflow branching to one path if true and another if false](../images/agent-workflows/1785832715665-262699090.png)

*This is exactly what lets a workflow stay fixed and predictable while still handling a small amount of real-world variation.*

The common workflow patterns from Anthropic's guide map neatly onto MCP calls.

| Pattern | What it does | MCP example |
|---|---|---|
| Prompt chaining | Fixed sequence of steps | get_invoice then add_gst then send_invoice |
| Routing | Classify then branch | classify_ticket picks refund or tracking |
| Parallelisation | Independent steps at once | get_order and search_policy together |
| Orchestrator workers | A model splits work and workers do the parts | Covered in agent orchestration later in this module |
| Evaluator optimiser | One model drafts and another reviews in a loop | Draft reply then a check tool scores it |

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trigger starts a run in the workflow engine. The engine runs each step as an MCP tool call or a model call. The servers do not know they are part of a workflow. They just answer tool calls.

![A trigger starting a workflow engine that runs three fixed steps each implemented as a tool call](../images/agent-workflows/1785832717295-993107929.png)

*This end-to-end view is exactly how agent workflows fit within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- Agent planning in the previous lesson is the flexible alternative when steps differ for each goal.
- Server chaining from the Advanced MCP Concepts module is the basic idea of passing one server's output to another.
- Prompts from the MCP Prompts module let a server ship a ready made workflow entry point.
- The next lesson covers multi-agent collaboration where several agents share one goal.

### 5.3 Scalability considerations

A few runs a minute can live in a web request. Thousands of runs a day that wait on humans or slow APIs need a durable workflow engine such as Temporal or AWS Step Functions or a queue with stored run state. The engine retries failed steps and resumes runs after a crash. The long running agents lesson later in this module goes deeper into this.

### 5.4 Where it fits in production

Workflows sit behind triggers such as a new email or a CRM event or a schedule. They call internal MCP servers for data and actions and often hand off to a planning agent only for the rare case that the workflow cannot handle.

---

## 6. Examples

### 6.1 Beginner example

The simplest workflow is a chain. This invoice workflow always fetches the invoice then adds 18 percent GST then sends it. No model chooses the order.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

billing = MCPServer("billing")


@billing.tool()
def get_invoice(invoice_id: str) -> dict[str, str | int]:
    """Fetch an invoice."""
    return {"id": invoice_id, "customer": "Sharma Traders", "amount": 10000}


@billing.tool()
def add_gst(amount: int, rate: int = 18) -> int:
    """Return the amount including GST at the given percentage."""
    return amount + amount * rate // 100


@billing.tool()
def send_invoice(customer: str, total: int) -> str:
    """Email the final invoice to the customer."""
    return f"sent Rs {total} invoice to {customer}"


async def invoice_workflow(client: Client, invoice_id: str) -> str:
    invoice = (await client.call_tool("get_invoice", {"invoice_id": invoice_id})).structured_content
    total = (await client.call_tool("add_gst", {"amount": invoice["amount"]})).structured_content["result"]
    sent = await client.call_tool("send_invoice", {"customer": invoice["customer"], "total": total})
    return sent.content[0].text


async def main():
    async with Client(billing) as client:
        print(await invoice_workflow(client, "INV-2026-041"))


asyncio.run(main())
```

```text
sent Rs 11800 invoice to Sharma Traders
```

### 6.2 Intermediate example

The section 7 ticket workflow combines routing and parallel lookups and an amount gate. In production classify_ticket would be a small model call. Here it is a keyword rule so the code runs without an API key. The server also publishes a triage_ticket MCP prompt to show how a workflow can be offered to users of a host.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Automation platforms now connect workflows and MCP directly. n8n has nodes that call tools on MCP servers and that expose a workflow as an MCP server. Microsoft Copilot Studio supports agent flows and can connect agents to MCP servers. Teams use them to build fixed processes such as lead enrichment and ticket triage where only one or two steps call a model.

---

## 7. Code Implementation

### 7.1 Complete implementation

This helpdesk workflow routes each ticket and fetches the order and policy in parallel and refunds automatically only below 2,000 rupees. Everything else is escalated to a person.

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer

logging.getLogger("mcp").setLevel(logging.WARNING)
helpdesk = MCPServer("helpdesk")

ORDERS = {
    "OD101": {"customer": "Ravi", "amount": 499, "status": "delivered"},
    "OD102": {"customer": "Meena", "amount": 18999, "status": "delivered"},
    "OD103": {"customer": "Kabir", "amount": 799, "status": "in transit"},
}


@helpdesk.tool()
def classify_ticket(text: str) -> str:
    """Return the ticket category: refund or tracking or other."""
    lowered = text.lower()
    if "refund" in lowered or "damaged" in lowered:
        return "refund"
    if "where is" in lowered or "track" in lowered:
        return "tracking"
    return "other"


@helpdesk.tool()
def get_order(order_id: str) -> dict[str, str | int]:
    """Fetch one order by id."""
    return ORDERS[order_id]


@helpdesk.tool()
def search_policy(topic: str) -> str:
    """Return the policy line for a topic."""
    return {"refund": "Damaged items are refunded within 7 days of delivery.",
            "tracking": "Orders in transit can be tracked with the courier link in the SMS."}.get(topic, "")


@helpdesk.tool()
def issue_refund(order_id: str, amount: int) -> str:
    """Refund an order to the original payment method."""
    return f"refund of Rs {amount} started for {order_id}"


@helpdesk.tool()
def escalate(order_id: str, reason: str) -> str:
    """Hand the ticket to a human agent."""
    return f"{order_id} escalated: {reason}"


@helpdesk.prompt()
def triage_ticket(ticket: str) -> str:
    """Ask the model to triage one support ticket."""
    return f"Classify this ticket and reply to the customer politely.\n\nTicket: {ticket}"


AUTO_REFUND_LIMIT = 2000


async def call(client: Client, tool: str, **args):
    result = await client.call_tool(tool, args)
    if result.is_error:
        raise RuntimeError(result.content[0].text)
    data = result.structured_content
    return data["result"] if list(data) == ["result"] else data


async def ticket_workflow(client: Client, order_id: str, text: str) -> str:
    category = await call(client, "classify_ticket", text=text)
    order, policy = await asyncio.gather(
        call(client, "get_order", order_id=order_id),
        call(client, "search_policy", topic=category),
    )
    if category == "refund":
        if order["amount"] > AUTO_REFUND_LIMIT:
            return await call(client, "escalate", order_id=order_id, reason="refund above auto limit")
        return await call(client, "issue_refund", order_id=order_id, amount=order["amount"])
    if category == "tracking":
        return f"{order_id} is {order['status']}. {policy}"
    return await call(client, "escalate", order_id=order_id, reason="unknown category")


async def main():
    tickets = [
        ("OD101", "The mixer arrived damaged, I want a refund"),
        ("OD102", "Phone screen damaged on arrival, refund please"),
        ("OD103", "Where is my parcel?"),
        ("OD101", "Can I change my delivery address?"),
    ]
    async with Client(helpdesk) as client:
        for order_id, text in tickets:
            print(await ticket_workflow(client, order_id, text))
        prompt = await client.get_prompt("triage_ticket", {"ticket": "Where is my parcel?"})
        print("prompt:", prompt.messages[0].content.text.splitlines()[0])


asyncio.run(main())
```

```text
refund of Rs 499 started for OD101
OD102 escalated: refund above auto limit
OD103 is in transit. Orders in transit can be tracked with the courier link in the SMS.
OD101 escalated: unknown category
prompt: Classify this ticket and reply to the customer politely.
```

### 7.2 Code explanation

- ticket_workflow is the workflow definition. The order of calls is written in code and is the same for every ticket.
- classify_ticket is the routing step. Its label decides the branch.
- asyncio.gather runs get_order and search_policy at the same time because neither needs the other's result.
- AUTO_REFUND_LIMIT is a gate. The 18,999 rupee refund is escalated instead of being paid automatically.
- The call helper raises if a tool returns an error and unwraps the {"result": ...} wrapper that the SDK adds for non object return types.
- triage_ticket is an MCP prompt. Hosts list prompts with prompts/list and fill them with prompts/get which the client exposes as get_prompt.
- logging.getLogger("mcp") is set to WARNING to keep the SDK's info logs out of the demo output.

### 7.3 Best coding practices

- Keep business rules such as limits in code and not in a prompt where the model might ignore them.
- Test every branch with fixed inputs including the unknown category path.
- Make action tools idempotent with a request id so a retried step does not refund twice.
- Record each step's output so a failed run can be inspected and resumed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK for tools and prompts and the client used by each step.
- asyncio for parallel steps.
- Temporal and AWS Step Functions for durable runs with retries.
- n8n and Zapier for visual workflows that can call MCP servers.

### 8.2 Frameworks

LangGraph models a workflow as a graph of nodes and edges with conditional edges for branches and can load MCP tools. The same framework also builds free agents so you can mix both in one graph. LangGraph is covered in detail later in the course.

### 8.3 Tools

Workflow engines show each run with its current step and history. Tracing tools such as Langfuse show model and tool calls inside each step.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Same steps every time and a few branches | Plain code workflow like section 7 |
| Runs that wait hours for people or must survive restarts | Durable workflow engine |
| Business users must edit the flow | Visual tool such as n8n or Copilot Studio |
| Steps differ a lot from case to case | Planning agent from the previous lesson |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Predictable behaviour that is easy to test and audit.
- Lower cost because the model is called only where judgement is needed.
- Business rules such as limits and approvals are enforced in code.

### 9.2 Drawbacks

- Cases the designer did not foresee fall into a catch all branch.
- Every new case type needs a code change.
- Many branches make the workflow hard to read.

### 9.3 Trade-offs

Workflows give up flexibility for reliability and cost. A common design is a workflow for the 90 percent of cases you understand and a fallback to a planning agent or a human for the rest.

### 9.4 Common mistakes

- Building a free agent for a task that always follows the same steps.
- Putting a hard business rule only in the prompt.
- Retrying non idempotent action steps without a request id.

---

## 10. Best Practices

### 10.1 Industry standards

Start with the simplest workflow that solves the problem and add agentic steps only when they clearly help. This is the main advice of Anthropic's Building effective agents guide and it matches what most teams find in practice.

### 10.2 Optimization techniques

Use a small fast model for routing and a larger model only for steps that write text for customers. Run independent lookups in parallel. Cache policy lookups that rarely change.

### 10.3 Performance recommendations

Set a timeout and a retry policy per step. Keep one MCP client session open for the whole run instead of reconnecting for each step.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's Building effective agents guide defines workflows and agents and lists prompt chaining and routing and parallelisation and orchestrator workers and evaluator optimiser as the core workflow patterns.

### 11.2 Microsoft

Microsoft Copilot Studio offers agent flows for fixed automations and supports connecting agents to MCP servers. Power Automate continues to run classic business workflows that these agents can call.

### 11.3 Amazon

AWS Step Functions can call Amazon Bedrock models as steps inside a state machine. This is a managed way to run model steps inside a fixed workflow with retries.

### 11.4 n8n

n8n has MCP client and MCP server trigger nodes so a visual workflow can both call MCP tools and be exposed to agents as an MCP server.

### 11.5 Zapier

Zapier offers an MCP server that exposes actions in thousands of connected apps to AI hosts so a workflow step can be triggered from an agent.

### 11.6 LangChain

The LangGraph documentation has a dedicated guide on workflows and agents that implements the same patterns as graphs.

### 11.7 Production architecture

A typical production setup has triggers feeding a durable workflow engine. Each step calls internal MCP servers or a model. Gates send risky actions to a human queue and every run is logged with its step history.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the helpdesk workflow into a full triage pipeline with an evaluator step and a human approval queue.

### 12.2 Step-by-step implementation

1. Add a cancellation category with its own branch that only cancels orders that are not yet delivered.
2. Add a draft_reply tool and an evaluator tool that rejects replies longer than 400 characters. Retry the draft once if it is rejected.
3. Replace the escalate result with a pending item in a simple list and print the queue at the end.
4. Write one test per branch that runs the workflow with a fixed ticket and checks the result.
5. Add a request id to issue_refund and make a second call with the same id return the first result.

### 12.3 Production-ready approach

Move the run into a durable engine so a crash after the refund step does not refund again. Use a real model for routing with a confidence threshold and send low confidence tickets to people. Log each run with its branch and duration.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a routing label the code does not expect such as Refund with a capital letter. It falls through to the catch all branch. Normalise labels and give the router a fixed list of allowed values.

### 13.2 Debugging techniques

Replay a failed run with its saved input and step outputs. Because the control flow is code you can step through it in a debugger like any other function.

### 13.3 Monitoring

Track runs per branch and escalation rate and step latency and failures per step. A sudden rise in the catch all branch means the router is seeing new kinds of tickets.

### 13.4 Logging

Log the run id and every step name with its input and output and duration and the branch taken.

### 13.5 Security

Authorise each action tool on the server as well. A gate in the workflow is not enough if another client can call issue_refund directly.

### 13.6 Cost optimization

Call the model only in steps that need judgement. Use rules or a small classifier for routing when accuracy is good enough.

---

## 14. Summary

### 14.1 Key takeaways

- Workflows fix the order of MCP tool calls and model calls in code. Agents let the model choose.
- Routing and parallel steps and gates cover most real business processes.
- Business rules belong in code and must be enforced again on the server.

### 14.2 Important points to remember

- Start with a workflow and add agent freedom only where it helps.
- Make action tools idempotent and test every branch.
- The next lesson covers multi-agent collaboration where several agents work toward one shared goal.

### 14.3 Quick revision

An agent workflow is a fixed code path over MCP tools with model calls inside some steps. Use routing and parallel lookups and gates. Prefer it for repeated tasks. The next lesson covers multi-agent collaboration.

