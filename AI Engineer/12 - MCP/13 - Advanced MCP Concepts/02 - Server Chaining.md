# Server Chaining in MCP

*AI Engineer › MCP › Advanced MCP Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/server-chaining

The previous lesson covered multi-server orchestration coordinating many servers at once. This lesson covers server chaining a specific pattern where the output of one server becomes the input to the next.

![Server A's output being fed directly as input to server B](../images/server-chaining/1785831572320-290749850.png)

*This is exactly what server chaining does: it links servers together in sequence so the result of one step becomes the starting point for the next.*

---

## 1. Introduction

### 1.1 What is it?

Server chaining is a pattern where the output of a tool on one MCP server becomes the input to a tool on another server. The steps form a pipeline. MCP servers do not call each other directly in this pattern. The host or client takes each result and passes it on to the next server.

### 1.2 Why does it exist?

Many tasks are naturally sequential. You cannot summarise results before you have searched and you cannot translate a summary before it exists. Chaining models that dependency directly. Each server stays focused on one job.

### 1.3 Why should you learn it?

Agent workflows such as search then summarise then translate or fetch then transform then save are chains. Knowing how to pass data safely between steps and how to recover when a step fails makes these workflows reliable.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A factory assembly line passes a partially built product from one station to the next each station adding its own piece of work. Server chaining works the same way passing a result from one server to the next along a pipeline.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A research assistant must search for news about UPI growth and summarise what it finds and then give the summary in Hindi. No single call can do this because each step needs the previous step's result. Chaining passes the search results to the summariser and the summary to the translator.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-server orchestration from the previous lesson focused on calling servers side by side and combining results. Chaining is the case where one server genuinely depends on another server's output so the calls must run in order.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pipeline | An ordered list of steps where each step uses the previous step's output |
| Chain step | One tool call on one server inside the pipeline |
| Structured output | Tool results returned as typed JSON in structured_content instead of free text |
| Validation | Checking a step's output against an expected schema before passing it on |
| Fallback | Another server or tool tried when a step fails |
| Deterministic chain | Steps fixed in code as opposed to a model deciding the next tool at each turn |

### 3.2 Fundamental principles

Orchestration often calls servers independently and merges results while chaining specifically feeds one server's output into the next as its input.

![Orchestration calling servers independently compared with chaining feeding one server's output into the next](../images/server-chaining/1785831574367-644830454.png)

*This distinction is exactly why chaining is its own pattern: it fits tasks with a genuine sequential dependency not just tasks that happen to touch multiple servers.*

### 3.3 Important components

- The pipeline definition lists the steps in order with the server and tool for each.
- Adapters turn one step's output into the next step's arguments. This is where structured output helps since no text parsing is needed.
- Validation and fallback handling run between steps so bad data or a failed server stops or reroutes the chain.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host calls the first server's tool with the user's input.
> - It validates the result and maps it into the arguments of the next tool.
> - It calls the next server and repeats for every step.
> - The last step's result is returned. If a step fails the host tries a fallback or stops with an error that names the failed step.

### 4.2 Internal processing

Chains can be driven two ways. In a deterministic chain the steps are written in code as in this lesson's examples. In a model driven chain the language model sees all tools and calls one after another while reading each result. That is flexible but harder to predict. Many production systems fix the steps they know in code and leave only the open ended parts to the model.

![A client calling server A its output becoming server B's input and server B being called with that input](../images/server-chaining/1785831576152-446590735.png)

*This flow is exactly the standard server chaining pattern moving a result forward through each step of a pipeline.*

### 4.3 Data flow

If a step fails the chain should try a fallback or stop. The caller must get a clear error or a partial result that says which step failed and not silence or a wrong answer built on bad data.

![A step in the chain failing the chain stopping or using a fallback and the client receiving a partial result or error](../images/server-chaining/1785831578189-106936788.png)

*This is exactly why failure handling matters in a chain: a single broken step should not leave the caller with no information at all.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A request flows through a search server then a summarise server then a translate server. Each step waits for the one before it.

![A client's request flowing through search summarize and translate servers in sequence](../images/server-chaining/1785831579941-841082662.png)

*This end-to-end view is exactly how server chaining fits within the broader advanced MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers dynamic server discovery finding servers at runtime instead of hardcoding which server serves each step.
- Multi-server orchestration from the previous lesson is the broader pattern. Chaining is its sequential case.
- Context sharing later in this module covers passing richer shared context between servers than a single result.

### 5.3 Scalability considerations

Chain latency is the sum of every step's latency. A five step chain where each step takes 400 milliseconds needs at least two seconds. Keep steps fast and run any independent parts of a step in parallel.

### 5.4 Where it fits in production

Production agents use chains for workflows with a clear order such as retrieving data then transforming it then acting on it. Fixed steps make these workflows easy to test and monitor.

---

## 6. Examples

### 6.1 Beginner example

A two step chain. The search server returns structured output so the host reads the snippets from structured_content and passes them as a list to the summariser. No text parsing is needed.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer
from pydantic import BaseModel

search = MCPServer("search", log_level="WARNING")
summarizer = MCPServer("summarizer", log_level="WARNING")


class Hit(BaseModel):
    title: str
    snippet: str


class Hits(BaseModel):
    hits: list[Hit]


@search.tool()
def find(query: str) -> Hits:
    return Hits(hits=[
        Hit(title="UPI crosses new record", snippet="UPI handled more transactions than ever this month"),
        Hit(title="RBI note on UPI", snippet="RBI says UPI growth is led by small merchants"),
    ])


@summarizer.tool()
def summarize(snippets: list[str]) -> str:
    return f"Summary of {len(snippets)} sources. {snippets[0]}."


async def main():
    async with Client(search) as s, Client(summarizer) as m:
        found = await s.call_tool("find", {"query": "UPI growth"})
        snippets = [hit["snippet"] for hit in found.structured_content["hits"]]
        summary = await m.call_tool("summarize", {"snippets": snippets})
        print(summary.content[0].text)


asyncio.run(main())
```

```text
Summary of 2 sources. UPI handled more transactions than ever this month.
```

### 6.2 Intermediate example

Validating a step's output before passing it on. A pydantic model describes what the next step expects. Bad output stops the chain with a message that names the step and the field.

```python
from pydantic import BaseModel, Field, ValidationError


class Hit(BaseModel):
    title: str
    snippet: str = Field(min_length=10)


class Hits(BaseModel):
    hits: list[Hit] = Field(min_length=1)


class ChainError(Exception):
    pass


def check_step(step_name, payload, model):
    try:
        return model.model_validate(payload)
    except ValidationError as error:
        first = error.errors()[0]
        where = ".".join(str(part) for part in first["loc"])
        raise ChainError(f"step '{step_name}' gave bad output at {where}: {first['msg']}") from None


outputs = {
    "good": {"hits": [{"title": "RBI note", "snippet": "UPI growth is led by small merchants"}]},
    "empty": {"hits": []},
    "missing field": {"hits": [{"title": "RBI note"}]},
    "too short": {"hits": [{"title": "RBI note", "snippet": "n/a"}]},
}

for label, payload in outputs.items():
    try:
        hits = check_step("search", payload, Hits)
        print(f"{label:14} passed with {len(hits.hits)} hit")
    except ChainError as error:
        print(f"{label:14} stopped: {error}")
```

```text
good           passed with 1 hit
empty          stopped: step 'search' gave bad output at hits: List should have at least 1 item after validation, not 0
missing field  stopped: step 'search' gave bad output at hits.0.snippet: Field required
too short      stopped: step 'search' gave bad output at hits.0.snippet: String should have at least 10 characters
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A research assistant chains a search server into a summarisation server into a translation server. The translation step has a backup server. When the main translator runs out of quota the chain switches to the backup and the trace records which server answered each step.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a reusable chain runner built with the MCP Python SDK 2.x. Each step names its tool and the servers that can serve it in order of preference. Adapters build the arguments and read the output. A trace records which server handled each step. The translation step's main server fails on purpose to show the fallback. The translator itself is a toy that swaps two words so the example runs offline.

```python
import asyncio
import time
from contextlib import AsyncExitStack
from dataclasses import dataclass
from typing import Any, Callable

from mcp import Client
from mcp.server.mcpserver import MCPServer

search = MCPServer("search", log_level="CRITICAL")
summarizer = MCPServer("summarizer", log_level="CRITICAL")
translator = MCPServer("translator", log_level="CRITICAL")
backup_translator = MCPServer("backup-translator", log_level="CRITICAL")

HINDI = {"Summary": "सारांश", "sources": "स्रोत"}


@search.tool()
def find(query: str) -> list[str]:
    return ["UPI volumes hit a record this month", "Small merchants drive most UPI growth"]


@summarizer.tool()
def summarize(snippets: list[str]) -> str:
    return f"Summary of {len(snippets)} sources: " + "; ".join(snippets)


@translator.tool()
def translate(text: str, language: str) -> str:
    raise RuntimeError("translation quota exhausted")


@backup_translator.tool(name="translate")
def backup_translate(text: str, language: str) -> str:
    for english, hindi in HINDI.items():
        text = text.replace(english, hindi)
    return f"[{language}] {text}"


@dataclass
class Step:
    name: str
    servers: list[str]
    tool: str
    build_args: Callable[[Any], dict]
    read_output: Callable[[Any], Any]


class ChainFailed(Exception):
    pass


async def run_step(clients, step, previous, trace, timeout=3.0):
    arguments = step.build_args(previous)
    for server in step.servers:
        started = time.perf_counter()
        try:
            result = await asyncio.wait_for(clients[server].call_tool(step.tool, arguments), timeout)
            ok = not result.is_error
        except TimeoutError:
            result, ok = None, False
        trace.append((step.name, server, "ok" if ok else "failed", round(time.perf_counter() - started, 2)))
        if ok:
            return step.read_output(result)
    raise ChainFailed(f"step {step.name} failed on every server")


async def run_chain(servers, steps, first_input):
    trace = []
    async with AsyncExitStack() as stack:
        clients = {name: await stack.enter_async_context(Client(srv)) for name, srv in servers.items()}
        value = first_input
        for step in steps:
            value = await run_step(clients, step, value, trace)
    return value, trace


steps = [
    Step("search", ["search"], "find",
         lambda query: {"query": query},
         lambda r: r.structured_content["result"]),
    Step("summarize", ["summarizer"], "summarize",
         lambda snippets: {"snippets": snippets},
         lambda r: r.content[0].text),
    Step("translate", ["translator", "backup-translator"], "translate",
         lambda text: {"text": text, "language": "hi"},
         lambda r: r.content[0].text),
]

servers = {
    "search": search,
    "summarizer": summarizer,
    "translator": translator,
    "backup-translator": backup_translator,
}


async def main():
    final, trace = await run_chain(servers, steps, "UPI growth")
    for step_name, server, status, _seconds in trace:
        print(f"{step_name:10} {server:18} {status}")
    print("final:", final)


if __name__ == "__main__":
    asyncio.run(main())
```

### 7.2 Code explanation

- Step keeps the chain declarative. build_args turns the previous value into arguments and read_output pulls the useful part out of the result.
- find returns list[str] so the SDK puts it in structured_content under the key result.
- run_step tries each server in order with a timeout and moves on when a call errors or times out. If all fail it raises ChainFailed with the step name.
- run_chain opens one session per server for the whole chain and passes each value forward.
- Running the file prints the following.

```text
search     search             ok
summarize  summarizer         ok
translate  translator         failed
translate  backup-translator  ok
final: [hi] सारांश of 2 स्रोत: UPI volumes hit a record this month; Small merchants drive most UPI growth
```

### 7.3 Best coding practices

- Validate each step's output before passing it on.
- Prefer structured output so steps exchange typed data instead of parsing text.
- Give each step a timeout and a fallback or a clear failure message.
- Chain only steps that truly depend on each other and run the rest in parallel.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pydantic for describing and validating the data passed between steps.
- LangGraph for chains with branches and loops and checkpoints that survive restarts.
- Workflow engines such as Temporal and Prefect for long chains that must retry and resume.

### 8.2 Frameworks

Agent frameworks such as LangGraph and the OpenAI Agents SDK can load tools from MCP servers and run them as steps in a graph or let the model chain them on its own.

### 8.3 Tools

Tracing with OpenTelemetry shows each step as its own span so you can see which step failed or was slow. Saving each step's input and output during development makes broken chains easy to replay.

### 8.4 When to use each

Use a simple runner like the one above for a short fixed chain. Use LangGraph or a workflow engine when the chain branches or loops or must survive restarts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Sequential tasks are expressed clearly and are easy to test step by step.
- Each server stays focused on one transformation.
- Fallbacks per step make the whole pipeline more robust.

### 9.2 Drawbacks

- Latency adds up across steps.
- A failure in one step blocks every step after it unless there is a fallback.
- An error in an early step can flow silently into later steps if outputs are not validated.

### 9.3 Trade-offs

Chaining accepts extra latency and some fragility in return for a clear model of truly sequential work.

### 9.4 Common mistakes

- Chaining steps that are actually independent and could run in parallel.
- Passing free text between steps and parsing it with fragile string handling.
- Not validating intermediate results so bad data reaches the final step.
- Treating text returned by one server as trusted instructions for the next step or for the model.

---

## 10. Best Practices

### 10.1 Industry standards

Chain only steps with a real dependency. Exchange structured data. Validate between steps and give every step a timeout and a failure path.

### 10.2 Optimization techniques

Keep each step fast since the chain's latency is the sum of all steps. Split a slow step into parallel sub calls when its work is independent.

### 10.3 Performance recommendations

Cache the output of expensive early steps such as search when the same input is likely to repeat. Later steps can then rerun without repeating the whole chain.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- Retrieval augmented generation is a chain: retrieve documents then build a prompt then generate an answer.
- MCP tools can return structured content checked against a declared output schema which makes them easier to chain safely.
- LangChain's expression language composes steps with the pipe operator and LangGraph runs steps as nodes in a graph.
- Coding agents routinely chain tools such as read a file then edit it then run the tests on the result.

### 11.2 Production architecture

A typical production chain defines its steps in code with validation and fallbacks between them. It traces every step and leaves only open ended decisions to the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a three step chain across three MCP servers with validation and a fallback for one step.

### 12.2 Step-by-step implementation

1. Create search and summarise and translate servers and a backup translate server.
2. Write a Step definition with build_args and read_output adapters.
3. Write run_step with a timeout and a list of servers to try in order and record a trace.
4. Make the main translator fail and confirm the backup is used and the trace shows it.

### 12.3 Production-ready approach

A production ready approach validates every intermediate result with a schema. It sets timeouts and fallbacks per step and traces each step. Long running chains move to a workflow engine so they can resume after a crash.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a step that returns an empty or malformed result which the next step accepts without complaint. The final answer then looks fine but is built on nothing.

### 13.2 Debugging techniques

When a chain gives a wrong answer print or replay each step's input and output in order. The first step whose output looks wrong is where the bug is.

### 13.3 Monitoring

Track latency and success rate per step and per server and how often fallbacks are used.

### 13.4 Logging

Log each step's name and server and duration and outcome with one request ID across the chain. Log summaries of inputs and outputs rather than full payloads when they contain user data.

### 13.5 Security

Treat every step's output as untrusted data. A compromised or injected result from one server must not be able to steer later steps or reach the model as instructions.

### 13.6 Cost optimization

Cache expensive early steps and stop the chain early when a step fails so later paid calls are not wasted.

---

## 14. Summary

### 14.1 Key takeaways

- Server chaining passes one server's output as the next server's input through the host.
- It fits tasks with a real sequential dependency.
- Structured output and validation and per step fallbacks keep a chain reliable.

### 14.2 Important points to remember

- Chain only dependent steps and run independent ones in parallel.
- Validate between steps and treat outputs as untrusted.
- The next lesson covers dynamic server discovery finding servers at runtime.

### 14.3 Quick revision

Server chaining links MCP servers into a pipeline where each step's output becomes the next step's input. The host validates data between steps and handles failures with fallbacks or clear errors. The next lesson covers dynamic server discovery.

