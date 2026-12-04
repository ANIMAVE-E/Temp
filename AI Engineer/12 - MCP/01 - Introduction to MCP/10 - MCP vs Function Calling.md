# MCP vs Function Calling

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-vs-function-calling

The previous lesson compared MCP against APIs. This lesson compares MCP against function calling. Function calling is a closely related model capability that MCP hosts build on rather than replace.

![Function calling as the LLM deciding to call something compared with MCP standardizing what gets called and how](../images/mcp-vs-function-calling/1785824438996-330806315.png)

*This diagram shows how MCP relates to and builds on function calling.*

---

## 1. Introduction

### 1.1 What is it?

Function calling is the LLM capability of deciding to call a function and producing structured arguments for it. MCP is a standard for what gets called how it is discovered and how it gets executed.

### 1.2 Why does it exist?

Function calling and MCP are often confused as competing approaches. In reality MCP hosts rely on function calling to let the model choose tools. Strictly speaking the MCP protocol is model agnostic: it connects an application to tool servers and says nothing about how the model decides.

### 1.3 Why should you learn it?

This relationship completes the picture built across Module 1. Once it is clear every later module makes more sense because you know exactly which part is the model's job and which part is MCP's job.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person deciding to make a phone call is like function calling the decision and the structured action of dialing a number. The phone network standard that lets that call reach any phone anywhere is like MCP the standard that lets that decision reach any properly connected tool.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team already using a provider's function calling feature might wonder if adopting MCP means throwing that work away. It does not. The host still uses the same function calling API. MCP only standardises what happens on the other side of that call.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Teams sometimes think they must choose between function calling and MCP. In practice they work together. Function calling is how the model asks for a tool. MCP is where that tool comes from and how it runs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Aspect | Function Calling | MCP |
|---|---|---|
| What it is | A model capability to choose a function and write its arguments | A protocol between an application and tool servers |
| Who executes the call | Your own application code | An MCP server external to your application |
| Discovery | Function list hardcoded in your prompt or request | Tools discovered dynamically from a connected server |
| Relationship | What hosts use to let the model pick MCP tools | Supplies the tools list and runs the chosen tool |
| Format | Different per provider (OpenAI tools or Anthropic tool use or Gemini function declarations) | One JSON-RPC format for every server |
| Talks to the model? | Yes. It is part of the model API | No. The MCP protocol never talks to the model |

### 3.2 Fundamental principles

With plain function calling the model decides to call a function. Your own application executes it and the result is sent back to the model. The model never runs code itself. It only writes the name and the arguments.

![An LLM deciding to call a function the application executing the function and the result sent back to the LLM](../images/mcp-vs-function-calling/1785800302500-73122718.png)

*This is exactly the core function calling capability that most modern LLMs already support and that MCP builds directly on top of.*

### 3.3 Important components

- Function calling. The model capability of choosing a tool and writing its arguments as JSON. It lives inside the model and the provider API.
- MCP. A protocol between the host application and tool servers for listing tools (tools/list) and running them (tools/call). It also covers resources and prompts which have nothing to do with function calling.
- The host. The application that joins the two. It turns MCP tools into the model's tools list and turns the model's tool call into an MCP request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The LLM uses its function calling capability to decide it needs to call a tool producing structured arguments.
> - Without MCP your own application code would execute that function directly.
> - With MCP the MCP client takes that same structured decision and sends it as a request to an external MCP server instead.
> - The MCP server executes the tool and the result flows back to the LLM just like plain function calling but through a standardized path.

### 4.2 Internal processing

With MCP the LLM still decides to call a tool using its function calling capability but the MCP client sends that request to an external MCP server that executes it.

![An LLM deciding to call a tool the MCP client sending a request to the server the server executing the tool and the result sent back to the LLM](../images/mcp-vs-function-calling/1785800303930-599631772.png)

*This is exactly how MCP uses function calling under the hood adding a standardized external execution layer instead of running the tool inside your own application.*

### 4.3 Data flow

Function calling is the LLM capability of deciding to call something while MCP is the standard for what gets called and how.

![Function calling as the LLM capability of deciding to call something and MCP as the standard for what gets called and how](../images/mcp-vs-function-calling/1785800305356-120921801.png)

*This layering is exactly the relationship this lesson clarifies: MCP does not replace function calling it standardizes what happens after the LLM decides to call something.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A plain function calling result comes from your own application code executing it while an MCP tool result comes from an external MCP server executing it.

![A function calling result coming from your own app code executing it compared with an MCP tool result coming from an external MCP server executing it](../images/mcp-vs-function-calling/1785800306787-461108439.png)

*This is exactly the practical difference in where execution happens even though the LLM's decision-making capability function calling works the same way in both cases.*

### 5.2 Component interaction

- This completes Module 1. It covered why MCP exists and what problems it solves. It covered the architecture and workflow and terminology and ecosystem. It also compared MCP with traditional tool calling and APIs and function calling.
- Module 2 MCP Fundamentals now covers the client and host and server and the core primitives in much greater technical depth.
- Module 7 MCP Tools revisits tool invocation and builds on this function calling relationship.

### 5.3 Scalability considerations

Hosts reuse the model's existing function calling. So any model that supports function calling can use MCP tools. Nothing changes in the model. The MCP client lives in the host application. It lists tools from servers and runs tools/call when the model picks one.

### 5.4 Where it fits in production

Production systems already using function calling can adopt MCP incrementally since the underlying LLM capability does not need to change.

---

## 6. Examples

### 6.1 Beginner example

This is what plain function calling looks like with an OpenAI style API. Your request lists the tools. The model replies with a tool call instead of text. Your app runs the function and sends the result back in a tool message. MCP does not change any of these messages. It only changes where the tools list comes from and who runs the function.

```text
# 1. Request: you send the tools list with the user message
"tools": [{"type": "function", "function": {
  "name": "get_weather",
  "description": "Get current weather for a city",
  "parameters": {"type": "object",
                 "properties": {"city": {"type": "string"}},
                 "required": ["city"]}}}]

# 2. Model reply: a tool call, not an answer
{"role": "assistant", "content": null, "tool_calls": [
  {"id": "call_001", "type": "function",
   "function": {"name": "get_weather", "arguments": "{\"city\": \"Shimla\"}"}}]}

# 3. Your app runs the function and sends the result back
{"role": "tool", "tool_call_id": "call_001", "content": "8 C and cloudy"}
```

### 6.2 Intermediate example

Every provider has its own function calling format. An MCP server has one format. The host translates MCP tools into whatever its model expects. This script converts one MCP tool into an OpenAI tools entry and an Anthropic tools entry. Notice that the MCP input schema is reused as is in both.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("rail")


@mcp.tool()
def pnr_status(pnr: str) -> str:
    """Check the booking status of a 10 digit railway PNR"""
    return f"PNR {pnr}: confirmed, coach B2 berth 34"


def for_openai(tool) -> dict:
    return {"type": "function", "function": {"name": tool.name, "description": tool.description, "parameters": tool.input_schema}}


def for_anthropic(tool) -> dict:
    return {"name": tool.name, "description": tool.description, "input_schema": tool.input_schema}


async def main():
    async with Client(mcp) as client:
        tool = (await client.list_tools()).tools[0]
    print("OpenAI tools entry:")
    print(json.dumps(for_openai(tool)))
    print("Anthropic tools entry:")
    print(json.dumps(for_anthropic(tool)))


asyncio.run(main())
```

Output:

```text
OpenAI tools entry:
{"type": "function", "function": {"name": "pnr_status", "description": "Check the booking status of a 10 digit railway PNR", "parameters": {"type": "object", "properties": {"pnr": {"title": "Pnr", "type": "string"}}, "required": ["pnr"], "title": "pnr_statusArguments"}}}
Anthropic tools entry:
{"name": "pnr_status", "description": "Check the booking status of a 10 digit railway PNR", "input_schema": {"type": "object", "properties": {"pnr": {"title": "Pnr", "type": "string"}}, "required": ["pnr"], "title": "pnr_statusArguments"}}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team already ships a chatbot that uses OpenAI function calling with ten hand written tools. They move the four tools that other apps also need into an MCP server. The chatbot now builds its tools list from two sources: six local functions and four MCP tools. The model sees one flat list and the team did not change any prompt.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable script that takes one tool call decision from a model and runs it two ways: plain function calling and through an MCP server. The model response is hard coded so no API key is needed.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

WEATHER = {"Pune": "29 C and sunny", "Shimla": "8 C and cloudy"}


def fetch_weather(city: str) -> str:
    return WEATHER.get(city, "no data")


mcp = MCPServer("weather")


@mcp.tool()
def get_weather(city: str) -> str:
    """Get current weather for a city"""
    return fetch_weather(city)


model_tool_call = {
    "id": "call_001",
    "type": "function",
    "function": {"name": "get_weather", "arguments": "{\"city\": \"Shimla\"}"},
}


def run_locally(name: str, arguments: dict) -> str:
    if name == "get_weather":
        return fetch_weather(arguments["city"])
    raise ValueError(f"unknown tool {name}")


async def run_via_mcp(client: Client, name: str, arguments: dict) -> str:
    result = await client.call_tool(name, arguments)
    return result.content[0].text


async def main():
    name = model_tool_call["function"]["name"]
    arguments = json.loads(model_tool_call["function"]["arguments"])

    local_result = run_locally(name, arguments)

    async with Client(mcp) as client:
        mcp_result = await run_via_mcp(client, name, arguments)

    print("Plain function calling:", local_result)
    print("Routed through MCP:   ", mcp_result)
    tool_message = {"role": "tool", "tool_call_id": model_tool_call["id"], "content": mcp_result}
    print("Sent back to the model:", tool_message)


asyncio.run(main())
```

Output:

```text
Plain function calling: 8 C and cloudy
Routed through MCP:    8 C and cloudy
Sent back to the model: {'role': 'tool', 'tool_call_id': 'call_001', 'content': '8 C and cloudy'}
```

### 7.2 Code explanation

- model_tool_call is the shape an OpenAI style model returns when it decides to call a tool. The arguments arrive as a JSON string so the app parses them first.
- run_locally is plain function calling. Your app holds the function and a name to function dispatcher.
- run_via_mcp sends the very same name and arguments as a tools/call request to the MCP server. The server finds and runs the function.
- Both paths return the same text. The app then sends it back to the model as a tool message with the matching tool_call_id. The model never knows which path ran the tool.
- Client(mcp) connects in memory for the demo. In a real host it would be a stdio or Streamable HTTP connection.

### 7.3 Best coding practices

- Keep the LLM-facing function calling interface consistent whether execution happens locally or through MCP.
- Migrate function calling based tools to MCP incrementally verifying each one behaves identically after the switch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Model provider SDKs such as OpenAI and Anthropic and Google GenAI. They send the tools list to the model and return its tool call.
- The official MCP SDKs which give you the client that lists tools from a server and runs tools/call. In Python SDK 2.x the high level client is the Client class.

### 8.2 Frameworks

LangChain and LangGraph (Module 16) support plain function calling through their own tool classes. The langchain-mcp-adapters package loads MCP tools and turns them into LangChain tools so the same agent can mix both.

### 8.3 Tools

MCP Inspector covered later in this course lets you test MCP-routed tool execution independent of any specific LLM.

### 8.4 When to use each

Use plain function calling for simple single-application tools and MCP once that same tool needs to be reused discovered dynamically or shared across applications.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- MCP adds reuse standardized discovery and consistent execution on top of function calling.
- Existing function calling knowledge transfers directly since MCP does not change how the LLM makes its calling decision.

### 9.2 Drawbacks

- MCP adds the overhead of an external server and client layer that plain function calling does not need.
- A simple single-use tool may not benefit enough from MCP to justify the added architecture.

### 9.3 Trade-offs

MCP trades the simplicity of directly executing a function call in your own code for the reuse and standardization benefits of external discoverable servers.

### 9.4 Common mistakes

- Believing MCP replaces function calling entirely when it actually depends on it.
- Adding MCP for a tool that will only ever be used by one single application adding unneeded complexity.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice increasingly uses MCP as the standard layer on top of function calling for any tool expected to be reused or shared.

### 10.2 Optimization techniques

Do not keep a hand written copy of the schema next to the MCP server. Generate the model's tools list from tools/list every time you connect so the two can never drift apart.

### 10.3 Performance recommendations

Account for the added network hop when a function calling decision routes through an MCP client to a remote server compared to local in-process execution.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI models expose function calling through the tools parameter of the Chat Completions and Responses APIs. The Responses API also has a remote MCP tool type and the Agents SDK can connect to MCP servers. Both paths end in the same tool call decision by the model.

### 11.2 Anthropic

Claude models do tool use through the tools parameter of the Messages API. Claude Desktop and Claude Code list tools from connected MCP servers and pass them to the model through this same tool use mechanism.

### 11.3 Google

Gemini models support function calling through function declarations. The Gemini CLI connects to MCP servers and turns their tools into function declarations for the model.

### 11.4 Microsoft

VS Code Copilot Chat in agent mode lists tools from configured MCP servers next to its built in tools. The chosen model then decides which one to call.

### 11.5 Open weight models

Open models such as Llama and Qwen and Mistral are trained for function calling. Local runners such as Ollama expose a tools parameter. So an MCP client in your own app can feed them MCP tools the same way.

### 11.6 Agent frameworks

LangChain (through the langchain-mcp-adapters package) and the OpenAI Agents SDK and Pydantic AI all convert MCP tools into the function calling format of whichever model you choose.

### 11.7 Production architecture

A typical production system uses the LLM's native function calling capability routed through an MCP client to standardized reusable MCP servers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build one tool using plain function calling then migrate it to route through an MCP server instead keeping the LLM-facing behavior identical.

### 12.2 Step-by-step implementation

1. Implement a simple tool using plain function calling executed directly in your application.
2. Build an equivalent MCP server exposing the same tool.
3. Switch your application to route the same LLM decision through an MCP client instead.
4. Confirm the LLM's behavior and final results stay identical after the migration.

### 12.3 Production-ready approach

A production-ready approach treats MCP as an execution and discovery layer added on top of function calling not a replacement for it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug after migrating to MCP is a schema mismatch. The app still sends an old hand written schema to the model while the server now expects different arguments. Always build the model's tools list from the server's tools/list response.

### 13.2 Debugging techniques

If a migrated tool behaves differently compare the original function calling schema against the new MCP tool schema for drift.

### 13.3 Monitoring

Track latency separately for local function execution versus MCP-routed execution since the added network hop affects response time.

### 13.4 Logging

Log both the LLM's function calling decision and the resulting MCP server execution making it easy to trace an issue to either layer.

### 13.5 Security

With plain function calling you wrote the tool so you know what it does. With MCP you may connect a server written by someone else. Tool descriptions from that server go straight into the model's context. A malicious server can hide instructions in them (often called tool poisoning). Only connect servers you trust and ask the user before running tools with side effects.

### 13.6 Cost optimization

Every tool schema you send to the model costs input tokens on every request. Connecting a server with fifty tools can add thousands of tokens per turn. Send only the tools the current task needs. This matters for plain function calling and for MCP alike.

---

## 14. Summary

### 14.1 Key takeaways

- Function calling is the model capability of choosing a function and producing structured arguments for it.
- MCP is a protocol between an application and a tool server. It defines how tools are listed and called and how results come back.
- In practice MCP does not replace function calling. Hosts use the model's function calling to let it pick MCP tools.
- The MCP protocol itself is model agnostic. It never talks to the model directly.

### 14.2 Important points to remember

- Any model that supports function calling can use MCP tools. The MCP client lives in the host application and the model itself needs no change.
- Migrate to MCP step by step when reuse or discovery or sharing across applications becomes valuable.
- This completes Module 1 Introduction to MCP. Module 2 MCP Fundamentals now covers the client and host and server and the core primitives in much greater depth.

### 14.3 Quick revision

Function calling is the LLM capability of deciding to call something and MCP is the standard layered on top of it defining what gets called how it is discovered and how it executes. This completes the introduction to MCP. The next module MCP Fundamentals covers the client host server and core primitives in much greater technical depth.

