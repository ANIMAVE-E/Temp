# Typed Output

*AI Engineer › LangGraph › Structured Output* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/typed-output

Pydantic Output and JSON Output covered two schema styles. Typed output is about the field types inside a schema. The main tool is Literal which limits a field to a fixed set of allowed values. A plain str allows any text and that is where most routing bugs in agents come from.

This topic also covers Enum as an alternative to Literal and the dataclass from Module 2's Dataclass State topic as a schema. The dataclass case has a catch. LangChain returns a dict for it and not a dataclass object. You will see how to get a real object back.

![Literal types restricting a field to an exact fixed set of values](../images/typed-output/1786090362780-820864360.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A review analysis pipeline used a plain str for sentiment. Most replies were positive or negative or neutral. Some came back as Positive or very positive or mixed. A dashboard query that counted exact values missed them and the weekly report was wrong for a month before anyone noticed. Changing the field to Literal with the three allowed values fixed it. The provider schema now listed the only valid values and Pydantic rejected anything else.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Agents route on labels. A conditional edge maps billing to one node and technical to another. If the model returns Billing or refunds the edge has no mapping and the graph fails at run time. Counting and filtering by label breaks the same way.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Typed fields turn a free text guess into a choice from a known list. Routers and reports and database columns can then rely on the exact values.

---

## 2. Core Concepts

### 2.1 Literal types for a fixed value set

typing.Literal["positive", "negative", "neutral"] allows only those three strings. In the JSON schema it becomes an enum list. The provider sees the allowed values and in OpenAI's strict mode it can only produce one of them. In a Pydantic model the reply is also validated so Positive with a capital P is rejected. You can give a Literal type a name such as Department = Literal["billing", "technical"] and reuse it in the schema and the state and the router.

### 2.2 Literal in Pydantic versus TypedDict

The schema the model sees is the same in both styles. The checking is not. A Pydantic model validates the reply in your code. A TypedDict reply is only parsed as JSON as JSON Output showed. So with a TypedDict a wrong value gets through unless you pass strict=True on a provider that enforces the schema. For fields that drive routing prefer a Pydantic model or strict mode.

### 2.3 Enums as an alternative

A str based Enum such as class Department(str, Enum) also becomes an enum list in the schema. Pydantic returns an Enum member such as Department.BILLING and its value is the string. Enums give named constants your editor can autocomplete and one place to add methods. Literal is shorter and the value is a plain string. Both give the same guarantee to the model.

### 2.4 Dataclass schemas return dicts

with_structured_output accepts a dataclass and builds the JSON schema from its fields and docstring. The reply comes back as a plain dict that is not validated. If you want a dataclass object pass the dict to pydantic.TypeAdapter(YourDataclass).validate_python. That validates the types and builds the instance. In most cases a Pydantic BaseModel is simpler because it gives you an object and validation in one step.

| Type Choice | What the Model Sees | What Your Code Gets |
|---|---|---|
| Plain str | Any string | Any text |
| Literal in a Pydantic model | An enum list | One of the values or a validation error |
| str Enum in a Pydantic model | An enum list | An Enum member or a validation error |
| Literal in a TypedDict or dataclass | An enum list | A dict with no check unless strict mode is on |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Find fields that should hold one of a known set of values such as labels and statuses and priorities.
> - Define a named Literal or a str Enum with exactly those values.
> - Add an other or unknown value when some inputs will not fit any label.
> - Use the type in a Pydantic model and bind it with with_structured_output.
> - Reuse the same type in the state and the router so all three stay in sync.

![A dataclass also working as a structured output schema](../images/typed-output/1786090364817-60132147.png)

---

## 4. Architecture & System Design

### 4.1 One type shared by schema and state and router

A classifier node returns a Literal field. A router function returns that same value. add_conditional_edges maps each value to a node. When the Literal type is defined once and used in all three places a type checker can warn you if a value has no mapping. Adding a new department becomes a change in one place plus one new node.

Always include an escape value such as other. Without it the model must force every input into one of the listed labels even when none fits. Route other to a human or a general node. This follows Module 5's Conditional Routing patterns and it matters even more for a supervisor in Module 16's Multi-Agent Systems that must pick one of its workers.

---

## 5. Examples

### 5.1 A simple example

A Literal field in a Pydantic model. The schema shows the enum list the model receives. Validation accepts only the exact values.

```python
from typing import Literal
from pydantic import BaseModel, ValidationError


class SentimentResult(BaseModel):
    sentiment: Literal["positive", "negative", "neutral"]


print(SentimentResult.model_json_schema()["properties"]["sentiment"])

for value in ["positive", "Positive", "very positive"]:
    try:
        SentimentResult(sentiment=value)
        print(f"{value!r}: accepted")
    except ValidationError as error:
        print(f"{value!r}: rejected ({error.errors()[0]['msg']})")
```

Output:

```text
{'enum': ['positive', 'negative', 'neutral'], 'title': 'Sentiment', 'type': 'string'}
'positive': accepted
'Positive': rejected (Input should be 'positive', 'negative' or 'neutral')
'very positive': rejected (Input should be 'positive', 'negative' or 'neutral')
```

### 5.2 A slightly bigger example

A dataclass with a str Enum field. with_structured_output would return a dict for this schema so TypeAdapter validates the dict and builds the dataclass. The second reply uses a department that does not exist.

```python
from dataclasses import dataclass
from enum import Enum
from pydantic import TypeAdapter, ValidationError


class Department(str, Enum):
    BILLING = "billing"
    TECHNICAL = "technical"
    SALES = "sales"


@dataclass
class TicketRoute:
    """Where a support ticket should go."""

    department: Department
    reason: str


adapter = TypeAdapter(TicketRoute)
print(adapter.json_schema()["$defs"]["Department"])

replies = [
    {"department": "billing", "reason": "Customer was charged twice"},
    {"department": "refunds", "reason": "Wants money back"},
]
for reply in replies:
    try:
        route = adapter.validate_python(reply)
        print(type(route).__name__, route.department, route.department.value)
    except ValidationError as error:
        print("Rejected:", error.errors()[0]["msg"])
```

Output:

```text
{'enum': ['billing', 'technical', 'sales'], 'title': 'Department', 'type': 'string'}
TicketRoute Department.BILLING billing
Rejected: Input should be 'billing', 'technical' or 'sales'
```

The valid reply becomes a real TicketRoute object with an Enum member. The invalid one is rejected with a message that lists the allowed values.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A bank's complaint triage agent classifies each complaint into one of its fixed complaint categories defined as a Literal type plus other. The same type is used in the state and in the router that sends each category to its team. Complaints classified as other go to a human officer. Monthly reports group by the category field and never see spelling variants.

---

## 6. Code Implementation

A Pydantic model with a Literal sentiment field. Every reply is guaranteed to use one of the three values.

```python
from typing import Literal
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI


class SentimentResult(BaseModel):
    """Sentiment of one customer review."""

    sentiment: Literal["positive", "negative", "neutral"] = Field(description="The overall sentiment")
    key_phrase: str = Field(description="The words in the review that show the sentiment")


model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
structured_model = model.with_structured_output(SentimentResult)

for review in [
    "This product completely exceeded my expectations. Wonderful quality!",
    "Delivery was on time. The box was fine.",
]:
    result = structured_model.invoke(review)
    print(result.sentiment, "|", result.key_phrase)
```

This needs an OPENAI_API_KEY. The first review should be positive and the second most likely neutral. The key phrase wording will vary. Whatever the model writes the sentiment value can only be positive or negative or neutral.

---

## 7. Libraries & Ecosystem

- typing.Literal for a fixed set of string or number values.
- enum.Enum with a str base for named constants. Python 3.11 and later also offer enum.StrEnum.
- dataclasses.dataclass as a schema together with pydantic.TypeAdapter to validate the returned dict.
- Pydantic BaseModel for validation of Literal and Enum fields in one step.
- LangGraph add_conditional_edges with a path map whose keys match the Literal values.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The model sees the allowed values and Pydantic rejects anything else.
- Routers and reports can rely on exact labels.
- One named type shared by schema and state and router keeps them in sync.

### 8.2 Limitations

- Only fits fields with a known fixed set of values.
- A valid label can still be the wrong label. Types guarantee the format and not the judgement.
- Without an other value the model is forced to pick a label that may not fit.
- Adding a value means updating the type and the router and any reports.

### 8.3 Alternatives to consider

Some rules cannot be expressed with a type. An end date must come after a start date or a GSTIN must match a pattern. The next topic Validation covers field validators and model validators for such business rules.

---

## 9. Best Practices

- Use Literal or a str Enum for every label that drives routing or reporting.
- Name the type once and reuse it in schema and state and router.
- Add an other value and route it to a safe fallback.
- Prefer a Pydantic model over a TypedDict or dataclass when the field controls routing.
- Describe when to use each value in the field description.

---

## 10. Real Company Usage

OpenAI's Structured Outputs guide lists enum among the supported JSON schema keywords. In strict mode the model can only produce one of the listed values. Literal and Enum fields map to that keyword.

LangGraph's multi-agent supervisor examples use structured output with a Literal type listing the worker names plus FINISH. The supervisor's choice can then be used directly as the next node name.

Pydantic's documentation recommends Literal and Enum for fields with fixed choices and both produce an enum in the generated JSON schema. That is why these types carry over cleanly into LLM schemas.

---

## 11. Hands-on Project

Here is a ticket router driven by a Literal field. The Department type is defined once and used by the schema and the state and the router. An other value routes to human review.

```python
from typing import Literal, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

Department = Literal["billing", "technical", "sales", "other"]


class TicketClassification(BaseModel):
    """Which team should handle a support ticket."""

    department: Department = Field(description="Use other when no listed team fits")


model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
classifier = model.with_structured_output(TicketClassification)


class State(TypedDict):
    ticket_text: str
    department: Department
    response: str


def classify_ticket(state: State) -> dict:
    result = classifier.invoke("Classify this support ticket:\n" + state["ticket_text"])
    return {"department": result.department}


def route_department(state: State) -> Department:
    return state["department"]


def make_handler(team: str):
    def handler(state: State) -> dict:
        return {"response": f"Routed to {team}"}
    return handler


builder = StateGraph(State)
builder.add_node("classify_ticket", classify_ticket)
for team in ["billing", "technical", "sales", "human_review"]:
    builder.add_node(team, make_handler(team))
    builder.add_edge(team, END)
builder.add_edge(START, "classify_ticket")
builder.add_conditional_edges("classify_ticket", route_department, {
    "billing": "billing",
    "technical": "technical",
    "sales": "sales",
    "other": "human_review",
})
graph = builder.compile()

tickets = {
    "I was charged twice for my subscription": "billing",
    "The app crashes every time I open the camera": "technical",
    "Do you offer a discount for 50 seats?": "sales",
    "I want to praise your delivery person Ramesh": "human_review",
}
for text, expected in tickets.items():
    response = graph.invoke({"ticket_text": text, "department": "other", "response": ""})["response"]
    print(f"{'PASS' if response.endswith(expected) else 'FAIL'}  {text} -> {response}")
```

Run this with an OPENAI_API_KEY set. All four tickets should print PASS. The praise message fits no department so the model should choose other and the router sends it to human_review. Because the field is a Literal in a Pydantic model the router can never receive a value outside its path map. The routing logic was tested offline with a stub classifier.

---

## 12. Production Tips & Debugging

- Track how often each label is returned. A sudden rise in other often means new kinds of input have appeared.
- Review a sample of classifications per label because valid labels can still be wrong.
- Keep label descriptions short and specific so similar labels are not confused.
- When you add a label update the type first and let the type checker find the router and report code that needs changing.

> **Common mistake**
> 
> Using a dataclass or TypedDict schema and assuming the result is checked and typed. with_structured_output returns a plain unvalidated dict for both. A value such as refunds can reach the router and crash the graph. Use a Pydantic model or validate the dict with TypeAdapter.

---

## 13. Summary

Typed output uses Literal and Enum fields to limit structured output to known values so routing and reporting stay reliable.

- Literal and str Enum both become an enum list in the schema.
- Pydantic models validate these fields while TypedDict and dataclass schemas return unchecked dicts.
- Share one named type across schema and state and router and include an other value.
- The next topic Validation covers business rules that types cannot express.

