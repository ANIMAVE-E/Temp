# Schema Enforcement

*AI Engineer › LangGraph › Structured Output* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/schema-enforcement

The earlier topics in this module validated a model's output after it was generated. A bad result was caught and maybe retried. Schema enforcement is a stronger guarantee that some providers offer. The provider constrains what the model can generate while it is generating so a structurally invalid shape (a missing key or a wrong type) cannot come out in the first place.

This is a step beyond Pydantic Output's after the fact validation. With strict schema enforcement the raw JSON is guaranteed to match the schema's structure before Pydantic even looks at it. Pydantic still runs afterwards and still matters for the rules a schema cannot express.

![Provider-level strict mode the model literally unable to generate an invalid shape](../images/schema-enforcement/1786090480083-856070970.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A high volume extraction pipeline used plain JSON mode and every few hundred calls got a response with a missing key or a number written as text. Each one needed a retry which added latency and cost. Switching to strict structured output where the provider supported it removed these structural failures. The remaining failures were business rule problems which the custom validators still caught.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Even reliable Pydantic validation still means occasionally catching a bad shape after generation and retrying adding real latency and cost when a stronger provider-level guarantee could prevent the bad shape entirely.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Strict schema enforcement constrains generation itself making an invalid shape nearly impossible a stronger guarantee than after-the-fact validation and retry alone.

---

## 2. Core Concepts

### 2.1 Constrained decoding during generation

Providers implement strict structured output with constrained decoding. At every step the model may only pick tokens that keep the output valid against the JSON schema. So keys cannot be missing and an integer field cannot receive text. The two cases this does not cover are a refusal (the model declines to answer) and an answer cut off by max_tokens. Your code must still handle both.

### 2.2 strict=True in with_structured_output

In LangChain 1.x ChatOpenAI.with_structured_output uses method="json_schema" by default. When the schema is a Pydantic class the OpenAI SDK already sends it with strict set to true so passing strict=True mainly makes the intent explicit. It does matter when your schema is a TypedDict or a raw JSON schema dict (strict is off by default there) and when you use method="function_calling". Strict mode also changes your schema. Every field becomes required and additionalProperties is set to false. An optional field must be written as a nullable type such as str | None.

### 2.3 Structural guarantee versus semantic validation

Schema enforcement guarantees structure: the right fields exist with the right types. It cannot know that a total should equal quantity times unit price. Custom validators from the previous topic are still needed for business rules. Also note that some providers or models ignore or reject certain JSON schema keywords such as numeric bounds or regex patterns. Pydantic still checks those after generation so keep them in your model.

### 2.4 Not universally available

Strict schema enforcement is not identical everywhere. OpenAI exposes it as Structured Outputs. Anthropic offers structured outputs and strict tool use. Google Gemini accepts a response schema. Each supports a different subset of JSON schema and some older or local models (for example many served through Ollama) offer only a looser JSON mode. Check your provider's documentation as you did in Module 7.

| Guarantee Level | What It Ensures |
|---|---|
| Pydantic validation alone | Catches a bad shape after generation needs a retry |
| Strict schema enforcement | Prevents a bad shape from being generated at all |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using strict schema enforcement**
> 
> - Check whether your specific model provider supports strict schema enforcement.
> - Pass strict=True to with_structured_output where supported.
> - Trust the generation-time structural guarantee reducing the need for structural retries.
> - Still apply custom validators from the previous topic for business rule correctness.

![Pydantic validation checking after generation and retrying versus strict schema enforcement constraining during generation](../images/schema-enforcement/1786090482141-817080366.png)

---

## 4. Architecture & System Design

### 4.1 Layering both guarantees together

The strongest approach layers two checks. Strict schema enforcement at generation time removes structural errors. Custom validators after generation catch business rule violations. Your retry or self correction logic then only has to deal with the second kind which makes it simpler and cheaper.

---

## 5. Examples

### 5.1 A simple example

Look at the schema OpenAI actually receives for a Pydantic model. The openai package's pydantic_function_tool helper applies the same strict conversion. Notice that the optional note field is now required but nullable and that extra keys are forbidden. This runs offline with no API key.

```python
import json
from pydantic import BaseModel, Field
from openai import pydantic_function_tool

class InvoiceLineItem(BaseModel):
    description: str
    quantity: int = Field(gt=0)
    note: str | None = None

tool = pydantic_function_tool(InvoiceLineItem)
schema = tool["function"]["parameters"]
print("strict:", tool["function"]["strict"])
print("required:", schema["required"])
print("additionalProperties:", schema["additionalProperties"])
print("note:", json.dumps(schema["properties"]["note"]["anyOf"]))
```

Output:

```text
strict: True
required: ['description', 'quantity', 'note']
additionalProperties: False
note: [{"type": "string"}, {"type": "null"}]
```

### 5.2 A slightly bigger example

Strict mode would happily produce this JSON because every key is present with the right type. The numbers are still wrong (4 x 60 is 240 not 200). Only the custom validator catches it. You can test it offline with model_validate_json.

```python
from pydantic import BaseModel, Field, ValidationError, model_validator

class InvoiceLineItem(BaseModel):
    description: str
    quantity: int = Field(gt=0)
    unit_price: float = Field(gt=0)
    total: float = Field(gt=0)

    @model_validator(mode="after")
    def check_total_matches(self):
        expected = round(self.quantity * self.unit_price, 2)
        if abs(self.total - expected) > 0.01:
            raise ValueError(f"total {self.total} does not match quantity x unit_price ({expected})")
        return self

well_formed_but_wrong = '{"description": "Notebook", "quantity": 4, "unit_price": 60, "total": 200}'

try:
    InvoiceLineItem.model_validate_json(well_formed_but_wrong)
except ValidationError as e:
    print(e.errors()[0]["msg"])
```

Output:

```text
Value error, total 200.0 does not match quantity x unit_price (240.0)
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An invoice processing pipeline can enable strict schema enforcement so every response has the expected line item structure. It still keeps custom Pydantic validators active to catch a total that does not match its line items. Strict enforcement alone cannot verify that kind of arithmetic.

---

## 6. Code Implementation

Structured output with strict schema enforcement enabled combined with a custom validator for business rule correctness. The except clause shows that a well formed response can still fail your own rules.

```python
from pydantic import BaseModel, Field, ValidationError, model_validator
from langchain_openai import ChatOpenAI

class InvoiceLineItem(BaseModel):
    description: str
    quantity: int = Field(gt=0)
    unit_price: float = Field(gt=0)
    total: float = Field(gt=0)

    @model_validator(mode="after")
    def check_total_matches(self):
        expected = round(self.quantity * self.unit_price, 2)
        if abs(self.total - expected) > 0.01:
            raise ValueError(f"Total {self.total} does not match quantity times unit price ({expected})")
        return self

model = ChatOpenAI(model="gpt-4o-mini")
structured_model = model.with_structured_output(InvoiceLineItem, strict=True)

try:
    result = structured_model.invoke("3 units of a widget at 50 rupees each, total 150 rupees")
    print(result)
except ValidationError as e:
    print("Well formed JSON but a business rule failed:", e.errors()[0]["msg"])
```

---

## 7. Libraries & Ecosystem

- with_structured_output's strict parameter enabling generation-time schema enforcement where the provider supports it.
- Module 7's provider comparison guidance applicable to checking strict schema enforcement support across different providers.
- Custom Pydantic validators from the previous topic still essential for business rule correctness beyond pure structure.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Prevents an entire category of structural failures before they can even occur reducing retry needs at scale.
- valuable for high-volume production pipelines where retry cost and latency matter significantly.
- Combines naturally with custom validators for full coverage both structure and business logic.

### 8.2 Limitations

- Not universally supported across every provider worth checking directly for your specific model.
- Only guarantees structural correctness still needs custom validation for business rule correctness.

### 8.3 Alternatives to consider

For the final step of actually extracting and using structured data once it has been produced Output Parsing the final topic in this module covers that consuming side of the pipeline.

---

## 9. Best Practices

- Check strict schema enforcement support directly for your chosen provider as in Module 7's evaluation discipline.
- Combine strict enforcement with custom validators covering both structural and business rule correctness together.
- Enable strict enforcement specifically for high-volume production pipelines where retry cost matters.

---

## 10. Real Company Usage

OpenAI introduced Structured Outputs with strict JSON schema adherence in August 2024 and it is now the default path ChatOpenAI.with_structured_output uses for Pydantic schemas.

Open source libraries such as Outlines and llama.cpp grammars apply the same constrained decoding idea to self hosted models. That is useful when you run local models from Module 7 that lack a native strict mode.

Whatever the provider the production pattern is the same. Let the provider guarantee the structure. Let Pydantic validators guarantee the business rules. Measure the retry rate before and after so you know what strict mode actually saved.

---

## 11. Hands-on Project

Here is an extraction node that combines strict schema enforcement with custom validation. You need an OPENAI_API_KEY to run it.

```python
from typing import TypedDict
from pydantic import BaseModel, Field, model_validator
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

class OrderExtraction(BaseModel):
    item_count: int = Field(gt=0)
    unit_price: float = Field(gt=0)
    total_price: float = Field(gt=0)

    @model_validator(mode="after")
    def check_total(self):
        expected = round(self.item_count * self.unit_price, 2)
        if abs(self.total_price - expected) > 0.01:
            raise ValueError(f"Total mismatch: expected {expected}, got {self.total_price}")
        return self

model = ChatOpenAI(model="gpt-4o-mini")
structured_model = model.with_structured_output(OrderExtraction, strict=True)

class State(TypedDict):
    order_text: str
    item_count: int
    unit_price: float
    total_price: float

def extract_order(state: State) -> dict:
    result = structured_model.invoke(state["order_text"])
    return {
        "item_count": result.item_count,
        "unit_price": result.unit_price,
        "total_price": result.total_price,
    }

builder = StateGraph(State)
builder.add_node("extract_order", extract_order)
builder.add_edge(START, "extract_order")
builder.add_edge("extract_order", END)

graph = builder.compile()
result = graph.invoke({
    "order_text": "Ordered 4 notebooks at 60 rupees each, total 240 rupees",
    "item_count": 0, "unit_price": 0.0, "total_price": 0.0,
})
print(result)
```

Run this script and check the printed result. Strict mode made sure the response had item_count unit_price and total_price with the right types. The custom validator then confirmed that the numbers agree with each other. If they had not agreed the node would raise ValidationError and you would handle it with the retry or self correction patterns from earlier.

---

## 12. Production Tips & Debugging

- Check strict schema enforcement support directly for your specific provider before assuming it is available.
- Layer strict enforcement with custom validators covering both structural and business rule correctness.
- Measure the real reduction in retry rate at scale before and after enabling strict enforcement confirming benefit.
- Remember that strict mode rewrites your schema. Every field becomes required and optional fields must be nullable. Check that your Pydantic model still means what you intended.

> **Common mistake**
> 
> Assuming strict schema enforcement alone guarantees fully correct output when it only guarantees structural correctness missing business rule violations like a mismatched total that only a custom validator from the previous topic would actually catch.

---

## 13. Summary

Strict schema enforcement constrains generation itself making an invalid structural shape nearly impossible a stronger guarantee than after-the-fact validation alone for high-volume production use.

- It is not universally supported worth checking directly for your specific provider.
- Combine it with custom validators for both structural and business rule correctness together.
- The final topic in this module Output Parsing covers actually consuming and using structured output once it has been reliably produced.

