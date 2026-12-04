# Token Reduction

*AI Engineer › LangGraph › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/token-reduction

Prompt Optimization the previous topic trimmed the fixed system prompt itself. Token Reduction addresses a different growing part of the total token count Module 6's conversation history and Module 18's retrieved RAG context both of which naturally expand over a long conversation unless deliberately managed.

A prompt can be perfectly optimized and a conversation can still become expensive simply because it has run long enough to accumulate a large amount of history exactly the problem this topic solves.

![Token Reduction shrinks conversation history and context the fixed prompt itself untouched](../images/token-reduction/1786095215417-61550959.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A long-running support conversation exactly Module 6's message history pattern accumulated dozens of back-and-forth exchanges over an hour and the cost of each subsequent LLM call kept growing since every call resent the entire ever-longer conversation history. Applying Module 10's context compression summarizing older exchanges rather than sending every raw message kept the token count roughly flat for the rest of the conversation regardless of how much longer it continued.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A conversation's history and retrieved context grow over time and resending the entire ever-larger accumulation with every single call makes cost climb unboundedly the longer a conversation continues.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Token reduction keeps conversation history and retrieved context bounded through summarization or truncation preventing cost from climbing unboundedly as a conversation grows longer.

---

## 2. Core Concepts

### 2.1 Summarizing older history exactly Module 10

Module 10's context compression already established summarizing older exchanges rather than keeping every raw message this topic frames that same technique explicitly as a performance and cost optimization.

### 2.2 Truncating retrieved RAG context

Module 18's retrieval can return more chunks than needed. Keeping only the top few most relevant ones directly cuts the tokens spent on context. With a LangChain vector store this is the k setting for example vector_store.as_retriever(search_kwargs={"k": 3}).

### 2.3 A sliding window over recent messages

Keeping only the most recent messages in full bounds history size however long a conversation runs. LangChain's trim_messages does this by token budget rather than message count. Use start_on="human" so the kept window never begins with an AI reply or a tool result whose request was cut off and include_system=True so the system prompt is always kept.

### 2.4 The tradeoff against losing genuine context

Every reduction technique risks losing information the model might need the right balance depends on testing against Module 26's regression suite exactly like the previous topic's prompt trimming.

| Growing Source | Reduction Technique |
|---|---|
| Conversation history Module 6 | Summarization or a sliding window Module 10 |
| Retrieved context Module 18 | Keeping only the top few most relevant chunks |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow keeping token usage bounded over a long conversation**
> 
> - Monitor conversation history length as it accumulates exactly Module 6's message history.
> - Once it exceeds a reasonable threshold summarize older exchanges exactly Module 10's compression pattern.
> - Limit retrieved RAG context to only the top few most relevant chunks from Module 18.
> - Verify against Module 26's tests that reduction has not lost needed information.

![A growing conversation with climbing history tokens summarized or truncated to keep context bounded and cost flat](../images/token-reduction/1786095217534-558083059.png)

---

## 4. Architecture & System Design

### 4.1 A bound on otherwise unbounded growth

Without this topic's deliberate management both conversation history and retrieved context grow without any natural ceiling this topic imposes one explicitly.

---

## 5. Examples

### 5.1 A simple example

A sliding window with trim_messages. Forty turns of history are cut to the newest turns that fit a 120 token budget while the system prompt stays.

```python
from langchain_core.messages import AIMessage, HumanMessage, SystemMessage, trim_messages
from langchain_core.messages.utils import count_tokens_approximately

history = [SystemMessage("You are a support agent for a bank in India.")]
for i in range(1, 21):
    history.append(HumanMessage(f"Question {i} about my savings account"))
    history.append(AIMessage(f"Answer {i} with the details you asked for"))

trimmed = trim_messages(
    history,
    strategy="last",
    token_counter=count_tokens_approximately,
    max_tokens=120,
    start_on="human",
    include_system=True,
)

print(f"Messages: {len(history)} -> {len(trimmed)}")
print(f"Approx tokens: {count_tokens_approximately(history)} -> {count_tokens_approximately(trimmed)}")
print("First kept turn:", trimmed[1].content)
```

Output:

```text
Messages: 41 -> 7
Approx tokens: 587 -> 103
First kept turn: Question 18 about my savings account
```

### 5.2 A slightly bigger example

Summarizing older messages into a running summary kept in graph state as in Module 10 rather than dropping them. The summary is only updated when history grows past a limit and the old messages are removed from state with RemoveMessage. The full graph is the hands-on project in section 11.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support product capped every conversation's history at the most recent fifteen exchanges plus one running summary of everything older keeping token cost per call roughly flat even for conversations that ran for hours while Module 26's regression tests confirmed the model still answered correctly using only that bounded context.

---

## 6. Code Implementation

Bounding conversation history with a window of recent messages plus a summary of older ones reusing Module 10's compression pattern. get_buffer_string turns message objects into plain Human: and AI: lines for the summary prompt.

```python
from langchain_core.messages import SystemMessage, get_buffer_string
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-4o-mini")

def bound_history(messages: list, keep_recent: int = 10) -> list:
    if len(messages) <= keep_recent:
        return messages

    older = messages[:-keep_recent]
    recent = messages[-keep_recent:]

    summary = model.invoke(
        "Summarize this conversation in 2 to 3 sentences. Keep names, numbers and decisions.\n"
        + get_buffer_string(older)
    ).content

    return [SystemMessage(f"Earlier conversation summary: {summary}")] + recent
```

---

## 7. Libraries & Ecosystem

- tiktoken from the previous topic or count_tokens_approximately from langchain_core.messages.utils for measuring history and context size over time.
- trim_messages from langchain_core.messages for a token based sliding window that keeps the system prompt and starts on a human turn.
- RemoveMessage with LangGraph's add_messages reducer for deleting old messages from state once they are summarized.
- Module 10's context compression reused here explicitly as a token reduction technique.
- Module 18's retriever whose k setting directly controls how much RAG context is included per call.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps per-call cost roughly flat regardless of how long a conversation runs exactly this topic's real-life example.
- Prevents eventually exceeding a model's context window on a very long conversation.
- Combines summarization Module 10's technique with a simple sliding window for a balanced approach.

### 8.2 Limitations

- Summarizing or truncating risks losing detail the model might need later in the conversation.
- Adds a small extra summarization call itself a real tradeoff against the token savings it produces.

### 8.3 Alternatives to consider

For reducing the fixed system prompt itself rather than growing conversation history the previous topic's Prompt Optimization addresses a different complementary part of the total token count.

---

## 9. Best Practices

- Set a reasonable sliding window size balancing genuine context retention against token cost.
- Reuse Module 10's compression technique for summarizing older history rather than dropping it entirely.
- Limit Module 18's retrieval to only the top few relevant chunks not every result returned.

---

## 10. Real Company Usage

Long-running conversational products commonly bound their history with a sliding window plus summarization exactly Module 10's pattern applied here as a cost control keeping per-call cost roughly flat.

Teams tune Module 18's retrieval top-k parameter carefully balancing genuine answer quality against the token cost of including too much retrieved context.

Verifying reduced context against Module 26's regression suite before deploying is considered essential confirming genuine information was not lost in the process.

---

## 11. Hands-on Project

Here is a LangGraph chat graph that keeps a running summary in state. After each reply it checks the message count and once there are more than six messages it folds the older ones into the summary and removes them with RemoveMessage. An InMemorySaver checkpointer keeps the conversation across ten turns. It needs an OpenAI API key.

```python
from langchain_core.messages import HumanMessage, SystemMessage, RemoveMessage, get_buffer_string
from langchain_core.messages.utils import count_tokens_approximately
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-4o-mini")
KEEP_RECENT = 6

class State(MessagesState):
    summary: str

def respond(state: State) -> dict:
    context = state["messages"]
    if state.get("summary"):
        context = [SystemMessage(f"Summary of the earlier conversation: {state['summary']}")] + context
    print(f"Sending {len(context)} messages, about {count_tokens_approximately(context)} tokens")
    return {"messages": [model.invoke(context)]}

def should_summarize(state: State) -> str:
    return "summarize" if len(state["messages"]) > KEEP_RECENT else END

def summarize(state: State) -> dict:
    older = state["messages"][:-KEEP_RECENT]
    prompt = (
        f"Current summary: {state.get('summary', 'none')}\n"
        "Extend the summary with the messages below. Keep names, numbers and decisions.\n"
        + get_buffer_string(older)
    )
    new_summary = model.invoke(prompt).content
    return {"summary": new_summary, "messages": [RemoveMessage(id=m.id) for m in older]}

builder = StateGraph(State)
builder.add_node("respond", respond)
builder.add_node("summarize", summarize)
builder.add_edge(START, "respond")
builder.add_conditional_edges("respond", should_summarize, ["summarize", END])
builder.add_edge("summarize", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "support-42"}}
graph.invoke({"messages": [HumanMessage("Hi, my order number is 12345")]}, config)
for i in range(1, 10):
    graph.invoke({"messages": [HumanMessage(f"Follow-up question {i}")]}, config)

final = graph.get_state(config).values
print(len(final["messages"]), "messages kept in state")
print("Summary:", final["summary"][:80])
```

The printed line shows the context sent to the model growing for the first few turns and then holding at about eight messages: the summary the six kept messages and the new question. The token count stays nearly flat from then on while the checkpoint keeps only six messages plus the summary. Without this the tenth turn would send all nineteen messages of the conversation. The order number from the first turn survives because the summary prompt asks the model to keep names numbers and decisions.

---

## 12. Production Tips & Debugging

- Measure token count over the course of a long conversation confirming it stays bounded.
- Test summarized context against Module 26's regression suite confirming the model still answers correctly using only the reduced information.
- Never cut a window between an AI message that requested a tool and the ToolMessage that answers it. Most providers reject a tool result whose request is missing.
- Update the summary only when history passes a limit rather than on every turn so the extra summarization call stays rare.
- Tune the sliding window size and Module 18's retrieval k together since both share the same context budget.

> **Common mistake**
> 
> Summarizing conversation history but never testing whether the model still answers correctly using only the summary silently losing a specific detail a user mentioned early on that the summary happened to omit.

---

## 13. Summary

Token reduction keeps conversation history and retrieved context bounded through summarization or truncation preventing cost from climbing unboundedly as a conversation grows longer.

- It reuses Module 10's compression technique and tunes Module 18's retrieval top-k rather than touching the fixed system prompt itself.
- It complements the previous topic's Prompt Optimization together addressing every major source of token cost in a graph.
- The next topic Graph Optimization addresses a structural angle streamlining the graph's own nodes and edges rather than the tokens flowing through them.

