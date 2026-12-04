# Dynamic Tool Routing in MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/dynamic-tool-routing

The previous lesson covered agent orchestration where a central orchestrator assigned sub tasks to worker agents. Inside every agent there is a smaller version of the same question: out of all the tools on all the connected MCP servers which ones should the model see for this request and which server should run the chosen call? This lesson covers dynamic tool routing: building a catalogue from many servers and avoiding name clashes and shortlisting the relevant tools for each request and sending the call to the right server.

![A router inspecting an incoming request and choosing between tool A and tool B](../images/dynamic-tool-routing/1785832970737-271476518.png)

*This is exactly what dynamic tool routing does: it examines each request as it arrives and picks the tool that actually fits it best.*

---

## 1. Introduction

### 1.1 What is it?

Dynamic tool routing means deciding at run time for each request which tools are offered to the model and where the resulting call is executed. It has two halves. Selection narrows a large tool catalogue down to the few tools that fit the request. Dispatch takes the tool the model picked and sends the tools/call to the server that owns it.

With two or three tools you can pass everything to the model and let it choose. Once a host connects to many MCP servers the catalogue can hold dozens or hundreds of tools and passing them all stops working well.

### 1.2 Why does it exist?

Every tool definition is sent to the model as part of the prompt. Hundreds of definitions cost thousands of input tokens on every request and leave less room for the actual task. Accuracy also drops when many tools look similar. OpenAI's function calling guide advises keeping the number of functions available at one time small for this reason. Routing keeps the model's choice small and relevant.

### 1.3 Why should you learn it?

Enterprise agents connect to many internal servers for payments and logistics and CRM and documents. Without routing they become slow and expensive and pick the wrong tool. Routing is also where you handle practical problems like two servers that both expose a tool called search.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> At a large government hospital in Chennai the help desk does not hand every patient a list of all forty departments. The clerk listens to the complaint and suggests two or three departments that fit and then gives a token for the right counter. The clerk shortlists and the token system dispatches. Dynamic tool routing does both jobs for an agent.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A quick commerce support agent is connected to payments and logistics and CRM servers with dozens of tools in total. Sending all of them on every chat costs tokens and the model sometimes calls create_payment_link when the customer only asked about a refund. A router sends only track_shipment for a delivery question and only refund_status for a refund question. A question about the weather gets no tool at all.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool discovery in the MCP Tools module showed how a client lists one server's tools. Dynamic server discovery in the Advanced MCP Concepts module showed how servers can appear at run time. Once many servers are connected the agent needs a policy for which of their tools to offer for each request. That policy is routing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool catalogue | Every tool from every connected server with its owning server and description and schema |
| Namespacing | Prefixing tool names with the server name such as tickets__search so names never clash |
| Shortlist | The few tools offered to the model for one request |
| Tool retrieval | Ranking tools against the request with keyword or embedding search over their names and descriptions |
| Dispatch | Sending the chosen call to the server that owns the tool |
| Fallback | What happens when no tool scores high enough such as answering directly or asking the user |

### 3.2 Fundamental principles

A fixed tool set chosen when the agent starts sends the same definitions for every request. A dynamic router looks at the request first. Good routing should rarely leave out the tool the request needs while keeping the shortlist small. Leaving out the right tool is worse than including one extra.

![A fixed tool chosen in advance compared with the right tool being chosen dynamically at runtime](../images/dynamic-tool-routing/1785832973021-698140956.png)

*This comparison is exactly why dynamic routing matters as the number of available tools grows: no single fixed choice fits every kind of incoming request.*

### 3.3 Important components

- Catalogue builder: calls tools/list on each server and refreshes when a server sends notifications/tools/list_changed.
- Namespacer: gives every tool a unique qualified name.
- Selector: rules or a classifier or tool retrieval that produces the shortlist.
- Dispatcher: maps the qualified name back to the server and original tool name and makes the call.
- Fallback policy: a clear action when nothing matches.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - At start up the host lists tools on every server and builds a namespaced catalogue with a search index over descriptions.
> - A request arrives. The selector ranks tools against it and keeps the top few above a minimum score.
> - Only the shortlisted definitions are sent to the model with the request.
> - The model picks a tool and arguments or answers directly.
> - The dispatcher finds the owning server and calls the original tool name there.
> - If a server announces that its tools changed the catalogue and index are rebuilt.

### 4.2 Internal processing

The selector usually indexes the tool name and description. That makes tool descriptions doubly important. They are what the model reads and also what the router searches. A tool with a vague description such as does stuff with orders will be routed badly no matter how good the router is.

![A request arriving the router examining its content selecting the best matching tool and routing to it](../images/dynamic-tool-routing/1785832974670-683254522.png)

*This flow is exactly the standard dynamic tool routing pattern matching each incoming request to its best-suited tool at the moment it arrives.*

### 4.3 Data flow

When no tool scores above the threshold the router offers no tools. The model then answers from its own knowledge or asks a clarifying question. This is better than forcing the closest tool which would make a call that cannot help.

![No tool matching well the router falling back to a default or asking for clarity avoiding a poor match](../images/dynamic-tool-routing/1785832976274-964147677.png)

*This is exactly why a fallback matters: forcing a request into the wrong tool is often worse than admitting no good match exists.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The router sits in the host between the model and the MCP clients. It holds the catalogue and the index. It decides which definitions the model sees and which client a call goes through.

![An agent sending a request to a dynamic router that chooses among a search tool calculator tool and database tool](../images/dynamic-tool-routing/1785832977792-94901830.png)

*This end-to-end view is exactly how dynamic tool routing fits within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- Tool calling with MCP at the start of this module is what happens after routing.
- Multi-server support from the Building MCP Clients module is how the host keeps one client per server.
- RAG with MCP earlier in this module used the same BM25 retrieval. Here the documents being searched are tool descriptions.
- The next lesson covers long running agents where routing decisions may need to survive across hours of work.

### 5.3 Scalability considerations

Keyword retrieval works for tens of tools. For hundreds use embeddings so a request like money not received matches refund_status. Cache the catalogue and rebuild it only on list changed notifications. Research such as ToolLLM and Gorilla and the RAG-MCP paper studied retrieving tools from very large sets for this reason.

### 5.4 Where it fits in production

Production routers also route by things other than meaning. A tenant may only be allowed certain servers. A region may need the server in Mumbai rather than Singapore for data residency. A degraded server may be skipped for its replica. These rules apply before or after the relevance shortlist.

---

## 6. Examples

### 6.1 Beginner example

Two servers both expose a tool named search. If the host passes both to the model with the same name it cannot tell them apart and may call the wrong one. Namespacing with the server name fixes this. The dispatcher strips the prefix and calls the original name on the right server.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

docs = MCPServer("docs")
tickets = MCPServer("tickets")


@docs.tool(name="search")
def search_docs(query: str) -> str:
    """Search the product documentation."""
    return f"docs result for '{query}'"


@tickets.tool(name="search")
def search_tickets(query: str) -> str:
    """Search open support tickets."""
    return f"ticket result for '{query}'"


async def main():
    catalogue = {}
    for server in (docs, tickets):
        async with Client(server) as client:
            for tool in (await client.list_tools()).tools:
                catalogue[f"{server.name}__{tool.name}"] = (server, tool.name, tool.description)
    print(sorted(catalogue))

    server, tool_name, _ = catalogue["tickets__search"]
    async with Client(server) as client:
        result = await client.call_tool(tool_name, {"query": "UPI refund failed"})
    print(result.content[0].text)


asyncio.run(main())
```

```text
['docs__search', 'tickets__search']
ticket result for 'UPI refund failed'
```

### 6.2 Intermediate example

Section 7 builds a router over three servers with five tools. It indexes each tool's name and description with BM25 and returns a shortlist per request with a minimum score. A delivery question gets track_shipment and a refund question gets refund_status. A weather question gets no tools because none of the servers can help.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Hosts with many MCP servers have all had to deal with this problem. VS Code lets users group tools into tool sets and turn servers on or off per chat because a single request can only carry a limited number of tools. Anthropic's API offers a tool search tool so Claude can look up and load tool definitions on demand instead of receiving all of them up front. Both are forms of dynamic tool routing.

---

## 7. Code Implementation

### 7.1 Complete implementation

ToolRouter loads tools from several MCP servers and namespaces them and indexes their names and descriptions. It returns a shortlist for each request and dispatches calls to the owning server. In a real agent the shortlist is the tools parameter of the model call.

```python
import asyncio
import re

from mcp import Client
from mcp.server.mcpserver import MCPServer
from rank_bm25 import BM25Okapi

payments = MCPServer("payments")
logistics = MCPServer("logistics")
crm = MCPServer("crm")


@payments.tool()
def refund_status(order_id: str) -> str:
    """Check the refund status of an order paid by UPI or card."""
    return f"refund for {order_id}: credited on 28 Nov"


@payments.tool()
def create_payment_link(amount: int) -> str:
    """Create a UPI payment link for an amount in rupees."""
    return f"https://pay.example/link/{amount}"


@logistics.tool()
def track_shipment(order_id: str) -> str:
    """Track where a shipment is and its expected delivery date."""
    return f"{order_id}: out for delivery in Lucknow"


@logistics.tool()
def change_delivery_address(order_id: str, address: str) -> str:
    """Change the delivery address of an order that has not shipped."""
    return f"{order_id}: address updated"


@crm.tool()
def customer_profile(phone: str) -> str:
    """Look up a customer's profile and loyalty tier by phone number."""
    return f"{phone}: gold tier since 2023"


def tokens(text: str) -> list[str]:
    stop = {"a", "an", "the", "of", "is", "my", "by", "or", "to", "for", "and", "in", "its", "that", "has", "not", "where", "when", "will", "i", "it", "be"}
    return [w for w in re.findall(r"[a-z]+", text.lower()) if w not in stop]


class ToolRouter:
    def __init__(self):
        self.entries: list[tuple[str, MCPServer, str, str]] = []

    async def load(self, servers: list[MCPServer]) -> None:
        for server in servers:
            async with Client(server) as client:
                for tool in (await client.list_tools()).tools:
                    self.entries.append((f"{server.name}__{tool.name}", server, tool.name, tool.description))
        self.index = BM25Okapi([tokens(f"{e[2].replace('_', ' ')} {e[3]}") for e in self.entries])

    def shortlist(self, request: str, k: int = 2, min_score: float = 0.5) -> list[str]:
        scores = self.index.get_scores(tokens(request))
        ranked = sorted(zip(scores, self.entries), key=lambda pair: pair[0], reverse=True)
        return [entry[0] for score, entry in ranked[:k] if score >= min_score]

    async def call(self, qualified_name: str, args: dict) -> str:
        _, server, tool_name, _ = next(e for e in self.entries if e[0] == qualified_name)
        async with Client(server) as client:
            result = await client.call_tool(tool_name, args)
        return result.content[0].text


async def main():
    router = ToolRouter()
    await router.load([payments, logistics, crm])
    print("tools in catalogue:", len(router.entries))

    requests = [
        "where is my shipment OD77, when will it be delivered",
        "has my refund for OD12 been credited",
        "what is the weather in Shimla",
    ]
    for request in requests:
        print(f"{request!r} -> {router.shortlist(request) or 'no tool, answer directly or ask'}")

    print(await router.call("logistics__track_shipment", {"order_id": "OD77"}))


asyncio.run(main())
```

```text
tools in catalogue: 5
'where is my shipment OD77, when will it be delivered' -> ['logistics__track_shipment']
'has my refund for OD12 been credited' -> ['payments__refund_status']
'what is the weather in Shimla' -> no tool, answer directly or ask
OD77: out for delivery in Lucknow
```

### 7.2 Code explanation

- load calls list_tools on every server and stores the qualified name and server and original name and description for each tool.
- The index text is the tool name with underscores turned into spaces plus the description so words like refund and shipment in the name also count.
- shortlist ranks all tools and keeps at most k that score at least min_score. Two good tools are better than five weak ones.
- An empty shortlist is the fallback. The model gets no tools and either answers or asks a clarifying question.
- call looks up the owning server from the qualified name and calls the original tool name on it.
- The stopword list keeps common words like is and my from creating false matches as in the RAG lesson.

### 7.3 Best coding practices

- Always namespace tool names when more than one server is connected.
- Write specific tool descriptions with the words users actually use.
- Tune k and the minimum score on a set of real requests with a known correct tool.
- Never use eval or similar shortcuts inside tools that receive model generated text.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK for listing tools and calling them on each server.
- rank-bm25 for keyword tool retrieval as in this lesson.
- sentence-transformers or an embeddings API for semantic tool retrieval.
- FAISS or Chroma when the catalogue grows to hundreds of tools.

### 8.2 Frameworks

The langchain-mcp-adapters package has a multi server client that loads tools from several MCP servers into one list for LangChain and LangGraph agents. LangGraph also documents a pattern for selecting a subset of tools per request with a retrieval step. These frameworks are covered later in the course.

### 8.3 Tools

MCP Inspector shows each server's tool names and descriptions so you can spot vague descriptions and name clashes. Tracing tools show which tools were offered and which one the model picked for every request.

### 8.4 When to use each

| Catalogue size and need | Routing approach |
|---|---|
| Under about ten tools | Pass all tools and let the model choose |
| Tens of tools with distinct names | Keyword retrieval shortlist |
| Hundreds of tools or varied wording | Embedding retrieval shortlist |
| Strict business rules such as tenant or region | Rule based filter before the shortlist |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fewer tool definitions per request means fewer tokens and lower latency.
- The model chooses among a few relevant tools which improves accuracy.
- New servers can be added without changing the agent prompt.

### 9.2 Drawbacks

- If the router leaves out the needed tool the model cannot call it at all.
- Routing adds an extra step and a component to maintain.
- Retrieval quality depends on good tool descriptions that servers do not always provide.

### 9.3 Trade-offs

A larger k reduces the chance of missing the right tool but costs tokens and may confuse the model. A higher threshold avoids useless tools but sends some answerable requests to the no tool path. Measure both on real traffic.

### 9.4 Common mistakes

- Connecting many servers and passing every tool to the model on every request.
- Letting two tools share a name across servers.
- Forcing the closest tool when nothing really matches.

---

## 10. Best Practices

### 10.1 Industry standards

Keep the tool set per request small. Namespace tools from different servers. Refresh the catalogue when servers announce changes. Treat tool descriptions as part of the product and review them.

### 10.2 Optimization techniques

Combine a cheap rule filter with retrieval. Always include a few core tools that are used in most chats. Add tools the model used earlier in the same conversation to the shortlist.

### 10.3 Performance recommendations

Build the index once and keep it in memory. Precompute tool embeddings. Keep client sessions to each server open so dispatch does not pay connection set up each time.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's API offers a tool search tool so the model can search a large tool library and load only the definitions it needs.

### 11.2 OpenAI

OpenAI's function calling guide recommends keeping the number of functions offered at once small for better accuracy. Its Responses API can connect to remote MCP servers with an allowed tools list to limit which tools are imported.

### 11.3 Microsoft

VS Code's agent mode lets users enable and disable MCP servers and tools and group them into tool sets because a request can carry only a limited number of tools.

### 11.4 Research

ToolLLM trained an API retriever to pick tools from over 16,000 real APIs. Gorilla studied retrieval aware tool calling. RAG-MCP applied retrieval to MCP tool selection to reduce prompt size.

### 11.5 LangChain

LangChain's MCP adapters load tools from several servers into one agent and its documentation shows how to select relevant tools per request.

### 11.6 Cloudflare

Cloudflare hosts many remote MCP servers and its Agents SDK lets an agent connect to several of them. That makes per request tool selection a practical concern for its users.

### 11.7 Production architecture

A typical production router keeps a namespaced catalogue refreshed by list changed notifications and an embedding index over tool descriptions. It applies tenant and region rules and a relevance shortlist with a threshold. It dispatches calls over pooled client sessions and logs what was offered and what was chosen.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Grow the router to at least 15 tools across four servers and measure how often the correct tool is in the shortlist.

### 12.2 Step-by-step implementation

1. Add a fourth server with tools for coupons and wallet balance and loyalty points.
2. Write 20 test requests in everyday language with the expected tool for each.
3. Measure hit rate: the share of requests whose expected tool appears in the shortlist for k equal to 1 and 2 and 3.
4. Replace BM25 with sentence-transformers embeddings and compare hit rates for paraphrased requests such as money not received.
5. Add a rule that hides payments tools for requests coming from a guest user.

### 12.3 Production-ready approach

Use embeddings with a threshold tuned on real traffic. Refresh the catalogue on notifications/tools/list_changed. Keep the test set in CI so a renamed or reworded tool that breaks routing is caught before deploy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a stale catalogue after a server renames a tool. The model calls a name the server no longer has. Another is dispatching the namespaced name such as logistics__track_shipment to the server instead of the original name.

### 13.2 Debugging techniques

For a wrong tool call first check whether the right tool was in the shortlist. If it was not the router failed. If it was the model chose badly and the tool descriptions need work.

### 13.3 Monitoring

Track shortlist size and the rate of empty shortlists and how often the model calls none of the offered tools. A rise in empty shortlists can mean users are asking for things no server supports yet.

### 13.4 Logging

Log the request and the shortlisted tool names with scores and the tool the model chose for each turn.

### 13.5 Security

Apply permission rules before relevance so a user never sees tools they may not use. Do not trust tool descriptions from unknown servers because a malicious server can write descriptions designed to win routing or inject instructions. This attack is known as tool poisoning.

### 13.6 Cost optimization

A small shortlist directly cuts input tokens on every model call. Long stable tool definitions also benefit from prompt caching when the same shortlist repeats.

---

## 14. Summary

### 14.1 Key takeaways

- Dynamic tool routing chooses which tools the model sees for each request and which server runs the call.
- Namespace tools across servers and shortlist them with retrieval over names and descriptions.
- Use a threshold and an empty shortlist as the fallback when nothing fits.

### 14.2 Important points to remember

- Missing the right tool is worse than offering one extra so measure hit rate.
- Refresh the catalogue when servers announce tool changes.
- The next lesson covers long running agents that work on tasks for minutes or hours.

### 14.3 Quick revision

Build a namespaced catalogue from all servers. Index tool names and descriptions. Shortlist the top few above a threshold for each request. Dispatch the chosen call to the owning server. The next lesson covers long running agents.

