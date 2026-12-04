# Pydantic State

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/pydantic-state

The previous topic covered TypedDict which gives static type checking with zero runtime cost but no runtime checks. A Pydantic BaseModel can also be the state schema of a graph. Then LangGraph validates the state with Pydantic when it hands the state to a node.

This is the same BaseModel and Field you met in the Pydantic module of the FastAPI part of this course. The constraints work the same way. What is different is when the validation happens inside a graph and what you get back from invoke. Both details surprise people so this lesson tests them directly.

![A Pydantic BaseModel providing genuine real runtime validation bad state rejected immediately](../images/pydantic-state/1786063441892-438511648.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Vikram's team built a refund agent with TypedDict state. A partner system once sent amount as "-499" in a string. The graph accepted it and three nodes later the payout node crashed while comparing a string with a number. They switched the state to a Pydantic model with amount: float = Field(gt=0). The same bad request now failed at the very first node with a clear message that named the amount field. They still had to learn one more rule. A wrong value written by the last node of the graph is not checked by anyone.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Agent state often starts from data you do not control such as API requests and webhook payloads and LLM output. With TypedDict a bad value slips in and fails far from where it entered. Debugging that costs time and in money related flows a silent bad value can cost much more.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Pydantic state stops bad input at the door with a precise error. It also gives nodes a model with attribute access and default values. Knowing exactly when the checks run lets you rely on them where they work and add your own checks where they do not.

---

## 2. Core Concepts

### 2.1 Using BaseModel as the state schema

Pass a BaseModel subclass to StateGraph(State). Each node receives an instance of that model so it reads fields as state.query instead of state["query"]. Nodes still return a plain dict with only the fields they changed.

### 2.2 Field constraints work as in FastAPI

Everything from the FastAPI Field topic carries over. ge and le bound numbers. min_length and pattern check strings. Default values fill fields that the input leaves out. field_validator lets you write your own checks or clean up a value.

### 2.3 When validation runs

LangGraph builds a fresh model instance from the current state each time a node is about to run. That is when Pydantic validates. So bad graph input is rejected before the first node runs. A bad value written by one node is rejected when the next node starts. The update dict a node returns is not validated by itself. A bad value written by the last node therefore reaches the final result unchecked.

### 2.4 What invoke returns

invoke returns a plain dict and not a model instance. The dict holds the values that were written into the state: your input and the updates from nodes. Defaults and changes made by validators are visible inside nodes but they are not written back into the state unless a node returns them. Pydantic also coerces values by default so a string "3" for an int field becomes 3 inside the node. Set model_config = ConfigDict(strict=True) to reject such values instead.

### 2.5 When Pydantic state is worth the cost

Validation runs before every node so it costs some time on each step. For a few small fields the cost is tiny compared with an LLM call. For large state objects or very hot graphs measure it. Choose Pydantic when state comes from untrusted sources or when a bad value would cause real harm such as a wrong payment.

| Question | TypedDict State | Pydantic State |
|---|---|---|
| Node reads fields as | state["query"] | state.query |
| Bad graph input | Accepted silently | ValidationError before the first node |
| Bad value written by a middle node | Accepted silently | ValidationError when the next node starts |
| Bad value written by the last node | Accepted silently | Accepted silently |
| Type of invoke result | dict | dict |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow for Pydantic state**
> 
> - Define a BaseModel with Field constraints for the values that matter.
> - Add model_config = ConfigDict(strict=True) if silent type coercion is not acceptable.
> - Pass the model to StateGraph(State).
> - Write nodes that read attributes and return a dict of changed fields.
> - Catch pydantic.ValidationError around invoke and turn it into a clear error for the caller.
> - Add a final check node or validate the result yourself if the last node's output must be valid.

![TypedDict offering genuinely static checking only Pydantic offering genuinely real actual runtime validation](../images/pydantic-state/1786063443903-356616086.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows Field constraints from the FastAPI course applied to graph state. In a real service you often validate twice in a simple way. FastAPI validates the HTTP request body and the graph's Pydantic state validates what flows between nodes. If both use the same model you write each rule once.

![Pydantic Field applying genuine constraints directly from the earlier FastAPI course](../images/pydantic-state/1786063445555-269305877.png)

### 4.2 Guarding the final output

Because the last node's update is not checked a common pattern is to end the graph with a small validate node that reads the full state. Since LangGraph builds the model before that node runs any bad value written earlier fails there. Another option is to call State.model_validate(result) on the dict that invoke returns.

---

## 5. Examples

### 5.1 A simple example

The node receives a model instance and the graph returns a dict.

```python
from pydantic import BaseModel, Field
from langgraph.graph import StateGraph, START, END

class State(BaseModel):
    query: str
    retry_count: int = Field(default=0, ge=0, le=5)

def process(state: State) -> dict:
    print("node got", type(state).__name__, state.query, state.retry_count)
    return {"retry_count": state.retry_count + 1}

builder = StateGraph(State)
builder.add_node("process", process)
builder.add_edge(START, "process")
builder.add_edge("process", END)
graph = builder.compile()

result = graph.invoke({"query": "hello", "retry_count": 0})
print(type(result).__name__, result)
```

Output:

```text
node got State hello 0
dict {'query': 'hello', 'retry_count': 1}
```

### 5.2 A slightly bigger example

A negative retry count is rejected before the node runs. A string "3" is accepted because Pydantic coerces it to the integer 3 in its default lax mode.

```python
from pydantic import BaseModel, Field, ValidationError
from langgraph.graph import StateGraph, START, END

class State(BaseModel):
    query: str
    retry_count: int = Field(default=0, ge=0, le=5)

def process(state: State) -> dict:
    return {"retry_count": state.retry_count + 1}

builder = StateGraph(State)
builder.add_node("process", process)
builder.add_edge(START, "process")
builder.add_edge("process", END)
graph = builder.compile()

try:
    graph.invoke({"query": "hello", "retry_count": -1})
except ValidationError as e:
    error = e.errors()[0]
    print("Rejected:", error["loc"], error["msg"])

print(graph.invoke({"query": "hello", "retry_count": "3"}))
```

Output:

```text
Rejected: ('retry_count',) Input should be greater than or equal to 0
{'query': 'hello', 'retry_count': 4}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A payments assistant keeps amount and currency and account_id in a Pydantic state model with strict mode on. The API layer catches ValidationError and returns HTTP 422 with the field name. The graph ends with a validate node so a bug in the last calculation step cannot produce an invalid refund amount.

---

## 6. Code Implementation

This code proves the timing rules from section 2.3. bump raises retry_count by one. Starting at 5 it writes 6 which breaks le=5. In the two node graph check catches it. In the one node graph nothing runs after bump so the bad value is returned.

```python
from pydantic import BaseModel, Field, ValidationError
from langgraph.graph import StateGraph, START, END

class State(BaseModel):
    query: str
    retry_count: int = Field(default=0, ge=0, le=5)

def bump(state: State) -> dict:
    return {"retry_count": state.retry_count + 1}

def check(state: State) -> dict:
    print("check sees retry_count =", state.retry_count)
    return {}

two_nodes = StateGraph(State)
two_nodes.add_node("bump", bump)
two_nodes.add_node("check", check)
two_nodes.add_edge(START, "bump")
two_nodes.add_edge("bump", "check")
two_nodes.add_edge("check", END)
graph = two_nodes.compile()

print(graph.invoke({"query": "hi", "retry_count": 2}))
try:
    graph.invoke({"query": "hi", "retry_count": 5})
except ValidationError as e:
    print("Caught before check ran:", e.errors()[0]["msg"])

one_node = StateGraph(State)
one_node.add_node("bump", bump)
one_node.add_edge(START, "bump")
one_node.add_edge("bump", END)
print("No later node so no check:", one_node.compile().invoke({"query": "hi", "retry_count": 5}))
```

Output:

```text
check sees retry_count = 3
{'query': 'hi', 'retry_count': 3}
Caught before check ran: Input should be less than or equal to 5
No later node so no check: {'query': 'hi', 'retry_count': 6}
```

The last line is the important one. A retry_count of 6 came out of a graph whose schema says the maximum is 5.

---

## 7. Libraries & Ecosystem

- Pydantic v2 provides BaseModel and Field and field_validator and ConfigDict. It is the same library used in the FastAPI part of this course.
- pydantic.ValidationError is raised by invoke when state fails validation. Its errors() method lists each failing field.
- StateGraph accepts a BaseModel subclass directly as its state schema.
- The Structured Output module later in this course uses Pydantic to validate LLM output which is a related but separate use.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Bad input is rejected before the first node with an error that names the field.
- Bad values written by a middle node are caught as soon as the next node starts.
- Nodes get attribute access and default values and custom validators.
- You reuse the Field knowledge from the FastAPI course.

### 8.2 Limitations

- The update a node returns is not validated so the last node can write an invalid value.
- invoke returns a plain dict. Defaults and validator changes are not written back into the state.
- Lax mode coerces values like "3" into 3 unless you enable strict mode.
- Validation runs before every node which adds some overhead on large state.

### 8.3 Alternatives to consider

For simple trusted internal state TypedDict from the previous topic is lighter. A common middle path is TypedDict for the graph state plus a Pydantic model that validates the request at the API boundary before invoke. The next topic covers dataclasses which give attribute access and defaults without validation.

---

## 9. Best Practices

- Use Pydantic state when state comes from untrusted input or when a bad value is costly.
- Turn on strict mode for fields where silent coercion could hide a bug such as amounts and IDs.
- End important graphs with a validate node or call model_validate on the result.
- Catch ValidationError at the API layer and return the field name and message to the caller.
- Have nodes return the values they rely on instead of relying on defaults that never reach the final state.

---

## 10. Real Company Usage

The LangGraph documentation supports Pydantic models as state schemas. It also warns that the graph output is not a model instance and that Pydantic state is slower than TypedDict or dataclass state. Test the exact validation behaviour on the LangGraph version you use as this lesson did.

Teams that already use Pydantic with FastAPI often reuse the same models for graph state so one set of rules covers the API and the graph.

Domains such as payments and healthcare and legal workflows have the strongest reason to validate state at runtime because a silent bad value there can cause real harm.

---

## 11. Hands-on Project

Build a refund decision graph with strict Pydantic state. The order ID must match a pattern and the amount must be positive and at most 50000 rupees. The reason is stripped by a validator. Then feed it one good input and three bad ones.

```python
from pydantic import BaseModel, ConfigDict, Field, ValidationError, field_validator
from langgraph.graph import StateGraph, START, END

class RefundState(BaseModel):
    model_config = ConfigDict(strict=True)
    order_id: str = Field(pattern=r"^ORD-\d{6}$")
    amount: float = Field(gt=0, le=50000)
    reason: str = Field(min_length=5)
    decision: str = ""

    @field_validator("reason")
    @classmethod
    def strip_reason(cls, value: str) -> str:
        return value.strip()

def decide(state: RefundState) -> dict:
    verdict = "auto refund" if state.amount <= 2000 else "send to finance team"
    return {"decision": f"{state.order_id}: {verdict} ({state.reason})"}

builder = StateGraph(RefundState)
builder.add_node("decide", decide)
builder.add_edge(START, "decide")
builder.add_edge("decide", END)
graph = builder.compile()

good = {"order_id": "ORD-123456", "amount": 1499.0, "reason": "  item arrived damaged  "}
print(graph.invoke(good)["decision"])

bad_inputs = [
    {"order_id": "123456", "amount": 1499.0, "reason": "item arrived damaged"},
    {"order_id": "ORD-123456", "amount": -10.0, "reason": "item arrived damaged"},
    {"order_id": "ORD-123456", "amount": "1499", "reason": "item arrived damaged"},
]
for bad in bad_inputs:
    try:
        graph.invoke(bad)
    except ValidationError as e:
        error = e.errors()[0]
        print("Rejected", error["loc"][0], "->", error["type"])
```

Output:

```text
ORD-123456: auto refund (item arrived damaged)
Rejected order_id -> string_pattern_mismatch
Rejected amount -> greater_than
Rejected amount -> float_type
```

The third bad input sent amount as the string "1499". Strict mode rejected it where lax mode would have quietly converted it. The validator stripped the spaces around the reason before the node read it.

---

## 12. Production Tips & Debugging

- If a ValidationError appears in the middle of a run look at the node that ran just before. It wrote the bad value.
- If an invalid value appears in the final result the last node wrote it. Add a validate node at the end.
- If a default value is missing from the result remember defaults are not written back. Return the value from a node if callers need it.
- If strict mode rejects values from JSON make sure numbers arrive as numbers and not strings.

> **Common mistake**
> 
> Believing Pydantic state guarantees that the final result is valid. Validation runs when a node receives state. The last node's update and the returned dict are never validated unless you add that check.

---

## 13. Summary

Pydantic state validates the graph state with Pydantic each time a node is about to run. Bad input fails before the first node and bad values from a middle node fail at the next node.

- invoke still returns a plain dict and the last node's output is not checked.
- Use Field constraints and strict mode and a final validate node for state that must be correct.
- The next topic covers Dataclass State which gives attribute access and defaults without validation.

