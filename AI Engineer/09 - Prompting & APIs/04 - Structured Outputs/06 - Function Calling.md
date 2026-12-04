# Function Calling

*AI Engineer › Prompting & APIs › Structured Outputs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/function-calling

Function calling is the mechanism that lets a language model ask your code to run a function. This lesson appears in several places in the course: Structured Outputs OpenAI APIs Google Gemini APIs and Agentic RAG. Wherever you meet it the core idea is the same. The model never runs anything itself. It returns a structured request with a function name and JSON arguments and your application decides whether and how to execute it.

![A model outputting a structured call with the right arguments that a specific function then executes](../images/function-calling/1785845292227-622062269.png)

*This is exactly what function calling does: it lets a model trigger a specific function with precisely structured arguments.*

---

## 1. Introduction

### 1.1 What is it?

Function calling is the technical mechanism where a model generates a structured call specifying a function name and arguments that application code then executes. You describe each function with a name a plain English description and a JSON Schema for its parameters. When the model decides a function would help it replies with a call instead of normal text.

### 1.2 Why does it exist?

Function calling exists because models only produce text. To check a live order status fetch today's exchange rate or search a document store the model needs a reliable way to hand a request to real code. Asking the model to write that request in free text and then parsing it with regular expressions breaks easily. Function calling makes the request a first class structured part of the API response.

### 1.3 Why should you learn it?

Function calling sits under almost every AI feature that does something: chatbots that check orders RAG systems that decide when to search and agents that chain several tools. Tool calling in the next lesson and the agent modules later in the course all build on exactly this request and response loop so it is worth learning precisely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Filling out a precise standardized order form with clearly labeled fields ensures a kitchen prepares exactly what was requested rather than trying to interpret a vague verbal request. Function calling gives a model this same precise structured way to request an action.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Parsing free text to figure out which tool a model wants to use and with what arguments is fragile and error-prone. Function calling solves this by having the model generate a precise structured call that application code can parse reliably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without function calling as a precise technical mechanism tool calling and agents would need to rely on fragile free-text parsing. Structured outputs guarantee the shape of a final answer. Function calling uses the same JSON Schema idea for the shape of an action request.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Function calling | A model generating a structured function name and arguments for execution |
| Function schema | A definition of a function's name description parameters and expected types |
| Native function calling | API-level support where calls come back as separate structured items rather than inside the text |
| Strict mode | An option such as strict true in OpenAI that makes the arguments always match the parameter schema |
| Call ID | An identifier the API gives each call so you can send the matching result back |
| Function result | The output of your code sent back to the model so it can write the final answer |

### 3.2 Fundamental principles

A function schema defining name parameters and types lets the model generate a structured call with a function name plus JSON arguments. The application parses and executes it. Then comes the step beginners often miss: the result goes back to the model as a new message and the model uses it to write the final answer. Function calling is a loop not a single request.

![A function schema with name parameters and types letting the model generate a structured call producing JSON output with function name and arguments parsed and executed by the application](../images/function-calling/1785795686497-521242503.png)

*This schema-to-execution pipeline is exactly what makes function calling reliable and precise in contrast to loosely parsed free text.*

### 3.3 Important components

- A function schema precisely defining name description parameters and expected argument types.
- The model's generated function call produced as a structured item with a name JSON arguments and a call ID.
- Application code that validates and executes the call safely.
- A follow up request that sends the function result back so the model can answer the user.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a precise schema for each available function including name description parameters and types.
> - Provide these schemas to the model alongside the user's request.
> - The model either answers directly or returns one or more structured function calls.
> - Validate each call in application code and execute the actual function safely.
> - Send each result back with its call ID and let the model write the final answer.

### 4.2 Internal processing

Function calling support can come as a native API feature which is the most reliable option or through prompt-based simulation where you ask the model to print JSON and parse it yourself. Native support works because models are trained on many examples of tool definitions and calls and the provider places your schemas in a special part of the context. With strict mode the provider also applies constrained decoding so the arguments always match the schema.

![Function calling support including native API feature the most reliable and prompt-based simulation less reliable](../images/function-calling/1785795688087-328415499.png)

*This distinction is important: native support where available should generally be preferred over relying on prompt instructions alone to produce structured calls.*

### 4.3 Data flow

The data flow has two round trips. First request: user message plus tool definitions go to the model and a function call comes back. Your code runs the function. Second request: the original messages plus the call plus its output go back and a normal text answer comes out. A model can also return several calls in one turn and you send all of their results back together.

![Tool calling covered earlier in this module having function calling be the precise mechanism implementing it](../images/function-calling/1785795689654-274455141.png)

*This relationship closes the loop on this module showing exactly how the tool calling concept introduced at the start gets implemented concretely through function calling.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The application sits between the model and the real functions. It sends tool definitions keeps a registry that maps function names to real code validates every generated call and catches errors. When a malformed or unknown call arrives validation stops it and an error message can be sent back to the model so it can try again.

![A malformed function call generated with validation catching it before execution](../images/function-calling/1785795691238-550731375.png)

*This validation step is exactly what keeps function calling safe and reliable even when a model occasionally produces an imperfect call.*

### 5.2 Component interaction

- Function calling is the precise technical mechanism behind tool calling which is the next lesson in the Structured Outputs module.
- It also returns in the OpenAI APIs and Google Gemini APIs modules with provider specific details and in the Function Calling and Tool Calling module later in this category.
- In the Agentic RAG module it is the mechanism that lets a model decide when to search plan retrieval and route queries.

### 5.3 Scalability considerations

Native function calling adds some input tokens because every tool definition is sent with every request. With dozens of tools this cost and the risk of the model picking the wrong tool both grow so large systems send only the tools relevant to the current step.

### 5.4 Where it fits in production

Function calling fits into every production assistant or agent that reads live data or takes actions. Typical tools are order lookups database queries search calendar booking and payments with the risky ones gated behind confirmation.

---

## 6. Examples

### 6.1 Beginner example

Defining a simple function schema and testing whether a model reliably generates a valid correctly structured call.

The code below fakes three calls a model might return and shows how a small registry validates and runs them. It needs no API key.

```python
import json
from jsonschema import Draft202012Validator, ValidationError

def get_weather(city, unit="celsius"):
    fake = {"Bengaluru": 24, "Delhi": 31}
    return {"city": city, "temperature": fake.get(city), "unit": unit}

TOOLS = {
    "get_weather": {
        "function": get_weather,
        "schema": {
            "type": "object",
            "properties": {
                "city": {"type": "string"},
                "unit": {"enum": ["celsius", "fahrenheit"]},
            },
            "required": ["city"],
            "additionalProperties": False,
        },
    }
}

def run_call(call):
    tool = TOOLS.get(call["name"])
    if tool is None:
        return {"error": f"unknown function {call['name']}"}
    args = json.loads(call["arguments"])
    try:
        Draft202012Validator(tool["schema"]).validate(args)
    except ValidationError as e:
        return {"error": e.message}
    return tool["function"](**args)

model_calls = [
    {"name": "get_weather", "arguments": '{"city": "Bengaluru"}'},
    {"name": "get_weather", "arguments": '{"city": "Delhi", "unit": "kelvin"}'},
    {"name": "book_flight", "arguments": '{"to": "Goa"}'},
]
for call in model_calls:
    print(run_call(call))

```

Output:

```text
{'city': 'Bengaluru', 'temperature': 24, 'unit': 'celsius'}
{'error': "'kelvin' is not one of ['celsius', 'fahrenheit']"}
{'error': 'unknown function book_flight'}
```

### 6.2 Intermediate example

Comparing native function calling reliability against a prompt-based simulation approach on the same set of tasks.

Without native support you would ask the model to print JSON and parse it yourself. The replies below are typical and two of three break json.loads.

```python
import json

free_text_replies = [
    '{"name": "search_documents", "arguments": {"query": "refund time"}}',
    'Sure! Here is the call: {"name": "search_documents", "arguments": {"query": "refund time"}}',
    "{'name': 'search_documents', 'arguments': {'query': 'refund time'}}",
]

for reply in free_text_replies:
    try:
        call = json.loads(reply)
        print("parsed:", call["name"])
    except json.JSONDecodeError as e:
        print("failed:", e.msg)

```

Output:

```text
parsed: search_documents
failed: Expecting value
failed: Expecting property name enclosed in double quotes
```

Native function calling removes this whole class of failure because the call arrives as a separate structured item.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A food delivery support bot gets the message 'Where is my order 4521?'. The model returns a call to get_order_status with order_id 4521. The backend checks that the order belongs to the logged in user fetches the status and sends it back. The model then replies 'Your order is 10 minutes away.' The model never touches the database directly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of native function calling with the OpenAI Responses API including the step that sends the result back. It needs an API key so run it on your own machine.

```python
import json
from openai import OpenAI

client = OpenAI()

def search_documents(query, top_k=3):
    docs = ["Refunds are processed in 5 to 7 working days.", "UPI refunds usually reach the account within 48 hours."]
    return docs[:top_k]

tools = [
    {
        "type": "function",
        "name": "search_documents",
        "description": "Search the company help centre and return the most relevant passages.",
        "parameters": {
            "type": "object",
            "properties": {
                "query": {"type": "string", "description": "What to search for"},
                "top_k": {"type": ["integer", "null"], "description": "How many passages to return"},
            },
            "required": ["query", "top_k"],
            "additionalProperties": False,
        },
        "strict": True,
    }
]

messages = [{"role": "user", "content": "How long does a UPI refund take?"}]
response = client.responses.create(model="gpt-4.1-mini", input=messages, tools=tools)

messages += response.output
for item in response.output:
    if item.type == "function_call" and item.name == "search_documents":
        args = json.loads(item.arguments)
        result = search_documents(args["query"], args["top_k"] or 3)
        messages.append({"type": "function_call_output", "call_id": item.call_id, "output": json.dumps(result)})

final = client.responses.create(model="gpt-4.1-mini", input=messages, tools=tools)
print(final.output_text)

```

### 7.2 Code explanation

- Each tool has type function a name a description and a JSON Schema for parameters. strict true means every property must be listed in required and additionalProperties must be false so the optional top_k is written as integer or null.
- The first call returns items in response.output. Items of type function_call carry the name the JSON arguments string and a call_id.
- The code appends the model output to the conversation runs the function and adds a function_call_output item with the same call_id.
- The second call sends everything back and the model writes the final answer using the search results.

### 7.3 Best coding practices

- Always validate function call arguments against the schema before executing the actual function.
- Prefer native function calling support over prompt-based simulation whenever the model API provides it.
- Write clear descriptions for every function and parameter because the model chooses tools mostly from those descriptions.
- Return errors to the model as function output rather than crashing so it can correct itself.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The OpenAI Anthropic and Google Gemini SDKs all provide native function calling though each names the fields a little differently.
- Pydantic is commonly used to define parameters as Python classes and generate their JSON Schema.
- jsonschema validates generated arguments in plain Python.

### 8.2 Frameworks

Agent frameworks such as LangChain LangGraph and the OpenAI Agents SDK wrap native function calling so you can turn a Python function into a tool with a decorator.

### 8.3 Tools

Schema validation tools help confirm function calls match their defined schema before execution.

### 8.4 When to use each

Always prefer native function calling when the model API supports it reserving prompt-based simulation only for models without this native support.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a precise reliably parseable structured mechanism for tool use.
- Native support significantly reduces the risk of malformed or ambiguous calls compared to free-text parsing.

### 9.2 Drawbacks

- A model can occasionally generate a call with incorrect argument values even if the structure itself is valid.
- Not every model or API provides equally robust native function calling support.

### 9.3 Trade-offs

Function calling trades minimal added overhead for dramatically more reliable structured tool interactions compared to free-text approaches.

### 9.4 Common mistakes

- Not validating function call arguments before execution risking incorrect or unsafe calls.
- Relying on prompt-based simulation when native function calling support was actually available.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always prefers native function calling support and validates every call against its schema before execution.

### 10.2 Optimization techniques

Keep function schemas precise and well-documented improving the reliability of the model's generated calls.

### 10.3 Performance recommendations

Monitor function call success and validation failure rates refining schemas where the model frequently struggles.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini API supports function calling with function declarations and can return several calls in parallel.

### 11.2 OpenAI

OpenAI introduced function calling in its API in June 2023 and later added strict mode so arguments always match the schema.

### 11.3 Meta

Meta's Llama 3.1 and later models were trained for tool calling and their model cards document the prompt format for custom JSON tool calls.

### 11.4 Anthropic

Anthropic's Claude API calls this tool use. Tools are defined with an input_schema and the model replies with tool_use blocks that your code answers with tool_result blocks.

### 11.5 Amazon

Amazon Bedrock's Converse API offers a common tool use interface across the models it hosts.

### 11.6 Microsoft

Microsoft offers function calling through Azure OpenAI and its Semantic Kernel framework turns plain functions into tools a model can call.

### 11.7 Production architecture

A typical production system keeps a registry of allowed functions validates every call checks user permissions inside each function and logs calls and results for auditing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a function calling system with schema validation and test its reliability against malformed inputs.

### 12.2 Step-by-step implementation

1. Define a precise function schema for a simple tool such as a search function.
2. Implement native function calling using this schema with a language model API.
3. Add validation logic checking generated calls against the schema before execution.
4. Test with a variety of requests and confirm validation correctly catches any malformed calls.

### 12.3 Production-ready approach

A production-ready approach uses native function calling wherever available validates every call rigorously and monitors call success rates continuously.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not validating function call arguments before execution risking incorrect or unsafe function calls running unchecked.

### 13.2 Debugging techniques

If a function call fails or misbehaves inspect the exact generated arguments against the expected schema to find the mismatch.

### 13.3 Monitoring

Monitor function call validation failure rates catching schemas or prompts that consistently produce malformed calls.

### 13.4 Logging

Log every function call including its arguments and execution result providing full traceability for debugging.

### 13.5 Security

Validate and sandbox every function call carefully especially for functions capable of sensitive or destructive actions.

### 13.6 Cost optimization

Native function calling reduces wasted retries from malformed calls directly improving overall cost efficiency compared to unreliable free-text parsing.

---

## 14. Summary

### 14.1 Key takeaways

- Function calling is the mechanism where a model returns a structured call that application code executes and then answers using the result.
- Native function calling with strict schemas is far more reliable than prompt-based simulation.
- Every call should be validated against its schema and checked for permissions before execution.

### 14.2 Important points to remember

- Always prefer native function calling support when the model API provides it.
- Validate function call arguments rigorously before execution.
- Send every result back with its call ID so the model can finish the answer.

### 14.3 Quick revision

Function calling lets a model request an action with a function name and JSON arguments. Your code validates and runs it and sends the result back so the model can answer. It powers tool calling assistants and agents across the rest of this course.

