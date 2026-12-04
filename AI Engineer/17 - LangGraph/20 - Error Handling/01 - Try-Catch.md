# Try/Catch

*AI Engineer › LangGraph › Error Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/try-catch

You have already used try and except in this course: in the Error Handling Node lesson of Module 3 and in the Tool Errors lesson of Module 9. This module makes error handling its own subject. It starts with the building block everything else rests on: Python's try and except (what most languages call try and catch) applied with care across a whole graph.

The mechanism is not new. What is new is the set of decisions around it. Which exceptions should a node catch and which should it let escape? What does LangGraph do with an exception that escapes? Where should a caught error be recorded so that later nodes can react to it? Getting these answers right is the difference between a graph that fails loudly and recovers and one that hides problems or crashes halfway through a job.

![A node's risky call try wrapping it except catching it keeping the graph alive](../images/try-catch/1786090629242-542311238.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A logistics startup in Pune protected its tool calling nodes carefully using the Module 9 pattern. Its plain data processing nodes had no protection at all. One morning a seller uploaded a pincode with a stray letter in it. The parsing node raised a ValueError and the whole delivery estimate run crashed. Customers saw a blank screen instead of a clear message asking them to fix the pincode.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When error handling is careful in some nodes and missing in others the gaps are exactly where production failures appear. When it is too broad the opposite happens: real bugs get swallowed and the graph returns wrong answers that look fine.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A consistent rule for every node (catch the errors you can handle and let the rest escape on purpose) closes both gaps. Later topics in this module such as retry policies and fallback models and circuit breakers all build on this rule.

---

## 2. Core Concepts

### 2.1 What happens when a node raises

If a node raises an exception and nothing catches it LangGraph stops the run and the same exception comes out of graph.invoke(). Nodes that finished in earlier steps are not lost if you compiled the graph with a checkpointer. Their state updates are already saved. You can inspect the saved state and resume the run from the failed node once the cause is fixed. You do that by calling graph.invoke() again with None as the input and the same config. Section 5.1 shows this.

### 2.2 Catch specific exceptions and not everything

Catch an exception type you know how to handle such as ValueError from bad input. A bare except or a broad except Exception also catches bugs like KeyError from a typo and the run carries on with wrong data. Also separate transient errors from permanent ones. A ConnectionError or a timeout may succeed on a second attempt so it is often better to let it escape and have a retry policy (the next topic) run the node again. A ValueError from a malformed pincode will fail every time so catch it and record it.

### 2.3 An error field and a route

When a node catches an error it should write it to a dedicated state field such as error. That is the Error Handling Node pattern from Module 3. A conditional edge then reads the field and sends the run to a node that handles the failure. This is cleaner than making every later node begin with if state['error']: return {}.

### 2.4 A checklist and not a one-off decision

Treat error handling as an item on your code review checklist. For every node ask three questions. What can fail here? Can this node do something useful about it? If not who should handle it: a retry policy or a router or the caller of graph.invoke()?

### 2.5 Do not catch what LangGraph needs

Some LangGraph features work by raising exceptions inside your node. interrupt() pauses the graph by raising GraphInterrupt which is a subclass of Exception. If you wrap interrupt() in try and except Exception you catch that signal and the graph never pauses. Keep interrupt() and calls that might interrupt outside broad try blocks. Section 5.2 shows the bug and the fix.

| Node type | Typical failures | Usual handling |
|---|---|---|
| Tool calling nodes | Bad tool arguments and tool exceptions | Covered in Module 9 Tool Errors |
| Plain computational nodes | ValueError and TypeError and KeyError on unexpected input | Validate input and catch specific errors into an error field |
| LLM nodes | Network errors and rate limits and timeouts | Let them escape to a retry policy or a fallback model |
| Human input nodes | None to catch: interrupt() raises on purpose | Never wrap interrupt() in a broad except |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow applying try-catch systematically**
> 
> - List every node in the graph and not just the obviously risky ones.
> - For each node write down what can fail and whether the failure is transient or permanent.
> - Wrap only the risky lines in try and catch only the specific exception types this node can handle.
> - Record handled failures in one standard error field and route on it with a conditional edge.
> - Let transient errors and unknown errors escape so a retry policy or the caller deals with them. Compile with a checkpointer so finished work survives a crash.

![Try-catch already seen in Module 3's Error Handling Node and Module 9's Tool Errors](../images/try-catch/1786090631169-258534922.png)

---

## 4. Architecture & System Design

### 4.1 Consistency as the actual goal

The value this topic adds is consistency. Every node follows the same rule and every handled error lands in the same field. Then the graph's routing and logging and alerts can treat all failures the same way. A reviewer can read any node and know what happens when it fails.

---

## 5. Examples

### 5.1 A failed run and a resume

This delivery estimate graph has a courier API node that fails on its first call. There is no try in the node. The ConnectionError escapes and stops the run but the checkpointer has already saved the work of find_zone. After the problem clears the run resumes from ask_courier without repeating earlier steps.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import StateGraph, START, END


class State(TypedDict):
    pincode: str
    zone: str
    eta_days: int


attempts = {"courier_api": 0}


def find_zone(state: State) -> dict:
    return {"zone": "west" if state["pincode"].startswith("4") else "other"}


def ask_courier(state: State) -> dict:
    attempts["courier_api"] += 1
    if attempts["courier_api"] == 1:
        raise ConnectionError("courier API did not respond")
    return {"eta_days": 2 if state["zone"] == "west" else 5}


builder = StateGraph(State)
builder.add_node("find_zone", find_zone)
builder.add_node("ask_courier", ask_courier)
builder.add_edge(START, "find_zone")
builder.add_edge("find_zone", "ask_courier")
builder.add_edge("ask_courier", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "order-501"}}
try:
    graph.invoke({"pincode": "411001"}, config)
except ConnectionError as e:
    print("run stopped:", e)

snapshot = graph.get_state(config)
print("saved so far:", snapshot.values)
print("next node:", snapshot.next)

print("resumed:", graph.invoke(None, config))
```

```text
run stopped: courier API did not respond
saved so far: {'pincode': '411001', 'zone': 'west'}
next node: ('ask_courier',)
resumed: {'pincode': '411001', 'zone': 'west', 'eta_days': 2}
```

For a transient failure like this one letting the exception escape is the right choice. The retry policies lesson shows how LangGraph can rerun the node automatically.

### 5.2 A try block that breaks human approval

This node asks a human to approve a refund. The developer wrapped interrupt() in try and except Exception to be safe. The broad except catches GraphInterrupt so the graph never pauses and every refund is silently refused.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt


class State(TypedDict):
    refund: int
    approved: bool


def approve_refund(state: State) -> dict:
    try:
        answer = interrupt(f"Approve a refund of Rs {state['refund']}?")
    except Exception:
        answer = "no"
    return {"approved": answer == "yes"}


builder = StateGraph(State)
builder.add_node("approve_refund", approve_refund)
builder.add_edge(START, "approve_refund")
builder.add_edge("approve_refund", END)
graph = builder.compile(checkpointer=InMemorySaver())

result = graph.invoke({"refund": 2500, "approved": False}, {"configurable": {"thread_id": "r1"}})
print(result)
```

```text
{'refund': 2500, 'approved': False}
```

Remove the try block and the graph pauses as it should. The caller sees the question in __interrupt__ and resumes the run with Command(resume=...).

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import StateGraph, START, END
from langgraph.types import Command, interrupt


class State(TypedDict):
    refund: int
    approved: bool


def approve_refund(state: State) -> dict:
    answer = interrupt(f"Approve a refund of Rs {state['refund']}?")
    return {"approved": answer == "yes"}


builder = StateGraph(State)
builder.add_node("approve_refund", approve_refund)
builder.add_edge(START, "approve_refund")
builder.add_edge("approve_refund", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "r1"}}
paused = graph.invoke({"refund": 2500, "approved": False}, config)
print(paused["__interrupt__"][0].value)
print(graph.invoke(Command(resume="yes"), config))
```

```text
Approve a refund of Rs 2500?
{'refund': 2500, 'approved': True}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document processing pipeline ran a systematic error handling review across all seven of its nodes. The tool calling and LLM nodes were well protected. Three plain data transformation nodes had no protection at all and one LLM node had a broad except that hid an expired API key for two days. The team added specific catches with an error field to the three transformation nodes. It removed the broad except so key errors reached the alerting system immediately.

---

## 6. Code Implementation

A plain computational node that used to have no protection now catches the one error it can handle and records it in the error field.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    raw_data: str
    parsed_value: float
    error: str

def parse_value(state: State) -> dict:
    try:
        value = float(state["raw_data"])
        return {"parsed_value": value, "error": ""}
    except ValueError as e:
        return {"parsed_value": 0.0, "error": f"Could not parse '{state['raw_data']}' as a number: {e}"}

builder = StateGraph(State)
builder.add_node("parse_value", parse_value)
builder.add_edge(START, "parse_value")
builder.add_edge("parse_value", END)

graph = builder.compile()
good_result = graph.invoke({"raw_data": "42.5", "parsed_value": 0.0, "error": ""})
bad_result = graph.invoke({"raw_data": "not a number", "parsed_value": 0.0, "error": ""})
print("Good input:", good_result)
print("Bad input:", bad_result)
```

```text
Good input: {'raw_data': '42.5', 'parsed_value': 42.5, 'error': ''}
Bad input: {'raw_data': 'not a number', 'parsed_value': 0.0, 'error': "Could not parse 'not a number' as a number: could not convert string to float: 'not a number'"}
```

The bad input no longer crashes the run. The caller gets a normal result with a readable error message. Only ValueError is caught. A KeyError from a missing raw_data key would still escape because that is a bug in the caller and not bad data.

---

## 7. Libraries & Ecosystem

- Python's try and except and finally: the same mechanism used in Modules 3 and 9.
- The logging module: use log.error() or log.exception() inside except blocks so handled errors are still visible.
- LangGraph checkpointers such as InMemorySaver for local work or a database backed saver in production so a crash does not lose finished steps.
- langgraph.errors: exception types such as GraphRecursionError that LangGraph itself raises from graph.invoke().

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Closes the gaps that inconsistent error handling leaves in plain computational nodes.
- Reuses a well understood Python pattern so there is nothing new to install.
- A single error field plus a conditional edge makes failure handling predictable across the graph.

### 8.2 Limitations

- Reviewing every node takes deliberate effort and has to be repeated when nodes change.
- Catching too broadly hides real bugs and can swallow LangGraph's own signals such as interrupts.
- try and except alone does not retry or slow down. Transient failures need the tools in the next topics.

### 8.3 Alternatives to consider

For automatic retries of transient failures see Retry Policies which is the next topic in this module. It is the structured version of the Retry Node pattern from Module 3.

---

## 9. Best Practices

- Review every node for error handling and not just the ones that look risky.
- Catch specific exception types and avoid bare except and broad except Exception.
- Keep the try block small: wrap only the line that can fail so you do not catch errors from unrelated code.
- Log every handled error with enough context (the input values and the node name) to debug it later.
- Use one error field convention and route on it with a conditional edge.
- Never wrap interrupt() in a broad except.

---

## 10. Real Company Usage

Production teams commonly run an error handling review across a whole graph before calling it production ready. The review looks at what each node catches and what it lets escape.

Code review checklists for LangGraph applications usually include error handling coverage as a standard item next to tests and logging.

Teams that run graphs for long jobs compile them with a persistent checkpointer. A crash at step 9 of 10 then costs one step and not the whole job.

---

## 11. Hands-on Project

Here is a billing graph where every node follows the rule. parse_inputs catches only ValueError and TypeError and logs them. It also checks the business rule that price and quantity must be positive. A conditional edge sends failed runs to report_error so apply_gst (18 percent GST) never needs its own error check.

```python
import logging
from typing import TypedDict

from langgraph.graph import StateGraph, START, END

logging.basicConfig(level=logging.ERROR, format="%(levelname)s %(name)s: %(message)s")
log = logging.getLogger("billing")


class State(TypedDict):
    raw_price: str
    raw_quantity: str
    total: float
    error: str


def parse_inputs(state: State) -> dict:
    try:
        price = float(state["raw_price"])
        quantity = int(state["raw_quantity"])
    except (ValueError, TypeError) as e:
        log.error("bad input price=%r quantity=%r: %s", state["raw_price"], state["raw_quantity"], e)
        return {"total": 0.0, "error": f"Invalid input: {e}"}
    if price < 0 or quantity <= 0:
        return {"total": 0.0, "error": "Price must be positive and quantity at least 1"}
    return {"total": price * quantity, "error": ""}


def apply_gst(state: State) -> dict:
    return {"total": round(state["total"] * 1.18, 2)}


def report_error(state: State) -> dict:
    return {"total": 0.0}


def route_after_parse(state: State) -> str:
    return "report_error" if state["error"] else "apply_gst"


builder = StateGraph(State)
builder.add_node("parse_inputs", parse_inputs)
builder.add_node("apply_gst", apply_gst)
builder.add_node("report_error", report_error)
builder.add_edge(START, "parse_inputs")
builder.add_conditional_edges("parse_inputs", route_after_parse, ["apply_gst", "report_error"])
builder.add_edge("apply_gst", END)
builder.add_edge("report_error", END)

graph = builder.compile()
start = {"total": 0.0, "error": ""}
print("Valid input:", graph.invoke({**start, "raw_price": "199.50", "raw_quantity": "3"}))
print("Invalid input:", graph.invoke({**start, "raw_price": "Rs 199", "raw_quantity": "3"}))
print("Zero quantity:", graph.invoke({**start, "raw_price": "199.50", "raw_quantity": "0"}))
```

```text
Valid input: {'raw_price': '199.50', 'raw_quantity': '3', 'total': 706.23, 'error': ''}
ERROR billing: bad input price='Rs 199' quantity='3': could not convert string to float: 'Rs 199'
Invalid input: {'raw_price': 'Rs 199', 'raw_quantity': '3', 'total': 0.0, 'error': "Invalid input: could not convert string to float: 'Rs 199'"}
Zero quantity: {'raw_price': '199.50', 'raw_quantity': '0', 'total': 0.0, 'error': 'Price must be positive and quantity at least 1'}
```

Run this script and check the three results. The valid order gets GST added. The malformed price is caught and logged at the very first node and never reaches the GST step. The zero quantity is caught by an explicit check because it is not a Python error at all: the code would happily compute a total of zero.

---

## 12. Production Tips & Debugging

- Run an error handling review across every node before calling a graph production ready.
- Add error handling coverage as a standing code review item for any new node.
- Test each node with invalid input on purpose and confirm the error lands in the error field.
- Search your code for except Exception and bare except and justify each one.

> **Common mistake**
> 
> Protecting only the obviously risky nodes (tool calls and model calls) and leaving plain computational nodes unprotected. Simple parsing or transformation logic fails on unexpected input too. The opposite mistake is just as common: a broad except Exception that returns a default value and hides a real bug.

---

## 13. Summary

try and except is the same mechanism you used in Modules 3 and 9. In this module it becomes a rule applied to every node: catch what you can handle and record it then let everything else escape on purpose.

- An uncaught exception stops the run and comes out of graph.invoke(). A checkpointer keeps finished steps so you can resume.
- Catch specific exception types. Let transient errors reach a retry policy.
- Record handled errors in one error field and route on it.
- Never catch GraphInterrupt by wrapping interrupt() in a broad except.
- The next topic Retry Policies covers automatic retries for transient failures.

