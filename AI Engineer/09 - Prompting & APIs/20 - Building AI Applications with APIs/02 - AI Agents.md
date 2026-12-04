# AI Agents

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/ai-agents

The previous lesson covered chatbots which reply to one message at a time. This lesson covers AI agents. An agent is built with the same LLM APIs but it works toward a goal over several steps. It decides which tool to call reads the result and decides again until the job is done.

![A goal given to an AI-powered application an AI agent built with an API planning and taking actions toward it resulting in the goal accomplished through a sequence of model-driven steps](../images/ai-agents/1785915613727-69006871.png)

*This is exactly what an AI agent built with an API does: planning and taking a sequence of steps toward a goal not just replying once.*

---

## 1. Introduction

### 1.1 What is it?

An AI agent is a program where the LLM decides what to do next. You give it a goal and a set of tools. In a loop the model either asks your code to run a tool or gives a final answer. Your code runs the tool sends the result back and calls the model again. This loop of think act and observe is the ReAct pattern you met in the Advanced Prompting Techniques module now built with real tool calling.

### 1.2 Why does it exist?

Many real tasks need more than one reply. To answer "What will three nights at this hotel cost me in rupees?" the app must fetch an exchange rate and then do a calculation. To fix a bug it must read files run tests and edit code. A single API call cannot do that. An agent loop can.

### 1.3 Why should you learn it?

This lesson joins two things you already know: chatbots from the previous lesson and tool calling from the Function Calling and Tool Calling module. The pattern here is the core of coding assistants support bots that take actions and research tools. The later AI Agents and Tool Calling sub course goes much deeper into planning memory and agent design.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> You ask a travel assistant: plan a weekend in Goa under Rs 20,000. A good assistant does not answer in one go. It checks flight prices then hotel prices then adds them up and changes the plan if the total is too high. Each step depends on what the last step found. An AI agent works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team's chatbot could explain the refund policy but could not actually check an order or start a refund. Customers still had to wait for a human. Giving the bot tools such as get_order_status and create_refund plus an agent loop let it look up the order check the rules and complete the refund in one conversation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A chatbot replies once per message. Many goals need several dependent actions where step two needs the output of step one. An agent loop lets the model choose the next action based on real results instead of guessing them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Goal | The outcome the agent works toward such as answer this question or fix this bug |
| Tool | A function your code exposes to the model with a name description and JSON schema for its arguments |
| Tool call | The model's request to run a tool with specific arguments; your code runs it not the model |
| Observation | The tool's result which your code sends back to the model as a tool message |
| Agent loop | Call the model run any tool calls add the results and repeat until the model gives a final answer |
| Step limit | A maximum number of loop iterations so the agent cannot run forever |
| Planning | Breaking the goal into steps either up front or one step at a time inside the loop |

### 3.2 Fundamental principles

A chatbot maps one message to one reply. An agent maps one goal to a sequence of actions. The key difference is control flow. In a chatbot your code decides the flow. In an agent the model decides which tool to call next and when to stop while your code enforces limits and runs the tools safely.

![Chatbot covered previously replying to each message directly compared with an AI agent planning and taking multiple steps toward a broader goal](../images/ai-agents/1785915615808-179480861.png)

*This comparison shows exactly what makes an AI agent different: working toward a broader goal across multiple steps not just answering one message.*

### 3.3 Important components

- A model API that supports tool calling and does the reasoning at each step.
- Tool definitions with clear names descriptions and argument schemas.
- The tool functions themselves which run in your code and return results.
- A loop with a step limit that feeds each result back to the model.
- A message list that holds the goal tool calls and observations so the model sees what has happened so far.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send the goal plus the tool definitions to the model.
> - If the model returns a tool call run that tool with its arguments.
> - Append the tool call and its result to the messages.
> - Call the model again with the updated messages.
> - Stop when the model returns a final text answer or the step limit is reached.

### 4.2 Internal processing

Inside the loop the model never runs code itself. It returns a structured tool call such as get_exchange_rate with base USD and target INR. Your code runs the function and adds the result as a tool message linked by the tool call ID. On the next call the model sees that result and decides the next step. Planning can happen up front where the model writes a full plan first or step by step where it decides one action at a time. Most API built agents use the step by step style.

![Giving the agent a goal agent planning a sequence of steps agent calling tools and APIs to carry out each step agent continuing until the goal is reached or it stops](../images/ai-agents/1785915617613-606042821.png)

*This flow is exactly the practical process behind an AI agent working toward a goal instead of a single reply.*

### 4.3 Data flow

Data flows in a circle. The goal and tool schemas go to the model. A tool call comes back. Your code runs the tool and the observation goes back to the model with the full message history. The circle ends with a final answer which your application shows to the user.

![Building blocks of an API-built agent including a model API providing the reasoning capability tool definitions letting the agent take real actions and a loop repeating think and act until the goal is done](../images/ai-agents/1785915619438-759711439.png)

*Recognizing these building blocks together is exactly what a developer needs to build a real AI agent from API primitives.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In an application the agent loop sits in your backend. It holds the model client a registry of tools and the message list for the run. Tools wrap your real systems such as a database an internal API or a search service. The loop returns either the final answer or a clear message that it stopped at the step limit.

![An application needing to accomplish a multi-step goal model API and tools combined into an agent loop agent reasoning and calling tools repeatedly toward the goal application receiving the completed outcome or a clear stopping point](../images/ai-agents/1785915621089-781236246.png)

*This end-to-end view is exactly how an AI agent fits into a real application needing to accomplish a multi-step goal.*

### 5.2 Component interaction

- The next lesson covers RAG systems where a retrieval step grounds answers in documents. Retrieval can also be given to an agent as a tool.
- This lesson builds directly on tool definitions function schemas and tool execution from the Function Calling and Tool Calling module.
- Frameworks such as LangGraph and CrewAI in the Frameworks and Tools module wrap this same loop with state memory and multi agent support.

### 5.3 Scalability considerations

Agents are slower and costlier than single calls because each step is another model call with a growing message list. Set a step limit and a token or time budget per run. Run independent tool calls in parallel when the model asks for several at once and cache tool results that do not change often.

### 5.4 Where it fits in production

Production apps use agents for tasks that truly need several dependent actions: looking up and changing orders coding tasks research and data gathering. For a fixed sequence of steps a simple scripted workflow is cheaper and more predictable. That is covered in the AI Workflows lesson later in this module.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful lesson about agents is the step limit. This model is stuck: it keeps calling a search tool that finds nothing. The loop stops after three steps instead of running forever.

```python
def stuck_model(messages):
    return {"tool_call": {"name": "search", "arguments": {"query": "cheapest flight Delhi to Goa"}}}

def search(query):
    return "no results"

def run_agent(goal, model, max_steps=3):
    messages = [{"role": "user", "content": goal}]
    for step in range(1, max_steps + 1):
        reply = model(messages)
        if "content" in reply:
            return reply["content"]
        call = reply["tool_call"]
        result = search(**call["arguments"])
        print(f"step {step}: {call['name']} -> {result}")
        messages.append({"role": "tool", "content": result})
    return "Stopped: step limit reached without an answer."

print(run_agent("Find the cheapest flight from Delhi to Goa", stuck_model))
```

Output:
step 1: search -> no results
step 2: search -> no results
step 3: search -> no results
Stopped: step limit reached without an answer.

### 6.2 Intermediate example

A real agent loop with the OpenAI SDK and tool calling. The model decides when to call get_exchange_rate and when to answer. It needs an OPENAI_API_KEY. The rate is a fixed sample value for the demo.

```python
import json
from openai import OpenAI

client = OpenAI()

def get_exchange_rate(base, target):
    return {"USD:INR": 84.0}.get(f"{base}:{target}", "unknown pair")

tools = [{
    "type": "function",
    "function": {
        "name": "get_exchange_rate",
        "description": "Get the exchange rate from one currency to another.",
        "parameters": {
            "type": "object",
            "properties": {
                "base": {"type": "string"},
                "target": {"type": "string"},
            },
            "required": ["base", "target"],
        },
    },
}]
TOOL_FUNCTIONS = {"get_exchange_rate": get_exchange_rate}

def run_agent(goal, max_steps=5):
    messages = [{"role": "user", "content": goal}]
    for _ in range(max_steps):
        response = client.chat.completions.create(
            model="gpt-5-mini", messages=messages, tools=tools
        )
        msg = response.choices[0].message
        if not msg.tool_calls:
            return msg.content
        messages.append(msg.model_dump(exclude_none=True))
        for call in msg.tool_calls:
            args = json.loads(call.function.arguments)
            result = TOOL_FUNCTIONS[call.function.name](**args)
            messages.append({
                "role": "tool",
                "tool_call_id": call.id,
                "content": json.dumps(result),
            })
    return "Stopped: step limit reached."

print(run_agent("A hotel costs 120 USD per night. What do 3 nights cost in INR?"))
```

The model first returns a tool call for USD to INR. The loop runs it and sends back 84.0. The model then answers with the total of about Rs 30,240. Each tool message must carry the tool_call_id of the call it answers or the API rejects the request.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GitHub Copilot's coding agent is a public example. You assign it an issue and it works in a sandbox: it reads files runs tests edits code and repeats until it can open a pull request for a human to review. Under the hood this is the same loop of model call tool call and observation with strict limits and a human approval step at the end.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete agent loop that runs without an API key. A scripted model stands in for the LLM. It reads the tool results in the message list and decides the next step exactly as a real model would. Swap scripted_model for a real API call and the loop stays the same.

```python
import json

def get_exchange_rate(base, target):
    rates = {("USD", "INR"): 84.0, ("EUR", "INR"): 91.0}
    return rates[(base, target)]

def multiply(a, b):
    return a * b

TOOLS = {"get_exchange_rate": get_exchange_rate, "multiply": multiply}

def scripted_model(messages):
    results = [m["content"] for m in messages if m["role"] == "tool"]
    if len(results) == 0:
        return {"tool_call": {"name": "get_exchange_rate",
                              "arguments": {"base": "USD", "target": "INR"}}}
    if len(results) == 1:
        return {"tool_call": {"name": "multiply",
                              "arguments": {"a": 3 * 120, "b": results[0]}}}
    return {"content": f"Three nights cost about Rs {results[1]:,.0f}."}

def run_agent(goal, model, max_steps=5):
    messages = [{"role": "user", "content": goal}]
    for step in range(1, max_steps + 1):
        reply = model(messages)
        if "content" in reply:
            return reply["content"]
        call = reply["tool_call"]
        result = TOOLS[call["name"]](**call["arguments"])
        print(f"step {step}: {call['name']}({json.dumps(call['arguments'])}) -> {result}")
        messages.append({"role": "assistant", "tool_call": call})
        messages.append({"role": "tool", "content": result})
    return "Stopped: step limit reached."

if __name__ == "__main__":
    goal = "A hotel costs 120 USD per night. What do 3 nights cost in INR?"
    print("Final:", run_agent(goal, scripted_model))

# step 1: get_exchange_rate({"base": "USD", "target": "INR"}) -> 84.0
# step 2: multiply({"a": 360, "b": 84.0}) -> 30240.0
# Final: Three nights cost about Rs 30,240.
```

### 7.2 Code explanation

- TOOLS is the tool registry. The model can only ask for tools by name and your code decides what actually runs.
- scripted_model plays the LLM. Its second step uses the rate returned by the first tool which is the whole point of an agent: later steps depend on real results.
- run_agent is the loop. It stops on a final answer or when max_steps is reached.
- Every tool call and result is appended to messages so the model always sees the full history of what it has done.

### 7.3 Best coding practices

- Always set a maximum step limit and return a clear message when it is reached.
- Validate tool arguments before running a tool because the model can produce wrong or missing values.
- Return errors from tools as observations such as error: order not found so the model can recover instead of crashing the loop.
- Log every tool call its arguments its result and the step number.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI Python SDK: tool calling in Chat Completions and the Responses API plus the OpenAI Agents SDK for a ready made agent loop.
- Anthropic Python SDK: tool use with the Messages API.
- LangGraph and LangChain 1.x create_agent for agents with state and memory.
- CrewAI AutoGen and PydanticAI covered in the Frameworks and Tools module.

### 8.2 Frameworks

Frameworks give you the loop tool registry retries memory and tracing out of the box. Learn the hand written loop first as in this lesson. Then a framework becomes easy to understand and debug because you know what it is doing for you.

### 8.3 Tools

Tracing tools such as LangSmith Langfuse and the OpenTelemetry setup from the Observability lesson show each step of an agent run as a span. This is the fastest way to see why an agent took a wrong turn.

### 8.4 When to use each

Use a single LLM call when one reply is enough. Use a fixed workflow when the steps are known in advance. Use an agent only when the next step depends on results you cannot know ahead of time. Reach for a framework once you need memory persistence or several cooperating agents.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Agents handle goals that need several dependent actions which a single reply cannot do.
- They adapt to real results. If a tool returns an error the model can try a different approach.
- The same loop works for many tasks just by changing the tool set and system prompt.

### 9.2 Drawbacks

- Without a step limit an agent can loop for a long time and burn tokens.
- Behaviour is harder to predict and test than a fixed workflow because the model chooses the path.
- Each extra step adds latency and cost and errors can compound across steps.

### 9.3 Trade-offs

AI agents trade some predictability and simplicity for the ability to genuinely accomplish complex multi-step goals.

### 9.4 Common mistakes

- Not setting a maximum step limit.
- Using an agent for a task a single prompt or a fixed workflow could handle.
- Giving the agent too many tools with vague descriptions so it picks the wrong one.
- Letting the agent run actions with side effects such as payments or deletes without a confirmation step.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice follows the advice in Anthropic's Building Effective Agents guide: start with the simplest solution add agent loops only when needed keep tools few and well described set step limits and log every step.

### 10.2 Optimization techniques

Keep the tool set small and focused and write clear tool descriptions with examples of when to use each tool. Trim or summarise old observations so the message list does not grow without bound on long runs.

### 10.3 Performance recommendations

Build a test set of realistic goals and measure how often the agent reaches the right answer and how many steps it takes. Re run it after every prompt or tool change. Agent evaluation was introduced in the Agent Prompting module.

---

## 11. Real Company Usage

### 11.1 OpenAI: Agents SDK

OpenAI released the open source Agents SDK in 2025. It provides an agent loop tool calling handoffs between agents guardrails and tracing on top of its APIs.

### 11.2 Anthropic: Claude Code

Anthropic's Claude Code is an agentic coding tool. It reads files runs commands and edits code in a loop. Anthropic also published Building Effective Agents which explains when to use agents versus simple workflows.

### 11.3 Notion: Notion Agent

Notion 3.0 launched Notion Agent in 2025. It can take multi step actions across a workspace such as creating and updating pages and databases.

### 11.4 Expedia: Romie

Expedia introduced Romie an AI travel assistant in 2024 that helps plan trips and keeps track of changes to a booked itinerary.

### 11.5 Salesforce: Agentforce

Salesforce launched Agentforce in 2024. Companies use it to build agents that act on CRM data for tasks such as answering customer cases and qualifying sales leads.

### 11.6 GitHub: Copilot coding agent

GitHub's Copilot coding agent takes an assigned issue works on it in a cloud sandbox and opens a pull request for a human to review.

### 11.7 Production architecture

A typical production setup runs the agent loop in a backend service with a focused tool set strict step and cost limits human approval for risky actions and full tracing of every step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small expense agent that converts a bill in a foreign currency to INR and checks it against a budget using two or three tools.

### 12.2 Step-by-step implementation

1. Write tool functions such as get_exchange_rate multiply and check_budget.
2. Write a JSON schema for each tool.
3. Write the agent loop with a step limit that runs tool calls and appends results.
4. Test it with a scripted model first then switch to a real tool calling model.
5. Add a goal the agent cannot complete and confirm it stops cleanly at the step limit.

### 12.3 Production-ready approach

A production ready version validates every tool argument returns tool errors as observations caps steps tokens and time asks a human before any action with side effects and traces every step.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent repeating the same failed tool call. Often the tool returns an unclear error or none at all. Return a short clear error message as the observation so the model can change its approach.

### 13.2 Debugging techniques

When an agent misbehaves print or trace the full message list for that run. Look at the first step where the model chose a wrong tool or wrong arguments. The fix is usually a clearer tool description or system prompt.

### 13.3 Monitoring

Monitor success rate average steps per run tokens per run and how often the step limit is hit. A rise in step limit hits after a change is an early warning.

### 13.4 Logging

Log the goal every tool call with its arguments every result and the final answer under one run ID so a whole run can be replayed.

### 13.5 Security

Treat tool arguments as untrusted input. Validate them limit what each tool can access and require human confirmation for actions such as payments or deleting data. Text returned by tools such as web pages can contain prompt injection.

### 13.6 Cost optimization

Every step is another model call that resends the growing message list. Set step and token budgets use a smaller model for simple steps and cache tool results that do not change often.

---

## 14. Summary

### 14.1 Key takeaways

- An AI agent works toward a goal by letting the model choose tools in a loop and reacting to real results.
- Its building blocks are a tool calling model tool definitions tool functions and a loop that feeds results back.
- Step limits argument validation and logging are what make agents safe to run.

### 14.2 Important points to remember

- Your code runs tools. The model only asks for them.
- Send every tool result back with its tool_call_id.
- Prefer a simple workflow when the steps are known in advance.
- The next lesson covers RAG systems which ground answers in retrieved documents.

### 14.3 Quick revision

An AI agent combines a tool calling model a set of tools and a loop. The model picks an action your code runs it and the result goes back until the goal is met or the step limit is hit. The next lesson covers RAG systems which ground answers in retrieved documents.

