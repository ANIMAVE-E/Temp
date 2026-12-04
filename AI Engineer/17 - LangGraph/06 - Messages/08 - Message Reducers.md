# Message Reducers

*AI Engineer › LangGraph › Messages* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/message-reducers

Earlier topics in this module used add_messages without looking closely at what it does beyond appending. This topic covers it properly. It is more capable than plain operator.add and its full behavior matters as soon as a graph needs to update or delete specific messages.

A reducer is the function LangGraph uses to merge a node's returned value into the existing state field. add_messages is LangGraph's reducer built for message lists. It appends new messages like operator.add. It also checks ids: when an incoming message has the same id as one already in the list it replaces that message in place instead of adding a duplicate.

![add_messages appending new messages by default updating an existing one if the id matches](../images/message-reducers/1786083996195-14539929.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team added a review step after their drafting node. The reviewer node rewrote the draft AIMessage and returned it with the same id. Because the messages field used add_messages the history kept one corrected reply instead of showing both the draft and the final version. With operator.add the user would have seen two answers.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A plain append-only reducer cannot represent updating or removing an existing message only ever adding new ones that is not enough for use cases like streaming replies or correcting an earlier message.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> add_messages supports appending updating by id and removing messages covering the full range of behavior a real conversation history needs.

---

## 2. Core Concepts

### 2.1 Appending the default behavior

When a message's id matches nothing in the list add_messages appends it. If a message has no id at all add_messages gives it a new unique id first. It also converts shorthand like ("human", "hi") tuples and dicts into proper message objects.

### 2.2 Updating by matching id

If an incoming message's id matches an existing message in the list add_messages replaces that existing message in place instead of adding a duplicate.

### 2.3 Removing with RemoveMessage

RemoveMessage(id=...) from langchain_core.messages is a special marker. When add_messages sees it the message with that id is deleted from the list. The id must exist or add_messages raises a ValueError. To wipe the whole history use the constant REMOVE_ALL_MESSAGES from langgraph.graph.message as the id.

### 2.4 Why this matters for streaming and corrections

A review step that fixes a reply and a node that deletes old messages to keep the history short both need to change messages that already exist. Plain append can never do that. The id matching in add_messages is what makes it possible.

| Scenario | add_messages Behavior |
|---|---|
| New message with no matching id | Appended to the list |
| Message with no id | Given a new unique id and appended |
| Message with a matching id | Replaces the existing message in place |
| RemoveMessage with a matching id | Deletes that message |
| RemoveMessage with an unknown id | Raises ValueError |
| RemoveMessage(id=REMOVE_ALL_MESSAGES) | Clears the whole list |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using add_messages fully**
> 
> - Use Annotated[list, add_messages] for the messages field or use MessagesState.
> - Return a new message to append it.
> - Return a message that reuses an existing id to replace that message.
> - Return RemoveMessage(id=...) to delete a message or RemoveMessage(id=REMOVE_ALL_MESSAGES) to clear them all.

![A new message either finding a matching id and replacing in place or not matching and getting appended](../images/message-reducers/1786083998599-627593692.png)

---

## 4. Architecture & System Design

### 4.1 Removing a message

RemoveMessage acts as a special marker telling add_messages to delete a specific message identified by its id during the merge step.

![RemoveMessage a special marker deleting a message by id during merge](../images/message-reducers/1786084000336-787939717.png)

---

## 5. Examples

### 5.1 A simple example

Nodes delete messages by returning RemoveMessage markers. This node keeps only the last two messages of a support chat.

```python
from langgraph.graph import MessagesState, StateGraph, START, END
from langchain_core.messages import HumanMessage, AIMessage, RemoveMessage

def keep_last_two(state: MessagesState) -> dict:
    old = state["messages"][:-2]
    return {"messages": [RemoveMessage(id=m.id) for m in old]}

builder = StateGraph(MessagesState)
builder.add_node("keep_last_two", keep_last_two)
builder.add_edge(START, "keep_last_two")
builder.add_edge("keep_last_two", END)
graph = builder.compile()

history = [
    HumanMessage(content="Hi"),
    AIMessage(content="Hello! How can I help?"),
    HumanMessage(content="Track order 5521"),
    AIMessage(content="Order 5521 is out for delivery."),
]
result = graph.invoke({"messages": history})
print([m.content for m in result["messages"]])
```

```text
['Track order 5521', 'Order 5521 is out for delivery.']
```

The node did not return a new list. It returned two RemoveMessage markers and add_messages applied them. When you trim this way make sure you do not separate an AIMessage that has tool_calls from the ToolMessage results that follow it because most providers reject that history.

### 5.2 A slightly bigger example

A reducer is just a function that takes the old value and the update and returns the new value. You can write your own and still reuse add_messages inside it. This one caps the history at the last three messages. The same code also shows REMOVE_ALL_MESSAGES and the error for an unknown id.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages, REMOVE_ALL_MESSAGES
from langchain_core.messages import HumanMessage, AIMessage, RemoveMessage

def add_and_cap(left: list, right: list, limit: int = 3) -> list:
    merged = add_messages(left, right)
    return merged[-limit:]

class State(TypedDict):
    messages: Annotated[list, add_and_cap]

history = []
for i in range(1, 6):
    history = add_and_cap(history, [HumanMessage(content=f"message {i}")])
print([m.content for m in history])

history = add_messages(history, [RemoveMessage(id=REMOVE_ALL_MESSAGES), AIMessage(content="Fresh start")])
print([m.content for m in history])

try:
    add_messages(history, [RemoveMessage(id="does-not-exist")])
except ValueError as error:
    print("ValueError:", error)
```

```text
['message 3', 'message 4', 'message 5']
['Fresh start']
ValueError: Attempting to delete a message with an ID that doesn't exist ('does-not-exist')
```

A capping reducer deletes old messages for good. If you only want to send fewer messages to the model but keep the full record use trim_messages inside the model node instead as shown in the Message History topic.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content moderation chatbot needed to retract a message it had generated once a stricter safety check flagged it after the fact. Using RemoveMessage with that message's id cleanly removed it from the conversation history rather than leaving a wrong or unsafe reply visible.

---

## 6. Code Implementation

add_messages can be called directly as a normal function. Here a message is replaced by reusing its id so no duplicate is created.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import AIMessage

class State(TypedDict):
    messages: Annotated[list, add_messages]

initial = {"messages": [AIMessage(content="Draft answer", id="reply-1")]}
updated_messages = add_messages(
    initial["messages"],
    [AIMessage(content="Final, corrected answer", id="reply-1")],
)

print("Total messages:", len(updated_messages))
print("Content:", updated_messages[0].content)
```

```text
Total messages: 1
Content: Final, corrected answer
```

---

## 7. Libraries & Ecosystem

- langgraph.graph.message.add_messages the reducer covered in this topic.
- langchain_core.messages.RemoveMessage the marker for deleting a message by id.
- langgraph.graph.message.REMOVE_ALL_MESSAGES the special id that clears the whole list.
- Your own reducer functions which can wrap add_messages to add rules such as a size cap.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Supports appending updating and removing covering the full range of real conversation history needs.
- Enables clean streaming support updating an in-progress message rather than duplicating it token by token.
- Purpose-built for LangGraph's message classes more capable than a generic reducer like operator.add.

### 8.2 Limitations

- Relies on messages having consistent correctly set id values an easy detail to overlook.
- A bug causing an unintended id collision could accidentally overwrite a message that should have been kept separate.

### 8.3 Alternatives to consider

For a genuinely simple append-only messages field with no need for updates or removal plain operator.add used in earlier modules remains a valid simpler choice.

---

## 9. Best Practices

- Default to add_messages over operator.add for any conversational messages field for its fuller feature set.
- Set explicit consistent id values whenever a message might need to be updated or removed later.
- Test update and removal behavior directly confirming ids match correctly before relying on this in production.

---

## 10. Real Company Usage

Token streaming in LangGraph covered in Module 13 does not rewrite state for each token. Tokens arrive through stream_mode="messages" and the finished AIMessage is written to state once with add_messages. Update by id is used when a later node edits an existing message such as a review or moderation step.

Human in the loop flows in Module 12 use the same rule. When a person edits a message through graph.update_state the edited message keeps its original id so add_messages replaces it instead of appending a second copy.

Deleting old messages with RemoveMessage inside a node is the pattern shown in LangGraph's own documentation for keeping short-term memory small. Module 10 Memory builds on it with summarisation.

---

## 11. Hands-on Project

Here is a working example combining an update and a removal using add_messages directly.

```python
from langgraph.graph.message import add_messages
from langchain_core.messages import AIMessage, HumanMessage, RemoveMessage

history = [
    HumanMessage(content="Hello", id="msg-1"),
    AIMessage(content="Draft reply", id="msg-2"),
]

# Update the draft reply in place
history = add_messages(history, [AIMessage(content="Polished final reply", id="msg-2")])
print("After update:", [m.content for m in history])

# Now remove the human greeting entirely
history = add_messages(history, [RemoveMessage(id="msg-1")])
print("After removal:", [m.content for m in history])
```

Run this script and compare with the output below. The first call replaced the draft in place without a duplicate. The second call removed the greeting with RemoveMessage so only the polished reply remains.

```text
After update: ['Hello', 'Polished final reply']
After removal: ['Polished final reply']
```

---

## 12. Production Tips & Debugging

- Set explicit ids on messages you plan to update or delete and keep them unique.
- Catch the ValueError from RemoveMessage with an unknown id or check the id exists first.
- When deleting old messages keep AIMessage tool calls and their ToolMessage results together.

> **Common mistake**
> 
> Assuming operator.add and add_messages behave identically missing that add_messages also supports in-place updates and removal by id features a plain append-only reducer like operator.add cannot provide at all.

---

## 13. Summary

add_messages is LangGraph's full-featured reducer for message lists supporting appending in-place updates by id and removal through RemoveMessage.

- It is the standard recommended reducer for any conversational messages field.
- Its id-matching behavior enables streaming and message correction features plain operator.add cannot support.
- This completes the Messages module. The next module LLM Integration covers connecting LangGraph to language models in much greater depth.

