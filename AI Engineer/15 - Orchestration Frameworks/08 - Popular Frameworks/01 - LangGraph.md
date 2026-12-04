# LangGraph

*AI Engineer › Orchestration Frameworks › Popular Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/langgraph

The previous topic covered LangChain which composes prompts models and retrievers into chains. That works well until a workflow needs to branch loop or remember state across many steps. LangGraph comes from the same team as LangChain and solves this by modelling a workflow as an explicit graph instead of a straight line.

![A LangGraph workflow starts runs a plan node decides whether to call a tool or respond and loops back until done](../images/langgraph/1785915026020-665929049.png)

*LangGraph models a workflow as a graph with nodes edges and a decision point*

---

## 1. Introduction

### 1.1 What is it?

LangGraph is a low level framework for building stateful multi step LLM applications as graphs. You define nodes that do work edges that decide what runs next and a typed state object that every node reads and updates. Edges can be conditional and the graph can loop which makes it a natural fit for agents that plan act and retry. LangGraph works well with LangChain models and tools but does not require them. Any Python function can be a node.

### 1.2 Why does it exist?

Plain chains execute in one direction step one then step two then step three. Real agent behavior is rarely that clean an agent might need to call a tool check the result decide to call another tool and only then respond. Trying to force that into a linear chain leads to nested conditionals and workarounds. LangGraph exists to make branching looping and state management first class citizens instead of hacks.

### 1.3 Why should you learn it?

Any agent that needs to reason over multiple steps retry failed actions pause for human approval or keep long running state benefits from LangGraph's explicit graph model. It is also the runtime under LangChain's create_agent function. This lesson is a short overview. The full LangGraph track later in the course covers state routing memory checkpointing human in the loop streaming and deployment in depth.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **An agent that got stuck in a loop**
> 
> A team built a research agent with a plain LangChain chain: search summarize answer. It could not handle cases where the first search came back empty and a second different search was needed. They kept adding if statements until the code was unreadable. Switching to LangGraph they modeled retry as a loop back to the search node controlled cleanly by a conditional edge.

### 2.2 Business problem

> 💡 **Agents that give up too early or run forever**
> 
> Businesses building agents needed workflows that could retry on failure without looping forever and that could pause and resume across sessions. Ad hoc chain code made this fragile one bad edge case and the agent either crashed or looped endlessly. A graph model with explicit state and exit conditions made these workflows predictable and debuggable.

### 2.3 Why this concept is needed

> 💡 **State needs to be explicit not implicit**
> 
> When state is scattered across function arguments and closures it is hard to reason about what an agent knows at any point in its run. LangGraph makes state an explicit typed object that every node reads and updates so the entire history of an agent's run can be inspected logged and replayed.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| State | A typed object usually a TypedDict that holds everything the graph knows so far |
| Node | A function that receives the current state and returns a partial update to it |
| Edge | A fixed connection that says which node runs next |
| Conditional edge | A routing function that looks at the state and returns the name of the next node |
| Reducer | A rule for merging a node's update into a state field such as adding to a list instead of replacing it |
| START and END | Special markers for where the graph begins and where a run finishes |
| Checkpointer | Saves state after every step under a thread ID so a run can pause resume or keep conversation history |
| Compiled graph | The runnable object from builder.compile() with invoke stream and get_state methods |

### 3.2 Fundamental principles

LangGraph treats an agent workflow the same way you would draw it on a whiteboard: boxes for steps and arrows for what happens next some arrows conditional on the outcome of a box. Execution starts at an entry node and after each node runs the graph checks the outgoing edges to decide where to go next. Because loops are allowed an agent can retry a step ask a clarifying question or keep working until a condition says it is done. This is a sharp contrast to a plain chain that always moves forward through a fixed sequence.

![A linear chain runs in one direction while a LangGraph graph can branch and loop back to earlier nodes](../images/langgraph/1785915027935-365471649.png)

*Plain chains versus a LangGraph stateful graph*

### 3.3 Important components

- Nodes that wrap LLM calls tool calls or plain Python functions
- Conditional edges that route based on the content of the current state
- A state schema with optional reducers that defines what flows through the graph
- Checkpointers such as InMemorySaver for tests and SQLite or Postgres savers for production
- Prebuilt helpers such as MessagesState ToolNode and tools_condition for common agent graphs
- A compiled graph that can be invoked or streamed like any other runnable

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a LangGraph run actually executes**
> 
> - You call invoke or stream with an initial state and optionally a thread ID.
> - The run starts at the node connected to START.
> - Each node returns a partial update. Reducers merge it into the shared state.
> - Outgoing edges are checked. A conditional edge calls its routing function to pick the next node.
> - This repeats with state growing at each step. Loops are allowed.
> - If a checkpointer is set the state is saved after every step.
> - The run ends when an edge reaches END. If it takes more steps than the recursion_limit set in the config LangGraph stops it with a GraphRecursionError.

### 4.2 Internal processing

Internally LangGraph runs in steps an approach inspired by Google's Pregel system. In each step the scheduled nodes run their updates are applied to the state channels through reducers and the edges decide which nodes run in the next step. Nodes in the same step can run in parallel. A run stops with GraphRecursionError when it takes more steps than its recursion limit. Older versions defaulted to 25 steps but recent versions use a much higher default. So set recursion_limit in the run config yourself for any graph that can loop.

![A node runs a condition is checked the graph either loops back or moves to the next node until it reaches the final state](../images/langgraph/1785915029636-552752075.png)

*Step by step execution flow inside LangGraph*

### 4.3 Data flow

Data flows through three core pieces. Nodes are units of work that read the state and return only the fields they change. Edges including conditional ones decide routing between nodes. State carries everything the graph has learned so far such as messages tool results counters and the final answer. Because nodes return partial updates two nodes never need to know about each other's code. They only share field names in the state schema.

![LangGraph core splits into nodes edges and shared state](../images/langgraph/1785915031267-980493327.png)

*The three core building blocks of LangGraph*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

A production LangGraph application sits behind an API layer. Requests enter the compiled graph which runs nodes. These nodes can use LangChain chains for retrieval call LLMs directly or call external tools with the function calling pattern from the Function Calling and Tool Calling module. A checkpointer backed by Postgres or a similar database persists state after each step. So long running or interrupted sessions can resume on any server where they left off.

![A client talks to a LangGraph engine that runs retrieval and tool call nodes persists state through a checkpointer and calls an LLM provider](../images/langgraph/1785915032940-634870032.png)

*End to end architecture of a LangGraph powered agent*

### 5.2 Component interaction

- Next lesson LlamaIndex focuses on data indexing and retrieval which LangGraph nodes often call into
- LangGraph nodes commonly use LangChain chat models tools and chains from the previous lesson
- Tool nodes follow the tool calling pattern from the Function Calling and Tool Calling module
- The LangGraph track and the AI Agents and Tool Calling track later in the course go much deeper into these patterns

### 5.3 Scalability considerations

Because state is explicit and serialisable LangGraph runs can be checkpointed to a database and resumed by any worker. That makes horizontal scaling straightforward. The main cost driver is still the number of LLM calls a graph makes so bounding loop iterations matters as much as scaling compute.

### 5.4 Where it fits in production

LangGraph typically sits at the orchestration layer for agents that need more than a single LLM call coordinating tool use retries and multi-step reasoning while individual steps often delegate to LangChain chains or direct model calls.

---

## 6. Examples

### 6.1 Beginner example

A two node graph: one node asks the model and one adds a footer. MessagesState is a ready made state with a messages field whose reducer appends new messages instead of replacing the list. It needs an OPENAI_API_KEY.

```python
from langchain.chat_models import init_chat_model
from langgraph.graph import END, START, MessagesState, StateGraph

model = init_chat_model("gpt-5-mini", model_provider="openai")


def ask_model(state: MessagesState):
    reply = model.invoke(state["messages"])
    return {"messages": [reply]}


def add_footer(state: MessagesState):
    last = state["messages"][-1]
    return {"messages": [{"role": "assistant", "content": last.content + "\n(Answered by the study bot)"}]}


builder = StateGraph(MessagesState)
builder.add_node("ask_model", ask_model)
builder.add_node("add_footer", add_footer)
builder.add_edge(START, "ask_model")
builder.add_edge("ask_model", "add_footer")
builder.add_edge("add_footer", END)
graph = builder.compile()

result = graph.invoke({"messages": [{"role": "user", "content": "What is a vector database in one line?"}]})
print(result["messages"][-1].content)
```

Each node returns only the new message. The reducer on MessagesState adds it to the list so after the run the list holds the user message the model reply and the footer message.

### 6.2 Intermediate example

A tool calling agent with a loop. The agent node calls the model. tools_condition is a prebuilt conditional edge that goes to the tools node if the model asked for a tool and to END otherwise. After the tool runs the graph loops back to the agent.

```python
from langchain.chat_models import init_chat_model
from langchain_core.tools import tool
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import START, MessagesState, StateGraph
from langgraph.prebuilt import ToolNode, tools_condition


@tool
def order_status(order_id: str) -> str:
    """Return the delivery status for an order ID."""
    fake_db = {"A100": "out for delivery", "A200": "delivered yesterday"}
    return fake_db.get(order_id, "order not found")


tools = [order_status]
model = init_chat_model("gpt-5-mini", model_provider="openai").bind_tools(tools)


def agent(state: MessagesState):
    return {"messages": [model.invoke(state["messages"])]}


builder = StateGraph(MessagesState)
builder.add_node("agent", agent)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "agent")
builder.add_conditional_edges("agent", tools_condition)
builder.add_edge("tools", "agent")
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "customer-7"}, "recursion_limit": 10}
first = graph.invoke({"messages": [{"role": "user", "content": "Where is my order A100?"}]}, config)
print(first["messages"][-1].content)
second = graph.invoke({"messages": [{"role": "user", "content": "And what about A200?"}]}, config)
print(second["messages"][-1].content)
```

The checkpointer and thread_id make the second question work. The graph loads the saved messages for customer-7 so the model knows the earlier conversation. recursion_limit caps the number of steps in case the model keeps calling tools. LangChain's create_agent builds a graph very similar to this one for you.

### 6.3 Real-world production example

> 💡 **A multi-step research agent with retries**
> 
> A production research agent graph has a plan node a search node a summarize node and a decide node that checks whether the summary answers the original question. If not it loops back to search with a refined query up to a maximum number of retries before falling back to a best effort answer.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete research graph built with real LangGraph classes. It runs offline because search uses a small dictionary instead of a real search tool. It shows a typed state a reducer a conditional edge that loops a retry limit a checkpointer and streaming.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph

SEARCH_INDEX = {
    "langgraph checkpointer": "A checkpointer saves graph state after every step so a run can resume.",
}
MAX_ATTEMPTS = 3


class ResearchState(TypedDict):
    question: str
    query: str
    attempts: int
    notes: Annotated[list, operator.add]
    answer: str


def plan(state):
    return {"query": state["question"].lower(), "attempts": 0}


def search(state):
    attempt = state["attempts"] + 1
    result = SEARCH_INDEX.get(state["query"], "")
    note = f"try {attempt}: '{state['query']}' -> {'hit' if result else 'nothing'}"
    return {"attempts": attempt, "notes": [note], "answer": result}


def refine(state):
    return {"query": "langgraph checkpointer"}


def respond(state):
    if state["answer"]:
        return {"answer": f"Answer: {state['answer']}"}
    return {"answer": "Sorry. I could not find this."}


def route_after_search(state):
    if state["answer"] or state["attempts"] >= MAX_ATTEMPTS:
        return "respond"
    return "refine"


builder = StateGraph(ResearchState)
builder.add_node("plan", plan)
builder.add_node("search", search)
builder.add_node("refine", refine)
builder.add_node("respond", respond)
builder.add_edge(START, "plan")
builder.add_edge("plan", "search")
builder.add_conditional_edges("search", route_after_search, ["refine", "respond"])
builder.add_edge("refine", "search")
builder.add_edge("respond", END)

graph = builder.compile(checkpointer=InMemorySaver())

if __name__ == "__main__":
    config = {"configurable": {"thread_id": "user-42"}}
    for update in graph.stream({"question": "What does a LangGraph checkpointer do?"}, config, stream_mode="updates"):
        print("ran node:", list(update)[0])
    final = graph.get_state(config).values
    print("\n".join(final["notes"]))
    print(final["answer"])
    print("attempts:", final["attempts"])
```

Running it prints:

```text
ran node: plan
ran node: search
ran node: refine
ran node: search
ran node: respond
try 1: 'what does a langgraph checkpointer do?' -> nothing
try 2: 'langgraph checkpointer' -> hit
Answer: A checkpointer saves graph state after every step so a run can resume.
attempts: 2
```

### 7.2 Code explanation

- ResearchState is the state schema. notes uses Annotated with operator.add as its reducer so each node's notes are appended instead of overwriting the list.
- Each node returns only the fields it changes. search increments attempts and adds one note.
- route_after_search is the conditional edge. It goes to respond when there is an answer or the attempt limit is reached otherwise to refine which loops back to search.
- MAX_ATTEMPTS bounds the loop in your own logic. A recursion_limit in the config adds a second safety net as example 6.2 shows.
- stream with stream_mode updates yields one update per node which is how the run prints each node name. get_state reads the saved final state for the thread ID from the checkpointer.

### 7.3 Best coding practices

- Always bound loops with a maximum attempt count to avoid infinite cycles
- Keep node functions small and return only the fields they change
- Use reducers for list fields that several nodes add to
- Use a checkpointer with a thread ID for any workflow that is multi turn or may need to resume
- Use stream to log or display the node sequence taken during a run

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- langgraph: the core StateGraph edges reducers and prebuilt helpers
- langgraph-checkpoint-sqlite and langgraph-checkpoint-postgres for persisting state
- langchain-core and partner packages for chat models and tools used inside nodes

### 8.2 Frameworks

- LangSmith Deployment formerly called LangGraph Platform for deploying and managing LangGraph applications as services
- LangChain's create_agent which builds a standard tool calling agent graph on LangGraph

### 8.3 Tools

- LangSmith for tracing and visualising graph runs step by step
- LangGraph Studio for viewing a graph and stepping through runs during development
- SQLite or Postgres checkpointers for state persistence

### 8.4 When to use each

Use a plain LangChain chain when your workflow is a fixed sequence of steps. Use create_agent for a standard tool calling agent. Use LangGraph directly as soon as you need custom branching retries parallel branches human approval or a workflow that can pause and resume. Use a managed deployment option when you need to run and monitor these graphs as production services.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Explicit state makes complex agent behavior easier to reason about and debug
- Native support for branching and loops without contorted chain logic
- Checkpointing enables long running or resumable agent sessions
- Works naturally with existing LangChain chains and tools

### 9.2 Drawbacks

- More upfront design work than a simple linear chain
- Debugging a large graph with many conditional edges can still get complex
- Learning curve is steeper than plain chains for newcomers

### 9.3 Trade-offs

LangGraph trades the simplicity of a linear chain for the flexibility to model real agent behavior. For simple one-shot tasks a plain chain is faster to write. For anything involving retries tool use or multi-step reasoning the graph model pays off quickly.

### 9.4 Common mistakes

- Forgetting to bound loops leading to runs that never terminate
- Letting state grow unbounded instead of trimming what is no longer needed
- Putting too much logic inside a single node instead of splitting it across nodes
- Not persisting state for workflows that realistically need to resume later

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically define a strict state schema cap loop iterations explicitly and use a checkpointer in any workflow that involves human review or could be interrupted mid-run.

### 10.2 Optimization techniques

- Short circuit conditional edges as early as possible to avoid unnecessary node execution
- Cache expensive node results like tool calls when the same input recurs
- Stream intermediate state updates to the client for long running graphs

### 10.3 Performance recommendations

- Keep the state object small large state slows down checkpointing and serialization
- Run independent nodes concurrently where the graph structure allows it
- Monitor average attempts per run to catch workflows that loop more than expected

---

## 11. Real Company Usage

### 11.1 LinkedIn

LinkedIn has spoken publicly about building agent features such as its hiring assistant and an internal SQL assistant on LangGraph.

### 11.2 Uber

Uber's developer platform team has presented its use of LangGraph to build agents that help engineers with tasks such as generating unit tests.

### 11.3 Replit

Replit has described building Replit Agent with LangGraph to plan edit and verify code changes with human review points.

### 11.4 Klarna

LangChain's published customer story describes Klarna's customer support assistant as built with LangGraph and monitored with LangSmith.

### 11.5 AppFolio

AppFolio has described Realm-X its assistant for property managers as built with LangGraph so it can handle multi step requests.

### 11.6 Elastic

Elastic has described using LangGraph in its security AI features to orchestrate multi step LLM workflows over search results.

### 11.7 Production architecture

Across these companies the common pattern is a graph with a small number of well defined nodes at least one conditional edge for tools retries or escalation and a checkpointer so long running sessions survive restarts.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a research assistant graph that takes a question searches for information checks whether the answer is sufficient and either responds or refines the search up to a maximum number of attempts.

### 12.2 Step-by-step implementation

1. Define a TypedDict state with fields for the question query attempts notes and final answer
2. Write a search node that calls a retriever or search tool and stores the results in state
3. Write a conditional edge that checks whether the results look sufficient
4. Add a refine node that rewrites the query if the results are not sufficient
5. Cap the loop at a fixed number of attempts to guarantee termination
6. Add a respond node and compile the graph with a checkpointer then stream a run and print each node

### 12.3 Production-ready approach

For production add a checkpointer so sessions survive restarts structured logging of the node sequence taken on each run and alerting when a graph consistently hits its maximum attempt limit that usually signals a retrieval or prompt problem worth investigating.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Conditional edges that return a node name that does not exist in the graph
- A list field without a reducer so each update replaces earlier items instead of adding to them
- Loops that never reach their exit condition and end in GraphRecursionError
- Forgetting the thread_id in config when a checkpointer is set so every call starts a fresh conversation

### 13.2 Debugging techniques

- Stream with stream_mode updates or values to see each node and the state after it
- Draw the graph with graph.get_graph().draw_mermaid() to confirm edges route where you expect
- Call individual node functions directly with a hand written state dictionary to unit test them

### 13.3 Monitoring

Track the average number of node executions per run and the distribution of exit paths. A shift toward more retries or a specific exit path can signal a change in upstream data quality or a prompt regression.

### 13.4 Logging

Log the full sequence of nodes visited the state diff at each step and the final exit reason for every run so any unexpected behavior can be replayed and understood after the fact.

### 13.5 Security

Validate any external tool results before merging them into state since a compromised or malformed tool response can otherwise poison decisions made by later nodes in the graph.

### 13.6 Cost optimization

Cap loop iterations tightly cache node results for repeated inputs and use a cheaper model for lightweight nodes like routing decisions reserving the strongest model for nodes that need it.

---

## 14. Summary

### 14.1 Key takeaways

- LangGraph models agent workflows as explicit graphs of nodes edges and shared state
- Conditional edges and loops let agents retry branch and pause without contorted chain logic
- Checkpointing makes long running or resumable agent sessions practical

### 14.2 Important points to remember

- Always bound loops with a maximum attempt count
- Keep state schemas explicit use reducers for lists and keep nodes small
- Next up is LlamaIndex which focuses on indexing and retrieving data that graph nodes often depend on

### 14.3 Quick revision

LangGraph adds explicit state branching loops and checkpointing to LLM applications. That makes it the natural choice for agents that need to plan retry and remember across many steps. Next we move to LlamaIndex which focuses on the data indexing and retrieval side of these applications.

![This lesson was LangGraph the next lesson is LlamaIndex](../images/langgraph/1785915034651-89396514.png)

*Continue to the next lesson LlamaIndex*

