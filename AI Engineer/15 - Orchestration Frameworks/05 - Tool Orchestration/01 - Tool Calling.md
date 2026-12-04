# Tool Calling

*AI Engineer › Orchestration Frameworks › Tool Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/tool-calling

Tool calling lets a language model use external capabilities such as search a calculator or a database and then continue with the real result. This lesson is linked from several modules in the course including Structured Outputs Agentic RAG and the agent modules on tools so it does not assume one fixed previous lesson. If you have read function calling you already know the single request and response mechanism. Tool calling is the wider idea: a set of tools the model chooses from and a loop that keeps going until the task is done.

![An agent invoking an external tool or function using the result to continue its task](../images/tool-calling/1785845280854-746805657.png)

*This is exactly what tool calling does: it lets an agent reach beyond its own reasoning to take a real external action.*

---

## 1. Introduction

### 1.1 What is it?

Tool calling lets a language model invoke external functions such as a search tool or calculator and use their results to continue its reasoning.

### 1.2 Why does it exist?

Tool calling exists because a language model alone cannot take real-world actions like searching a database or running an exact calculation. It also does not know anything after its training cutoff. Tools give it fresh data and exact computation while the model keeps doing what it is good at: understanding the request and writing the answer.

### 1.3 Why should you learn it?

Tool calling is the building block behind assistants that check orders agents that browse and RAG systems that decide when to search. Once you understand the loop of choose call observe and continue every agent framework you meet later will look familiar.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person handling a complex task often picks up a specific tool like a calculator or a phone exactly when a task calls for it rather than doing everything by hand. Tool calling lets a language model do this same thing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A model needs to look up current information or perform a precise calculation tasks it cannot do reliably on its own. Tool calling solves this by letting the model invoke a dedicated search or calculator function and use the real result.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without tool calling a language model would be limited entirely to its own internal knowledge and reasoning unable to retrieve fresh information or perform precise external actions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool calling | A model choosing an external tool requesting it with arguments and using its result |
| Tool schema | A definition describing a tool's name purpose and expected arguments as JSON Schema |
| Tool result | The output returned by an executed tool fed back to the model |
| Tool choice | An API setting that lets the model decide (auto) forces a tool call (required) blocks tools (none) or forces one named tool |
| Parallel tool calls | Several tool calls returned in one model turn for independent lookups |
| Hosted tool | A tool run by the provider itself such as web search or file search rather than by your code |

### 3.2 Fundamental principles

A model decides to use a tool generates a tool call with arguments the actual function gets executed and the result gets returned to the model.

![A model deciding to use a tool generating a tool call with arguments executing the actual function and returning the result to the model](../images/tool-calling/1785795094603-285974246.png)

*This call-execute-return cycle is exactly what defines tool calling giving the model a way to take real action beyond just generating text.*

### 3.3 Important components

- A set of available tools each with a clear name purpose and argument schema.
- The model's decision logic choosing when and which tool to call.
- An execution layer actually running the requested function and returning its result.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Provide the model with a set of available tools each with a clear schema.
> - Let the model decide whether and which tool to call based on the current task.
> - Execute the requested tool with the arguments the model provided.
> - Return the tool's result to the model letting it continue reasoning or produce a final answer.

### 4.2 Internal processing

Inside the API your tool definitions are placed into the model's context in a format it was trained on. At each turn the model either writes text or emits one or more tool calls. Your code runs the calls and appends the results as tool messages. The model sees the whole history again on the next turn so each step can use what earlier tools returned. Typical tools are vector search a calculator web search and a database query.

![Tools available to the model including vector search tool calculator tool web search tool and database query tool](../images/tool-calling/1785795096024-692152633.png)

*This range of possible tools is exactly what gives an agentic RAG system its flexibility letting it choose the right capability for each specific need.*

### 4.3 Data flow

Data moves in a loop: user message and tool definitions go in then a tool call comes out then your code runs it then the result goes back in. The loop repeats until the model replies with plain text or a step limit is hit. Compare this with a fixed retrieval pipeline where the code always searches once. With tool calling the model chooses whether to search what to search and whether to search again.

![A fixed retrieval pipeline meaning the model cannot choose or skip actions and tool calling meaning the model chooses which action to take](../images/tool-calling/1785795097485-382266951.png)

*This choice is exactly what distinguishes tool calling from the fixed pipelines covered throughout the earlier retrieval and advanced RAG modules.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The architecture has three parts. The model decides. A tool registry maps tool names to real functions with their schemas. An orchestrator loop sends requests runs tools catches errors and enforces a maximum number of steps. Clear schemas tell the model exactly how to call each tool and what it returns.

![A tool defined with a clear schema letting the model know exactly how to call it](../images/tool-calling/1785795099119-167129872.png)

*This precise schema definition is exactly what makes tool calling reliable avoiding ambiguity about how a specific tool should be invoked.*

### 5.2 Component interaction

- Tool calling is built on function calling which covers the single request and response mechanism in detail.
- Any retrieval method in the course such as vector search or graph traversal can be wrapped as a callable tool which is what Agentic RAG does.
- Planning and tool orchestration lessons in the agent modules decide the order in which an agent calls its tools.

### 5.3 Scalability considerations

Each tool call adds a full model round trip plus the tool's own execution time. Independent lookups should use parallel tool calls so they run together. Every tool definition also costs input tokens on every request so keep the tool list short and relevant.

### 5.4 Where it fits in production

Tool calling fits into production assistants agents and agentic RAG systems as the mechanism connecting the model to real actions and live data.

---

## 6. Examples

### 6.1 Beginner example

Defining a simple calculator tool and testing whether a model correctly calls it for a math question.

A calculator tool must be exact and safe. Never pass model text to eval directly. The version below parses the expression and allows only numbers and arithmetic operators.

```python
import ast
import operator

OPS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv, ast.Pow: operator.pow}

def calculator(expression):
    def walk(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return node.value
        if isinstance(node, ast.BinOp) and type(node.op) in OPS:
            return OPS[type(node.op)](walk(node.left), walk(node.right))
        raise ValueError("only numbers and + - * / ** are allowed")
    return walk(ast.parse(expression, mode="eval").body)

calculator_tool = {
    "type": "function",
    "function": {
        "name": "calculator",
        "description": "Evaluate an arithmetic expression exactly. Use for any maths with more than one step.",
        "parameters": {
            "type": "object",
            "properties": {"expression": {"type": "string", "description": "For example 2500 * 0.18"}},
            "required": ["expression"],
            "additionalProperties": False,
        },
    },
}

print(calculator("2500 * 0.18"))
print(calculator("(1200 + 800) * 12"))
try:
    calculator("__import__('os').system('ls')")
except ValueError as e:
    print("blocked:", e)

```

Output:

```text
450.0
24000
blocked: only numbers and + - * / ** are allowed
```

### 6.2 Intermediate example

Giving a model both a search tool and a calculator tool testing whether it chooses the right one for different question types.

Good descriptions make the choice easy. Say what each tool is for and when to use it: search_documents for policy and delivery questions and calculator for any maths with more than one step. Then test with a small set of labelled questions and count how often the right tool is picked.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Production conversational assistants commonly give models access to tools like search calculators and database queries letting the model decide dynamically which capability best serves a given user request.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the full tool calling loop. A rule based fake model stands in for a real LLM so you can run it without an API key and see every step.

```python
import json

def search_documents(query):
    kb = {
        "refund": "Refunds reach the original payment method in 5 to 7 working days.",
        "delivery": "Standard delivery takes 3 to 5 days in metro cities.",
    }
    hits = [text for key, text in kb.items() if key in query.lower()]
    return hits or ["No matching document."]

def calculator(expression):
    allowed = set("0123456789+-*/(). ")
    if not set(expression) <= allowed:
        raise ValueError("invalid expression")
    return eval(expression, {"__builtins__": {}})

TOOLS = {"search_documents": search_documents, "calculator": calculator}

def fake_model(messages):
    last = messages[-1]
    if last["role"] == "tool":
        return {"content": f"Here is what I found: {last['content']}"}
    text = last["content"].lower()
    if "refund" in text:
        return {"tool_call": {"id": "call_1", "name": "search_documents", "arguments": json.dumps({"query": "refund"})}}
    if any(ch.isdigit() for ch in text):
        return {"tool_call": {"id": "call_2", "name": "calculator", "arguments": json.dumps({"expression": "499 * 3"})}}
    return {"content": "I can answer that directly."}

def run_agent(question, max_steps=5):
    messages = [{"role": "user", "content": question}]
    for _ in range(max_steps):
        reply = fake_model(messages)
        if "tool_call" not in reply:
            return reply["content"]
        call = reply["tool_call"]
        tool = TOOLS.get(call["name"])
        try:
            result = tool(**json.loads(call["arguments"])) if tool else f"Unknown tool {call['name']}"
        except Exception as e:
            result = f"Tool error: {e}"
        messages.append({"role": "assistant", "tool_call": call})
        messages.append({"role": "tool", "tool_call_id": call["id"], "content": json.dumps(result)})
    return "Stopped after too many steps."

print(run_agent("How long does a refund take?"))
print(run_agent("What do 3 shirts at 499 each cost?"))
print(run_agent("Say hello"))

```

Output:

```text
Here is what I found: ["Refunds reach the original payment method in 5 to 7 working days."]
Here is what I found: 1497
I can answer that directly.
```

### 7.2 Code explanation

- TOOLS is the registry that maps each tool name to a real Python function.
- run_agent keeps calling the model until it answers in plain text or reaches max_steps which protects you from endless loops.
- Each tool result is appended as a tool message with the matching tool_call_id exactly as real APIs expect.
- Tool errors are returned to the model as text instead of crashing the loop so the model can recover.

### 7.3 The same loop with a real API

This version uses the OpenAI Chat Completions API. It needs an API key so run it on your own machine.

```python
import json
from openai import OpenAI

client = OpenAI()

tools = [
    {
        "type": "function",
        "function": {
            "name": "search_documents",
            "description": "Search the help centre for policy and delivery questions.",
            "parameters": {
                "type": "object",
                "properties": {"query": {"type": "string"}},
                "required": ["query"],
                "additionalProperties": False,
            },
            "strict": True,
        },
    }
]

def search_documents(query):
    return ["Refunds reach the original payment method in 5 to 7 working days."]

messages = [{"role": "user", "content": "How long does a refund take?"}]

for _ in range(5):
    response = client.chat.completions.create(model="gpt-4.1-mini", messages=messages, tools=tools, tool_choice="auto")
    message = response.choices[0].message
    if not message.tool_calls:
        print(message.content)
        break
    messages.append(message)
    for call in message.tool_calls:
        args = json.loads(call.function.arguments)
        result = search_documents(**args)
        messages.append({"role": "tool", "tool_call_id": call.id, "content": json.dumps(result)})

```

The model message with tool_calls is appended first and then one tool message per call. If the model returns several calls in one turn the inner loop answers all of them before the next request.

### 7.4 Best coding practices

- Write clear specific tool descriptions helping the model choose the right tool reliably.
- Validate tool arguments before execution protecting against malformed or unsafe calls.
- Always cap the number of loop steps.
- Ask for user confirmation before tools that spend money send messages or delete data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LangGraph providing tool decorators and prebuilt agent loops.
- The OpenAI Anthropic and Google Gemini SDKs offering native tool calling directly.
- The Model Context Protocol (MCP) a standard way to expose tools from a server to many different AI apps.

### 8.2 Frameworks

Agent frameworks such as LangGraph the OpenAI Agents SDK and CrewAI are all built around this tool calling loop.

### 8.3 Tools

Evaluation tools that replay a fixed set of questions and record which tool was called help you measure tool selection accuracy before and after changing descriptions.

### 8.4 When to use each

Use tool calling whenever a model needs to take real-world action such as retrieving fresh data or performing precise calculations.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extends a model's capability beyond its own internal knowledge and reasoning.
- Enables flexible dynamic action selection based on the specific task at hand.

### 9.2 Drawbacks

- A model can occasionally choose the wrong tool or provide incorrect arguments.
- Each tool call adds latency and complexity compared to a purely generative response.

### 9.3 Trade-offs

Tool calling trades some added latency and complexity for significantly expanded capability beyond text generation alone.

### 9.4 Common mistakes

- Writing vague or ambiguous tool descriptions causing the model to choose the wrong tool.
- Not validating tool arguments risking execution of malformed or unsafe calls.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice writes clear specific tool descriptions and validates all arguments before executing any tool call.

### 10.2 Optimization techniques

Limit the number of available tools to those genuinely relevant for the task reducing the chance of the model choosing incorrectly.

### 10.3 Performance recommendations

Monitor tool call success and error rates refining tool descriptions or schemas where the model frequently makes mistakes.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini API supports function declarations and built in tools such as Google Search grounding and code execution.

### 11.2 OpenAI

OpenAI's API supports custom function tools plus hosted tools such as web search and file search in the Responses API.

### 11.3 Meta

Meta's Llama 3.1 and later models were trained for tool use and their documentation describes how to define custom tools.

### 11.4 Anthropic

Anthropic introduced the Model Context Protocol in November 2024 as an open standard for connecting AI applications to tools and data sources and the Claude API supports tool use natively.

### 11.5 Amazon

Amazon Bedrock Agents let developers attach action groups described with API schemas that the model can call.

### 11.6 Microsoft

Microsoft Copilot Studio and Semantic Kernel let developers connect models to tools and plugins that the model calls when needed.

### 11.7 Production architecture

A typical production system keeps a small registry of allowed tools runs a capped loop validates arguments checks user permissions inside each tool and logs every call and result.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool calling system with at least two distinct tools and test the model's tool selection accuracy.

### 12.2 Step-by-step implementation

1. Define two tools such as a search tool and a calculator tool each with a clear schema.
2. Implement the execution logic for both tools.
3. Test with questions clearly needing each specific tool.
4. Measure how often the model correctly chooses the right tool for each question type.

### 12.3 Production-ready approach

A production-ready approach validates all tool arguments before execution and monitors tool call success rates continuously.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is providing vague tool descriptions causing the model to frequently choose the wrong tool or misuse the right one.

### 13.2 Debugging techniques

If tool selection seems unreliable review and clarify the tool's description and expected argument schema.

### 13.3 Monitoring

Monitor tool call frequency success rate and error patterns catching issues with specific tools over time.

### 13.4 Logging

Log every tool call including its arguments and result providing full traceability for debugging agent behavior.

### 13.5 Security

Validate and sandbox tool execution carefully especially for tools that can perform sensitive or destructive actions.

### 13.6 Cost optimization

Limit available tools to those genuinely needed reducing both decision complexity and unnecessary tool call overhead.

---

## 14. Summary

### 14.1 Key takeaways

- Tool calling lets a model choose external tools request them with arguments and use their results.
- It runs as a loop that continues until the model answers or a step limit is reached.
- It is the foundation of assistants agents and agentic RAG.

### 14.2 Important points to remember

- Write clear specific tool descriptions to improve selection accuracy.
- Always validate tool arguments before execution.
- Cap the loop and confirm risky actions with the user.

### 14.3 Quick revision

Tool calling lets a model invoke external functions such as search or calculation tools and use their results in a loop until the task is done. It extends a model beyond text generation and underpins every agent pattern later in the course.

