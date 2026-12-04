# Conversation Memory

*AI Engineer › LangGraph › Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/conversation-memory

Short-Term Memory and Long-Term Memory covered where information is stored. Conversation memory is the practical question that follows. For this turn right now what exactly do you send to the model? Usually it is a window of recent messages from the thread plus a few useful facts from the store.

This is a choice you make inside each conversational node and not a new storage system. The thread still keeps every message. The node builds a smaller view for the model from Module 6's Chat History and this module's Long-Term Memory.

![Recent messages and relevant long-term facts assembled into one prompt what the model actually sees this turn](../images/conversation-memory/1786085713757-89569361.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support agent sent the full conversation plus every stored fact about the user on every turn. Long chats grew to thousands of tokens per call and some went past the model's context limit. The team switched to a token-bounded window of recent messages plus only the facts that mattered. Cost per turn dropped sharply and answer quality stayed the same.

### 1.2 The business problem

> 💡 **The business problem**
> 
> The message list in a thread only grows. Sending all of it every turn makes each call slower and more expensive and long threads eventually exceed the context window and fail. Much of that old text is not relevant to the current question anyway.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Building the model's input on purpose each turn keeps cost and latency bounded and keeps the model focused on what matters now.

---

## 2. Core Concepts

### 2.1 Two sources feeding one prompt

Conversation memory combines short-term memory which is the recent messages in the current thread with long-term memory which is durable facts from the store. Together they form the input the model reads this turn.

### 2.2 A sliding window of recent messages

Instead of sending every message a node sends only the most recent ones. Count the window in tokens rather than messages where you can because one long message can cost more than ten short ones. Always start the window on a human message. A plain slice such as messages[-3:] can begin with a ToolMessage whose matching tool call was cut off and providers such as OpenAI reject that request.

### 2.3 Selecting relevant long-term facts

Not every stored fact is needed every turn. Read the facts that apply to this kind of conversation. A tutoring node needs the learning pace but not the delivery address.

### 2.4 This assembly happens fresh every turn

Conversation memory is not stored anywhere. Trimming inside the node changes only what the model sees. The full history stays in the thread's state. Deleting old messages from state is a separate step that Context Compression later in this module covers.

| Source | What It Contributes | How Much To Send |
|---|---|---|
| System prompt | Role and rules for the model | Always |
| Short-term memory | Recent messages from the current thread | A token-bounded window that starts on a human message |
| Long-term memory | Durable facts from the store | Only facts relevant to this conversation |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow assembling conversation memory**
> 
> - Read the thread's messages from state.
> - Trim them to a window with trim_messages so the window starts on a human message and fits a token budget.
> - Read the relevant facts for this user from the store.
> - Put the facts in a system message and add the window after it.
> - Call the model. Do this again on every turn.

![A long conversation only the most recent N messages sent](../images/conversation-memory/1786085715890-40077730.png)

---

## 4. Architecture & System Design

### 4.1 Two sources one combined view

The current thread gives the recent messages and the store gives facts about this user. The node joins them into one list each turn and the model sees nothing else.

![Short-term memory from this thread and long-term memory from this user combining into one view](../images/conversation-memory/1786085717469-969907033.png)

---

## 5. Examples

### 5.1 A simple example

A naive slice compared with trim_messages on a history that includes a tool call. The slice starts with an orphan ToolMessage. trim_messages with start_on="human" keeps the tool call and its result together. token_counter=len makes each message count as one so max_tokens works as a message limit here.

```python
from langchain_core.messages import HumanMessage, AIMessage, ToolMessage, SystemMessage, trim_messages

history = [
    HumanMessage(content="Hi I want to plan a Goa trip"),
    AIMessage(content="Sure. When are you going?"),
    HumanMessage(content="Next Friday. What is the weather?"),
    AIMessage(content="", tool_calls=[{"name": "get_weather", "args": {"city": "Goa"}, "id": "call-1"}]),
    ToolMessage(content="Goa: 31 C and humid", tool_call_id="call-1"),
    AIMessage(content="It will be about 31 C and humid."),
    HumanMessage(content="Suggest a beach for the evening"),
]

naive = history[-3:]
print("Naive slice starts with:", type(naive[0]).__name__)

window = trim_messages(
    history,
    max_tokens=5,
    token_counter=len,
    strategy="last",
    start_on="human",
)
print("trim_messages window:", [type(m).__name__ for m in window])

fact = SystemMessage(content="Known user preference: avoids crowded places")
assembled = [fact] + window
print("Sent to model:", len(assembled), "messages out of", len(history) + 1)

```

```text
Naive slice starts with: ToolMessage
trim_messages window: ['HumanMessage', 'AIMessage', 'ToolMessage', 'AIMessage', 'HumanMessage']
Sent to model: 6 messages out of 8
```

### 5.2 A slightly bigger example

A token budget instead of a message count. count_tokens_approximately estimates tokens without calling any API. include_system=True keeps the system message at the front.

```python
from langchain_core.messages import HumanMessage, AIMessage, SystemMessage, trim_messages
from langchain_core.messages.utils import count_tokens_approximately

messages = [SystemMessage(content="You are a friendly travel planner for Indian cities.")]
for day in range(1, 31):
    messages.append(HumanMessage(content=f"Day {day}: what should I see in Jaipur today?"))
    messages.append(AIMessage(content=f"On day {day} visit a fort in the morning and a bazaar in the evening."))
messages.append(HumanMessage(content="And what about food on my last day?"))

window = trim_messages(
    messages,
    max_tokens=200,
    token_counter=count_tokens_approximately,
    strategy="last",
    start_on="human",
    include_system=True,
)
print("Full history:", len(messages), "messages and about", count_tokens_approximately(messages), "tokens")
print("Window:", len(window), "messages and about", count_tokens_approximately(window), "tokens")
print("First two in window:", [type(m).__name__ for m in window[:2]])
print("Last message:", window[-1].content)

```

```text
Full history: 62 messages and about 1141 tokens
Window: 10 messages and about 179 tokens
First two in window: ['SystemMessage', 'HumanMessage']
Last message: And what about food on my last day?
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A tutoring assistant sends the last few exchanges of the current lesson plus one stored fact about the student's preferred pace. It does not send weeks of old chats or every stored preference.

---

## 6. Code Implementation

A node that builds its input from a trimmed window and one known preference. This code needs an OPENAI_API_KEY.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, SystemMessage, trim_messages
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]
    known_preference: str

def call_model(state: State) -> dict:
    recent_window = trim_messages(
        state["messages"],
        max_tokens=6,
        token_counter=len,
        strategy="last",
        start_on="human",
    )
    context = SystemMessage(content=f"Known user preference: {state['known_preference']}")
    response = model.invoke([context] + recent_window)
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()
result = graph.invoke({
    "messages": [HumanMessage(content="What snack do you recommend?")],
    "known_preference": "vegetarian",
})
print(result["messages"][-1].content)

```

```text
How about roasted makhana with a pinch of chaat masala? It is vegetarian and light.
```

The output above is a typical answer and the wording will vary.

---

## 7. Libraries & Ecosystem

- trim_messages from langchain_core.messages which keeps the last messages within a budget and can force the window to start on a human message.
- count_tokens_approximately from langchain_core.messages.utils for a quick token estimate. A model's own token counter is more exact.
- The Store from the previous topic for durable facts.
- ChatPromptTemplate from Module 8 if you prefer to build the system context with a template.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps token cost and latency bounded however long the thread gets.
- Avoids context window errors in long conversations.
- Needs no new storage because it only shapes the model's input.

### 8.2 Limitations

- A fixed window drops older context that may still matter such as a name given at the start.
- Choosing which long-term facts are relevant is an ongoing design call.
- Trimming hides old messages from the model but the state still grows.

### 8.3 Alternatives to consider

To keep the meaning of older messages instead of dropping them see Context Compression later in this module which covers summarising and removing old messages. To find relevant facts by meaning see Memory Retrieval.

---

## 9. Best Practices

- Build the model's input on purpose each turn instead of sending the full history.
- Budget in tokens and start the window on a human message.
- Start with a simple window and add summarisation only when users really lose context.
- Send only long-term facts that apply to the current conversation.

---

## 10. Real Company Usage

Most production chat agents send a bounded window of recent messages plus a few selected facts rather than an unbounded history. The LangGraph docs show trim_messages for exactly this.

Teams track prompt tokens per turn and use the window size as one of the main levers on cost.

Memory design usually starts with a simple window and grows more advanced only when real usage shows a need.

---

## 11. Hands-on Project

Here is a three-turn tutoring chat. Each turn reads the user's preferred pace from the store and sends a token-bounded window of the thread. The node prints how many messages it actually sends. This code needs an OPENAI_API_KEY.

```python
from dataclasses import dataclass
from langchain_core.messages import SystemMessage, trim_messages
from langchain_core.messages.utils import count_tokens_approximately
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.store.memory import InMemoryStore
from langgraph.runtime import Runtime

model = ChatOpenAI(model="gpt-4o-mini")
store = InMemoryStore()
store.put(("users", "user-1", "preferences"), "pace", {"value": "prefers short explanations with one example"})

@dataclass
class UserContext:
    user_id: str

def call_model(state: MessagesState, runtime: Runtime[UserContext]) -> dict:
    fact = runtime.store.get(("users", runtime.context.user_id, "preferences"), "pace")
    context = SystemMessage(content=f"You are a coding tutor. User preference: {fact.value['value'] if fact else 'none known'}")
    window = trim_messages(
        state["messages"],
        max_tokens=300,
        token_counter=count_tokens_approximately,
        strategy="last",
        start_on="human",
    )
    print(f"turn sends {len(window)} of {len(state['messages'])} messages")
    response = model.invoke([context] + window)
    return {"messages": [response]}

builder = StateGraph(MessagesState, context_schema=UserContext)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)
graph = builder.compile(checkpointer=InMemorySaver(), store=store)

config = {"configurable": {"thread_id": "lesson-1"}}
user = UserContext(user_id="user-1")
for question in ["Explain recursion", "Show it with factorial", "Now explain the base case again"]:
    result = graph.invoke({"messages": [("human", question)]}, config, context=user)
print(result["messages"][-1].content)

```

```text
turn sends 1 of 1 messages
turn sends 3 of 3 messages
turn sends 3 of 5 messages
The base case is the condition where the function stops calling itself. In factorial it is n == 0 which returns 1.
```

This is a typical run. The exact counts depend on how long the model's answers are. On the third turn the history passed the 300 token budget so the oldest exchange was left out while the window still started on a human message. The answer stays short because the stored pace preference was in the system message.

---

## 12. Production Tips & Debugging

- Log prompt tokens per turn to confirm the window stays within budget.
- Start with a simple token window before reaching for summarisation.
- Read long-term facts based on what the current turn needs.

> **Common mistake**
> 
> Slicing messages with a fixed index such as messages[-3:]. The slice can begin with a ToolMessage or an AIMessage that has tool calls but no results and the provider rejects the request. Use trim_messages with start_on="human" instead.

---

## 13. Summary

Conversation memory is the input you build each turn from a window of recent messages and the relevant long-term facts.

- It draws on Short-Term Memory and Long-Term Memory and is not a new storage system.
- Use trim_messages with a token budget and start_on="human".
- The next topic Persistent Memory covers making both short-term and long-term memory survive restarts.

