# Graph Streaming

*AI Engineer › LangGraph › Streaming* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/graph-streaming

Token Streaming and State Streaming and Event Streaming each covered one stream_mode on its own. Graph streaming pulls them together. graph.stream accepts a list of modes at once and can also reach into nested subgraphs which gives a complete view of an entire run.

This matters once a real application needs more than one kind of update simultaneously live tokens for the chat text and step progress for a sidebar both from the exact same underlying stream call.

![Multiple stream modes combined into one stream call a comprehensive view of the whole run](../images/graph-streaming/1786087379130-653617522.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a rich chat interface needed both live token text and a separate step-progress indicator and initially ran two separate stream calls against the same graph wasting resources. Passing stream_mode as a list messages and updates together combined both needs into a single efficient stream call instead.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A rich interface often needs more than one kind of streamed information simultaneously and running multiple separate stream calls against the same graph wastes resources and adds unnecessary complexity.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Graph streaming combining multiple modes in one call and optionally including subgraphs gives a genuinely comprehensive efficient view of an entire run in a single stream.

---

## 2. Core Concepts

### 2.1 Passing a list of stream modes

stream_mode accepts a list such as ["messages", "updates"]. Events of both kinds then arrive interleaved in one stream and each one is tagged with its mode so a consumer can tell them apart.

### 2.2 Distinguishing yielded events by mode

When multiple modes are combined each yielded item is a tuple of (mode, payload). The consuming code checks the mode string and then unpacks the payload in the shape that mode uses.

### 2.3 Streaming into nested subgraphs

Passing subgraphs=True to stream includes events from any nested subgraph (covered in Module 15) and not just the top level graph. Each item then also carries a namespace tuple that says which subgraph produced it. An empty tuple means the parent graph.

### 2.4 One comprehensive stream one connection

Combining modes in one call matters because every stream call is a separate run of the graph. Two calls would run every node and every model twice. One call with a list of modes runs the graph once and gives the consumer one event source to handle.

| Call | What each item looks like |
|---|---|
| stream_mode="updates" | payload |
| stream_mode=["messages", "updates"] | (mode, payload) |
| stream_mode="updates", subgraphs=True | (namespace, payload) |
| stream_mode=["messages", "updates"], subgraphs=True | (namespace, mode, payload) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow comprehensive graph streaming**
> 
> - Decide which kinds of updates your interface needs: tokens or full state or per node changes.
> - Pass stream_mode as a list combining those modes.
> - Iterate the combined stream and branch on each item's mode before unpacking the payload.
> - Add subgraphs=True if you also need events from nested subgraphs and read the namespace to see where each event came from.

![stream_mode as a list combining updates and messages together](../images/graph-streaming/1786087389157-423008435.png)

---

## 4. Architecture & System Design

### 4.1 Including nested subgraph events

Setting subgraphs=True extends the stream to include events from any nested subgraph giving comprehensive visibility across a fully composed multi-level graph.

![subgraphs equals True including events from nested subgraphs too](../images/graph-streaming/1786087386673-232264979.png)

---

## 5. Examples

### 5.1 A simple example

A chai order graph streamed with stream_mode=["messages", "updates"]. Each item is a (mode, payload) tuple and the loop branches on the mode.

```python
from typing import TypedDict
from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, START, END

model = GenericFakeChatModel(messages=iter([AIMessage(content="Chai is ready")]))

class State(TypedDict):
    order: str
    reply: str

def prepare(state: State) -> dict:
    return {"order": state["order"].strip().lower()}

def respond(state: State) -> dict:
    return {"reply": model.invoke(state["order"]).content}

builder = StateGraph(State)
builder.add_node("prepare", prepare)
builder.add_node("respond", respond)
builder.add_edge(START, "prepare")
builder.add_edge("prepare", "respond")
builder.add_edge("respond", END)
graph = builder.compile()

for mode, payload in graph.stream({"order": " Masala Chai ", "reply": ""}, stream_mode=["messages", "updates"]):
    if mode == "messages":
        chunk, metadata = payload
        print(f"token: {chunk.text!r}")
    else:
        print(f"step: {payload}")
```

Output: step: {'prepare': {'order': 'masala chai'}} then five token lines 'Chai' and ' ' and 'is' and ' ' and 'ready' and finally step: {'respond': {'reply': 'Chai is ready'}}. Tokens and step events come from the same run in the order they happen. It uses GenericFakeChatModel so it runs offline.

### 5.2 A slightly bigger example

A parent graph that uses a compiled research subgraph as one of its nodes. With subgraphs=True and a single mode each item is a (namespace, payload) tuple. An empty namespace means the event came from the parent graph.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    query: str
    docs: list[str]
    answer: str

def search(state: State) -> dict:
    return {"docs": ["doc-a", "doc-b"]}

def rank(state: State) -> dict:
    return {"docs": sorted(state["docs"], reverse=True)}

research = StateGraph(State)
research.add_node("search", search)
research.add_node("rank", rank)
research.add_edge(START, "search")
research.add_edge("search", "rank")
research.add_edge("rank", END)
research_graph = research.compile()

def answer(state: State) -> dict:
    return {"answer": f"Based on {state['docs'][0]}"}

parent = StateGraph(State)
parent.add_node("research", research_graph)
parent.add_node("answer", answer)
parent.add_edge(START, "research")
parent.add_edge("research", "answer")
parent.add_edge("answer", END)
graph = parent.compile()

start = {"query": "UPI limits", "docs": [], "answer": ""}
for namespace, payload in graph.stream(start, stream_mode="updates", subgraphs=True):
    where = namespace[0].split(":")[0] if namespace else "parent"
    print(f"{where:>8} | {payload}")
```

Output: research | {'search': {'docs': ['doc-a', 'doc-b']}} then research | {'rank': {'docs': ['doc-b', 'doc-a']}} then parent | {'research': {...}} and parent | {'answer': {'answer': 'Based on doc-b'}}. Without subgraphs=True you would see only the two parent lines and the search and rank steps would stay hidden inside the research node.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A research assistant with several internal subgraph agents streamed with both messages and updates modes combined plus subgraphs=True giving their monitoring dashboard full visibility into every sub-agent's activity as well as the main model's live text output all from one single stream connection.

---

## 6. Code Implementation

A graph streamed with combined modes branching handling for tokens versus step updates.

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

for stream_type, payload in graph.stream(
    {"question": "Explain graph streaming in two sentences", "answer": ""},
    stream_mode=["messages", "updates"],
):
    if stream_type == "messages":
        chunk, metadata = payload
        if chunk.text:
            print(chunk.text, end="", flush=True)
    elif stream_type == "updates":
        print(f"\n[step update: {payload}]")
```

This block needs an OPENAI_API_KEY. You see the answer tokens print live and then one line [step update: {'answer_node': {...}}] once the node finishes. The updates event always arrives after that node's last token.

---

## 7. Libraries & Ecosystem

- graph.stream and graph.astream accept stream_mode as a single string or a list plus an optional subgraphs=True flag.
- Every stream mode covered earlier in this module (messages and values and updates) can be combined. There are also custom and debug and tasks and checkpoints modes for special needs.
- Recent LangGraph releases also accept version="v2" which yields uniform dicts with type and ns and data keys instead of tuples. It is handy when you mix many modes.
- Module 15 Subgraphs defines the nested subgraph structure that subgraphs=True reaches into.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Combines multiple streaming needs into one efficient call rather than running several separate streams.
- Gives comprehensive visibility across an entire composed graph including nested subgraphs.
- Lets a rich interface be built from a single unified event source.

### 8.2 Limitations

- Consuming code needs to branch on the event type adding a small amount of extra handling logic.
- Combining many modes and subgraph events can produce a genuinely high volume of streamed items to process.
- Namespaces from subgraphs include generated task ids so they are not stable across runs.

### 8.3 Alternatives to consider

For the common case of showing simple human readable progress instead of raw stream events see Progress Updates which is the next topic in this module.

---

## 9. Best Practices

- Combine only the stream modes your interface genuinely needs avoiding unnecessary volume from modes you do not use.
- Branch handling clearly based on each event's mode tag keeping the consuming code organized and readable.
- Use subgraphs=True deliberately once a graph genuinely has nested subgraphs worth observing.

---

## 10. Real Company Usage

LangGraph Platform streams a run to clients with a list of modes in the same way. Its SDKs accept stream_mode as a list so a single HTTP stream can carry tokens and step updates together.

Multi agent systems (Module 16) are usually built from subgraphs so teams turn on subgraphs=True when they need to see what each sub agent is doing during a run and not just its final output.

On the frontend the useStream hook in the LangGraph JavaScript SDK works the same way. It subscribes to several stream modes of one run so a React app can show live messages and the latest state and interrupts together.

---

## 11. Hands-on Project

Here is a working graph combining live tokens and step updates into one rich dual-purpose console output.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    topic: str
    outline: str
    article: str

def write_outline(state: State) -> dict:
    response = model.invoke(f"Write a one-line outline for an article about {state['topic']}")
    return {"outline": response.content}

def write_article(state: State) -> dict:
    response = model.invoke(f"Write two sentences based on this outline: {state['outline']}")
    return {"article": response.content}

builder = StateGraph(State)
builder.add_node("write_outline", write_outline)
builder.add_node("write_article", write_article)
builder.add_edge(START, "write_outline")
builder.add_edge("write_outline", "write_article")
builder.add_edge("write_article", END)

graph = builder.compile()

print("Live output:\n")
for stream_type, payload in graph.stream(
    {"topic": "remote team productivity", "outline": "", "article": ""},
    stream_mode=["messages", "updates"],
):
    if stream_type == "messages":
        chunk, metadata = payload
        if chunk.text:
            print(chunk.text, end="", flush=True)
    elif stream_type == "updates":
        for node_name in payload:
            print(f"\n--- {node_name} step complete ---\n")
```

Run this script with an OPENAI_API_KEY set. The outline tokens appear live then --- write_outline step complete --- then the article tokens and finally --- write_article step complete ---. The exact text changes from run to run but the order of tokens and step markers is always the same.

---

## 12. Production Tips & Debugging

- Unpack by mode first. A messages payload is itself a (chunk, metadata) tuple while an updates payload is a dict.
- Test with subgraphs=True specifically when your graph genuinely contains nested subgraphs worth observing.
- Measure combined stream volume under real load confirming your consuming code handles the actual event rate smoothly.
- When subgraphs=True the namespace contains a task id after the colon (like research:1f3c...). Split on the colon to get a stable name for display or logging.

> **Common mistake**
> 
> Running two separate graph.stream calls to get tokens in one and step updates in the other. Each call is a separate run of the graph so every model is called twice and the two runs can even produce different answers. Pass a list to stream_mode and handle both kinds of events from one run.

---

## 13. Summary

Graph streaming combines multiple stream modes into one call optionally including nested subgraph events giving a comprehensive efficient view of an entire run.

- The tuple shape depends on the call: (mode, payload) for a list of modes and (namespace, payload) or (namespace, mode, payload) when subgraphs=True.
- Branch handling based on each event's mode tag when consuming a combined stream.
- Use subgraphs=True once a graph genuinely has nested subgraphs worth observing.
- The next topic Progress Updates covers building simple human-readable progress displays from these streaming mechanisms.

