# Schema-Based Outputs

*AI Engineer › Prompting & APIs › Structured Outputs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/schema-based-outputs

The previous lessons covered JSON XML and markdown all requested through instructions in the prompt text. This lesson covers schema-based outputs a stricter approach: defining a formal schema that the model or API enforces rather than just describing the desired structure in words.

![An informal JSON request by description compared with a formal schema defining exact fields and types resulting in output enforced to match the schema](../images/schema-based-outputs/1785881205091-791354507.png)

*This is exactly what schema-based outputs add: moving from an informal description to a formal enforced structure the output must match.*

---

## 1. Introduction

### 1.1 What is it?

Schema-based outputs mean defining a formal schema specifying exact field names and types that a model's output gets enforced to match rather than just describing the desired structure informally.

### 1.2 Why does it exist?

Schema-based outputs exist because even a clear well-written JSON request can occasionally drift or produce a slightly wrong structure. A formal schema enforced by the provider closes that gap.

### 1.3 Why should you learn it?

For critical applications instructions alone are not reliable enough. A model that returns the right shape 99 times out of 100 still breaks your parser on the hundredth call. Schema-based outputs move that guarantee from the prompt into the API itself so your code can depend on it. Every major provider now offers some form of this and you will use it constantly in later modules on OpenAI APIs and function calling.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A verbally described form can still be filled out incorrectly by different people. A formal printed form with clearly defined fields and required formats leaves far less room for error. Schema-based outputs work like that formal enforced form.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's critical billing integration occasionally broke because an informally requested JSON response drifted from the expected structure. Switching to a formally enforced schema eliminated those rare but costly failures.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> JSON generation covered earlier in this module relies on instructions alone. Schema-based outputs along with Pydantic models covered later in this module add a formal enforced layer on top of that basic idea.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Schema | A formal definition of expected field names types and structure |
| JSON Schema | The open standard most providers use to describe that structure (type properties required enum and so on) |
| Enforcement | A provider guaranteeing output actually matches a given schema |
| Constrained decoding | The technique behind enforcement where tokens that would break the schema are blocked while the model generates |
| Strict mode | A provider setting such as strict true in OpenAI that turns schema enforcement on instead of treating the schema as a hint |
| Type | The kind of value expected for a field like string number integer boolean array or object |

### 3.2 Fundamental principles

An informal JSON request described in words can still drift. A schema-based approach is formally defined with enforced structure and types. One principle matters most here: a schema guarantees the shape of the answer and not its truth. A perfectly valid object can still hold a wrong price or a made up name so business checks are still your job.

![An informal JSON request described in words that can still drift compared with a schema-based approach that is formally defined with enforced structure and types](../images/schema-based-outputs/1785881207002-928299400.png)

*This comparison shows exactly why schema-based outputs offer a stronger guarantee than relying on instructions alone.*

### 3.3 Important components

- A formal schema definition specifying exact field names and types.
- Provider-level enforcement guaranteeing the actual output matches that schema when strict mode is on.
- Less manual structure checking since enforcement handles shape while your code still checks values and business rules.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a formal schema with field names and types.
> - Pass the schema alongside the prompt.
> - The model or API enforces output matching the schema.
> - The response is guaranteed to match the defined structure.

### 4.2 Internal processing

Most providers enforce a schema through constrained decoding. The schema is compiled into a grammar. At every generation step the model proposes probabilities for the next token and the decoder masks out any token that would make the output invalid for that grammar. If the schema says the next value must be a number the model simply cannot emit a quote character there. This is why strict mode can promise valid structure while plain JSON mode only promises valid JSON.

![Defining a formal schema passing it alongside the prompt model or API enforcing output matching the schema response guaranteed to match the defined structure](../images/schema-based-outputs/1785881208737-103202491.png)

*This flow is exactly the stronger more reliable process behind schema-based outputs compared to relying on instructions alone.*

### 4.3 Data flow

Data flows in one direction. Your code sends the prompt plus the schema. The provider validates the schema itself and rejects it if it uses unsupported features. The model generates under the schema constraint. The response comes back as a JSON string that your code parses and then checks for business rules. Two cases still need handling: the model may refuse the request or the output may be cut off by the token limit so always check the finish status before parsing.

![Where schema-based outputs help most including critical systems needing guaranteed structure complex multi-field data extraction and reducing manual output validation work](../images/schema-based-outputs/1785881211584-882564674.png)

*Recognizing these situations is exactly what tells you when the stronger guarantee of a formal schema is worth the extra setup.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing guaranteed structure passes a formal schema to the model or API. The provider enforces output matching the schema. The application can trust the structure and skip hand written shape checks but it still validates values such as ranges and allowed IDs before acting on them.

![An application needing guaranteed validated structure formal schema passed to the model or API provider enforcing output matching the schema application trusting the structure without extra validation](../images/schema-based-outputs/1785881213222-106369600.png)

*This end-to-end view is exactly why schema-based outputs offer a stronger more reliable guarantee than an informal JSON request alone.*

### 5.2 Component interaction

- The next lesson covers response formatting general control over how a response is presented.
- This connects directly to JSON generation covered earlier in this module as the stricter enforced version of that same underlying idea.
- It also connects to Pydantic models covered later in this module as a concrete Python tool for defining these schemas.

### 5.3 Scalability considerations

Provider-level schema enforcement scales across huge request volumes and removes custom shape checks from every response. One practical note: providers compile and cache each new schema so the first request with a fresh schema can be slower than later ones. Keep schemas stable instead of generating a new one per request.

### 5.4 Where it fits in production

Production systems handling critical data like financial or medical information commonly rely on schema-based outputs for stronger structural guarantees.

---

## 6. Examples

### 6.1 Beginner example

Defining a simple schema with a "name" field of type string and a "price" field of type number for a product extraction task.

```python
from jsonschema import Draft202012Validator

product_schema = {
    "type": "object",
    "properties": {
        "name": {"type": "string"},
        "price": {"type": "number"},
    },
    "required": ["name", "price"],
    "additionalProperties": False,
}

validator = Draft202012Validator(product_schema)

good = {"name": "Steel Water Bottle", "price": 349}
bad = {"name": "Steel Water Bottle", "price": "349 rupees", "colour": "blue"}

for label, data in [("good", good), ("bad", bad)]:
    errors = sorted(validator.iter_errors(data), key=lambda e: list(e.path))
    print(label, "->", [e.message for e in errors] or "valid")

```

Expected output:

```text
good -> valid
bad -> ["Additional properties are not allowed ('colour' was unexpected)", "'349 rupees' is not of type 'number'"]
```

### 6.2 Intermediate example

Defining a schema with nested objects and arrays for a more complex data extraction task involving multiple related items.

```python
from jsonschema import Draft202012Validator

order_schema = {
    "type": "object",
    "properties": {
        "order_id": {"type": "string"},
        "customer": {
            "type": "object",
            "properties": {
                "name": {"type": "string"},
                "city": {"type": "string"},
            },
            "required": ["name", "city"],
            "additionalProperties": False,
        },
        "items": {
            "type": "array",
            "items": {
                "type": "object",
                "properties": {
                    "sku": {"type": "string"},
                    "quantity": {"type": "integer", "minimum": 1},
                    "status": {"enum": ["packed", "shipped", "delivered"]},
                },
                "required": ["sku", "quantity", "status"],
                "additionalProperties": False,
            },
        },
    },
    "required": ["order_id", "customer", "items"],
    "additionalProperties": False,
}

model_output = {
    "order_id": "ORD-1042",
    "customer": {"name": "Priya", "city": "Pune"},
    "items": [
        {"sku": "MUG-01", "quantity": 2, "status": "shipped"},
        {"sku": "TEA-07", "quantity": 0, "status": "lost"},
    ],
}

for error in Draft202012Validator(order_schema).iter_errors(model_output):
    print("/".join(str(p) for p in error.path), "->", error.message)

```

Expected output:

```text
items/1/quantity -> 0 is less than the minimum of 1
items/1/status -> 'lost' is not one of ['packed', 'shipped', 'delivered']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A healthcare data extraction system uses a formal schema enforcing exact field names and types for patient record summaries eliminating structural errors that an informal JSON request occasionally produced.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of defining a schema and validating a response against it.

```python
def validate_against_schema(data, schema):
    errors = []
    for field, expected_type in schema.items():
        if field not in data:
            errors.append(f"Missing field: {field}")
        elif not isinstance(data[field], expected_type):
            errors.append(f"Field '{field}' should be {expected_type.__name__}, got {type(data[field]).__name__}")
    return errors

if __name__ == "__main__":
    schema = {"name": str, "price": float}

    valid_response = {"name": "Blue Mug", "price": 12.99}
    invalid_response = {"name": "Blue Mug", "price": "12.99"}

    print(f"Valid response errors: {validate_against_schema(valid_response, schema)}")
    print(f"Invalid response errors: {validate_against_schema(invalid_response, schema)}")

# Output:
# Valid response errors: []
# Invalid response errors: ["Field 'price' should be float, got str"]
```

### 7.2 Code explanation

- validate_against_schema checks that a response contains every expected field with the correct type.
- The example compares a correctly typed response against one where price is a string instead of a number.
- Running this file prints the validation errors for both cases showing exactly how schema checking catches structural problems.
- Note that isinstance(349, float) is False so a whole number price would fail here. Real JSON Schema uses type number which accepts both integers and decimals.

### 7.3 Enforcing the schema with a provider

The hand written checker above catches errors after the fact. With strict Structured Outputs in the OpenAI Responses API the model cannot produce the wrong shape in the first place. This block needs an API key so run it on your own machine.

```python
import json
from openai import OpenAI

client = OpenAI()

product_schema = {
    "type": "object",
    "properties": {
        "name": {"type": "string"},
        "price": {"type": "number"},
        "in_stock": {"type": "boolean"},
    },
    "required": ["name", "price", "in_stock"],
    "additionalProperties": False,
}

response = client.responses.create(
    model="gpt-4.1-mini",
    input="Extract the product: Steel water bottle, Rs 349, currently out of stock.",
    text={
        "format": {
            "type": "json_schema",
            "name": "product",
            "schema": product_schema,
            "strict": True,
        }
    },
)

product = json.loads(response.output_text)
print(product["name"], product["price"], product["in_stock"])

```

- text.format with type json_schema passes the schema and strict true turns enforcement on.
- Every property is in required and additionalProperties is false because strict mode demands both.
- response.output_text holds the JSON string which json.loads turns into a normal dictionary.

### 7.4 Best coding practices

- Use provider-native schema enforcement covered under OpenAI APIs later in this category when available rather than only validating after the fact.
- Keep schemas as simple as the task genuinely requires since overly complex schemas increase the chance of enforcement failures.
- In OpenAI strict mode every property must be listed in required and additionalProperties must be false. Model an optional field as a union with null such as type ["string", "null"].
- Always check for refusals and truncated output before calling json.loads on the result.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic covered later in this module the standard Python library for defining and validating schemas.
- JSON Schema a widely used standard for formally defining JSON structure across many languages.

### 8.2 Frameworks

OpenAI's Structured Outputs feature enforces a provided JSON schema at the API level when strict is true. Google Gemini accepts a response schema with a JSON response type. Anthropic's Claude API also supports structured outputs with a JSON schema. For open models served with vLLM or llama.cpp guided decoding and grammars give the same kind of enforcement.

### 8.3 Tools

The jsonschema Python package validates data against a schema and also checks that a schema is itself well formed. Pydantic can generate a JSON Schema from a Python class with model_json_schema. Libraries such as Outlines apply constrained decoding to local models.

### 8.4 When to use each

Use schema-based outputs for critical high-stakes integrations. Use simple JSON instructions covered earlier in this module for lower-stakes more casual use cases.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Schema enforcement provides a much stronger guarantee of correct structure than instructions alone.
- It reduces the amount of manual validation logic an application needs to write and maintain.

### 9.2 Drawbacks

- Not every provider or model supports formal schema enforcement limiting availability in some cases.
- Defining a good schema takes more upfront effort than a simple informal JSON instruction.

### 9.3 Trade-offs

Schema-based outputs trade some extra upfront setup effort for a meaningfully stronger structural guarantee on critical outputs.

### 9.4 Common mistakes

- Relying only on an informal JSON instruction for a genuinely critical integration that would benefit from formal enforcement.
- Defining an overly complex schema that increases the risk of enforcement failures or rejected requests.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses formal schema enforcement where available for any critical system needing a guaranteed output structure.

### 10.2 Optimization techniques

Keep schemas focused on exactly what the application needs avoiding unnecessary fields that add complexity without value.

### 10.3 Performance recommendations

Test schema enforcement against a range of realistic inputs confirming it behaves reliably before depending on it in production.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini APIs support formal schema-based structured output enforcement.

### 11.2 OpenAI

OpenAI's structured outputs feature directly enforces a provided JSON schema guaranteeing matching output structure.

### 11.3 Meta

Meta's Llama models are usually served through open tools such as vLLM and llama.cpp which support grammar based guided decoding to force JSON that matches a schema.

### 11.4 Anthropic

Anthropic's Claude API supports structured outputs with a JSON schema and its tool use feature has always described tool inputs with JSON Schema.

### 11.5 Amazon

Amazon Bedrock's Converse API describes tools with JSON Schema input definitions which teams use to get structured results from models hosted on Bedrock.

### 11.6 Microsoft

Azure OpenAI in Microsoft's Azure AI platform supports the same Structured Outputs feature with strict JSON schemas.

### 11.7 Production architecture

A typical production architecture uses provider-native schema enforcement for its most critical integrations falling back to informal JSON requests for lower-stakes tasks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small validation tool that defines a schema for a data extraction task and checks responses against it catching structural errors.

### 12.2 Step-by-step implementation

1. Define a schema with specific field names and types.
2. Write validation logic checking a response against that schema.
3. Test with a correctly structured response.
4. Test with an incorrectly structured response and confirm the errors are caught.

### 12.3 Production-ready approach

A production-ready approach uses provider-native schema enforcement for critical integrations with fallback validation logic as an additional safety net.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a schema that is too strict for legitimate edge-case data causing valid requests to fail enforcement. Another is calling json.loads on a response that was cut off by the max token limit or that contains a refusal instead of data.

### 13.2 Debugging techniques

When schema enforcement fails unexpectedly review whether the schema itself is overly restrictive for legitimate variation in real data.

### 13.3 Monitoring

Monitor the rate of schema enforcement failures over time since a rising rate can signal either a prompt issue or a schema that needs adjustment.

### 13.4 Logging

Log both the schema used and any enforcement failures making structural issues easy to diagnose and fix.

### 13.5 Security

Validate that schema-enforced output does not inadvertently allow unexpected or unsafe field values within an otherwise correct structure.

### 13.6 Cost optimization

Schema-based outputs can reduce cost indirectly by eliminating retries and manual fixes caused by malformed informally requested output.

---

## 14. Summary

### 14.1 Key takeaways

- Schema-based outputs define a formal schema that a model or API enforces rather than relying on instructions alone.
- They provide a much stronger structural guarantee for critical high-stakes integrations.
- Not every provider supports formal enforcement so availability should be checked for a given use case.

### 14.2 Important points to remember

- Use formal schema enforcement for genuinely critical integrations.
- Keep schemas focused and not overly restrictive for legitimate data variation.
- The next lesson covers response formatting general control over how a response is presented.

### 14.3 Quick revision

Schema-based outputs define a formal schema that a model or API enforces providing a much stronger structural guarantee than instructions alone for critical integrations. The next lesson covers response formatting general control over how a response is presented.

