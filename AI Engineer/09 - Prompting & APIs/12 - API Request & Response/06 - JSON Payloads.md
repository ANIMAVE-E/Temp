# JSON Payloads

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/json-payloads

The previous lesson covered status codes that signal the outcome of a request. This lesson covers JSON payloads. JSON is the data format of almost every request and response body in this module. It is also the format of tool call arguments and structured outputs that models produce.

![Structured data needing to travel over a request formatted as a JSON payload resulting in it being universally understood by both client and server](../images/json-payloads/1785910780537-224926358.png)

*This is exactly what JSON payloads provide: a universally understood format for structured data to travel reliably between a client and a server.*

---

## 1. Introduction

### 1.1 What is it?

A JSON payload is data written in JSON (JavaScript Object Notation) and sent as an HTTP body. JSON is plain text with a strict grammar defined in RFC 8259. It has objects in curly braces and arrays in square brackets. Its values are strings and numbers and true and false and null.

### 1.2 Why does it exist?

Systems written in different languages need one shared way to describe structured data. JSON is simple enough for humans to read and for every language to parse with a standard library. That made it the default format for web APIs.

### 1.3 Why should you learn it?

LLM work uses JSON everywhere. Request and response bodies are JSON. Tool call arguments arrive as a JSON string you must parse. Structured outputs and batch files and fine-tuning datasets are JSON or JSON Lines. Small syntax slips such as single quotes or a trailing comma break all of them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A standardized form with clearly labeled fields lets anyone regardless of language or background fill it out and have it understood consistently. JSON provides that same kind of universally understood structured format for data exchanged between systems.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer in Kolkata asked a model to reply in JSON and passed the text straight to json.loads. It worked in testing. In production the model sometimes wrapped the JSON in ```json fences and sometimes left a trailing comma. Each time the app crashed. Parsing with error handling and validating with a schema fixed the problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The request body and response body lessons earlier in this module are both JSON. This lesson covers the format itself. It explains the syntax rules and how Python maps to JSON. It also covers the JSON that models produce.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| JSON | A text format for structured data with objects and arrays and simple values |
| Serialisation | Turning program data into JSON text. In Python this is json.dumps |
| Parsing | Turning JSON text back into program data. In Python this is json.loads |
| Object | Key and value pairs in curly braces. Keys must be strings in double quotes |
| Array | An ordered list of values in square brackets such as a list of messages |
| JSON Lines | One JSON object per line. Batch APIs and fine-tuning files use it |

### 3.2 Fundamental principles

XML and plain text are rare in modern APIs. JSON won because it is shorter than XML and maps directly to dictionaries and lists in most languages. Its rules are strict though. Strings and keys need double quotes. Trailing commas and comments are not allowed. true and false and null must be lowercase.

![Other formats like XML or plain text being less common for modern APIs compared with JSON being the de facto standard format for modern web APIs](../images/json-payloads/1785910782571-707616657.png)

*This comparison shows exactly why JSON has become the dominant choice for structuring data in nearly every modern LLM API.*

### 3.3 Important components

- Objects of key and value pairs. They become a dict in Python.
- Arrays of ordered values. They become a list in Python. A conversation history is an array of message objects.
- Basic values. Strings become str and numbers become int or float. true and false become True and False and null becomes None.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Structure data as key-value pairs and lists.
> - Serialize that structure into JSON text.
> - Send or receive the JSON as the request or response body.
> - Parse the JSON back into usable program data.

### 4.2 Internal processing

json.dumps walks your Python data and writes JSON text. Python True becomes true and None becomes null. By default non-ASCII characters such as Hindi text become escapes like \u0928. ensure_ascii=False keeps them readable. json.loads does the reverse and raises json.JSONDecodeError when the text breaks the grammar.

![Structuring data as key-value pairs and lists serializing into JSON text sending or receiving as the request or response body parsing back into usable program data](../images/json-payloads/1785910784181-372149447.png)

*This flow is exactly the practical serialization and parsing cycle behind every JSON-based API exchange.*

### 4.3 Data flow

JSON data types are objects and arrays and strings and numbers and booleans and null. Dates and bytes and sets are not JSON types. They must be converted first. A date usually becomes to an ISO string such as 2026-11-30.

![JSON data types including objects as key-value pairs like a dictionary arrays as ordered lists of values and strings numbers booleans and null](../images/json-payloads/1785910785771-896960266.png)

*Understanding these basic types together is exactly what a developer needs to correctly construct and parse any JSON payload.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The client serialises its data to JSON and sends it. The server parses it and validates it and builds a reply. It serialises the reply back to JSON. Both sides only need to agree on the JSON shape. Their programming languages can differ.

![A client and server exchanging structured data both serializing and parsing using the shared JSON standard data structure preserved correctly reliable language-independent communication achieved](../images/json-payloads/1785910787410-918744721.png)

*This end-to-end view is exactly why JSON works so well as a shared standard: it preserves structured data reliably regardless of what language either side is written in.*

### 5.2 Component interaction

- The next lesson covers error handling. It deals with failed requests and responses that cannot be parsed.
- The request body and response body lessons earlier in this module are JSON payloads.
- The JSON generation lesson in the Structured Outputs module covers prompting a model to produce JSON. This lesson covers parsing and validating what it produces.

### 5.3 Scalability considerations

Standard JSON libraries are fast enough for nearly every API workload. For very high volumes faster parsers such as orjson help. Pydantic's model_validate_json parses and validates in one step.

### 5.4 Where it fits in production

Production apps use JSON for every LLM request and response. They validate JSON that comes from a model before acting on it.

---

## 6. Examples

### 6.1 Beginner example

Serialise one chat message with json.dumps and parse it back. Note how Python True and None map to JSON true and null. Note also how Hindi text is escaped unless you pass ensure_ascii=False.

```python
import json

message = {"role": "user", "content": "नमस्ते", "urgent": True, "attachment": None}

text = json.dumps(message)
print(text)
print(json.dumps(message, ensure_ascii=False))

back = json.loads(text)
print(back == message, type(back["urgent"]).__name__, back["attachment"])
```

Output: the first line shows the content as \u0928\u092e\u0938\u094d\u0924\u0947 with true and null. The second line shows नमस्ते as normal text. The last line is True bool None.

### 6.2 Intermediate example

Tool call arguments from the OpenAI API arrive as a JSON string and not as a dictionary. This example parses them. It then shows three common ways model output breaks JSON.

```python
import json

tool_call = {
    "id": "call_1",
    "type": "function",
    "function": {"name": "get_weather", "arguments": "{\"city\": \"Mumbai\", \"unit\": \"celsius\"}"},
}

raw_args = tool_call["function"]["arguments"]
print(type(raw_args).__name__)
args = json.loads(raw_args)
print(args["city"], args["unit"])

broken_outputs = [
    "{'city': 'Mumbai'}",
    '{"city": "Mumbai",}',
    '```json\n{"city": "Mumbai"}\n```',
]
for text in broken_outputs:
    try:
        json.loads(text)
    except json.JSONDecodeError as err:
        print("Invalid:", err.msg, "at position", err.pos)
```

Output: str then Mumbai celsius. Then three Invalid lines. Single quotes and the trailing comma both give Expecting property name enclosed in double quotes. The code fence gives Expecting value at position 0.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production chat app sends its conversation history as a JSON array of message objects. It parses tool call arguments with json.loads inside a try block. It validates them with a Pydantic model before running the tool. It writes thousands of prompts for the Batch API as a JSON Lines file.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example parses model output safely. It strips code fences and validates with Pydantic in one step. It also shows how to serialise a date and how to write JSON Lines.

```python
import json
from datetime import date

from pydantic import BaseModel, ValidationError


class WeatherArgs(BaseModel):
    city: str
    unit: str = "celsius"
    days: int = 1


def strip_fences(text):
    text = text.strip()
    if text.startswith("```"):
        text = text.split("\n", 1)[1].rsplit("```", 1)[0]
    return text


def parse_model_json(text):
    try:
        return WeatherArgs.model_validate_json(strip_fences(text))
    except ValidationError as err:
        return f"rejected: {err.errors()[0]['type']} at {err.errors()[0]['loc']}"


samples = [
    '{"city": "Pune", "days": 3}',
    '```json\n{"city": "Delhi"}\n```',
    '{"city": "Goa", "days": "three"}',
    '{"city": "Goa",}',
]
for s in samples:
    print(parse_model_json(s))

record = {"user": "asha", "asked_on": date(2026, 11, 30)}
try:
    json.dumps(record)
except TypeError as err:
    print("TypeError:", err)
print(json.dumps(record, default=str))

lines = [{"custom_id": "q1", "body": {"prompt": "Hi"}}, {"custom_id": "q2", "body": {"prompt": "Bye"}}]
jsonl = "\n".join(json.dumps(x) for x in lines)
print(jsonl)
```

Output: city='Pune' unit='celsius' days=3 then city='Delhi' unit='celsius' days=1. Then rejected: int_parsing at ('days',) and rejected: json_invalid at (). Then TypeError: Object of type date is not JSON serializable and {"user": "asha", "asked_on": "2026-11-30"}. The last two lines are the two JSON Lines records.

### 7.2 Code explanation

- strip_fences removes ```json fences that models often add around JSON.
- model_validate_json parses the text and checks types in one step. Defaults fill missing fields such as unit and days.
- days as the string three fails validation. The trailing comma fails parsing. Both are caught instead of crashing the app.
- json.dumps cannot serialise a date. default=str converts it to an ISO string.
- JSON Lines is simply one json.dumps result per line.

### 7.3 Best coding practices

- Always use a JSON library. Never build JSON with string concatenation or f-strings because quotes and newlines in user text will break it.
- Wrap json.loads of model output in try and except json.JSONDecodeError.
- Validate parsed model output against a schema before acting on it.
- Use the provider's structured outputs feature when you need guaranteed valid JSON.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The built-in json module in Python and similar standard libraries in every language.
- Pydantic from the Structured Outputs module for typed parsing and validation.
- orjson for faster serialisation when payloads are large or very frequent.

### 8.2 Frameworks

FastAPI parses JSON request bodies into Pydantic models and serialises responses to JSON automatically. LLM SDKs do the same for API calls.

### 8.3 Tools

jq filters and pretty-prints JSON in the terminal. python -m json.tool validates and formats a JSON file. Editors highlight syntax errors as you type.

### 8.4 When to use each

Use json for simple data and Pydantic when you need validation. Use the provider's structured outputs or JSON mode when the model itself must return JSON.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- JSON is readable and supported by every mainstream language.
- It maps directly to dictionaries and lists so code stays simple.
- Every LLM provider uses it so skills transfer across APIs.

### 9.2 Drawbacks

- There are no native date or binary types so you need conventions such as ISO strings and base64.
- The grammar is strict. One stray comma or single quote makes the whole payload invalid.
- Field names repeat in every object which makes large payloads verbose.

### 9.3 Trade-offs

JSON gives up rich types and compactness in exchange for simplicity and universal support. Binary formats such as Protocol Buffers are smaller but much harder to read and debug.

### 9.4 Common mistakes

- Building JSON by string concatenation.
- Calling json.loads on model output without error handling.
- Forgetting that tool call arguments are a JSON string and indexing them like a dict.
- Trying to serialise dates or sets without converting them first.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always serialises and parses with a library. It validates external JSON against a schema.

### 10.2 Optimization techniques

Use Pydantic models from the Structured Outputs module to parse and validate JSON payloads in one step.

### 10.3 Performance recommendations

Keep payloads flat and small. Drop null or unused fields before sending because every character in a prompt costs input tokens.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API uses JSON bodies with camelCase fields such as generationConfig. It can return JSON that matches a given schema through responseMimeType and responseSchema.

### 11.2 OpenAI

OpenAI's API uses JSON for requests and responses. Tool call arguments come back as a JSON string. Structured outputs with a JSON schema make the model's reply match that schema.

### 11.3 Anthropic

Anthropic's Messages API uses JSON bodies. Tool use blocks return input as an already parsed JSON object rather than a string.

### 11.4 OpenAI Batch API

OpenAI's Batch API takes a JSON Lines file. Each line is one request with a custom_id. Results come back as JSON Lines too.

### 11.5 Amazon

Amazon Bedrock uses JSON bodies for InvokeModel and Converse. Its batch inference jobs read JSON Lines files from S3.

### 11.6 Microsoft

Azure OpenAI uses the same JSON payloads as OpenAI including structured outputs and JSON Lines for batch jobs.

### 11.7 Production architecture

A typical production setup uses JSON for every API call. It parses model generated JSON defensively and validates it with schemas. It stores batch jobs and evaluation datasets as JSON Lines.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a safe JSON parser for model output that handles code fences and syntax errors and wrong types.

### 12.2 Step-by-step implementation

1. Write a Pydantic model for the fields you expect from the model.
2. Strip code fences and surrounding text from the raw reply.
3. Parse and validate with model_validate_json and catch ValidationError.
4. Return a clear error message that you could send back to the model to ask for a fix.
5. Test with valid JSON and single quotes and a trailing comma and a wrong type.

### 12.3 Production-ready approach

A production-ready approach uses libraries for all JSON work. It validates model output with schemas and logs the raw text of any payload that fails.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are JSONDecodeError from model output wrapped in fences or with trailing commas. Another is a TypeError when a payload contains a date or a set.

### 13.2 Debugging techniques

Read the error position in JSONDecodeError and look at the text around that index. Pretty-print the payload with python -m json.tool to spot the problem quickly.

### 13.3 Monitoring

Track the rate of parse and validation failures for model generated JSON. A rise often follows a prompt change or a model upgrade.

### 13.4 Logging

Log the raw text of every payload that fails to parse so you can reproduce the failure.

### 13.5 Security

Never use eval on JSON text because it would run code. Validate model generated JSON before using it in database queries or tool calls.

### 13.6 Cost optimization

Compact JSON without extra spaces and without empty fields saves input tokens when JSON is part of a prompt.

---

## 14. Summary

### 14.1 Key takeaways

- JSON is the text format behind almost every LLM API body.
- Objects and arrays and strings and numbers and booleans and null are its only types.
- Use json.dumps and json.loads or Pydantic. Never build JSON by hand.

### 14.2 Important points to remember

- Tool call arguments may arrive as a JSON string that you must parse.
- Handle parse errors and validate model generated JSON.
- Convert dates and other non-JSON types before serialising.
- The next lesson covers error handling. It deals with failed requests and payloads you cannot parse.

### 14.3 Quick revision

JSON payloads carry nearly all LLM API data from request bodies to tool call arguments and batch files. Serialise and parse with a library and validate anything a model produces. The next lesson covers error handling.

