# JSON Output

*AI Engineer › LangGraph › Structured Output* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/json-output-2

Pydantic Output returned a validated Pydantic object. JSON output is the lighter option. You pass with_structured_output a TypedDict or a plain JSON schema dict and you get back an ordinary Python dict. It suits simple shapes that are passed straight into state or sent to an API or saved as JSON.

The tradeoff matters. A Pydantic schema is validated in your code after the reply arrives. A TypedDict or JSON schema reply is only parsed as JSON. Any guarantee about keys and types then comes from the provider's schema enforcement and not from LangChain. This topic shows how to get that enforcement and when to add your own check.

![with_structured_output taking a TypedDict as the schema the model returning a plain dict](../images/json-output-2/1786090301999-991786354.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A media team tagged thousands of articles with a title and a category. They stored the result as JSON in a database column so a dict was exactly what they needed. A Pydantic class added little. They used a TypedDict with field descriptions and turned on strict mode. Every reply had both keys and the right types. A week later they found a few replies with categories outside their list. That was fixed in the next topic by restricting allowed values.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Many structured outputs are simple and go straight into JSON storage or an HTTP response. Defining classes for each one adds code without adding value. Teams still need the keys and types to be reliable because downstream code reads them directly.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> JSON output gives you a dict in the shape you asked for with very little code. Knowing where the guarantee comes from tells you when strict mode is enough and when you need a validation step.

---

## 2. Core Concepts

### 2.1 with_structured_output also accepts a TypedDict

The same method from Pydantic Output accepts a TypedDict like the ones in Module 2's TypedDict State topic. Use Annotated to add details. Annotated[str, ..., "description"] means a required string with a description for the model. Annotated[int | None, None, "description"] means an optional field with a default of None. The class docstring becomes the schema description just as with Pydantic.

### 2.2 Or a JSON schema dict

You can also pass a JSON schema written as a dict with title and description and type and properties and required keys. This is useful when the schema comes from a config file or another service. JSON schema also supports enum for a fixed list of allowed values. Both forms return a plain dict that you read with brackets such as result["category"].

### 2.3 Where the guarantee comes from

For dict schemas LangChain parses the reply with a JSON parser and does no type checking. With ChatOpenAI the schema is sent in json_schema mode but strict is off by default for TypedDict and dict schemas. Pass strict=True to make OpenAI enforce the schema. In strict mode every property must be listed as required and LangChain adds additionalProperties false for you. Providers that use tool calling follow the schema well but may not enforce it. When a wrong type would cause real harm validate the dict yourself or use a Pydantic model.

### 2.4 JSON mode is weaker

method="json_mode" only guarantees that the reply is valid JSON. It sends no schema so you must describe the keys in the prompt. That is the Module 8 approach with a parser attached. Prefer a schema whenever the provider supports one.

| Schema Type | Returns | Validated in Your Code |
|---|---|---|
| Pydantic model (previous topic) | Pydantic object | Yes by Pydantic |
| TypedDict (this topic) | dict | No. Use strict=True or your own check |
| JSON schema dict (this topic) | dict | No. Use strict=True or your own check |
| json_mode with no schema | dict | No. Only valid JSON is guaranteed |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write a TypedDict with a docstring and Annotated descriptions or write a JSON schema dict.
> - Call model.with_structured_output(schema) and pass strict=True when the provider supports it.
> - Call invoke and read the returned dict with brackets.
> - If a wrong value would cause harm validate the dict before using it.

![Pydantic Output giving a real object with full validation versus JSON Output giving a plain dict with structure only](../images/json-output-2/1786090304582-399730261.png)

---

## 4. Architecture & System Design

### 4.1 Right-sizing structured output

A dict output fits naturally into LangGraph state because state is often a TypedDict itself. The node can write the dict into one state key and later nodes read it by key. This works well for tags and labels and short summaries that are stored or forwarded as JSON.

Pick Pydantic when you need constraints such as ranges or custom validators or when many parts of the code use the object. Pick a JSON schema dict when the schema is defined outside Python or shared with another language. Pick a TypedDict for small internal shapes where strict mode gives you enough safety.

---

## 5. Examples

### 5.1 A simple example

Converting a TypedDict with Annotated descriptions into the JSON schema that the model receives. convert_to_json_schema is the helper LangChain uses for this.

```python
import json
from typing import Annotated, TypedDict
from langchain_core.utils.function_calling import convert_to_json_schema


class ArticleMetadata(TypedDict):
    """Metadata for one news article."""

    title: Annotated[str, ..., "A short title of at most 8 words"]
    category: Annotated[str, ..., "One of technology or energy or finance or health"]


print(json.dumps(convert_to_json_schema(ArticleMetadata), indent=2))
```

Output:

```text
{
  "title": "ArticleMetadata",
  "description": "Metadata for one news article.",
  "type": "object",
  "properties": {
    "title": {
      "description": "A short title of at most 8 words",
      "type": "string"
    },
    "category": {
      "description": "One of technology or energy or finance or health",
      "type": "string"
    }
  },
  "required": [
    "title",
    "category"
  ]
}
```

### 5.2 A slightly bigger example

Showing that the JSON parser used for dict schemas does not check types. Pydantic's TypeAdapter can validate a TypedDict when you need that check.

```python
from typing import TypedDict
from langchain_core.output_parsers import JsonOutputParser
from pydantic import TypeAdapter, ValidationError


class TicketTriage(TypedDict):
    category: str
    priority: int


parser = JsonOutputParser()
reply = '{"category": "billing", "priority": "high", "note": "extra key"}'

data = parser.parse(reply)
print("Parsed dict:", data)

try:
    TypeAdapter(TicketTriage).validate_python(data)
except ValidationError as error:
    print("Check failed:", [f"{e['loc'][0]}: {e['msg']}" for e in error.errors()])
```

Output:

```text
Parsed dict: {'category': 'billing', 'priority': 'high', 'note': 'extra key'}
Check failed: ['priority: Input should be a valid integer, unable to parse string as an integer']
```

The parser accepted a string for an int field and an extra key. Strict mode on the provider side prevents such replies. TypeAdapter is a cheap extra check when you cannot rely on strict mode.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal content tagging service reads its schemas from a shared JSON file that both the Python agent and a TypeScript frontend use. The agent passes each schema dict to with_structured_output with strict=True and writes the returned dict straight into a JSON column. No Python classes are needed and the frontend reads the same shape.

---

## 6. Code Implementation

A TypedDict schema with descriptions and strict mode. The result is a plain dict.

```python
from typing import Annotated, TypedDict
from langchain_openai import ChatOpenAI


class ArticleMetadata(TypedDict):
    """Metadata for one news article."""

    title: Annotated[str, ..., "A short title of at most 8 words"]
    category: Annotated[str, ..., "One of technology or energy or finance or health"]


model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
structured_model = model.with_structured_output(ArticleMetadata, strict=True)

result = structured_model.invoke(
    "This article discusses the latest trends in solar and wind energy adoption across Asia."
)
print(type(result).__name__)
print(result["title"])
print(result["category"])
```

This needs an OPENAI_API_KEY. The first line prints dict. The category should be energy and the title wording will vary. The schema conversion and the request settings were checked offline.

---

## 7. Libraries & Ecosystem

- with_structured_output with a TypedDict or a JSON schema dict and the strict and method arguments.
- typing.TypedDict and typing.Annotated for descriptions and defaults.
- langchain_core.utils.function_calling.convert_to_json_schema to see the schema the model receives.
- pydantic.TypeAdapter to validate a dict against a TypedDict when needed.
- JsonOutputParser in langchain_core.output_parsers which is the parser used for dict schemas.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Very little code for simple shapes.
- The dict drops straight into state or JSON storage or an API response.
- JSON schema dicts can be shared with services written in other languages.
- With strict=True on OpenAI the keys and types are enforced by the provider.

### 8.2 Limitations

- LangChain does not validate dict outputs so safety depends on strict mode or your own check.
- No custom validators or rich constraints like Pydantic offers.
- Bracket access has no attribute autocomplete and typos in key names show up only at run time.
- Strict mode requires every property to be required.

### 8.3 Alternatives to consider

Strings like category can still take any value. The next topic Typed Output shows how Literal types and enums restrict a field to a fixed set of values and how dataclasses can also serve as schemas.

---

## 9. Best Practices

- Add a docstring and Annotated descriptions so the model knows what each key means.
- Pass strict=True with OpenAI models for dict schemas.
- Use enum in JSON schema dicts for fields with a fixed set of values.
- Validate with TypeAdapter or switch to Pydantic when a wrong type would cause harm.
- Keep dict schemas small and flat.

---

## 10. Real Company Usage

OpenAI's Structured Outputs feature takes a JSON schema in the response_format parameter with a strict flag. Supported keywords include enum and anyOf and nested objects. LangChain builds that parameter from your TypedDict or dict.

LangChain's structured output guide shows the same with_structured_output call working with Pydantic models and TypedDicts and JSON schema dicts. It notes that only Pydantic outputs are validated by LangChain.

Teams that share schemas across services often keep them as JSON schema files. The same file can validate API payloads and define model output so one change updates both.

---

## 11. Hands-on Project

Here is a ticket triage graph that uses a JSON schema dict with enum values and strict mode. A conditional edge routes high priority tickets to escalation based on the returned dict.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

TRIAGE_SCHEMA = {
    "title": "TicketTriage",
    "description": "Triage decision for one customer support ticket.",
    "type": "object",
    "properties": {
        "category": {"type": "string", "enum": ["billing", "technical", "account", "other"]},
        "priority": {"type": "string", "enum": ["low", "medium", "high"]},
        "summary": {"type": "string", "description": "One line summary of the problem"},
    },
    "required": ["category", "priority", "summary"],
}

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
triager = model.with_structured_output(TRIAGE_SCHEMA, strict=True)


class State(TypedDict):
    ticket_text: str
    triage: dict
    routed_to: str


def triage_ticket(state: State) -> dict:
    return {"triage": triager.invoke("Triage this support ticket:\n" + state["ticket_text"])}


def route(state: State) -> str:
    return "escalate" if state["triage"].get("priority") == "high" else "queue"


def escalate(state: State) -> dict:
    return {"routed_to": "on-call " + state["triage"]["category"] + " team"}


def queue(state: State) -> dict:
    return {"routed_to": state["triage"]["category"] + " queue"}


builder = StateGraph(State)
builder.add_node("triage_ticket", triage_ticket)
builder.add_node("escalate", escalate)
builder.add_node("queue", queue)
builder.add_edge(START, "triage_ticket")
builder.add_conditional_edges("triage_ticket", route, ["escalate", "queue"])
builder.add_edge("escalate", END)
builder.add_edge("queue", END)
graph = builder.compile()

tickets = [
    "My UPI payment failed three times and money was debited each time. Please fix this urgently.",
    "How do I change the email address on my account?",
]
for text in tickets:
    result = graph.invoke({"ticket_text": text, "triage": {}, "routed_to": ""})
    print(result["triage"], "->", result["routed_to"])
```

Run this with an OPENAI_API_KEY set. The UPI payment ticket should come back as billing with high priority and route to the on-call billing team. The email change ticket should be account with low or medium priority and go to the account queue. Because of strict mode and enum the category and priority can only be one of the listed values. The routing logic was tested offline with a stub model.

---

## 12. Production Tips & Debugging

- If a key is sometimes missing check whether strict mode is on and the key is in required.
- Use .get() in routing functions when strict mode is off so a missing key does not crash the graph.
- Log the returned dict for a sample of requests and look for unexpected values.
- When the schema grows beyond a few fields consider moving to a Pydantic model.

> **Common mistake**
> 
> Assuming a TypedDict schema is validated the way a Pydantic model is. LangChain only parses the JSON. Without strict mode a reply can contain wrong types or extra keys and your code will receive them as they are.

---

## 13. Summary

JSON output passes a TypedDict or JSON schema dict to with_structured_output and returns a plain dict.

- Annotated adds descriptions and defaults to TypedDict fields.
- LangChain does not validate dict outputs so use strict=True or TypeAdapter when it matters.
- json_mode guarantees only valid JSON and sends no schema.
- The next topic Typed Output restricts fields to fixed values with Literal and covers dataclasses.

