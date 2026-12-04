# ReAct

*AI Engineer › LangGraph › Planning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/react

Plan and Execute wrote the whole plan before acting. ReAct is the reactive alternative. The good news is that you have already built it. The tool calling loop from Module 9 where the model calls a tool and sees the result and decides again is a ReAct agent. This topic gives that loop its proper name and looks at how to design and control it.

The name comes from Reasoning and Acting. It was introduced in the paper ReAct: Synergizing Reasoning and Acting in Language Models by Yao et al. (2022). The model reasons about what to do and takes one action and observes the result and then reasons again. There is no upfront plan. In LangGraph this is a model node plus a ToolNode joined by tools_condition which is the routing from Module 5's Tool Selection Routing topic and Module 9.

![Thought leading to action action leading to observation observation feeding back into another thought](../images/react/1786089262048-227486625.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support agent had to work out why a customer could not log in. Nobody could know the right checks in advance. If the account was suspended the next check was the suspension reason. If the account was active the next check was the login logs. A fixed plan would have guessed wrong half the time. A ReAct agent checked the account first and let that result decide the next tool call.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some tasks cannot be planned upfront because each result decides what to do next. Debugging and troubleshooting and open ended research are like this. A fixed plan either does useless steps or misses the step that matters.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ReAct chooses one step at a time based on everything observed so far. It handles tasks where the right next step is only clear after seeing the last result.

---

## 2. Core Concepts

### 2.1 Thought action observation repeat

In the original paper the model wrote its reasoning as text lines labelled Thought and Action and the framework added an Observation line with the tool result. Modern chat models do the same thing through native tool calling. The model returns an AIMessage with tool_calls. ToolNode runs the tool and adds a ToolMessage with the result. The model then sees the whole message history and decides again. The reasoning may be hidden inside the model rather than written out but the loop is the same.

### 2.2 This is already the tool-calling loop from Module 9

Every graph you built in Module 9 with bind_tools and ToolNode and tools_condition looping back to the model is a ReAct agent. tools_condition sends the flow to the tools node when the last AIMessage has tool calls and to END when it does not. LangChain also ships a ready made version. In LangChain 1.x use create_agent from langchain.agents. The older create_react_agent in langgraph.prebuilt still works but is deprecated in favour of create_agent.

### 2.3 No commitment to a fixed sequence

ReAct never commits to a sequence of steps. Every decision is made fresh from the full message history. This makes it adaptive but it also means the model can repeat itself or wander if the tools return unhelpful results.

### 2.4 Needs a stopping condition

A ReAct loop stops naturally when the model replies without tool calls. You also need a hard cap because a model can keep calling tools forever. In LangGraph pass recursion_limit in the invoke config. Each model call and each tool call counts as one step so a limit of 12 allows about five tool calls. When the limit is hit LangGraph raises GraphRecursionError which you should catch and turn into a helpful message. Do not rely on the default limit because it differs between LangGraph versions.

| Pattern | Decision timing | Best for |
|---|---|---|
| Plan and Execute | Full plan decided upfront | Tasks with a known shape |
| ReAct | Each step decided after the last observation | Investigation and troubleshooting |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow the ReAct loop**
> 
> - The model reads the message history and decides on an action.
> - If it calls a tool ToolNode runs it and appends a ToolMessage.
> - The model reads the new observation and decides again.
> - The loop ends when the model answers without tool calls or the recursion limit is reached.

![ReAct being exactly the tool-calling loop already built throughout Module 9](../images/react/1786089264024-573721012.png)

---

## 4. Architecture & System Design

### 4.1 Genuinely reactive step by step

ReAct only ever commits to the next step. That is its strength for unpredictable tasks and its weakness for long ones. Every loop sends the whole growing message history back to the model so cost grows with each step. Long runs need the context management ideas from Module 10 such as trimming or summarising old messages.

| Part | LangGraph piece | Job |
|---|---|---|
| Reason | Model node with bind_tools | Decide the next tool call or answer |
| Act | ToolNode | Run the requested tools |
| Observe | ToolMessage in MessagesState | Feed the result back to the model |
| Route | tools_condition | Go to tools or END |
| Cap | recursion_limit | Stop a loop that never ends |

---

## 5. Examples

### 5.1 A simple example

A ReAct graph that runs without an API key. FakeMessagesListChatModel returns a scripted tool call and then a final answer so you can watch the loop with real ToolNode and tools_condition.

```python
from langchain_core.language_models.fake_chat_models import FakeMessagesListChatModel
from langchain_core.messages import AIMessage
from langchain_core.tools import tool
from langgraph.graph import StateGraph, MessagesState, START
from langgraph.prebuilt import ToolNode, tools_condition

@tool
def get_weather(city: str) -> str:
    """Return the current weather for a city."""
    return f"{city}: 31 C and humid"

scripted_model = FakeMessagesListChatModel(responses=[
    AIMessage(content="", tool_calls=[{"name": "get_weather", "args": {"city": "Chennai"}, "id": "call_1"}]),
    AIMessage(content="It is 31 C and humid in Chennai so carry water."),
])

def call_model(state: MessagesState) -> dict:
    return {"messages": [scripted_model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode([get_weather]))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
graph = builder.compile()

result = graph.invoke({"messages": [("human", "How is the weather in Chennai?")]})
for m in result["messages"]:
    print(type(m).__name__, "|", m.content or m.tool_calls[0]["name"])
```

Output:

```text
HumanMessage | How is the weather in Chennai?
AIMessage | get_weather
ToolMessage | Chennai: 31 C and humid
AIMessage | It is 31 C and humid in Chennai so carry water.
```

The message list is the ReAct trace. The first AIMessage is the action. The ToolMessage is the observation. The last AIMessage has no tool calls so tools_condition ended the run.

### 5.2 A slightly bigger example

A model that never stops calling tools. Here the scripted model keeps searching logs. The recursion_limit of 10 stops the loop.

```python
from langchain_core.language_models.fake_chat_models import FakeMessagesListChatModel
from langchain_core.messages import AIMessage
from langchain_core.tools import tool
from langgraph.errors import GraphRecursionError
from langgraph.graph import StateGraph, MessagesState, START
from langgraph.prebuilt import ToolNode, tools_condition

@tool
def search_logs(query: str) -> str:
    """Search the service logs."""
    return "no match"

def stuck_call(i: int) -> AIMessage:
    return AIMessage(content="", tool_calls=[{"name": "search_logs", "args": {"query": "timeout"}, "id": f"call_{i}"}])

stuck_model = FakeMessagesListChatModel(responses=[stuck_call(i) for i in range(50)])

def call_model(state: MessagesState) -> dict:
    return {"messages": [stuck_model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode([search_logs]))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
graph = builder.compile()

try:
    graph.invoke({"messages": [("human", "Why is checkout slow?")]}, {"recursion_limit": 10})
except GraphRecursionError:
    print("Stopped after 10 steps: the agent kept calling search_logs")
```

Output:

```text
Stopped after 10 steps: the agent kept calling search_logs
```

Without the limit this agent would keep spending tokens on the same useless search. In production catch GraphRecursionError and return a message such as "I could not find the cause. Here is what I checked."

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Customer troubleshooting agents are a typical ReAct use. The agent checks account status first. Based on what it finds it looks at billing history or connectivity logs next. The path is different for each customer which no fixed plan could cover.

---

## 6. Code Implementation

A ReAct agent built from Module 9's pieces. MessagesState stores the conversation with the add_messages reducer. The recursion_limit caps the loop. You need an OpenAI API key to run it.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, MessagesState, START
from langgraph.prebuilt import ToolNode, tools_condition

@tool
def check_account_status(account_id: str) -> str:
    """Check whether an account is active or suspended."""
    return f"Account {account_id} is suspended"

@tool
def check_suspension_reason(account_id: str) -> str:
    """Check the reason an account was suspended."""
    return f"Account {account_id} was suspended for unpaid balance"

tools = [check_account_status, check_suspension_reason]
model = ChatOpenAI(model="gpt-4o-mini", temperature=0).bind_tools(tools)

def call_model(state: MessagesState) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")

react_agent = builder.compile()
result = react_agent.invoke(
    {"messages": [("human", "Why can't I access account ACC-501?")]},
    {"recursion_limit": 12},
)
print(result["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- bind_tools and ToolNode and tools_condition from Module 9 which are the ReAct machinery.
- MessagesState with the add_messages reducer to hold the thought action observation history.
- create_agent from langchain.agents as the ready made ReAct agent in LangChain 1.x. It replaces the deprecated create_react_agent.
- The recursion_limit config and GraphRecursionError for capping the loop.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles unpredictable tasks where each result decides the next step.
- Uses machinery you already built in Module 9.
- Adapts immediately to new information because nothing is fixed in advance.

### 8.2 Limitations

- No upfront plan so a human cannot review the steps before they run.
- Can loop or repeat tool calls so a recursion limit is required.
- Cost grows with every step because the full history is sent each time.

### 8.3 Alternatives to consider

When the overall shape of the task is known upfront the previous topic Plan and Execute gives more predictability. Many systems combine the two. A planner writes a few high level steps and each step runs as a small ReAct loop.

---

## 9. Best Practices

- Choose ReAct for tasks where each result decides the next step.
- Always set recursion_limit and catch GraphRecursionError.
- Write clear tool docstrings because the model chooses tools from them.
- Use MessagesState or create_agent rather than a hand written list reducer.

---

## 10. Real Company Usage

ReAct is the default loop in most agent frameworks. LangChain's create_agent and the OpenAI Agents SDK and many coding assistants run a model and tool loop of this kind until the model gives a final answer.

Most tool calling agents you have built since Module 9 are ReAct agents under another name.

Teams choose between ReAct and plan and execute based on how predictable the task is.

---

## 11. Hands-on Project

Here is a ReAct agent that needs two dependent tool calls. The second call needs the order ID that only the first call can find. The script prints each action and observation from the message history.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.errors import GraphRecursionError
from langgraph.graph import StateGraph, MessagesState, START
from langgraph.prebuilt import ToolNode, tools_condition

@tool
def find_order_id(customer_email: str) -> str:
    """Find the most recent order ID for a customer by email."""
    return "ORD-8842"

@tool
def check_order_status(order_id: str) -> str:
    """Check the shipping status of a specific order ID."""
    return f"Order {order_id} is out for delivery"

tools = [find_order_id, check_order_status]
model = ChatOpenAI(model="gpt-4o-mini", temperature=0).bind_tools(tools)

def call_model(state: MessagesState) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
react_agent = builder.compile()

try:
    result = react_agent.invoke(
        {"messages": [("human", "Where is the order for customer priya@example.com?")]},
        {"recursion_limit": 12},
    )
except GraphRecursionError:
    print("Agent did not finish within 12 steps")
else:
    for m in result["messages"]:
        if getattr(m, "tool_calls", None):
            print("Action:", m.tool_calls[0]["name"], m.tool_calls[0]["args"])
        elif m.type == "tool":
            print("Observation:", m.content)
    print("Answer:", result["messages"][-1].content)
```

Run this script with an OpenAI API key set. A typical run prints an Action for find_order_id and its Observation ORD-8842 then an Action for check_order_status with that ID and finally the answer. A fixed plan could not have filled in the order ID in advance. The ReAct loop found it and used it in the next step.

---

## 12. Production Tips & Debugging

- Always set recursion_limit and turn GraphRecursionError into a helpful reply.
- Log every action and observation so you can replay why the agent did what it did.
- Watch for the same tool being called with the same arguments repeatedly which signals a stuck loop.
- Trim or summarise long message histories to control cost.

> **Common mistake**
> 
> Forcing an investigation task into a rigid plan and execute structure. The upfront plan cannot know what each check will reveal. The opposite mistake is running a ReAct loop with no recursion limit and no handling for GraphRecursionError so a confused model can burn tokens until something else stops it.

---

## 13. Summary

ReAct decides one step at a time from the latest observation. It is the tool calling loop you built in Module 9 with a proper name.

- It suits unpredictable tasks where each result shapes the next step.
- Use MessagesState or create_agent and always cap the loop with recursion_limit.
- The next topic Reflection covers a model reviewing and improving its own output.

