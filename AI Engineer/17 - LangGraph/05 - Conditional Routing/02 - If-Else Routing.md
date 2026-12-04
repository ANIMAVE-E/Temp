# If-Else Routing

*AI Engineer › LangGraph › Conditional Routing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/if-else-routing

If-else routing is the simplest and most common router pattern. A single condition splits the graph into exactly two paths. Wherever a graph in this course has branched so far it has mostly used this shape.

This topic looks at it directly. It is simple but it is the router pattern used most often in real graphs so it is worth getting right before the more complex patterns later in this module.

![An if condition splitting into path A or path B the else case](../images/if-else-routing/1786064992005-182620231.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A form validation graph needed exactly two outcomes: the input passed validation or it did not. A single if-else router function checking one boolean field captured this entire decision in three lines of code no more complexity needed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A genuinely binary decision pass or fail yes or no does not need an elaborate routing mechanism. Overcomplicating a two-path decision adds unnecessary code to maintain.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> If-else routing handles the extremely common two-outcome decision cleanly and simply without reaching for more complex patterns than the situation actually needs.

---

## 2. Core Concepts

### 2.1 One condition two outcomes

An if-else router checks one condition such as a boolean field or a comparison and returns one of exactly two labels. The condition can combine a few checks with and or or as long as the result is still one yes or no decision.

### 2.2 The condition should be simple and clear

A well-written if-else router keeps its condition readable at a glance a single comparison or boolean check not a tangle of combined logic.

### 2.3 Both outcomes need a real destination

Both the if branch and the else branch need a matching node or END in the mapping. A label with no entry raises KeyError the first time that branch is taken so test both outcomes.

### 2.4 When two outcomes stop being enough

The moment a decision genuinely needs a third outcome if-else routing no longer fits cleanly and multi-branch routing the next topic becomes the better pattern.

| Decision Type | Fits If-Else Routing? |
|---|---|
| Pass or fail validation | Yes |
| Approve or reject | Yes |
| Route among three or more categories | No needs multi-branch routing |

### 2.5 Boundaries and missing values

Two details cause most if-else bugs. The first is the boundary. > 70 and >= 70 route a score of exactly 70 differently so pick one on purpose and test it. The second is a missing field. state["credit_score"] raises KeyError when the key was never set. Use state.get("credit_score") and send the missing case to the safer branch.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing an if-else router**
> 
> - Identify the single condition the decision genuinely depends on.
> - Write a router function returning one label if true another if false.
> - Register both destination nodes with add_node.
> - Wire add_conditional_edges with both labels mapped to their nodes.

An if-else router can sit on START when the decision depends only on the input or after a node that computes the field it needs. Either way LangGraph calls it with the current state and follows the label it returns. Since there are only two outcomes it is common to send any uncertain or missing case to the safer path such as manual review.

![Checking one field true or false exactly two outcomes](../images/if-else-routing/1786064994121-241681046.png)

---

## 4. Architecture & System Design

### 4.1 Knowing when if-else is enough

If-else routing fits a genuine two-outcome decision well. The moment a decision needs three or more outcomes multi-branch routing becomes the better fit instead.

A quick test helps here. Say the decision out loud as a question. Is the user logged in? Is the stock enough? If the honest answer is yes or no then if-else fits. If the answer is a category such as billing or technical or sales then forcing it into two labels leads to a chain of routers where the second one only exists to split the else case again. That is the signal to move to multi-branch routing.

![Two outcomes fitting if-else routing well three or more outcomes needing multi-branch routing instead](../images/if-else-routing/1786064995688-311960979.png)

---

## 5. Examples

### 5.1 A simple example

A minimal if-else router checking one boolean field is_logged_in.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    is_logged_in: bool
    page: str

def route_login(state: State) -> str:
    return "dashboard" if state["is_logged_in"] else "login"

def show_dashboard(state: State) -> dict:
    return {"page": "dashboard"}

def show_login(state: State) -> dict:
    return {"page": "login form"}

builder = StateGraph(State)
builder.add_node("show_dashboard", show_dashboard)
builder.add_node("show_login", show_login)
builder.add_conditional_edges(START, route_login, {"dashboard": "show_dashboard", "login": "show_login"})
builder.add_edge("show_dashboard", END)
builder.add_edge("show_login", END)

graph = builder.compile()
print(graph.invoke({"is_logged_in": True, "page": ""})["page"])
print(graph.invoke({"is_logged_in": False, "page": ""})["page"])

# Output:
# dashboard
# login form
```

### 5.2 A slightly bigger example

A loan router with a combined condition and an optional field. Amounts up to the limit with a credit score of 750 or more get instant approval. Everything else including a missing credit score goes to manual check. The test cases sit exactly on the boundaries.

```python
from typing import TypedDict, NotRequired
from langgraph.graph import StateGraph, START, END

LOAN_LIMIT = 50000

class State(TypedDict):
    amount: int
    credit_score: NotRequired[int]
    result: str

def route_loan(state: State) -> str:
    score = state.get("credit_score")
    if score is not None and score >= 750 and state["amount"] <= LOAN_LIMIT:
        return "instant"
    return "manual"

def instant_approval(state: State) -> dict:
    return {"result": "instant approval"}

def manual_check(state: State) -> dict:
    return {"result": "manual check"}

builder = StateGraph(State)
builder.add_node("instant_approval", instant_approval)
builder.add_node("manual_check", manual_check)
builder.add_conditional_edges(START, route_loan, {"instant": "instant_approval", "manual": "manual_check"})
builder.add_edge("instant_approval", END)
builder.add_edge("manual_check", END)

graph = builder.compile()
print(graph.invoke({"amount": 50000, "credit_score": 750, "result": ""})["result"])
print(graph.invoke({"amount": 50001, "credit_score": 800, "result": ""})["result"])
print(graph.invoke({"amount": 20000, "result": ""})["result"])

# Output:
# instant approval
# manual check
# manual check
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A fraud detection graph used a single if-else router checking whether a risk score exceeded a set threshold routing to either an automatic-approve path or a manual-review path exactly a clean two-outcome decision.

---

## 6. Code Implementation

A fraud check graph using a single if-else router based on a risk score threshold.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    risk_score: int
    decision: str

def check_risk(state: State) -> str:
    return "review" if state["risk_score"] > 70 else "approve"

def auto_approve(state: State) -> dict:
    return {"decision": "approved automatically"}

def manual_review(state: State) -> dict:
    return {"decision": "sent for manual review"}

builder = StateGraph(State)
builder.add_node("auto_approve", auto_approve)
builder.add_node("manual_review", manual_review)
builder.add_conditional_edges(START, check_risk, {
    "approve": "auto_approve",
    "review": "manual_review",
})
builder.add_edge("auto_approve", END)
builder.add_edge("manual_review", END)

graph = builder.compile()
result = graph.invoke({"risk_score": 85, "decision": ""})
print(result["decision"])

# Output:
# sent for manual review
```

Here the router is attached directly to START so the decision happens before any node runs. A score of 85 is above 70 so the review label is returned and manual_review runs.

---

## 7. Libraries & Ecosystem

- Standard Python comparison and boolean operators everything an if-else router needs.
- LangGraph StateGraph consuming a two-label router through add_conditional_edges exactly like any other.
- pytest or assert for testing the two possible outcomes directly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Extremely simple to write read and test for the very common two-outcome case.
- Matches the mental model of a binary decision directly no unnecessary abstraction.
- Easy to verify completely since there are only two possible outcomes to check.

### 8.2 Limitations

- Does not scale cleanly to three or more outcomes without becoming awkward nested logic.
- A genuinely complex condition crammed into a single if-else check can become hard to read.

### 8.3 Alternatives to consider

The moment a decision needs more than two outcomes the Multi-Branch Routing topic next in this module is the natural next pattern to reach for.

---

## 9. Best Practices

- Reach for if-else routing first for any genuinely binary decision before considering more complex patterns.
- Keep the condition itself simple and readable extracting complex logic into a well-named helper if needed.
- Test both outcomes explicitly confirming the router returns the correct label for each.

---

## 10. Real Company Usage

The prebuilt tools_condition router in LangGraph is an if-else router. If the last model message has tool calls it returns "tools" and otherwise it returns END. That one binary check drives most tool calling agents.

Guardrails are another everyday case. A moderation node sets a flag and an if-else router either blocks the request or lets it continue to the model. Human approval steps work the same way with approved or not approved.

Because there are only two outcomes these routers are the easiest to test fully. Two or three cases covering true false and the exact boundary are usually enough.

---

## 11. Hands-on Project

Here is a working graph using if-else routing to check inventory before confirming or rejecting an order.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    requested_quantity: int
    available_stock: int
    outcome: str

def check_stock(state: State) -> str:
    return "confirm" if state["requested_quantity"] <= state["available_stock"] else "reject"

def confirm_order(state: State) -> dict:
    return {"outcome": "Order confirmed"}

def reject_order(state: State) -> dict:
    return {"outcome": "Order rejected, insufficient stock"}

builder = StateGraph(State)
builder.add_node("confirm_order", confirm_order)
builder.add_node("reject_order", reject_order)
builder.add_conditional_edges(START, check_stock, {
    "confirm": "confirm_order",
    "reject": "reject_order",
})
builder.add_edge("confirm_order", END)
builder.add_edge("reject_order", END)

graph = builder.compile()
result = graph.invoke({"requested_quantity": 5, "available_stock": 3, "outcome": ""})
print(result["outcome"])

# Output:
# Order rejected, insufficient stock
```

Run this script and check the printed outcome. A request for 5 units with only 3 in stock makes the router pick the reject path. Change requested_quantity to 3 and the <= check sends it to confirm_order because equal stock is enough.

---

## 12. Production Tips & Debugging

- If an if-else condition starts combining several unrelated checks consider whether it genuinely still represents one binary decision.
- Test both the true and false paths explicitly confirming each produces the expected downstream behavior.
- Keep the two label names clear and specific avoiding vague terms like true_path or false_path.
- If a router crashes with KeyError it read a field that was never set. Use state.get() for optional fields and send the missing case to the safer path.
- If two if-else routers sit back to back on the same data a single multi-branch router from the next topic usually reads better.

> **Common mistake**
> 
> Not deciding what happens exactly at the threshold. In the fraud example a risk score of exactly 70 is approved because the check is > 70. If the policy says 70 and above needs review that one character is a real bug. Write the boundary into the label test cases so the choice is deliberate.

---

## 13. Summary

If-else routing handles a genuine two-outcome decision with a single simple condition the most common router pattern in real graphs.

- Keep the condition simple and both labels clearly mapped.
- Reach for it first before considering more complex routing patterns.
- The next topic Multi-Branch Routing covers decisions with three or more possible outcomes.

