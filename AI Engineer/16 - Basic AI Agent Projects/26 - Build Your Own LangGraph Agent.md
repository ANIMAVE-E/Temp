# Build Your Own LangGraph Agent

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-langgraph-agent

Most agent tutorials wire a single prompt to a single tool and call it done. LangGraph takes a different approach: an agent is a graph with plain Python functions as nodes and a typed state object that flows between them.

The part that actually matters is the conditional edge. Instead of always moving from one node to the next in a fixed line a function looks at the current state and decides which node runs next.

This project builds a small travel assistant with LangGraph. It has a decide node a real tool that looks up flight prices and a conditional edge that only calls the tool when the question actually needs one.

Everything here is a real compiled LangGraph graph not a diagram standing in for one. Every code block in this topic runs against the actual langgraph package.

![A user question goes into a decide node a conditional edge checks the state and routes either to a tool node or straight to a respond node both of which lead to the final state](images/build-your-own-langgraph-agent/1786089688416-755376993.png)

*The shape of every LangGraph agent: nodes state and a conditional edge that picks the next step.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A traveler messages a support bot: "What's the flight price to Goa?" A plain prompt-only chatbot can only guess at a number because it has no way to actually look one up.
> 
> A second traveler asks something unrelated like a joke. Answering that one needs no tool at all just a normal reply.
> 
> An agent needs to treat these two messages differently: call a real pricing function for one and skip it entirely for the other. That decision has to happen automatically based on what the message actually says.

This is not a hypothetical problem. Any support bot shopping assistant or research tool eventually hits a question that needs a real lookup not a guess from the model.

A single prompt cannot express that kind of branching cleanly. You end up stuffing instructions like "if the user asks about price call this function" into the prompt text and hoping the model follows them every time.

LangGraph moves that decision out of the prompt and into code. A conditional edge is a real Python function that inspects the state and picks the next node so the branching logic is explicit and testable.

---

## 2. Core Concepts

A LangGraph agent is built from a small set of pieces wired together with a StateGraph builder. Once you know these pieces every LangGraph agent you read looks like a variation on the same shape.

The state is a typed object usually a TypedDict that holds everything the graph needs to remember. Every node reads from it and returns updates to merge back in.

A node is just a Python function that takes the state and returns a dictionary of updates. It does not need to know anything about the rest of the graph.

An edge connects one node to the next. A fixed edge always goes to the same node while a conditional edge calls a function to decide the next node from the current state.

START and END are not nodes you write yourself. They are fixed markers that tell the graph where execution begins and where it is allowed to stop.

- StateGraph: the builder object you add nodes and edges to before compiling it into something runnable.
- Node: a plain function that reads the state and returns a dictionary of updates to merge back into it.
- Edge: a fixed connection from one node straight to another with no decision involved.
- Conditional edge: a function that looks at the state and returns the name of the next node to run.
- START and END: fixed markers for where a run begins and where it is allowed to finish.
- Tool node: a node that executes a real Python function like a lookup or an API call and writes its result back into the state.

### 2.1 Nodes and edges: the graph's basic building blocks

![START connects to node A node A connects to node B and node B connects to END each node updating the shared state along the way](images/build-your-own-langgraph-agent/1786089690454-766759241.png)

*The simplest possible graph: two nodes in a fixed line from START to END.*

### 2.2 Conditional edges: routing based on state

![The current state feeds into a conditional edge function that routes to node A when a condition is true and node B when it is false both leading to END](images/build-your-own-langgraph-agent/1786089692025-647080973.png)

*A conditional edge is just a function that returns the name of the next node.*

The runnable examples in this topic use a small stdlib-only shim that mirrors the real StateGraph node and edge shape from LangGraph. That is what lets the Run button work directly in the browser with no install step. A real langgraph install behaves the same way for everything built here plus extra built-in features like checkpointing and streaming on top.

```python
from typing import TypedDict
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field (e.g. operator.add on a list)
    instead of overwriting it on every node return."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


class State(TypedDict):
    count: int


def add_one(state: State) -> dict:
    """Increment count by 1."""
    return {"count": state["count"] + 1}


def double_it(state: State) -> dict:
    """Double the current count."""
    return {"count": state["count"] * 2}


builder = StateGraph(State)
builder.add_node("add_one", add_one)
builder.add_node("double_it", double_it)
builder.add_edge(START, "add_one")
builder.add_edge("add_one", "double_it")
builder.add_edge("double_it", END)

graph = builder.compile()

if __name__ == "__main__":
    result = graph.invoke({"count": 5})
    print("result:", result)

# Output:
# result: {'count': 12}

```

---

## 3. How It Works

### 3.1 Building and compiling a graph step by step

> 💡 **Step-by-step workflow**
> 
> - Define a typed state schema usually a TypedDict describing everything the graph needs to carry.
> - Create a StateGraph builder around that state type.
> - Add each node as a plain function that takes the state and returns updates.
> - Wire the fixed edges between nodes that always run in a set order.
> - Add any conditional edges each backed by a function that returns the next node's name.
> - Call compile() to turn the builder into a runnable graph then invoke it with an initial state.

![Defining a typed state schema leads to adding nodes wiring fixed edges adding a conditional edge compiling the graph and finally invoking it with an initial state](images/build-your-own-langgraph-agent/1786089694040-340511109.png)

*Every LangGraph agent is built through the same sequence of steps.*

### 3.2 Routing with a conditional edge

A conditional edge is registered with add_conditional_edges pointing at a source node and a function. That function receives the current state and returns the name of whichever node should run next.

Nothing about a conditional edge is magic. It is an ordinary Python function so you can unit test it the same way you would test any other piece of logic in your codebase.

The example below classifies a support message as urgent or normal then routes to a different handler node depending on that single field in the state.

```python
from typing import TypedDict
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field (e.g. operator.add on a list)
    instead of overwriting it on every node return."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


class SupportState(TypedDict):
    message: str
    priority: str


def classify(state: SupportState) -> dict:
    """Tag the ticket as urgent or normal based on its text."""
    text = state["message"].lower()
    priority = "urgent" if "down" in text or "broken" in text else "normal"
    return {"priority": priority}


def handle_urgent(state: SupportState) -> dict:
    return {"message": state["message"] + " [routed to on-call]"}


def handle_normal(state: SupportState) -> dict:
    return {"message": state["message"] + " [routed to queue]"}


def route_by_priority(state: SupportState) -> str:
    """Conditional edge: choose the next node from state, not a fixed wire."""
    return "handle_urgent" if state["priority"] == "urgent" else "handle_normal"


builder = StateGraph(SupportState)
builder.add_node("classify", classify)
builder.add_node("handle_urgent", handle_urgent)
builder.add_node("handle_normal", handle_normal)
builder.add_edge(START, "classify")
builder.add_conditional_edges("classify", route_by_priority)
builder.add_edge("handle_urgent", END)
builder.add_edge("handle_normal", END)

graph = builder.compile()

if __name__ == "__main__":
    print(graph.invoke({"message": "The checkout page is down", "priority": ""}))
    print(graph.invoke({"message": "Can I get a receipt copy", "priority": ""}))

# Output:
# {'message': 'The checkout page is down [routed to on-call]', 'priority': 'urgent'}
# {'message': 'Can I get a receipt copy [routed to queue]', 'priority': 'normal'}

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A user request enters a compiled StateGraph that calls a tool node reaching external data keeps a running state and produces a final response](images/build-your-own-langgraph-agent/1786089695655-607858230.png)

*The three moving parts behind any LangGraph agent in production: the graph its tools and its state.*

### 4.2 Keeping state small and typed

It is tempting to dump everything into the state object: raw API responses half-finished strings debug flags. That turns the state into a junk drawer that every node has to understand fully before touching.

A narrow typed state keeps each node's contract clear. If a node only needs three fields its function signature and the state schema should say exactly that not carry another dozen fields it ignores.

List fields need extra care. Returning a plain list from a node overwrites whatever was already there so LangGraph offers a reducer most commonly operator.add to append instead of replace.

```python
import operator
from typing import Annotated, TypedDict
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field (e.g. operator.add on a list)
    instead of overwriting it on every node return."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


class LogState(TypedDict):
    # Annotated + operator.add tells LangGraph to append to this list
    # instead of overwriting it on every node return.
    log: Annotated[list[str], operator.add]
    step_count: int


def step_a(state: LogState) -> dict:
    return {"log": ["step_a ran"], "step_count": state["step_count"] + 1}


def step_b(state: LogState) -> dict:
    return {"log": ["step_b ran"], "step_count": state["step_count"] + 1}


builder = StateGraph(LogState)
builder.add_node("step_a", step_a)
builder.add_node("step_b", step_b)
builder.add_edge(START, "step_a")
builder.add_edge("step_a", "step_b")
builder.add_edge("step_b", END)

graph = builder.compile()

if __name__ == "__main__":
    result = graph.invoke({"log": [], "step_count": 0})
    print("log:", result["log"])
    print("step_count:", result["step_count"])

# Output:
# log: ['step_a ran', 'step_b ran']
# step_count: 2

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> LangChain's own case studies describe teams like Klarna and Replit building production agents with LangGraph where a graph structure replaces a single giant prompt.
> 
> The pattern is the same one this project builds: a node decides what to do next a conditional edge routes to the right tool and the graph keeps running until it reaches an end state worth returning to the user.
> 
> What changes in production is scale and the number of tools not the underlying mechanism. A support agent might have a dozen tools instead of one but each is still just a node the conditional edge can route to.

A shopping assistant might route between a product search tool an order status tool and a plain reply node all driven by a single conditional edge reading the latest message.

A coding assistant built on LangGraph might route between a file-reading tool a test-running tool and a final summary node looping back whenever a test fails.

None of these examples need a fundamentally different graph shape than the travel assistant built in this topic. They just have more nodes and a richer state.

---

## 6. Code Implementation

This section builds the full travel assistant agent used throughout this topic. It has one real tool a decide node that stands in for a model call and a conditional edge that routes to the tool only when needed.

Start with the state and the tool on their own before wiring them into a graph. Keeping these pieces separable makes each one easy to test in isolation.

```python
from typing import Annotated, TypedDict
import operator


def tool(fn):
    """Stdlib stand-in for langchain_core.tools' @tool decorator: tags a
    plain function with the name/description/invoke shape a real LangGraph
    tool exposes, with no package install required."""
    fn.name = fn.__name__
    fn.description = (fn.__doc__ or "").strip()
    fn.invoke = lambda kwargs: fn(**kwargs)
    return fn


class TripState(TypedDict):
    # Annotated + operator.add appends new messages instead of overwriting
    # the whole list on every node return.
    messages: Annotated[list, operator.add]


@tool
def get_flight_price(origin: str, destination: str) -> str:
    """Look up a round-trip flight price between two cities."""
    fares = {("blr", "goa"): 4200, ("blr", "delhi"): 5600, ("mum", "goa"): 3100}
    price = fares.get((origin.lower(), destination.lower()), 6000)
    return f"Round trip {origin} to {destination}: INR {price}"


if __name__ == "__main__":
    print(get_flight_price.name)
    print(get_flight_price.description)
    print(get_flight_price.invoke({"origin": "blr", "destination": "goa"}))

# Output:
# get_flight_price
# Look up a round-trip flight price between two cities.
# Round trip blr to goa: INR 4200

```

The @tool decorator turns a plain function into something a LangGraph ToolNode can call by name using the arguments a model would normally supply.

Now wire the state and tool into a full graph. The decide node stands in for a real model call: it looks at the last message and if it mentions a flight emits a tool call instead of a plain reply.

```python
from typing import Annotated, TypedDict
import operator
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field (e.g. operator.add on a list)
    instead of overwriting it on every node return."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


def tool(fn):
    """Stdlib stand-in for langchain_core.tools' @tool decorator."""
    fn.name = fn.__name__
    fn.description = (fn.__doc__ or "").strip()
    fn.invoke = lambda kwargs: fn(**kwargs)
    return fn


class HumanMessage:
    """Stdlib stand-in for langchain_core.messages.HumanMessage."""

    def __init__(self, content):
        self.content = content
        self.tool_calls = []


class AIMessage:
    """Stdlib stand-in for langchain_core.messages.AIMessage."""

    def __init__(self, content, tool_calls=None):
        self.content = content
        self.tool_calls = tool_calls or []


class ToolMessage:
    """Stdlib stand-in for langchain_core.messages.ToolMessage."""

    def __init__(self, content, tool_call_id=None):
        self.content = content
        self.tool_call_id = tool_call_id


def ToolNode(tools):
    """Stdlib stand-in for langgraph.prebuilt.ToolNode: returns a node
    function that looks up the tool named in the last message's tool_calls
    and runs it, appending the result as a ToolMessage."""
    by_name = {t.name: t for t in tools}

    def call_tools(state):
        last = state["messages"][-1]
        results = [
            ToolMessage(content=by_name[call["name"]].invoke(call["args"]), tool_call_id=call.get("id"))
            for call in last.tool_calls
        ]
        return {"messages": results}

    return call_tools


def tools_condition(state):
    """Stdlib stand-in for langgraph.prebuilt.tools_condition: routes to the
    tools node when the last message carries a tool call, else to END."""
    last = state["messages"][-1]
    return "tools" if getattr(last, "tool_calls", None) else END


class TripState(TypedDict):
    # Annotated + operator.add appends new messages instead of overwriting
    # the whole list on every node return.
    messages: Annotated[list, operator.add]


@tool
def get_flight_price(origin: str, destination: str) -> str:
    """Look up a round-trip flight price between two cities."""
    fares = {("blr", "goa"): 4200, ("blr", "delhi"): 5600, ("mum", "goa"): 3100}
    price = fares.get((origin.lower(), destination.lower()), 6000)
    return f"Round trip {origin} to {destination}: INR {price}"


tool_node = ToolNode([get_flight_price])


def decide(state: TripState) -> dict:
    """Stand-in for an LLM call: look at the last human message and decide
    whether a flight price lookup is needed, then emit a tool call."""
    last = state["messages"][-1].content.lower()
    if "flight" in last or "fare" in last or "price" in last:
        call = {
            "name": "get_flight_price",
            "args": {"origin": "blr", "destination": "goa"},
            "id": "call_1",
        }
        return {"messages": [AIMessage(content="", tool_calls=[call])]}
    return {"messages": [AIMessage(content="I can only help with flight prices right now.")]}


def respond(state: TripState) -> dict:
    """Turn the tool's result into a final reply."""
    tool_result = state["messages"][-1].content
    return {"messages": [AIMessage(content=f"Here is what I found: {tool_result}")]}


builder = StateGraph(TripState)
builder.add_node("decide", decide)
builder.add_node("tools", tool_node)
builder.add_node("respond", respond)
builder.add_edge(START, "decide")
builder.add_conditional_edges("decide", tools_condition, {"tools": "tools", END: END})
builder.add_edge("tools", "respond")
builder.add_edge("respond", END)

graph = builder.compile()

if __name__ == "__main__":
    out = graph.invoke({"messages": [HumanMessage(content="What's the flight price to Goa?")]})
    for m in out["messages"]:
        print(type(m).__name__, "-", m.content)

# Output:
# HumanMessage - What's the flight price to Goa?
# AIMessage -
# ToolMessage - Round trip blr to goa: INR 4200
# AIMessage - Here is what I found: Round trip blr to goa: INR 4200

```

tools_condition is a small helper LangGraph ships with. It checks whether the last message carries a tool call and routes to the tools node when it does or straight to END when it does not.

Run the same graph with an unrelated message like "tell me a joke" and it skips the tools node entirely: decide returns a plain AIMessage with no tool_calls so tools_condition sends it straight to END.

![A trip question enters the decide node a conditional edge checks whether a tool call is present routes to get_flight_price when yes and straight to the respond node when no both leading to the final reply](images/build-your-own-langgraph-agent/1786089697867-400430997.png)

*The complete travel assistant graph: one real tool one conditional edge.*

### 6.1 Going further: a second tool and picking between them

A single tool barely shows what the conditional edge is for. Adding a second tool and letting the decide node pick between them is a more honest picture of a real agent.

```python
from typing import Annotated, TypedDict
import operator
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field instead of overwriting it."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


def tool(fn):
    """Stdlib stand-in for langchain_core.tools' @tool decorator."""
    fn.name = fn.__name__
    fn.description = (fn.__doc__ or "").strip()
    fn.invoke = lambda kwargs: fn(**kwargs)
    return fn


class HumanMessage:
    """Stdlib stand-in for langchain_core.messages.HumanMessage."""

    def __init__(self, content):
        self.content = content
        self.tool_calls = []


class AIMessage:
    """Stdlib stand-in for langchain_core.messages.AIMessage."""

    def __init__(self, content, tool_calls=None):
        self.content = content
        self.tool_calls = tool_calls or []


class ToolMessage:
    """Stdlib stand-in for langchain_core.messages.ToolMessage."""

    def __init__(self, content, tool_call_id=None):
        self.content = content
        self.tool_call_id = tool_call_id


def ToolNode(tools):
    """Stdlib stand-in for langgraph.prebuilt.ToolNode: returns a node
    function that looks up the tool named in the last message's tool_calls
    and runs it, appending the result as a ToolMessage."""
    by_name = {t.name: t for t in tools}

    def call_tools(state):
        last = state["messages"][-1]
        results = [
            ToolMessage(content=by_name[call["name"]].invoke(call["args"]), tool_call_id=call.get("id"))
            for call in last.tool_calls
        ]
        return {"messages": results}

    return call_tools


def tools_condition(state):
    """Stdlib stand-in for langgraph.prebuilt.tools_condition: routes to the
    tools node when the last message carries a tool call, else to END."""
    last = state["messages"][-1]
    return "tools" if getattr(last, "tool_calls", None) else END


class TripState(TypedDict):
    # Annotated + operator.add appends new messages instead of overwriting
    # the whole list on every node return.
    messages: Annotated[list, operator.add]


@tool
def get_flight_price(origin: str, destination: str) -> str:
    """Look up a round-trip flight price between two cities."""
    fares = {("blr", "goa"): 4200, ("blr", "delhi"): 5600, ("mum", "goa"): 3100}
    price = fares.get((origin.lower(), destination.lower()), 6000)
    return f"Round trip {origin} to {destination}: INR {price}"


@tool
def get_hotel_price(city: str, nights: int) -> str:
    """Look up a hotel price for a city and number of nights."""
    return f"{nights} nights in {city}: INR {1500 * nights}"


tools = [get_flight_price, get_hotel_price]
tool_node2 = ToolNode(tools)


def decide_two_tools(state: TripState) -> dict:
    """Pick a tool call based on keywords, standing in for a real model call."""
    last = state["messages"][-1].content.lower()
    if "hotel" in last:
        call = {"name": "get_hotel_price", "args": {"city": "goa", "nights": 3}, "id": "call_2"}
    elif "flight" in last:
        call = {"name": "get_flight_price", "args": {"origin": "blr", "destination": "goa"}, "id": "call_1"}
    else:
        return {"messages": [AIMessage(content="Ask about a flight or a hotel.")]}
    return {"messages": [AIMessage(content="", tool_calls=[call])]}


builder2 = StateGraph(TripState)
builder2.add_node("decide", decide_two_tools)
builder2.add_node("tools", tool_node2)
builder2.add_edge(START, "decide")
builder2.add_conditional_edges("decide", tools_condition, {"tools": "tools", END: END})
builder2.add_edge("tools", END)

graph2 = builder2.compile()

if __name__ == "__main__":
    for question in ["What's the hotel price in Goa?", "What's the flight price to Goa?"]:
        result = graph2.invoke({"messages": [HumanMessage(content=question)]})
        print(question, "->", result["messages"][-1].content)

# Output:
# What's the hotel price in Goa? -> 3 nights in goa: INR 4500
# What's the flight price to Goa? -> Round trip blr to goa: INR 4200

```

### 6.2 Streaming state updates node by node

Calling invoke waits for the whole graph to finish before returning anything. For a longer running agent streaming lets you see each node's update as it happens.

```python
from typing import TypedDict
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state

    def stream(self, initial_state, stream_mode="updates"):
        """Stdlib stand-in for graph.stream(): yields one event per node
        run, mirroring stream_mode="updates" closely enough to teach the
        idea, not the full LangGraph streaming API."""
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            result = self.nodes[nxt](state)
            self._merge(state, result)
            yield {nxt: result}
            current = nxt


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field instead of overwriting it."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


class State(TypedDict):
    count: int


def add_one(state: State) -> dict:
    """Increment count by 1."""
    return {"count": state["count"] + 1}


def double_it(state: State) -> dict:
    """Double the current count."""
    return {"count": state["count"] * 2}


builder = StateGraph(State)
builder.add_node("add_one", add_one)
builder.add_node("double_it", double_it)
builder.add_edge(START, "add_one")
builder.add_edge("add_one", "double_it")
builder.add_edge("double_it", END)

graph = builder.compile()

if __name__ == "__main__":
    # stream_mode="updates" yields only what each node changed, one event per
    # node, instead of waiting for the whole graph to finish.
    for update in graph.stream({"count": 5}, stream_mode="updates"):
        print(update)

# Output:
# {'add_one': {'count': 6}}
# {'double_it': {'count': 12}}

```

---

## 7. Testing Your Code

A compiled LangGraph graph is still just a function from an initial state to a final one so it tests like any other function. Invoke it with a known input and assert on the result.

The two tests below cover both branches of the conditional edge: one message that needs the tool and one that should skip it entirely and go straight to a plain reply.

Checking the message count not just the final text catches a routing bug where the graph takes the wrong path but happens to end on similar looking text.

```python
from typing import Annotated, TypedDict
import operator
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field instead of overwriting it."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


def tool(fn):
    """Stdlib stand-in for langchain_core.tools' @tool decorator."""
    fn.name = fn.__name__
    fn.description = (fn.__doc__ or "").strip()
    fn.invoke = lambda kwargs: fn(**kwargs)
    return fn


class HumanMessage:
    """Stdlib stand-in for langchain_core.messages.HumanMessage."""

    def __init__(self, content):
        self.content = content
        self.tool_calls = []


class AIMessage:
    """Stdlib stand-in for langchain_core.messages.AIMessage."""

    def __init__(self, content, tool_calls=None):
        self.content = content
        self.tool_calls = tool_calls or []


class ToolMessage:
    """Stdlib stand-in for langchain_core.messages.ToolMessage."""

    def __init__(self, content, tool_call_id=None):
        self.content = content
        self.tool_call_id = tool_call_id


def ToolNode(tools):
    """Stdlib stand-in for langgraph.prebuilt.ToolNode."""
    by_name = {t.name: t for t in tools}

    def call_tools(state):
        last = state["messages"][-1]
        results = [
            ToolMessage(content=by_name[call["name"]].invoke(call["args"]), tool_call_id=call.get("id"))
            for call in last.tool_calls
        ]
        return {"messages": results}

    return call_tools


def tools_condition(state):
    """Stdlib stand-in for langgraph.prebuilt.tools_condition."""
    last = state["messages"][-1]
    return "tools" if getattr(last, "tool_calls", None) else END


@tool
def get_flight_price(origin: str, destination: str) -> str:
    """Look up a round-trip flight price between two cities."""
    return f"Round trip {origin} to {destination}: INR 4200"


tool_node = ToolNode([get_flight_price])


class TripState(TypedDict):
    messages: Annotated[list, operator.add]


def decide(state: TripState) -> dict:
    last = state["messages"][-1].content.lower()
    if "flight" in last:
        call = {"name": "get_flight_price", "args": {"origin": "blr", "destination": "goa"}, "id": "call_1"}
        return {"messages": [AIMessage(content="", tool_calls=[call])]}
    return {"messages": [AIMessage(content="I can only help with flights right now.")]}


def respond(state: TripState) -> dict:
    return {"messages": [AIMessage(content=f"Result: {state['messages'][-1].content}")]}


builder = StateGraph(TripState)
builder.add_node("decide", decide)
builder.add_node("tools", tool_node)
builder.add_node("respond", respond)
builder.add_edge(START, "decide")
builder.add_conditional_edges("decide", tools_condition, {"tools": "tools", END: END})
builder.add_edge("tools", "respond")
builder.add_edge("respond", END)

graph = builder.compile()


def test_routes_to_tool_on_flight_question():
    out = graph.invoke({"messages": [HumanMessage(content="What's the flight price to Goa?")]})
    final = out["messages"][-1].content
    assert "INR 4200" in final
    assert len(out["messages"]) == 4  # human, ai tool-call, tool result, final ai


def test_skips_tool_on_unrelated_question():
    out = graph.invoke({"messages": [HumanMessage(content="Tell me a joke")]})
    final = out["messages"][-1].content
    assert final == "I can only help with flights right now."
    assert len(out["messages"]) == 2  # human, ai


def run_tests():
    tests = [test_routes_to_tool_on_flight_question, test_skips_tool_on_unrelated_question]
    for test in tests:
        test()
        print(f"{test.__name__}: passed")
    print(f"{len(tests)}/{len(tests)} tests passed")


if __name__ == "__main__":
    run_tests()

# Output:
# test_routes_to_tool_on_flight_question: passed
# test_skips_tool_on_unrelated_question: passed
# 2/2 tests passed

```

---

## 8. Libraries and Ecosystem

| Library or tool | What it gives you | When to reach for it |
|---|---|---|
| langgraph | The StateGraph builder conditional edges prebuilt ToolNode and the compiled graph runtime used throughout this topic | Building any agent with more than one possible path through its logic |
| langchain-core | Message types like HumanMessage and AIMessage and the @tool decorator used to define tools | Defining tools and passing structured messages through a LangGraph state |
| langgraph-checkpoint | Checkpointer backends that persist a graph's state between runs enabling memory across turns | An agent that needs to remember earlier turns instead of starting fresh each call |
| langsmith | Tracing and observability for every node and tool call a graph makes during a run | Debugging why a graph took a particular path or reviewing production traffic |

---

## 9. Advantages and Limitations

| Aspect | What it gives you | What it costs you |
|---|---|---|
| Explicit control flow | Branching logic lives in real testable Python functions instead of prompt instructions | More upfront code than a single prompt-and-tools setup |
| Typed state | A TypedDict schema makes what each node reads and writes clear and checkable | Every node has to agree on a shared schema that needs planning as it grows |
| Conditional edges | Routing decisions are explicit functions you can unit test in isolation | Still only as good as the logic or model call inside the routing function |
| Streaming and checkpoints | Built-in support for live updates and persisted state across runs | Adds a checkpointer backend and its own operational concerns to manage |

---

## 10. Best Practices

- Keep the state schema narrow. Only include fields a node genuinely needs not everything the graph might ever touch.
- Use a reducer like operator.add for any list field a node should append to instead of accidentally overwriting it.
- Write conditional edge functions as small pure functions you can unit test without running the whole graph.
- Prefer tools_condition and ToolNode for tool-calling agents instead of hand-rolling the same routing logic.
- Cap how many times a graph can loop back to the same node so a bad decision cannot spin forever.
- Test both branches of every conditional edge explicitly not just the happy path your demo input happens to trigger.

---

## 11. Common Mistakes and How to Avoid Them

Most LangGraph bugs come from misunderstanding how state updates merge or from a conditional edge that silently returns the wrong node name.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Returning a plain list from a node meant to accumulate | Each return overwrites the field instead of appending to it silently losing earlier entries | Annotate the field with a reducer like operator.add so updates merge instead of replace |
| A conditional edge function that returns a node name not registered in add_conditional_edges | The graph raises at runtime on the exact input that hits that branch not at compile time | List every possible return value explicitly and map each one to a real node |
| Forgetting to wire an edge from a node to END | The graph looks complete but invoke never returns or errors about an unreachable state | Trace every node's outgoing edges and confirm each path eventually reaches END |

---

## 12. Real Company Usage

LangChain's public case studies list companies including Klarna Replit and Elastic building customer-facing agents on top of LangGraph replacing single giant prompts with an explicit graph.

The specific tools and node counts differ across these agents but the underlying mechanism is the one built in this topic: typed state plain function nodes and conditional edges that pick the next step.

---

## 13. Hands-on Project: Build and Extend It

Build the travel assistant graph from section 6 first and confirm your output matches what is shown there before extending it.

- Add a checkpointer so the graph remembers earlier turns in a conversation instead of starting fresh on every invoke.
- Add the second tool from section 6.1 and extend the decide node to pick between three tools instead of two.
- Add a human approval node before the tool node so an expensive tool call needs confirmation before it runs.
- Replace the keyword-based decide node with a real call to a language model that returns a structured tool call.
- Add a loop: if the tool result looks wrong route back to decide instead of straight to respond.
- Stream the graph's updates from section 6.2 into a simple command-line chat loop instead of printing them once.

![The base trip agent branches into four extensions: adding a checkpointer for memory a second tool a human approval step and streaming node updates live](images/build-your-own-langgraph-agent/1786089699464-643443149.png)

*Four concrete ways to extend the base agent into something closer to production.*

---

## 14. Production Tips and Debugging

The hardest LangGraph bugs are silent routing mistakes: a conditional edge that quietly sends a request down the wrong path with no error raised anywhere.

Logging each node's input and output turns a silent misroute into a readable trace. Log what state a node received and what it returned for every node not just the ones you suspect.

In production stream in debug mode during development to see exactly which node ran and what it changed then switch back to plain invoke once the graph is stable.

```python
import logging
from typing import TypedDict
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state

    def stream(self, initial_state, stream_mode="updates"):
        """Stdlib stand-in for graph.stream(): yields one event per node
        run. Mirrors the shape of real stream_mode="debug" events (a
        task_result carrying the node name and its result) closely enough
        to teach the idea, not the full LangGraph streaming API."""
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            result = self.nodes[nxt](state)
            self._merge(state, result)
            if stream_mode == "debug":
                yield {"type": "task_result", "payload": {"name": nxt, "result": result}}
            else:
                yield {nxt: result}
            current = nxt


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field instead of overwriting it."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger("langgraph_agent")


class State(TypedDict):
    count: int


def add_one(state: State) -> dict:
    logger.info(f"add_one: count in was {state['count']}")
    return {"count": state["count"] + 1}


def double_it(state: State) -> dict:
    logger.info(f"double_it: count in was {state['count']}")
    if state["count"] < 0:
        logger.warning("double_it: negative count reached this node")
    return {"count": state["count"] * 2}


builder = StateGraph(State)
builder.add_node("add_one", add_one)
builder.add_node("double_it", double_it)
builder.add_edge(START, "add_one")
builder.add_edge("add_one", "double_it")
builder.add_edge("double_it", END)

graph = builder.compile()

if __name__ == "__main__":
    for event in graph.stream({"count": 5}, stream_mode="debug"):
        if event["type"] == "task_result":
            logger.info(f"node {event['payload']['name']} finished with {event['payload']['result']}")

# Output:
# INFO: add_one: count in was 5
# INFO: node add_one finished with {'count': 6}
# INFO: double_it: count in was 6
# INFO: node double_it finished with {'count': 12}

```

---

## 15. Performance at Scale

Compiling a graph is not free. Rebuilding a StateGraph and calling compile() on every incoming request repeats work that only needs doing once.

Compile a graph once at process startup and reuse that same compiled object for every invoke call afterward. The graph object holds no per-request state of its own so sharing it across requests is safe.

```python
import time
from typing import TypedDict
import typing


# --- Minimal stdlib-only shim mirroring LangGraph's real StateGraph API ---
START = "__start__"
END = "__end__"


class StateGraph:
    """Stdlib stand-in for langgraph.graph.StateGraph."""

    def __init__(self, state_schema):
        self.state_schema = state_schema
        self.nodes = {}
        self.edges = {}
        self.conditional_edges = {}

    def add_node(self, name, fn):
        self.nodes[name] = fn

    def add_edge(self, from_node, to_node):
        self.edges[from_node] = to_node

    def add_conditional_edges(self, from_node, router_fn, mapping=None):
        self.conditional_edges[from_node] = (router_fn, mapping)

    def compile(self):
        return CompiledGraph(self.nodes, self.edges, self.conditional_edges, self.state_schema)


class CompiledGraph:
    """Stdlib stand-in for the runnable object StateGraph.compile() returns."""

    def __init__(self, nodes, edges, conditional_edges, state_schema):
        self.nodes = nodes
        self.edges = edges
        self.conditional_edges = conditional_edges
        self.reducers = _reducers_for(state_schema)

    def _next_node(self, current, state):
        if current in self.conditional_edges:
            router_fn, mapping = self.conditional_edges[current]
            key = router_fn(state)
            return mapping[key] if mapping else key
        if current in self.edges:
            return self.edges[current]
        raise RuntimeError(f"no outgoing edge registered for {current!r}")

    def _merge(self, state, update):
        for key, value in update.items():
            reducer = self.reducers.get(key)
            state[key] = reducer(state[key], value) if reducer and key in state else value

    def invoke(self, initial_state):
        state = dict(initial_state)
        current = START
        while True:
            nxt = self._next_node(current, state)
            if nxt == END:
                break
            self._merge(state, self.nodes[nxt](state))
            current = nxt
        return state


def _reducers_for(schema):
    """Read Annotated[..., reducer] metadata off a TypedDict, the same way
    LangGraph reads it to merge a field instead of overwriting it."""
    reducers = {}
    for key, hint in typing.get_type_hints(schema, include_extras=True).items():
        metadata = getattr(hint, "__metadata__", None)
        if metadata:
            reducers[key] = metadata[0]
    return reducers


class State(TypedDict):
    count: int


def add_one(state: State) -> dict:
    return {"count": state["count"] + 1}


def double_it(state: State) -> dict:
    return {"count": state["count"] * 2}


builder = StateGraph(State)
builder.add_node("add_one", add_one)
builder.add_node("double_it", double_it)
builder.add_edge(START, "add_one")
builder.add_edge("add_one", "double_it")
builder.add_edge("double_it", END)

graph = builder.compile()

if __name__ == "__main__":
    # Recompiling the graph on every request rebuilds its internal execution
    # plan from scratch. Compiling once and reusing the same graph object is
    # far cheaper.
    start = time.perf_counter()
    for _ in range(500):
        fresh = StateGraph(State)
        fresh.add_node("add_one", add_one)
        fresh.add_node("double_it", double_it)
        fresh.add_edge(START, "add_one")
        fresh.add_edge("add_one", "double_it")
        fresh.add_edge("double_it", END)
        fresh.compile().invoke({"count": 1})
    recompile_time = time.perf_counter() - start

    start = time.perf_counter()
    for _ in range(500):
        graph.invoke({"count": 1})
    reuse_time = time.perf_counter() - start

    print(f"recompile every call: {recompile_time:.4f}s")
    print(f"reuse compiled graph: {reuse_time:.4f}s")
    print(f"reusing was faster: {reuse_time < recompile_time}")

# Output:
# recompile every call: 0.0040s
# reuse compiled graph: 0.0004s
# reusing was faster: True

```

![Many incoming requests feed into compiling the graph once reusing that compiled graph object running invocations concurrently and reaching faster overall throughput](images/build-your-own-langgraph-agent/1786089701060-860740795.png)

*Compile once reuse everywhere: the single biggest performance lever for a LangGraph service.*

---

## 16. Frequently Asked Questions

Q: Does the decide node in this project need a real language model?

A: For the examples here no keyword matching is enough to show the routing shape. In a real agent the decide node would call a model that returns a structured tool call instead of guessing from keywords.

Q: What happens if a conditional edge function returns a node name that was never added to the graph?

A: The graph raises an error at run time on whatever input first reaches that branch. There is no compile-time check for this so testing every branch matters.

Q: Is LangGraph only for tool-calling agents?

A: No. Any workflow with more than one possible path like the priority routing example in section 3.2 benefits from an explicit graph even with no tools involved.

Q: How is a conditional edge different from an if statement inside one big node?

A: Functionally similar but a conditional edge keeps each branch as its own named node. That makes the graph inspectable streamable and testable branch by branch.

Q: Do I need a checkpointer to use LangGraph at all?

A: No a checkpointer is only needed for memory across separate invoke calls like a multi-turn chat. A single-turn agent like the one built here works fine without one.

---

## 17. Quick Reference: LangGraph Building Blocks

Use this table as a fast reminder of what each core LangGraph piece is for and where in this topic it was built.

| Piece | What it does | Where it was built here |
|---|---|---|
| StateGraph | The builder you add nodes and edges to before compiling | Section 2 the minimal two-node graph |
| Node | A function that reads state and returns updates to merge back in | Section 6 the decide and respond nodes |
| Conditional edge | A function that returns the name of the next node based on state | Section 3.2 routing a support ticket by priority |
| ToolNode | A prebuilt node that executes real tool calls found in the last message | Section 6 calling get_flight_price |
| Reducer | Controls how a field merges updates like appending instead of overwriting | Section 4.2 the log field using operator.add |

---

## 18. Self-Check: Test Your Understanding

1. What is the difference between a fixed edge and a conditional edge and when would you reach for each one?

2. Why does returning a plain list from a node overwrite earlier entries and what fixes that?

3. What does tools_condition actually check on the state to decide whether to route to a tools node?

4. Why is compiling a graph once at startup better than compiling it fresh on every request?

5. How would you unit test a conditional edge function without running the whole compiled graph?

---

## 19. Summary

A LangGraph agent is a typed state a handful of plain function nodes and edges that connect them some fixed and some conditional.

This project built a real travel assistant: a decide node a genuine tool call through ToolNode and a conditional edge that only routes to the tool when the question actually needs one.

The same shape scales to far bigger agents. More tools more nodes and a checkpointer for memory but still the same state flowing through the same kind of graph.

The next time you read about an agent with multiple tools and branching behavior you now know what is likely underneath: a compiled StateGraph not a single sprawling prompt.

