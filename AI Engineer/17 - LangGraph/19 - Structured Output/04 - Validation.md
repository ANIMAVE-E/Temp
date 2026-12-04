# Validation

*AI Engineer › LangGraph › Structured Output* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/validation

Typed Output covered constraining a single field to a fixed set of allowed values. Validation goes further. It covers Pydantic's custom validator functions which check business rules that no single Field constraint can express on its own. The most common case is a rule that spans two or more fields together.

This extends the Field constraints you saw in Module 2's Pydantic State topic (ge le gt pattern) to fully custom logic. A good example is confirming that a discounted price is always lower than the original price. Neither field is wrong on its own. Only the pair together can break the rule.

![A model's structured output a custom validator function rejecting a subtly wrong value](../images/validation/1786090421650-569286333.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A pricing extraction agent used Field constraints correctly a positive price and a percentage between 0 and 100 but occasionally produced a discounted_price higher than the original price a business rule violation no single Field constraint could catch since it involves comparing two fields together. A custom validator checking that relationship directly caught this immediately.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some business rules span multiple fields together and no single Field constraint checking one field in isolation can express a rule like "this value must be less than that other value."

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Custom validators check business rules spanning multiple fields together catching logical inconsistencies that individual Field constraints alone cannot express.

---

## 2. Core Concepts

### 2.1 field_validator for one field's custom logic

Pydantic's field_validator decorator lets you write custom logic for one field beyond what a simple Field constraint like ge or pattern can express. It runs in after mode by default which means Pydantic has already parsed the value into the declared type. Use mode="before" when you want to clean the raw value first. Typical uses are trimming spaces or upper casing an ID before checking it.

### 2.2 model_validator for cross-field rules

Pydantic's model_validator decorator with mode="after" runs once every field has passed its own validation. Inside it you get the finished model as self so you can compare fields with each other. This is exactly where the discounted price versus original price rule belongs. An after model validator must return self.

### 2.3 Raising a clear validation error

Inside a validator you signal failure by raising ValueError (or AssertionError) with a clear message. Pydantic collects it and raises a single ValidationError. ValidationError is itself a subclass of ValueError and its errors() method gives you a list of dicts with the field location (loc) and the message (msg). That message is what you later feed back to the model so write it for a reader.

### 2.4 Validation runs automatically with structured output

When you pass a Pydantic class to with_structured_output the model's JSON is turned into an instance of that class. Your Field constraints and your custom validators run at that moment with no extra code. If a rule fails the call raises ValidationError instead of returning a result so your node must be ready to catch it.

| Validator Type | Checks |
|---|---|
| field_validator | Custom logic for one specific field |
| model_validator | A rule spanning multiple fields together |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow adding custom validation**
> 
> - Identify a business rule Field constraints alone cannot express.
> - Write a field_validator for single-field custom logic or a model_validator for cross-field rules.
> - Raise a ValueError with a clear message when the rule is violated.
> - Bind the model with with_structured_output exactly as before validation runs automatically.

![Field constraints checking one field alone versus custom validators checking multiple fields together](../images/validation/1786090423647-142764644.png)

---

## 4. Architecture & System Design

### 4.1 Handling a validation failure

When a custom validator fails you have two good options. You can catch the ValidationError and feed the exact message back to the model for a corrected attempt as in Module 17's Self-Correction pattern. Or you can stop and ask a human when the input itself is inconsistent. A user who types a return date before the departure date has made a mistake that no number of model retries can fix honestly.

---

## 5. Examples

### 5.1 A simple example

A model_validator confirming a discounted price never exceeds the original price. You can test it directly without calling any model which is the fastest way to check your rule.

```python
from pydantic import BaseModel, Field, ValidationError, model_validator

class PricingExtraction(BaseModel):
    original_price: float = Field(gt=0)
    discounted_price: float = Field(gt=0)

    @model_validator(mode="after")
    def check_discount_is_lower(self):
        if self.discounted_price >= self.original_price:
            raise ValueError("discounted_price must be lower than original_price")
        return self

print(PricingExtraction(original_price=1000, discounted_price=750))

try:
    PricingExtraction(original_price=1000, discounted_price=1200)
except ValidationError as e:
    print(e.error_count(), "error")
    print(e.errors()[0]["msg"])
```

Output:

```text
original_price=1000.0 discounted_price=750.0
1 error
Value error, discounted_price must be lower than original_price
```

### 5.2 A slightly bigger example

A field_validator pair for a supplier GSTIN. The before validator cleans the raw value (removes spaces and upper cases it). The after validator then checks the 15 character shape. Models often return IDs in lower case or with spaces so normalising first saves many needless failures.

```python
import re
from pydantic import BaseModel, ValidationError, field_validator

GSTIN_PATTERN = re.compile(r"^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$")

class Supplier(BaseModel):
    name: str
    gstin: str

    @field_validator("gstin", mode="before")
    @classmethod
    def normalise_gstin(cls, value: str) -> str:
        return str(value).replace(" ", "").upper()

    @field_validator("gstin")
    @classmethod
    def check_gstin_shape(cls, value: str) -> str:
        if not GSTIN_PATTERN.match(value):
            raise ValueError("gstin must be a 15 character GSTIN like 27AAPFU0939F1ZV")
        return value

print(Supplier(name="Sharma Traders", gstin="27aapfu0939f1zv"))

try:
    Supplier(name="Sharma Traders", gstin="27AAPFU0939")
except ValidationError as e:
    print(e.errors()[0]["loc"], e.errors()[0]["msg"])
```

Output:

```text
name='Sharma Traders' gstin='27AAPFU0939F1ZV'
('gstin',) Value error, gstin must be a 15 character GSTIN like 27AAPFU0939F1ZV
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A travel booking extraction agent can use a model_validator to confirm that return_date always comes after departure_date. A Field constraint on either date alone cannot detect this. When the check fails because the traveller typed the dates in the wrong order the agent should ask the traveller instead of letting the model guess which date is correct.

---

## 6. Code Implementation

A Pydantic model using a model_validator to catch a cross field business rule violation. Note that the except clause catches pydantic's ValidationError and not every Exception. A network error should not be reported as a broken business rule.

```python
from pydantic import BaseModel, Field, ValidationError, model_validator
from langchain_openai import ChatOpenAI

class PricingExtraction(BaseModel):
    original_price: float = Field(gt=0, description="Price before the discount in rupees")
    discounted_price: float = Field(gt=0, description="Price after the discount in rupees")

    @model_validator(mode="after")
    def check_discount_is_lower(self):
        if self.discounted_price >= self.original_price:
            raise ValueError("Discounted price must be lower than the original price")
        return self

model = ChatOpenAI(model="gpt-4o-mini")
structured_model = model.with_structured_output(PricingExtraction)

try:
    result = structured_model.invoke(
        "The item originally cost 1000 rupees, now on sale for 750 rupees"
    )
    print("Valid:", result)
except ValidationError as e:
    print("Business rule failed:", e.errors()[0]["msg"])
```

---

## 7. Libraries & Ecosystem

- pydantic.field_validator for custom single-field validation logic beyond basic Field constraints.
- pydantic.model_validator for cross-field business rules checked together.
- Module 9's Tool Errors and Self-Correction from Module 17 applicable patterns for handling a validation failure gracefully.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches business rule violations that no single Field constraint alone could express.
- Runs automatically with structured output exactly like standard Field validation.
- Provides clear specific error messages describing exactly what business rule was violated.

### 8.2 Limitations

- Adds real code complexity beyond simple Field constraints worth it specifically for cross-field or complex rules.
- A validation failure still needs handling logic as in Module 9's Tool Errors pattern to recover gracefully.

### 8.3 Alternatives to consider

For the broader question of guaranteeing a model never deviates from an expected schema at all Schema Enforcement the next topic in this module covers that stronger provider-level guarantee.

---

## 9. Best Practices

- Reserve custom validators for business rules Field constraints cannot express not as a default for every field.
- Write clear specific error messages in every raised ValueError aiding both debugging and Module 17's Self-Correction pattern.
- Combine custom validation with Module 9's Tool Errors and Module 17's Self-Correction for a resilient extraction pipeline.

---

## 10. Real Company Usage

Pydantic's own documentation shows model_validator for exactly this kind of cross field check (for example two password fields that must match). Any extraction task with linked fields such as invoice totals and line items or start and end dates benefits from the same pattern.

LangChain and LangGraph pass the ValidationError straight through to your code. That makes it simple to combine custom validation with a retry loop that feeds the error message back as in Module 17's Self-Correction pattern.

A good rule of thumb is simple. Type and range checks go in Field. Rules about one field's format go in field_validator. Rules about how fields relate go in model_validator.

---

## 11. Hands-on Project

Here is a self correcting extraction graph that combines custom validation with Module 17's retry pattern. The dates are real date fields so Pydantic parses them and the comparison is a true date comparison rather than a string comparison. After three failed attempts the graph routes to an ask_user node instead of looping forever.

```python
from datetime import date
from typing import TypedDict
from pydantic import BaseModel, Field, ValidationError, model_validator
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

class TripDates(BaseModel):
    departure_date: date = Field(description="Departure date in YYYY-MM-DD format")
    return_date: date = Field(description="Return date in YYYY-MM-DD format")

    @model_validator(mode="after")
    def check_date_order(self):
        if self.return_date <= self.departure_date:
            raise ValueError("Return date must be after departure date")
        return self

model = ChatOpenAI(model="gpt-4o-mini")
structured_model = model.with_structured_output(TripDates)

class State(TypedDict):
    request: str
    departure_date: str
    return_date: str
    error: str
    attempts: int

def extract_dates(state: State) -> dict:
    prompt = (
        "Extract the trip dates exactly as the traveller wrote them. "
        "Do not invent or swap dates.\n" + state["request"]
    )
    if state["error"]:
        prompt += f"\nThe previous answer failed this check: {state['error']}"
    try:
        result = structured_model.invoke(prompt)
        return {
            "departure_date": result.departure_date.isoformat(),
            "return_date": result.return_date.isoformat(),
            "error": "",
            "attempts": state["attempts"] + 1,
        }
    except ValidationError as e:
        return {"error": e.errors()[0]["msg"], "attempts": state["attempts"] + 1}

def should_retry(state: State) -> str:
    if not state["error"]:
        return "done"
    if state["attempts"] >= 3:
        return "ask_user"
    return "retry"

def ask_user(state: State) -> dict:
    print("Could not extract valid dates. Please confirm with the traveller:", state["error"])
    return {}

builder = StateGraph(State)
builder.add_node("extract_dates", extract_dates)
builder.add_node("ask_user", ask_user)
builder.add_edge(START, "extract_dates")
builder.add_conditional_edges(
    "extract_dates", should_retry,
    {"retry": "extract_dates", "ask_user": "ask_user", "done": END},
)
builder.add_edge("ask_user", END)

graph = builder.compile()
result = graph.invoke({
    "request": "I'm flying out on 2026-03-15 and coming back on 2026-03-10",
    "departure_date": "", "return_date": "", "error": "", "attempts": 0,
})
print(result)
```

Run this script and check the printed result. The traveller's request itself is inconsistent (the return is before the departure). The validator rejects every honest extraction and the error message is fed back on each retry. After three attempts the graph stops and asks for confirmation. This is the right behaviour because a model that "fixes" such input would be inventing data. You need an OPENAI_API_KEY to run it.

---

## 12. Production Tips & Debugging

- Write custom validators specifically for known business rules documenting exactly what each one checks.
- Combine custom validation with a self-correction loop as in Module 17's pattern for a resilient pipeline.
- Test custom validators directly with deliberately invalid input confirming they catch the specific violation reliably.

> **Common mistake**
> 
> Relying only on individual Field constraints and never checking cross-field business rules missing real logical inconsistencies like a return date before a departure date that only a model_validator checking multiple fields together could actually catch.

---

## 13. Summary

Custom validators field_validator and model_validator catch business rules and cross-field logical inconsistencies that individual Field constraints alone cannot express.

- They run automatically with structured output providing clear error messages on failure.
- Combine them with Module 17's Self-Correction pattern for a resilient extraction pipeline.
- The next topic Schema Enforcement covers stronger provider-level guarantees against schema deviation.

