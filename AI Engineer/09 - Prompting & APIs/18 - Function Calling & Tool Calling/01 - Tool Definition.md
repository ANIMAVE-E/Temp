# Tool Definition

*AI Engineer › Prompting & APIs › Function Calling & Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/tool-definition

This module goes deep into function calling also called tool calling. You already met tool use in the Anthropic APIs module and JSON shaped answers in the Structured Outputs lesson of the OpenAI APIs module. This first lesson covers tool definition: describing a real capability of your code so a model can correctly ask for it.

![A real capability like a weather lookup described by a tool definition in a way a model can understand giving the model the ability to correctly request that capability](../images/tool-definition/1785913761223-898054786.png)

*This is exactly what a tool definition does: describing a real capability clearly enough that a model can correctly request it.*

---

## 1. Introduction

### 1.1 What is it?

A tool definition is a small structured description of something your application can do. It has three parts: a name a description and an input schema written in JSON Schema. You send these definitions with your API request. The model never runs your code. It reads the definitions and when a user's message needs one of them it replies with the tool name and the arguments it wants to pass. Your code then runs the real function.

### 1.2 Why does it exist?

A model only knows what is in its context. It cannot see your database your order system or your Python functions. A tool definition is how you tell it that a capability exists what it is for and what inputs it needs. Models are trained to read these definitions so the quality of the name and description directly decides whether the right tool gets called.

### 1.3 Why should you learn it?

Every agent coding assistant and chatbot that looks up live data or takes actions starts with tool definitions. Writing them well is a practical skill. A precise description with examples and clear limits reduces wrong calls far more than switching to a bigger model. The rest of this module on schemas execution workflows routing and retries all build on this one step.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A job posting that clearly states the role responsibilities and required qualifications helps the right candidate apply. A tool definition works the same way helping a model recognize exactly when to use it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support bot had two tools named lookup and search with one line descriptions. The model kept calling search when customers asked about their order and returned product listings instead of delivery status. Renaming them to get_order_status and search_products and saying in each description when to use it and when not to fixed most wrong calls without changing the model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a tool definition a model can only answer from its training data. With a clear definition it can ask your code for live facts such as an order status or a bank balance and you stay in control of what actually runs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool name | A short unique identifier such as get_order_status. Providers restrict names to letters digits underscores and hyphens up to 64 characters |
| Tool description | Plain text telling the model what the tool does when to use it and when not to |
| Input schema | A JSON Schema object listing the parameters their types descriptions and which are required. OpenAI calls it parameters and Anthropic calls it input_schema |
| Tool call | The model's reply asking your code to run a named tool with specific arguments |
| Tool result | The output your code sends back to the model after running the tool |

### 3.2 Fundamental principles

An undocumented function is invisible to a model. A tool definition gives the model a description it can read and match against the user's request. The model chooses tools almost entirely from the name and description so these should read like documentation for a new teammate: what the tool does what each input means and the cases where it should not be used.

![Undocumented function having a model with no way to know it exists compared with a tool definition giving the model a clear description it can read and use](../images/tool-definition/1785913763312-793289007.png)

*This comparison shows exactly why a tool definition matters: without it a model has no way to know a capability even exists.*

### 3.3 Important components

- A tool name that is specific and verb first such as get_order_status rather than data or helper.
- A tool description of two to four sentences covering purpose when to use it and limits.
- An input schema that defines each parameter with a type and its own description and lists required fields.
- Optional constraints such as enum for fixed choices and strict mode so arguments must match the schema exactly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a real capability the model should be able to request.
> - Write a name and clear description for the tool.
> - Define the expected input fields as a schema.
> - The model can now correctly recognize when to request the tool.

### 4.2 Internal processing

When you send a request with tools the provider inserts the definitions into the model's context in a special format. The model reads the user's message and the definitions together. If it decides a tool is needed it produces a structured tool call instead of normal text. With OpenAI this is a function_call item with a name and a JSON string of arguments. With Anthropic it is a tool_use content block with a name and an input object. No code runs on the provider's side. Running the tool is your job and the Tool Execution lesson covers that.

![Identifying a real capability writing a name and clear description defining the expected input fields as a schema model correctly recognizing when to request the tool](../images/tool-definition/1785913764880-545796471.png)

*This flow is exactly the practical process behind writing a tool definition a model can actually use correctly.*

### 4.3 Data flow

The same three parts appear in every provider but the wrapper differs. Anthropic uses name description and input_schema. The OpenAI Responses API uses type function name description and parameters at the top level. The older OpenAI Chat Completions API nests name description and parameters inside a function key. Writing your schema once and wrapping it per provider keeps definitions consistent.

![Parts of a tool definition including name a short identifier for the tool description explaining what the tool does and when to use it and input schema defining the expected parameters](../images/tool-definition/1785913766526-123219534.png)

*Recognizing these parts together is exactly what a developer needs to write a complete usable tool definition.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application wanting a model to take a real action defines a tool with a name description and input schema. That definition is sent to the model alongside the conversation and the model requests the tool correctly when it is actually needed.

![An application wanting a model to take a real action tool defined with a name description and input schema definition sent to the model alongside the conversation model requesting the tool correctly when it is actually needed](../images/tool-definition/1785913768061-400243276.png)

*This end-to-end view is exactly how tool definition fits into a real application that needs a model to take genuine action.*

### 5.2 Component interaction

- The next lesson covers function schemas: how to write the JSON Schema for inputs precisely.
- This builds on tool use from the Anthropic APIs module where you saw the request and response flow.
- It also connects to structured outputs from the OpenAI APIs module since a tool's input schema is the same kind of JSON Schema.

### 5.3 Scalability considerations

Every tool definition is sent with every request and counts as input tokens. Twenty tools with long schemas can add a few thousand tokens per call. Too many similar tools also make selection less reliable. Later lessons on tool routing and dynamic tool selection show how to send only the tools that matter for a request.

### 5.4 Where it fits in production

Production applications define tools for any real action or lookup a model should be able to trigger from checking data to performing a calculation.

---

## 6. Examples

### 6.1 Beginner example

Write one tool definition and check it for the mistakes that most often cause wrong calls. This code runs as is.

```python
import json
import re

NAME_RULE = re.compile(r"^[a-zA-Z0-9_-]{1,64}$")


def define_tool(name, description, properties, required):
    return {
        "name": name,
        "description": description,
        "input_schema": {
            "type": "object",
            "properties": properties,
            "required": required,
        },
    }


def check_tool(tool):
    problems = []
    if not NAME_RULE.match(tool["name"]):
        problems.append("name must be 1 to 64 letters digits _ or -")
    if len(tool["description"].split()) < 8:
        problems.append("description is too short to say what and when")
    props = tool["input_schema"]["properties"]
    for field in tool["input_schema"]["required"]:
        if field not in props:
            problems.append(f"required field '{field}' is not in properties")
    for field, spec in props.items():
        if "description" not in spec:
            problems.append(f"field '{field}' has no description")
    return problems


order_status = define_tool(
    name="get_order_status",
    description=(
        "Look up the delivery status of one customer order by its order id. "
        "Use this when the user asks where their order is or when it will arrive. "
        "Do not use it for refunds."
    ),
    properties={
        "order_id": {
            "type": "string",
            "description": "Order id printed on the invoice, for example OD12345678",
        }
    },
    required=["order_id"],
)

bad_tool = define_tool(
    name="lookup data",
    description="Gets data.",
    properties={"id": {"type": "string"}},
    required=["order_id"],
)

for tool in (order_status, bad_tool):
    print(tool["name"], "->", check_tool(tool) or "looks good")

print(json.dumps(order_status, indent=2))

```

Output:

```text
get_order_status -> looks good
lookup data -> ['name must be 1 to 64 letters digits _ or -', 'description is too short to say what and when', "required field 'order_id' is not in properties", "field 'id' has no description"]
{
  "name": "get_order_status",
  "description": "Look up the delivery status of one customer order by its order id. Use this when the user asks where their order is or when it will arrive. Do not use it for refunds.",
  "input_schema": {
    "type": "object",
    "properties": {
      "order_id": {
        "type": "string",
        "description": "Order id printed on the invoice, for example OD12345678"
      }
    },
    "required": [
      "order_id"
    ]
  }
}

```

The bad tool fails every check: its name has a space its description says nothing useful its parameter has no description and it marks a field as required that does not exist. Each of these is a real reason a model would call it wrongly or an API would reject it.

### 6.2 Intermediate example

Send the same tool to OpenAI and Anthropic. Only the wrapper changes. This code needs API keys so it is shown for reading. Use any current model your account has access to.

```python
import anthropic
from openai import OpenAI

order_status_schema = {
    "type": "object",
    "properties": {
        "order_id": {
            "type": "string",
            "description": "Order id printed on the invoice, for example OD12345678",
        }
    },
    "required": ["order_id"],
    "additionalProperties": False,
}
description = (
    "Look up the delivery status of one customer order by its order id. "
    "Use this when the user asks where their order is or when it will arrive."
)

openai_client = OpenAI()
response = openai_client.responses.create(
    model="gpt-5-mini",
    input="Where is my order OD12345678?",
    tools=[{
        "type": "function",
        "name": "get_order_status",
        "description": description,
        "parameters": order_status_schema,
        "strict": True,
    }],
)
for item in response.output:
    if item.type == "function_call":
        print("OpenAI wants:", item.name, item.arguments)

claude = anthropic.Anthropic()
message = claude.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=500,
    messages=[{"role": "user", "content": "Where is my order OD12345678?"}],
    tools=[{
        "name": "get_order_status",
        "description": description,
        "input_schema": order_status_schema,
    }],
)
for block in message.content:
    if block.type == "tool_use":
        print("Claude wants:", block.name, block.input)

```

For the message above both models should ask for get_order_status with order_id set to OD12345678. Notice that OpenAI returns arguments as a JSON string that you must parse while Anthropic returns input as a ready dictionary. additionalProperties false is required when OpenAI strict mode is on.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic's tool use documentation advises that detailed descriptions are the most important factor in tool performance and suggests several sentences per tool covering what it does when to use it what each parameter means and its limits. OpenAI's function calling guide gives similar advice and recommends strict mode so arguments always match the schema.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the helper from 6.1 trimmed to the core idea: one function that builds a definition in Anthropic's format from a name description and parameters.

```python
def define_tool(name, description, properties, required):
    return {
        "name": name,
        "description": description,
        "input_schema": {
            "type": "object",
            "properties": properties,
            "required": required,
        },
    }


weather_tool = define_tool(
    name="get_weather",
    description=(
        "Get the current temperature and conditions for one Indian city. "
        "Use it only for current weather and not for forecasts."
    ),
    properties={
        "city": {"type": "string", "description": "City name such as Pune or Indore"},
        "unit": {"type": "string", "enum": ["celsius", "fahrenheit"]},
    },
    required=["city"],
)
print(weather_tool["name"], list(weather_tool["input_schema"]["properties"]))

```

Output:

```text
get_weather ['city', 'unit']

```

### 7.2 Code explanation

- define_tool returns a dictionary in Anthropic's format. For the OpenAI Responses API rename input_schema to parameters and add type function.
- The description says what the tool does and also what it does not do which stops the model from using it for forecasts.
- Each property has a type and city also has a description with examples so the model knows the expected format.
- unit uses enum so the model can only pick one of two values and it is optional because it is not in required.

### 7.3 Best coding practices

- Write a specific description that says what when and when not since the model relies on it to choose.
- Give every parameter a description with an example value.
- Keep the input schema focused on the parameters the tool really needs.
- Keep tool definitions in one module and generate provider formats from it so they never drift apart.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai and anthropic Python SDKs accept tool definitions as plain dictionaries.
- Pydantic builds JSON Schema from Python classes with model_json_schema and the OpenAI SDK has pydantic_function_tool to turn a Pydantic model into a tool.
- The MCP Python SDK turns decorated Python functions into tool definitions that any MCP client can list.

### 8.2 Frameworks

Agent frameworks such as LangChain and LangGraph build tool definitions from Python functions using their names type hints and docstrings. That is convenient but the docstring then becomes the description the model reads so it must be written with the same care.

### 8.3 Tools

Provider playgrounds such as the OpenAI Playground and the Anthropic Console let you paste tool definitions and try many user messages quickly to see which tool the model chooses.

### 8.4 When to use each

Write a plain dictionary when you have a few tools and want full control. Use Pydantic when the same schema is also used to validate inputs in your code. Use a framework decorator or MCP when tools are shared across many agents or applications.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A clear tool definition lets a model reliably recognize exactly when to request a capability.
- It documents the capability in a structured model-readable format.

### 9.2 Drawbacks

- A vague or poorly written description can lead to unreliable tool selection.
- Defining too many overlapping tools can confuse a model's selection.

### 9.3 Trade-offs

A well-written tool definition trades a bit of upfront writing effort for significantly more reliable tool selection.

### 9.4 Common mistakes

- Writing a vague description that leaves the model uncertain about when to use the tool.
- Defining two tools with overlapping purposes confusing which one the model should choose.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice writes specific distinct tool descriptions and keeps input schemas focused on exactly what each tool needs.

### 10.2 Optimization techniques

Test tool definitions against a range of realistic user questions confirming the model selects the right tool consistently.

### 10.3 Performance recommendations

Keep the number of defined tools focused on what is actually needed since a smaller well-described tool set is easier for a model to choose from correctly.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's function calling guide documents tool definitions with name description and JSON Schema parameters and a strict option that makes arguments follow the schema exactly.

### 11.2 Anthropic

Anthropic's tool use documentation defines tools with name description and input_schema and recommends detailed descriptions as the biggest factor in tool selection quality.

### 11.3 Google

The Gemini API supports function declarations with a name description and an OpenAPI style parameters schema.

### 11.4 Model Context Protocol

MCP servers publish tool definitions with a name description and inputSchema so any MCP compatible client such as Claude Desktop or an IDE can discover and call them.

### 11.5 LangChain

LangChain's tool decorator builds a tool definition from a Python function's name type hints and docstring.

### 11.6 Pydantic

Pydantic models generate JSON Schema that both provider SDKs and frameworks use as the input schema for tools.

### 11.7 Production architecture

A typical production architecture maintains a focused set of well-described tool definitions tested against realistic conversation examples for reliable selection.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool registry for a food delivery support bot with three tools and a checker that rejects weak definitions.

### 12.2 Step-by-step implementation

1. Write define_tool and check_tool from section 6.1.
2. Define get_order_status cancel_order and search_restaurants with clear what when and when not descriptions.
3. Run the checker and fix every problem it reports.
4. Write ten realistic customer messages and note which tool each should trigger.
5. If you have an API key send the tools with each message and compare the model's choices with your notes.

### 12.3 Production-ready approach

A production-ready approach writes specific tested descriptions keeps input schemas focused and reviews the tool set periodically for overlap.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model calling the wrong tool because two tool descriptions overlap too closely in purpose.

### 13.2 Debugging techniques

When the wrong tool is called review the tool descriptions for overlap or ambiguity and rewrite them to be more distinct.

### 13.3 Monitoring

Monitor which tools are called for which kinds of questions especially after adding a new tool to the set.

### 13.4 Logging

Log every tool selection made by the model supporting debugging of unexpected tool choices.

### 13.5 Security

A tool definition tells the model what it may ask for but your code decides what actually runs. Never expose a dangerous capability such as delete_account without checking the logged in user's permissions inside the tool and asking for confirmation before irreversible actions.

### 13.6 Cost optimization

Keep tool descriptions concise while still clear since every defined tool adds to the context sent with each request.

---

## 14. Summary

### 14.1 Key takeaways

- A tool definition describes a real capability so a model can correctly request it.
- A name description and input schema make up a complete definition. Only the wrapper differs between providers.
- The model only requests a tool. Your code runs it.
- A clear description that says what when and when not is the biggest factor in correct tool selection.

### 14.2 Important points to remember

- Write specific non-overlapping tool descriptions.
- Keep input schemas focused on exactly what each tool needs.
- The next lesson covers function schemas precisely defining a tool's expected input.

### 14.3 Quick revision

A tool definition describes a real capability with a name description and input schema letting a model correctly recognize when to request it. The next lesson covers function schemas precisely defining a tool's expected input.

