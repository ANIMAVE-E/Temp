# Agentic RAG

*AI Engineer › AI Agents & Tool Calling › RAG + Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/agentic-rag

The previous lesson covered Graph RAG which retrieves through entities and relationships. This lesson introduces agentic RAG. Here retrieval is no longer a fixed step in a pipeline. An LLM agent decides which search tools to call and in what order and when it has enough to answer.

![An agent deciding when what and how to retrieve possibly using tools in a loop as in agentic RAG](../images/agentic-rag/1785845220250-895570151.png)

*This is exactly what agentic RAG does: it puts an agent in control of deciding when and how retrieval actually happens.*

---

## 1. Introduction

### 1.1 What is it?

Agentic RAG gives an LLM a set of retrieval tools and lets it run a loop. In each turn the model reads the question and everything it has found so far. It then either calls a tool such as vector search or graph search or a calculator or it writes the final answer. The loop is usually built with the tool calling feature of modern LLM APIs and follows the ReAct pattern of reasoning then acting then observing the result.

### 1.2 Why does it exist?

Every pipeline in this module so far has a shape fixed by the developer. Even adaptive RAG only picks between a few fixed paths. Some questions need a sequence nobody can plan in advance. The second search depends on what the first one returned and a calculation depends on both. Agentic RAG lets the model build that sequence on the fly.

### 1.3 Why should you learn it?

Deep research features in ChatGPT and Gemini and Claude are agentic retrieval systems that search many times before answering. Agentic RAG is also the bridge to the next module on Agentic RAG which covers planning and reflection and memory and routing in depth.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A detective does not follow a fixed checklist. She checks the CCTV footage and that points her to a cab driver. The driver's statement sends her to a bank record. She stops when the story is complete. Each step is chosen from what the last step revealed. An agentic RAG system investigates a question the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An employee asks how many earned leaves Priya can carry forward after two years if she takes 10 each year. The answer needs the yearly leave quota from one policy page and the carry forward cap from another and some arithmetic. A single retrieval returns only one of the two pages and the LLM then guesses. An agent searches twice and calls a calculator and gets 28.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Adaptive RAG and fusion RAG from earlier in this module still follow paths the developer drew. When the needed steps depend on intermediate results only a loop that decides after each observation can handle the question reliably.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agentic RAG | RAG where an LLM agent decides which retrieval tools to call and when to stop |
| Agent | An LLM running in a loop that can call tools and read their results |
| Tool | A function the agent can call such as search_docs or graph_search or calculator |
| Tool calling | An LLM API feature where the model returns a structured function call instead of text |
| ReAct | A pattern from a 2022 paper where the model alternates reasoning and actions and observations |
| Step limit | A hard cap on loop iterations so the agent always stops |

### 3.2 Fundamental principles

The loop has three parts. Decide what to do next. Act by calling a tool. Observe the result and add it to the history. The loop ends when the model writes an answer or when the step limit is reached.

![A question having the agent plan next step take action retrieve or reason check if enough information gathered looping back if not or producing final answer if so](../images/agentic-rag/1785794633409-419620532.png)

*This planning-action-checking loop is exactly what defines agentic RAG dynamically adapting its own process rather than following a fixed sequence.*

### 3.3 Important components

- An LLM that supports tool calling.
- Well described tools. The name and description and parameter schema are all the model sees so they must be clear.
- A message history that stores every tool call and its result.
- Stopping rules. The model's own decision to answer plus a hard step limit and often a token or cost budget.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send the question and the tool definitions to the LLM.
> - If the response contains tool calls run each tool with the given arguments.
> - Append the calls and their results to the history and call the LLM again.
> - Repeat until the response has no tool calls. That text is the final answer.
> - If the step limit is reached stop and return a safe message.

### 4.2 Internal processing

The agent can choose between very different tools. Vector search for policy text. Graph search from the previous lesson for relationship questions. Web search for recent facts. A calculator or SQL tool for numbers. Choosing the right tool for each step is what makes the system agentic.

![Agent tool options including vector search graph traversal covered in prior lesson web search and calculator or other utility tool](../images/agentic-rag/1785794635007-890443540.png)

*This range of available tools is exactly what gives agentic RAG its flexibility letting the agent choose whichever capability fits the current step best.*

### 4.3 Data flow

A fixed pipeline runs the same steps for every question. In agentic RAG the number and order of steps change per question. A simple question may need one search while a hard one may need five tool calls.

![Fixed pipeline RAG following the same steps every time regardless of need and agentic RAG having the agent decide steps dynamically per question](../images/agentic-rag/1785794636447-951238093.png)

*This dynamic adaptation is exactly what separates agentic RAG from every other architecture covered so far in this module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

After each observation the agent checks what is still missing. In the leave example the first search gives the yearly quota but not the cap so the agent searches again for the cap before doing the arithmetic.

![An agent noticing a gap in gathered information taking another retrieval action to fill it](../images/agentic-rag/1785794637927-905979749.png)

*This gap-filling behavior is exactly the kind of responsive adaptive reasoning that makes agentic RAG well suited to genuinely complex unpredictable questions.*

### 5.2 Component interaction

- Every earlier retriever in this course such as hybrid search and Graph RAG can be wrapped as a tool.
- The grading ideas from CRAG and Self-RAG often become checks inside the agent loop.
- Recursive RAG in the next lesson focuses on one pattern an agent may use which is refining and splitting a question until it is fully covered.
- The next module on Agentic RAG covers planning and reflection and memory and dynamic routing in depth.

### 5.3 Scalability considerations

Each step is a full LLM call with a growing history so cost and latency grow with the number of steps. Long tool outputs fill the context window quickly. Cap steps and trim or summarise tool results before adding them to the history.

### 5.4 Where it fits in production

Agentic RAG fits research assistants and analyst tools and internal copilots where questions are open ended and users accept a few extra seconds. For high volume simple FAQs a fixed pipeline is faster and cheaper and easier to test.

---

## 6. Examples

### 6.1 Beginner example

The safety net of every agent is the step limit. This tiny loop shows that a stubborn agent that never answers still stops.

```python
def always_search(history):
    return "search"

steps = 0
while always_search([]) == "search" and steps < 3:
    steps += 1
print("stopped after", steps, "steps")
```

Output:

```text
stopped after 3 steps
```

### 6.2 Intermediate example

With a real LLM the decisions come from tool calling. This loop uses the OpenAI Responses API. Save the tool functions and the TOOLS dictionary from section 7 as tools.py first. It needs an API key so run it in your own project.

```python
import json

from openai import OpenAI

from tools import TOOLS

client = OpenAI()
MODEL = "gpt-5-mini"

TOOL_SPECS = [
    {
        "type": "function",
        "name": "search_docs",
        "description": "Search the HR policy documents. Returns the best matching passage.",
        "parameters": {
            "type": "object",
            "properties": {"query": {"type": "string"}},
            "required": ["query"],
            "additionalProperties": False,
        },
        "strict": True,
    },
    {
        "type": "function",
        "name": "calculator",
        "description": "Evaluate arithmetic such as 2 * 24 - 20 or min(28, 30).",
        "parameters": {
            "type": "object",
            "properties": {"expression": {"type": "string"}},
            "required": ["expression"],
            "additionalProperties": False,
        },
        "strict": True,
    },
]


def agentic_rag_llm(question: str, max_steps: int = 6) -> str:
    items = [{"role": "user", "content": question}]
    for _ in range(max_steps):
        response = client.responses.create(
            model=MODEL,
            instructions="Answer HR questions. Use search_docs for every policy fact and calculator for arithmetic.",
            input=items,
            tools=TOOL_SPECS,
        )
        calls = [item for item in response.output if item.type == "function_call"]
        if not calls:
            return response.output_text
        items += response.output
        for call in calls:
            result = TOOLS[call.name](**json.loads(call.arguments))
            items.append({"type": "function_call_output", "call_id": call.call_id, "output": result})
    return "Stopped at the step limit without a final answer."
```

The model returns function_call items. The loop runs them and sends back function_call_output items with the same call_id until the model answers in plain text.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Deep research features such as OpenAI deep research and Google Gemini Deep Research and Claude Research run many searches in sequence. They read results and choose new queries and then write a cited report. Anthropic published an engineering post in 2025 describing how its research feature uses a lead agent that plans and spawns search subagents in parallel.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable agentic RAG loop. The decide function is a rule based stand in for the LLM so the example runs offline and gives the same output every time. With a real model decide is replaced by a tool calling request as shown in section 6.2. The tools and the loop and the step limit stay exactly the same.

```python
import ast
import operator
import re

DOCS = [
    "Employees get 24 days of earned leave per calendar year.",
    "Unused earned leave can be carried forward up to a maximum of 30 days.",
    "Sick leave of 12 days per year cannot be carried forward.",
]

OPS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv}


def search_docs(query):
    q = set(query.lower().split())
    return max(DOCS, key=lambda d: len(q & set(d.lower().rstrip(".").split())))


def calculator(expression):
    def ev(node):
        if isinstance(node, ast.Constant):
            return node.value
        if isinstance(node, ast.BinOp):
            return OPS[type(node.op)](ev(node.left), ev(node.right))
        if isinstance(node, ast.Call) and node.func.id == "min":
            return min(ev(arg) for arg in node.args)
        raise ValueError("unsupported expression")

    return str(ev(ast.parse(expression, mode="eval").body))


TOOLS = {"search_docs": search_docs, "calculator": calculator}


def decide(question, history):
    facts = " ".join(result for _, _, result in history)
    if "earned leave per" not in facts:
        return {"tool": "search_docs", "args": {"query": "earned leave per year"}}
    if "carried forward" not in facts:
        return {"tool": "search_docs", "args": {"query": "earned leave carried forward maximum"}}
    if not any(tool == "calculator" for tool, _, _ in history):
        per_year = re.search(r"(\d+) days of earned leave", facts).group(1)
        cap = re.search(r"maximum of (\d+) days", facts).group(1)
        return {"tool": "calculator", "args": {"expression": f"min(2 * {per_year} - 2 * 10, {cap})"}}
    return {"final": f"Priya can carry forward {history[-1][2]} days of earned leave."}


def agentic_rag(question, max_steps=5):
    history = []
    for step in range(1, max_steps + 1):
        action = decide(question, history)
        if "final" in action:
            return action["final"]
        result = TOOLS[action["tool"]](**action["args"])
        history.append((action["tool"], action["args"], result))
        print(f"step {step}: {action['tool']} {action['args']} -> {result}")
    return "Stopped at the step limit without a final answer."


print(agentic_rag("Priya takes 10 earned leaves a year. How many can she carry forward after 2 years?"))
```

Output:

```text
step 1: search_docs {'query': 'earned leave per year'} -> Employees get 24 days of earned leave per calendar year.
step 2: search_docs {'query': 'earned leave carried forward maximum'} -> Unused earned leave can be carried forward up to a maximum of 30 days.
step 3: calculator {'expression': 'min(2 * 24 - 2 * 10, 30)'} -> 28
Priya can carry forward 28 days of earned leave.
```

### 7.2 Code explanation

- search_docs and calculator are the tools. The calculator parses the expression with ast and allows only arithmetic and min so it cannot run arbitrary code.
- decide looks at the facts gathered so far. It searches for the yearly quota and then for the carry forward cap and then calls the calculator.
- agentic_rag runs the decide then act then observe loop and records every step in history.
- max_steps guarantees the loop ends even if decide never returns a final answer.

### 7.3 Best coding practices

- Write tool descriptions as if for a new teammate. Say what the tool returns and when to use it.
- Use strict JSON schemas for tool parameters.
- Never eval model provided code or expressions directly. Parse and whitelist as the calculator does.
- Return short tool results and include source ids so the final answer can cite them.
- Set a step limit and a timeout per tool.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph for building agent loops as graphs with state and checkpoints. LangChain 1.x provides create_agent built on top of it.
- LlamaIndex agents and workflows which turn query engines into tools.
- The OpenAI Agents SDK and the Claude Agent SDK for tool using agents on those providers.

### 8.2 Frameworks

The Model Context Protocol lets an agent connect to search and database tools exposed by MCP servers. This makes it easy to give an agentic RAG system access to sources such as a document store or a ticketing system without custom glue code.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show every step and tool call in a trace. They are essential for debugging agents because a wrong answer often comes from one bad decision several steps back.

### 8.4 When to use each

Use a fixed pipeline when one retrieval answers most questions. Use adaptive RAG when a few known paths cover the traffic. Use agentic RAG when questions need several dependent lookups or different tools in an order you cannot predict.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles questions that need several dependent searches and calculations.
- Combines many sources and tools in one system.
- Fills gaps by searching again instead of guessing.

### 9.2 Drawbacks

- Latency and cost vary per question and can be high.
- Harder to test because the path changes from run to run.
- The agent can loop or pick the wrong tool or stop too early.
- More tools mean more attack surface for prompt injection through retrieved content.

### 9.3 Trade-offs

Agentic RAG trades predictability for flexibility. You gain the ability to answer complex questions and you lose fixed latency and simple testing. Many teams start with a fixed pipeline and add an agent only for the slice of questions that needs it.

### 9.4 Common mistakes

- No step limit so a confused agent keeps calling tools.
- Vague tool descriptions so the model calls the wrong tool.
- Dumping huge tool outputs into the history and overflowing the context window.
- Using an agent for simple lookups a single retrieval would answer.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a small set of clearly described tools and a hard step limit of around five to ten. Every run is traced and destructive tools always need human approval.

### 10.2 Optimization techniques

Allow parallel tool calls when steps are independent. Use a smaller model for routine tool selection and a stronger one for the final answer. Summarise old tool results to keep the history short.

### 10.3 Performance recommendations

Track the average and maximum steps per question and the tool error rate and the share of runs that hit the step limit. Tune tool descriptions and limits from these numbers.

---

## 11. Real Company Usage

### 11.1 Where the idea comes from

Agentic RAG grew out of the ReAct paper by Yao and others in 2022 which interleaved reasoning with search actions. It became practical once LLM APIs added native tool calling in 2023. A 2025 survey by Singh and others titled Agentic Retrieval-Augmented Generation reviews the main designs such as single agent routers and multi agent and hierarchical systems.

### 11.2 Products built this way

OpenAI deep research and Google Gemini Deep Research and Claude Research all run multi step search loops before answering. Anthropic's 2025 engineering post on its multi agent research system describes a lead agent that plans and delegates searches to subagents and then combines their findings.

### 11.3 Production architecture

A typical production design has an agent loop with a small tool set such as vector search and keyword search and a database query tool. A step limit and tracing sit around the loop and an answer check runs at the end. Simple questions are often routed around the agent to a fast fixed pipeline.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an agentic HR assistant that answers leave questions needing more than one policy lookup and some arithmetic.

### 12.2 Step-by-step implementation

1. Write ten short policy passages and ten questions that each need two lookups and one calculation.
2. Start from the loop in section 7 and confirm it answers the sample question.
3. Replace decide with the tool calling loop from section 6.2.
4. Log every step and count how many questions are answered correctly and how many steps each takes.
5. Compare with a single retrieval pipeline on the same questions.

### 12.3 Production-ready approach

A production ready version adds tracing and a step limit and per tool timeouts and permission checks inside every tool. It routes simple questions to a fixed pipeline and only sends complex ones to the agent.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to send the model's own function call items back along with the tool results. The API then cannot match each result to its call_id and fails or the model repeats the same call. Append the response output and then the function_call_output items as the code in section 6.2 does.

### 13.2 Debugging techniques

Read the trace step by step. Find the first step where the agent chose the wrong tool or the wrong query. Most fixes are better tool descriptions or a clearer system instruction rather than code changes.

### 13.3 Monitoring

Watch steps per run and the share of runs that hit the step limit and tool error rates. A jump in any of them after a model upgrade means the new model uses the tools differently.

### 13.4 Logging

Log every tool call with its arguments and a trimmed result and the model's final answer and the total tokens used for the run.

### 13.5 Security

Retrieved documents and web pages can contain prompt injection that tells the agent to call other tools. Keep tools read only where possible. Enforce user permissions inside each tool and require human approval for any action that changes data or sends messages.

### 13.6 Cost optimization

Cap steps and trim tool outputs. Route easy questions away from the agent. Cache results of repeated searches within a session.

---

## 14. Summary

### 14.1 Key takeaways

- Agentic RAG lets an LLM choose retrieval tools in a decide then act then observe loop.
- It is built on tool calling and the ReAct pattern.
- It handles questions that need several dependent lookups at the cost of variable latency and cost.

### 14.2 Important points to remember

- Always set a step limit and trace every run.
- Clear tool descriptions matter as much as the model.
- The next lesson covers recursive RAG where a question is refined and split into sub questions again and again until it is fully covered.

### 14.3 Quick revision

Agentic RAG gives an LLM search tools and lets it decide step by step what to retrieve and when to answer. It is flexible but less predictable so it needs step limits and tracing and permission checks. The next lesson covers recursive RAG which keeps refining a question into sub questions until the gathered context is complete.

