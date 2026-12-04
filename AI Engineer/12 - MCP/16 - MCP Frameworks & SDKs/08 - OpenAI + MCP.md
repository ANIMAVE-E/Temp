# OpenAI MCP

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/openai-mcp

The previous lesson langgraph-mcp showed MCP tools attached to individual nodes inside a LangGraph graph still relying on the langchain-mcp-adapters conversion layer. This lesson covers openai-mcp how OpenAI built MCP support directly into its own Responses API and into ChatGPT so a developer can point at an MCP server without writing any adapter code at all.

![A developer application calling the Responses API that uses a built in mcp tool type to reach a remote MCP server directly](../images/openai-mcp/1785840046932-482418185.png)

*This is the core idea of OpenAI MCP support: the mcp tool type lets the API call a server directly with no separate adapter library involved.*

---

## 1. Introduction

### 1.1 What is it?

OpenAI MCP support means the Responses API accepts a tool of type mcp. The tool entry points at a remote MCP server URL (or at one of OpenAI’s ready made connectors) and the model can list and call that server’s tools during a single API request. OpenAI’s servers make the connection so the MCP server must be reachable over the internet through streamable HTTP or SSE. For local stdio servers OpenAI offers the Agents SDK which runs the MCP client inside your own process.

### 1.2 Why does it exist?

Earlier lessons showed frameworks like LangChain needing a separate adapter package to bridge MCP tools into their own tool format. OpenAI instead built MCP support straight into its API removing that separate translation step for developers using the Responses API.

### 1.3 Why should you learn it?

Many production applications call OpenAI models directly rather than through a framework so knowing how MCP plugs in at that level matters even outside the LangChain and LangGraph patterns covered in the last two lessons.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a phone with a built in universal remote feature versus needing a separate remote control app installed for every device. Framework level adapters covered in the previous two lessons are like the separate app. OpenAI native MCP support is the built in feature working directly out of the box.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team calling the OpenAI API directly without LangChain or LangGraph still wants their model to reach an internal MCP server for company data. Without native support they would need to hand write the same kind of adapter logic covered in earlier lessons just for their own API calls.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without native MCP support in the API itself every team calling OpenAI models directly would need to build and maintain its own translation layer duplicating work that a framework adapter already solves for framework users.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Responses API | OpenAI’s API for generating model responses. It supports an mcp tool type among other built in tools |
| mcp tool type | A tool entry with server_label and server_url (or connector_id) that the API connects to on your behalf |
| allowed_tools | A list that limits which of the server’s tools are imported for the model |
| require_approval | Controls which calls need your approval. It is always never or a filter such as {"never": {"tool_names": [...]}}. Approval is required by default |
| mcp_list_tools and mcp_call | Output items showing the tools the API imported and each call the model made with its arguments and output |
| mcp_approval_request | An output item asking you to approve a call. You answer with an mcp_approval_response input item in a follow up request |
| Agents SDK | OpenAI’s open source agent framework. Its MCP classes connect to local stdio servers or HTTP servers from your own code |

### 3.2 Fundamental principles

When a request includes an mcp tool entry the API connects to that server lists its tools (an mcp_list_tools item) and lets the model call them mid request. You write no client code but you do stay in control of two things: which tools are imported (allowed_tools) and which calls may run without your approval (require_approval).

### 3.3 Important components

- The mcp tool entry in a Responses API request with the server URL label optional description and optional headers for authentication.
- allowed_tools restricting which of the server’s tools the model can see.
- require_approval and the approval loop deciding which calls run automatically and which wait for a yes from your code or a person.
- ChatGPT’s custom connectors which bring the same MCP capability to people using the ChatGPT app.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Add an mcp tool entry to a Responses API request with the server URL allowed_tools and require_approval.
> - The API connects to the server and imports the allowed tools (an mcp_list_tools output item).
> - The model calls a tool. If that tool needs approval the response ends with an mcp_approval_request instead of an answer.
> - Your code sends an mcp_approval_response with previous_response_id and the API runs the call.
> - The tool result (an mcp_call item) is folded into the model’s reasoning and the final text is returned.

### 4.2 Internal processing

The Responses API runtime manages the MCP connection itself. On a follow up request that passes previous_response_id it reuses the tool list it already imported instead of listing tools again. Each call shows up in response.output as an mcp_call item with the arguments the model sent and the output the server returned which makes auditing straightforward.

![A model deciding to call a tool the Responses API runtime reaching an MCP server and the model continuing to reason with the result](../images/openai-mcp/1785840049101-402672082.png)

*This entire round trip happens inside one API call unlike the separate client session objects covered in earlier framework based lessons.*

### 4.3 Data flow

A user message enters the Responses API the model decides whether it needs external data and if so the API reaches out to the configured MCP server before producing the final response.

![A user message reaching the Responses API that calls an MCP server when external data is needed before returning a final response](../images/openai-mcp/1785840050932-328008450.png)

*Tool calling with MCP covered in an earlier module applies here too just handled by the API instead of by a separate client library.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A single application can list several mcp tool entries in one Responses API request each pointing at a different server letting the model choose which one fits the current question.

![An OpenAI app configuring mcp tool entries for a docs server a support server and a billing server](../images/openai-mcp/1785840052470-500645245.png)

*Listing multiple MCP servers this way mirrors the multi-server patterns covered in the previous two lessons just configured directly in the API request.*

### 5.2 Component interaction

- The approved tools list acts like a safety boundary similar in spirit to scoping which servers a client can reach in the multi-server architecture covered earlier in this course.
- A ChatGPT connector plays the same role for end users chatting directly with ChatGPT rather than calling the API.
- The next lesson moves from the API level down to a specific desktop application Claude Desktop and how it manages MCP servers locally.

### 5.3 Scalability considerations

Because the API manages the MCP connection adding another server to a request is one more tool entry with no client infrastructure to run. The server itself still has to scale since OpenAI’s servers call it for every request that uses it.

### 5.4 Where it fits in production

Production systems calling OpenAI directly often use this native mcp tool type for straightforward integrations and reach for a framework like LangChain covered earlier when they need more custom orchestration around the tool calls.

![A ChatGPT user connecting through a ChatGPT connector to a company MCP server](../images/openai-mcp/1785840054071-212168085.png)

*ChatGPT connectors bring the same MCP capability to end users chatting directly inside the ChatGPT product.*

---

## 6. Examples

### 6.1 Beginner example

A beginner setup uses one public server. DeepWiki answers questions about public GitHub repositories and needs no key. require_approval is set to never because the server is read only.

```python
from openai import OpenAI

client = OpenAI()

response = client.responses.create(
    model="gpt-5-mini",
    tools=[
        {
            "type": "mcp",
            "server_label": "deepwiki",
            "server_url": "https://mcp.deepwiki.com/mcp",
            "require_approval": "never",
        }
    ],
    input="Which transports does the modelcontextprotocol/python-sdk repository support?",
)
print(response.output_text)

```

### 6.2 Intermediate example

An intermediate setup adds two mcp tool entries with separate approved tools lists letting the model pick between two internal servers depending on the request.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company support product might connect a ChatGPT enterprise workspace to an internal MCP server exposing order status and account lookup tools letting support staff ask natural language questions without leaving the chat interface.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a fuller example. search_docs runs without approval. open_ticket can change data so the script asks a person before it runs. The loop keeps answering approval requests until the model returns a final answer.

```python
import os

from openai import OpenAI

client = OpenAI()

DOCS_SERVER = {
    "type": "mcp",
    "server_label": "handbook",
    "server_description": "Search and update the engineering handbook.",
    "server_url": os.environ.get("HANDBOOK_MCP_URL", "https://handbook.example.com/mcp"),
    "headers": {"Authorization": f"Bearer {os.environ.get('HANDBOOK_TOKEN', '')}"},
    "allowed_tools": ["search_docs", "open_ticket"],
    "require_approval": {"never": {"tool_names": ["search_docs"]}},
}

def ask(question: str) -> str:
    response = client.responses.create(model="gpt-5-mini", input=question, tools=[DOCS_SERVER])
    while True:
        approvals = []
        for item in response.output:
            if item.type == "mcp_list_tools":
                print("tools seen:", [tool.name for tool in item.tools])
            elif item.type == "mcp_call":
                print("called:", item.name, item.arguments)
            elif item.type == "mcp_approval_request":
                answer = input(f"Allow {item.name} with {item.arguments}? [y/N] ")
                approved = answer.strip().lower() == "y"
                approvals.append(
                    {"type": "mcp_approval_response", "approval_request_id": item.id, "approve": approved}
                )
        if not approvals:
            return response.output_text
        response = client.responses.create(
            model="gpt-5-mini",
            previous_response_id=response.id,
            input=approvals,
            tools=[DOCS_SERVER],
        )


if __name__ == "__main__":
    print(ask("How do we rotate the payments API key? Raise a ticket if the handbook has no answer."))

```

A typical run when the handbook has no answer and the person types n looks like this (the final wording comes from the model):

```text
tools seen: ['search_docs', 'open_ticket']
called: search_docs {"query":"rotate payments API key"}
Allow open_ticket with {"title":"Document payments key rotation"}? [y/N] n
The handbook has no page on this. I did not raise a ticket because that action was not approved.
```

### 7.2 Code explanation

- DOCS_SERVER is one mcp tool entry. headers carries the bearer token the server expects and server_description helps the model decide when to use it.
- allowed_tools imports only search_docs and open_ticket even if the server has more tools.
- require_approval {"never": {"tool_names": ["search_docs"]}} lets searches run automatically. Every other tool still needs approval.
- The loop reads response.output. mcp_list_tools and mcp_call items are printed for auditing and each mcp_approval_request becomes an mcp_approval_response after asking a person.
- The follow up request passes previous_response_id so the API continues the same conversation and reuses the imported tool list.
- response.output_text is returned once no approval is pending.

### 7.3 Best coding practices

- Always set allowed_tools rather than importing every tool a server happens to expose.
- Set require_approval to never only for read only tools and keep approval on for anything that changes data.
- Log every mcp_call item so you can audit what was sent to each server.
- Store server URLs and tokens in configuration or environment variables never in request code.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official OpenAI Python and TypeScript SDKs which pass the mcp tool type straight through to the Responses API.
- openai-agents the OpenAI Agents SDK which connects to local stdio servers and HTTP servers from your own process.
- The MCP Python and TypeScript SDKs for building the server side that the mcp tool connects to.

### 8.2 Frameworks

LangChain and LangGraph covered in the previous two lessons can be used alongside native OpenAI MCP support or a team can skip them entirely and call the Responses API directly.

### 8.3 Tools

The OpenAI dashboard playground lets you experiment with an mcp tool entry against a real server before wiring it into application code.

### 8.4 When to use each

Use native mcp tool entries for straightforward direct API integrations and use a framework adapter when the application already relies on LangChain or LangGraph for orchestration.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No separate adapter package is required since the Responses API talks to the MCP server directly.
- ChatGPT connectors extend the same capability to end users who are not writing any code at all.

### 9.2 Drawbacks

- The server must be reachable from OpenAI’s infrastructure so a server on localhost or a private network needs a public endpoint a tunnel or the Agents SDK instead.
- This native support is specific to the OpenAI API and does not transfer to other model providers.
- Less fine grained control over the tool calling loop than building it yourself with a framework.

### 9.3 Trade-offs

Native mcp support trades some flexibility for simplicity handling the connection and call loop for you instead of exposing every step the way a framework adapter does.

### 9.4 Common mistakes

- Leaving out require_approval and then wondering why output_text is empty. The response is waiting for an approval.
- Pointing server_url at http://localhost which OpenAI’s servers cannot reach.
- Leaving allowed_tools open ended so the model sees more server tools than the task needs.
- Assuming this mcp tool type behaves identically across every model provider when it is specific to OpenAI.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice scopes every mcp tool entry down to the smallest allowed_tools list that the task actually needs.

### 10.2 Optimization techniques

Group related tools under one server rather than configuring many small servers. Pass previous_response_id on follow up turns so the API does not list the server’s tools again.

### 10.3 Performance recommendations

Keep MCP servers connected through this native path fast and reliable since a slow server directly adds latency to the whole API response.

---

## 11. Real Company Usage

### 11.1 OpenAI Responses API

OpenAI built the mcp tool type into the Responses API in 2025 together with the approval flow and connectors for services such as Google Drive and Dropbox.

### 11.2 ChatGPT

ChatGPT lets workspaces add custom MCP servers as connectors (shown as apps in newer versions) and OpenAI’s Apps SDK for building ChatGPT apps is itself built on MCP.

### 11.3 OpenAI Agents SDK

The open source Agents SDK can attach MCP servers to an agent over stdio or streamable HTTP. Teams use it when the server must stay on a private network.

### 11.4 Codex

OpenAI’s Codex coding agent can be configured with MCP servers so it can reach tools such as documentation search or issue trackers while working on code.

### 11.5 Public MCP servers

Companies such as GitHub and Stripe publish remote MCP servers. A Responses API request can use them with an mcp tool entry and an auth header.

### 11.6 Internal teams

Teams that call the OpenAI API directly commonly expose an internal MCP server behind their gateway and add it as one mcp tool entry scoped with allowed_tools and approvals.

### 11.7 Production architecture

A typical production setup calling the OpenAI API directly configures one or more mcp tool entries. Each has its own allowed_tools list approvals for write actions and an auth header pointing at a server behind the company’s gateway.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that calls the Responses API with an mcp tool entry pointing at a local MCP server exposing a currency conversion tool.

### 12.2 Step-by-step implementation

1. Expose your MCP server publicly or over a tunnel so the Responses API can reach its URL.
2. Add an mcp tool entry to a Responses API request naming the server and its allowed tools.
3. Ask a question that requires the model to call the currency conversion tool.
4. Print the final output_text and confirm the tool result was folded into the answer.

### 12.3 Production-ready approach

A production-ready version stores the server URL and allowed_tools list in configuration retries on transient connection failures and logs which tool the model chose to call.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a typo in a tool name inside allowed_tools silently preventing the model from ever calling that tool.

### 13.2 Debugging techniques

When a call seems to skip the MCP server entirely confirm the server URL is reachable from wherever the API request originates.

### 13.3 Monitoring

Track how often the model actually calls each configured MCP server since an unused server entry adds needless connection overhead to every request.

### 13.4 Logging

Log the server_label and tool name for every MCP call the model makes making usage easy to audit later.

### 13.5 Security

Only point an mcp tool entry at servers you trust. The model may pass parts of the conversation as tool arguments and text returned by a server can contain instructions that try to steer the model so keep approvals on for any tool that changes data.

### 13.6 Cost optimization

Keep allowed_tools lists narrow. Every imported tool definition adds input tokens to the request so fewer tools means lower cost and more focused tool choice.

---

## 14. Summary

### 14.1 Key takeaways

- The Responses API supports an mcp tool type that connects to remote MCP servers with no separate adapter.
- Calls need approval by default. require_approval and mcp_approval_response control that loop.
- allowed_tools scopes exactly which server tools the model can see and local stdio servers need the Agents SDK instead.

### 14.2 Important points to remember

- This native support is specific to the OpenAI ecosystem unlike the framework adapters covered in the previous two lessons.
- The API manages the MCP connection itself inside the lifetime of a single request.
- The next lesson claude-desktop-mcp covers configuring MCP servers locally inside the Claude Desktop application.

### 14.3 Quick revision

OpenAI MCP support lets the Responses API and ChatGPT connect directly to remote MCP servers using a built in mcp tool type with an approval step for sensitive calls. The next lesson covers claude-desktop-mcp moving from an API level integration to a desktop application that runs and manages MCP servers locally.

![This lesson on OpenAI MCP leading into the next lesson on Claude Desktop MCP](../images/openai-mcp/1785840055651-107354483.png)

*The next lesson moves from cloud API integration to configuring and running MCP servers locally on your own machine.*

