# Multi-Tool Workflows

*AI Engineer › Prompting & APIs › Function Calling & Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/multi-tool-workflows

The previous lesson covered tool execution actually running a tool with generated input. This lesson covers multi-tool workflows coordinating several tools together to accomplish a task no single tool could handle alone.

![A task needing more than one capability coordinated across several tools by a multi-tool workflow resulting in a combined result drawing on every tool's output](../images/multi-tool-workflows/1785914022649-680750472.png)

*This is exactly what a multi-tool workflow does: coordinating several tools together toward one combined result.*

---

## 1. Introduction

### 1.1 What is it?

A multi-tool workflow is a task that needs more than one tool call to finish. Sometimes the result of one call is the input to the next such as finding a customer id from a phone number and then fetching that customer's orders. Sometimes the calls are independent and can run at the same time. With function calling the model usually decides the order: it asks for one or more tools reads the results and asks for more until it can answer.

### 1.2 Why does it exist?

Real questions rarely map to one function. Where is my refund for the speaker I bought last week needs a customer lookup an order search and a refund status check. Splitting capabilities into small focused tools keeps each tool simple and lets the model combine them for many different questions.

### 1.3 Why should you learn it?

Tool definition function schemas and tool execution from earlier in this module handle a single call. This lesson adds the loop that runs many calls across several model turns plus parallel execution and limits that stop a workflow from running forever. This loop is the core of every AI agent you will build later in the course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Checking the weather then deciding what to pack then booking a taxi based on the forecast is a chain of separate actions working together toward one trip. Multi-tool workflows coordinate tools the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support assistant had one huge get_everything tool that returned customer orders tickets and payments for every question. It was slow and filled the context with data the model did not need. The team split it into find_customer get_recent_orders and get_open_tickets. The model now calls only what each question needs and runs the last two together when both are needed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool execution from the previous lesson runs whatever calls arrive in one model response. Multi-tool workflows add the outer loop: call the model run its tools send results back and repeat until the model gives a final answer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-tool workflow | A sequence or combination of tool calls working toward one goal |
| Sequential calling | Running tools one after another when a later call needs an earlier result |
| Parallel tool calls | Several tool calls returned by the model in a single response because they do not depend on each other |
| Agent loop | Code that keeps calling the model and running tools until the model replies without tool calls |
| Turn limit | A maximum number of model calls per request that stops runaway loops |

### 3.2 Fundamental principles

A single tool call handles one isolated capability. A multi-tool workflow chains or combines several. There are two ways to control the order. In a code driven workflow your program fixes the steps such as always lookup then summarise. In a model driven workflow the model chooses the next tool after seeing each result. Code driven is predictable and cheap. Model driven handles open ended questions. Many production systems mix both.

![Single tool call handling one isolated capability at a time compared with a multi-tool workflow coordinating several tools toward one goal](../images/multi-tool-workflows/1785914024697-79650509.png)

*This comparison shows exactly what makes multi-tool workflows powerful: several capabilities working together not in isolation.*

### 3.3 Important components

- Several small tools each handling one distinct capability.
- An agent loop that sends tool results back and calls the model again.
- Parallel execution for independent calls returned in the same turn.
- Error handling so one failed tool becomes a result the model can work around.
- A turn limit and a total timeout so the workflow always ends.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Break the task into steps needing different tools.
> - Call the first tool and get its result.
> - Use that result to inform the next tool call.
> - Combine every tool's result into one final answer.

### 4.2 Internal processing

In each turn the model can return zero one or several tool calls. If it returns none the workflow is done. If it returns several in one response they are independent by design and you can run them at the same time. You then send back one result per call id and call the model again. Dependencies are expressed across turns: the model cannot ask for get_recent_orders with a customer id it has not seen yet so it waits for find_customer first. OpenAI exposes a parallel_tool_calls setting and Anthropic has disable_parallel_tool_use inside tool_choice if you need strictly one call per turn.

![Breaking the task into steps needing different tools calling the first tool and getting its result using that result to inform the next tool call combining every tool result into one final answer](../images/multi-tool-workflows/1785914026451-444091415.png)

*This flow is exactly the practical process behind coordinating several tools toward one combined answer.*

### 4.3 Data flow

Common patterns are sequential where one output feeds the next parallel where several tools run at the same time and conditional where the next tool depends on an earlier result such as only checking the refund if the order was cancelled. In a model driven loop all three happen naturally across turns. Each turn adds the tool calls and results to the conversation so later turns cost more input tokens.

![Multi-tool workflow patterns including sequential one tool output feeds the next parallel several tools called at the same time and conditional which tool runs depends on an earlier result](../images/multi-tool-workflows/1785914028160-559155574.png)

*Recognizing these patterns together is exactly what a developer needs to design an effective multi-tool workflow.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing several capabilities to complete one task breaks it into steps assigned to different tools. Each tool is executed in the right order or in parallel and the application combines every result into one coherent answer.

![An application needing several capabilities to complete one task task broken into steps assigned to different tools each tool executed in the right order or in parallel application combining every result into one coherent answer](../images/multi-tool-workflows/1785914030231-127755388.png)

*This end-to-end view is exactly how multi-tool workflows fit into a real application needing several coordinated capabilities.*

### 5.2 Component interaction

- The next lesson covers tool routing: choosing which tool or which set of tools should handle a request.
- This builds on tool definition function schemas and tool execution from earlier in this module.
- The Multi-Tool Orchestration and Tool Chaining lessons in the AI Agents and Tool Calling part of the course go further with agent patterns built on this loop.

### 5.3 Scalability considerations

Running independent calls in parallel cuts wall clock time to roughly the slowest call instead of the sum of all calls. Each extra model turn adds a full model round trip often one to several seconds so fewer bigger turns are faster than many small ones. Cap the number of turns because a confused model can call tools in a loop.

### 5.4 Where it fits in production

Production applications use multi-tool workflows for any task genuinely requiring more than one distinct capability to answer completely.

---

## 6. Examples

### 6.1 Beginner example

Sequential versus parallel execution of three independent tools. Each fake tool sleeps to stand in for a network call. This code runs as is.

```python
import asyncio
import time


async def get_order(order_id):
    await asyncio.sleep(0.4)
    return {"order_id": order_id, "item": "Bluetooth speaker", "amount": 2499}


async def get_shipment(order_id):
    await asyncio.sleep(0.5)
    return {"order_id": order_id, "courier": "BlueDart", "eta": "2 days"}


async def get_refund(order_id):
    await asyncio.sleep(0.3)
    return {"order_id": order_id, "refund": "none requested"}


async def sequential(order_id):
    return [await get_order(order_id), await get_shipment(order_id), await get_refund(order_id)]


async def parallel(order_id):
    return await asyncio.gather(get_order(order_id), get_shipment(order_id), get_refund(order_id))


for runner in (sequential, parallel):
    start = time.perf_counter()
    results = asyncio.run(runner("OD1001"))
    print(f"{runner.__name__:<10} {len(results)} results in {time.perf_counter() - start:.1f} s")

```

Output:

```text
sequential 3 results in 1.2 s
parallel   3 results in 0.5 s

```

Sequential time is the sum of the three delays. Parallel time is close to the slowest single call. Use asyncio.gather or a thread pool when the model returns several calls in one turn.

### 6.2 Intermediate example

A model driven loop with Anthropic that handles several tool_use blocks per turn and stops after a fixed number of turns. It needs an API key so it is shown for reading. Expect the model to call find_customer first and then get_recent_orders and get_open_tickets together once it has the customer id.

```python
import json
import anthropic

client = anthropic.Anthropic()
MAX_TURNS = 6

tools = [
    {
        "name": "find_customer",
        "description": "Find a customer by registered mobile number. Returns customer_id.",
        "input_schema": {"type": "object", "properties": {"phone": {"type": "string"}}, "required": ["phone"]},
    },
    {
        "name": "get_recent_orders",
        "description": "List the last 3 orders for a customer_id.",
        "input_schema": {"type": "object", "properties": {"customer_id": {"type": "string"}}, "required": ["customer_id"]},
    },
    {
        "name": "get_open_tickets",
        "description": "List open support tickets for a customer_id.",
        "input_schema": {"type": "object", "properties": {"customer_id": {"type": "string"}}, "required": ["customer_id"]},
    },
]


def run_tool(name, args):
    data = {
        "find_customer": {"customer_id": "C42"},
        "get_recent_orders": {"orders": ["OD1001 delivered", "OD1002 shipped"]},
        "get_open_tickets": {"tickets": ["T77 refund delayed"]},
    }
    return data.get(name, {"error": f"unknown tool {name}"})


messages = [{"role": "user", "content": "My number is 9876543210. Summarise my orders and open complaints."}]

for turn in range(MAX_TURNS):
    response = client.messages.create(
        model="claude-sonnet-4-5", max_tokens=800, tools=tools, messages=messages
    )
    messages.append({"role": "assistant", "content": response.content})
    if response.stop_reason != "tool_use":
        print("".join(block.text for block in response.content if block.type == "text"))
        break
    results = []
    for block in response.content:
        if block.type == "tool_use":
            results.append({
                "type": "tool_result",
                "tool_use_id": block.id,
                "content": json.dumps(run_tool(block.name, block.input)),
            })
    messages.append({"role": "user", "content": results})
else:
    print("Stopped after", MAX_TURNS, "turns without a final answer")

```

The for else construct prints the stop message only when the loop runs out of turns without a final answer. stop_reason tool_use means the model is waiting for tool results.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's function calling guide notes that models may call multiple functions in one turn and documents parallel_tool_calls to control it. Anthropic's tool use docs describe parallel tool use and the rule that all tool_result blocks for one turn go together in the next user message. Coding assistants such as Claude Code run this same loop many times in one task reading files searching and editing until the job is done.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the agent loop without any API so you can run it. fake_model stands in for the LLM and behaves the way a real model would: first it asks for find_customer then for two independent tools in one turn and finally it answers.

```python
import json

CUSTOMERS = {"9876543210": "C42"}
ORDERS = {"C42": ["OD1001 delivered", "OD1002 shipped"]}
TICKETS = {"C42": ["T77 refund delayed"]}

TOOLS = {
    "find_customer": lambda phone: {"customer_id": CUSTOMERS.get(phone)},
    "get_recent_orders": lambda customer_id: {"orders": ORDERS.get(customer_id, [])},
    "get_open_tickets": lambda customer_id: {"tickets": TICKETS.get(customer_id, [])},
}


def fake_model(messages):
    results = [m for m in messages if m["role"] == "tool"]
    if not results:
        return {"tool_calls": [{"id": "c1", "name": "find_customer", "args": {"phone": "9876543210"}}]}
    if len(results) == 1:
        customer_id = json.loads(results[0]["content"])["customer_id"]
        return {"tool_calls": [
            {"id": "c2", "name": "get_recent_orders", "args": {"customer_id": customer_id}},
            {"id": "c3", "name": "get_open_tickets", "args": {"customer_id": customer_id}},
        ]}
    orders = json.loads(results[1]["content"])["orders"]
    tickets = json.loads(results[2]["content"])["tickets"]
    return {"text": f"You have {len(orders)} recent orders and {len(tickets)} open ticket: {tickets[0]}."}


def run_agent(user_message, max_turns=5):
    messages = [{"role": "user", "content": user_message}]
    for turn in range(1, max_turns + 1):
        reply = fake_model(messages)
        if "text" in reply:
            return reply["text"]
        print(f"turn {turn}: model asked for {[c['name'] for c in reply['tool_calls']]}")
        for call in reply["tool_calls"]:
            try:
                output = TOOLS[call["name"]](**call["args"])
            except Exception as err:
                output = {"error": str(err)}
            messages.append({"role": "tool", "call_id": call["id"], "content": json.dumps(output)})
    return "Stopped: too many tool turns"


print(run_agent("Summarise my orders and complaints. My number is 9876543210."))

```

Output:

```text
turn 1: model asked for ['find_customer']
turn 2: model asked for ['get_recent_orders', 'get_open_tickets']
You have 2 recent orders and 1 open ticket: T77 refund delayed.

```

### 7.2 Code explanation

- TOOLS maps tool names to functions exactly like the dispatcher in the previous lesson.
- fake_model looks at the tool results so far and returns either tool calls or final text the way a real model response does.
- run_agent appends one tool message per call id and loops until text comes back.
- Turn 2 shows two independent calls in a single turn which is where parallel execution helps.
- max_turns guarantees the function returns even if the model never stops asking for tools.

### 7.3 Best coding practices

- Run independent tool calls from the same turn in parallel.
- Return a result for every call id even when a tool fails.
- Set a turn limit and an overall timeout for each user request.
- Keep each tool small and focused so the model can combine them.
- Use a code driven chain when the steps are always the same and save model turns.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- asyncio and concurrent.futures from the Python standard library for running independent tool calls in parallel.
- The openai and anthropic SDKs for reading multiple tool calls from one response.
- Tenacity for retrying individual flaky tools inside a workflow.

### 8.2 Frameworks

LangGraph builds the agent loop as a graph with a model node and a ToolNode that runs all tool calls from a turn. The OpenAI Agents SDK and LangChain agents provide the same loop with turn limits built in. These are covered in the Orchestration Frameworks and LangGraph parts of the course.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show each turn of a workflow as a timeline with every tool call its arguments and its duration which makes slow or looping workflows easy to spot.

### 8.4 When to use each

Use a fixed code driven chain when the steps never change. Use a model driven loop when users ask open ended questions that need different tools each time. Use a framework once you need branching persistence or human approval steps.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Multi-tool workflows handle genuinely complex tasks that a single tool could never accomplish alone.
- Running independent tools in parallel can meaningfully reduce total response time.

### 9.2 Drawbacks

- A failure in one tool can complicate or block a workflow depending on its result.
- Coordinating several tools adds more complexity than a single isolated tool call.

### 9.3 Trade-offs

Multi-tool workflows trade some added coordination complexity for the ability to handle genuinely multi-step multi-capability tasks.

### 9.4 Common mistakes

- Running tools sequentially when they are actually independent and could run in parallel.
- Not handling a failure in one tool gracefully breaking the entire workflow unnecessarily.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice runs independent tool calls in parallel handles individual tool failures gracefully and keeps workflows as simple as the task genuinely requires.

### 10.2 Optimization techniques

Identify which tool calls are truly independent and run them in parallel rather than defaulting to a purely sequential chain.

### 10.3 Performance recommendations

Set clear timeouts for each tool in a workflow avoiding one slow tool from stalling the entire combined task.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's API can return several function calls in one response and provides parallel_tool_calls to turn this on or off.

### 11.2 Anthropic

Anthropic's Claude can return several tool_use blocks in one response and tool_choice accepts disable_parallel_tool_use to force one call at a time.

### 11.3 Google

The Gemini API supports parallel function calling and compositional function calling where one call's result feeds the next.

### 11.4 LangGraph

LangGraph's prebuilt ReAct style agent loops between the model and a ToolNode until no tool calls remain and accepts a recursion limit.

### 11.5 Claude Code

Anthropic's Claude Code agent completes coding tasks by chaining many tool calls such as reading files running commands and editing code in one session.

### 11.6 OpenAI Agents SDK

The OpenAI Agents SDK runs a tool loop with a max_turns setting that raises an error when the limit is exceeded.

### 11.7 Production architecture

A typical production architecture identifies which tool calls can run in parallel coordinates dependent calls sequentially and combines every result into one coherent answer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a support agent loop that answers questions needing one to three tools and runs independent calls in parallel.

### 12.2 Step-by-step implementation

1. Write find_customer get_recent_orders and get_open_tickets as plain functions.
2. Write run_agent from section 7.1 with a turn limit.
3. Run the calls in each turn with asyncio.gather or a thread pool.
4. Make one tool fail and confirm the loop still finishes with a useful answer.
5. If you have an API key replace fake_model with a real model call and compare the number of turns.

### 12.3 Production-ready approach

A production-ready approach runs independent tools in parallel handles individual tool failures gracefully and sets clear timeouts for each step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are an infinite loop because there is no turn limit missing results when the model returned several calls and running dependent calls in parallel in a code driven chain before their inputs exist.

### 13.2 Debugging techniques

Print or trace each turn: which tools were requested with what arguments and what came back. Most workflow bugs show up as a wrong argument in the second or third call caused by an unclear earlier result.

### 13.3 Monitoring

Monitor the success rate and latency of each tool within a workflow especially the ones most likely to fail or run slowly.

### 13.4 Logging

Log every step of a multi-tool workflow including intermediate results supporting debugging of complex multi-step failures.

### 13.5 Security

Validate input at every step of a multi-tool workflow not just the first tool call since later inputs may depend on earlier results.

### 13.6 Cost optimization

Every turn resends the whole conversation including earlier tool results so a five turn workflow can cost many times a single call. Keep tool results short combine independent calls into one turn and stop when the answer is ready.

---

## 14. Summary

### 14.1 Key takeaways

- A multi-tool workflow uses several tool calls across one or more model turns to finish a task.
- The agent loop calls the model runs its tools sends results back and repeats until there are no tool calls.
- Calls returned in the same turn are independent and can run in parallel.
- Always set a turn limit and handle each tool's failure as a result.

### 14.2 Important points to remember

- Run independent tool calls in parallel where possible.
- Handle each tool's potential failure gracefully.
- The next lesson covers tool routing deciding which tool to use for a given request.

### 14.3 Quick revision

A multi-tool workflow coordinates several tools together using sequential parallel or conditional patterns to accomplish a genuinely multi-step task. The next lesson covers tool routing deciding which tool to use for a given request.

