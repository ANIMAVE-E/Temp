# Context Compression

*AI Engineer › LangGraph › Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/context-compression-2

Conversation Memory mentioned a simple fixed-size message window as a basic compression approach. This topic covers the subject properly since a genuinely long conversation eventually needs more thoughtful handling than just dropping old messages blindly.

Two main strategies exist: trimming simply dropping the oldest messages and summarizing condensing older messages into a shorter summary that preserves their important content while using far fewer tokens.

![A long conversation compressed before the model sees it fitting comfortably within context limits](../images/context-compression-2/1786085901833-282445473.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A tutoring agent's conversation grew past a hundred messages over a long study session and simple trimming started dropping genuinely important earlier context like a student's stated learning goal from message two. Switching to summarization instead preserved that goal in condensed form even as the raw messages themselves were dropped.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A conversation that grows long enough eventually exceeds a model's context length or becomes prohibitively expensive to send in full on every single turn but naive trimming risks losing genuinely important early context.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Context compression manages a long conversation's size while preserving its important content choosing between simple trimming and more thoughtful summarization based on what a use case genuinely needs.

---

## 2. Core Concepts

### 2.1 Trimming the simplest approach

Trimming keeps only the most recent part of a conversation using the trim_messages utility from langchain_core.messages. You give it a budget through max_tokens and a token_counter. Passing a model as the counter counts real tokens while passing len simply counts messages. It is fast and needs no model call but anything outside the window is lost entirely.

### 2.2 Summarizing preserving content in less space

Summarizing uses a model call to condense a batch of older messages into one short summary message preserving their important content while using far fewer tokens than the original.

### 2.3 Choosing between trimming and summarizing

Trimming fits a use case where old context genuinely stops mattering. Summarizing fits one where early context like a stated goal or constraint needs to stay available even as raw messages are dropped.

### 2.4 Running compression periodically not every turn

Compression especially summarization is typically run periodically like every N messages rather than on every single turn balancing cost against staying within reasonable size.

### 2.5 Trimming the prompt versus rewriting state

There are two places to compress. You can trim only the list you send to the model inside a node and leave the full history in state. Or you can rewrite the messages field itself so the checkpoint also shrinks. Rewriting state needs care because the add_messages reducer from Module 6 appends and merges by id. Returning a shorter list does not delete anything. To actually remove old messages you return RemoveMessage objects. RemoveMessage with the special id REMOVE_ALL_MESSAGES clears the whole list so the messages after it become the new history.

| Strategy | Tradeoff |
|---|---|
| Trimming | Fast simple but loses old context entirely |
| Summarizing | Preserves important content costs an extra model call |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow compressing a long conversation**
> 
> - Monitor message count or approximate token size as a conversation grows.
> - Once a threshold is crossed either trim the oldest messages or summarize them.
> - For summarization call a model to condense the older batch into one summary message.
> - Return RemoveMessage(id=REMOVE_ALL_MESSAGES) followed by the summary and the recent messages so the old ones are really replaced in state.

![Compression strategies trimming by dropping the oldest summarizing by condensing into fewer messages](../images/context-compression-2/1786085904024-469163525.png)

---

## 4. Architecture & System Design

### 4.1 The summarization flow

Old messages are sent to a model specifically to summarize them and the resulting short summary message replaces the many original messages going forward.

![Old messages a model call summarizing them one short summary message replacing many](../images/context-compression-2/1786085907265-957053396.png)

---

## 5. Examples

### 5.1 A simple example

Here is a working graph applying summarization-based compression to a growing conversation then answering with the compressed history. It uses a checkpointer so you can see that the saved state also shrinks.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages, REMOVE_ALL_MESSAGES
from langchain_core.messages import HumanMessage, SystemMessage, RemoveMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]

def compress_if_needed(state: State) -> dict:
    if len(state["messages"]) <= 6:
        return {}
    older = state["messages"][:-4]
    recent = state["messages"][-4:]
    summary_prompt = "Summarize the key facts and goals from this conversation in two sentences:\n"
    summary_prompt += "\n".join(f"{m.type}: {m.content}" for m in older)
    summary = model.invoke(summary_prompt)
    condensed = SystemMessage(content=f"Earlier conversation summary: {summary.content}")
    return {"messages": [RemoveMessage(id=REMOVE_ALL_MESSAGES), condensed, *recent]}

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("compress_if_needed", compress_if_needed)
builder.add_node("call_model", call_model)
builder.add_edge(START, "compress_if_needed")
builder.add_edge("compress_if_needed", "call_model")
builder.add_edge("call_model", END)

graph = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "runner-12"}}

history = [HumanMessage(content="I'm training for a marathon in October")]
history += [HumanMessage(content=f"Question {i} about training") for i in range(6)]
history.append(HumanMessage(content="What race am I training for again?"))

result = graph.invoke({"messages": history}, config=config)
print(result["messages"][-1].content)
print("Messages kept in the checkpoint:", len(graph.get_state(config).values["messages"]))
```

```text
system: You are a friendly running coach.
human: Four days.
ai: Then start with one long run and three easy runs.
human: What should I eat before a long run?
```

```
Run this script and check the final printed reply. The goal was stated in the very first message which falls inside the compressed portion. The summary kept it so the model can still answer the question about the marathon. The last line prints Messages kept in the checkpoint: 6 which is the summary plus four recent messages plus the new reply instead of nine.
```

The output shows the weakness of trimming. The goal from the first human message about the October marathon is gone. start_on="human" makes sure the kept history starts with a human turn which most chat models expect.

### 5.2 A slightly bigger example

A node summarizing older messages into one condensed summary and replacing them in state. The full code is in section 6.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A long-running therapy support chatbot summarized every twenty messages into a condensed running summary preserving key emotional themes and stated goals across a multi-week conversation while keeping the actual prompt size sent to the model manageable throughout.

---

## 6. Code Implementation

A node summarizing older messages into one condensed message once a conversation grows past six messages. The return value starts with RemoveMessage(id=REMOVE_ALL_MESSAGES) so the reducer clears the old list before adding the summary and the four recent messages.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages, REMOVE_ALL_MESSAGES
from langchain_core.messages import HumanMessage, SystemMessage, RemoveMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]

def compress_if_needed(state: State) -> dict:
    if len(state["messages"]) <= 6:
        return {}
    older = state["messages"][:-4]
    recent = state["messages"][-4:]
    summary_prompt = "Summarize the key points of this conversation in two sentences:\n"
    summary_prompt += "\n".join(f"{m.type}: {m.content}" for m in older)
    summary = model.invoke(summary_prompt)
    condensed = SystemMessage(content=f"Earlier conversation summary: {summary.content}")
    return {"messages": [RemoveMessage(id=REMOVE_ALL_MESSAGES), condensed, *recent]}

builder = StateGraph(State)
builder.add_node("compress_if_needed", compress_if_needed)
builder.add_edge(START, "compress_if_needed")
builder.add_edge("compress_if_needed", END)

graph = builder.compile()
long_history = [HumanMessage(content=f"message {i}") for i in range(10)]
result = graph.invoke({"messages": long_history})
print("Compressed message count:", len(result["messages"]))
print("First message type:", result["messages"][0].type)
```

This prints Compressed message count: 5 and First message type: system. Without the RemoveMessage line the same node would print 11. The reducer would keep all ten originals and simply append the summary at the end which compresses nothing and also places a system message after the conversation.

---

## 7. Libraries & Ecosystem

- langchain_core.messages.trim_messages a utility for count or token-based trimming with strategy include_system and start_on options.
- RemoveMessage and REMOVE_ALL_MESSAGES for deleting messages from state through the add_messages reducer from Module 6.
- Any LangChain chat model used to generate the condensed summary for the summarization approach.
- SummarizationMiddleware in LangChain 1.x which does this summarize-and-replace step automatically for agents built with create_agent.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps a long conversation's prompt size manageable controlling both cost and staying within context limits.
- Summarization specifically preserves important early context that simple trimming would lose entirely.
- Can be tuned to run only periodically balancing the extra summarization cost against conversation length.

### 8.2 Limitations

- Summarization adds an extra model call with its own latency and cost.
- A summary can still lose some nuance or detail present in the original raw messages.

### 8.3 Alternatives to consider

For genuinely important facts that should never be lost even through compression moving them explicitly into long-term memory from earlier in this module is more reliable than hoping a summary captures them.

---

## 9. Best Practices

- Use trimming for conversations where old context genuinely stops mattering summarizing when it does not.
- Run compression periodically not on every single turn balancing its own cost against conversation growth.
- Move genuinely critical facts into long-term memory explicitly rather than relying solely on a summary to preserve them.

---

## 10. Real Company Usage

Long-running conversational agents tutoring therapy support extended customer service sessions commonly rely on summarization-based compression to stay within reasonable cost while preserving important context.

Teams monitor both conversation length and compression quality periodically reviewing whether summaries genuinely preserve what later turns actually need.

Combining compression with explicit long-term memory for the most critical facts is a common more robust pattern than relying on summarization alone.

---

## 11. Hands-on Project

Here is a working graph applying summarization-based compression to a growing conversation then continuing the conversation using the compressed history.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, SystemMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]

def compress_if_needed(state: State) -> dict:
    if len(state["messages"]) <= 6:
        return {}
    older = state["messages"][:-4]
    recent = state["messages"][-4:]
    summary_prompt = "Summarize the key facts and goals from this conversation in two sentences:\n"
    summary_prompt += "\n".join(f"{m.type}: {m.content}" for m in older)
    summary = model.invoke(summary_prompt)
    condensed = [SystemMessage(content=f"Earlier conversation summary: {summary.content}")]
    return {"messages": condensed + recent}

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("compress_if_needed", compress_if_needed)
builder.add_node("call_model", call_model)
builder.add_edge(START, "compress_if_needed")
builder.add_edge("compress_if_needed", "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()

history = [HumanMessage(content="I'm training for a marathon in October")]
history += [HumanMessage(content=f"Question {i} about training") for i in range(6)]
history.append(HumanMessage(content="What race am I training for again?"))

result = graph.invoke({"messages": history})
print(result["messages"][-1].content)
```

Run this script and check the final printed reply. Despite the original goal being stated many messages earlier well within the compressed portion the summarization step preserved it letting the model correctly answer the final question about the marathon.

---

## 12. Production Tips & Debugging

- Review actual summary quality periodically confirming genuinely important context is not being lost during compression.
- Tune the compression threshold how many messages trigger compression based on real conversation length patterns.
- Consider moving truly critical facts into explicit long-term memory rather than relying entirely on a summary to preserve them reliably.

> **Common mistake**
> 
> Applying simple trimming to a use case where early conversation context genuinely matters for later turns silently losing important information the moment it falls outside the trimmed window instead of using summarization to preserve it in condensed form.

> **Common mistake**
> 
> Returning a shorter messages list from a node and expecting state to shrink. With the add_messages reducer that list is merged into the old one so nothing is removed. Use RemoveMessage to delete.

---

## 13. Summary

Context compression manages a growing conversation's size through trimming simple and fast but lossy or summarization preserving important content in far less space.

- Choose the strategy based on whether old context genuinely still matters for the use case.
- Run compression periodically and move truly critical facts into explicit long-term memory for reliability.
- The next topic Memory Retrieval covers how relevant stored memories are actually found and pulled into a given conversation.

