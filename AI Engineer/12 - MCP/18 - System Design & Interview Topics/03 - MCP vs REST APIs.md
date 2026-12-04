# MCP vs REST APIs

*AI Engineer › MCP › System Design & Interview Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-vs-rest-apis

The previous lesson designed an agent that orchestrates several MCP servers at once. A natural question follows from that design: why use MCP servers at all instead of just calling REST APIs directly. This lesson answers that by comparing the two models side by side.

![An AI model calling a discovered tool through an MCP server on one side and a developer calling a hardcoded REST endpoint on the other](../images/mcp-vs-rest-apis/1785840152156-608261874.png)

*The same backend system can be reached either way but the path to it looks very different.*

---

## 1. Introduction

### 1.1 What is it?

MCP and REST APIs are two different ways to expose functionality over a network. REST exposes fixed endpoints that a developer integrates against at build time. MCP exposes tools resources and prompts that an AI client can discover and call at runtime.

### 1.2 Why does it exist?

This comparison exists because REST was designed for callers whose code is written in advance. A web or mobile app knows at build time which endpoint it will call. An AI agent decides which action to take while the conversation is running. MCP was designed to give AI models a standard self describing way to find and use tools at that moment.

### 1.3 Why should you learn it?

Interviewers ask this comparison to check whether you understand what MCP actually adds beyond just another API format. You first met it in the MCP vs APIs lesson in Module 1. Here it is revisited in full depth with the trade offs you need to know to decide when REST is enough and when MCP earns its extra layer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A team migrates an AI assistant from REST to MCP**
> 
> A team first wired an assistant to five REST APIs. Each one was integrated by hand with its own function definitions and prompt text describing its endpoints. Adding a sixth API meant new glue code in every assistant that used it. After moving those APIs behind MCP servers adding a new one means adding one server to the host config. The assistant then lists that server's tools and can use them without new code.

### 2.2 Business problem

> 💡 **Hardcoded integrations do not scale with agent count**
> 
> When ten internal assistants each hardcode their own REST integrations every API change means updating ten code bases and prompts. A shared MCP server layer means the integration changes once. Every assistant gets the updated tool list the next time it lists tools.

### 2.3 Why this concept is needed

> 💡 **Standardization matters once agents multiply**
> 
> REST gave web and mobile clients a common style for talking to backends. MCP does the same job for AI clients. It gives them one consistent way to discover and call tools whatever backend sits behind them, and it works the same across hosts like Claude Desktop, ChatGPT, Cursor and VS Code.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | MCP | REST |
|---|---|---|
| Unit of exposure | Tools resources prompts | Endpoints |
| Discovery | Built into the protocol. The client calls tools/list at runtime | Optional. An OpenAPI spec can describe endpoints but many APIs only have human docs |
| Caller | An AI model choosing among discovered tools | A developer writing fixed integration code |
| Schema | JSON Schema for each tool's input plus a description written for the model | OpenAPI schemas when published. Written for developers and code generators |
| Message format | JSON-RPC 2.0 over stdio or Streamable HTTP | HTTP verbs paths status codes and bodies |
| State | Can keep a session across calls. Servers can also run stateless | Stateless per request by design |
| Extras for AI | Resources prompts progress updates and server to client requests such as elicitation | None built in |

### 3.2 Fundamental principles

REST is built around resources and HTTP verbs and is designed for code that a developer writes in advance. MCP is built around discoverable capabilities designed for a model that decides which one to use without a human writing that decision into code. The two are not rivals at the network level. Most MCP servers are thin adapters that call REST APIs underneath.

### 3.3 Important components

- REST: endpoints HTTP verbs request and response bodies status codes and optional OpenAPI documentation
- MCP: tools resources prompts, a client that can list all of them at runtime and JSON-RPC messages over stdio or Streamable HTTP

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Comparing the two call paths**
> 
> - REST: a developer reads documentation and hardcodes an endpoint path verb and payload shape
> - REST: the client sends a request to that fixed endpoint and parses a fixed response shape
> - MCP: a client connects to a server and asks it to list its tools resources and prompts
> - MCP: the model reads the returned schemas and decides which tool fits the current request
> - MCP: the client calls the chosen tool with arguments that match its schema

### 4.2 Internal processing

Internally both turn into a network call and a response. The difference is what happens before that call. REST skips discovery because the integration was decided at build time. An MCP client first learns what the server supports and then calls tools/list to read every tool's name description and input schema. Newer protocol versions make this first step lighter and let servers run without keeping session state.

### 4.3 Data flow

![An MCP client listing a server tools resources and prompts at runtime next to a REST client reading documentation and hardcoding paths ahead of time](../images/mcp-vs-rest-apis/1785840154985-570640239.png)

*Discovery happening inside the protocol versus outside it is the single biggest structural difference.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![An MCP tool schema being read by a model at runtime next to a REST endpoint contract wired in by a developer at build time](../images/mcp-vs-rest-apis/1785840156905-987089390.png)

### 5.2 Component interaction

In a REST system the client code and the API are coupled at the point where a developer writes the integration. If a new endpoint appears nothing uses it until someone writes code. In an MCP system the client and server are coupled only through the tool schemas the server publishes. A new tool or a changed description reaches the model the next time the client lists tools with no client code change. A changed input schema can still break a caller so tools need versioning too.

### 5.3 Scalability considerations

REST APIs scale using well understood tools: load balancers caching layers and API gateways. MCP servers over Streamable HTTP scale the same way since they are still HTTP services. The extra cost comes from session state. A stateful MCP server needs sticky routing or a shared session store. Running the server in stateless mode removes that and makes it scale like a plain REST service.

### 5.4 Where it fits in production

![A decision tree: building for an AI agent that needs runtime discovery points toward MCP building a web or mobile app or a fixed integration points toward REST](../images/mcp-vs-rest-apis/1785840158517-836789694.png)

*Use MCP when an AI agent must find and choose actions at runtime. Use REST for web apps mobile apps and fixed service to service calls.*

---

## 6. Examples

### 6.1 Beginner example

A REST client calls GET /weather?city=mumbai because a developer wrote that URL into the code. An MCP client lists the server's tools, sees get_weather with the description Get the current weather for an Indian city, and the model chooses to call it. Both return the same weather data.

### 6.2 Intermediate example

A REST integration that needs three separate endpoints for search create and update each hardcoded versus an MCP server exposing the same three as tools the model can pick between based on the conversation.

### 6.3 Real-world production example

> 💡 **Wrapping an existing REST API with MCP**
> 
> Many production MCP servers do not replace REST. They wrap it. The GitHub MCP server from the Real World MCP Use Cases module is a layer over GitHub's existing REST and GraphQL APIs. It adds discovery, tool descriptions written for a model and typed schemas on top of endpoints that already exist.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same weather lookup exposed both ways from one shared function. FastAPI serves the REST endpoint and the MCP Python SDK 2.x MCPServer serves the MCP tool. FastAPI's TestClient and the SDK's in process Client let you run both without starting a real server.

```python
import asyncio

from fastapi import FastAPI
from fastapi.testclient import TestClient
from mcp import Client
from mcp.server.mcpserver import MCPServer

WEATHER = {"mumbai": "31C and humid", "delhi": "24C and hazy"}


def lookup_weather(city: str) -> str:
    return WEATHER.get(city.lower(), "unknown city")


api = FastAPI()


@api.get("/weather")
def rest_weather(city: str) -> dict[str, str]:
    return {"result": lookup_weather(city)}


mcp_server = MCPServer("weather")


@mcp_server.tool()
def get_weather(city: str) -> str:
    """Get the current weather for an Indian city such as Mumbai or Delhi."""
    return lookup_weather(city)


async def main():
    rest = TestClient(api)
    print("REST:", rest.get("/weather", params={"city": "Mumbai"}).json())
    print("OpenAPI paths:", list(api.openapi()["paths"]))

    async with Client(mcp_server) as client:
        tools = (await client.list_tools()).tools
        print("MCP tools:", [(t.name, t.description) for t in tools])
        print("MCP schema:", tools[0].input_schema["properties"])
        result = await client.call_tool("get_weather", {"city": "Mumbai"})
        print("MCP:", result.content[0].text)


asyncio.run(main())

```

Running the file prints this output.

```text
REST: {'result': '31C and humid'}
OpenAPI paths: ['/weather']
MCP tools: [('get_weather', 'Get the current weather for an Indian city such as Mumbai or Delhi.')]
MCP schema: {'city': {'title': 'City', 'type': 'string'}}
MCP: 31C and humid
```

### 7.2 Code explanation

Both paths call the same lookup_weather function so the business logic lives in one place. The REST caller has to know the /weather path and the city query parameter in advance. FastAPI can publish an OpenAPI spec listing that path but a client must choose to fetch and interpret it. The MCP tool publishes its name, a description written for the model and a JSON schema for city through list_tools. That is the discovery step every MCP client performs and the reason a model can use the tool without custom glue code.

### 7.3 Best coding practices

- When wrapping a REST API with MCP keep the tool schema honest about what the underlying endpoint actually accepts
- Do not duplicate business logic between the REST route and the MCP tool call the same underlying function from both
- Version REST paths and MCP tool schemas the same way both are contracts other code depends on

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI Flask and Express for REST APIs
- MCP Python SDK and TypeScript SDK for MCP servers
- FastMCP and the awslabs OpenAPI MCP server which can turn an existing OpenAPI spec into MCP tools

### 8.2 Frameworks

- OpenAPI for describing REST contracts in a machine readable way
- The MCP specification as the equivalent contract for AI tool calls including tools resources and prompts

### 8.3 Tools

- Postman and curl for testing REST endpoints
- MCP Inspector for testing MCP tools resources and prompts

### 8.4 When to use each

Use plain REST when the caller is a known piece of code that will not change like a web frontend calling its own backend. Use MCP when the caller is an AI model that needs to discover and choose capabilities without a human hardcoding that decision.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- MCP gives AI clients runtime discovery built into the protocol
- REST is simpler and has a much larger existing ecosystem of tooling
- MCP standardizes the tool calling contract so one server works in many AI hosts

### 9.2 Drawbacks

- MCP adds a protocol layer and possibly session state that a plain REST call does not need
- REST has no runtime discovery built in and an OpenAPI spec is optional and often written for developers rather than models
- Wrapping every REST API in MCP would be unnecessary overhead for non agent clients

### 9.3 Trade-offs

- Discovery flexibility versus the simplicity of a fixed well-documented endpoint
- Session state versus the predictability of stateless requests
- One more layer to operate versus one less integration to hardcode per agent

### 9.4 Common mistakes

- Assuming MCP replaces REST everywhere instead of layering on top of it where it helps
- Auto generating one MCP tool per REST endpoint so the model faces dozens of low level tools with developer style descriptions
- Choosing REST for an agent facing tool just out of familiarity and then writing custom glue for every AI host

---

## 10. Best Practices

### 10.1 Industry standards

- Keep REST APIs as the source of truth for web and mobile clients
- Wrap REST APIs with MCP specifically for AI-facing use cases
- Keep both contracts versioned and documented the same way

### 10.2 Optimization techniques

- Cache the tool list on the MCP client and refresh it when the server reports that its tools changed
- Reuse the same backend logic behind both a REST route and an MCP tool to avoid drift
- Design a few task level MCP tools rather than mirroring every REST endpoint one to one

### 10.3 Performance recommendations

- Keep MCP tool handlers as thin wrappers over already-fast REST logic
- Avoid chaining unnecessary MCP hops when a direct REST call would do for a non-agent caller

---

## 11. Real Company Usage

### 11.1 Google

Google's Agent Development Kit can build tools straight from an OpenAPI spec and can also load tools from MCP servers. This shows both paths side by side in one framework.

### 11.2 OpenAI

OpenAI's API supports plain function calling where your code runs the function and also remote MCP servers where the platform lists and calls the server's tools for you. Its docs present MCP as the way to reuse one tool server across many apps.

### 11.3 GitHub

GitHub's official MCP server is a layer over the GitHub REST and GraphQL APIs. Web and CLI clients keep calling the APIs directly while AI hosts use the MCP server.

### 11.4 Stripe

Stripe keeps its REST API as the main contract and also offers an MCP server so AI agents can create customers or payment links through tools built on that same API.

### 11.5 Amazon

AWS services are REST first by design. AWS Labs publishes MCP servers that wrap specific services and an OpenAPI MCP server that turns any OpenAPI spec into MCP tools without changing the underlying API.

### 11.6 Microsoft

Azure API Management can expose existing REST APIs that it already manages as remote MCP servers. Teams keep one REST backend and add an AI facing MCP endpoint in front of it.

### 11.7 Production architecture

A common production shape keeps REST APIs as the stable backend contract with one or more MCP servers acting as a thin discovery and tool-calling layer in front of them for AI clients specifically while non-AI clients keep calling REST directly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take an existing small REST API for example the weather example above and wrap it with an MCP server that exposes the same functionality as a discoverable tool.

### 12.2 Step-by-step implementation

1. Start with a working REST endpoint and confirm it responds correctly with curl
2. Write an MCP server that calls the same underlying function the REST route uses
3. Define a tool schema that matches the REST endpoint parameters
4. Connect an MCP client and confirm it can discover and call the new tool
5. Compare the two call paths side by side and note what discovery added

### 12.3 Production-ready approach

In production keep the REST API as the single source of truth for the business logic and treat the MCP server as a thin adapter. That way a REST bug fix automatically applies to both the REST clients and the AI clients calling through MCP.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- An MCP tool schema drifting out of sync with the REST endpoint it wraps
- A stateful MCP server behind a load balancer without sticky routing so requests land on an instance that does not know the session
- A client caching the tool list forever and never seeing new or changed tools

### 13.2 Debugging techniques

- Test the underlying REST logic directly first to rule out a shared bug
- Use the MCP Inspector to confirm the tool schema matches what the REST endpoint actually accepts
- Compare a REST response and an MCP tool response for the same input side by side

### 13.3 Monitoring

Track REST and MCP call volume separately even when they hit the same backend logic so a spike in one path is not masked by an average across both.

### 13.4 Logging

Log which path REST or MCP served each request useful for understanding how much traffic is coming from AI agents versus traditional clients.

### 13.5 Security

Apply the same authentication and authorization requirements to both paths. An MCP wrapper should never be a way to bypass permission checks the REST API already enforces.

### 13.6 Cost optimization

Avoid standing up a full MCP server for every tiny REST endpoint. Group related REST endpoints behind one MCP server to reduce operational overhead.

---

## 14. Summary

### 14.1 Key takeaways

- REST is a fixed contract integrated by developers. MCP adds runtime discovery and model facing descriptions for AI clients
- OpenAPI can describe REST APIs but discovery is optional. In MCP it is part of the protocol
- MCP often wraps existing REST APIs rather than replacing them
- Choose MCP when the caller is an AI model that needs to discover and pick tools on its own

### 14.2 Important points to remember

- REST remains the right choice for stable human-integrated clients
- Keep the underlying logic shared between REST and MCP to avoid drift
- The next lesson MCP vs Plugins compares MCP against proprietary plugin systems instead of REST

### 14.3 Quick revision

- REST: fixed endpoints build-time integration
- MCP: discoverable tools runtime selection by the model
- Up next: MCP vs Plugins

![A stadium node for this lesson pointing to a circle node for the next lesson](../images/mcp-vs-rest-apis/1785840160185-905903435.png)

