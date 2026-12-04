# Editable State

*AI Engineer › LangGraph › Human in the Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/editable-state

Manual Review covered a reviewer describing a problem in words. Editable state goes one step further. The reviewer changes the actual value in the paused graph's state. The field is corrected outright instead of describing the fix and hoping the model applies it faithfully.

There are two ways to do this in LangGraph. The first is graph.update_state which you saw briefly in Module 3's Human Input Node and which writes values into the checkpoint from outside the graph. The second is an interrupt whose resume value is the edited data which the node then returns as its update. This topic covers both and explains when to pick each.

![Paused state update_state directly editing it the resumed run using the corrected values](../images/editable-state/1786086961680-642820137.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A data extraction agent sometimes misread a number on a scanned invoice such as 45000 instead of 40500. Asking the model to fix the amount sometimes produced another wrong guess. Showing the clerk a form with the extracted fields and writing the clerk's typed values straight into state made sure the payment used exactly the number on the paper invoice.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Asking a model to correct itself from described feedback is another interpretation step. For values that must be exact such as amounts or dates or GST numbers that step can add a new error.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Editable state lets a person set the correct value directly so no model sits between the correction and the state. It is the right tool whenever the human already knows the exact answer.

---

## 2. Core Concepts

### 2.1 update_state writes a new checkpoint

graph.update_state(config, values) writes a partial dict into the thread's state. It does not overwrite the old checkpoint. It saves a new checkpoint whose metadata source is update so the history from the State Recovery topic still shows the original value. The values pass through the same reducers as a normal node return. A plain field is replaced while a field with a reducer such as operator.add or add_messages is appended to.

### 2.2 Pausing editing then resuming

The pattern is pause then edit then resume. With a static breakpoint (interrupt_before or interrupt_after at compile time) you call update_state while the graph is paused and then resume with graph.invoke(None, config). With a dynamic interrupt the node sends the current values as the payload and the reviewer sends the edited values back with Command(resume=edited). The node validates them and returns them as its state update.

### 2.3 Direct correction versus described feedback

Editable state is the right tool when a person knows the correct value and can type it. User feedback is the right tool when the correction is about style or direction and needs a model to interpret it. Many review screens offer both. There is an edit button for exact fixes and a comment box for everything else.

### 2.4 Any field can be edited but reducers still apply

Any field in state can be corrected from a single number to a whole nested object. Watch fields with reducers. Sending a list to an operator.add field appends to it rather than replacing it. For an add_messages field you replace a message by sending a new message with the same id. update_state also takes an as_node argument that decides which node the update counts as coming from and that controls which node runs next. Leave it out and LangGraph uses the node that ran last.

| Approach | How the edit arrives | Best fit |
|---|---|---|
| User feedback (earlier topic) | Free text that a model interprets | Style or direction changes |
| update_state with a breakpoint | Written into the checkpoint from outside | Admin tools and debugging and quick fixes |
| interrupt with edited resume value | Returned by the node after validation | Production review forms |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using editable state**
> 
> - Pause the graph after the step that produces the values to check.
> - Show the reviewer the current values from get_state or from the interrupt payload.
> - The reviewer edits only the fields that are wrong.
> - Write the edits with update_state and resume with invoke(None, config) or resume with Command(resume=edited) and let the node return them.
> - Later nodes now use the corrected values and the original values stay in checkpoint history.

![User feedback describing what to change versus editable state directly changing it](../images/editable-state/1786086963982-147286826.png)

---

## 4. Architecture & System Design

### 4.1 The correction guarantee

Because the person types the exact value no model interpretation happens between the correction and what ends up in state. The interrupt approach adds one more safeguard. The node can check the edited values such as allowed field names and number types before accepting them which update_state from outside does not do for you.

---

## 5. Examples

### 5.1 A simple example

update_state on a paused graph with one plain field and one reducer field so you can see that reducers still apply.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver


class State(TypedDict):
    notes: Annotated[list, operator.add]
    total: int


def calculate(state: State) -> dict:
    return {"notes": ["calculated by the bot"], "total": 10}


def report(state: State) -> dict:
    return {}


builder = StateGraph(State)
builder.add_node("calculate", calculate)
builder.add_node("report", report)
builder.add_edge(START, "calculate")
builder.add_edge("calculate", "report")
builder.add_edge("report", END)
graph = builder.compile(checkpointer=InMemorySaver(), interrupt_after=["calculate"])

config = {"configurable": {"thread_id": "reducer-demo"}}
graph.invoke({"notes": [], "total": 0}, config)

graph.update_state(config, {"notes": ["fixed by reviewer"], "total": 12})
snapshot = graph.get_state(config)
print("Values:", snapshot.values)
print("Next node:", snapshot.next)
print("Checkpoint source:", snapshot.metadata["source"])

# Output:
# Values: {'notes': ['calculated by the bot', 'fixed by reviewer'], 'total': 12}
# Next node: ('report',)
# Checkpoint source: update
```

total was replaced with 12 because it is a plain field. notes now holds both entries because operator.add appends. next is report because the update counted as coming from calculate which ran last. The source update marks this checkpoint as a human edit in history.

### 5.2 A slightly bigger example

A clerk edits invoice fields through an interrupt form. The node accepts only known fields and converts the amount to a number before returning it.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import interrupt, Command
from langgraph.checkpoint.memory import InMemorySaver


class State(TypedDict):
    vendor_name: str
    gstin: str
    amount: float
    status: str


def extract_fields(state: State) -> dict:
    return {"vendor_name": "Sharma Tradres", "gstin": "27AAPFU0939F1ZV", "amount": 45000.0}


def review_fields(state: State) -> dict:
    current = {"vendor_name": state["vendor_name"], "gstin": state["gstin"], "amount": state["amount"]}
    edited = interrupt({"instruction": "Correct any wrong field and send all fields back", "fields": current})
    allowed = {k: v for k, v in edited.items() if k in current}
    allowed["amount"] = float(allowed["amount"])
    return allowed


def pay_invoice(state: State) -> dict:
    return {"status": f"Paid Rs {state['amount']:,.2f} to {state['vendor_name']}"}


builder = StateGraph(State)
builder.add_node("extract_fields", extract_fields)
builder.add_node("review_fields", review_fields)
builder.add_node("pay_invoice", pay_invoice)
builder.add_edge(START, "extract_fields")
builder.add_edge("extract_fields", "review_fields")
builder.add_edge("review_fields", "pay_invoice")
builder.add_edge("pay_invoice", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "inv-2291"}}
paused = graph.invoke({"vendor_name": "", "gstin": "", "amount": 0.0, "status": ""}, config)
form = paused["__interrupt__"][0].value["fields"]
print("Form shown to clerk:", form)

form["vendor_name"] = "Sharma Traders"
form["amount"] = "40500"
form["status"] = "Paid already"
result = graph.invoke(Command(resume=form), config)
print("Final:", result["status"])

# Output:
# Form shown to clerk: {'vendor_name': 'Sharma Tradres', 'gstin': '27AAPFU0939F1ZV', 'amount': 45000.0}
# Final: Paid Rs 40,500.00 to Sharma Traders
```

The clerk fixed the vendor name typo and the amount. The clerk's form also tried to set status to Paid already. The node ignored that because only the reviewed fields are allowed through. The amount arrived as the string 40500 and was converted to a float before it reached state.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An invoice processing agent extracted vendor name and GSTIN and amount and due date and then paused. An accounts payable clerk saw a pre-filled form and corrected any misread field. Only after that did the invoice move to payment so every rupee paid matched the clerk's checked values.

---

## 6. Code Implementation

A paused graph whose extracted amount is corrected with update_state before resuming. It uses a static interrupt_after breakpoint and runs without any API key.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    raw_text: str
    extracted_amount: float
    status: str

def extract_amount(state: State) -> dict:
    return {"extracted_amount": 4500.0}

def finalize(state: State) -> dict:
    return {"status": f"Finalized with amount {state['extracted_amount']}"}

builder = StateGraph(State)
builder.add_node("extract_amount", extract_amount)
builder.add_node("finalize", finalize)
builder.add_edge(START, "extract_amount")
builder.add_edge("extract_amount", "finalize")
builder.add_edge("finalize", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer, interrupt_after=["extract_amount"])

config = {"configurable": {"thread_id": "invoice-1"}}
graph.invoke({"raw_text": "Invoice total: Rs 4,050.00", "extracted_amount": 0.0, "status": ""}, config=config)

print("Before correction:", graph.get_state(config).values["extracted_amount"])
graph.update_state(config, {"extracted_amount": 4050.0})
print("After correction:", graph.get_state(config).values["extracted_amount"])

result = graph.invoke(None, config=config)
print(result["status"])

# Output:
# Before correction: 4500.0
# After correction: 4050.0
# Finalized with amount 4050.0
```

extract_amount returned 4500 which is a misread of 4050. While the graph was paused after that node update_state saved 4050 as a new checkpoint. invoke(None, config) then resumed at finalize which used the corrected value.

---

## 7. Libraries & Ecosystem

- graph.update_state(config, values, as_node=...) for writing a correction into the checkpoint from outside the graph.
- graph.get_state from Module 11 to show the current values before correcting them.
- interrupt and Command(resume=...) for collecting edited values inside a node.
- Pydantic models for validating edited values before they enter state.
- LangChain's HumanInTheLoopMiddleware which supports an edit decision that changes a tool call's arguments before it runs.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Exact corrections with no model interpretation step that could add a new error.
- Works for any state field from a single value to a structured object.
- Every edit is a new checkpoint so the original value stays in history for audit.

### 8.2 Limitations

- Needs a real interface where a person can see and edit values. That is separate work from the graph.
- update_state from outside skips any validation a node would do so a bad edit can enter state.
- Reducer fields append rather than replace which surprises people the first time.
- Not suited to corrections about style or direction.

### 8.3 Alternatives to consider

When the correction is better described than typed use User Feedback from earlier in this module. When the decision itself is the main job of a node read Human Decision Node which is the final topic in this module.

---

## 9. Best Practices

- Use editable state when a person can supply the exact correct value.
- Show the current values first with get_state or in the interrupt payload.
- Send only the fields that changed and let every other field keep its value.
- Prefer the interrupt approach in production so the node can validate edits. Keep update_state for admin tools and debugging.
- Check reducer fields before editing them so you do not append when you meant to replace.

---

## 10. Real Company Usage

Document processing tools such as invoice and KYC and claims extraction commonly show a reviewer the extracted fields next to the source document and let them correct any field before the data is used.

Review dashboards for this pattern usually show a form pre-filled with the current values. When the reviewer submits the form the backend turns it into an update_state call or a Command(resume=...) on the stored thread_id.

LangChain's HumanInTheLoopMiddleware for agents offers approve and edit and reject decisions on tool calls. The edit decision is this exact idea applied to tool arguments. The reviewer corrects the arguments and the agent runs the tool with them.

---

## 11. Hands-on Project

Here is a working graph where a reviewer corrects two extracted fields at once with update_state before the invoice is finalised.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    vendor_name: str
    amount: float
    status: str

def extract_invoice_fields(state: State) -> dict:
    return {"vendor_name": "Acme Supples Co", "amount": 12500.0}  # Note the typo and possibly wrong amount

def finalize_invoice(state: State) -> dict:
    return {"status": f"Approved: {state['vendor_name']}, amount {state['amount']}"}

builder = StateGraph(State)
builder.add_node("extract_invoice_fields", extract_invoice_fields)
builder.add_node("finalize_invoice", finalize_invoice)
builder.add_edge(START, "extract_invoice_fields")
builder.add_edge("extract_invoice_fields", "finalize_invoice")
builder.add_edge("finalize_invoice", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer, interrupt_after=["extract_invoice_fields"])

config = {"configurable": {"thread_id": "invoice-review-1"}}
graph.invoke({"vendor_name": "", "amount": 0.0, "status": ""}, config=config)

print("Before correction:", graph.get_state(config).values)
graph.update_state(config, {"vendor_name": "Acme Supplies Co", "amount": 12050.0})
print("After correction:", graph.get_state(config).values)

result = graph.invoke(None, config=config)
print(result["status"])

# Output:
# Before correction: {'vendor_name': 'Acme Supples Co', 'amount': 12500.0, 'status': ''}
# After correction: {'vendor_name': 'Acme Supplies Co', 'amount': 12050.0, 'status': ''}
# Approved: Acme Supplies Co, amount 12050.0
```

The before line shows the typo Supples and the wrong amount 12500. One update_state call fixed both fields while status stayed untouched. The resumed run approved the invoice with exactly the corrected values and no model interpretation was involved.

---

## 12. Production Tips & Debugging

- Call get_state first so the reviewer sees the current values before deciding what to correct.
- Include only the fields that changed in update_state. Other fields stay untouched just like a normal node's partial return.
- If an update lands on the wrong next node pass as_node explicitly to say which node the edit stands in for.
- If a list field doubles after an edit you hit a reducer. Send only the new items or use a replace pattern.

> **Common mistake**
> 
> Using free text feedback and an LLM rewrite for a correction the person could type exactly. That adds an interpretation step where a direct edit would have been simpler and exactly right. A second mistake is forgetting that update_state runs values through reducers so a list field grows instead of being replaced.

---

## 13. Summary

Editable state lets a person correct a paused graph's values directly. You can use update_state from outside or an interrupt whose resume value is the edited data.

- Use it when the exact right value is known rather than for vague or stylistic feedback.
- update_state saves a new checkpoint and runs values through reducers.
- In production prefer the interrupt approach so the node can validate the edits.
- The final topic in this module Human Decision Node covers a node built around a human decision point.

