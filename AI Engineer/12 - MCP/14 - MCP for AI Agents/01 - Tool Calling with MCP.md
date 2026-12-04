# Tool Calling with MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-calling-with-mcp

This module covers MCP for AI agents focusing on how agents actually use MCP in practice. The first topic is tool calling with MCP the mechanism by which an agent invokes an external capability exposed through an MCP server.

![An AI agent deciding to call a tool and an MCP tool then executing that request](../images/tool-calling-with-mcp/1785832333721-515478584.png)

*This is exactly what tool calling with MCP does: it lets an agent reach beyond its own reasoning and actually act in the world through a well-defined tool.*

---

## 1. Introduction

### 1.1 What is it?

Tool calling with MCP is the loop that connects a language model to tools on MCP servers. The MCP client lists the server's tools. The host turns each tool's name and description and input schema into the tool format of the model API it uses. The model replies with a tool call. The client sends that call to the server with tools/call and feeds the result back to the model. This repeats until the model gives a final answer.

### 1.2 Why does it exist?

A model can only produce text. It does not know today's exchange rate and it cannot place an order or read your database. Tool calling lets the model ask for an action in a structured form that your code runs. MCP adds a standard way to find and call those tools so the same agent loop works with any compliant server.

### 1.3 Why should you learn it?

Every later lesson in this module builds on this loop. Memory and RAG and planning and multi agent setups are all tool calls arranged in different ways. If you understand who decides and who executes and how errors travel back you can debug almost any MCP agent.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person who knows they need a document notarized does not try to do it themselves they call a notary a specialist with the right capability. Tool calling lets an agent do the same thing reaching for a specialized tool instead of trying to reason its way through everything alone.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An agent asked to check today's weather cannot know this from its own training data alone tool calling solves this by letting the agent call a weather tool and use its real current result.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Building an MCP server and building an MCP client covered in earlier modules describe the infrastructure tool calling is what an agent actually does with that infrastructure to get real work done.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool call | A request from the model to run a specific tool with specific arguments |
| Tool description | The text that tells the model what a tool does and when to use it |
| Input schema | The JSON Schema for a tool's arguments sent as inputSchema in tools/list |
| Tool result | The content and optional structured content returned by tools/call |
| isError | A flag on a tool result that marks a failure the model should see and can recover from |
| Agent loop | The cycle of model reply and tool call and tool result that repeats until a final answer |

### 3.2 Fundamental principles

The model decides and the client executes. The model never touches the server directly. It only sees tool definitions and results that the host chooses to show it. This split is what lets the host validate arguments and ask the user for approval and limit how many steps the loop may take.

![An agent hardcoding every function call compared with an agent discovering and calling MCP tools dynamically](../images/tool-calling-with-mcp/1785832335723-638908606.png)

*This comparison is exactly why MCP-based tool calling matters: it decouples an agent from any fixed set of capabilities letting it work with whatever tools a server exposes.*

### 3.3 Important components

- The tool call itself covered in this lesson as the structured request an agent sends.
- Tool descriptions covered here as what lets an agent decide which tool fits a task.
- Tool results covered here as what the agent actually uses after a tool finishes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent recognizes that a task needs an external capability it does not have on its own.
> - It selects the MCP tool best suited to that capability.
> - It calls the tool with the appropriate arguments.
> - It incorporates the tool's result into its ongoing response or plan.

### 4.2 Internal processing

The host sends the user message and the tool definitions to the model. If the model wants a tool its reply contains a tool call with a name and JSON arguments and the API marks the turn as a tool use stop. The client calls tools/call with those arguments. The result is added to the conversation as a tool result linked to the call id. The model is called again and may ask for another tool or answer.

![An agent seeing a task needing an external capability selecting the right tool and calling it to use the result](../images/tool-calling-with-mcp/1785832337430-552545986.png)

*This flow is exactly the standard tool calling pattern connecting an agent's reasoning to a real external action.*

### 4.3 Data flow

When several tools are available the model picks one from the descriptions and schemas alone. A description that says what the tool returns and when to use it and gives an example argument improves selection more than any prompt trick. Two tools with overlapping descriptions are the most common cause of wrong picks.

![Multiple tools available an agent reading each tool's description and picking the one that best matches the task](../images/tool-calling-with-mcp/1785832339201-614461506.png)

*This is exactly why clear tool descriptions matter covered back in the MCP Tools module: an agent can only select correctly if it understands what each tool actually does.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent goes through an MCP client to reach an MCP server whose tool executes and returns a result the agent then uses.

![An agent going through an MCP client to an MCP server whose tool executes and returns a result back to the agent](../images/tool-calling-with-mcp/1785832340830-995542876.png)

*This end-to-end view is exactly how tool calling fits within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers memory with MCP which gives an agent recall across a task or session.
- This builds on the MCP Tools module and the Building MCP Clients module and applies them to real agent behaviour.
- It connects to tool composition from the previous module since a composed tool is called exactly like a simple one.

### 5.3 Scalability considerations

Every tool definition is sent to the model on every turn so fifty tools can cost thousands of input tokens per call and make selection worse. Expose only the tools relevant to the current task. Some hosts search tools on demand or let the model write code against tools instead of loading every definition.

### 5.4 Where it fits in production

Production AI agents rely on tool calling for nearly every action beyond pure text generation from searching data to taking real-world actions.

---

## 6. Examples

### 6.1 Beginner example

An agent calls a multiply tool instead of guessing a product in its head. Here the client calls the tool directly to show the request and the exact result.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

server = MCPServer("math")


@server.tool()
def multiply(a: float, b: float) -> float:
    """Multiply two numbers exactly."""
    return a * b


async def main():
    async with Client(server) as client:
        result = await client.call_tool("multiply", {"a": 1234.5, "b": 18})
        print(result.structured_content["result"])


asyncio.run(main())
```

Output:

```text
22221.0
```

### 6.2 Intermediate example

An agent chooses between a help article search tool and an order status tool. What it sees is the description and schema below. The same MCP tool becomes an Anthropic tool with input_schema or an OpenAI Responses API function tool with parameters.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

server = MCPServer("shop")


@server.tool()
def search_help_articles(query: str) -> list[str]:
    """Search public help articles about returns and delivery and payments. Use for general how to questions."""
    return ["How to return an item"]


@server.tool()
def get_order_status(order_id: str) -> str:
    """Look up the live status of one order by its id such as OD123. Use when the user gives an order id."""
    return "shipped"


async def main():
    async with Client(server) as client:
        tools = (await client.list_tools()).tools
    anthropic_tools = [{"name": t.name, "description": t.description, "input_schema": t.input_schema} for t in tools]
    openai_tools = [{"type": "function", "name": t.name, "description": t.description, "parameters": t.input_schema} for t in tools]
    print(json.dumps(anthropic_tools[1], indent=1))
    print("openai keys:", list(openai_tools[1]))


asyncio.run(main())
```

Output:

```text
{
 "name": "get_order_status",
 "description": "Look up the live status of one order by its id such as OD123. Use when the user gives an order id.",
 "input_schema": {
  "type": "object",
  "properties": {
   "order_id": {
    "title": "Order Id",
    "type": "string"
   }
  },
  "required": [
   "order_id"
  ],
  "title": "get_order_statusArguments"
 }
}
openai keys: ['type', 'name', 'description', 'parameters']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant connects to a test runner MCP server. When the user asks whether the code works the model calls run_tests instead of guessing. A failing test comes back as a normal result with the failure text. The model reads it and edits the code and calls run_tests again. The host caps the loop at a fixed number of steps.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below runs the full agent loop with the MCP Python SDK 2.x. The server exposes an exchange rate tool and a safe calculator. ScriptedModel stands in for the LLM so the loop runs offline. It makes the kind of mistake real models make by passing US Dollar instead of USD. The ToolError travels back with is_error set and the model corrects itself on the next step.

```python
import ast
import asyncio
import json
import operator

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

server = MCPServer("finance-tools")
RATES = {"USD": 84.5, "EUR": 91.2}
OPS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv}


@server.tool()
def get_exchange_rate(currency: str) -> float:
    """Rupees for one unit of a currency. Use a 3 letter ISO code such as USD."""
    if currency not in RATES:
        raise ToolError(f"unknown currency '{currency}'. Use an ISO code such as USD or EUR")
    return RATES[currency]


@server.tool()
def calculate(expression: str) -> float:
    """Evaluate arithmetic with + - * / only. Example: 120 * 84.5"""
    def walk(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return node.value
        if isinstance(node, ast.BinOp) and type(node.op) in OPS:
            return OPS[type(node.op)](walk(node.left), walk(node.right))
        raise ToolError("only numbers and + - * / are allowed")
    return walk(ast.parse(expression, mode="eval").body)


def to_llm_tools(mcp_tools):
    return [{"name": t.name, "description": t.description, "input_schema": t.input_schema} for t in mcp_tools]


class ScriptedModel:
    """Stands in for an LLM so the loop runs offline. It returns tool calls the way a model would."""

    def __init__(self):
        self.plan = [
            {"tool": "get_exchange_rate", "args": {"currency": "US Dollar"}},
            {"tool": "get_exchange_rate", "args": {"currency": "USD"}},
            {"tool": "calculate", "args": {"expression": "120 * 84.5"}},
        ]

    def respond(self, messages, tools):
        assert {t["name"] for t in tools} == {"get_exchange_rate", "calculate"}
        if self.plan:
            return {"type": "tool_call", **self.plan.pop(0)}
        total = messages[-1]["content"]
        return {"type": "text", "text": f"120 US dollars is about Rs {float(total):,.0f}."}


async def run_agent(question, max_steps=6):
    model = ScriptedModel()
    messages = [{"role": "user", "content": question}]
    async with Client(server) as client:
        tools = to_llm_tools((await client.list_tools()).tools)
        for _ in range(max_steps):
            reply = model.respond(messages, tools)
            if reply["type"] == "text":
                return reply["text"]
            result = await client.call_tool(reply["tool"], reply["args"])
            text = result.content[0].text
            print(f"call {reply['tool']}({json.dumps(reply['args'])}) -> error={result.is_error} {text}")
            messages.append({"role": "assistant", "content": f"call {reply['tool']}"})
            messages.append({"role": "tool", "content": text, "is_error": result.is_error})
    return "stopped: too many steps"


if __name__ == "__main__":
    print(asyncio.run(run_agent("How much is 120 US dollars in rupees?")))
```

Output:

```text
call get_exchange_rate({"currency": "US Dollar"}) -> error=True Error executing tool get_exchange_rate: unknown currency 'US Dollar'. Use an ISO code such as USD or EUR
call get_exchange_rate({"currency": "USD"}) -> error=False 84.5
call calculate({"expression": "120 * 84.5"}) -> error=False 10140.0
120 US dollars is about Rs 10,140.
```

### 7.2 Code explanation

- get_exchange_rate raises ToolError with a message that tells the model how to fix its call. Good error text is part of good tool design.
- calculate walks the parsed expression and allows only numbers and four operators. The original version of this example used eval which is unsafe even with empty builtins.
- to_llm_tools converts MCP tool definitions into the Anthropic tool format. For the OpenAI Responses API rename input_schema to parameters and add type function.
- run_agent is the loop: ask the model and run any tool call through client.call_tool and append the result and repeat with a step limit.
- To use a real model replace ScriptedModel with an API call as shown below.

The same loop with the Anthropic Messages API looks like this. Save the program above as finance_agent.py so its server can be imported. This version needs an API key so it is shown without output.

```python
import asyncio

import anthropic

from mcp import Client

MODEL = "claude-sonnet-4-5"


async def run_agent(server, question, max_steps=8):
    llm = anthropic.AsyncAnthropic()
    messages = [{"role": "user", "content": question}]
    async with Client(server) as mcp_client:
        tools = [
            {"name": t.name, "description": t.description, "input_schema": t.input_schema}
            for t in (await mcp_client.list_tools()).tools
        ]
        for _ in range(max_steps):
            response = await llm.messages.create(model=MODEL, max_tokens=1024, tools=tools, messages=messages)
            messages.append({"role": "assistant", "content": response.content})
            if response.stop_reason != "tool_use":
                return "".join(block.text for block in response.content if block.type == "text")
            results = []
            for block in response.content:
                if block.type == "tool_use":
                    result = await mcp_client.call_tool(block.name, block.input)
                    results.append({
                        "type": "tool_result",
                        "tool_use_id": block.id,
                        "content": result.content[0].text if result.content else "",
                        "is_error": result.is_error,
                    })
            messages.append({"role": "user", "content": results})
    return "stopped: too many steps"


if __name__ == "__main__":
    from finance_agent import server
    print(asyncio.run(run_agent(server, "How much is 120 US dollars in rupees?")))
```

### 7.3 Best coding practices

- Write descriptions that say what the tool returns and when to use it and give an example argument.
- Return errors as results with is_error and a message the model can act on instead of crashing the loop.
- Always cap the number of loop steps.
- Validate arguments on the server even though the client sends a schema since the model can still produce bad values.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python and TypeScript SDKs for listing and calling tools as shown above.
- langchain-mcp-adapters which turns MCP tools into LangChain tools for LangGraph agents.
- The OpenAI Agents SDK which can attach MCP servers to an agent directly.

### 8.2 Frameworks

The Anthropic Messages API and the OpenAI Responses API and the Gemini API all support structured tool calling. Anthropic and OpenAI can also connect to a remote MCP server for you so the provider runs the tools/call step instead of your code.

### 8.3 Tools

MCP Inspector lets you call a tool by hand with chosen arguments to check it outside the agent. Tracing tools such as LangSmith and Langfuse show every model turn and tool call in order.

### 8.4 When to use each

Write the loop yourself as shown here when you have a few tools and want full control. Use a provider's remote MCP support for a quick start with public remote servers. Use an agent framework once you need memory and planning and several servers together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tool calling lets an agent take real verifiable actions instead of relying purely on generated text.
- MCP's standard interface lets an agent work with tools it has never seen before as long as they follow the protocol.

### 9.2 Drawbacks

- An agent can select the wrong tool if descriptions are vague or overlapping.
- Tool calling adds latency compared to a purely generated response.

### 9.3 Trade-offs

Tool calling trades some latency and complexity for real grounded actions and accurate up-to-date information.

### 9.4 Common mistakes

- Writing vague tool descriptions that make correct tool selection difficult for an agent.
- Not validating a tool's arguments before execution letting a malformed call cause an error or worse.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice writes clear specific tool descriptions and validates every tool call's arguments before execution.

### 10.2 Optimization techniques

Limit the number of tools exposed to an agent at once to those genuinely relevant reducing selection errors and overhead.

### 10.3 Performance recommendations

Cache tool results where appropriate avoiding redundant calls for the same request within a session.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API supports function calling where the model returns a function name and arguments for your code to run and Google's Gen AI SDK can use tools from an MCP session.

### 11.2 OpenAI

The OpenAI Responses API supports function tools and also a remote MCP tool type that points at an MCP server URL with an approval setting.

### 11.3 Anthropic

The Anthropic Messages API returns tool_use blocks and expects tool_result blocks in reply which is the loop shown in this lesson. Its MCP connector can also call tools on a remote MCP server directly.

### 11.4 LangChain

LangChain maintains langchain-mcp-adapters which loads tools from one or more MCP servers so LangGraph agents can call them like any other tool.

### 11.5 Amazon

The Amazon Bedrock Converse API supports tool use with a tool configuration and AWS's open source Strands Agents SDK can load tools from MCP servers.

### 11.6 Microsoft

GitHub Copilot agent mode in VS Code lists tools from configured MCP servers and calls them during a chat after the user confirms.

### 11.7 Production architecture

A typical production agent exposes a curated set of well-described tools and validates every tool call before execution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small agent that selects and calls the correct tool from a set of two or three options based on a task description.

### 12.2 Step-by-step implementation

1. Build an MCP server with two or three tools that have clear descriptions and ToolError messages.
2. Write the agent loop with a step limit and print every tool call and result.
3. Start with a scripted model then swap in a real model API.
4. Test a question that needs two tools in sequence and one where the first call fails and must be corrected.

### 12.3 Production-ready approach

A production-ready approach uses a language model for tool selection validates arguments before execution and logs every tool call for observability.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent selecting the wrong tool because two tool descriptions overlap too closely.

### 13.2 Debugging techniques

When investigating incorrect tool selection review the tool descriptions themselves for clarity before assuming the agent's logic is at fault.

### 13.3 Monitoring

Track which tools are called most often and their success rate revealing which tools may need clearer descriptions.

### 13.4 Logging

Log every tool call including the arguments and the result making agent behavior fully traceable.

### 13.5 Security

Validate every argument on the server because the model can be tricked by text in earlier tool results into making a harmful call. Never use eval on model supplied strings. Keep sensitive tools behind the approval patterns from the previous lesson.

### 13.6 Cost optimization

Cache results for tools with stable repeatable outputs to avoid unnecessary redundant calls.

---

## 14. Summary

### 14.1 Key takeaways

- Tool calling with MCP lets an agent invoke external capabilities beyond its own reasoning.
- Clear tool descriptions are essential for an agent to select the right tool.
- MCP's standard interface lets agents work with tools they have never seen before.

### 14.2 Important points to remember

- Write specific unambiguous tool descriptions to guide correct selection.
- Always validate tool call arguments before execution.
- The next lesson covers memory with MCP giving an agent persistent recall.

### 14.3 Quick revision

Tool calling with MCP lets an agent select and invoke external tools grounding its responses in real actions and data. The next lesson covers memory with MCP giving an agent persistent recall.

