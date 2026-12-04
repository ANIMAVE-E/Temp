# LangGraph MCP

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/langgraph-mcp

The previous lesson langchain-mcp covered how the langchain-mcp-adapters package converts MCP tools into LangChain Tool objects so a single flat agent can call them. This lesson covers langgraph-mcp using those same converted tools inside LangGraph a graph based framework where an agent is built from separate nodes and edges instead of one flat tool-calling loop.

![A LangGraph flow starting at a planner node branching to an MCP tool node connected to an MCP server then reaching a responder node](../images/langgraph-mcp/1785839882330-251967429.png)

*This is the shape of a LangGraph agent that calls out to an MCP server from inside one of its nodes.*

---

## 1. Introduction

### 1.1 What is it?

LangGraph MCP integration means giving one or more nodes in a LangGraph graph access to tools converted from an MCP server using the same langchain-mcp-adapters conversion covered in the previous lesson.

### 1.2 Why does it exist?

A single flat agent works well for simple tasks but many real workflows need explicit steps branching and shared state. LangGraph gives you that structure and MCP integration lets any node in that structure reach external tools.

### 1.3 Why should you learn it?

LangGraph is the runtime underneath LangChain 1.x agents (create_agent builds a LangGraph graph) and the usual choice when an agent needs explicit steps. Knowing how MCP tools plug into its nodes and state is directly useful for production agent design.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of an assembly line where each station does one job and passes the product to the next station. A LangGraph graph works the same way: each node does one job and one of those stations might be a worker who calls out to an MCP server to fetch a part before passing the result along.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs an agent that first plans a task then looks up data from an internal MCP server then formats a final answer. Cramming all of that into one flat tool-calling loop makes the logic hard to follow and hard to test one step at a time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a graph structure every branch and retry has to be handled inside one big prompt loop. Splitting the work into nodes some of which call MCP tools makes each step independently testable and easier to reason about.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Node | One step in a LangGraph graph implemented as a function that reads state and returns an update |
| Edge | A connection deciding which node runs next. A conditional edge picks the next node from the current state |
| State | The shared data structure passed between nodes. MessagesState holds a messages list that new messages are appended to |
| ToolNode | A prebuilt node that runs every tool call in the last AI message (in parallel when there are several) and appends the results as tool messages |
| tools_condition | A prebuilt routing function that sends the graph to the tools node when the last AI message has tool calls and to the end otherwise |

### 3.2 Fundamental principles

Each node receives the current graph state does its work that may include calling an MCP tool through the adapter covered in the previous lesson and returns an update to that state for the next node to use.

### 3.3 Important components

- The graph definition wiring nodes and edges together into a runnable flow.
- The shared state object carrying data such as messages and tool results between nodes.
- One or more nodes that call MCP tools using the same converted tool objects from the previous lesson.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Fetch the MCP tools with MultiServerMCPClient.get_tools() as in the previous lesson.
> - Bind them to the chat model in an agent node and put the same tools in a ToolNode.
> - Add a conditional edge from the agent node with tools_condition and an edge from the tools node back to the agent.
> - Run the graph. It loops between model and tools until the model answers without asking for a tool.

### 4.2 Internal processing

Binding tools to a model only lets the model ask for a tool call. Something still has to run the call. In LangGraph that is the ToolNode: it reads the tool calls from the last AI message calls the matching MCP backed tools through the adapter and appends one tool message per call to the state. Control then returns to the model node which sees the results and either asks for more tools or writes the final answer.

![A graph node calling an MCP adapter which reaches an MCP server then updating a state field with the result](../images/langgraph-mcp/1785839885678-101159738.png)

*This is the same adapter call from the previous lesson just triggered from inside one graph node instead of one flat agent loop.*

### 4.3 Data flow

State flows into a node the node may call an MCP tool as part of its work and the updated state flows out to whichever node or edge condition runs next.

![Graph state flowing into a node the node calling an MCP tool and the tool result becoming part of the graph state flowing out](../images/langgraph-mcp/1785839884128-230343407.png)

*State passing between graph nodes covered generally in LangGraph works exactly the same way when the node in the middle happens to call an MCP tool.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A LangGraph application can dedicate separate nodes to separate MCP servers letting one node call a search server and another call a database server before a final node merges their results.

![A LangGraph app with a node calling an MCP search server another node calling an MCP database server and both feeding a responder node](../images/langgraph-mcp/1785839887196-371035277.png)

*Splitting MCP calls across dedicated nodes keeps each one focused on a single server and easy to test on its own.*

### 5.2 Component interaction

- A conditional edge can route execution to a different MCP-backed node depending on what the current state needs.
- This connects directly to multi-server architecture covered earlier in this course now expressed as separate graph nodes instead of one shared tool list.
- The next lesson moves away from LangChain entirely and looks at how OpenAI supports MCP directly.

### 5.3 Scalability considerations

Adding a new MCP server usually means adding one new node rather than changing existing nodes that keeps the graph easy to extend as more servers come online.

### 5.4 Where it fits in production

Production LangGraph deployments often use this pattern to isolate slow or unreliable MCP servers behind their own node so a timeout in one server does not block nodes that do not depend on it.

![A router node deciding between an MCP search node and an MCP database node based on the request then merging their outputs](../images/langgraph-mcp/1785839888679-80048958.png)

*Conditional routing like this lets a graph pick the right MCP server for a given request instead of always calling every server.*

---

## 6. Examples

### 6.1 Beginner example

A beginner graph does not even need a model. One node calls an MCP tool directly and a second node formats the result. Here is the weather server used in this lesson:

```python
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

mcp = MCPServer("weather")
FORECAST = {"pune": (31, "clear"), "mumbai": (33, "humid"), "bengaluru": (27, "light rain")}


@mcp.tool()
def get_weather(city: str) -> str:
    """Return today's temperature in Celsius and the sky for an Indian city."""
    if city.lower() not in FORECAST:
        raise ToolError(f"no forecast for {city}")
    temp, sky = FORECAST[city.lower()]
    return f"{city}: {temp} C and {sky}"


if __name__ == "__main__":
    mcp.run()

```

And the two node graph:

```python
import asyncio
from typing import TypedDict

from langchain_mcp_adapters.client import MultiServerMCPClient
from langgraph.graph import END, START, StateGraph

SERVERS = {
    "weather": {
        "command": "uv",
        "args": ["run", "--with", "mcp>=2.3", "weather_server.py"],
        "transport": "stdio",
    }
}


class WeatherState(TypedDict, total=False):
    city: str
    raw: str
    reply: str


async def build_graph():
    tools = {tool.name: tool for tool in await MultiServerMCPClient(SERVERS).get_tools()}

    async def lookup(state: WeatherState) -> WeatherState:
        blocks = await tools["get_weather"].ainvoke({"city": state["city"]})
        return {"raw": blocks[0]["text"]}

    def format_reply(state: WeatherState) -> WeatherState:
        city, details = state["raw"].split(": ", 1)
        return {"reply": f"Today in {city} it is {details}. Plan your commute accordingly."}

    graph = StateGraph(WeatherState)
    graph.add_node("lookup", lookup)
    graph.add_node("format_reply", format_reply)
    graph.add_edge(START, "lookup")
    graph.add_edge("lookup", "format_reply")
    graph.add_edge("format_reply", END)
    return graph.compile()


async def main():
    app = await build_graph()
    result = await app.ainvoke({"city": "Pune"})
    print(result["raw"])
    print(result["reply"])


if __name__ == "__main__":
    asyncio.run(main())

```

Running python two_nodes.py prints:

```text
Pune: 31 C and clear
Today in Pune it is 31 C and clear. Plan your commute accordingly.
```

### 6.2 Intermediate example

An intermediate graph adds a conditional edge that routes to one of two different MCP-backed nodes depending on what the user asked for.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support automation graph might have one node that calls an MCP ticketing server another that calls an MCP knowledge base server and a final node that combines both results into one reply all coordinated through shared graph state.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the standard tool calling loop with MCP tools: an agent node that calls the model and a ToolNode that runs whatever MCP tools the model asks for.

```python
import asyncio

from langchain.chat_models import init_chat_model
from langchain_mcp_adapters.client import MultiServerMCPClient
from langgraph.graph import START, MessagesState, StateGraph
from langgraph.prebuilt import ToolNode, tools_condition

SERVERS = {
    "weather": {
        "command": "uv",
        "args": ["run", "--with", "mcp>=2.3", "weather_server.py"],
        "transport": "stdio",
    }
}


async def build_graph():
    tools = await MultiServerMCPClient(SERVERS).get_tools()
    model = init_chat_model("openai:gpt-5-mini").bind_tools(tools)

    async def call_model(state: MessagesState):
        response = await model.ainvoke(state["messages"])
        return {"messages": [response]}

    graph = StateGraph(MessagesState)
    graph.add_node("agent", call_model)
    graph.add_node("tools", ToolNode(tools))
    graph.add_edge(START, "agent")
    graph.add_conditional_edges("agent", tools_condition)
    graph.add_edge("tools", "agent")
    return graph.compile()


async def main():
    app = await build_graph()
    question = "Should I carry an umbrella in Bengaluru today?"
    result = await app.ainvoke({"messages": [{"role": "user", "content": question}]})
    for message in result["messages"]:
        print(f"{message.type}: {message.text or message.tool_calls}")


if __name__ == "__main__":
    asyncio.run(main())

```

With OPENAI_API_KEY set the output looks like this (ids and the final wording come from the model and will differ):

```text
human: Should I carry an umbrella in Bengaluru today?
ai: [{'name': 'get_weather', 'args': {'city': 'Bengaluru'}, 'id': 'call_...', 'type': 'tool_call'}]
tool: Bengaluru: 27 C and light rain
ai: Yes. Bengaluru expects light rain today at about 27 C so carry an umbrella.
```

### 7.2 Code explanation

- MultiServerMCPClient.get_tools() converts the weather server’s tools exactly as in the previous lesson.
- init_chat_model("openai:gpt-5-mini").bind_tools(tools) lets the model request those tools.
- call_model is the agent node. It returns the model’s reply which MessagesState appends to the message list.
- ToolNode(tools) actually executes the requested MCP tool calls and tools_condition routes to it only when the last AI message contains tool calls.
- The edge from tools back to agent lets the model read the tool result and write the final answer.

### 7.3 Best coding practices

- Keep MCP tool setup outside the node function itself so the node stays focused on graph logic.
- Give each node a clear single responsibility especially when it owns a call to an external MCP server.
- Use conditional edges rather than branching logic inside a single node when routing between different MCP servers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- langgraph the graph orchestration library nodes and edges are built with.
- langchain-mcp-adapters the same MCP tool conversion package covered in the previous lesson.

### 8.2 Frameworks

LangGraph’s prebuilt ToolNode and tools_condition remove most of the wiring for a model plus tools loop. LangChain’s create_agent from the previous lesson builds the same loop for you when you do not need custom nodes.

### 8.3 Tools

LangGraph Studio a visual graph inspector helps trace exactly which node called an MCP tool and what state looked like before and after.

### 8.4 When to use each

Reach for LangGraph when a task needs multiple explicit steps or branches and stick with a flat LangChain agent covered in the previous lesson for simpler single-loop tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Splitting work across nodes makes each MCP tool call easy to test and reason about in isolation.
- Shared graph state gives every node visibility into results from earlier MCP calls without extra plumbing.

### 9.2 Drawbacks

- A graph with many nodes calling different MCP servers is more code to design and maintain than one flat agent.
- Debugging requires tracing state across several nodes instead of one single tool-calling loop.

### 9.3 Trade-offs

LangGraph trades the simplicity of a flat agent loop for explicit control over branching and state that pays off once a workflow needs more than a couple of tool calling steps.

### 9.4 Common mistakes

- Binding tools to the model but never adding a ToolNode so the model’s tool calls are never executed.
- Putting MCP tool calls directly inside conditional edge functions instead of inside proper nodes.
- Forgetting that state updates from one node must be shaped exactly as the next node expects.
- Calling an async MCP tool with invoke instead of ainvoke. MCP tools from the adapter are async so run the graph with ainvoke.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice keeps one node responsible for at most one MCP server mirroring the one client per server pattern from MCP architecture covered earlier in this course.

### 10.2 Optimization techniques

Fetch and convert MCP tools once when building the graph rather than reconnecting to a server inside every node call.

### 10.3 Performance recommendations

Run independent MCP backed nodes in parallel branches when their results do not depend on each other. ToolNode already runs several tool calls from one AI message in parallel.

---

## 11. Real Company Usage

### 11.1 LangChain

The LangChain team documents langchain-mcp-adapters together with LangGraph and its examples use exactly the model node plus ToolNode loop shown in this lesson.

### 11.2 Model providers

init_chat_model takes a provider prefixed name so the same MCP backed graph can run on OpenAI Anthropic or Google models by changing one string.

### 11.3 Research assistants

A common design has a planner node a search node backed by a web search MCP server and a writer node that drafts the final answer from the gathered results.

### 11.4 Support automation

Support graphs often route a ticket to a node that calls a ticketing MCP server or to a node that calls a knowledge base server depending on the ticket type.

### 11.5 Human approval steps

Teams put an interrupt before a node that calls a write tool on an MCP server (such as issuing a refund) so a person approves the action before the graph continues.

### 11.6 Coding agents

Coding agents use one node for file system and git MCP tools and a separate node for running tests so each step can be traced and retried on its own.

### 11.7 Production architecture

A typical production graph has a handful of nodes. Each one is responsible for one MCP server or one hand-written capability and they are wired together with conditional edges.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a two-node LangGraph graph where the first node calls an MCP server for weather data and the second node formats that data into a friendly reply.

### 12.2 Step-by-step implementation

1. Build or reuse a small MCP server exposing a get_weather tool.
2. Write a node that fetches this server tools and calls get_weather based on the incoming state.
3. Write a second node that takes the raw weather result and writes a friendly response.
4. Wire the two nodes together with an edge and run the graph end to end.

### 12.3 Production-ready approach

A production-ready version wraps the MCP call in the lookup node with asyncio.timeout and returns a fallback message in state when the server does not answer in time. A conditional edge then sends that case to a node that apologises instead of formatting weather data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a node returning a state update shaped differently than what the next node or edge condition expects.

### 13.2 Debugging techniques

Log the full state before and after each node runs especially nodes that call an MCP server to see exactly what changed.

### 13.3 Monitoring

Track how long each MCP-backed node takes to run since one slow server can delay every node that runs after it in the graph.

### 13.4 Logging

Log which node handled each step of a run making it straightforward to trace a failure back to a specific MCP server call.

### 13.5 Security

Limit which nodes can reach which MCP servers so a compromised node cannot silently call a server outside its intended scope.

### 13.6 Cost optimization

Skip calling an MCP-backed node entirely when a conditional edge can tell in advance that its result will not be needed.

---

## 14. Summary

### 14.1 Key takeaways

- LangGraph MCP integration reuses the same tool conversion from langchain-mcp now attached to individual graph nodes.
- Graph state carries data including MCP tool results from node to node as the graph runs.
- Splitting MCP calls across dedicated nodes keeps each server call isolated and easy to test.

### 14.2 Important points to remember

- A node calling an MCP server works the same way an adapter call does in a flat LangChain agent.
- Conditional edges can route to different MCP-backed nodes based on the current state.
- The next lesson openai-mcp covers how the OpenAI ecosystem itself integrates with MCP for tool access.

### 14.3 Quick revision

LangGraph MCP integration places MCP tool calls inside individual graph nodes letting state flow between them as the graph runs. The next lesson covers openai-mcp looking at how OpenAI supports MCP directly across its own tools and products.

![This lesson on LangGraph MCP leading into the next lesson on OpenAI MCP](../images/langgraph-mcp/1785839890275-368742953.png)

*The next lesson steps outside LangChain entirely to look at MCP support built directly into the OpenAI ecosystem.*

