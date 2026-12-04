# Single-Agent Orchestration

*AI Engineer › Orchestration Frameworks › Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/single-agent-orchestration

Module 2 covered workflow patterns where your code fixes the path in advance. It ended with Human-in-the-Loop where a person approves key steps. This lesson opens Module 3 Agent Orchestration. It covers the simplest agent setup: one model in a loop that chooses its own tool calls until the goal is done. Most production agents are still built this way.

![One agent given a complex multi-step goal to handle alone single-agent orchestration coordinating that one agent's own reasoning and tool calls a complex goal achieved through one agent's own self-coordinated loop](../images/single-agent-orchestration/1785998372940-164703813.png)

*This is exactly what single-agent orchestration provides: one agent coordinating its own reasoning and tool calls to achieve a complex goal.*

---

## 1. Introduction

### 1.1 What is it?

Single-agent orchestration means one model with one system prompt and one set of tools runs a loop. In each turn the model reads the conversation so far and either asks for a tool call or gives a final answer. Your code runs the requested tool and adds the result to the conversation and calls the model again. The orchestration part is everything around that loop: the tool registry and the message history and the stop rules and error handling.

### 1.2 Why does it exist?

Workflow vs Agent in Module 1 showed that some tasks cannot be planned in advance. Debugging code and answering support questions and researching a topic all need the next step to depend on the last result. A single agent handles these with one loop and no fixed graph. It exists as a separate pattern because it is the smallest agent that works. You add more agents only when one agent clearly is not enough.

### 1.3 Why should you learn it?

A single agent is easier to build and debug and evaluate than a team of agents. All the context lives in one message history so nothing is lost between agents. Public guides from Anthropic and OpenAI both recommend getting the most out of one agent before splitting work across several. The loop you learn here is also the inner loop of every agent in a multi-agent system later in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a CA handling a small firm's GST filing alone. She checks the sales register and notices a mismatch and pulls the purchase invoices and recomputes the input credit and then files. Nobody gave her a fixed script. She chose each next step from what she found. A single agent works the same way: one capable worker with a set of tools deciding the next step from the last result.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech support team first built a fixed workflow for student queries. It handled fee and timetable questions but broke on mixed questions such as my payment failed and now my course is locked. The team replaced it with one agent that had four tools: look up payment and look up enrolment and unlock course and create ticket. The agent chose the tools in the order each query needed. The team added a step limit and logged every tool call so they could review odd runs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Workflow vs Agent showed when an agent fits better than a fixed path. This lesson shows how to run that agent reliably: how the loop is structured and how it stops and what happens when a tool fails or the model asks for something that does not exist.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent loop | Repeated cycle: call the model then run the tool it asked for then add the result then call the model again |
| Tool call | A structured request from the model to run a named tool with arguments |
| Observation | The tool result added back into the message history for the next model call |
| Message history | The growing list of user and assistant and tool messages that the model sees on every turn |
| Stop condition | The rule that ends the loop: a final answer or a step limit or a budget limit |
| Step limit | The maximum number of loop turns allowed for one task |

### 3.2 Fundamental principles

In a single agent the model owns the decisions and your code owns the guard rails. The model picks the next tool and its arguments. Your code checks that the tool exists and runs it safely and feeds back errors as observations so the model can recover. Your code also decides when to stop if the model never does. Keeping this split clear is what turns a demo into a reliable agent.

![A fixed workflow covered earlier in Module 2 following a predetermined unchanging path compared with Single-Agent Orchestration letting one agent decide its own path dynamically step by step](../images/single-agent-orchestration/1785998375022-809088250.png)

*This comparison shows exactly how single-agent orchestration differs from the fixed workflows covered earlier.*

### 3.3 Important components

- A model that supports tool calling.
- A tool registry: names and descriptions and argument schemas and the functions behind them.
- The message history that carries every observation forward.
- Stop rules: final answer and step limit and token or cost budget.
- Error handling that turns tool failures and unknown tool names into observations the model can read.
- A trace of every turn for debugging.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start the history with a system prompt and the user goal.
> - Call the model with the history and the tool specs.
> - If the reply is a final answer stop and return it.
> - If the reply is a tool call check the tool name and arguments and run the tool.
> - Add the tool result or the error message to the history as an observation.
> - Check the stop rules. If the step limit or budget is reached return a clear fallback message. Otherwise go back to step 2.

### 4.2 Internal processing

On every turn the model receives the whole history. The history grows with each tool result so later turns cost more tokens and take longer. The model's decision comes back as structured data: a tool name and JSON arguments. Your code parses the arguments and calls the matching Python function. Errors are returned as text such as unknown tool or order not found. Many models can correct themselves when they see such an error on the next turn.

![A single agent receives a complex goal needing multiple steps the agent reasoning about its next action and calling a tool or producing a final answer checking if the agent has fully achieved the original complex goal yet the agent returning its final complete answer to the original request if yes the agent reasoning again deciding its own next step dynamically if no](../images/single-agent-orchestration/1785998376727-253318029.png)

*This flow is exactly the practical process behind one agent coordinating its own reasoning loop to achieve a complex goal.*

### 4.3 Data flow

Data moves in a circle. The user goal enters the history. The model reads it and asks for a tool. The tool reads from outside systems and returns a result. The result joins the history and the model reads everything again. The final answer leaves the loop together with the trace. Large tool results should be trimmed or summarised before they enter the history so the context window does not fill up.

![Why single-agent orchestration matters as the simplest real agent pattern including one agent handling genuinely complex multi-step goals without needing multiple agents being simpler to build debug and reason about than a multi-agent system and building directly on Workflow vs Agent covered earlier in Module 1](../images/single-agent-orchestration/1785998379168-534565690.png)

*Recognizing these benefits together is exactly why single-agent orchestration is the natural starting point for this module on agent-based coordination.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the agent loop runs inside an API service. A request creates a run with an ID. The loop calls the model provider and the tool services and records each turn in a trace store such as LangSmith or Langfuse. The run state is checkpointed so a crash can resume. Limits on steps and tokens and wall clock time are set per run. Risky tools such as refunds pass through an approval step like the one in Human-in-the-Loop.

![A complex goal entering a single agent's reasoning loop the agent repeatedly reasoning calling tools and observing results within its own loop the loop continuing until the agent itself determines the goal is genuinely complete a single coherent final answer emerging from the agent's own self-coordinated process](../images/single-agent-orchestration/1785998380833-330376936.png)

*This end-to-end view is exactly how one agent coordinates its own complete reasoning loop toward a final complex goal.*

### 5.2 Component interaction

- The previous lesson Human-in-the-Loop showed how a person approves risky steps. A single agent uses the same idea for risky tool calls.
- The next lesson covers Multi-Agent Orchestration: several agents with their own prompts and tools working on one goal.
- Workflow vs Agent in Module 1 decided when to use an agent at all.
- Tool Calling in Module 5 goes deeper into tool schemas and how models produce tool calls.

### 5.3 Scalability considerations

One agent copes with harder tasks by taking more turns. Each turn resends the full history so cost grows faster than the number of steps. Very long tasks also push the history toward the context limit. Use summaries of old turns and trim large tool results. If a task regularly needs dozens of turns across very different tools consider splitting it as the next lesson shows.

### 5.4 Where it fits in production

Single-agent orchestration fits most assistants that serve one user request at a time: support bots and coding helpers and data question answering over a few tools. It is also the building block inside each worker of a multi-agent system.

---

## 6. Examples

### 6.1 Beginner example

The smallest possible agent loop. A scripted fake_model stands in for the model and returns one decision per turn. The loop runs tools and adds their results to the history until the model returns an answer.

```python
import json

TOOLS = {
    "get_weather": lambda city: {"city": city, "rain_chance": 80},
    "get_train_status": lambda train: {"train": train, "delay_minutes": 45},
}

SCRIPT = [
    {"tool": "get_weather", "args": {"city": "Mumbai"}},
    {"tool": "get_train_status", "args": {"train": "12951"}},
    {"answer": "Carry an umbrella. Rain chance is 80 percent and train 12951 is 45 minutes late."},
]


def fake_model(messages):
    turns_done = sum(1 for m in messages if m["role"] == "tool")
    return SCRIPT[turns_done]


def run_agent(goal):
    messages = [{"role": "user", "content": goal}]
    while True:
        decision = fake_model(messages)
        if "answer" in decision:
            return decision["answer"], messages
        result = TOOLS[decision["tool"]](**decision["args"])
        print(f"called {decision['tool']}({decision['args']}) -> {result}")
        messages.append({"role": "tool", "name": decision["tool"], "content": json.dumps(result)})


answer, history = run_agent("Should I leave early for my Rajdhani from Mumbai today?")
print("answer:", answer)
print("messages in context:", len(history))
```

Running the file prints this output.

```text
called get_weather({'city': 'Mumbai'}) -> {'city': 'Mumbai', 'rain_chance': 80}
called get_train_status({'train': '12951'}) -> {'train': '12951', 'delay_minutes': 45}
answer: Carry an umbrella. Rain chance is 80 percent and train 12951 is 45 minutes late.
messages in context: 3
```

### 6.2 Intermediate example

Two guard rails that every agent needs. A repeated call check stops an agent that asks for the exact same tool call twice. A step limit stops an agent that never finishes.

```python
def run_with_guards(decisions, max_steps=4):
    seen = set()
    for step, call in enumerate(decisions, start=1):
        if step > max_steps:
            return f"stopped: step limit {max_steps} reached"
        key = (call["tool"], tuple(sorted(call["args"].items())))
        if key in seen:
            return f"stopped at step {step}: repeated call {call['tool']}{call['args']}"
        seen.add(key)
        print(f"step {step}: {call['tool']} {call['args']}")
    return "finished normally"


looping_model = [
    {"tool": "search", "args": {"q": "GST rate on laptops"}},
    {"tool": "open_page", "args": {"url": "cbic.gov.in"}},
    {"tool": "search", "args": {"q": "GST rate on laptops"}},
]
busy_model = [{"tool": "search", "args": {"q": f"query {i}"}} for i in range(6)]

print(run_with_guards(looping_model))
print(run_with_guards(busy_model))
```

Running the file prints this output.

```text
step 1: search {'q': 'GST rate on laptops'}
step 2: open_page {'url': 'cbic.gov.in'}
stopped at step 3: repeated call search{'q': 'GST rate on laptops'}
step 1: search {'q': 'query 0'}
step 2: search {'q': 'query 1'}
step 3: search {'q': 'query 2'}
step 4: search {'q': 'query 3'}
stopped: step limit 4 reached
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Coding agents such as Claude Code work mainly as one agent in a loop. The model reads files and runs commands and edits code and looks at test output and picks the next action. The SWE-agent research project from Princeton also showed that one agent with well designed tools for viewing and editing files can fix real GitHub issues. In both cases the quality of the tools mattered as much as the model.

---

## 7. Code Implementation

### 7.1 Complete implementation

The implementation below is a complete single-agent orchestrator for a returns assistant. It has a tool registry and a step limit. It turns tool errors and unknown tool names into observations instead of crashing. It returns a result with the stop reason and a trace. A ScriptedModel replays fixed decisions so the code runs offline. The second run shows the step limit stopping an agent that keeps calling a tool that does not exist.

```python
import json
from dataclasses import dataclass, field
from typing import Callable


@dataclass
class Tool:
    name: str
    description: str
    fn: Callable[..., dict]


@dataclass
class AgentResult:
    answer: str
    steps: int
    stop_reason: str
    trace: list = field(default_factory=list)


class SingleAgent:
    def __init__(self, model, tools, max_steps=6):
        self.model = model
        self.tools = {t.name: t for t in tools}
        self.max_steps = max_steps

    def run(self, goal):
        messages = [
            {"role": "system", "content": "Use tools when needed. Answer when you have enough information."},
            {"role": "user", "content": goal},
        ]
        trace = []
        for step in range(1, self.max_steps + 1):
            decision = self.model(messages, list(self.tools.values()))
            if decision["type"] == "answer":
                return AgentResult(decision["text"], step, "answered", trace)
            name, args = decision["name"], decision["args"]
            messages.append({"role": "assistant", "tool_call": {"name": name, "args": args}})
            observation = self.call_tool(name, args)
            trace.append(f"{step}: {name}({args}) -> {observation}")
            messages.append({"role": "tool", "name": name, "content": json.dumps(observation)})
        return AgentResult("I could not finish this task within the step limit.", self.max_steps, "step_limit", trace)

    def call_tool(self, name, args):
        tool = self.tools.get(name)
        if tool is None:
            return {"error": f"unknown tool {name}. Available: {sorted(self.tools)}"}
        try:
            return tool.fn(**args)
        except Exception as error:
            return {"error": f"{type(error).__name__}: {error}"}


ORDERS = {"OD-1182": {"item": "Boat earbuds", "status": "delivered", "days_since_delivery": 4, "price": 1499}}


def get_order(order_id):
    return ORDERS[order_id]


def refund_policy(category):
    return {"category": category, "return_window_days": 7}


tools = [
    Tool("get_order", "Look up an order by ID", get_order),
    Tool("refund_policy", "Get the return window for a product category", refund_policy),
]


class ScriptedModel:
    def __init__(self, plan):
        self.plan = plan

    def __call__(self, messages, tools):
        tool_turns = sum(1 for m in messages if m["role"] == "tool")
        return self.plan[min(tool_turns, len(self.plan) - 1)]


model = ScriptedModel([
    {"type": "tool", "name": "get_order", "args": {"order_id": "OD-1182"}},
    {"type": "tool", "name": "get_order", "args": {"order_id": "OD-0000"}},
    {"type": "tool", "name": "refund_policy", "args": {"category": "electronics"}},
    {"type": "answer", "text": "Yes. OD-1182 was delivered 4 days ago and electronics have a 7 day return window."},
])

result = SingleAgent(model, tools).run("Can I still return my earbuds from order OD-1182?")
for line in result.trace:
    print(line)
print(f"{result.stop_reason} after {result.steps} steps: {result.answer}")

stuck = ScriptedModel([{"type": "tool", "name": "search_web", "args": {"q": "return policy"}}])
result = SingleAgent(stuck, tools, max_steps=3).run("Can I return my earbuds?")
print(f"{result.stop_reason} after {result.steps} steps: {result.trace[-1]}")
```

Running the file prints this output.

```text
1: get_order({'order_id': 'OD-1182'}) -> {'item': 'Boat earbuds', 'status': 'delivered', 'days_since_delivery': 4, 'price': 1499}
2: get_order({'order_id': 'OD-0000'}) -> {'error': "KeyError: 'OD-0000'"}
3: refund_policy({'category': 'electronics'}) -> {'category': 'electronics', 'return_window_days': 7}
answered after 4 steps: Yes. OD-1182 was delivered 4 days ago and electronics have a 7 day return window.
step_limit after 3 steps: 3: search_web({'q': 'return policy'}) -> {'error': "unknown tool search_web. Available: ['get_order', 'refund_policy']"}
```

To use a real model replace the scripted model with a call to a provider. The loop below uses the OpenAI Python SDK and chat completions with tools. It needs an API key so it is shown without output. The structure is the same: call the model and run any tool calls and add their results with the matching tool_call_id and repeat.

```python
import json

from openai import OpenAI

client = OpenAI()
MODEL = "gpt-4.1-mini"

TOOL_SPECS = [
    {
        "type": "function",
        "function": {
            "name": "get_order",
            "description": "Look up an order by ID",
            "parameters": {
                "type": "object",
                "properties": {"order_id": {"type": "string"}},
                "required": ["order_id"],
            },
        },
    }
]
TOOLS = {"get_order": lambda order_id: {"order_id": order_id, "status": "delivered"}}


def run_agent(goal, max_steps=6):
    messages = [{"role": "user", "content": goal}]
    for _ in range(max_steps):
        response = client.chat.completions.create(model=MODEL, messages=messages, tools=TOOL_SPECS)
        message = response.choices[0].message
        if not message.tool_calls:
            return message.content
        messages.append(message)
        for call in message.tool_calls:
            args = json.loads(call.function.arguments)
            result = TOOLS[call.function.name](**args)
            messages.append({"role": "tool", "tool_call_id": call.id, "content": json.dumps(result)})
    return "Stopped at the step limit."


if __name__ == "__main__":
    print(run_agent("What is the status of order OD-1182?"))
```

### 7.2 Code explanation

- Tool groups a name and a description and a function. The description is what a real model reads to decide when to use the tool.
- SingleAgent.run builds the history and loops up to max_steps. Each turn asks the model for a decision.
- An answer decision ends the run with stop_reason answered. A tool decision is recorded in the history and the tool runs.
- call_tool never raises. A missing order becomes an error observation and the model can try something else on the next turn as it does in step 3.
- An unknown tool name returns the list of real tools so the model can correct itself.
- The second run hits the step limit and returns a polite message with stop_reason step_limit instead of looping forever.

### 7.3 Best coding practices

- Keep the tool list short and give each tool a clear description and argument schema.
- Return tool errors as observations instead of crashing the loop.
- Always set a step limit and a token or time budget.
- Trim or summarise large tool outputs before adding them to the history.
- Return the stop reason and the trace together with the answer.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain create_agent: a ready made tool calling agent loop built on LangGraph.
- LangGraph: lets you write the loop yourself as a graph with a model node and a tool node. It raises GraphRecursionError when a run passes its recursion_limit.
- OpenAI Agents SDK: an Agent with tools and a Runner that runs the loop with a max_turns setting.
- Provider SDKs such as openai and anthropic: tool calling APIs for building the loop by hand as in the example above.

### 8.2 Frameworks

LangGraph and AutoGen in Module 8 both support single agents as well as teams. LangGraph gives the most control over the loop and its state. Higher level frameworks hide the loop behind one function call which is quick to start with but harder to debug.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse record each turn with its model input and output and tool call. They are the main debugging tool for agents.

### 8.4 When to use each

Use a fixed workflow from Module 2 when the steps are known. Use a single agent when the steps depend on results and one set of tools and one prompt can cover the task. Move to multiple agents only when one agent's prompt and tool list become too large to work well.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles tasks whose steps cannot be planned in advance.
- All context stays in one history so nothing is lost between agents.
- Much simpler to build and trace and evaluate than a multi-agent system.

### 9.2 Drawbacks

- Cost and latency vary per request because the number of turns varies.
- The history grows every turn and can hit the context limit on long tasks.
- One prompt and one tool list can become overloaded when the task covers many unrelated areas.

### 9.3 Trade-offs

A single agent trades the predictability of a workflow for flexibility and trades the specialisation of multiple agents for simplicity. For most tasks this middle ground is the right starting point.

### 9.4 Common mistakes

- Jumping to a multi-agent system before one agent has been tried and measured.
- Running the loop without a step limit.
- Letting a tool exception crash the run instead of returning it as an observation.
- Giving the agent twenty tools with vague descriptions so it picks the wrong one.
- Pasting huge raw tool outputs into the history.

---

## 10. Best Practices

### 10.1 Industry standards

The public agent guides from Anthropic and OpenAI both recommend starting with a single agent and simple tools and adding more structure only when evaluation shows it is needed.

### 10.2 Optimization techniques

Improve tools before adding agents. Clear tool names and descriptions and helpful error messages often fix more failures than a bigger prompt. Combine small tools that are always called together into one tool.

### 10.3 Performance recommendations

Track how many turns tasks need. Set the step limit a little above what good runs use. Cache tool results that do not change during a run so repeated lookups are cheap.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's post Building effective agents describes the augmented LLM: one model with retrieval and tools and memory. It recommends starting with simple designs and adding complexity only when it clearly helps.

### 11.2 OpenAI Agents SDK

The OpenAI Agents SDK runs an agent in a loop until it produces a final output. The Runner accepts a max_turns setting and raises an error when the limit is exceeded.

### 11.3 Cognition

Cognition the company behind the Devin coding agent wrote a public post titled Don't Build Multi-Agents. It argues that a single agent with one continuous context is often more reliable than several agents that share context poorly.

### 11.4 Claude Code

Claude Code runs a main agent loop in the terminal. The model reads files and runs commands and edits code and decides the next step from the results.

### 11.5 SWE-agent

SWE-agent is an open source research project from Princeton. It showed that one agent with a carefully designed set of file viewing and editing tools can solve real GitHub issues from the SWE-bench benchmark.

### 11.6 LangChain

LangChain's create_agent builds a standard tool calling loop on top of LangGraph. It is a common starting point for single agents in Python.

### 11.7 Production architecture

A typical production setup runs the agent loop inside an API service with a run ID. Every turn is traced. The run state is checkpointed. Limits on steps and tokens and time are enforced in code. Risky tools require approval.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a single agent for a college library that can search the catalogue and check a student's issued books and renew a book.

### 12.2 Step-by-step implementation

1. Write three tools as Python functions with clear names and docstrings.
2. Write the agent loop with a scripted model first so you can test it offline.
3. Add a step limit and a repeated call check and error observations for tool failures.
4. Swap the scripted model for a real tool calling model and run ten sample questions.
5. Read the traces and improve the tool descriptions where the model picked the wrong tool.

### 12.3 Production-ready approach

For production add tracing and checkpoints and per run budgets. Require confirmation before the renew tool runs. Build a small evaluation set of questions with expected tool sequences and run it after every prompt or model change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a loop that never ends because the model keeps calling the same tool. Another is a crash when the model sends arguments with a wrong name or type. A third is a silent failure when a tool error is swallowed and the model answers from nothing.

### 13.2 Debugging techniques

Read the trace turn by turn. Check the exact tool call the model made and the exact observation it got back. Most bad runs come from a confusing tool description or an unclear error message or a tool result that was too large.

### 13.3 Monitoring

Track turns per run and tokens per run and the share of runs that end at the step limit. Track the tool error rate per tool. A sudden change after a model upgrade is a signal to rerun your evaluation set.

### 13.4 Logging

Log the run ID and every model decision and tool call with arguments and result size and the stop reason. Mask personal data such as phone numbers before logging.

### 13.5 Security

The model chooses tool arguments so treat them as untrusted input. Validate them against the schema and check permissions such as whether this user may see this order. Tool results from web pages or emails can contain prompt injection so never let them unlock new permissions. Put destructive or payment tools behind human approval.

### 13.6 Cost optimization

Each turn resends the history so long runs get expensive. Trim old tool results and use a smaller model for simple tasks and stop early when the answer is ready. The step limit is also a cost limit.

---

## 14. Summary

### 14.1 Key takeaways

- A single agent is one model in a loop choosing tool calls until it answers.
- The model makes decisions and your code enforces guard rails.
- Return tool errors as observations so the model can recover.
- Every agent needs a step limit and a budget and a trace.

### 14.2 Important points to remember

- Start with one agent and good tools before adding more agents.
- Validate tool arguments and protect risky tools.
- Keep the history small by trimming large results.
- The next lesson covers Multi-Agent Orchestration: several agents working toward one goal.

### 14.3 Quick revision

Single-agent orchestration runs one model in a tool calling loop with clear stop rules and error handling and tracing. It is the simplest agent and the starting point for most systems. The next lesson covers Multi-Agent Orchestration where several agents with their own prompts and tools work on one goal.

