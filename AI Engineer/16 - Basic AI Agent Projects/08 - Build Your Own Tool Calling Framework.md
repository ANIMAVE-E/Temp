# Build Your Own Tool Calling Framework

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-tool-calling-framework

A language model can write text but it cannot check a real order status read a real file or run a real calculation on its own.

Tool calling closes that gap. The model produces a structured request naming a tool and its arguments and something on your side has to safely turn that into an actual function call.

This project builds that something from scratch: a tool registry that knows every function the model may call and a dispatcher that maps a requested name and arguments to the real Python function behind it.

Every code block on this page is real tested Python. This is the actual mechanism a production AI application uses to let a model take real action not just a diagram of the idea.

![A model requests a tool call producing a tool name and arguments. A dispatcher looks up the matching function in the tool registry calls the real Python function and returns the result to the model](images/build-your-own-tool-calling-framework/1786047373865-590201468.png)

*What this project builds: a name and arguments in a real function call out.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A team wants their support assistant to look up a real order status instead of guessing. They describe an order lookup function to the model and let it decide when to use it.
> 
> The model replies with a request to call get_order_status with an order ID. Nothing happens automatically. Something in the application has to read that request find the actual Python function and call it with the right arguments.
> 
> Wire that badly and either the wrong function runs the arguments do not match what the function expects or a malformed request crashes the whole request handler.

A tool registry and a dispatcher fix this once for every tool the assistant ever gets. Add a new tool by registering it and the same dispatch logic handles it exactly like every other one.

Without that layer every new tool means new custom glue code and every model request has to be trusted blindly instead of checked before anything runs.

This project builds the registry and dispatcher from the ground up with real Python functions so the mechanism underneath any tool-calling AI application is no longer a mystery.

---

## 2. Core Concepts

Tool calling always has the same shape no matter which model provider is involved. The model never runs code itself it only ever produces a request.

That request names a tool and supplies arguments both as plain data usually JSON. Your application reads that data and decides what to do with it.

A tool registry is the lookup table that makes this possible. It maps a tool's name to the real function that should run plus what arguments that function expects.

A dispatcher sits on top of the registry. It takes a requested name and arguments checks them against what is registered and only then calls the real function.

Between the registry and the dispatcher a model can never run arbitrary code. It can only trigger functions someone explicitly registered ahead of time.

- Tool registry: the lookup table from a tool's name to its real function and expected arguments.
- Dispatcher: the piece that validates a requested call and safely runs the matching function.
- Schema or signature: the description of a tool's expected arguments read from the function itself.
- Argument validation: checking a request is complete and correctly typed before anything runs.
- Tool errors: a clear structured error sent back to the model instead of a raw crash.
- Parallel tool calls: a single model turn requesting more than one tool call at once.

### 2.1 The tool registry

![A real Python function is registered under a name its expected parameters are stored alongside it and both end up in the tool registry](images/build-your-own-tool-calling-framework/1786047375966-331832240.png)

*Registering a function is the only setup a new tool ever needs.*

### 2.2 The dispatcher and its errors

![When the model sends a tool call the dispatcher checks whether the name is found in the registry and whether the arguments are complete running the function only if both checks pass and returning a clear error otherwise](images/build-your-own-tool-calling-framework/1786047377608-239314317.png)

*Every failure path returns a message never a crash.*

```python
TOOLS = {}


def tool(func):
    """Decorator that registers a function under its own name."""
    TOOLS[func.__name__] = func
    return func


def dispatch(name, arguments):
    """Map a requested tool name and arguments to a real function call."""
    if name not in TOOLS:
        return {"error": f"no tool named '{name}'"}
    return {"result": TOOLS[name](**arguments)}


if __name__ == "__main__":
    @tool
    def add(a, b):
        return a + b

    @tool
    def greet(name):
        return f"Hello, {name}!"

    print(dispatch("add", {"a": 2, "b": 3}))
    print(dispatch("greet", {"name": "Maya"}))
    print(dispatch("subtract", {"a": 5, "b": 1}))

# Output:
# {'result': 5}
# {'result': 'Hello, Maya!'}
# {'error': "no tool named 'subtract'"}

```

---

## 3. How It Works

### 3.1 Dispatching a tool call step by step

> 💡 **Step-by-step workflow**
> 
> - Register every callable function under a name in the tool registry.
> - The model sees the list of available tools and their expected arguments.
> - The model decides to call one producing a name and arguments as structured data.
> - The dispatcher checks the arguments are complete before running anything.
> - If they are the real function runs and its result comes back. If not a clear error goes back instead.

![A function is registered with a name the model sees it as an available tool and requests a call. The dispatcher checks the arguments are complete then either executes the function or returns an error and the outcome is returned as a message](images/build-your-own-tool-calling-framework/1786047379249-729658345.png)

*The dispatcher never lets an incomplete request reach a real function.*

### 3.2 Handling a missing tool or bad arguments

A model can ask for a tool that was never registered misspell a tool name or leave out an argument a function actually needs. None of that should ever crash the dispatcher.

The fix is to check before calling. Look up the name first compare the given arguments against the function's real parameters and only call the function once both checks pass.

Anything the function itself raises still needs catching since even a valid call can fail for a reason the dispatcher cannot predict in advance like dividing by zero.

```python
import inspect


TOOLS = {}


def tool(func):
    TOOLS[func.__name__] = func
    return func


def dispatch(name, arguments):
    """Validate a tool call before running it, and return a clear error
    for a missing tool or missing or unexpected arguments."""
    if name not in TOOLS:
        return {"error": f"no tool named '{name}'"}

    func = TOOLS[name]
    sig = inspect.signature(func)
    expected = set(sig.parameters.keys())
    given = set(arguments.keys())

    missing = expected - given
    if missing:
        return {"error": f"missing arguments for '{name}': {sorted(missing)}"}

    unexpected = given - expected
    if unexpected:
        return {"error": f"unexpected arguments for '{name}': {sorted(unexpected)}"}

    try:
        return {"result": func(**arguments)}
    except Exception as exc:
        return {"error": f"'{name}' raised: {exc}"}


if __name__ == "__main__":
    @tool
    def divide(a, b):
        return a / b

    print(dispatch("divide", {"a": 10, "b": 2}))
    print(dispatch("divide", {"a": 10}))
    print(dispatch("divide", {"a": 10, "b": 2, "extra": 1}))
    print(dispatch("divide", {"a": 10, "b": 0}))
    print(dispatch("multiply", {"a": 2, "b": 3}))

# Output:
# {'result': 5.0}
# {'error': "missing arguments for 'divide': ['b']"}
# {'error': "unexpected arguments for 'divide': ['extra']"}
# {'error': "'divide' raised: division by zero"}
# {'error': "no tool named 'multiply'"}

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A user talks to a chat application that passes the conversation to a model. The model decides on a tool call that goes to a dispatcher and tool registry that only ever reaches sandboxed functions that touch the real backend with results flowing back to the application](images/build-your-own-tool-calling-framework/1786047380845-871069235.png)

*The model never touches the backend directly only sandboxed functions do.*

### 4.2 Sandboxing what a tool is allowed to touch

A registered function is still real code with real access to whatever it was written to touch. If a file-reading tool can reach any path on disk a model that hallucinates the wrong path can read something it never should.

Sandboxing means a tool's own code enforces its boundary not just good intentions. A file tool should refuse any path outside one allowed directory regardless of what the model asked for.

The same idea applies everywhere: a database tool should only run the queries it was built for and a tool that sends messages should never be wired to anything destructive without a separate confirmation step.

```python
import os


ALLOWED_DIR = os.path.abspath("./sandbox_files")


def read_file(path):
    """A tool the model can call, restricted to one directory so a
    model-provided path can never read anything outside it."""
    full_path = os.path.abspath(os.path.join(ALLOWED_DIR, path))
    if not (full_path == ALLOWED_DIR or full_path.startswith(ALLOWED_DIR + os.sep)):
        raise PermissionError(f"'{path}' is outside the allowed directory")
    if not os.path.exists(full_path):
        raise FileNotFoundError(f"no file at '{path}'")
    with open(full_path) as f:
        return f.read()


if __name__ == "__main__":
    os.makedirs(ALLOWED_DIR, exist_ok=True)
    with open(os.path.join(ALLOWED_DIR, "notes.txt"), "w") as f:
        f.write("sandboxed content")

    print("reading notes.txt:", read_file("notes.txt"))

    try:
        read_file("../../etc/passwd")
    except PermissionError as exc:
        print("blocked:", exc)

    try:
        read_file("missing.txt")
    except FileNotFoundError as exc:
        print("blocked:", exc)

# Output:
# reading notes.txt: sandboxed content
# blocked: '../../etc/passwd' is outside the allowed directory
# blocked: no file at 'missing.txt'

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A coding assistant needs to run a project's test suite. It is given a run_tests tool that shells out to pytest inside the project directory nothing else.
> 
> The model requests run_tests with no arguments. The dispatcher checks the request finds a matching zero-argument tool and runs it. The real test output pass or fail comes back as the result.
> 
> The assistant never gets shell access itself. It only ever gets the result of one specific pre-registered command that is exactly what keeps the whole setup safe to use.

The same shape covers wildly different tools. A weather lookup an order status check and a test runner are all just a name a set of arguments and a function that knows what to do with them.

What changes between them is only what the function itself does. The registry and dispatcher code around it stays identical every time.

That is what makes the pattern worth building once. A new tool is a new registered function not a new integration written from scratch.

---

## 6. Code Implementation

The two code blocks below are the baseline: a ToolRegistry class that inspects each function's parameters automatically and a full round trip showing how a dispatched result gets back into a conversation.

Registering a tool needs no separate schema written by hand. The registry reads a function's real parameter names directly from the function itself.

```python
import inspect


class ToolRegistry:
    """Holds every function the model is allowed to call, keyed by name,
    along with the parameters each one expects."""

    def __init__(self):
        self.tools = {}  # name -> {"func": callable, "params": [...]}

    def register(self, func):
        params = list(inspect.signature(func).parameters.keys())
        self.tools[func.__name__] = {"func": func, "params": params}
        return func  # usable as a decorator

    def specs(self):
        """The shape a model would see: name and expected arguments."""
        return [{"name": name, "params": info["params"]} for name, info in self.tools.items()]

    def dispatch(self, name, arguments):
        """Map a tool name and arguments, as requested by the model, to a
        real function call, and return its result."""
        if name not in self.tools:
            return {"error": f"no tool named '{name}'"}

        tool = self.tools[name]
        missing = [p for p in tool["params"] if p not in arguments]
        if missing:
            return {"error": f"missing arguments for '{name}': {missing}"}

        try:
            result = tool["func"](**arguments)
            return {"result": result}
        except Exception as exc:
            return {"error": f"'{name}' raised: {exc}"}


if __name__ == "__main__":
    registry = ToolRegistry()

    @registry.register
    def get_weather(city):
        weather = {"Austin": "91F and sunny", "Seattle": "62F and rainy"}
        return weather.get(city, "unknown city")

    @registry.register
    def add_numbers(a, b):
        return a + b

    print("registered tools:", registry.specs())

    print("\ncall get_weather(Austin):", registry.dispatch("get_weather", {"city": "Austin"}))
    print("call add_numbers(4, 5):", registry.dispatch("add_numbers", {"a": 4, "b": 5}))
    print("call unknown tool:", registry.dispatch("delete_everything", {}))
    print("call with missing arg:", registry.dispatch("add_numbers", {"a": 4}))

# Output:
# registered tools: [{'name': 'get_weather', 'params': ['city']}, {'name': 'add_numbers', 'params': ['a', 'b']}]
#
# call get_weather(Austin): {'result': '91F and sunny'}
# call add_numbers(4, 5): {'result': 9}
# call unknown tool: {'error': "no tool named 'delete_everything'"}
# call with missing arg: {'error': "missing arguments for 'add_numbers': ['b']"}

```

A registry alone only answers whether a call is safe to make. The version below shows the full round trip: a simulated model decision the dispatch and the result appended back to the conversation.

```python
import json


class ToolRegistry:
    def __init__(self):
        self.tools = {}

    def register(self, func):
        self.tools[func.__name__] = func
        return func

    def dispatch(self, name, arguments):
        if name not in self.tools:
            return {"error": f"no tool named '{name}'"}
        try:
            return {"result": self.tools[name](**arguments)}
        except Exception as exc:
            return {"error": f"'{name}' raised: {exc}"}


def run_conversation_turn(registry, messages, model_decides_to_call_tool):
    """The full loop: the model returns a tool call request, the dispatcher
    runs the real function, and the result is appended back as a message
    the model can read on its next turn."""
    tool_call = model_decides_to_call_tool(messages)
    messages.append({"role": "assistant", "tool_call": tool_call})

    outcome = registry.dispatch(tool_call["name"], tool_call["arguments"])
    messages.append({"role": "tool", "name": tool_call["name"], "content": outcome})
    return messages


if __name__ == "__main__":
    registry = ToolRegistry()

    @registry.register
    def get_order_status(order_id):
        orders = {"A100": "shipped", "A101": "processing"}
        if order_id not in orders:
            raise ValueError(f"no such order: {order_id}")
        return orders[order_id]

    def fake_model(messages):
        """Stands in for the model deciding which tool to call. A real
        model would produce this same shape from the user's question."""
        return {"name": "get_order_status", "arguments": {"order_id": "A100"}}

    conversation = [{"role": "user", "content": "Where is order A100?"}]
    conversation = run_conversation_turn(registry, conversation, fake_model)

    for msg in conversation:
        print(json.dumps(msg))

# Output:
# {"role": "user", "content": "Where is order A100?"}
# {"role": "assistant", "tool_call": {"name": "get_order_status", "arguments": {"order_id": "A100"}}}
# {"role": "tool", "name": "get_order_status", "content": {"result": "shipped"}}

```

![A user message goes to the model that returns one or more tool call requests. Each is dispatched independently the results are collected in order appended as tool messages and the model continues the conversation](images/build-your-own-tool-calling-framework/1786047382606-872685520.png)

*A real conversation loop is this same round trip repeated for every tool call.*

A model turn is not always a single tool call. Real providers let the model return several requests at once and each one still needs the exact same dispatch logic underneath.

### 6.1 Going further: dispatching parallel tool calls

When a model asks for the weather and the time for the same city in one turn dispatching each request independently and collecting the results in order keeps the conversation simple to reconstruct.

```python
class ToolRegistry:
    def __init__(self):
        self.tools = {}

    def register(self, func):
        self.tools[func.__name__] = func
        return func

    def dispatch(self, name, arguments):
        if name not in self.tools:
            return {"error": f"no tool named '{name}'"}
        try:
            return {"result": self.tools[name](**arguments)}
        except Exception as exc:
            return {"error": f"'{name}' raised: {exc}"}


def dispatch_all(registry, tool_calls):
    """A model turn can request more than one tool call at once. Dispatch
    each independently and return the results in the same order."""
    results = []
    for call in tool_calls:
        outcome = registry.dispatch(call["name"], call["arguments"])
        results.append({"id": call["id"], **outcome})
    return results


if __name__ == "__main__":
    registry = ToolRegistry()

    @registry.register
    def get_weather(city):
        weather = {"Austin": "91F and sunny", "Seattle": "62F and rainy"}
        return weather.get(city, "unknown city")

    @registry.register
    def get_time(city):
        times = {"Austin": "9:14 AM", "Seattle": "7:14 AM"}
        return times.get(city, "unknown city")

    # A model that wants weather and time for two cities in one turn.
    tool_calls = [
        {"id": "call_1", "name": "get_weather", "arguments": {"city": "Austin"}},
        {"id": "call_2", "name": "get_time", "arguments": {"city": "Austin"}},
        {"id": "call_3", "name": "get_weather", "arguments": {"city": "Seattle"}},
    ]

    for outcome in dispatch_all(registry, tool_calls):
        print(outcome)

# Output:
# {'id': 'call_1', 'result': '91F and sunny'}
# {'id': 'call_2', 'result': '9:14 AM'}
# {'id': 'call_3', 'result': '62F and rainy'}

```

### 6.2 Validating arguments with type hints

Checking that an argument is present catches half the problem. The other half is a value of the wrong type like a string where a number was expected that a plain presence check never notices.

```python
import inspect


def validate_arguments(func, arguments):
    """Check each argument against the function's type hints, not just
    whether it is present, catching a wrong type before the call runs."""
    sig = inspect.signature(func)
    errors = []
    for name, param in sig.parameters.items():
        if name not in arguments:
            errors.append(f"missing '{name}'")
            continue
        expected_type = param.annotation
        if expected_type is inspect.Parameter.empty:
            continue
        if not isinstance(arguments[name], expected_type):
            errors.append(f"'{name}' should be {expected_type.__name__}, got {type(arguments[name]).__name__}")
    return errors


def add(a: int, b: int) -> int:
    return a + b


if __name__ == "__main__":
    print(validate_arguments(add, {"a": 2, "b": 3}))
    print(validate_arguments(add, {"a": 2, "b": "three"}))
    print(validate_arguments(add, {"a": 2}))

# Output:
# []
# ["'b' should be int, got str"]
# ["missing 'b'"]

```

---

## 7. Testing Your Code

A dispatcher is worth testing on its failure paths not just its happy path. Those are exactly the cases a model triggers by accident an unknown tool name or a missing argument.

The tests below use plain assert statements against the ToolRegistry from section 6 covering a successful call an unknown tool a missing argument and an exception raised inside the tool itself.

Every assertion here runs against real dispatch output not a mocked version of it so a change that breaks error handling breaks a test too.

```python
class ToolRegistry:
    def __init__(self):
        self.tools = {}

    def register(self, func):
        self.tools[func.__name__] = func
        return func

    def dispatch(self, name, arguments):
        if name not in self.tools:
            return {"error": f"no tool named '{name}'"}
        try:
            return {"result": self.tools[name](**arguments)}
        except Exception as exc:
            return {"error": f"'{name}' raised: {exc}"}


def run_tests():
    registry = ToolRegistry()

    @registry.register
    def add(a, b):
        return a + b

    @registry.register
    def divide(a, b):
        return a / b

    # A registered tool with correct arguments returns a real result.
    assert registry.dispatch("add", {"a": 2, "b": 3}) == {"result": 5}

    # An unknown tool name returns a clear error, not a crash.
    outcome = registry.dispatch("subtract", {"a": 1, "b": 1})
    assert outcome == {"error": "no tool named 'subtract'"}

    # A missing argument surfaces as a caught error, not a raw traceback.
    outcome = registry.dispatch("add", {"a": 2})
    assert "error" in outcome and "raised" in outcome["error"]

    # An exception inside the tool itself is caught, not propagated.
    outcome = registry.dispatch("divide", {"a": 1, "b": 0})
    assert "error" in outcome and "division by zero" in outcome["error"]

    print("all tests passed")


if __name__ == "__main__":
    run_tests()

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| OpenAI function calling | The API returns a structured tool call in its response with no manual parsing needed | Any project using OpenAI models that need to call real functions |
| Anthropic tool use | The same structured tool call pattern built into the Messages API | Any project using Claude models that need to call real functions |
| LangChain tools | Ready-made registries and dispatch loops plus many built-in tools for common tasks | Skipping the hand-rolled registry once the underlying pattern makes sense |
| Pydantic | Turns a function's parameters into a validated schema automatically | Replacing hand-rolled argument checks with real enforced type validation |

---

## 9. Advantages and Limitations

| Aspect | Strength | Limitation |
|---|---|---|
| Safety | A model can only ever call functions explicitly registered ahead of time | A poorly scoped tool like unrestricted file access is still dangerous even when registered correctly |
| Reuse | The same registry and dispatcher code handles every tool old and new | Every new tool still needs a real function written and tested on its own |
| Debuggability | Errors return as structured messages the model and a developer can both read | A vague tool description still leads the model to pick the wrong tool even with a solid dispatcher |
| Composability | Tools can be combined freely including several in one model turn | More tools available at once makes the model more likely to pick a less relevant one |

---

## 10. Best Practices

- Validate arguments before running anything. A malformed request should fail with a clear error not a stack trace.
- Catch exceptions inside the dispatcher so one broken tool call cannot crash the whole conversation.
- Keep each tool doing one thing. A model calling a smaller clearly named tool makes fewer mistakes than one with five unrelated behaviors.
- Write a real specific description for every tool since the model decides when to call it based on that description alone.
- Never let a tool run something destructive without a confirmation step since a model can call a tool by mistake.
- Sandbox anything that touches the file system a database or the network so a bad argument cannot reach outside its intended scope.

---

## 11. Common Mistakes and How to Avoid Them

Most tool-calling bugs come from trusting the model's request too much either by skipping validation or by letting a tool do more than the model actually asked for.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Calling eval or exec on a model-provided string | Lets arbitrary code run based on model output that is never safe | Only ever call functions that were explicitly registered ahead of time |
| No check for missing arguments before calling the function | A missing argument crashes with a raw Python exception instead of a clear message | Validate arguments in the dispatcher first as shown in section 3.2 |
| Letting one tool's exception crash the whole request | A single bad tool call takes down an otherwise working conversation | Wrap the function call in a try and except inside the dispatcher |

---

## 12. Real Company Usage

Every AI assistant that can look something up send a message or take a real action is running some version of this registry and dispatcher underneath.

Coding assistants that run tests or read files use the exact same pattern just with tools scoped to a codebase instead of a support system or a calendar.

---

## 13. Hands-on Project: Build and Extend It

Build the ToolRegistry class from section 6.1 first and confirm your output matches what is shown on this page before extending it.

- Add a real provider call using OpenAI or Anthropic tool use and pass registry.specs() as the available tools.
- Add a confirmation step for any tool marked destructive before the dispatcher actually runs it.
- Add the type-hint validation from section 6.2 into the dispatcher itself not just as a separate check.
- Add the sandboxing pattern from section 4.2 to any tool that touches the file system.
- Log every dispatched call its arguments and its outcome so tool usage is auditable after the fact.
- Add the parallel dispatch from section 6.1 to a small demo with three or more tool calls in one turn.

![The core registry and dispatcher branches out into five extensions: call logging permission checks async tool support parallel dispatch and type validation](images/build-your-own-tool-calling-framework/1786047384338-243501812.png)

*Every extension sits on top of the same core none of them replace it.*

---

## 14. Production Tips and Debugging

A dispatcher that logs nothing is nearly impossible to debug once it is running inside a real conversation instead of a test script.

Logging the tool name and arguments before a call runs and the outcome after turns a confusing bug report into a few lines you can read directly.

Timing each call matters just as much. A tool that quietly takes seconds to return stalls the whole conversation and logging alone will not surface that without a timestamp.

```python
import logging
import time

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger("tool-dispatch")


class ToolRegistry:
    def __init__(self):
        self.tools = {}

    def register(self, func):
        self.tools[func.__name__] = func
        return func

    def dispatch(self, name, arguments):
        start = time.perf_counter()
        logger.info("dispatching '%s' with %s", name, arguments)
        if name not in self.tools:
            logger.warning("no tool named '%s'", name)
            return {"error": f"no tool named '{name}'"}
        try:
            result = self.tools[name](**arguments)
            elapsed_ms = (time.perf_counter() - start) * 1000
            logger.info("'%s' finished in %.2fms", name, elapsed_ms)
            return {"result": result}
        except Exception as exc:
            logger.error("'%s' raised: %s", name, exc)
            return {"error": f"'{name}' raised: {exc}"}


if __name__ == "__main__":
    registry = ToolRegistry()

    @registry.register
    def slow_lookup(key):
        time.sleep(0.05)
        return f"value for {key}"

    print(registry.dispatch("slow_lookup", {"key": "A100"}))

# Output (timestamps will differ on your machine):
# 2026-08-07 01:43:18,330 INFO dispatching 'slow_lookup' with {'key': 'A100'}
# 2026-08-07 01:43:18,381 INFO 'slow_lookup' finished in 51.13ms
# {'result': 'value for A100'}

```

---

## 15. Performance at Scale

A dispatcher that runs one tool call at a time is fine for a single request but most tool calls spend their time waiting on I/O a network call or a disk read not on CPU work.

Running independent tool calls concurrently using a thread pool for I/O-bound work lets three tool calls finish in about the time one would take on its own.

```python
import time
from concurrent.futures import ThreadPoolExecutor


class ToolRegistry:
    def __init__(self):
        self.tools = {}

    def register(self, func):
        self.tools[func.__name__] = func
        return func

    def dispatch(self, name, arguments):
        return {"result": self.tools[name](**arguments)}


def dispatch_concurrently(registry, tool_calls, max_workers=4):
    """Run independent tool calls in parallel instead of one after another,
    since most tool calls spend their time waiting on I/O, not on CPU."""
    with ThreadPoolExecutor(max_workers=max_workers) as pool:
        futures = [pool.submit(registry.dispatch, c["name"], c["arguments"]) for c in tool_calls]
        return [f.result() for f in futures]


if __name__ == "__main__":
    registry = ToolRegistry()

    @registry.register
    def fetch_price(ticker):
        time.sleep(0.1)  # stands in for a real network call
        prices = {"AAPL": 227.5, "MSFT": 420.1, "GOOG": 178.3}
        return prices.get(ticker, "unknown")

    calls = [
        {"name": "fetch_price", "arguments": {"ticker": "AAPL"}},
        {"name": "fetch_price", "arguments": {"ticker": "MSFT"}},
        {"name": "fetch_price", "arguments": {"ticker": "GOOG"}},
    ]

    start = time.perf_counter()
    results = dispatch_concurrently(registry, calls)
    elapsed = time.perf_counter() - start

    for r in results:
        print(r)
    print(f"three calls finished in about {elapsed:.2f}s (would be about 0.30s run one at a time)")

# Output:
# {'result': 227.5}
# {'result': 420.1}
# {'result': 178.3}
# three calls finished in about 0.10s (would be about 0.30s run one at a time)

```

![Many queued tool calls go through a thread pool dispatch with three workers each running one call concurrently and the results merged back together in order](images/build-your-own-tool-calling-framework/1786047386085-732632798.png)

*Independent tool calls almost never need to wait for each other.*

---

## 16. Frequently Asked Questions

Q: Does the model actually run the function itself?

A: No. The model only produces a request a name and arguments. Your code through the dispatcher is what actually runs anything.

Q: What happens if the model requests a tool that does not exist?

A: The dispatcher returns a clear error instead of crashing the same as it does for missing arguments so the model can see what went wrong and adjust.

Q: How is this different from MCP?

A: This is the mechanism inside a single application. MCP standardizes that same idea so tools can be shared across multiple applications not just one.

Q: Do I need a class-based registry or does a plain dictionary work?

A: A plain dictionary works fine as shown in section 2. A class adds structure once a project has many tools and wants specs() or logging built in.

Q: Is it safe to let the model call any registered tool without asking first?

A: Only for tools with no real consequences if called by mistake. Anything destructive should have a confirmation step before the dispatcher runs it.

---

## 17. Quick Reference

These are the core terms from this page in one place for a fast lookup while building your own version.

| Term | What it means |
|---|---|
| Tool | A real function the model is allowed to call registered under a name |
| Tool registry | The lookup table from a tool's name to its real function and expected arguments |
| Dispatcher | Validates a requested call then safely runs the matching function |
| Tool call | The model's structured request: a tool name plus arguments |
| Tool result | Whatever the function returns sent back to the model as a message |
| Parallel tool calls | More than one tool call requested in a single model turn |
| Sandboxing | Restricting what a tool's own code is allowed to touch regardless of its arguments |

---

## 18. Self-Check: Test Your Understanding

1. What two pieces of data does a model produce when it decides to call a tool?

2. Why does the dispatcher check arguments before calling the real function instead of just calling it directly?

3. What should happen when the model requests a tool name that was never registered?

4. Why is sandboxing a file-reading tool's own code more reliable than trusting the model to send a safe path?

5. What changes in the dispatcher when a model turn requests three tool calls instead of one?

---

## 19. Summary

Tool calling is a registry plus a dispatcher. The registry knows every function the model can call and the dispatcher safely maps a requested name and arguments to a real call.

Every failure path an unknown tool a missing argument or an exception inside the function itself returns a clear message instead of a crash.

Everything else built on top logging sandboxing parallel dispatch type validation sits on this same simple mapping without changing its shape.

The full pattern on this page is exactly what production AI applications run underneath whether the provider is OpenAI Anthropic or a framework like LangChain.

