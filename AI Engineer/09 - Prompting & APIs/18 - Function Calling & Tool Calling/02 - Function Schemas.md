# Function Schemas

*AI Engineer › Prompting & APIs › Function Calling & Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/function-schemas

The previous lesson covered tool definition: giving a tool a name a description and an input schema so a model can request it. This lesson zooms into that third part. A function schema defines exactly what input a tool expects so the arguments the model produces are ones your code can use.

![A tool's expected input described precisely by a function schema defining each field's type and requirement giving a model the ability to generate input matching the exact expected shape](../images/function-schemas/1785913849014-899734535.png)

*This is exactly what a function schema does: precisely defining a tool's expected input so a model can generate it correctly.*

---

## 1. Introduction

### 1.1 What is it?

A function schema is a JSON Schema object that describes a tool's input. It lists each field with its type such as string integer number boolean array or object. It says which fields are required and can add rules such as allowed values with enum number ranges with minimum and maximum or text formats with pattern. Each field also gets a description the model reads when filling it in.

### 1.2 Why does it exist?

A model generates tool arguments as text. Without a precise schema it might send a date as 20 Dec instead of 2026-12-20 pass two instead of 2 or invent a field your function does not accept. A schema tells the model the exact shape up front and gives your code a standard way to check what came back.

### 1.3 Why should you learn it?

You used JSON Schema for answers in the Schema Based Outputs and Pydantic Models lessons of the Structured Outputs module. Tool inputs use the same language. Getting schemas right is what turns tool calling from mostly works into reliable. It also protects your backend because every argument can be validated before any code runs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A structured form with labeled fields each with a clear type like a date or a number is far easier to fill out correctly than a blank sheet of paper. A function schema gives a model that same clarity.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A railway booking assistant had a travel_date field typed only as string with no description. The model sent dates like tomorrow and 20/12 and the booking API rejected them. Adding a description with the YYYY-MM-DD format an example value and a pattern rule made the model send correct dates and let the code reject the rare bad one before calling the API.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool definition covered in the previous lesson introduces the input schema briefly. This lesson goes deeper into precisely defining that schema since a vague schema leads to unreliable tool calls.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Field type | The JSON Schema type of a field: string integer number boolean array object or null |
| Required field | A field listed in required that must be present for the call to be valid |
| Field description | Text the model reads to know what a field means and what format to use |
| enum | A fixed list of allowed values such as SL 3A 2A 1A |
| additionalProperties false | A rule that rejects any field not listed in properties |
| Strict mode | An OpenAI option that makes the model's arguments always match the schema. It needs every field in required and additionalProperties false |

### 3.2 Fundamental principles

Free form input is a single loosely described text field with no fixed shape. A function schema is a precise definition of every field's type and rules. The tighter the schema the fewer ways the model can get it wrong. But a schema is guidance for the model and a contract for your code. The model can still produce something invalid unless strict mode is on so your code must validate arguments every time.

![Free-form input being a loosely described field with no fixed shape compared with a function schema being a precise definition of every field type and rules](../images/function-schemas/1785913850883-668499645.png)

*This comparison shows exactly what makes a function schema reliable: a precise fixed shape instead of a loosely described field.*

### 3.3 Important components

- Field types that match what your function really needs. Use integer for counts and not string.
- Required fields for the inputs the tool cannot work without.
- Field descriptions with the expected format and one example value.
- Constraints such as enum minimum maximum and pattern where the valid values are known.
- additionalProperties false so invented fields are rejected.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - List every input field a tool expects.
> - Define each field's type and whether it is required.
> - Attach the schema to the tool definition.
> - The model generates input matching the schema reliably.

### 4.2 Internal processing

Providers convert your schema into instructions the model sees with the conversation. In normal mode the model is trained to follow the schema and usually does. In OpenAI strict mode the provider uses constrained decoding so the output can only be JSON that matches the schema. Strict mode supports a subset of JSON Schema and requires every property to be listed in required. A field becomes optional by allowing null in its type. Anthropic also offers strict tool use on newer models. Whatever the provider your code should still parse and validate the arguments.

![Listing every input field a tool expects defining each field type and whether it is required attaching the schema to the tool definition model generating input matching the schema reliably](../images/function-schemas/1785913852400-605539183.png)

*This flow is exactly the practical process behind writing a function schema a model can reliably follow.*

### 4.3 Data flow

The schema travels from your code to the provider inside the tool definition. The model's arguments come back as JSON. OpenAI returns them as a string you parse with json.loads and Anthropic returns a dictionary. Your code validates the arguments against the same schema and only then calls the real function. If validation fails you send the error back to the model so it can correct itself. A later lesson on retry strategies covers that loop.

![Key elements of a function schema including field types like string number or boolean required fields marking which inputs are mandatory and field descriptions explaining what each input means](../images/function-schemas/1785913854015-87855834.png)

*Recognizing these elements together is exactly what a developer needs to write a complete precise function schema.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing precisely structured tool input defines a function schema for every expected field. That schema is attached to the tool definition sent to the model and the model reliably generates input matching the exact expected shape.

![An application needing precisely structured tool input function schema defined for every expected field schema attached to the tool definition sent to the model model reliably generating input matching the exact expected shape](../images/function-schemas/1785913855580-685261027.png)

*This end-to-end view is exactly how a function schema fits into a real application needing precisely structured tool input.*

### 5.2 Component interaction

- The next lesson covers tool execution: running the tool with validated input and sending the result back.
- This builds directly on tool definition from the previous lesson.
- It reuses JSON Schema and Pydantic from the Schema Based Outputs and Pydantic Models lessons in the Structured Outputs module.

### 5.3 Scalability considerations

Adding a new optional field does not break old calls. Renaming a field or making a new field required does because the model and old prompts or cached conversations may still send the old shape. Version your tools when the schema changes in a breaking way. Deeply nested schemas with many levels are also harder for models to fill correctly so keep them as flat as the data allows.

### 5.4 Where it fits in production

Production applications rely on function schemas for every tool ensuring the model consistently generates input the underlying implementation can actually process.

---

## 6. Examples

### 6.1 Beginner example

Write a schema by hand and validate the model's arguments with the jsonschema library. The three strings stand in for what a model might return. This code runs as is.

```python
import json
from jsonschema import Draft202012Validator

search_trains_schema = {
    "type": "object",
    "properties": {
        "from_station": {
            "type": "string",
            "description": "Station code of the starting station, for example NDLS",
            "pattern": "^[A-Z]{2,5}$",
        },
        "to_station": {
            "type": "string",
            "description": "Station code of the destination, for example BCT",
            "pattern": "^[A-Z]{2,5}$",
        },
        "travel_date": {
            "type": "string",
            "description": "Date of travel in YYYY-MM-DD format",
            "pattern": "^\\d{4}-\\d{2}-\\d{2}$",
        },
        "travel_class": {
            "type": "string",
            "enum": ["SL", "3A", "2A", "1A"],
            "description": "Coach class. Use SL if the user does not say",
        },
        "passengers": {"type": "integer", "minimum": 1, "maximum": 6},
    },
    "required": ["from_station", "to_station", "travel_date"],
    "additionalProperties": False,
}

validator = Draft202012Validator(search_trains_schema)

model_outputs = [
    '{"from_station": "NDLS", "to_station": "BCT", "travel_date": "2026-12-20", "passengers": 2}',
    '{"from_station": "New Delhi", "to_station": "BCT", "travel_date": "20 Dec", "passengers": "two"}',
    '{"from_station": "NDLS", "to_station": "BCT", "travel_date": "2026-12-20", "class": "AC"}',
]

for raw in model_outputs:
    args = json.loads(raw)
    errors = sorted(validator.iter_errors(args), key=lambda e: list(e.path))
    if not errors:
        print("valid  ", args)
    else:
        print("invalid", [f"{'/'.join(map(str, e.path)) or 'root'} fails {e.validator}" for e in errors])

```

Output:

```text
valid   {'from_station': 'NDLS', 'to_station': 'BCT', 'travel_date': '2026-12-20', 'passengers': 2}
invalid ['from_station fails pattern', 'passengers fails type', 'travel_date fails pattern']
invalid ['root fails additionalProperties']

```

The second call fails three rules at once: a station name instead of a code a word instead of a number and the wrong date format. The third fails because the model invented a class field. Without additionalProperties false that mistake would pass silently and the travel class would be ignored.

### 6.2 Intermediate example

Define the schema as a Pydantic class and let the OpenAI SDK turn it into a strict tool definition. The same class then validates the arguments. This runs without an API key because pydantic_function_tool only builds the definition.

```python
import json
from typing import Literal

from openai import pydantic_function_tool
from pydantic import BaseModel, Field, ValidationError


class SearchFlights(BaseModel):
    """Search one way flights between two Indian airports on a date."""

    origin: str = Field(description="IATA airport code, for example DEL", pattern="^[A-Z]{3}$")
    destination: str = Field(description="IATA airport code, for example BLR", pattern="^[A-Z]{3}$")
    date: str = Field(description="Departure date in YYYY-MM-DD format")
    cabin: Literal["economy", "premium_economy", "business"] = Field(
        description="Cabin class. Use economy if the user does not say"
    )
    max_price_inr: int | None = Field(description="Upper price limit in rupees or null if none")


tool = pydantic_function_tool(SearchFlights)
params = tool["function"]["parameters"]
print("name:", tool["function"]["name"], "| strict:", tool["function"]["strict"])
print("required:", params["required"])
print("additionalProperties:", params["additionalProperties"])
print("max_price_inr:", json.dumps(params["properties"]["max_price_inr"]))

good = '{"origin": "DEL", "destination": "BLR", "date": "2026-12-20", "cabin": "economy", "max_price_inr": null}'
bad = '{"origin": "Delhi", "destination": "BLR", "date": "2026-12-20", "cabin": "first"}'

print(SearchFlights.model_validate_json(good))
try:
    SearchFlights.model_validate_json(bad)
except ValidationError as err:
    for e in err.errors():
        print("error:", e["loc"][0], "-", e["msg"])

```

Output:

```text
name: SearchFlights | strict: True
required: ['origin', 'destination', 'date', 'cabin', 'max_price_inr']
additionalProperties: False
max_price_inr: {"anyOf": [{"type": "integer"}, {"type": "null"}], "description": "Upper price limit in rupees or null if none", "title": "Max Price Inr"}
origin='DEL' destination='BLR' date='2026-12-20' cabin='economy' max_price_inr=None
error: origin - String should match pattern '^[A-Z]{3}$'
error: cabin - Input should be 'economy', 'premium_economy' or 'business'
error: max_price_inr - Field required

```

Because strict mode needs every field in required the optional price limit is written as int or None. The model must send the key but can send null. The bad call fails three checks: a city name instead of a code a cabin value outside the enum and a missing key.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI introduced Structured Outputs in August 2024 with a strict option for function calling and reported that with strict mode its model matched complex JSON schemas in all of its evaluation cases. Before that developers relied on prompts and retries. The same release added the pydantic_function_tool helper used in example 6.2.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small helper that builds a schema and refuses one with a required field that is not defined. It also has a check for missing required fields which is the most common problem in tool calls.

```python
def build_function_schema(properties, required_fields):
    for field in required_fields:
        if field not in properties:
            raise ValueError(f"required field {field} is not defined")
    return {
        "type": "object",
        "properties": properties,
        "required": required_fields,
        "additionalProperties": False,
    }


def missing_required(schema, args):
    return [field for field in schema["required"] if field not in args]


schema = build_function_schema(
    properties={
        "destination": {
            "type": "string",
            "description": "Destination city name such as Goa or Jaipur",
        },
        "departure_date": {
            "type": "string",
            "description": "Departure date in YYYY-MM-DD format such as 2026-12-20",
        },
        "passengers": {
            "type": "integer",
            "minimum": 1,
            "maximum": 9,
            "description": "Number of adult passengers. Default 1 if not mentioned",
        },
    },
    required_fields=["destination", "departure_date"],
)

print(sorted(schema["properties"]), schema["required"])
print(missing_required(schema, {"destination": "Goa"}))
print(missing_required(schema, {"destination": "Goa", "departure_date": "2026-12-20"}))

```

Output:

```text
['departure_date', 'destination', 'passengers'] ['destination', 'departure_date']
['departure_date']
[]

```

### 7.2 Code explanation

- build_function_schema raises an error if a required field is not in properties which catches typos when the schema is written.
- It always sets additionalProperties to False so invented fields are rejected.
- Every field has a description with a format and an example and passengers also has minimum and maximum.
- missing_required returns the required fields absent from a model's arguments so your code can ask the model or the user for them.

### 7.3 Best coding practices

- Mark only truly mandatory fields as required unless you use strict mode where optional fields allow null instead.
- Write a description for every field with its format and an example value.
- Use enum for fixed choices and integer or number for quantities.
- Validate every call against the same schema you sent to the model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- jsonschema validates any dictionary against a JSON Schema and reports every error with its path.
- Pydantic builds schemas from typed classes with model_json_schema and validates input with model_validate_json.
- The OpenAI SDK's pydantic_function_tool turns a Pydantic class into a strict tool definition.

### 8.2 Frameworks

Agent frameworks such as LangChain and the MCP Python SDK generate function schemas from typed Python function signatures. Type hints become field types and docstrings become descriptions so writing good type hints is the same as writing a good schema.

### 8.3 Tools

Use jsonschema or Pydantic in your code to validate every tool call before execution. Provider playgrounds let you test a schema with sample prompts before writing any code.

### 8.4 When to use each

Write raw JSON Schema when you have one or two simple tools. Use Pydantic when the same schema validates input in your code or when tools have nested data. Use framework or MCP generation when you already have well typed Python functions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A precise function schema produces consistently well-formed tool call input.
- It documents exactly what a tool expects in a form both the model and application code can use.

### 9.2 Drawbacks

- An overly strict schema can reject a reasonable tool call over a minor formatting difference.
- Writing a thorough schema for a complex tool takes more upfront effort than a loose free-form field.

### 9.3 Trade-offs

A function schema trades some upfront definition effort for significantly more reliable tool call input.

### 9.4 Common mistakes

- Marking too many fields as required making the tool harder to call than necessary.
- Leaving field descriptions blank reducing the model's ability to fill them in correctly.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice writes a clear description for every field marks only genuinely mandatory fields as required and validates generated input against the schema.

### 10.2 Optimization techniques

Keep schemas as simple as the tool genuinely requires since an overly complex schema can be harder for a model to follow correctly.

### 10.3 Performance recommendations

Test a function schema against a range of realistic requests confirming the model consistently generates valid well-formed input.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's function calling uses JSON Schema for parameters and offers strict mode which constrains the model's output to the schema.

### 11.2 Anthropic

Anthropic's tool use takes a JSON Schema input_schema for every tool and returns the model's arguments as a parsed input object.

### 11.3 Google

The Gemini API accepts function declarations whose parameters follow a subset of the OpenAPI schema format.

### 11.4 Model Context Protocol

Every MCP tool publishes an inputSchema in JSON Schema so clients know what arguments to send.

### 11.5 Pydantic

Pydantic is the schema layer used by the OpenAI SDK helpers FastAPI and many agent frameworks to generate and validate JSON Schema.

### 11.6 JSON Schema

JSON Schema is an open specification and its validators exist for almost every language so the same tool schema can be checked in Python Node and Go.

### 11.7 Production architecture

A typical production architecture defines a precise function schema for every tool validates generated input against it and only executes the tool once validation passes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a train search tool schema validate model style arguments against it and turn validation errors into a short message a model could use to fix its call.

### 12.2 Step-by-step implementation

1. Write the schema from example 6.1 with types descriptions enum and pattern.
2. Validate a list of good and bad argument strings with jsonschema.
3. Turn each error into one line such as travel_date must be YYYY-MM-DD.
4. Rewrite the schema as a Pydantic class and confirm it accepts and rejects the same inputs.

### 12.3 Production-ready approach

A production-ready approach writes precise well-described schemas validates every generated tool call against them and handles validation failures gracefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a type mismatch such as a number sent as a string. Another is the model inventing a field because additionalProperties was not set to false. A third is forgetting to parse OpenAI's arguments string with json.loads before using it.

### 13.2 Debugging techniques

When a tool call fails compare the generated input against the schema field by field to find the mismatch.

### 13.3 Monitoring

Monitor how often generated tool calls fail schema validation especially after changing a schema or its descriptions.

### 13.4 Logging

Log both the generated input and the schema it was validated against supporting debugging of validation failures.

### 13.5 Security

Validate every generated input against its schema before executing the tool since generated input should still be treated as untrusted.

### 13.6 Cost optimization

Keep schemas focused and field descriptions concise since a very large schema adds to the context sent with every request.

---

## 14. Summary

### 14.1 Key takeaways

- A function schema is JSON Schema that defines a tool's input field by field.
- Types required fields descriptions and constraints such as enum together make arguments reliable.
- Strict mode needs every field required and additionalProperties false with null for optional values.
- Always validate generated arguments against the schema before running the tool.

### 14.2 Important points to remember

- Mark only genuinely mandatory fields as required.
- Write a clear description for every field not just the tool overall.
- The next lesson covers tool execution actually running the tool with the generated input.

### 14.3 Quick revision

A function schema precisely defines a tool's expected input field by field letting a model reliably generate correctly structured tool calls. The next lesson covers tool execution actually running the tool with the generated input.

