# Self-Healing Agent

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/self-healing-agent

Reflection Agent in the previous topic improved an answer that already worked. Self-Healing Agent deals with a different situation: a step fails at runtime. It combines Module 20's error handling and Module 17's self-correction and Module 12's human in the loop interrupt into one agent. The agent classifies each failure and repairs it by itself when it can and pauses for a human only when it cannot recover alone.

Failures are not all the same. A malformed tool argument such as a date in the wrong format can be fixed by the model. A missing permission or a business rule cannot be fixed by retrying and needs a person. A timeout needs neither and just needs another try which is the subject of the next topic. This pattern makes that distinction explicit instead of treating every error the same way.

![Self-Healing Agent detects its own failure then repairs it no human paged for a recoverable error](../images/self-healing-agent/1786095498310-860039986.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A clinic booking agent often failed its booking tool call because the model passed dates like 05/12/2026 while the tool expected 2026-12-05. The team's error handling sent every failure to a support person so the queue filled with errors the agent could have fixed itself. They changed the graph so that argument validation errors went back to the model with the exact error message for a corrected call. Only permission and policy errors were escalated. Human escalations dropped sharply and the remaining ones were the cases that really needed a person.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Treating every runtime failure the same way has two bad outcomes. If everything escalates the team is buried in alerts for trivial mistakes. If everything retries the agent burns calls on errors that will never succeed and the user waits for nothing.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A Self-Healing Agent adds a classification step after a failure. Self-fixable errors go to a bounded repair loop. Errors that need a person go to an interrupt that pauses the graph until someone decides. Every repair attempt is counted so the agent cannot loop forever.

---

## 2. Core Concepts

### 2.1 Classifying failures not just catching them

Module 20's try and except catches an error. A self-healing agent goes one step further and decides what kind of error it is. The most reliable way is by exception type rather than by searching message text. Pydantic's ValidationError or a ValueError from bad arguments is usually self-fixable. PermissionError or an authentication error needs a person. TimeoutError or a rate limit is transient and belongs to the Retry Agent pattern.

### 2.2 Self-correction for fixable errors exactly Module 17

For a self-fixable error the agent sends the failed arguments and the exact error message back to the model and asks for corrected arguments. Module 17's self-correction works far better with a concrete error such as day: Input should be a valid date than with a vague request to try again. Asking for the corrected arguments as Module 19 structured output means the repaired call is validated before it runs.

### 2.3 Human escalation for the rest exactly Module 12

Errors that the agent cannot fix go to Module 12's interrupt. The graph saves its state through a checkpointer and returns the interrupt payload to the caller. A person reviews it and the graph resumes with Command(resume=...) carrying their decision. An interrupt can only be resumed when the graph was compiled with a checkpointer and invoked with a thread_id.

### 2.4 Bounding self-repair attempts exactly Module 20

Repair needs a limit too. A counter in state caps the number of repair attempts as in Module 20. When the cap is reached a still failing self-fixable error is escalated instead of retried again. This stops the agent from quietly spending its whole budget on something it cannot fix.

### 2.5 Self-healing inside a ReAct loop

In a normal tool calling agent from Module 9 the repair step does not need its own node. ToolNode turns an argument error into a ToolMessage with status error. The agent node sees it on the next turn and usually calls the tool again with fixed arguments. Section 5.1 shows this behaviour. A separate classification gate is worth adding when you need different handling for each failure type or human escalation.

| Failure type | Typical errors | Handled by |
|---|---|---|
| Self-fixable | ValidationError and ValueError from bad arguments | Module 17 self-correction with the error message |
| Transient | TimeoutError and ConnectionError and rate limits | Retry with backoff (next topic) |
| Needs a human | PermissionError and auth failures and policy blocks | Module 12 interrupt and resume |
| Unknown | Anything not classified | Escalate by default |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Self-Healing Agent**
> 
> - A tool call or node fails and Module 20's error handling catches the exception.
> - The agent classifies the failure by exception type as self-fixable or transient or needs human.
> - A self-fixable failure goes to a repair node that asks the model for corrected arguments using the exact error message. The repaired call runs again until it succeeds or the repair cap is reached.
> - A failure that needs a human or that hits the repair cap goes to Module 12's interrupt.
> - When the person resumes the graph their decision is fed back in and the call is attempted again or cancelled.

![A failed tool call classified self-repaired and retried if recoverable otherwise escalated to a human](../images/self-healing-agent/1786095500447-982172116.png)

---

## 4. Architecture & System Design

### 4.1 A classification gate before recovery

The new piece in this pattern is the classification gate after the failing node. It routes to one of three places: the repair node or the escalation node or the end. Both the repair node and the escalation node loop back to the failing step so every path goes through the same validation. State carries the arguments and the last error and its kind and the repair count and a log of what happened.

---

## 5. Examples

### 5.1 A simple example

LangGraph's prebuilt ToolNode already performs the first classification. By default it catches argument validation errors and returns them to the model as a ToolMessage with status error. The model can then correct its own call on the next turn. Any other exception is raised so your own error handling can deal with it.

```python
from datetime import date
from langchain_core.messages import AIMessage
from langchain_core.tools import tool
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

@tool
def book_appointment(day: date, city: str) -> str:
    """Book a clinic appointment on a given day."""
    if city == "Pune":
        raise PermissionError("clinic in Pune not enabled for this account")
    return f"Booked for {day.isoformat()} in {city}"

builder = StateGraph(MessagesState)
builder.add_node("tools", ToolNode([book_appointment]))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

calls = [
    {"day": "2026-12-05", "city": "Delhi"},
    {"day": "05/12/2026", "city": "Delhi"},
    {"day": "2026-12-05", "city": "Pune"},
]
for args in calls:
    request = AIMessage(content="", tool_calls=[{"name": "book_appointment", "args": args, "id": "call_1"}])
    try:
        reply = graph.invoke({"messages": [request]})["messages"][-1]
        print(f"{reply.status}: {reply.content}\n")
    except Exception as e:
        print(f"raised {type(e).__name__}: {e}\n")
```

Output:

```text
success: Booked for 2026-12-05 in Delhi

error: Error invoking tool 'book_appointment' with kwargs {'day': '05/12/2026', 'city': 'Delhi'} with error:
 day: Input should be a valid date or datetime, invalid character in year
 Please fix the error and try again.

raised PermissionError: clinic in Pune not enabled for this account
```

### 5.2 A slightly bigger example

Escalating an error the agent cannot fix. The graph pauses with an interrupt and saves its state in a checkpointer. A person later resumes the same thread with their decision.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.types import interrupt, Command

class State(TypedDict, total=False):
    error: str
    decision: str

def escalate(state: State) -> dict:
    decision = interrupt({"error": state["error"], "options": ["retry_with_admin", "cancel"]})
    return {"decision": decision}

builder = StateGraph(State)
builder.add_node("escalate", escalate)
builder.add_edge(START, "escalate")
builder.add_edge("escalate", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "ticket-4821"}}
paused = graph.invoke({"error": "403: GST portal token lacks filing scope"}, config)
print("Waiting for human:", paused["__interrupt__"][0].value)
final = graph.invoke(Command(resume="cancel"), config)
print("Human decided:", final["decision"])
```

Output:

```text
Waiting for human: {'error': '403: GST portal token lacks filing scope', 'options': ['retry_with_admin', 'cancel']}
Human decided: cancel
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal finance automation agent logged every tool failure with its exception type for a month before changing anything. Most failures turned out to be argument validation errors such as wrong date formats or missing fields and those were moved to an automatic repair loop with a cap of two attempts. Permission and policy failures kept going to a review queue through an interrupt. The review queue became much smaller and every item in it needed a human decision.

---

## 6. Code Implementation

A failure classifier that uses exception types instead of matching words in the error message. The repair node asks the model for corrected arguments as structured output so the fixed call is validated by Pydantic before it runs. The classifier part runs without an API key. The repair node needs one.

```python
from datetime import date
import openai
from pydantic import BaseModel, ValidationError
from langchain_openai import ChatOpenAI

class BookingArgs(BaseModel):
    day: date
    city: str

FIXABLE = (ValidationError, ValueError, KeyError)
TRANSIENT = (TimeoutError, ConnectionError, openai.APITimeoutError, openai.RateLimitError)
NEEDS_HUMAN = (PermissionError, openai.AuthenticationError)

def classify_failure(error: Exception) -> str:
    if isinstance(error, TRANSIENT):
        return "retry"
    if isinstance(error, NEEDS_HUMAN):
        return "needs_human"
    if isinstance(error, FIXABLE):
        return "self_fixable"
    return "needs_human"

repair_model = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(BookingArgs)

def self_correct(state: dict) -> dict:
    fixed = repair_model.invoke(
        "A tool call failed. Return corrected arguments only.\n"
        f"Arguments: {state['args']}\nError: {state['error']}\n"
        "Dates must be ISO format YYYY-MM-DD."
    )
    return {"args": fixed.model_dump(mode="json"), "attempts": state.get("attempts", 0) + 1}

samples = [
    ValueError("invalid date format"),
    TimeoutError("read timed out"),
    PermissionError("clinic not enabled for this account"),
    RuntimeError("unexpected response"),
]
for error in samples:
    print(f"{type(error).__name__:16} -> {classify_failure(error)}")
```

Output:

```text
ValueError       -> self_fixable
TimeoutError     -> retry
PermissionError  -> needs_human
RuntimeError     -> needs_human
```

---

## 7. Libraries & Ecosystem

- ToolNode from langgraph.prebuilt whose handle_tool_errors setting decides which tool errors go back to the model and which are raised.
- Pydantic models for tool arguments so bad arguments fail early with a precise error message.
- interrupt and Command from langgraph.types with a checkpointer from Module 11 for pausing and resuming on human decisions.
- with_structured_output from Module 19 for asking the model for corrected arguments.
- Module 21's tracing for counting failures by type and checking how often repairs succeed.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fixes common argument mistakes automatically and keeps them away from human reviewers.
- Human attention goes only to failures that need a decision.
- Classifying by exception type is precise and easy to test.
- The repair cap and the default escalation keep the agent from hiding failures.

### 8.2 Limitations

- A wrong classification is costly. Treating a real permission problem as fixable wastes calls and treating a trivial error as human work wastes people's time.
- Every repair attempt costs at least one extra model call.
- Errors raised as a generic Exception with only a message are hard to classify. Tools need clear exception types.
- A repaired call can still be semantically wrong while passing validation so important actions may still need review.

### 8.3 Alternatives to consider

If the call is correct and failed only because of a timeout or a rate limit then no correction is needed. The next topic Retry Agent covers that simpler case with backoff and fallback models.

---

## 9. Best Practices

- Classify by exception type and give your tools specific exceptions for permission and validation failures.
- Send the exact error message back to the model when asking for a repair.
- Validate repaired arguments with the same Pydantic model before running the tool again.
- Cap repair attempts and escalate when the cap is reached.
- Escalate unknown errors by default and log every classification so you can refine the rules.

---

## 10. Real Company Usage

LangGraph's ToolNode returns tool argument errors to the model as error ToolMessages by default and raises other exceptions. That design is a built in version of the same split between errors the model can fix and errors it cannot.

OpenAI's structured outputs and function calling with strict schemas and Anthropic's tool use both validate tool arguments against a JSON schema. That removes many argument errors before they happen and leaves fewer failures for a repair loop to handle.

LangGraph's human in the loop features such as interrupt and Command(resume=...) are built for this kind of review step. The usual production setup pairs them with a durable checkpointer such as Postgres from Module 11 so a paused run survives restarts while it waits for a person.

---

## 11. Hands-on Project

Here is a runnable Self-Healing Agent. A booking tool validates its arguments with Pydantic and refuses cities that are not enabled. A fake repair model stands in for the LLM and fixes date formats. Case 1 repairs itself. Case 2 pauses for a human and resumes with their decision. It uses an InMemorySaver checkpointer so the interrupt can be resumed.

```python
from datetime import date, datetime
from typing import TypedDict
from pydantic import BaseModel, ValidationError
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.types import interrupt, Command

class BookingArgs(BaseModel):
    day: date
    city: str

ENABLED_CITIES = {"Delhi", "Mumbai", "Bengaluru"}

def book_appointment(args: dict) -> str:
    booking = BookingArgs(**args)
    if booking.city not in ENABLED_CITIES:
        raise PermissionError(f"clinic in {booking.city} not enabled for this account")
    return f"Booked for {booking.day.isoformat()} in {booking.city}"

def fake_repair_model(args: dict, error: str) -> dict:
    fixed = dict(args)
    if "day" in error:
        fixed["day"] = datetime.strptime(args["day"], "%d/%m/%Y").date().isoformat()
    return fixed

class State(TypedDict, total=False):
    args: dict
    error: str
    kind: str
    attempts: int
    result: str
    log: list[str]

MAX_REPAIRS = 2

def attempt(state: State) -> dict:
    log = state.get("log", [])
    try:
        result = book_appointment(state["args"])
        return {"result": result, "error": "", "kind": "ok", "log": log + [f"ok: {result}"]}
    except ValidationError as e:
        error = e.errors()[0]
        message = f"{error['loc'][0]}: {error['msg']}"
        return {"error": message, "kind": "fixable", "log": log + [f"fixable: {message}"]}
    except PermissionError as e:
        return {"error": str(e), "kind": "human", "log": log + [f"needs human: {e}"]}

def route(state: State) -> str:
    if state["kind"] == "ok":
        return "done"
    if state["kind"] == "fixable" and state.get("attempts", 0) < MAX_REPAIRS:
        return "self_correct"
    return "escalate"

def self_correct(state: State) -> dict:
    fixed = fake_repair_model(state["args"], state["error"])
    return {"args": fixed, "attempts": state.get("attempts", 0) + 1, "log": state["log"] + [f"repaired args: {fixed}"]}

def escalate(state: State) -> dict:
    decision = interrupt({"args": state["args"], "error": state["error"]})
    return {"args": decision, "log": state["log"] + [f"human supplied: {decision}"]}

builder = StateGraph(State)
builder.add_node("attempt", attempt)
builder.add_node("self_correct", self_correct)
builder.add_node("escalate", escalate)
builder.add_edge(START, "attempt")
builder.add_conditional_edges("attempt", route, {"self_correct": "self_correct", "escalate": "escalate", "done": END})
builder.add_edge("self_correct", "attempt")
builder.add_edge("escalate", "attempt")
graph = builder.compile(checkpointer=InMemorySaver())

print("Case 1: wrong date format")
config = {"configurable": {"thread_id": "case-1"}}
result = graph.invoke({"args": {"day": "05/12/2026", "city": "Delhi"}}, config)
print("\n".join(result["log"]))

print("\nCase 2: city not enabled")
config = {"configurable": {"thread_id": "case-2"}}
result = graph.invoke({"args": {"day": "2026-12-05", "city": "Pune"}}, config)
print("\n".join(result["log"]))
print("paused for human:", result["__interrupt__"][0].value)
result = graph.invoke(Command(resume={"day": "2026-12-05", "city": "Mumbai"}), config)
print("\n".join(result["log"][-2:]))
```

Output:

```text
Case 1: wrong date format
fixable: day: Input should be a valid date or datetime, invalid character in year
repaired args: {'day': '2026-12-05', 'city': 'Delhi'}
ok: Booked for 2026-12-05 in Delhi

Case 2: city not enabled
needs human: clinic in Pune not enabled for this account
paused for human: {'args': {'day': '2026-12-05', 'city': 'Pune'}, 'error': 'clinic in Pune not enabled for this account'}
human supplied: {'day': '2026-12-05', 'city': 'Mumbai'}
ok: Booked for 2026-12-05 in Mumbai
```

In case 1 the date error is classified as fixable and repaired and the booking succeeds without any human. In case 2 the permission error is classified as needing a human. The graph pauses and returns the interrupt payload. Resuming the same thread with a decision books the appointment in a permitted city. Replace fake_repair_model with the structured repair call from section 6 to use a real model.

---

## 12. Production Tips & Debugging

- Log the exception type and the classification and the final outcome for every failure.
- Review escalated cases each week and move any recurring fixable pattern into the repair path.
- Review repaired cases too since a call that passes validation can still be wrong.
- Use a durable checkpointer in production so paused runs survive restarts.
- Alert when the repair cap is hit often because it usually means a prompt or a tool schema needs fixing.

> **Common mistake**
> 
> Classifying every failure as self-fixable by default. The agent then retries an unrecoverable error until the cap is reached and stops quietly with no human ever told. Unknown errors should escalate by default.

---

## 13. Summary

A Self-Healing Agent classifies each runtime failure. It repairs fixable errors itself with a bounded self-correction loop that uses the exact error message and it pauses for a human through Module 12's interrupt for everything else.

- Classify by exception type and keep a default that escalates unknown errors.
- Repairs need the exact error and validated structured output and an attempt cap.
- Interrupts need a checkpointer and a thread_id so the graph can resume after a person decides.
- The next topic Retry Agent handles transient failures where the call is correct and only needs another attempt.

