# Defining Tool Schemas

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-defining-tool-schemas

Every tool has an input schema. It tells the model which inputs the tool takes and what each one must look like. A loose schema invites loose inputs such as dates written as next Friday or a booking for forty people. A careful schema guides the model to send exactly what your code expects and lets your code catch anything that still slips through.

![A tool schema has five parts. Types such as string and integer. Required fields. Limits such as enum and pattern and range shown in red. Descriptions with examples. And no extra fields](../images/aad-defining-tool-schemas/overview.png)

*Five parts of a good schema. The limits in red do most of the work.*

In this lesson you will write a strong schema for a booking tool and build a small validator that uses the same schema.

---

## 1. Understanding Tool Schemas

Tool schemas are written in JSON Schema. It is a standard way to describe the shape of JSON data.

### 1.1 What a Schema Describes

A schema lists the properties of the input object. For each one it gives a type and a description and any limits. It also says which properties are required. The model reads all of this before it writes a tool call.

### 1.2 One Schema With Two Jobs

The same schema does two jobs. It guides the model while it writes the input. It also lets your code check the input before the tool runs. Writing it carefully once pays off twice.

> 💡 **Think of It Like This**
> 
> Think of the railway reservation form at a station counter in Madurai. The date has separate boxes for day and month and year. The berth preference has fixed choices to tick. The form allows at most six passengers.
> 
> Because of these boxes the clerk rarely gets a form that says next Friday or asks for forty seats. The form shapes what people write before the clerk even reads it.
> 
> **The reservation form is the tool schema. The boxes and tick choices and the six passenger limit are its types and enums and maximum.**

---

## 2. A Real Story: The Darshan Bookings

Temple bookings are busy and exact. A wrong date or slot means a disappointed family at the gate.

### 2.1 The Setup

Meenal builds a WhatsApp agent for a temple trust in Madurai. Devotees book darshan for a date and a time slot and give a phone number for the e-ticket. Her first schema listed date and slot and devotees and phone as plain strings.

### 2.2 What Went Wrong

The model filled the fields in whatever way the devotee spoke. Dates came as next Friday or 14/11. Slots came as morning or early. One group asked for 40 people in a single booking although the limit is six. Phone numbers with spaces made the SMS fail.

### 2.3 A Schema With Rules

Meenal rewrote the schema. The date must match the YYYY-MM-DD pattern. The slot must be one of four fixed times. Devotees must be a number from 1 to 6. The phone must be ten digits. Extra fields are refused. Each field also gets a description with an example.

![Comparison of a schema with plain strings that allowed vague dates and slots and 40 devotees against a schema with patterns and fixed slots and a range of 1 to 6 that refused unknown fields](../images/aad-defining-tool-schemas/schema-compare.png)

*Same model. The schema showed it exactly what a correct booking looks like.*

Here is the schema Meenal wrote.

```json
{
  "type": "object",
  "properties": {
    "date": {"type": "string", "pattern": "^\\d{4}-\\d{2}-\\d{2}$",
             "description": "Visit date as YYYY-MM-DD such as 2026-11-14"},
    "slot": {"type": "string", "enum": ["06:00", "09:00", "16:00", "19:00"],
             "description": "Darshan start time"},
    "devotees": {"type": "integer", "minimum": 1, "maximum": 6,
                 "description": "Number of people in this booking. At most 6"},
    "phone": {"type": "string", "pattern": "^[6-9]\\d{9}$",
              "description": "10 digit mobile number such as 9876543210"}
  },
  "required": ["date", "slot", "devotees", "phone"],
  "additionalProperties": false
}
```

> 💡 **Step by Step**
> 
> - A family asks for darshan for eight people on 14 November at 6 in the morning and says they are VIP guests.
> - Guided by the schema the model writes the date as 2026-11-14 and the slot as 06:00.
> - Meenal's code checks the input against the same schema before booking.
> - It finds two problems. Eight devotees is above the maximum of six and vip is not a known field.
> - Both problems go back to the model in plain words.
> - The model asks the family to split into two bookings and drops the vip field.

---

## 3. The Building Blocks of a Schema

These keywords cover most tool inputs. Use the tightest one that fits each field.

| Keyword | What It Does | Darshan Example |
|---|---|---|
| type | Sets the kind of value | devotees is an integer |
| required | Lists fields that must be present | date and slot and devotees and phone |
| enum | Allows only fixed choices | Slot is 06:00 or 09:00 or 16:00 or 19:00 |
| pattern | Matches text against a pattern | Date like 2026-11-14 |
| minimum and maximum | Sets a number range | 1 to 6 devotees |
| description | Explains the field with an example | 10 digit mobile number such as 9876543210 |
| additionalProperties | Allows or refuses unknown fields | false so vip is refused |

> **Golden Rule**
> 
> Prefer a fixed list of choices over free text whenever the real choices are known. An enum leaves the model nothing to guess.

---

## 4. Writing Schemas the Model Follows Well

A schema is read by a model and not only by a validator. A few habits make it much easier to follow.

- **Describe every field:** Say what it means and give one example value.
- **Put units in the name:** amount_rupees and duration_minutes leave no doubt.
- **Keep it flat and small:** A few clear fields beat a deep nest of objects.
- **Anchor your patterns:** In JSON Schema a pattern matches anywhere in the text. Write ^ at the start and $ at the end or a value like x2026-11-14y will pass.
- **Refuse extra fields:** Set additionalProperties to false so invented fields are caught.
- **Validate anyway:** Some APIs offer a strict mode that makes the model follow the schema closely. Strict modes often support only part of JSON Schema so check which keywords your provider allows. Still check every input in your own code.

![One schema is sent to the model to guide the tool input and is also used by your code to check that input. Valid input runs the tool and invalid input sends the errors back to the model](../images/aad-defining-tool-schemas/two-uses.png)

*First it shapes the input. Then it checks it.*

---

## 5. Build a Schema Validator in Python

Here is a small validator that understands the keywords in this lesson. It checks three tool calls against Meenal's weak schema and her strong schema. Real projects usually use a library such as jsonschema but building a small one shows exactly what each keyword does.

### 5.1 The Full Code

```python
import re

WEAK = {
    "type": "object",
    "properties": {"date": {"type": "string"}, "slot": {"type": "string"},
                   "devotees": {"type": "string"}, "phone": {"type": "string"}},
}

STRONG = {
    "type": "object",
    "properties": {
        "date": {"type": "string", "pattern": r"^\d{4}-\d{2}-\d{2}$",
                 "description": "Visit date as YYYY-MM-DD such as 2026-11-14"},
        "slot": {"type": "string", "enum": ["06:00", "09:00", "16:00", "19:00"],
                 "description": "Darshan start time"},
        "devotees": {"type": "integer", "minimum": 1, "maximum": 6,
                     "description": "Number of people in this booking. At most 6"},
        "phone": {"type": "string", "pattern": r"^[6-9]\d{9}$",
                  "description": "10 digit mobile number for the e-ticket such as 9876543210"},
    },
    "required": ["date", "slot", "devotees", "phone"],
    "additionalProperties": False,
}

TYPES = {"object": dict, "string": str, "integer": int, "boolean": bool, "array": list}


def validate(value, schema, path="input"):
    kind = schema.get("type")
    if kind:
        wrong_type = not isinstance(value, TYPES[kind]) or (kind == "integer" and isinstance(value, bool))
        if wrong_type:
            return [f"{path} should be {kind}"]
    errors = []
    if kind == "object":
        for key in schema.get("required", []):
            if key not in value:
                errors.append(f"{path}.{key} is required")
        properties = schema.get("properties", {})
        for key, item in value.items():
            if key in properties:
                errors += validate(item, properties[key], f"{path}.{key}")
            elif schema.get("additionalProperties") is False:
                errors.append(f"{path}.{key} is not allowed")
    if "enum" in schema and value not in schema["enum"]:
        errors.append(f"{path} must be one of {' '.join(schema['enum'])}")
    if "pattern" in schema and not re.search(schema["pattern"], value):
        errors.append(f"{path} does not match {schema['pattern']}")
    if "minimum" in schema and value < schema["minimum"]:
        errors.append(f"{path} must be at least {schema['minimum']}")
    if "maximum" in schema and value > schema["maximum"]:
        errors.append(f"{path} must be at most {schema['maximum']}")
    return errors


def report(label, call, schema):
    errors = validate(call, schema)
    print(f"  {label}: {'accepted' if not errors else 'rejected'}")
    for error in errors:
        print(f"      {error}")


if __name__ == "__main__":
    vague = {"date": "next Friday", "slot": "morning", "devotees": "40", "phone": "98765 43210"}
    good = {"date": "2026-11-14", "slot": "06:00", "devotees": 4, "phone": "9876543210"}
    too_many = {"date": "2026-11-14", "slot": "06:00", "devotees": 8, "phone": "9876543210", "vip": True}

    print("Weak schema:")
    report("vague call", vague, WEAK)
    print()
    print("Strong schema:")
    report("vague call", vague, STRONG)
    report("good call", good, STRONG)
    report("too many people", too_many, STRONG)
```

### 5.2 What You Will See

Save the file as `darshan_schema.py` and run `python darshan_schema.py`.

```text
Weak schema:
  vague call: accepted

Strong schema:
  vague call: rejected
      input.date does not match ^\d{4}-\d{2}-\d{2}$
      input.slot must be one of 06:00 09:00 16:00 19:00
      input.devotees should be integer
      input.phone does not match ^[6-9]\d{9}$
  good call: accepted
  too many people: rejected
      input.devotees must be at most 6
      input.vip is not allowed
```

### 5.3 How the Code Works

1. **WEAK and STRONG.** The two schemas. The weak one only says every field is a string.
2. **validate.** Checks the type first and then walks the object for required and unknown fields.
3. **The limits.** Enum and pattern and minimum and maximum each add a plain error message. Like real JSON Schema the pattern is searched anywhere in the text. That is why the patterns start with ^ and end with $ so the whole value must match.
4. **report.** Prints whether a call is accepted and lists every problem found.
5. **The three calls.** A vague call and a good call and a call with too many people and an extra field.

### 5.4 Generating the Schema From Code

Writing JSON by hand is how schemas drift away from the function they describe. In real projects you describe the input once as a Pydantic model and generate the schema from it. The same model then validates the input. Here is Meenal's booking input as a Pydantic model.

```python
import json
import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, ValidationError


class BookDarshan(BaseModel):
    model_config = ConfigDict(extra="forbid")

    date: datetime.date = Field(description="Visit date as YYYY-MM-DD such as 2026-11-14")
    slot: Literal["06:00", "09:00", "16:00", "19:00"] = Field(description="Darshan start time")
    devotees: int = Field(ge=1, le=6, description="Number of people in this booking. At most 6")
    phone: str = Field(pattern=r"^[6-9]\d{9}$", description="10 digit mobile number such as 9876543210")


schema = BookDarshan.model_json_schema()
print(json.dumps(schema["properties"]["devotees"]))
print("additionalProperties:", schema["additionalProperties"])

try:
    BookDarshan.model_validate({"date": "2026-02-30", "slot": "06:00", "devotees": 8, "phone": "9876543210"})
except ValidationError as error:
    for problem in error.errors():
        print(problem["loc"][0], "->", problem["msg"])
```

```text
{"description": "Number of people in this booking. At most 6", "maximum": 6, "minimum": 1, "title": "Devotees", "type": "integer"}
additionalProperties: False
date -> Input should be a valid date or datetime, day value is outside expected range
devotees -> Input should be less than or equal to 6
```

`Literal` becomes an enum and `ge` and `le` become minimum and maximum. `extra="forbid"` becomes additionalProperties false. The date type also catches a date that looks right but does not exist such as 30 February which a pattern alone cannot do. Pass `model_json_schema()` as the tool's input schema and call `model_validate` on what the model sends back.

### 5.5 Try These Changes Yourself

1. Add a maxLength rule for a new name field and test a very long name.
2. Change the slot enum to add 12:00 and send a call that uses it.
3. Add a nested devotee list with name and age for each person and validate it.
4. Send the date 2026-02-30 to the hand written validator. It passes the pattern. Add a check with `datetime.date.fromisoformat` so it is refused like in the Pydantic version.

---

## 6. Common Mistakes

Schema mistakes turn into wrong bookings and confusing errors later.

### 6.1 Mistakes Teams Make

- Making every field a plain string.
- Leaving out descriptions so the model has to guess what a field means.
- Allowing extra fields so invented options slip through.
- Writing the schema by hand and letting it drift away from the function.
- Trusting the model to follow the schema without checking the input in code.

> **Golden Rule**
> 
> Write the tightest schema that still allows every valid request. Each limit you add is one less mistake the model can make.

---

## 7. Interview Questions

Schema questions show whether you can make tools safe and predictable.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What language are tool schemas written in? | JSON Schema. |
| What two jobs does a tool schema do? | It guides the model while writing the input and lets code check that input. |
| When should you use an enum? | Whenever the valid choices are known and fixed. |
| Why set additionalProperties to false? | So fields the model invents are refused instead of ignored. |
| Is a strict schema mode enough on its own? | No. Always validate the input in your own code too. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A schema lists each input with its type and limits and description.
- One schema both shapes and checks the input.
- Use enum and pattern and range to remove guesswork.
- Describe every field with an example.
- Refuse unknown fields.
- Always validate in code even with a strict mode.

### 8.2 What Comes Next

A perfect schema does not help if the model picks the wrong tool. In the next lesson **Tool Descriptions and Selection** you will learn how the model chooses between tools.

