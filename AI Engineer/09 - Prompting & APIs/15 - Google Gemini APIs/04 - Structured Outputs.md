# Structured Outputs

*AI Engineer › Prompting & APIs › Google Gemini APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/structured-outputs

The previous lesson covered streaming responses from OpenAI. This lesson covers Structured Outputs. It is the OpenAI feature that makes a model's reply follow a JSON Schema that you supply. You get JSON your code can load straight into an object instead of free text that you have to pick apart.

---

## 1. Introduction

### 1.1 What is it?

Structured Outputs lets you pass a JSON Schema with your request and set strict to true. The model's output is then constrained so that it always matches that schema. Every required key is present and every value has the right type and enum fields only use the allowed values. It works in two places. It works for the reply format and for the arguments of function tools.

### 1.2 Why does it exist?

Applications need data and not prose. A ticket router needs a category and a priority. An invoice pipeline needs a vendor and an amount. Asking for JSON in the prompt works most of the time but not every time. A missing key or a stray sentence before the JSON breaks your parser. Structured Outputs moves the guarantee from the prompt into the API.

### 1.3 Why should you learn it?

This builds on the Structured Outputs module earlier in the course where you learnt JSON generation and schema based outputs and Pydantic models. Here you see the exact OpenAI request fields and SDK helpers that put those ideas into practice.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A college admission form has fixed boxes for name and date of birth and category with tick boxes for the allowed options. The office can process thousands of forms because every form has the same shape. Asking for a free form letter instead would mean reading each one by hand. A JSON Schema is the form and Structured Outputs makes sure the model fills every box with a valid answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An Indore logistics company asked a model to return delivery complaints as JSON using only a prompt. About one reply in a few hundred came back with a missing field or the word Sure before the JSON. Each one crashed a nightly job. Switching to Structured Outputs with strict true and a Pydantic model removed those failures. They still kept checks for refusals and cut off replies.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> There are three levels of control. A prompt that asks for JSON is a request the model may ignore. JSON mode guarantees valid JSON but not your keys or types. Structured Outputs guarantees valid JSON that matches your schema. Knowing which level you are using tells you which checks your code still needs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Structured Outputs | OpenAI feature that makes output match a supplied JSON Schema when strict is true |
| JSON Schema | A standard JSON description of the fields and types and allowed values of an object |
| strict: true | Turns on schema enforcement. Without it the schema is only a hint |
| JSON mode | The older option type json_object. Guarantees valid JSON but not that it matches any schema |
| Refusal | When the model declines for safety reasons it returns a refusal field instead of JSON |
| output_parsed and parsed | SDK helper fields that hold the reply already converted into your Pydantic model |

### 3.2 Fundamental principles

Prompt only JSON relies on the model choosing to follow instructions. Structured Outputs uses constrained decoding. While the model generates each token the API only allows tokens that keep the output valid for your schema. That is why the guarantee is close to absolute instead of very likely. The model still decides the values so a wrong but well formed answer is still possible.

### 3.3 Important components

- A schema written as plain JSON Schema or generated from a Pydantic model by the SDK.
- Strict mode rules: every object needs additionalProperties false and every property must be listed in required. Model an optional field as a type that also allows null.
- The request field. In Chat Completions it is response_format with type json_schema. In the Responses API it is text.format with type json_schema.
- Response handling for three cases: parsed data or a refusal or an incomplete reply that ran out of tokens.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Describe the data as a Pydantic model or a JSON Schema.
> - Send it with strict true. With the SDK use responses.parse with text_format or chat.completions.parse with response_format.
> - The API constrains generation so the JSON matches the schema.
> - Check for a refusal or an incomplete reply.
> - Use the parsed object directly in your code.

### 4.2 Internal processing

The SDK does the schema work for you. When you pass a Pydantic class it converts the class to a strict JSON Schema. It adds additionalProperties false and marks every field as required. Optional fields become a type that also allows null. When the reply comes back it validates the JSON into your class. If generation stopped because of the token limit the parse helper raises an error instead of returning half a JSON object.

### 4.3 Data flow

Typical uses are extraction (invoices and resumes and KYC forms) and classification (ticket category and sentiment and intent) and feeding replies into other systems such as databases and queues. Use strict function tools when the model should call your code. Use a structured reply format when you just want data back.

![Structured output use cases including extracting specific fields from text feeding a reply directly into another system and producing a consistent machine-readable answer](../images/structured-outputs/1785912510453-844792445.png)

*Recognizing these use cases together is exactly what a developer needs to see when structured outputs are the right choice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In an application the schema lives in code next to the logic that uses it. The same Pydantic class defines the request schema and the type your code receives and the validation rules. That keeps the model and the database and the API in sync when a field changes.

### 5.2 Component interaction

- It continues from streaming responses in the previous lesson. You can stream structured output but you parse it only after the stream completes.
- It applies the JSON generation and schema based outputs and Pydantic models lessons from the Structured Outputs module to OpenAI's API.
- Strict function tools use the same schema rules as the function calling and tool calling lessons.
- The next lesson covers the vision API. Structured Outputs combine well with it to pull fields out of photos of bills and documents.

### 5.3 Scalability considerations

A stable schema lets you run the same extraction on millions of inputs and load the results without manual checks. OpenAI processes a new schema the first time it sees it and caches it. The first request with a new schema can be slower so avoid generating a different schema on every request.

### 5.4 Where it fits in production

Production teams use Structured Outputs for any step where code reads the model's answer. They keep prompt only JSON for quick experiments.

---

## 6. Examples

### 6.1 Beginner example

Here is Structured Outputs with a hand written JSON Schema on Chat Completions. Note additionalProperties false and the null type that makes order_id optional while still listing it under required. The code checks for a refusal before loading the JSON.

```python
import json

from openai import OpenAI

client = OpenAI()

ticket_schema = {
    "type": "object",
    "properties": {
        "category": {"type": "string", "enum": ["billing", "delivery", "refund", "other"]},
        "urgent": {"type": "boolean"},
        "order_id": {"type": ["string", "null"]},
    },
    "required": ["category", "urgent", "order_id"],
    "additionalProperties": False,
}

completion = client.chat.completions.create(
    model="gpt-5-mini",
    messages=[
        {"role": "developer", "content": "Classify the customer support message."},
        {"role": "user", "content": "Order 88213 still not delivered and my sister's wedding is tomorrow!"},
    ],
    response_format={
        "type": "json_schema",
        "json_schema": {"name": "ticket", "schema": ticket_schema, "strict": True},
    },
)

message = completion.choices[0].message
if message.refusal:
    print("Model refused:", message.refusal)
else:
    ticket = json.loads(message.content)
    print(ticket["category"], ticket["urgent"], ticket["order_id"])
```

A typical run prints delivery True 88213. The values depend on the model but the shape is guaranteed: category is one of the four enum values and urgent is a boolean and order_id is a string or null.

### 6.2 Intermediate example

Writing schemas by hand gets tedious. The SDK's parse helpers accept a Pydantic class and give you back an instance of it. Nested lists of objects work too. This example extracts a food order.

```python
from pydantic import BaseModel
from openai import OpenAI


class LineItem(BaseModel):
    description: str
    quantity: int
    unit_price: float


class Order(BaseModel):
    customer_name: str
    items: list[LineItem]


client = OpenAI()

response = client.responses.parse(
    model="gpt-5-mini",
    instructions="Extract the order. Prices are in rupees.",
    input="Ravi wants 2 masala dosas at 90 each and 3 filter coffees at 40 each.",
    text_format=Order,
)

order = response.output_parsed
if order is None:
    print("No parsed output. Check for a refusal or an incomplete response:", response.status)
else:
    total = sum(item.quantity * item.unit_price for item in order.items)
    print(order.customer_name, [item.description for item in order.items], "total:", total)
```

A typical run prints Ravi with the two item names and total: 300.0. Notice that the total is computed in Python from the parsed fields. Let the model extract values and let your code do the arithmetic.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A Jaipur accounting firm receives supplier invoices by email. A job sends each invoice's text to the Responses API with an Invoice Pydantic model through responses.parse. Parsed invoices go straight into their accounting database. A GSTIN must match the 15 character pattern. That rule is checked in Pydantic after parsing because strict mode does not support every JSON Schema keyword. Refusals and parse errors go to a review queue for a person.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete extraction with responses.parse. To run offline a fake server plugged into the real SDK through httpx.MockTransport plays the model. It prints the text.format the SDK actually sent so you can see the strict schema generated from the Pydantic class. Then it returns a JSON reply which the SDK parses into an Invoice object.

```python
import json
from typing import Literal, Optional

import httpx
from openai import OpenAI
from pydantic import BaseModel


class Invoice(BaseModel):
    vendor: str
    amount: float
    currency: Literal["INR", "USD"]
    gstin: Optional[str]


def fake_responses_api(request):
    body = json.loads(request.content)
    fmt = body["text"]["format"]
    print("sent format:", fmt["type"], fmt["name"], "strict =", fmt["strict"])
    print("required:", fmt["schema"]["required"])
    print("additionalProperties:", fmt["schema"]["additionalProperties"])
    answer = {"vendor": "Sharma Traders", "amount": 4720.0, "currency": "INR", "gstin": None}
    return httpx.Response(200, json={
        "id": "resp_demo", "object": "response", "created_at": 0, "status": "completed",
        "model": body["model"], "parallel_tool_calls": True, "tool_choice": "auto", "tools": [],
        "output": [{
            "type": "message", "id": "msg_1", "role": "assistant", "status": "completed",
            "content": [{"type": "output_text", "text": json.dumps(answer), "annotations": []}],
        }],
    })


client = OpenAI(
    api_key="test-key",
    base_url="http://fake.local/v1",
    http_client=httpx.Client(transport=httpx.MockTransport(fake_responses_api)),
)

response = client.responses.parse(
    model="gpt-5-mini",
    instructions="Extract invoice fields. Use null when a field is missing.",
    input="Bill from Sharma Traders. Total payable Rs 4,720 including GST.",
    text_format=Invoice,
)

invoice = response.output_parsed
print(type(invoice).__name__, invoice)
print("amount before 18% GST:", round(invoice.amount / 1.18, 2))
```

Output:

```text
sent format: json_schema Invoice strict = True
required: ['vendor', 'amount', 'currency', 'gstin']
additionalProperties: False
Invoice vendor='Sharma Traders' amount=4720.0 currency='INR' gstin=None
amount before 18% GST: 4000.0
```

### 7.2 Code explanation

- The SDK turned the Invoice class into a json_schema format with strict true. All four fields are required and additionalProperties is false even though gstin is Optional in Python.
- Optional[str] became a type that allows a string or null. The model must still send the gstin key but can set it to null.
- Literal INR or USD became an enum so the model cannot answer Rs or rupees.
- response.output_parsed is a real Invoice instance so invoice.amount is already a float and the arithmetic works.
- To use the real API remove base_url and http_client and set OPENAI_API_KEY.

### 7.3 Best coding practices

- Define schemas as Pydantic models and use the SDK parse helpers.
- Keep schemas small and flat with clear field names and descriptions. Names such as invoice_total_inr guide the model better than x1.
- Handle refusals and incomplete replies before using the data.
- Validate business rules such as formats and ranges in your own code after parsing.
- Let the model extract and classify. Do calculations in code.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai SDKs with responses.parse and chat.completions.parse and Pydantic or Zod support.
- Pydantic for defining schemas in Python and validating the results.
- Instructor which adds structured extraction with retries across many providers.
- Outlines and xgrammar which bring constrained decoding to open source models.

### 8.2 Frameworks

LangChain chat models offer with_structured_output which uses Structured Outputs on OpenAI models. The OpenAI Agents SDK lets you set an output type on an agent. vLLM supports schema constrained output for self hosted models.

### 8.3 Tools

Use the Playground to test a schema before writing code. Pydantic's model_json_schema method shows the schema your class produces.

### 8.4 When to use each

Use Structured Outputs with a reply format when you want data back. Use strict function tools when the model should decide to call your code. Use JSON mode only for older models that do not support Structured Outputs. Use plain text when a person reads the answer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Replies always match your schema so parsing never fails because of a missing key or a wrong type.
- Enums restrict answers to known values which makes routing and analytics reliable.
- Pydantic integration gives you typed objects with almost no glue code.

### 9.2 Drawbacks

- Strict mode supports only a subset of JSON Schema. Some keywords and some patterns are not supported.
- The guarantee covers shape and not truth. Values can still be wrong.
- The first request with a new schema can be slower while it is processed.
- Refusals and token limit cut offs still need handling.

### 9.3 Trade-offs

Structured Outputs trades some schema flexibility for a hard guarantee on shape. For any reply that code consumes this is almost always the right trade.

### 9.4 Common mistakes

- Using JSON mode and assuming the keys will match your schema.
- Leaving a property out of required or leaving out additionalProperties false in a hand written strict schema. The request then fails with an error.
- Ignoring message.refusal or a None output_parsed.
- Trusting values blindly. A valid schema with a wrong amount is still wrong.
- Setting max_output_tokens too low for large objects which leaves the reply incomplete.

---

## 10. Best Practices

### 10.1 Industry standards

The common practice is Pydantic models plus SDK parse helpers plus post parse validation plus a review queue for failures.

### 10.2 Optimization techniques

Reuse the same schema across requests so it stays cached. Remove fields you do not use because every field costs output tokens. Use enums instead of free text for categories.

### 10.3 Performance recommendations

Put stable instructions first and the variable input last so prompt caching can help. Pick a small fast model for simple extraction and test it on a set of real examples.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI introduced Structured Outputs in August 2024. It supports response formats with a JSON Schema and strict function tools. OpenAI describes it as constrained decoding that makes outputs follow the supplied schema.

### 11.2 Google

The Gemini API supports structured output by setting the response MIME type to application/json and passing a response schema. The Google Gemini APIs module covers its text generation.

### 11.3 Anthropic

Claude models get structured data through tool use with an input schema and Anthropic has also added a structured outputs option to its API. The Anthropic APIs module covers tool use.

### 11.4 Open source servers

vLLM and other open source servers support schema guided generation using libraries such as xgrammar and Outlines. This gives local models similar guarantees.

### 11.5 Instructor

Instructor is a popular open source Python library for structured extraction with Pydantic models. It works with OpenAI and many other providers and can retry when validation fails.

### 11.6 LangChain

LangChain's with_structured_output method returns Pydantic objects from chat models. On OpenAI models it uses Structured Outputs under the hood.

### 11.7 Production architecture

A typical production setup defines Pydantic models for each extraction task and calls the parse helpers. It validates business rules after parsing and sends refusals and failures to a review queue. It tracks the failure rate per schema version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a resume parser that turns plain text resumes into structured candidate records.

### 12.2 Step-by-step implementation

1. Define a Candidate Pydantic model with name and email and years_of_experience and a list of skills and an optional current_company.
2. Call responses.parse with text_format=Candidate on five sample resumes.
3. Handle refusals and incomplete replies and print a clear message for each.
4. Add a Pydantic validator that checks the email format and that experience is between 0 and 50.
5. Save valid records to a CSV file and failed ones to a review file.

### 12.3 Production-ready approach

A production ready version versions its schemas and logs which version produced each record. It checks values against business rules and measures accuracy on a labelled test set before changing a schema or a model.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a 400 error from a hand written schema that breaks strict mode rules and a crash on a refusal where output_parsed is None. Another is an incomplete reply from a low max_output_tokens.

### 13.2 Debugging techniques

When a strict schema is rejected read the error message. It usually names the property that is missing from required or the unsupported keyword. Print YourModel.model_json_schema() to see what Pydantic generated.

### 13.3 Monitoring

Track the share of refusals and incomplete replies and validation failures per schema. A jump after a prompt or model change is a regression signal.

### 13.4 Logging

Log the schema name and version and the parsed result and any validation errors. Log the raw text only where privacy rules allow.

### 13.5 Security

Parsed output is still model output. Validate it before writing to a database or calling another system. Never build SQL or shell commands from extracted strings without escaping.

### 13.6 Cost optimization

Each field costs output tokens so keep schemas lean. Reusing the same schema avoids the slower first request for a new schema and keeps instructions cacheable.

---

## 14. Summary

### 14.1 Key takeaways

- Structured Outputs with strict true makes OpenAI replies match your JSON Schema.
- Use responses.parse or chat.completions.parse with a Pydantic model to get typed objects.
- JSON mode only guarantees valid JSON and prompt only JSON guarantees nothing.

### 14.2 Important points to remember

- In strict schemas every field is required and additionalProperties is false. Use null for optional values.
- Always handle refusals and incomplete replies.
- Shape is guaranteed but correctness is not so validate values.
- The next lesson covers the vision API where the model reads images.

### 14.3 Quick revision

Structured Outputs makes OpenAI models return JSON that matches your schema. Use Pydantic with the SDK parse helpers and handle refusals and validate the values. The next lesson covers the vision API.

