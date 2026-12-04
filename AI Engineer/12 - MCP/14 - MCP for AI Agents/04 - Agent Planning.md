# Agent Planning in MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/agent-planning

The previous lesson covered RAG with MCP where a retrieval server grounded answers in documents. A single search or a single tool call is enough for simple questions. Real goals such as book me a train to Mumbai need several calls in the right order. This lesson covers agent planning: how an agent turns a goal into an ordered list of MCP tool calls and checks that list and runs it and fixes it when a step fails.

![A goal being broken down by an agent into three sequential steps](../images/agent-planning/1785832623368-297248467.png)

*This is exactly what agent planning does: it turns a broad complex goal into a concrete ordered sequence of smaller achievable steps.*

---

## 1. Introduction

### 1.1 What is it?

Agent planning is the step where the model decides which tools to call and in what order and with which arguments before or while it acts. In an MCP system the plan is built from the tools that the connected servers advertise through tools/list. Each step of the plan becomes a tools/call request.

MCP itself has no planning feature. Planning lives in the host or agent loop. MCP provides the menu of tools with their input schemas and descriptions and it carries out each call. This split matters: you can change the planner or the model without touching any server.

### 1.2 Why does it exist?

Many goals have dependencies. You cannot book a seat before you know the train number and you should not delete old data before checking that a backup exists. An agent that only reacts to the last message can take a step in the wrong order or forget a step. A plan makes the order explicit so it can be checked and reviewed before anything irreversible happens.

### 1.3 Why should you learn it?

Planning is where most multi step agents fail in production: they call a tool that does not exist or skip a required argument or loop forever after an error. Knowing how to validate a plan against MCP tool schemas and how to bound re-planning is what turns a demo agent into one you can trust with real actions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Planning a family wedding in Jaipur follows a fixed order. You fix the date first and then book the venue for that date and then send invitations with the venue address. If the venue is not free you do not cancel the wedding. You pick the next venue on the list and carry on. Agent planning has the same shape: an ordered list with dependencies and a way to adjust one step when it fails.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A travel assistant is asked to book a seat from New Delhi to Mumbai. Without a plan the model might call book_ticket with a train number it invented. With planning it first calls search_trains and then books the first train using the number from that result. When the Rajdhani has no seats it re-plans and books the next train instead of giving up or retrying the same full train forever.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool calling with MCP gave the agent single actions. Memory and RAG gave it knowledge. Planning decides how to combine those actions to reach a goal. It is also the natural place for the human in the loop checks from the previous module because a plan can be shown to a person before any tool runs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Plan | An ordered list of steps where each step names an MCP tool and its arguments |
| Step reference | An argument that points to an earlier step's output such as $s1.0.train_no |
| ReAct | Reason and act: the model picks one tool call at a time and sees the result before choosing the next |
| Plan and execute | The model writes the whole plan first and an executor runs it step by step |
| Re-planning | Asking the model for a revised plan after a step fails or returns something unexpected |
| Plan validation | Checking every step against the tool list and input schemas before running anything |

### 3.2 Fundamental principles

A reactive agent chooses one step at a time. A planning agent writes the sequence first. Neither is always better. ReAct adapts well to surprises but can wander. Plan and execute is easier to review and cheaper because the large model is called once for the plan and the steps run without it. Most production agents mix the two: they plan up front and re-plan when a step fails.

![A reactive agent taking one step at a time compared with a planning agent thinking out the full sequence first](../images/agent-planning/1785832625467-529945180.png)

*This comparison is exactly why planning matters for complex tasks: it avoids the shortsighted mistakes a purely reactive step-by-step approach can make.*

### 3.3 Important components

- Tool catalogue: names and descriptions and input schemas collected from every connected server with tools/list.
- Planner: the model prompted with the goal and the catalogue. It returns a plan as JSON.
- Validator: rejects unknown tools and missing required arguments before execution.
- Executor: resolves step references and calls each tool through the MCP client and stores results.
- Re-planner: on a tool error it sends the error and the results so far back to the model for a fix. It has a limit on attempts.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host calls tools/list on each server and builds the tool catalogue.
> - The model receives the goal and the catalogue and returns a JSON plan.
> - The validator checks every step. An invalid plan goes back to the model with the errors.
> - The executor runs the steps in order and fills references from earlier results.
> - If a tool returns an error the re-planner asks the model for replacement steps. After a fixed number of failures the agent stops and reports.
> - The final results go back to the model to write the answer for the user.

### 4.2 Internal processing

When a tool fails the MCP server does not crash the session. It returns a CallToolResult with isError set to true and an error message in its content. This is deliberate. The error goes back to the model as information it can plan around such as no seats on 12952. In the Python SDK a tool signals an expected failure by raising ToolError so the message reaches the client.

![An agent receiving a complex goal breaking it into an ordered sequence of steps and executing them while adjusting as needed](../images/agent-planning/1785832627046-774734980.png)

*This flow is exactly the standard agent planning pattern turning a broad goal into a concrete executable sequence.*

### 4.3 Data flow

Results flow forward through the plan. Step 1 returns a list of trains. Step 2 reads the train number from that list through a reference. When step 2 fails the re-planner sees both the error and the stored result of step 1. That is why it can choose the second train without searching again.

![A step failing or new information arriving the agent re-planning and the adjusted plan continuing toward the goal](../images/agent-planning/1785832628562-50528562.png)

*This is exactly why re-planning matters: a rigid plan that cannot adapt breaks the first time reality diverges from expectations.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The planner and executor live in the agent host. The executor talks to one or more MCP servers through MCP clients. A plan step only names a tool. The host knows which server owns that tool from the catalogue.

![A planning module breaking a goal into three steps each executed as a separate tool call](../images/agent-planning/1785832630273-873150359.png)

*This end-to-end view is exactly how agent planning fits within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- Tool calling with MCP at the start of this module executes every step.
- Tool discovery and tool schemas from the MCP Tools module provide the catalogue that the planner and validator use.
- Human in the loop workflows from the previous module fit between validation and execution for risky plans.
- The next lesson covers agent workflows where the sequence of steps is fixed in code instead of written by the model.

### 5.3 Scalability considerations

Long plans drift. After many steps and re-plans the model can lose track of the original goal. Keep the goal in every re-planning prompt and cap the number of steps. Steps that do not depend on each other can run in parallel. Research systems such as LLMCompiler build the plan as a graph for exactly this reason.

### 5.4 Where it fits in production

Production agents usually plan only when the task needs more than one tool. A single lookup goes straight to a tool call. For actions that spend money or change data the plan is logged and often shown to the user for approval before it runs.

---

## 6. Examples

### 6.1 Beginner example

Models sometimes plan with tools that do not exist or forget an argument. The code below lists the server's tools and checks a model's JSON plan against them before running anything. The tool descriptions it prints are what you would put into the planning prompt.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

server = MCPServer("rail")


@server.tool()
def search_trains(source: str, destination: str) -> list[dict[str, str]]:
    """List trains between two station codes."""
    return []


@server.tool()
def book_ticket(train_no: str, passenger: str) -> dict[str, str]:
    """Book one seat on a train."""
    return {}


MODEL_OUTPUT = """
{"steps": [
  {"tool": "search_trains", "args": {"source": "NDLS", "destination": "MMCT"}},
  {"tool": "cancel_ticket", "args": {"pnr": "123"}},
  {"tool": "book_ticket", "args": {"train_no": "12952"}}
]}
"""


async def main():
    async with Client(server) as client:
        tools = {t.name: t for t in (await client.list_tools()).tools}
        print("planning prompt lists:", [f"{n}: {t.description}" for n, t in tools.items()])

        for i, step in enumerate(json.loads(MODEL_OUTPUT)["steps"], start=1):
            tool = tools.get(step["tool"])
            if tool is None:
                print(f"step {i}: unknown tool {step['tool']}")
                continue
            missing = set(tool.input_schema.get("required", [])) - set(step["args"])
            print(f"step {i}: {step['tool']}", "ok" if not missing else f"missing {sorted(missing)}")


asyncio.run(main())
```

```text
planning prompt lists: ['search_trains: List trains between two station codes.', 'book_ticket: Book one seat on a train.']
step 1: search_trains ok
step 2: unknown tool cancel_ticket
step 3: book_ticket missing ['passenger']
```

### 6.2 Intermediate example

The full example in section 7 adds execution with step references and re-planning. The first booking fails because the Rajdhani is full. The re-planner sees the error and the search results and swaps in the next train. A limit of two re-plans stops the agent from looping forever.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Gemini Deep Research shows the user a research plan before it starts browsing and lets the user edit it. Coding agents such as Claude Code have a plan mode where the agent explores the code and proposes a plan and waits for approval before editing files. Both follow the pattern in this lesson: write the plan and let a human or a validator check it and only then act.

---

## 7. Code Implementation

### 7.1 Complete implementation

This plan and execute agent uses an in process MCP rail server. model_plan and model_replan return fixed JSON so the example runs without an API key. In a real agent they would call an LLM with the goal and the tool list and the error. Everything else is the real executor logic.

```python
import asyncio
import json
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from pydantic import BaseModel

logging.getLogger("mcp").setLevel(logging.WARNING)
rail = MCPServer("rail")

TRAINS = {
    ("NDLS", "MMCT"): [
        {"train_no": "12952", "name": "Mumbai Rajdhani"},
        {"train_no": "12904", "name": "Golden Temple Mail"},
    ]
}
SEATS = {"12952": 0, "12904": 14}


@rail.tool()
def search_trains(source: str, destination: str) -> list[dict[str, str]]:
    """List trains between two station codes, fastest first."""
    return TRAINS.get((source, destination), [])


@rail.tool()
def book_ticket(train_no: str, passenger: str) -> dict[str, str]:
    """Book one seat. Fails when the train has no seats left."""
    if SEATS.get(train_no, 0) == 0:
        raise ToolError(f"no seats on {train_no}")
    SEATS[train_no] -= 1
    return {"pnr": f"PNR{train_no}01", "train_no": train_no, "passenger": passenger}


class Step(BaseModel):
    id: str
    tool: str
    args: dict


class Plan(BaseModel):
    goal: str
    steps: list[Step]


def model_plan(goal: str, tool_names: list[str]) -> str:
    return json.dumps({
        "goal": goal,
        "steps": [
            {"id": "s1", "tool": "search_trains", "args": {"source": "NDLS", "destination": "MMCT"}},
            {"id": "s2", "tool": "book_ticket", "args": {"train_no": "$s1.0.train_no", "passenger": "Ananya"}},
        ],
    })


def model_replan(plan: Plan, failed: Step, error: str, results: dict) -> list[Step]:
    options = results["s1"]
    tried = failed.args["train_no"]
    next_train = next(t for t in options if t["train_no"] != tried)
    return [Step(id=failed.id + "b", tool="book_ticket",
                 args={"train_no": next_train["train_no"], "passenger": failed.args["passenger"]})]


def resolve(value, results: dict):
    if isinstance(value, str) and value.startswith("$"):
        step_id, *path = value[1:].split(".")
        found = results[step_id]
        for part in path:
            found = found[int(part)] if part.isdigit() else found[part]
        return found
    return value


async def run(goal: str) -> None:
    async with Client(rail) as client:
        tools = {t.name for t in (await client.list_tools()).tools}
        plan = Plan.model_validate_json(model_plan(goal, sorted(tools)))
        unknown = [s.tool for s in plan.steps if s.tool not in tools]
        if unknown:
            raise ValueError(f"plan uses unknown tools {unknown}")
        print("plan:", [f"{s.id}:{s.tool}" for s in plan.steps])

        results: dict = {}
        queue = list(plan.steps)
        replans = 0
        while queue:
            step = queue.pop(0)
            step.args = {k: resolve(v, results) for k, v in step.args.items()}
            result = await client.call_tool(step.tool, step.args)
            if result.is_error:
                error = result.content[0].text
                print(f"{step.id} failed: {error}")
                if replans == 2:
                    raise RuntimeError("giving up after 2 re-plans")
                replans += 1
                queue = model_replan(plan, step, error, results) + queue
                print("re-planned:", [f"{s.id}:{s.tool} {s.args}" for s in queue])
                continue
            data = result.structured_content
            results[step.id] = data["result"] if list(data) == ["result"] else data
            print(f"{step.id} ok:", results[step.id])


asyncio.run(run("Book one seat from New Delhi to Mumbai for Ananya"))
```

```text
plan: ['s1:search_trains', 's2:book_ticket']
s1 ok: [{'train_no': '12952', 'name': 'Mumbai Rajdhani'}, {'train_no': '12904', 'name': 'Golden Temple Mail'}]
s2 failed: Error executing tool book_ticket: no seats on 12952
re-planned: ["s2b:book_ticket {'train_no': '12904', 'passenger': 'Ananya'}"]
s2b ok: {'pnr': 'PNR1290401', 'train_no': '12904', 'passenger': 'Ananya'}
```

### 7.2 Code explanation

- Plan and Step are Pydantic models. model_validate_json rejects a reply that is not valid JSON or has the wrong shape before anything runs.
- The plan is checked against the names returned by list_tools so a hallucinated tool never reaches a server.
- resolve turns $s1.0.train_no into the train number from step s1's first result. This is how later steps use earlier outputs without asking the model again. The ReWOO research paper uses the same idea.
- book_ticket raises ToolError for an expected business failure. The client receives a result with is_error set and the message text. A plain exception would reach the client only as a generic error with the details kept on the server.
- The replans counter caps recovery at two attempts so a broken tool cannot cause an endless loop.
- Setting the mcp logger to WARNING hides the server's info log line for the failed tool so the demo output stays readable.

### 7.3 Best coding practices

- Ask the model for a plan in a strict JSON format and validate it with a schema.
- Validate tool names and required arguments against the live tool list before executing.
- Use ToolError for failures the model should plan around and keep real crashes as normal exceptions.
- Bound both the plan length and the number of re-plans.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK for the tool catalogue and tool calls.
- Pydantic for plan schemas and validation.
- Structured output features of model APIs to force the plan into valid JSON.

### 8.2 Frameworks

LangGraph has documented plan and execute and ReWOO style agents and can load MCP tools through the langchain-mcp-adapters package. The OpenAI Agents SDK and Microsoft AutoGen also connect to MCP servers. These frameworks come later in the course. This lesson shows the plain logic they wrap.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show each plan and every tool call with its arguments and result on one timeline. MCP Inspector helps you check what each tool's schema really requires.

### 8.4 When to use each

| Situation | Approach |
|---|---|
| One lookup or one action | No plan. Call the tool directly |
| Unknown environment where each result changes the next step | ReAct with a step limit |
| Several dependent steps that can be reviewed up front | Plan and execute with re-planning |
| Same steps every time | A fixed workflow in code as in the next lesson |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A visible plan can be validated and approved before any action runs.
- Steps run without calling the large model each time which saves tokens and time.
- Failures are isolated to one step and can be repaired by re-planning.

### 9.2 Drawbacks

- A plan written before seeing any results can be wrong from the start.
- Re-planning adds extra model calls and latency.
- Long plans drift away from the goal and are harder to debug.

### 9.3 Trade-offs

Planning up front buys reviewability and lower cost at the price of flexibility. ReAct buys flexibility at the price of more model calls and less predictable behaviour. Choose by how much the next step depends on what the previous step returns.

### 9.4 Common mistakes

- Executing a plan without checking that every tool exists and every required argument is present.
- Retrying the same failed step with the same arguments instead of re-planning.
- Having no cap on re-plans so the agent loops until it hits a timeout or a cost limit.

---

## 10. Best Practices

### 10.1 Industry standards

Treat a plan as data: log it and validate it and show it for approval when steps are irreversible. Keep plans short and give each step one clear tool call.

### 10.2 Optimization techniques

Use a capable model for planning and re-planning and let the executor run the steps with no model calls. Reuse cached plans for goals you see often. Run independent steps in parallel.

### 10.3 Performance recommendations

Set a timeout on each tool call and on the whole plan. Fetch the tool list once per session and reuse it unless the server sends a tools list changed notification.

---

## 11. Real Company Usage

### 11.1 Google

Gemini Deep Research generates a multi step research plan and shows it to the user for editing before it runs the searches.

### 11.2 OpenAI

OpenAI's Deep Research and agent features carry out multi step tasks that combine searching and browsing and tool use. Its Agents SDK can connect agents to MCP servers.

### 11.3 Anthropic

Claude Code has a plan mode where the agent researches and proposes a plan and waits for approval before it changes any files.

### 11.4 Microsoft

Microsoft Research's Magentic-One system uses an orchestrator agent that keeps a task ledger with the plan and a progress ledger and re-plans when progress stalls.

### 11.5 Research

Well known papers shaped these patterns. ReAct interleaves reasoning and tool calls. Plan-and-Solve writes a plan first. ReWOO plans with references to future results. LLMCompiler plans a graph of tool calls that can run in parallel.

### 11.6 Open source

LangGraph tutorials include plan and execute agents and the langchain-mcp-adapters package lets those agents use any MCP server's tools.

### 11.7 Production architecture

A typical production agent fetches the tool catalogue from its MCP servers and asks a strong model for a JSON plan. It validates the plan and asks for approval on risky steps. A deterministic executor runs the steps with timeouts and bounded re-planning and logs everything to a tracing system.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the rail agent so it plans a full trip: search trains and book a seat and then send a confirmation message through a second notify tool.

### 12.2 Step-by-step implementation

1. Add a notify_user tool that takes a pnr and a phone number and returns a message id.
2. Change model_plan to add a third step whose pnr argument is a reference to the booking step.
3. Make the re-planner also fix references in later steps when a step id changes from s2 to s2b.
4. Add validation of argument types from the input schema and not just required names.
5. Set every train to zero seats and check that the agent stops after two re-plans with a clear message.

### 12.3 Production-ready approach

Replace model_plan and model_replan with real model calls that use structured output. Show the plan to the user before book_ticket runs. Store the plan and results in a database so a crashed run can resume.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a stale reference after re-planning. A later step still points to the failed step's id and fails with a missing key. Another is a plan that uses an argument name from an older version of the tool schema.

### 13.2 Debugging techniques

Print the plan and the resolved arguments of each step before the call. Compare the plan's arguments with the tool's input_schema. When the model keeps producing bad plans the tool descriptions are usually unclear.

### 13.3 Monitoring

Track plan validation failures and re-plans per task and completion rate and average steps per goal. A rise in validation failures after a server deploy often means a tool was renamed.

### 13.4 Logging

Log the goal and the plan and every step with resolved arguments and result or error under one trace id.

### 13.5 Security

Never let a plan call a destructive tool without a check. Mark tools as read only or destructive and require approval for the second kind. MCP tool annotations such as readOnlyHint and destructiveHint carry this information but they are hints from the server. Only trust them from servers you trust.

### 13.6 Cost optimization

Planning once and executing without the model is cheaper than ReAct for long tasks. Cap re-plans and cache plans for repeated goals.

---

## 14. Summary

### 14.1 Key takeaways

- Planning turns a goal into an ordered list of MCP tool calls. MCP supplies the tools and the host does the planning.
- Validate every plan against tools/list and the input schemas before running it.
- Tool errors come back as isError results so the agent can re-plan within a fixed limit.

### 14.2 Important points to remember

- Use ToolError for expected failures so the model sees the reason.
- Mix plan and execute with re-planning for most real tasks.
- The next lesson covers agent workflows where the sequence of steps is fixed in code.

### 14.3 Quick revision

Build a tool catalogue from tools/list. Ask the model for a JSON plan. Validate it and execute it with step references. Re-plan on errors with a cap. The next lesson covers agent workflows.

