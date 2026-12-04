# Tool Calling Agent

*AI Engineer › AI Agents & Tool Calling › Single-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/tool-calling-agent

Module one ended with Planning looking at how an agent decides the sequence of steps it needs. This lesson starts a new module on single agent patterns specific named ways of structuring one agent's behavior beginning with the pattern almost every other pattern in this category builds on: the tool calling agent an agent that uses a model provider's structured function calling feature to decide which tool to call and with what arguments instead of writing free text that your code then has to guess at.

![A diagram showing a user message going to an LLM equipped with tool schemas that decides to call a tool executes it receives the result and continues to a final answer](../images/tool-calling-agent/1785914253419-493255265.png)

*The tool calling agent pattern in one picture: the model itself decides the function name and arguments in a structured parseable form.*

---

## 1. Introduction

### 1.1 What is it?

A tool calling agent is an agent that uses a language model provider's native function calling or tool calling feature to decide in a structured format that function to invoke and what arguments to pass it. Instead of asking the model to write out "call search with query weather in Paris" as plain text and then trying to parse that sentence you give the model a formal schema of each available tool and it returns a structured object naming the tool and its arguments directly.

This is the pattern that turns the general agent loop from module one into something reliable enough to run in production because the model's decision arrives as data your code can trust not as a sentence your code has to interpret.

### 1.2 Why does it exist?

Before structured tool calling existed developers asked a model to describe what action to take in free text then wrote fragile string parsing code to extract a function name and arguments out of that text. This broke constantly: the model might phrase the same intent a dozen different ways or produce arguments in a format the parser did not expect.

- Structured tool calling removes the guesswork of parsing a model's free text intent into a real function call.
- With strict mode turned on providers such as OpenAI and Anthropic constrain the arguments to match your JSON schema. Without strict mode the arguments are usually valid but your code must still check them.
- It makes it possible to offer a model many tools at once and reliably know exactly which one it chose.

### 1.3 Why should you learn it?

Tool calling is the mechanism nearly every real agent in production actually uses to act from a coding assistant editing a file to a customer support agent looking up an order. Every later pattern in this module and most patterns in the rest of this category assume the agent can reliably call a tool that is exactly what this lesson teaches.

It is also one of the most directly practical skills in this entire category since defining a good tool schema and handling its result correctly is something you will do in nearly every real agent project you build.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before structured tool calling a team building a support bot asked the model to reply with a line like "ACTION: lookup_order ORDER_ID: 4471" whenever it needed data. Their parser broke the first time the model wrote "ACTION: lookup order" with a space instead of an underscore or added a full stop at the end of the line.
> 
> After switching to function calling the same task became reliable. The model returns a structured call `{"name": "lookup_order", "arguments": "{\"order_id\": \"4471\"}"}` and the parser became a single boring JSON parse instead of a pile of regular expressions. Note that OpenAI sends the arguments as a JSON string that your code parses with json.loads.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A business cannot safely let an agent take real actions refunding a customer updating a record sending an email if there is meaningful uncertainty about what arguments the model actually meant. Structured tool calling gives a business a dependable auditable machine readable record of exactly what the agent decided to do and with what specific inputs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The tool calling pattern is needed because reliability at the boundary between model output and real code execution matters enormously. A single misparsed argument can mean the wrong customer gets refunded or the wrong email gets sent so this boundary needs to be as structured and predictable as possible.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool schema | A structured description of a tool: its name purpose and expected arguments |
| Function calling | A model provider feature where the model returns a structured tool name and arguments instead of only text |
| Tool choice | A setting that controls whether the model must may or must not call a tool on a given turn |
| Parallel tool calls | A single model turn that requests more than one tool call at once |
| Tool result | The value your code returns after executing a tool sent back to the model in a follow-up message |
| Dispatcher | The piece of your code that maps a tool name to the real function that implements it |

### 3.2 Fundamental principles

![A comparison showing free text instructions leading to fragile string parsing versus a structured function schema leading to reliable JSON arguments](../images/tool-calling-agent/1785914255346-589921367.png)

*The whole value of tool calling is moving the model output boundary from prose to structured data.*

The fundamental principle behind tool calling is that the model is given a formal contract a schema describing exactly what each tool needs and the model's job is to fill that contract in correctly not to write prose describing its intent. This turns an open ended text generation problem into something closer to filling out a structured form.

A second principle is that the model decides whether to call a tool at all. Given a user message and a set of tool schemas the model can choose to answer directly with text or to request one or more tool calls and your code branches based on which one it chose.

### 3.3 Important components

- A set of tool schemas each with a name a description and a JSON schema of expected arguments.
- The model call itself sent with those schemas attached so the model knows what tools are available.
- A dispatcher that maps a returned tool name to the actual function that runs it.
- A follow-up model call that sends the tool's result back so the model can produce a final informed answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define each available tool as a schema: its name a clear description and the shape of its expected arguments.
> - Send the user's message to the model along with the full list of tool schemas.
> - If the model responds with a tool call parse the structured name and arguments it returned.
> - Look up the real function behind that name and execute it with those arguments.
> - Send the function's result back to the model in a follow-up call so it can produce a final answer.

### 4.2 Internal processing

Internally the model provider trains the model to recognize from the schema descriptions and the user's message when a tool is relevant and how to fill in its arguments correctly. Your code never sees this decision process directly only its structured output: either a normal text reply or one or more tool call requests with a name and arguments attached.

![A flowchart showing a tool schema defined sent with a prompt the model function call parsed arguments validated the function run and the result sent back to the model for a final answer](../images/tool-calling-agent/1785914256804-52784549.png)

*Validation between parsing the call and actually running it is what protects your real systems from a malformed or unexpected argument.*

### 4.3 Data flow

![A diagram showing a tool call breaking down into a function name a JSON arguments object and a result payload](../images/tool-calling-agent/1785914258549-775419159.png)

*Every tool call has exactly three parts worth tracking on their own: what was called with what and what came back.*

A tool call always carries the same three pieces of data: the function name the model chose the arguments it filled in and once your code runs it the result payload that gets sent back into the conversation for the model to read.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![An architecture diagram showing a user query going through an application layer to an LLM API with tools deciding whether a tool call is requested dispatching to a real function implementation that calls an external API or database and returning either back to the LLM or a final response](../images/tool-calling-agent/1785914260295-858740099.png)

*A production tool calling agent needs a real dispatcher and real functions behind every schema not just the schema itself.*

### 5.2 Component interaction

- The next lesson in this module ReAct Pattern builds directly on tool calling adding an explicit written reasoning step before each call.
- The Tools lesson from Agent Fundamentals earlier in this category covered what a tool is generally; this lesson covers the specific structured mechanism for calling one.
- The Tool Usage Patterns module later in this category goes deeper into choosing between many tools chaining them and handling their failures.

### 5.3 Scalability considerations

As the number of available tools grows a model can start choosing the wrong one or missing an obviously relevant one so production systems often group tools by category and only expose the relevant subset for a given request rather than every tool at once. Parallel tool calls where supported also help by letting independent lookups happen in a single round trip instead of several.

### 5.4 Where it fits in production

In production the dispatcher and the real functions behind each tool schema are usually the largest most carefully tested part of the system since a bug in a schema description might just confuse the model but a bug in the actual function can mean a real wrong action against a live system.

---

## 6. Examples

### 6.1 Beginner example

The simplest tool calling example offers the model exactly one tool: a basic calculator. The schema below uses the Chat Completions shape where the details sit inside a function key. The Responses API used in section 7 puts name description and parameters at the top level of each tool.

```python
tools = [{
    "type": "function",
    "function": {
        "name": "calculator",
        "description": "Evaluate a basic arithmetic expression.",
        "parameters": {
            "type": "object",
            "properties": {"expression": {"type": "string"}},
            "required": ["expression"],
        },
    },
}]

# in a real call, this schema is sent alongside the user's message
# and the model decides on its own whether to call it
```

The parameters part is ordinary JSON Schema. The description is what the model reads to decide when the tool applies so it matters as much as the code.

### 6.2 Intermediate example

A slightly more realistic example dispatches a returned tool call to the Python function that implements it. The arguments arrive as a JSON string. The reply must carry the tool_call_id so the model can match each result to its call. Errors are returned to the model as text instead of crashing the agent.

```python
import ast
import json
import operator

OPS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv}


def calculator(expression):
    def evaluate(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return node.value
        if isinstance(node, ast.BinOp) and type(node.op) in OPS:
            return OPS[type(node.op)](evaluate(node.left), evaluate(node.right))
        raise ValueError("Only numbers and + - * / are allowed")

    return str(evaluate(ast.parse(expression, mode="eval").body))


TOOL_FUNCTIONS = {"calculator": calculator}


def handle_tool_call(tool_call):
    name = tool_call["function"]["name"]
    args = json.loads(tool_call["function"]["arguments"])
    if name not in TOOL_FUNCTIONS:
        result = f"Error: unknown tool {name}"
    else:
        try:
            result = TOOL_FUNCTIONS[name](**args)
        except Exception as exc:
            result = f"Error: {exc}"
    return {"role": "tool", "tool_call_id": tool_call["id"], "content": result}


model_tool_call = {
    "id": "call_abc123",
    "type": "function",
    "function": {"name": "calculator", "arguments": "{\"expression\": \"1499 * 3\"}"},
}
print(handle_tool_call(model_tool_call))

bad_call = {
    "id": "call_def456",
    "type": "function",
    "function": {"name": "calculator", "arguments": "{\"expression\": \"__import__('os')\"}"},
}
print(handle_tool_call(bad_call))
```

Output:

```text
{'role': 'tool', 'tool_call_id': 'call_abc123', 'content': '4497'}
{'role': 'tool', 'tool_call_id': 'call_def456', 'content': 'Error: Only numbers and + - * / are allowed'}
```

The second call shows why the tool parses the expression itself instead of using eval. A model can be tricked into sending code as an argument and the tool must refuse it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic's Claude API tool use lets a developer define a schema for internal tools like a knowledge base lookup or a ticket creation endpoint and Claude returns a structured tool_use block naming the tool and its arguments that a production support system dispatches to the real backend before sending the result back to Claude for a final reply.

---

## 7. Code Implementation

### 7.1 Complete implementation

Below is a complete runnable tool calling agent that offers a weather lookup tool dispatches a requested call and produces a final answer. It uses a stand-in model function so it runs without an API key. The schema is written in the same JSON Schema shape the real APIs use.

```python
def get_weather(city):
    """A fake weather tool with canned data, standing in for a real API."""
    fake_data = {"pune": "27C and partly cloudy", "delhi": "19C and hazy"}
    return fake_data.get(city.lower(), "no data available for that city")


TOOL_SCHEMAS = [{
    "type": "function",
    "name": "get_weather",
    "description": "Get the current weather for a given city.",
    "parameters": {
        "type": "object",
        "properties": {"city": {"type": "string", "description": "City name, for example Pune"}},
        "required": ["city"],
        "additionalProperties": False,
    },
}]

TOOL_FUNCTIONS = {"get_weather": get_weather}


def fake_model_call(user_message, history):
    """
    Stand-in for a real LLM function calling API. In production this
    sends TOOL_SCHEMAS and the conversation to a provider like OpenAI
    or Anthropic and returns a structured decision.
    """
    if not history:
        return {"type": "tool_call", "name": "get_weather", "arguments": {"city": "Pune"}}
    return {"type": "text", "content": f"Right now Pune is {history[-1]}."}


def run_tool_calling_agent(user_message, max_steps=5):
    history = []
    decision = fake_model_call(user_message, history)

    for _ in range(max_steps):
        if decision["type"] != "tool_call":
            return decision["content"]
        name = decision["name"]
        args = decision["arguments"]

        if name not in TOOL_FUNCTIONS:
            raise ValueError(f"Unknown tool requested: {name}")

        result = TOOL_FUNCTIONS[name](**args)
        print(f"Called {name}({args}) -> {result}")
        history.append(result)

        decision = fake_model_call(user_message, history)

    return "Stopped: too many tool calls."


if __name__ == "__main__":
    answer = run_tool_calling_agent("What is the weather in Pune right now?")
    print("Final answer:", answer)
```

Output:

```text
Called get_weather({'city': 'Pune'}) -> 27C and partly cloudy
Final answer: Right now Pune is 27C and partly cloudy.
```

Here is the same agent against a real model with the OpenAI Responses API. Function calls come back as function_call items in response.output and each result goes back as a function_call_output item with the matching call_id. It needs an OPENAI_API_KEY and the model name can be set through an environment variable.

```python
import json
import os

from openai import OpenAI

client = OpenAI()
MODEL = os.environ.get("OPENAI_MODEL", "gpt-5-mini")


def get_weather(city):
    fake_data = {"pune": "27C and partly cloudy", "delhi": "19C and hazy"}
    return fake_data.get(city.lower(), "no data available for that city")


TOOLS = [{
    "type": "function",
    "name": "get_weather",
    "description": "Get the current weather for a given city.",
    "strict": True,
    "parameters": {
        "type": "object",
        "properties": {"city": {"type": "string"}},
        "required": ["city"],
        "additionalProperties": False,
    },
}]
TOOL_FUNCTIONS = {"get_weather": get_weather}


def run(user_message, max_steps=5):
    conversation = [{"role": "user", "content": user_message}]
    for _ in range(max_steps):
        response = client.responses.create(model=MODEL, input=conversation, tools=TOOLS)
        calls = [item for item in response.output if item.type == "function_call"]
        if not calls:
            return response.output_text
        conversation += response.output
        for call in calls:
            args = json.loads(call.arguments)
            result = TOOL_FUNCTIONS[call.name](**args)
            conversation.append({"type": "function_call_output", "call_id": call.call_id, "output": result})
    return "Stopped: too many tool calls."


if __name__ == "__main__":
    print(run("Should I carry an umbrella in Pune today?"))
```

### 7.2 Code explanation

- TOOL_SCHEMAS describes the tool in JSON Schema separate from TOOL_FUNCTIONS which holds the real implementation.
- fake_model_call stands in for a real provider API but returns the same kind of decision a real API would.
- The loop keeps dispatching tool calls until the model returns plain text and max_steps stops a model that keeps calling tools forever.
- Raising an error on an unknown tool name catches a real if rare failure where the model invents a tool that does not exist.
- In the real version conversation += response.output keeps the model's own call items in the history which the API needs to match each function_call_output.
- strict True with additionalProperties False asks OpenAI to keep the arguments exactly inside the schema.

### 7.3 Best coding practices

- Write a clear specific description for every tool schema since the model relies entirely on that text to decide when to use it.
- Validate tool arguments against their schema before executing the real function never trust them blindly.
- Keep TOOL_SCHEMAS and TOOL_FUNCTIONS in sync deliberately ideally generated from the same source of truth.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

| Library | Best for |
|---|---|
| OpenAI Python SDK | Native function calling support for GPT models |
| Anthropic Python SDK | Native tool use support for Claude models |
| LangChain | A unified tool calling interface across many different model providers |
| Pydantic | Defining and validating tool argument schemas with real Python types |

### 8.2 Frameworks

LangChain and LlamaIndex both wrap provider-specific function calling behind a common interface so a tool defined once can be used with OpenAI Anthropic Gemini or another supported provider with minimal changes. In LangChain 1.x the @tool decorator turns a typed Python function into a tool and create_agent runs the tool calling loop.

### 8.3 Tools

- Pydantic for defining a tool's argument schema as a typed Python model with automatic validation.
- JSON Schema validators for checking a returned tool call's arguments before executing anything.
- LangSmith for tracing which tool was called with what arguments and what it returned on every run.

### 8.4 When to use each

Reach for a provider's native SDK when you are committed to one model provider and want the simplest most direct integration. Reach for a framework like LangChain when you need to support multiple model providers behind one consistent tool calling interface or when you want built-in tracing and tool management out of the box.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes fragile text parsing from the boundary between a model's decision and your real code.
- Lets a model choose between many tools reliably since each is described in a consistent structured format.
- Supported natively by every major model provider making it a portable well documented pattern.

### 9.2 Drawbacks

- The model can still call the wrong tool or fill in a wrong argument structure alone does not guarantee correctness.
- Writing and maintaining good tool schemas is real ongoing engineering work as an application grows.
- Offering too many tools at once can degrade the model's ability to choose the right one.

### 9.3 Trade-offs

A narrow small set of well described tools is easier for a model to use correctly but limits what the agent can actually do. A broad large tool set covers more use cases but increases the chance the model picks a suboptimal or wrong tool that is why many production systems dynamically filter which tools are shown per request.

### 9.4 Common mistakes

- Writing a vague tool description leaving the model to guess when the tool actually applies.
- Not validating tool arguments before execution letting a malformed value reach a real backend system.
- Forgetting to send the tool's result back to the model leaving the conversation without the answer it actually needs.

---

## 10. Best Practices

### 10.1 Industry standards

- Write tool descriptions the way you would document a public API for another engineer clear and unambiguous.
- Keep each tool focused on one job rather than one tool that tries to do several unrelated things.
- Version your tool schemas since a change to required arguments can silently break an already deployed agent.

### 10.2 Optimization techniques

- Only expose the tools relevant to a given request instead of the agent's entire tool set every time.
- Use parallel tool calls where the provider supports them for independent lookups that do not depend on each other.
- Cache a tool's result for identical arguments within a single run avoiding a redundant repeated call.

### 10.3 Performance recommendations

Measure how often the model calls a tool unnecessarily or calls the wrong one since this is a direct measurable signal of a schema that needs a clearer description not something you can fix by only tuning the surrounding prompt.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's function calling is available in both the Chat Completions API and the newer Responses API. Strict mode constrains arguments to the JSON schema you provide and the model can request several calls in parallel in one turn.

### 11.2 Anthropic

Anthropic's Claude API supports tool use with a very similar JSON schema approach. Claude returns tool_use blocks and your code replies with tool_result blocks. The tool_choice setting can force a specific tool any tool or no tool on a turn.

### 11.3 Google

Google's Gemini API supports function calling with the same core shape a JSON schema per tool and a structured response naming the chosen function and its arguments.

### 11.4 Amazon

Amazon Bedrock's Converse API exposes tool use across supported models such as Anthropic Claude and Amazon Nova. Bedrock Agents add action groups that map a tool to a real AWS Lambda function.

### 11.5 Microsoft

Microsoft's Semantic Kernel turns typed functions in plugins into tools that a connected model can call. Microsoft Agent Framework continues this approach as its successor.

### 11.6 Stripe

Stripe publishes an agent toolkit and an MCP server that expose Stripe operations such as creating payment links or looking up customers as structured tools. Payment operations are a good example of where the precision of structured tool calling matters.

### 11.7 Production architecture

Across every one of these providers the same architecture from section 5 of this lesson holds: a schema describing each tool a model call that returns a structured decision and a dispatcher mapping that decision to a real tested function.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a currency conversion agent that defines a convert_currency tool decides when a user question needs it dispatches the call and returns a final correctly converted answer.

### 12.2 Step-by-step implementation

1. Define a tool schema for convert_currency with amount from_currency and to_currency as its arguments.
2. Implement the real convert_currency function using a small hard coded exchange rate table.
3. Write a decision function that inspects the user message and produces a structured tool call when a conversion is needed.
4. Dispatch the tool call run the real function and format the result back into a readable final answer.
5. Test the agent on a question needing conversion and one that does not confirming it only calls the tool when needed.

### 12.3 Production-ready approach

A production version would replace the hard coded exchange rate table with a real live rates API replace the hand written decision function with an actual model function calling request and add logging of every tool call and its arguments for later review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A tool schema's required field is missing from the model's returned arguments causing the real function to fail.
- The model calls a tool that does not actually exist in the dispatcher usually from a stale or mismatched schema list.
- A tool's result is not formatted clearly enough for the model to use so the final answer ignores or misreads it.

### 13.2 Debugging techniques

When a tool call goes wrong check three things in order: was the correct tool chosen were the arguments correct and was the result formatted clearly. Each is a distinct failure point and treating them separately narrows down the actual root cause much faster.

### 13.3 Monitoring

Track tool call frequency per tool the rate of invalid or missing arguments and the rate of unknown tool names returned by the model since a spike in any of these usually points to a schema or prompt regression.

### 13.4 Logging

Log every tool call with its name its full arguments and its result tied to a request ID so any user reported issue can be traced back to the exact tool call that produced it.

### 13.5 Security

Never let a tool's arguments flow unchecked into a sensitive operation like a database query or a shell command. Validate and sanitize every argument since a model's output however structured is still not fully trusted input.

### 13.6 Cost optimization

Reduce the number of tools sent on each request to only the relevant subset since a smaller tool list means a smaller prompt that directly lowers cost on every single call.

---

## 14. Summary

### 14.1 Key takeaways

- A tool calling agent uses structured function calling instead of free text to decide which tool to call and with what arguments.
- A tool schema is a contract between your code and the model describing exactly what a tool needs.
- The dispatcher mapping a returned tool name to a real function is where the model's decision becomes a real action.

### 14.2 Important points to remember

- Write clear specific tool descriptions since the model relies entirely on them to decide when to use a tool.
- Always validate tool arguments before executing the real function behind them.
- The next lesson ReAct Pattern builds on tool calling by adding an explicit reasoning step written out before each call.

### 14.3 Quick revision

Tool calling replaces fragile free text parsing with a structured schema a returned function name and arguments and a dispatcher that runs the real function behind it. This structured boundary is what makes an agent reliable enough to trust with real actions. The next lesson ReAct Pattern adds an explicit written reasoning step before each tool call making the agent's thinking visible alongside its actions.

---

![A diagram pointing from this lesson Tool Calling Agent to the next lesson ReAct Pattern](../images/tool-calling-agent/1785914261952-741197780.png)

*Next up: making the reasoning behind every tool call explicit and visible.*

