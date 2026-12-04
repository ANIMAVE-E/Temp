# Tool Composition in MCP

*AI Engineer › MCP › Advanced MCP Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-composition

The previous lesson covered dynamic server discovery finding servers automatically at runtime. This lesson covers tool composition the practice of combining several simple tools into a single more powerful one.

![A read-file tool and a summarize-text tool composed together into a new summarize-a-file tool](../images/tool-composition/1785831733276-459439290.png)

*This is exactly what tool composition does: it builds a new more capable tool out of existing simpler ones without duplicating their logic.*

---

## 1. Introduction

### 1.1 What is it?

Tool composition means building one higher level tool out of two or more existing tools or functions. In MCP the composed tool is exposed through tools/list like any other tool. The caller sends one tools/call and the server runs the underlying steps internally and returns one result.

### 1.2 Why does it exist?

Many useful jobs are a fixed sequence of small steps such as read a file then count words then pick the top terms. Without composition the model has to call each step as a separate tool and pass the output of one call into the next. Every extra call is another model turn with more tokens and more latency and another chance for the model to copy data wrongly between steps.

### 1.3 Why should you learn it?

Deciding which steps the model should chain itself and which steps the server should compose is one of the main design choices when you build MCP servers. Good composition gives the model fewer and clearer tools and keeps each building block small and tested.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A recipe combines individually simple steps like chopping vegetables and boiling water into a complete dish. Tool composition works the same way combining simple tools into a more complete capability.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Building a brand-new tool to summarize a file from scratch would duplicate logic that a read-file tool and a summarize-text tool already handle well composition solves this by combining the two instead of rebuilding either.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Server chaining covered earlier in this module links whole servers together tool composition applies this same idea at a finer grain combining individual tools rather than entire servers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Composed tool | A new tool built by combining two or more existing tools |
| Underlying tool | One of the simpler tools that a composed tool is built from |
| Composition logic | The code that connects underlying tools together into a composed one |

### 3.2 Fundamental principles

There are three places where composition can happen. The model can compose at runtime by calling several tools one after another. The server can compose internally by having one tool call shared functions. Or one server can act as an MCP client and call tools on another server. Server side composition is deterministic and cheap in tokens. Model side composition is flexible but slower and less predictable. A sensible rule is to compose on the server when the steps always run in the same order and leave the choice to the model when the order depends on the user's request.

![One large monolithic tool compared with small tools composed together](../images/tool-composition/1785831735242-466699963.png)

*This comparison is exactly why composition matters: it keeps each individual tool simple and testable while still enabling complex combined capabilities.*

### 3.3 Important components

- Underlying tools covered in this lesson as the simple reusable building blocks.
- Composition logic covered here as what connects underlying tools together.
- The composed tool interface covered here as how the new combined tool is exposed to callers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer picks two or more existing tools that together can accomplish a larger task.
> - They define how the output of one tool connects to the input of another.
> - They expose this combination as a single new composed tool.
> - Callers use the composed tool without needing to know about its underlying pieces.

### 4.2 Internal processing

Inside the server the composed tool calls the same plain functions that back the underlying tools. Its input schema contains only what the whole job needs such as a file path. The intermediate values like the full file text never leave the server so they never fill the model's context window. The tool returns one structured result.

![A developer picking existing tools defining how they connect and exposing the result as a new composed tool](../images/tool-composition/1785831736926-324726262.png)

*This flow is exactly the standard tool composition pattern building new capability out of existing tested pieces.*

### 4.3 Data flow

A single underlying tool like read-file can be reused across multiple different composed tools like summarize-a-file and translate-a-file.

![A read-file tool reused inside both a summarize-a-file composed tool and a translate-a-file composed tool](../images/tool-composition/1785831738616-596235840.png)

*This reuse is exactly what makes composition valuable: the same tested building block powers several different composed capabilities.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client calls a composed tool that internally calls two underlying tools and combines their results into a single response.

![A client calling a composed tool that internally calls two underlying tools and combines their results](../images/tool-composition/1785831740195-971602821.png)

*This end-to-end view is exactly how tool composition fits within the broader advanced MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers context sharing which lets tools coordinate through shared session state instead of direct inputs and outputs.
- This connects directly to server chaining covered earlier in this module as the same idea applied at the tool level rather than the server level.
- It builds on the What are Tools? lesson in the MCP Tools module since a composed tool is still an ordinary tool with a name and schema.

### 5.3 Scalability considerations

Composed tools hide work so their latency is the sum of their steps. Steps that do not depend on each other can run concurrently. Deep stacks of composed tools calling other composed tools become hard to trace and to time out correctly so keep composition one or two levels deep.

### 5.4 Where it fits in production

Production MCP servers compose simple well-tested tools into higher-level capabilities rather than duplicating logic across many separate large tools.

---

## 6. Examples

### 6.1 Beginner example

Compose a read function and a word count function into a new count_words_in_file function. Each piece stays useful on its own.

```python
FILES = {"notes.txt": "MCP servers expose tools resources and prompts"}


def read_file(path: str) -> str:
    return FILES[path]


def count_words(text: str) -> int:
    return len(text.split())


def count_words_in_file(path: str) -> int:
    return count_words(read_file(path))


print(count_words_in_file("notes.txt"))
```

Output:

```text
7
```

### 6.2 Intermediate example

A tool on a reports server calls a search tool that lives on a different MCP server and then filters and formats the hits. The reports server acts as an MCP client inside its own tool which is how composition works across servers.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

search_server = MCPServer("search")
reports_server = MCPServer("reports")

DOCS = [
    {"title": "Refund policy", "team": "support", "score": 0.91},
    {"title": "Deploy checklist", "team": "platform", "score": 0.84},
    {"title": "Refund flow diagram", "team": "support", "score": 0.77},
]


@search_server.tool()
def search(query: str) -> list[dict]:
    """Return documents matching a query with a relevance score."""
    words = query.lower().split()
    return [d for d in DOCS if any(w in d["title"].lower() for w in words)]


@reports_server.tool()
async def find_and_format(query: str, team: str, min_score: float = 0.8) -> str:
    """Search another server then filter and format the results."""
    async with Client(search_server) as search_client:
        result = await search_client.call_tool("search", {"query": query})
    hits = [d for d in result.structured_content["result"] if d["team"] == team and d["score"] >= min_score]
    if not hits:
        return "No matching documents"
    return "\n".join(f"- {d['title']} ({d['score']:.2f})" for d in hits)


async def main():
    async with Client(reports_server) as client:
        result = await client.call_tool("find_and_format", {"query": "refund", "team": "support"})
        print(result.content[0].text)


asyncio.run(main())
```

Output:

```text
- Refund policy (0.91)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production AI coding assistant composes a read-file tool a run-tests tool and a summarize-results tool into a single run-and-summarize-tests tool reusing each underlying tool elsewhere as well.

---

## 7. Code Implementation

### 7.1 Complete implementation

The server below uses the MCP Python SDK 2.x. It exposes two small tools and one composed tool built from the same private helper functions. The client first does the job in two calls the way a model would chain tools. Then it does the same kind of job with one call to the composed tool. The last call shows how a ToolError from an underlying step reaches the caller as a clean error result.

```python
import asyncio
from collections import Counter

from mcp import Client
from pydantic import BaseModel

from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

FILES = {
    "standup.txt": "deploy failed deploy fixed tests pass deploy done",
    "retro.txt": "tests flaky tests slow deploy fine",
}

app = MCPServer("docs")


class FileReport(BaseModel):
    path: str
    words: int
    top: list[str]


def _read(path: str) -> str:
    if path not in FILES:
        raise ToolError(f"unknown file {path}")
    return FILES[path]


def _top_words(text: str, n: int) -> list[str]:
    return [word for word, _ in Counter(text.split()).most_common(n)]


@app.tool()
def read_file(path: str) -> str:
    """Return the text of a file."""
    return _read(path)


@app.tool()
def top_words(text: str, n: int = 3) -> list[str]:
    """Return the n most common words in a text."""
    return _top_words(text, n)


@app.tool()
def file_report(path: str, n: int = 2) -> FileReport:
    """Read a file and report its word count and most common words."""
    text = _read(path)
    return FileReport(path=path, words=len(text.split()), top=_top_words(text, n))


async def main():
    async with Client(app) as client:
        tools = await client.list_tools()
        print("tools:", [t.name for t in tools.tools])

        text = (await client.call_tool("read_file", {"path": "standup.txt"})).structured_content["result"]
        top = await client.call_tool("top_words", {"text": text, "n": 2})
        print("two calls:", top.structured_content["result"])

        report = await client.call_tool("file_report", {"path": "retro.txt"})
        print("one call:", report.structured_content)

        bad = await client.call_tool("file_report", {"path": "missing.txt"})
        print("error:", bad.is_error, bad.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
tools: ['read_file', 'top_words', 'file_report']
two calls: ['deploy', 'failed']
one call: {'path': 'retro.txt', 'words': 6, 'top': ['tests', 'flaky']}
error: True Error executing tool file_report: unknown file missing.txt
```

The server also logs the failed call to stderr. That log line is separate from the printed output above.

### 7.2 Code explanation

- _read and _top_words are plain functions so both the small tools and the composed tool reuse them without one tool calling another over MCP.
- read_file and top_words are the underlying tools. Using them needs two round trips and the caller has to pass the whole file text back in.
- file_report is the composed tool. It returns a FileReport Pydantic model so the SDK sends structured content with a schema the client can rely on.
- ToolError marks an expected failure. The client gets is_error set to True with a readable message instead of a crash.

### 7.3 Best coding practices

- Put shared logic in plain functions and build both small and composed tools on top of them.
- Give composed tools a typed return value so callers get structured content.
- Raise ToolError for expected failures in any step so the error names the step that failed.
- Avoid composing more than one or two levels deep since deep stacks are hard to debug and time out.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python and TypeScript SDKs where a composed tool is just another decorated function that can also open a Client to other servers.
- LangGraph which models a fixed sequence of tool calls as nodes and edges in a graph.
- The OpenAI Agents SDK and Google ADK which let one agent or workflow be wrapped and called as a tool.

### 8.2 Frameworks

Workflow engines such as Temporal and AWS Step Functions compose steps with retries and timeouts and are a good fit when a composed job is long running and must survive restarts.

### 8.3 Tools

pytest with the in memory MCP Client lets you test composed tools end to end without a network. MCP Inspector lets you call a composed tool by hand and inspect its structured output.

### 8.4 When to use each

Use plain function composition inside one server for fixed short sequences. Use a cross server client call when the steps belong to servers owned by different teams. Use a workflow engine once the job needs branching and retries and long waits.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Composition reuses tested simple tools instead of duplicating logic.
- A composed tool can be built and understood quickly from its well-known underlying pieces.

### 9.2 Drawbacks

- Deep composition can make it harder to trace exactly what a composed tool does internally.
- A bug in an underlying tool silently affects every composed tool built on top of it.

### 9.3 Trade-offs

Server side composition trades flexibility for speed and reliability. The model can no longer reorder or skip the inner steps but it saves round trips and tokens and cannot make copy mistakes between steps. Expose both the small tools and the composed tool when the model sometimes needs the pieces separately.

### 9.4 Common mistakes

- Building a new tool from scratch when an existing tool could have been composed instead.
- Composing so many layers that the resulting tool becomes difficult to debug or reason about.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice favors composing small well-tested tools over building large monolithic ones.

### 10.2 Optimization techniques

Keep the number of composition layers shallow enough that a developer can trace a composed tool's behavior easily.

### 10.3 Performance recommendations

Watch for redundant work across composed layers such as reading the same file twice within one composed tool.

---

## 11. Real Company Usage

### 11.1 Google

Google's Agent Development Kit offers workflow agents such as SequentialAgent and ParallelAgent that run sub steps in a fixed order or concurrently. This is composition expressed in a framework rather than in model reasoning.

### 11.2 OpenAI

The OpenAI Agents SDK lets you turn a whole agent into a tool with as_tool so a larger agent can call it like any other function.

### 11.3 Anthropic

Anthropic's engineering post on code execution with MCP describes agents writing code that calls MCP tools as functions. Intermediate results stay inside the execution environment instead of passing through the model which is composition done at runtime.

### 11.4 Cloudflare

Cloudflare's Code Mode converts MCP tools into a TypeScript API and lets the model write a short program that chains several tool calls in a sandbox. Cloudflare reported that models handle this better than many separate tool calls.

### 11.5 Amazon

AWS Step Functions composes Lambda functions and service calls into one state machine with retries and error handling which is the same idea applied to backend services.

### 11.6 Microsoft

Azure Logic Apps and Power Automate compose many prebuilt connectors into a single flow that runs as one unit.

### 11.7 Production architecture

A typical production system builds a library of simple tested tools then composes them into higher-level capabilities as needed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build two simple tools and compose them into a new more capable tool.

### 12.2 Step-by-step implementation

1. Implement two small independent tools.
2. Implement a composed tool that connects their output and input.
3. Test the composed tool directly without needing to call the underlying tools separately.
4. Reuse one of the underlying tools in a second different composed tool.

### 12.3 Production-ready approach

A production-ready approach keeps underlying tools independently tested composes them explicitly and avoids composing too many layers deep.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an underlying tool changing behavior in a way that silently breaks a composed tool built on top of it.

### 13.2 Debugging techniques

When investigating a broken composed tool test each underlying tool individually before assuming the composition logic itself is at fault.

### 13.3 Monitoring

Track the performance and error rate of composed tools separately from their underlying tools to catch issues introduced by composition itself.

### 13.4 Logging

Log which underlying tools a composed tool calls and with what inputs making the composition traceable.

### 13.5 Security

Ensure a composed tool does not accidentally grant broader access than each underlying tool individually allows.

### 13.6 Cost optimization

Reusing tested underlying tools across many composed tools reduces the overall cost of building new capabilities.

---

## 14. Summary

### 14.1 Key takeaways

- Tool composition combines simple existing tools into new more powerful ones.
- Reusing tested underlying tools avoids duplicating logic across a system.
- Keep composition shallow enough to stay easy to trace and debug.

### 14.2 Important points to remember

- Favor composing small tested tools over building large monolithic ones.
- A bug in an underlying tool affects every composed tool built on it so test underlying tools thoroughly.
- The next lesson covers context sharing passing shared state across tools.

### 14.3 Quick revision

Tool composition builds new more capable tools by combining simple tested reusable ones avoiding duplicated logic. The next lesson covers context sharing passing shared state across tools.

