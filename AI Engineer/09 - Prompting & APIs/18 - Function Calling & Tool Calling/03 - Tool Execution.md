# Tool Execution

*AI Engineer › Prompting & APIs › Function Calling & Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/tool-execution

The previous lesson covered function schemas precisely defining a tool's expected input. This lesson covers tool execution the step where the requested action actually happens and produces a real result.

![A model's tool call request name and input actually run by tool execution resulting in a real result returned back into the conversation](../images/tool-execution/1785913932715-681700087.png)

*This is exactly what tool execution does: taking a model's tool call request and actually running it to produce a real result.*

---

## 1. Introduction

### 1.1 What is it?

Tool execution is the step where your application runs the real function behind a tool call and sends the result back to the model. The model only produced a request: a tool name a call id and arguments. Your code parses those arguments validates them runs the function catches any error and returns the output in the exact format the provider expects so the model can finish its answer.

### 1.2 Why does it exist?

A model cannot touch your database call your payment gateway or read a file. It can only produce text that asks for those things. Something has to turn that request into a real action and the result into a message the model can read. That something is your tool execution code and it is where reliability and security are decided.

### 1.3 Why should you learn it?

This completes the cycle started by tool definition and function schemas. Most real bugs in tool calling apps live here: arguments that do not parse functions that throw slow APIs that hang and results sent back with the wrong id. Writing a solid execution layer once lets every tool you add later behave safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A request slip submitted to a warehouse only matters once someone actually pulls the item from the shelf. Tool execution is that real physical step not just the request itself.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery support bot passed the model's arguments straight into its order service. When the model sent orderId instead of order_id the function raised a KeyError and the whole chat request returned a 500 error. Wrapping execution so every failure becomes a clear error message sent back to the model fixed this. The model then asked the customer for the order id or retried with the right field.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Function schemas covered in the previous lesson define what input should look like. Tool execution is the step that actually uses that validated input to run something real.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool call | The model's request with a tool name arguments and a call id |
| Call id | The id that links a result to its request. OpenAI calls it call_id and Anthropic calls it tool_use id |
| Dispatcher | Code that maps a tool name to the real Python function that implements it |
| Execution result | The output of the function sent back to the model as a string usually JSON |
| Execution error | A failure while parsing validating or running the tool. It is also sent back so the model can react |
| Tool result message | The message carrying the output: function_call_output in the OpenAI Responses API and a tool_result block in Anthropic |

### 3.2 Fundamental principles

A tool call alone is a request that has not run. Execution is where the action actually happens. Two principles guide it. First never trust the arguments because the model can send wrong types missing fields or values a user tricked it into. Second never let a tool failure crash the conversation. Catch it and return it as data so the model can explain the problem or try again.

![Tool call alone being a request that has not actually been run yet compared with tool execution being the requested action actually happening and producing a result](../images/tool-execution/1785913934913-627094191.png)

*This comparison shows exactly what tool execution adds: the real action itself not just the request for it.*

### 3.3 Important components

- A dispatcher that maps each allowed tool name to one function and rejects unknown names.
- Argument parsing and validation with json.loads and a schema or Pydantic model.
- The function call itself wrapped with a timeout and error handling.
- Result formatting that turns output or errors into a short JSON string.
- A tool result message that echoes the call id so the provider can match it to the request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send the user message and tool definitions to the model.
> - Read the response. If it contains tool calls collect each name arguments and call id.
> - For each call validate the arguments and run the matching function with a timeout.
> - Append the model's tool call and a tool result message with the same call id to the conversation.
> - Call the model again with the updated conversation so it can use the results.
> - Repeat until the model replies with plain text and no more tool calls.

### 4.2 Internal processing

The provider does not remember that your code still owes it a result. On the second request you send the full conversation again: the user message the model's tool call item and your result item. With the OpenAI Responses API you append the function_call items from response.output and then a function_call_output with the same call_id. With Anthropic you append the assistant message that contains the tool_use block and then a user message with a tool_result block whose tool_use_id matches and which sets is_error to true when the tool failed. A model may also request several tools in one turn and you must return a result for every one of them.

![Receiving the model tool call request validating the requested input against the schema running the actual underlying function returning the real result back into the conversation](../images/tool-execution/1785913936617-546624127.png)

*This flow is exactly the practical process behind turning a model's tool call request into a genuine result.*

### 4.3 Data flow

Arguments flow from the model to your dispatcher as a JSON string or dictionary. They pass through validation then into the real function. The function's output or error flows back as a string inside a tool result message. Keep results short and relevant. Return the five fields the model needs and not a 200 KB API response because everything you send back costs input tokens on the next call.

![Key tool execution concerns including input validation checking the request before running it error handling managing what happens if execution fails and result formatting returning output the model can use](../images/tool-execution/1785913938233-4960914.png)

*Recognizing these concerns together is exactly what a developer needs to implement tool execution reliably.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing to actually perform a model-requested action receives the tool call and validates its input. The underlying function is executed with the validated input and the real result is returned to the model to finish the answer.

![An application needing to actually perform a model-requested action model tool call received and its input validated underlying function executed with the validated input real result returned to the model to finish the answer](../images/tool-execution/1785913940009-522561796.png)

*This end-to-end view is exactly how tool execution fits into a real application turning a model's request into a genuine action.*

### 5.2 Component interaction

- The next lesson covers multi-tool workflows where several tool calls are chained or run together.
- This builds on tool definition and function schemas from earlier in this module.
- It uses the error handling ideas from the Error Handling lesson in the API Request and Response module.
- The Retry Strategies lesson later in this module covers what to do when a tool or a tool call keeps failing.

### 5.3 Scalability considerations

Tool latency adds directly to response time because the model waits for every result. Run independent calls in parallel with a thread pool or asyncio. Put a timeout on every external call. A timeout only stops waiting. The work may still finish in the background so tools that change data should be idempotent as covered in the Idempotency lesson.

### 5.4 Where it fits in production

Production applications implement tool execution for every defined tool connecting a model's request to genuinely useful real-world actions.

---

## 6. Examples

### 6.1 Beginner example

A calculator tool that never uses eval and turns every failure into an error message. This code runs as is.

```python
import json
import operator

OPERATIONS = {"add": operator.add, "subtract": operator.sub,
              "multiply": operator.mul, "divide": operator.truediv}


def calculate(operation, a, b):
    if operation not in OPERATIONS:
        raise ValueError(f"operation must be one of {sorted(OPERATIONS)}")
    if operation == "divide" and b == 0:
        raise ValueError("cannot divide by zero")
    return OPERATIONS[operation](a, b)


def run_calculator(arguments_json):
    try:
        args = json.loads(arguments_json)
        result = calculate(args["operation"], float(args["a"]), float(args["b"]))
        return json.dumps({"result": result})
    except (json.JSONDecodeError, KeyError, ValueError, TypeError) as err:
        return json.dumps({"error": f"{type(err).__name__}: {err}"})


print(run_calculator('{"operation": "multiply", "a": 1299, "b": 3}'))
print(run_calculator('{"operation": "divide", "a": 10, "b": 0}'))
print(run_calculator('{"operation": "power", "a": 2, "b": 8}'))
print(run_calculator('{"operation": "add", "a": 5'))

```

Output:

```text
{"result": 3897.0}
{"error": "ValueError: cannot divide by zero"}
{"error": "ValueError: operation must be one of ['add', 'divide', 'multiply', 'subtract']"}
{"error": "JSONDecodeError: Expecting ',' delimiter: line 1 column 28 (char 27)"}

```

All four calls return valid JSON. The model receives either a result or a clear error and the program never crashes. Using eval on model output would let a crafted message run any Python code on your server.

### 6.2 Intermediate example

The full request execute and respond loop with the OpenAI Responses API. It needs an API key so it is shown for reading. The final printed answer should say that order OD1001 is out for delivery and arriving today by 7 pm.

```python
import json
from openai import OpenAI

client = OpenAI()

tools = [{
    "type": "function",
    "name": "get_order_status",
    "description": "Get the delivery status of one order by its order id.",
    "parameters": {
        "type": "object",
        "properties": {"order_id": {"type": "string", "description": "Order id such as OD1001"}},
        "required": ["order_id"],
        "additionalProperties": False,
    },
    "strict": True,
}]

ORDERS = {"OD1001": "Out for delivery, arriving today by 7 pm"}


def get_order_status(order_id):
    if order_id not in ORDERS:
        return {"error": f"No order found with id {order_id}"}
    return {"order_id": order_id, "status": ORDERS[order_id]}


conversation = [{"role": "user", "content": "Where is my order OD1001?"}]
response = client.responses.create(model="gpt-5-mini", input=conversation, tools=tools)

conversation += response.output
for item in response.output:
    if item.type == "function_call" and item.name == "get_order_status":
        args = json.loads(item.arguments)
        result = get_order_status(**args)
        conversation.append({
            "type": "function_call_output",
            "call_id": item.call_id,
            "output": json.dumps(result),
        })

final = client.responses.create(model="gpt-5-mini", input=conversation, tools=tools)
print(final.output_text)

```

The important line is the function_call_output item with the same call_id as the request. Without it the second request fails because the provider sees a tool call with no result. With Anthropic the same loop appends a tool_result block with tool_use_id inside a user message.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Both OpenAI and Anthropic document this client side execution loop in their tool calling guides. The provider never runs your custom functions. Anthropic's docs also describe returning is_error true in a tool_result so the model knows a tool failed and can tell the user or retry. Agent frameworks such as LangGraph wrap exactly this loop in a ready made tool node.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a reusable execution layer: a registry of tools each with a Pydantic argument model and a dispatcher that validates runs with a timeout and always returns a dictionary with ok and either result or error.

```python
import json
import time
from concurrent.futures import ThreadPoolExecutor, TimeoutError as ToolTimeout

from pydantic import BaseModel, ValidationError

ORDERS = {"OD1001": "shipped", "OD1002": "out for delivery"}


class OrderStatusArgs(BaseModel):
    order_id: str


class TrackingArgs(BaseModel):
    order_id: str


def get_order_status(order_id):
    if order_id not in ORDERS:
        raise LookupError(f"no order with id {order_id}")
    return {"order_id": order_id, "status": ORDERS[order_id]}


def get_courier_tracking(order_id):
    time.sleep(3)
    return {"order_id": order_id, "courier": "Delhivery"}


TOOLS = {
    "get_order_status": (get_order_status, OrderStatusArgs),
    "get_courier_tracking": (get_courier_tracking, TrackingArgs),
}
pool = ThreadPoolExecutor(max_workers=4)


def execute_tool_call(name, arguments_json, timeout_s=1.0):
    if name not in TOOLS:
        return {"ok": False, "error": f"unknown tool {name}"}
    func, args_model = TOOLS[name]
    try:
        args = args_model.model_validate_json(arguments_json)
    except ValidationError as err:
        first = err.errors()[0]
        return {"ok": False, "error": f"invalid arguments: {first['loc'][0]} {first['msg']}"}
    future = pool.submit(func, **args.model_dump())
    try:
        return {"ok": True, "result": future.result(timeout=timeout_s)}
    except ToolTimeout:
        return {"ok": False, "error": f"{name} timed out after {timeout_s} seconds"}
    except Exception as err:
        return {"ok": False, "error": f"{type(err).__name__}: {err}"}


calls = [
    ("get_order_status", '{"order_id": "OD1001"}'),
    ("get_order_status", '{"order_id": "OD9999"}'),
    ("get_order_status", '{"orderId": "OD1001"}'),
    ("cancel_order", '{"order_id": "OD1001"}'),
    ("get_courier_tracking", '{"order_id": "OD1002"}'),
]
for name, arguments in calls:
    print(f"{name:<21}", json.dumps(execute_tool_call(name, arguments)))
pool.shutdown(wait=False, cancel_futures=True)

```

Output:

```text
get_order_status      {"ok": true, "result": {"order_id": "OD1001", "status": "shipped"}}
get_order_status      {"ok": false, "error": "LookupError: no order with id OD9999"}
get_order_status      {"ok": false, "error": "invalid arguments: order_id Field required"}
cancel_order          {"ok": false, "error": "unknown tool cancel_order"}
get_courier_tracking  {"ok": false, "error": "get_courier_tracking timed out after 1.0 seconds"}

```

### 7.2 Code explanation

- TOOLS maps each allowed name to its function and argument model so the model can never run anything outside this list.
- model_validate_json parses and validates the arguments in one step and a wrong key such as orderId becomes a clear invalid arguments error.
- The function runs in a thread pool so future.result with a timeout can stop waiting for a slow tool. The slow courier tool takes 3 seconds and is reported as timed out after 1 second.
- Any exception inside a tool is caught and returned as data so the conversation continues.
- The dictionary returned is what you would json.dumps into a function_call_output or tool_result message.

### 7.3 Best coding practices

- Validate every argument before running a tool since model output is untrusted.
- Return errors as tool results with a clear message instead of raising them to the user.
- Put a timeout on every tool that calls a network service.
- Always return a result for every call id in the response including failed ones.
- Trim large outputs before sending them back to save tokens.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic and jsonschema for validating arguments before execution.
- The openai and anthropic SDKs for reading tool calls and sending function_call_output or tool_result messages.
- concurrent.futures and asyncio from the Python standard library for timeouts and parallel calls.

### 8.2 Frameworks

LangGraph's ToolNode LangChain agents and the OpenAI Agents SDK run this loop for you: they dispatch tool calls run them and append results. The MCP client libraries do the same for tools hosted on MCP servers. Understanding the manual loop makes these frameworks much easier to debug.

### 8.3 Tools

Tracing tools such as LangSmith Langfuse and OpenTelemetry based observability tools record each tool call its arguments its duration and its result which is the first place to look when an agent behaves oddly.

### 8.4 When to use each

Write the loop yourself for one or two tools or when you need full control. Use a framework when you have many tools multi step agents or need features like parallel execution and tracing out of the box.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tool execution is what actually connects a model's request to a real useful action.
- Proper validation and error handling make tool execution reliable even with imperfect model-generated input.

### 9.2 Drawbacks

- A slow underlying function directly slows down the entire conversation.
- Poor error handling can cause a single failed tool execution to break the whole interaction.

### 9.3 Trade-offs

Tool execution trades some added validation and error handling complexity for genuinely reliable real-world action.

### 9.4 Common mistakes

- Executing a tool without validating its input first risking a crash on malformed input.
- Not handling execution errors gracefully breaking the conversation instead of returning a clear error.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice validates every tool call before execution and returns a clear structured error whenever execution fails.

### 10.2 Optimization techniques

Keep tool execution as fast as possible since it directly adds to the overall response time of the conversation.

### 10.3 Performance recommendations

Set a reasonable timeout for tool execution avoiding a single slow tool call from stalling the whole conversation indefinitely.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's function calling guide shows the client running the function and returning a function_call_output item linked by call_id.

### 11.2 Anthropic

Anthropic's tool use documentation shows the client returning tool_result blocks linked by tool_use_id with an optional is_error flag.

### 11.3 Google

The Gemini API returns a function call part and the client sends back a function response part with the result before the model continues.

### 11.4 LangGraph

LangGraph provides a prebuilt ToolNode that executes the tool calls in the last model message and appends ToolMessage results.

### 11.5 OpenAI Agents SDK

The OpenAI Agents SDK turns Python functions into tools and runs the execution loop including feeding errors back to the model.

### 11.6 Model Context Protocol

With MCP the client forwards a tool call to an MCP server which executes it and returns content plus an isError flag.

### 11.7 Production architecture

A typical production architecture validates every tool call executes the real underlying function with proper error handling and returns a clear result or error to the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an execution layer for an order support bot with three tools that validates arguments enforces timeouts and never crashes.

### 12.2 Step-by-step implementation

1. Create a TOOLS registry with get_order_status get_refund_status and cancel_order each with a Pydantic argument model.
2. Write execute_tool_call that handles unknown names bad JSON validation errors exceptions and timeouts.
3. Test it with good calls and every kind of bad call from section 7.1.
4. If you have an API key plug it into the loop from example 6.2 and ask questions that need one two or no tools.
5. Make cancel_order ask for confirmation by returning a needs_confirmation result instead of cancelling directly.

### 12.3 Production-ready approach

A production-ready approach validates every tool call sets reasonable execution timeouts and returns clear structured results or errors.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are forgetting json.loads on OpenAI arguments sending a result with the wrong call id or missing a result when the model asked for two tools in one turn. Each of these makes the next API request fail with a validation error.

### 13.2 Debugging techniques

When tool execution fails unexpectedly check whether the input was properly validated before the underlying function ran.

### 13.3 Monitoring

Monitor tool execution success rate and latency especially for tools calling external systems that can be slow or unreliable.

### 13.4 Logging

Log every tool execution attempt its input and its result or error supporting debugging of unexpected behavior.

### 13.5 Security

Treat model generated arguments as untrusted. Never pass them to eval shell commands or raw SQL. Check that the logged in user is allowed to act on the given order or account inside the tool itself. Ask for human confirmation before irreversible actions such as payments or deletions.

### 13.6 Cost optimization

Every tool result is sent back as input tokens. Return only the fields the model needs and cut long lists. Avoid retrying a tool that fails for a permanent reason such as a missing order because each retry is another model call.

---

## 14. Summary

### 14.1 Key takeaways

- Tool execution is your code running the real function after the model requests it.
- Validate arguments run with a timeout and turn every failure into a tool result.
- Send results back with the matching call id and call the model again.
- Keep results short and never let a tool error crash the conversation.

### 14.2 Important points to remember

- Always validate tool input before executing it.
- Handle execution errors gracefully with clear structured error messages.
- The next lesson covers multi-tool workflows coordinating several tools together.

### 14.3 Quick revision

Tool execution validates a model's tool call and actually runs the real underlying function returning a genuine result back into the conversation. The next lesson covers multi-tool workflows coordinating several tools together.

