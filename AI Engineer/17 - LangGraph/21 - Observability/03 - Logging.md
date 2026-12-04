# Logging

*AI Engineer › LangGraph › Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/logging-2

LangSmith Integration covered rich LangChain-specific tracing. Logging is the complementary general-purpose tool: structured log entries written from inside nodes that flow into whatever logging infrastructure a team already runs.

This matters because a production system rarely runs LangGraph in isolation. Structured logs let agent activity show up next to logs from the API server the database and every other service in the same central tool such as Grafana Loki Elasticsearch or CloudWatch Logs.

![A node running a structured log entry written searchable filterable records over time](../images/logging-2/1786091264498-390629241.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team relying only on LangSmith found it hard to connect an agent's behaviour with events elsewhere in their system: database writes and calls to other microservices all logged through a different tool. Adding structured logging inside their nodes with the same format and fields as the rest of the company let them search one place for everything that happened to one order.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A specialised tool like LangSmith does not automatically join a team's existing logging and monitoring setup that covers the rest of the system. On-call engineers search the company log tool first.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Structured logging from inside nodes puts LangGraph activity into the team's existing logging stack so agent behaviour can be matched with everything else happening across the system.

---

## 2. Core Concepts

### 2.1 Python's standard logging module

LangGraph nodes are plain Python functions as Module 3's Simple Node topic showed. They use Python's standard logging module exactly like any other part of an application: get a named logger with logging.getLogger and call info warning error or exception on it.

### 2.2 Structured logs over plain text

A structured log entry has named fields such as node thread_id and outcome. Log tools can filter on fields like thread_id=chat-7731 directly. A plain sentence such as Finished processing the ticket can only be searched as free text. JSON lines are the most common structured format because every log tool can parse them.

### 2.3 Logging at key node lifecycle points

Log when a node starts finishes or fails. Use logger.exception inside an except block so the traceback is captured too. These are the same points where Module 20's error handling acts so the log shows which recovery path ran.

### 2.4 Correlating with thread_id

Including thread_id in every entry lets a team pull every log line for one conversation or run. Thread IDs come from Module 11. Read it from the config argument which LangGraph passes to a node when the node declares config: RunnableConfig as its second parameter.

### 2.5 A plain dict extra is not printed by default

logger.info("node_start", extra={...}) attaches fields to the log record but the default formatter ignores them. With basicConfig's usual format you only see node_start. You need a formatter that writes those fields out such as the small JSON formatter in the code section or a library such as python-json-logger or structlog.

| Log field | Purpose |
|---|---|
| node | Which node produced this log entry |
| thread_id | Which conversation or run this belongs to |
| event | node_start node_complete or node_failed |
| outcome | Success failure or a short error detail |
| duration_ms | How long the node took |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow adding structured logging to nodes**
> 
> - Configure Python's logging module with a structured formatter such as JSON.
> - Log key events inside each node: start complete and failure.
> - Include node and thread_id in every entry and read thread_id from config.
> - Ship the logs to your existing central logging system and search them there alongside other services.

![LangSmith providing rich LangChain-specific tracing versus structured logging working with any existing log infrastructure](../images/logging-2/1786091266812-823452426.png)

---

## 4. Architecture & System Design

### 4.1 Two complementary observability tools

LangSmith and structured logging serve different purposes. LangSmith gives rich LangChain-specific detail such as prompts tool arguments and token counts. Structured logs give company-wide correlation and usually much longer retention.

Be careful what you log. Prompts and model outputs often contain names phone numbers or addresses. Log ids lengths and outcomes by default and keep full text in a tool with access controls. Avoid logging an entire state dict because message lists grow with every turn and can make a single log line several kilobytes long.

---

## 5. Examples

### 5.1 A simple example

A node that logs its start completion and failure as key=value text. logger.exception records the traceback when the lookup fails.

```python
import logging
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s %(message)s")
logger = logging.getLogger("pricing")

class State(TypedDict):
    sku: str
    price: float

PRICES = {"TSHIRT-M": 499.0}

def lookup_price(state: State) -> dict:
    start = time.perf_counter()
    logger.info("event=node_start node=lookup_price sku=%s", state["sku"])
    try:
        price = PRICES[state["sku"]]
    except KeyError:
        logger.exception("event=node_failed node=lookup_price sku=%s", state["sku"])
        raise
    ms = (time.perf_counter() - start) * 1000
    logger.info("event=node_complete node=lookup_price sku=%s duration_ms=%.2f", state["sku"], ms)
    return {"price": price}

builder = StateGraph(State)
builder.add_node("lookup_price", lookup_price)
builder.add_edge(START, "lookup_price")
builder.add_edge("lookup_price", END)
graph = builder.compile()

print(graph.invoke({"sku": "TSHIRT-M", "price": 0.0}))
try:
    graph.invoke({"sku": "SHOES-9", "price": 0.0})
except KeyError:
    print("Second run failed and the traceback is in the log")
```

The first run logs event=node_start and event=node_complete with a duration of a fraction of a millisecond. The second run logs event=node_failed at ERROR level followed by the KeyError: 'SHOES-9' traceback. The exact duration you see will differ from run to run.

### 5.2 A slightly bigger example

Repeating the same log lines in every node is error-prone. A small decorator adds consistent logging with thread_id to every node.

```python
import logging
import time
from typing import TypedDict
from langchain_core.runnables import RunnableConfig
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

logging.basicConfig(level=logging.INFO, format="%(message)s")
logger = logging.getLogger("agent")

def logged_node(func):
    def wrapper(state, config: RunnableConfig):
        thread_id = config["configurable"].get("thread_id", "none")
        start = time.perf_counter()
        logger.info("node=%s thread_id=%s event=start", func.__name__, thread_id)
        try:
            result = func(state)
        except Exception as exc:
            logger.error("node=%s thread_id=%s event=failed error=%r", func.__name__, thread_id, exc)
            raise
        ms = (time.perf_counter() - start) * 1000
        logger.info("node=%s thread_id=%s event=complete duration_ms=%.1f", func.__name__, thread_id, ms)
        return result
    return wrapper

class State(TypedDict):
    question: str
    answer: str

@logged_node
def retrieve(state: State) -> dict:
    return {"answer": "Delivery takes 3 to 5 days"}

@logged_node
def respond(state: State) -> dict:
    return {"answer": state["answer"] + " for metro cities."}

builder = StateGraph(State)
builder.add_node("retrieve", retrieve)
builder.add_node("respond", respond)
builder.add_edge(START, "retrieve")
builder.add_edge("retrieve", "respond")
builder.add_edge("respond", END)
graph = builder.compile(checkpointer=MemorySaver())

config = {"configurable": {"thread_id": "chat-7731"}}
print(graph.invoke({"question": "How long is delivery?", "answer": ""}, config)["answer"])
```

Each node prints a start and a complete line tagged thread_id=chat-7731 and then the final answer Delivery takes 3 to 5 days for metro cities. Notice the wrapper does not use functools.wraps. LangGraph decides whether to pass config by reading the function signature and functools.wraps would expose the inner function's signature which has no config parameter. The run then fails with missing 1 required positional argument: 'config'.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce support platform can log every LangGraph node execution with thread_id and order_id into the same central logging system used by its other microservices. Engineers then trace a customer's full journey across the agent and every backend service in one search.

---

## 6. Code Implementation

A node with structured JSON logging. The small formatter writes every field passed through extra so the log lines are machine readable.

```python
import json
import logging
import sys
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

STANDARD_ATTRS = set(vars(logging.LogRecord("x", 0, "", 0, "", None, None))) | {"message", "asctime"}

class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        entry = {"level": record.levelname, "logger": record.name, "event": record.getMessage()}
        for key, value in vars(record).items():
            if key not in STANDARD_ATTRS:
                entry[key] = value
        return json.dumps(entry)

handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
logger = logging.getLogger("support_agent")
logger.setLevel(logging.INFO)
logger.addHandler(handler)
logger.propagate = False

class State(TypedDict):
    ticket_id: str
    status: str

def process_ticket(state: State) -> dict:
    logger.info("node_start", extra={"node_name": "process_ticket", "ticket_id": state["ticket_id"]})
    result = {"status": "processed"}
    logger.info("node_complete", extra={"node_name": "process_ticket", "ticket_id": state["ticket_id"], "outcome": "success"})
    return result

builder = StateGraph(State)
builder.add_node("process_ticket", process_ticket)
builder.add_edge(START, "process_ticket")
builder.add_edge("process_ticket", END)

graph = builder.compile()
result = graph.invoke({"ticket_id": "TCK-501", "status": "new"})
print(result)
```

The output is two JSON lines followed by the result:

```text
{"level": "INFO", "logger": "support_agent", "event": "node_start", "node_name": "process_ticket", "ticket_id": "TCK-501"}
{"level": "INFO", "logger": "support_agent", "event": "node_complete", "node_name": "process_ticket", "ticket_id": "TCK-501", "outcome": "success"}
{'ticket_id': 'TCK-501', 'status': 'processed'}
```

STANDARD_ATTRS lists the attributes every LogRecord has. Anything else on the record came from extra so the formatter copies it into the JSON.

---

## 7. Libraries & Ecosystem

- Python's standard logging module which is the base of every approach here.
- python-json-logger or structlog for production ready JSON output with timestamps.
- A central log platform such as Grafana Loki Elasticsearch Datadog or CloudWatch Logs to receive and search the entries.
- OpenTelemetry logging which can attach trace ids to log lines and is covered with tracing in the next topic.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Puts LangGraph activity into the team's existing logging and monitoring setup.
- Structured fields make logs searchable and filterable which plain text is not.
- Uses standard Python logging so there is no LangGraph-specific mechanism to learn.

### 8.2 Limitations

- Logging calls must be added to nodes by hand unlike LangSmith's automatic tracing. A decorator reduces the repetition.
- Less LangChain-specific detail than LangSmith such as full prompts and token counts.
- Logging sensitive prompt text can leak personal data into a system with wide access.

### 8.3 Alternatives to consider

For the deeper per-call detail LangSmith captures automatically the earlier LangSmith Integration topic remains the richer option. Use it alongside structured logging and not instead of it.

---

## 9. Best Practices

- Use structured logging alongside LangSmith since they serve complementary purposes.
- Include thread_id in every log entry and read it from config: RunnableConfig.
- Log at node start completion and failure and use logger.exception for failures.
- Log ids and outcomes rather than full prompts or entire state dicts.

---

## 10. Real Company Usage

The Twelve-Factor App methodology recommends that an app writes its logs as an event stream to stdout and leaves routing and storage to the platform. Container platforms such as Kubernetes and services such as AWS ECS collect stdout this way so JSON lines printed by a node reach the central log store without extra code.

Log platforms such as Grafana Loki and Elasticsearch index JSON fields so a query on thread_id or order_id returns every line for that request across services.

Combining LangSmith's LangChain-specific tracing with general-purpose structured logs is a common and practical observability setup for a production agent.

---

## 11. Hands-on Project

Here is a working order graph with JSON logging across every node. thread_id comes from config and each event carries the order_id and outcome. It runs one valid order and one order over the limit.

```python
import json
import logging
import sys
from typing import TypedDict
from langchain_core.runnables import RunnableConfig
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

STANDARD_ATTRS = set(vars(logging.LogRecord("x", 0, "", 0, "", None, None))) | {"message", "asctime"}

class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        entry = {"level": record.levelname, "event": record.getMessage()}
        for key, value in vars(record).items():
            if key not in STANDARD_ATTRS:
                entry[key] = value
        return json.dumps(entry)

handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
logger = logging.getLogger("order_agent")
logger.setLevel(logging.INFO)
logger.addHandler(handler)
logger.propagate = False

def log(event: str, node: str, state: dict, config: RunnableConfig, **fields):
    thread_id = config["configurable"]["thread_id"]
    logger.info(event, extra={"node": node, "thread_id": thread_id, "order_id": state["order_id"], **fields})

class State(TypedDict):
    order_id: str
    amount: int
    validated: bool
    confirmed: bool

def validate_order(state: State, config: RunnableConfig) -> dict:
    log("node_start", "validate_order", state, config)
    ok = 0 < state["amount"] <= 50000
    log("node_complete", "validate_order", state, config, outcome="valid" if ok else "rejected")
    return {"validated": ok}

def confirm_order(state: State, config: RunnableConfig) -> dict:
    log("node_start", "confirm_order", state, config)
    if not state["validated"]:
        log("node_complete", "confirm_order", state, config, outcome="skipped")
        return {"confirmed": False}
    log("node_complete", "confirm_order", state, config, outcome="confirmed")
    return {"confirmed": True}

builder = StateGraph(State)
builder.add_node("validate_order", validate_order)
builder.add_node("confirm_order", confirm_order)
builder.add_edge(START, "validate_order")
builder.add_edge("validate_order", "confirm_order")
builder.add_edge("confirm_order", END)

graph = builder.compile(checkpointer=MemorySaver())
for thread_id, order_id, amount in [("order-flow-501", "ORD-501", 1299), ("order-flow-502", "ORD-502", 90000)]:
    config = {"configurable": {"thread_id": thread_id}}
    result = graph.invoke({"order_id": order_id, "amount": amount, "validated": False, "confirmed": False}, config=config)
    print(result)
```

Running it prints these lines:

```text
{"level": "INFO", "event": "node_start", "node": "validate_order", "thread_id": "order-flow-501", "order_id": "ORD-501"}
{"level": "INFO", "event": "node_complete", "node": "validate_order", "thread_id": "order-flow-501", "order_id": "ORD-501", "outcome": "valid"}
{"level": "INFO", "event": "node_start", "node": "confirm_order", "thread_id": "order-flow-501", "order_id": "ORD-501"}
{"level": "INFO", "event": "node_complete", "node": "confirm_order", "thread_id": "order-flow-501", "order_id": "ORD-501", "outcome": "confirmed"}
{'order_id': 'ORD-501', 'amount': 1299, 'validated': True, 'confirmed': True}
{"level": "INFO", "event": "node_start", "node": "validate_order", "thread_id": "order-flow-502", "order_id": "ORD-502"}
{"level": "INFO", "event": "node_complete", "node": "validate_order", "thread_id": "order-flow-502", "order_id": "ORD-502", "outcome": "rejected"}
{"level": "INFO", "event": "node_start", "node": "confirm_order", "thread_id": "order-flow-502", "order_id": "ORD-502"}
{"level": "INFO", "event": "node_complete", "node": "confirm_order", "thread_id": "order-flow-502", "order_id": "ORD-502", "outcome": "skipped"}
{'order_id': 'ORD-502', 'amount': 90000, 'validated': False, 'confirmed': False}
```

Filtering these lines on thread_id=order-flow-502 shows the whole story of the rejected order: validation said rejected and confirmation was skipped. The node signature config: RunnableConfig matters. Typed as a plain dict LangGraph warns and does not pass the config in at all so the node crashes.

---

## 12. Production Tips & Debugging

- Include thread_id in every log entry so a full conversation or run can be pulled up.
- Log at clear lifecycle points: start complete and failure matching Module 20's error handling.
- Send structured logs to your existing central logging system and not a separate isolated one.
- Keep personal data out of log lines or mask it before logging.

> **Common mistake**
> 
> Relying only on LangSmith for observability and never putting LangGraph activity into the team's main logging system. It then becomes hard to match agent behaviour with everything else happening in production. A second mistake is passing extra fields with a plain text formatter and assuming they are being recorded when they are silently dropped.

---

## 13. Summary

Structured logging from inside nodes with Python's logging module puts LangGraph activity into a team's existing logging stack. It complements LangSmith's automatic tracing.

- Include thread_id in every entry and read it from config: RunnableConfig.
- Use a JSON formatter so extra fields are actually written.
- The next topic Tracing covers the deeper mechanics of following one request across a graph's execution.

