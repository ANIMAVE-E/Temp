# Pydantic Models

*AI Engineer › Prompting & APIs › Structured Outputs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/pydantic-models

The previous lesson covered type-safe outputs as a general concept. This final lesson of the Structured Outputs module covers Pydantic models the concrete widely used Python library that makes building type-safe validated outputs practical in real code.

![Raw JSON response text parsed and validated by a Pydantic model resulting in a fully typed validated Python object ready to use](../images/pydantic-models/1785881643911-734530702.png)

*This is exactly what Pydantic does: taking raw response text and turning it into a fully typed validated Python object in one step.*

---

## 1. Introduction

### 1.1 What is it?

Pydantic is a Python library for defining data models with typed fields automatically parsing validating and converting raw data into those models.

### 1.2 Why does it exist?

Pydantic exists because writing manual validation and type conversion code by hand for every response field is repetitive and error-prone. Pydantic handles this declaratively instead.

### 1.3 Why should you learn it?

Pydantic is the standard practical way most Python developers implement everything covered earlier in this module from output validation to type-safe outputs in real production code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-designed intake form with each field automatically checked as it is filled in catches mistakes immediately rather than after submission. Pydantic works the same way for a model's response checking and converting fields automatically as data comes in.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team was writing repetitive hand-rolled validation code for every structured response. Switching to Pydantic models cut that boilerplate dramatically while also catching more edge cases automatically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Output validation and type-safe outputs both covered earlier in this module describe the goals. Pydantic is the practical concrete tool most Python developers actually reach for to achieve them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pydantic model | A Python class that inherits from BaseModel and defines typed fields used for parsing and validation |
| Type coercion | Automatically converting a value into its expected type like the string "349" into the number 349.0 |
| Validation error | A ValidationError listing every field that failed with its location and message |
| Field | A helper for adding rules such as gt=0 or min_length=1 and a description to a field |
| model_validate_json | A class method that parses a raw JSON string and validates it in one step |
| model_json_schema | A class method that produces the JSON Schema for a model which providers can enforce |

### 3.2 Fundamental principles

Manual validation relies on hand-written checks that are easy to miss cases with. Pydantic instead uses declarative fields handling parsing and validation automatically.

![Manual validation relying on hand-written checks that are easy to miss cases with compared with Pydantic using declarative fields for automatic parsing and validation](../images/pydantic-models/1785881645869-305665688.png)

*This comparison shows exactly why Pydantic has become the standard tool: it replaces repetitive error-prone manual checks with declarative automatic validation.*

### 3.3 Important components

- A model class defining fields and their expected types declaratively.
- Automatic parsing converting raw data like a JSON string into that model.
- Structured validation errors clearly explaining exactly what went wrong when data does not match.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a Pydantic model with typed fields.
> - Pass the raw response to the model.
> - Pydantic parses validates and coerces types automatically.
> - A ready-to-use validated Python object is returned.

### 4.2 Internal processing

Pydantic version 2 has a validation core written in Rust called pydantic-core. When you call Product.model_validate or model_validate_json it walks every field checks its type and constraints converts values where a safe conversion exists and collects every failure instead of stopping at the first. If anything failed you get one ValidationError with the full list. If nothing failed you get a normal Python object whose attributes your editor and type checker understand.

![Defining a Pydantic model with typed fields passing the raw response to the model Pydantic parsing validating and coercing types automatically ready-to-use validated object returned](../images/pydantic-models/1785881647686-510018520.png)

*This flow is exactly the practical one-step process Pydantic provides for turning raw model output into something safe to use directly.*

### 4.3 Data flow

Raw JSON text from the model goes straight into model_validate_json. Out comes either a validated object for your business logic or a ValidationError whose messages can be logged or sent back to the model in a retry prompt. The same model class also flows the other way: model_json_schema turns it into a JSON Schema that you hand to the provider so the model is told the exact shape up front.

![Key Pydantic features including automatic type coercion clear validation error messages and direct integration with LLM structured outputs](../images/pydantic-models/1785881649751-484443747.png)

*These features together are exactly why Pydantic has become the standard choice for handling structured model output in Python.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application receiving a model API response uses a Pydantic model to parse and validate it. The validated object gets passed to downstream application code giving confident type-safe use of model output throughout the app.

![An application receiving a model API response Pydantic model parsing and validating the response validated object passed to downstream code confident type-safe use throughout the app](../images/pydantic-models/1785881651621-215227340.png)

*This end-to-end view is exactly how Pydantic ties together everything covered in this module into one practical working pipeline.*

### 5.2 Component interaction

- The next module covers System Prompt Design starting with system instructions.
- This connects directly to output validation and type-safe outputs covered earlier in this module as the concrete tool implementing both ideas together.
- It also connects to structured outputs in the OpenAI APIs module later in this category where the SDK accepts a Pydantic model directly.

### 5.3 Scalability considerations

Pydantic's validation runs efficiently adding negligible overhead compared to the cost of the model call itself making it practical at any scale.

### 5.4 Where it fits in production

Pydantic is the most widely used library for handling structured model output in Python. The OpenAI and Google Gen AI SDKs LangChain LlamaIndex Instructor and PydanticAI all accept Pydantic models for structured output.

---

## 6. Examples

### 6.1 Beginner example

Defining a simple Pydantic model with "name" and "price" fields to parse and validate a product extraction response.

```python
from pydantic import BaseModel, Field, ValidationError

class Product(BaseModel):
    name: str = Field(min_length=1)
    price: float = Field(gt=0, description="Price in rupees")
    in_stock: bool = True

print(Product.model_validate({"name": "Steel Bottle", "price": "349"}))

try:
    Product.model_validate({"name": "", "price": -10})
except ValidationError as e:
    for err in e.errors():
        print(err["loc"], err["msg"])

```

Output:

```text
name='Steel Bottle' price=349.0 in_stock=True
('name',) String should have at least 1 character
('price',) Input should be greater than 0
```

The string "349" was coerced to 349.0 and in_stock took its default. The second call shows that Pydantic reports every failing field at once.

### 6.2 Intermediate example

Defining a Pydantic model with nested sub-models for a more complex multi-level structured extraction task.

Literal limits a field to fixed labels list[Item] validates every nested item and field_validator adds a custom rule.

```python
from typing import Literal
from pydantic import BaseModel, Field, field_validator

class Item(BaseModel):
    sku: str
    quantity: int = Field(ge=1)

class Order(BaseModel):
    order_id: str
    status: Literal["placed", "shipped", "delivered"]
    items: list[Item]

    @field_validator("order_id")
    @classmethod
    def must_start_with_ord(cls, value):
        if not value.startswith("ORD-"):
            raise ValueError("order_id must start with ORD-")
        return value

raw = '{"order_id": "ORD-1042", "status": "shipped", "items": [{"sku": "MUG-01", "quantity": 2}]}'
order = Order.model_validate_json(raw)
print(order.items[0].quantity, order.status)
print(list(Order.model_json_schema()["properties"]))

```

Output:

```text
2 shipped
['order_id', 'status', 'items']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production data extraction pipeline defines Pydantic models matching every expected response structure catching malformed model output automatically before it ever reaches downstream business logic.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that parses raw JSON text the way it arrives from a model.

```python
from pydantic import BaseModel, ValidationError

class ProductInfo(BaseModel):
    name: str
    price: float

def parse_product(raw_json_text):
    try:
        return ProductInfo.model_validate_json(raw_json_text), None
    except ValidationError as error:
        return None, [f"{'.'.join(map(str, e['loc']))}: {e['msg']}" for e in error.errors()]

if __name__ == "__main__":
    valid_text = '{"name": "Blue Mug", "price": "12.99"}'
    invalid_text = '{"name": "Blue Mug", "price": "not a number"}'

    for text in [valid_text, invalid_text]:
        product, errors = parse_product(text)
        print(product if product else errors)

```

Output:

```text
name='Blue Mug' price=12.99
['price: Input should be a valid number, unable to parse string as a number']
```

### 7.2 Code explanation

- ProductInfo defines a Pydantic model with typed fields name as a string and price as a float.
- parse_product uses model_validate_json which parses the JSON string and validates it in one step.
- It returns a pair of result and errors instead of mixing an object and an error string in one return value which keeps the calling code simple.
- The price string "12.99" is coerced to the float 12.99 while "not a number" produces a clear error for the price field.

### 7.3 Asking the provider for a Pydantic model

The OpenAI Python SDK accepts a Pydantic model directly. It builds the strict JSON Schema for you and gives back a validated instance in output_parsed. This needs an API key so run it on your own machine.

```python
from pydantic import BaseModel
from openai import OpenAI

class ProductInfo(BaseModel):
    name: str
    price: float
    in_stock: bool

client = OpenAI()

response = client.responses.parse(
    model="gpt-4.1-mini",
    input="Extract the product: Steel water bottle, Rs 349, currently out of stock.",
    text_format=ProductInfo,
)

product = response.output_parsed
print(product.name, product.price, product.in_stock)

```

### 7.4 Best coding practices

- Define Pydantic models matching every expected structured response rather than working with raw dictionaries.
- Handle ValidationError explicitly deciding how the application should respond to genuinely invalid model output.
- Use Pydantic v2 method names such as model_validate model_validate_json and model_dump. The v1 names parse_obj parse_raw and dict are deprecated.
- Add a description to fields with Field(description=...) because it is copied into the JSON Schema and helps the model fill the field correctly.
- Coercion is lenient by default. Use strict=True on a field or model when "349" should be rejected instead of converted.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic itself the core library covered in this lesson.
- FastAPI built directly on Pydantic for request and response validation in web APIs.

### 8.2 Frameworks

PydanticAI covered in the Frameworks and Tools module later in this category is an agent framework from the Pydantic team built around Pydantic models for validated agent output.

### 8.3 Tools

The OpenAI Python SDK accepts a Pydantic model through responses.parse and the Google Gen AI SDK accepts one as a response schema. The Instructor library adds automatic retries when validation fails.

### 8.4 When to use each

Use Pydantic models for any Python project handling structured model output given how standard and well-supported it has become across the ecosystem.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Pydantic dramatically reduces the boilerplate needed for validation and type conversion.
- Its clear structured validation errors make debugging malformed data much faster.

### 9.2 Drawbacks

- Learning Pydantic's specific conventions takes some initial ramp-up time.
- Very complex deeply nested models can become harder to maintain as they grow.

### 9.3 Trade-offs

Pydantic trades a small learning curve for a dramatic reduction in repetitive validation code and far more reliable structured data handling.

### 9.4 Common mistakes

- Not handling ValidationError explicitly letting an invalid response crash the application unexpectedly.
- Writing manual validation logic instead of using Pydantic's declarative approach duplicating effort unnecessarily.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses Pydantic as the default way to define and validate structured model output in Python applications.

### 10.2 Optimization techniques

Keep Pydantic models focused and reasonably flat where possible reserving deep nesting for genuinely hierarchical data.

### 10.3 Performance recommendations

Reuse Pydantic models directly with provider structured output features covered later in this category avoiding a separate duplicate schema definition.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gen AI Python SDK accepts Pydantic models as the response schema for Gemini structured output.

### 11.2 OpenAI

OpenAI's Python SDK accepts a Pydantic model in responses.parse and chat.completions.parse and returns a validated instance.

### 11.3 Anthropic

Anthropic's Python SDK can take a Pydantic model for Claude's structured outputs and returns the parsed result.

### 11.4 FastAPI

FastAPI one of the most popular Python web frameworks uses Pydantic models to validate every request and response which is why many AI backends already have Pydantic in place.

### 11.5 Amazon

Amazon's Strands Agents SDK and many Bedrock examples use Pydantic models to define structured output from agents.

### 11.6 Microsoft

Microsoft's Semantic Kernel Python SDK uses Pydantic for its data models and settings.

### 11.7 Production architecture

A typical production architecture defines Pydantic models for every expected structured response parsing and validating model output immediately at the integration boundary.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small data extraction tool using a Pydantic model to parse and validate structured output with a nested sub-model for more complex data.

### 12.2 Step-by-step implementation

1. Define a Pydantic model matching an expected structured response.
2. Add a nested sub-model for a more complex related piece of data.
3. Parse a valid raw response through the model.
4. Parse an invalid raw response and handle the resulting validation error.

### 12.3 Production-ready approach

A production-ready approach defines Pydantic models for every structured response handles validation errors explicitly and integrates directly with provider structured output features where available.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an unhandled ValidationError crashing the application when a model produces genuinely malformed output.

### 13.2 Debugging techniques

When a ValidationError occurs read its structured error details closely since Pydantic reports exactly which field and rule failed.

### 13.3 Monitoring

Monitor the rate of Pydantic validation failures over time since a rising rate can signal a prompt or model change worth investigating.

### 13.4 Logging

Log both the raw response and the full Pydantic validation error details making structural issues fast to diagnose.

### 13.5 Security

Pydantic validates structure and type but pair it with content-safety checks covered under output validation for genuinely sensitive use cases.

### 13.6 Cost optimization

Pydantic's validation overhead is negligible compared to model call cost making it an essentially free safeguard against costly downstream errors.

---

## 14. Summary

### 14.1 Key takeaways

- Pydantic is the standard Python library for defining typed models with automatic parsing and validation.
- It replaces repetitive error-prone manual validation code with a declarative reliable approach.
- It is widely integrated across provider SDKs and agent frameworks for handling structured model output.

### 14.2 Important points to remember

- Define Pydantic models for every expected structured response.
- Handle ValidationError explicitly rather than letting it crash the application.
- The next module covers System Prompt Design starting with system instructions.

### 14.3 Quick revision

Pydantic models declaratively define typed fields automatically parsing validating and coercing raw model output into safe ready-to-use Python objects. This completes the Structured Outputs module. The next module covers System Prompt Design starting with system instructions.

