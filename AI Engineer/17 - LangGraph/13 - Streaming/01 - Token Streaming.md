# Token Streaming

*AI Engineer › LangGraph › Streaming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/token-streaming

Every graph example so far in this course used invoke and waited for the whole graph to finish before showing any result. This module covers streaming where LangGraph sends output as it is produced. We start with the most common case: token streaming where you watch a model's reply appear word by word as it generates.

This is genuinely what makes a chat interface feel responsive and alive rather than a long silent pause followed by an entire answer appearing all at once. Token streaming is the mechanism behind that familiar live-typing experience.

![A model generating token by token each token streamed immediately the user seeing words appear live](../images/token-streaming/1786087106925-847368931.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's chat application initially used invoke and users complained the assistant "felt slow" even though the actual total response time was reasonable. Switching to token streaming showing words appearing as they were generated made the exact same underlying response time feel dramatically faster since users saw immediate continuous progress.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Waiting silently for a complete response even a reasonably fast one feels slow and unresponsive to a real user compared to seeing immediate continuous progress as the answer is generated.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Token streaming makes a chat interface feel genuinely responsive showing a reply appearing live instead of a long silent wait followed by the entire answer at once.

---

## 2. Core Concepts

### 2.1 stream instead of invoke

Calling graph.stream instead of graph.invoke returns an iterator yielding pieces of output progressively rather than a single final return value.

### 2.2 stream_mode="messages" for token-level output

Passing stream_mode="messages" yields individual message chunks as a model generates them. This is the token by token output a chat interface needs.

### 2.3 Each chunk is a partial message

Every yielded item is a small AIMessageChunk carrying one or a few tokens. Your application adds these pieces together to build the growing reply in real time.

### 2.4 Only LLM nodes genuinely stream tokens

Token streaming applies specifically to a model's own text generation. A plain Python function node from Module 3 has no tokens to stream it just runs and returns.

| Method | Behavior |
|---|---|
| graph.invoke | Waits and returns the complete final state |
| graph.stream(stream_mode="messages") | Yields (message_chunk, metadata) tuples as tokens are generated |
| graph.astream(stream_mode="messages") | Same as stream but used with async for inside async servers |

### 2.5 Each chunk comes with metadata

stream_mode="messages" yields a tuple of (message_chunk, metadata). The metadata dict tells you where the token came from. The most useful key is langgraph_node which holds the name of the node whose model produced the chunk. Other keys such as langgraph_step and tags help when you need finer filtering.

### 2.6 The node can still call invoke

Notice that the node in the code below calls model.invoke and not model.stream. LangGraph still streams its tokens. When the graph runs in messages mode LangGraph hooks into the model's callbacks and forwards each token as the provider sends it. The node itself still receives the complete message and returns it to state as usual. So you do not need to rewrite your nodes to add streaming.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using token streaming**
> 
> - Call graph.stream instead of graph.invoke with stream_mode="messages".
> - Iterate over the returned generator in a for loop.
> - Each iteration yields a small chunk of the model's reply.
> - Concatenate or display each chunk immediately as it arrives.

![invoke waiting for the full reply versus stream_mode messages sending each token as it is generated](../images/token-streaming/1786087109054-260691872.png)

---

## 4. Architecture & System Design

### 4.1 Where token streaming applies

Token streaming is specific to an LLM node's own text generation since only a model produces a sequence of tokens progressively.

---

## 5. Examples

### 5.1 A simple example

A minimal graph streamed with stream_mode="messages". It uses GenericFakeChatModel from langchain_core which streams a fixed reply so you can run it offline without an API key.

```python
from typing import TypedDict
from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, START, END

model = GenericFakeChatModel(messages=iter([AIMessage(content="Streaming sends the reply piece by piece")]))

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)
graph = builder.compile()

for chunk, metadata in graph.stream({"question": "What is streaming?", "answer": ""}, stream_mode="messages"):
    print(f"[{chunk.text}]", end="")
print()
print("came from node:", metadata["langgraph_node"])
```

Output: [Streaming][ ][sends][ ][the][ ][reply][ ][piece][ ][by][ ][piece] followed by came from node: answer_node. Each bracket is one chunk. The fake model splits on spaces while a real model splits on tokens so real chunks are often parts of words.

### 5.2 A slightly bigger example

The same pattern with two LLM nodes where only one of them should be shown to the user.

Most graphs have more than one model call. Here a writer node answers the user and a checker node quietly reviews the answer. Both models stream tokens but only the writer's tokens should reach the screen so the loop filters on metadata["langgraph_node"].

```python
from typing import TypedDict
from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, START, END

writer = GenericFakeChatModel(messages=iter([AIMessage(content="Paneer tikka needs a hot tandoor")]))
checker = GenericFakeChatModel(messages=iter([AIMessage(content="looks fine")]))

class State(TypedDict):
    question: str
    answer: str
    verdict: str

def write(state: State) -> dict:
    return {"answer": writer.invoke(state["question"]).content}

def check(state: State) -> dict:
    return {"verdict": checker.invoke(f"Check: {state['answer']}").content}

builder = StateGraph(State)
builder.add_node("write", write)
builder.add_node("check", check)
builder.add_edge(START, "write")
builder.add_edge("write", "check")
builder.add_edge("check", END)
graph = builder.compile()

reply = ""
for chunk, metadata in graph.stream(
    {"question": "How do I cook paneer tikka?", "answer": "", "verdict": ""},
    stream_mode="messages",
):
    if metadata["langgraph_node"] != "write" or not chunk.text:
        continue
    reply += chunk.text
    print(chunk.text, end="", flush=True)
print()
print("characters streamed:", len(reply))
```

It prints Paneer tikka needs a hot tandoor and then characters streamed: 32. The checker's looks fine tokens were streamed too but the filter dropped them.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support chat widget streamed every assistant reply token by token giving customers immediate visual feedback the moment the assistant started responding rather than a multi-second silent pause before the full answer suddenly appeared.

---

## 6. Code Implementation

A graph streamed with stream_mode="messages" printing each token chunk as it is generated.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()

for chunk, metadata in graph.stream(
    {"question": "Explain streaming in LangGraph in two sentences", "answer": ""},
    stream_mode="messages",
):
    if chunk.text:
        print(chunk.text, end="", flush=True)
print()
```

---

## 7. Libraries & Ecosystem

- graph.stream and graph.astream with stream_mode="messages" are the core mechanism covered in this topic.
- Any LangChain chat model that supports streaming. All the major providers from Module 7 do.
- AIMessageChunk is the type of each streamed piece. Its .text property gives the plain text of that piece.
- GenericFakeChatModel from langchain_core is useful for testing streaming code offline without an API key as the examples above show.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes a chat interface feel genuinely responsive showing continuous progress instead of a silent wait.
- The same total response time feels noticeably faster to a real user when streamed.
- Works consistently across every major model provider covered in Module 7.

### 8.2 Limitations

- Only applies to a model's own text generation not plain function nodes with nothing to stream.
- Streaming adds a small amount of extra handling complexity compared to a simple invoke call.
- Tokens from every model call in the graph arrive in one stream so you must filter them yourself when a graph has more than one LLM node.

### 8.3 Alternatives to consider

For streaming a graph's changing state values not just a model's tokens State Streaming the next topic in this module covers that different complementary streaming mode.

---

## 9. Best Practices

- Use token streaming for any user-facing chat interface since it meaningfully improves perceived responsiveness.
- Handle empty or non text chunks gracefully because not every chunk carries visible content.
- Test streaming behavior directly confirming tokens actually arrive incrementally not all at once at the end.
- Decide which nodes are user facing and stream only those by checking metadata["langgraph_node"].

---

## 10. Real Company Usage

LangGraph's own Agent Chat UI and the LangGraph SDK clients read the messages stream mode to render replies as they are generated. So do almost all chat frontends built on LangGraph because users now expect the live typing experience from ChatGPT style products.

Teams usually track time to first token as a separate metric from total latency. A reply that starts in under a second feels quick even if the full answer takes eight seconds.

Module 23 APIs later in this course covers exposing this exact streaming behaviour over a real web API which is a standard requirement for any production chat backend.

---

## 11. Hands-on Project

Here is a working graph streaming tokens while also building up the complete final reply string.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()

full_reply = ""
print("Streaming reply: ", end="")
for chunk, metadata in graph.stream(
    {"question": "What are three benefits of using LangGraph?", "answer": ""},
    stream_mode="messages",
):
    if chunk.text:
        print(chunk.text, end="", flush=True)
        full_reply += chunk.text

print("\n\nComplete reply length:", len(full_reply), "characters")
```

Run this script with an OPENAI_API_KEY set and the reply prints progressively a few characters at a time while full_reply collects the complete answer. The last line prints its length which varies from run to run because the model's wording changes.

---

## 12. Production Tips & Debugging

- Read chunk.text rather than chunk.content. Some providers send content as a list of blocks and chunk.text always gives you the plain string.
- Skip chunks whose text is empty. Tool call chunks and the closing chunk often carry no visible text.
- Filter on metadata["langgraph_node"] so that tokens from internal helper models (a grader or a router) never leak into the user's chat window.
- In a FastAPI or other async server use graph.astream with async for so one slow stream does not block other users. Module 23 APIs covers serving this over HTTP.
- Combine streaming with the error handling patterns from Module 20 because a stream can fail halfway and the user has already seen part of the answer.

> **Common mistake**
> 
> Using graph.invoke for a user-facing chat interface out of habit missing the meaningful perceived-responsiveness improvement graph.stream with stream_mode="messages" provides for the exact same underlying response.

---

## 13. Summary

Token streaming through graph.stream with stream_mode="messages" sends a model's reply incrementally making a chat interface feel genuinely responsive.

- It applies specifically to LLM node text generation not plain function nodes.
- Concatenate chunks to build the full reply while displaying them immediately for a live-typing effect.
- The next topic State Streaming covers streaming a graph's changing state values instead of just model tokens.

