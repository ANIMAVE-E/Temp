# Nodes

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/nodes

Every example so far used nodes without stopping to explain them. This topic does that. A node is the box in your graph sketch. It is where the actual work happens.

The good news is that a node is just a plain Python function. It takes the current state as input and returns a dict with the fields it wants to change. There is no special class to inherit and no decorator to remember.

![The current state passed into a node function an update to that state returned](../images/nodes/1786062805204-10756320.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Riya joined a team that had just moved its support bot to LangGraph. She expected to learn a new set of classes. Her lead showed her one node and it was a ten line function that read an order id from a dict and returned another dict. She wrote her first node the same day and tested it with pytest exactly as she had tested FastAPI service functions earlier in this course. Only after the test passed did she add it to the graph.

### 1.2 The business problem

> 💡 **The business problem**
> 
> New frameworks slow teams down when every piece of logic must be wrapped in framework specific code. That code is harder to test and harder to move later. LangGraph avoids this by making each step an ordinary function that you can call and test on its own.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Everything in a LangGraph app happens inside nodes. Model calls and tool calls and database reads and plain checks all live there. If you can write a good node you can build any graph in this track.

---

## 2. Core Concepts

### 2.1 The node signature

A node function takes the current state as its first argument. It returns a dict containing only the keys it wants to update. LangGraph merges that dict into the shared state and passes the new state to the next node. A node may also return None or an empty dict when it has nothing to change. Later modules show that a node can take a second config argument for things like thread ids but you do not need it yet.

### 2.2 Registering a node

builder.add_node("name", function) registers the function under a name. Edges use that name to connect nodes. You can also write builder.add_node(function) and LangGraph will use the function name as the node name. Names must be unique in one graph. Adding the same name twice raises ValueError with the message Node already present. The names __start__ and __end__ are reserved for START and END.

### 2.3 A node does one thing

A good node has one clear job such as look up the order or call the model or check the policy. This is the small focused function rule from the Clean Code topic in the FastAPI part of this course. Small nodes are easy to test and easy to reuse and easy to spot in a trace when something fails.

### 2.4 A node can call anything

Inside a node you can call a chat model or a LangChain chain or a vector store or an HTTP API or plain Python logic. LangGraph only looks at what the node returns. A node can be async too. In that case you run the graph with await graph.ainvoke() instead of invoke.

| Part | What it is | Example |
|---|---|---|
| Input | The current state | {'order_id': 'A101'} |
| Work | Any Python code | Database read or model call or calculation |
| Output | A dict of fields to update | {'order': {...}} |
| Name | The label edges use | look_up_order |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing and registering a node**
> 
> - Write a plain function that takes state as its argument.
> - Read only the fields you need from state.
> - Return a dict with only the fields this node changes.
> - Test the function directly by calling it with a sample dict.
> - Register it with builder.add_node using a clear verb style name.
> - Connect it with edges which the next topic covers.

![A genuinely plain Python function taking state and returning an update](../images/nodes/1786062807231-949268290.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

add_node stores the function in the builder under its name. The name is the only thing the rest of the graph sees. Edges point at names and traces show names and error messages mention names. That is why a clear name such as check_refund_policy is worth more than a short one such as step2.

![builder.add_node registering a genuine name for the function used by edges to reference it](../images/nodes/1786062808878-391431759.png)

---

## 5. Examples

### 5.1 A simple example

A node is a function so you can call it without any graph at all. This one cleans a city name. Calling it directly is also how you unit test it.

```python
from typing import TypedDict

class State(TypedDict):
    city: str

def clean_city(state: State) -> dict:
    return {"city": state["city"].strip().title()}

print(clean_city({"city": "  new delhi "}))

# Output:
# {'city': 'New Delhi'}
```

### 5.2 A slightly bigger example

This node calls a helper that adds 18 percent GST and stores the result. It is registered with add_node(add_tax) so the node name is taken from the function name. Notice that the input only has price. Fields you do not pass in simply start empty and are filled once a node writes them.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    price: float
    total: float

def gst(amount: float, rate: float = 0.18) -> float:
    return round(amount * (1 + rate), 2)

def add_tax(state: State) -> dict:
    return {"total": gst(state["price"])}

builder = StateGraph(State)
builder.add_node(add_tax)
builder.add_edge(START, "add_tax")
builder.add_edge("add_tax", END)

graph = builder.compile()
print(graph.invoke({"price": 1000.0}))

# Output:
# {'price': 1000.0, 'total': 1180.0}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A refund bot for an online store has three nodes. look_up_order reads the order. check_refund_policy decides if the refund window is still open. draft_response writes the reply. Each one is a small function with its own unit tests. When the refund policy changed from 7 days to 10 days only one node and its tests had to change. Section 11 builds this exact bot.

---

## 6. Code Implementation

Two focused nodes connected in sequence. Each returns only the field it changes. LangGraph merges both updates into the final state.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    word_count: int

def uppercase_text(state: State) -> dict:
    return {"text": state["text"].upper()}

def count_words(state: State) -> dict:
    return {"word_count": len(state["text"].split())}

builder = StateGraph(State)
builder.add_node("uppercase_text", uppercase_text)
builder.add_node("count_words", count_words)
builder.add_edge(START, "uppercase_text")
builder.add_edge("uppercase_text", "count_words")
builder.add_edge("count_words", END)

graph = builder.compile()
print(graph.invoke({"text": "hello world"}))

# Output:
# {'text': 'HELLO WORLD', 'word_count': 2}
```

---

## 7. Libraries & Ecosystem

- StateGraph.add_node from langgraph.graph registers a function as a node.
- Plain Python functions are the node implementation. Sync and async functions both work.
- TypedDict from the typing module describes the state a node receives. The next topic on state covers it in depth.
- pytest from the FastAPI Testing module works for nodes too because each node is a normal function.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No new syntax. If you can write a Python function you can write a node.
- Each node can be tested alone without building or running the graph.
- A node can wrap any library or API so LangGraph never limits what a step can do.

### 8.2 Limitations

- A node that does too much becomes hard to test and hard to read in traces.
- Node names must be unique in a graph. A repeated name raises ValueError when you call add_node.
- A node does not choose what runs next by itself. That is the job of edges which come next.

### 8.3 Alternatives to consider

You can also pass any LangChain Runnable to add_node instead of a function. A plain function is still the clearest choice for beginners because you can see exactly what it reads and returns. Later modules show that a whole compiled graph can be added as a node too which is how subgraphs work.

---

## 9. Best Practices

- Give each node one clear job and a verb style name.
- Return only changed fields. Do not copy the whole state back with {**state}.
- Keep slow work such as model calls in their own nodes so traces show where time goes.
- Unit test each node with plain dicts before wiring it into a graph.

---

## 10. Real Company Usage

Every LangGraph app is built from nodes like these. The official LangGraph examples for chatbots and retrieval agents and coding agents all define their steps as plain functions registered with add_node.

Teams commonly unit test nodes with pytest the same way they test service functions in a FastAPI app. This keeps tests fast because no model or graph needs to run.

Clear node names matter in tracing tools such as LangSmith. Each node appears as its own span so a descriptive name tells you at a glance which step was slow or failed.

---

## 11. Hands-on Project

Build the refund bot from section 5.3. The two assert lines test check_refund_policy directly before the graph is built. Then the graph runs for two orders. The first is within the 7 day window and the second is not.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

ORDERS = {"A101": {"item": "Headphones", "days_since_delivery": 3},
          "A102": {"item": "Kurta", "days_since_delivery": 12}}

class State(TypedDict):
    order_id: str
    order: dict
    refund_ok: bool
    reply: str

def look_up_order(state: State) -> dict:
    return {"order": ORDERS.get(state["order_id"], {})}

def check_refund_policy(state: State) -> dict:
    days = state["order"].get("days_since_delivery", 999)
    return {"refund_ok": days <= 7}

def draft_response(state: State) -> dict:
    item = state["order"].get("item", "your item")
    if state["refund_ok"]:
        return {"reply": f"Your refund for {item} is approved."}
    return {"reply": f"Sorry, {item} is past the 7 day refund window."}

assert check_refund_policy({"order": {"days_since_delivery": 3}}) == {"refund_ok": True}
assert check_refund_policy({"order": {"days_since_delivery": 9}}) == {"refund_ok": False}

builder = StateGraph(State)
builder.add_node("look_up_order", look_up_order)
builder.add_node("check_refund_policy", check_refund_policy)
builder.add_node("draft_response", draft_response)
builder.add_edge(START, "look_up_order")
builder.add_edge("look_up_order", "check_refund_policy")
builder.add_edge("check_refund_policy", "draft_response")
builder.add_edge("draft_response", END)

graph = builder.compile()
for oid in ["A101", "A102"]:
    print(graph.invoke({"order_id": oid})["reply"])

# Output:
# Your refund for Headphones is approved.
# Sorry, Kurta is past the 7 day refund window.
```

Now change the policy to 14 days inside check_refund_policy and update the asserts. Only one node changes and the other two stay the same. That is the payoff of small nodes.

---

## 12. Production Tips & Debugging

- If a field does not update check the exact key in the dict your node returns. A typo in the key means the update never lands where you expect.
- Call the node function directly with a sample dict to reproduce a bug without running the whole graph.
- A KeyError inside a node usually means it read a field that no earlier node has set yet. Use state.get() or set the field in the input.
- Keep node names unique and do not use __start__ or __end__ which are reserved.

> **Common mistake**
> 
> Writing one large node that looks up data and calls the model and formats the reply all at once. It works at first but every change touches the same function and a failure in the trace gives no hint about which part broke. Split it into small nodes.

---

## 13. Summary

A node is a plain Python function that takes the current state and returns a dict of updates. It is where all real work in a graph happens.

- Register a node with add_node and give it a unique descriptive name.
- Return only the fields the node changes and let LangGraph merge them.
- Keep each node focused on one job and test it directly as a function.
- The next topic covers Edges which connect nodes and decide what runs next.

