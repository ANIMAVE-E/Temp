# LLM-Based Routing

*AI Engineer › LangGraph › Conditional Routing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/llm-based-routing

Every routing pattern so far checked a value already present in state such as a field or a score or a category. LLM-based routing is different. It calls a model specifically to make the routing decision. This is useful when the decision needs an understanding of free-form text that a plain rule cannot handle.

This is not the default choice. A model call is slower and costs more than checking a field. LLM-based routing is for the specific case where the input is genuinely ambiguous or unstructured and no simple rule can reliably classify it.

![Ambiguous input a model classifying it the router using that classification](../images/llm-based-routing/1786065220225-354379913.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support graph tried routing tickets by keyword matching but real customer messages were too varied and often did not contain the exact keywords expected. Switching to a small model call classifying the message into a category handled the genuine variety in phrasing far more reliably than keyword rules ever could.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some routing decisions genuinely depend on understanding free-form varied natural language something a fixed rule or keyword check cannot reliably capture.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> LLM-based routing handles genuinely ambiguous natural language input a simple rule cannot classify reliably using a model's own understanding to decide.

---

## 2. Core Concepts

### 2.1 A dedicated classification model call

A router node calls a model with a prompt asking it to classify the input into one of a small fixed set of categories then uses that classification as the routing label.

### 2.2 Constraining the model's output

The model should be constrained to return one of a small known set of labels not free-form text keeping its output reliably parseable as a routing decision.

### 2.3 This is a node feeding a router not the router itself

The model call happens in a regular node storing its classification in state. The actual router function then reads that field exactly like any other multi-branch router.

### 2.4 When LLM-based routing is genuinely worth it

Reach for this only when a simpler rule keyword check or classifier genuinely cannot handle the input's real variety since a model call adds real latency and cost.

| Routing Need | Best Approach |
|---|---|
| A clear field or threshold check | If-else or multi-branch routing cheaper and faster |
| Genuinely ambiguous free-form text | LLM-based routing |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building LLM-based routing**
> 
> - Write a node calling a model with a clear classification prompt.
> - Constrain the model to return one of a small known set of labels.
> - Store the classification result as a state field.
> - Write a router function reading that field exactly like multi-branch routing.

![A model call constrained to one of a few labels producing reliable parseable output](../images/llm-based-routing/1786065222137-814686921.png)

---

## 4. Architecture & System Design

### 4.1 Knowing when this pattern is genuinely needed

A simple rule handling the case well should stay a simple rule. LLM-based routing fits specifically when the decision genuinely needs real language understanding.

![A simple rule staying plain if-else genuinely needed understanding fitting LLM-based routing instead](../images/llm-based-routing/1786065223758-707418114.png)

---

## 5. Examples

### 5.1 A simple example

Before wiring a model into a graph it helps to see why its raw text must be cleaned and validated. A model asked for one word may still return Bug. with a capital letter and a full stop or even a whole sentence. This small function normalises the text and falls back to a default for anything outside the known set.

```python
VALID = {"bug", "feature", "praise"}

def clean_label(raw: str, default: str = "feature") -> str:
    label = raw.strip().lower().strip(".!\"' ")
    return label if label in VALID else default

for raw in ["bug", "Bug.", "  PRAISE!", "It is a bug report", "feature"]:
    print(repr(raw), "->", clean_label(raw))

# 'bug' -> bug
# 'Bug.' -> bug
# '  PRAISE!' -> praise
# 'It is a bug report' -> feature
# 'feature' -> feature
```

Look at the fourth line. A full sentence fails validation and lands on the default even though it clearly describes a bug. That is why a dedicated other or needs_review label usually makes a safer default than a real category and why structured output in the next example is more reliable than parsing text.

### 5.2 A slightly bigger example

A five-category classification node using with_structured_output and a Pydantic model. The Literal type limits the answer to five labels so the model cannot return free text. Giving a one-line definition for each label in the prompt removes most of the confusion between close categories like bug and complaint. This needs an OPENAI_API_KEY to run.

```python
from typing import Literal
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI

class Route(BaseModel):
    category: Literal["bug", "feature", "praise", "complaint", "question"] = Field(
        description="The single best category for the customer message"
    )

classifier = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(Route)

def classify_message(state: dict) -> dict:
    route = classifier.invoke(
        "Classify the customer message into one category.\n"
        "bug: something is broken or crashing\n"
        "feature: a request for something new\n"
        "praise: positive feedback\n"
        "complaint: unhappy but nothing is broken\n"
        "question: asking how to do something\n\n"
        f"Message: {state['message']}"
    )
    return {"category": route.category}

```

The node returns {"category": ...} with a value that is guaranteed to be one of the five labels. If the provider still returns something invalid Pydantic raises a ValidationError which you can catch and map to a fallback route. Module 19 on Structured Output covers this tool in depth.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer feedback triage graph used LLM-based routing to sort free-form feedback text into bug report feature request praise or complaint categories something keyword matching had repeatedly failed to do reliably given how varied real customer writing turned out to be.

---

## 6. Code Implementation

A classification node using a model to route a message into one of three categories.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    message: str
    category: str
    response: str

def classify_message(state: State) -> dict:
    prompt = (
        "Classify this message into exactly one word: bug, feature, or praise. "
        f"Message: {state['message']}. Answer with only one word."
    )
    result = model.invoke(prompt)
    category = result.content.strip().lower().strip(".!\"' ")
    if category not in {"bug", "feature", "praise"}:
        category = "feature"
    return {"category": category}

def handle_bug(state: State) -> dict:
    return {"response": "Logged as a bug report"}

def handle_feature(state: State) -> dict:
    return {"response": "Logged as a feature request"}

def handle_praise(state: State) -> dict:
    return {"response": "Thank you, sharing with the team"}

def route_by_category(state: State) -> str:
    return state["category"]

builder = StateGraph(State)
builder.add_node("classify_message", classify_message)
builder.add_node("handle_bug", handle_bug)
builder.add_node("handle_feature", handle_feature)
builder.add_node("handle_praise", handle_praise)
builder.add_edge(START, "classify_message")
builder.add_conditional_edges("classify_message", route_by_category, {
    "bug": "handle_bug",
    "feature": "handle_feature",
    "praise": "handle_praise",
})
for node in ["handle_bug", "handle_feature", "handle_praise"]:
    builder.add_edge(node, END)

graph = builder.compile()
result = graph.invoke({"message": "The app crashes every time I upload a photo", "category": "", "response": ""})
print(result["response"])
```

With OPENAI_API_KEY set the script prints Logged as a bug report because a crash on upload is clearly a bug. Model replies can vary slightly between runs which is exactly why the label is cleaned and validated before routing.

---

## 7. Libraries & Ecosystem

- langchain_openai or any LangChain chat model wrapper powering the classification call.
- LangGraph StateGraph wiring the classification node's output into a standard router function.
- Structured output tools covered fully in Module 19 for even more reliable label extraction than plain text parsing.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles genuinely ambiguous free-form input far better than rigid keyword or rule-based matching.
- Reuses the standard multi-branch routing mechanism once classification is complete.
- Scales to nuanced categories a simple rule genuinely cannot express.

### 8.2 Limitations

- Adds real latency and cost compared to a plain field check.
- A model can occasionally return an unexpected label needing a fallback default like the code example above.

### 8.3 Alternatives to consider

For a routing decision that depends on a field already present in state rather than needing fresh language understanding the simpler multi-branch or confidence-based routing patterns covered earlier in this module are the better cheaper fit.

---

## 9. Best Practices

- Keep the classification prompt tightly constrained to a small known set of labels.
- Always include a fallback default for a label the model unexpectedly returns.
- Consider structured output tools covered in Module 19 for more reliable label extraction than plain text parsing.

---

## 10. Real Company Usage

Support feedback and content triage systems commonly use LLM-based routing specifically because their input is genuinely free-form and varied a case simple rules handle poorly.

Teams typically try a rule-based or keyword approach first only reaching for LLM-based routing once real data shows the simpler approach genuinely fails often enough to matter.

Monitoring classification accuracy over time is a common practice since a model's classification behavior can shift subtly as underlying model versions change.

---

## 11. Hands-on Project

Here is a working graph using LLM-based routing to sort a customer message into one of four support categories.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    message: str
    category: str
    response: str

def classify_message(state: State) -> dict:
    prompt = (
        "Classify this customer message into exactly one word: "
        "billing, technical, account, or other. "
        f"Message: {state['message']}. Answer with only one word."
    )
    result = model.invoke(prompt)
    category = result.content.strip().lower().strip(".!\"' ")
    valid = {"billing", "technical", "account", "other"}
    if category not in valid:
        category = "other"
    return {"category": category}

def route_by_category(state: State) -> str:
    return state["category"]

def handle_billing(state: State) -> dict:
    return {"response": "Routed to billing team"}

def handle_technical(state: State) -> dict:
    return {"response": "Routed to technical team"}

def handle_account(state: State) -> dict:
    return {"response": "Routed to account management"}

def handle_other(state: State) -> dict:
    return {"response": "Routed to general support"}

builder = StateGraph(State)
builder.add_node("classify_message", classify_message)
builder.add_node("handle_billing", handle_billing)
builder.add_node("handle_technical", handle_technical)
builder.add_node("handle_account", handle_account)
builder.add_node("handle_other", handle_other)
builder.add_edge(START, "classify_message")
builder.add_conditional_edges("classify_message", route_by_category, {
    "billing": "handle_billing",
    "technical": "handle_technical",
    "account": "handle_account",
    "other": "handle_other",
})
for node in ["handle_billing", "handle_technical", "handle_account", "handle_other"]:
    builder.add_edge(node, END)

graph = builder.compile()
result = graph.invoke({"message": "I was charged twice for my subscription this month", "category": "", "response": ""})
print(result["response"])
```

Run this script with OPENAI_API_KEY set and it prints Routed to billing team. The model classified a message about a double charge as billing out of four possible categories without relying on brittle keyword matching. Try a message like I cannot reset my password and it should route to account management.

---

## 12. Production Tips & Debugging

- Always validate the model's returned label against the known set falling back to a default for anything unexpected.
- Log classification decisions during development checking for consistent sensible behavior across varied real inputs.
- Consider a cheaper smaller model for classification specifically since it usually needs far less capability than a full generation task.
- Set temperature to 0 for classification calls so the same message gets the same label run after run.

> **Common mistake**
> 
> Trusting a model's classification output directly as an edge label without validating it against the known set first. The moment the model returns extra punctuation or slightly different phrasing the router returns a label missing from the mapping dict and LangGraph raises a KeyError.

---

## 13. Summary

LLM-based routing calls a model specifically to classify genuinely ambiguous input feeding that classification into a standard router function.

- Reserve it for input a simple rule genuinely cannot handle since it costs more than a plain field check.
- Always validate the model's output against a known label set with a sensible fallback.
- The next topic State-Based Routing covers routing decisions driven by accumulated state across multiple prior steps.

