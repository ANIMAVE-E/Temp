# Request Body

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/request-body

The previous lesson covered headers that carry request metadata. This lesson covers the request body. It is the actual content of an LLM API call. It holds the model name and the conversation and the settings that control generation.

![A prompt and generation parameters structured into a JSON request body resulting in the server parsing the body to understand what to generate](../images/request-body/1785910473281-928709764.png)

*This is exactly what a request body carries: the actual prompt and generation parameters structured as JSON telling the server exactly what to generate.*

---

## 1. Introduction

### 1.1 What is it?

The request body is the data sent after the headers in a POST request. For LLM APIs it is a JSON object. The Content-Type: application/json header from the previous lesson tells the server to parse it as JSON. File uploads are the main exception and use multipart/form-data.

### 1.2 Why does it exist?

A prompt with a long chat history or a retrieved document can run into many kilobytes. Headers are meant for short metadata. The body has room for content of any size and for nested structures such as a list of messages or a list of tool definitions.

### 1.3 Why should you learn it?

Every prompt you send ends up as a request body. Field names differ between providers and between API versions. So you need to read a body to debug a 400 error or switch providers or understand what an SDK is really sending.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A package's actual contents distinct from the shipping label attached to the outside carry the real substance of what is being delivered. A request body works the same way carrying the actual prompt content distinct from the header metadata attached alongside it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Hyderabad switched their bot from GPT-4o to a reasoning model. Every call started failing with 400. Their body still sent max_tokens and temperature. The newer model expects max_completion_tokens and does not accept a custom temperature. Reading the error and the body fixed it in minutes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Headers from the previous lesson carry metadata. The request body is where the prompt techniques from the earlier modules of this course actually reach the model. This includes system prompts and few-shot examples and structured output schemas.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Request body | The content sent after the headers. For LLM APIs it is a JSON object |
| Field | A named key in the body such as model or messages |
| Required field | A field the API rejects the request without. model and messages are required in Chat Completions |
| messages | An ordered list of turns. Each turn has a role such as system or user or assistant and some content |
| Generation parameters | Optional fields such as temperature or max_completion_tokens that shape the output |
| Schema | The documented shape of a valid body. The API returns 400 when the body does not match it |

### 3.2 Fundamental principles

Headers say who is calling and what format the body uses. The body says what to do. The server only parses the body after the headers pass its checks.

![Headers carrying metadata about the request compared with the request body carrying the actual substantive content being sent](../images/request-body/1785910475243-469291135.png)

*This comparison shows exactly why headers and the request body serve distinct complementary purposes within one HTTP request.*

### 3.3 Important components

- The model field that names which model should answer.
- The messages field that carries the system prompt and the conversation. Some APIs put the system prompt in a separate top-level field.
- Generation parameters such as temperature and an output token limit. The limit is max_completion_tokens in OpenAI Chat Completions and max_output_tokens in the Responses API and max_tokens in Anthropic's Messages API.
- Optional extras such as tools and response_format and stream.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Assemble the prompt and generation parameters.
> - Structure them as a JSON object.
> - Include the JSON object as the request body.
> - The server parses the body to know exactly what to generate.

### 4.2 Internal processing

Your code builds a Python dictionary. The SDK or HTTP client serialises it to JSON text and sends it as bytes after the headers. The server parses the JSON and checks it against its schema. It then turns the messages into tokens for the model. Every character of content becomes input tokens that you pay for.

![Assembling the prompt and generation parameters structuring them as a JSON object including it as the request body server parsing the body to know what to generate](../images/request-body/1785910476845-400646919.png)

*This flow is exactly the practical process behind constructing a correct complete request body for any LLM API call.*

### 4.3 Data flow

A typical body holds the model name and the messages list with the system prompt and conversation history. It also holds generation settings such as temperature and an output token limit. For tool calling it adds a tools list. For structured outputs it adds a response_format or schema.

![Common fields in an LLM API request body including the model name to use messages or prompt content and generation parameters like temperature or max tokens](../images/request-body/1785910478483-684105360.png)

*Recognizing these common fields is exactly what a developer needs to correctly construct a complete working request body.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application builds the body from the system prompt and the chat history and the user's new message. The server validates the body and tokenises the messages. The model then generates a reply within the limits the body sets.

![An application constructing a generation request prompt and parameters assembled into a structured JSON body server parsing the body to understand the request model generating a response matching it](../images/request-body/1785910480020-100729682.png)

*This end-to-end view is exactly how the request body carries a fully specified generation request from the application to the model.*

### 5.2 Component interaction

- The next lesson covers the response body. It is the structured content the server sends back.
- Headers from the previous lesson are the metadata that travels with this content.
- The messages field reflects the system prompts vs user prompts lesson from the first module of this course.
- JSON payloads later in this module go deeper into JSON itself such as escaping and validation.

### 5.3 Scalability considerations

Input tokens in the body drive both cost and latency. Long chat histories grow with every turn. So production apps trim or summarise old turns. The token optimisation and prompt compression lessons earlier in this course apply directly here.

### 5.4 Where it fits in production

Production apps usually build bodies through the official SDK or one shared client. Its typed arguments catch many mistakes before the request is sent.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful Chat Completions body has only model and messages. Printing it as formatted JSON shows exactly what goes over the wire.

```python
import json

body = {
    "model": "gpt-5-mini",
    "messages": [{"role": "user", "content": "What is the capital of India?"}],
}

print(json.dumps(body, indent=2))
```

Output: the same dictionary printed as indented JSON with the keys model and messages.

### 6.2 Intermediate example

The same conversation sent to two providers. OpenAI Chat Completions keeps the system prompt inside messages and uses max_completion_tokens. Anthropic's Messages API puts it in a top-level system field and requires max_tokens.

```python
system = "You are a polite travel assistant for Indian tourists."
history = [
    {"role": "user", "content": "Plan one day in Jaipur."},
    {"role": "assistant", "content": "Start at Amber Fort in the morning."},
    {"role": "user", "content": "Add a lunch place."},
]

openai_body = {
    "model": "gpt-5-mini",
    "messages": [{"role": "system", "content": system}] + history,
    "max_completion_tokens": 300,
}

anthropic_body = {
    "model": "claude-sonnet-4-5",
    "system": system,
    "messages": history,
    "max_tokens": 300,
    "temperature": 0.3,
}

print("OpenAI keys:   ", list(openai_body))
print("Anthropic keys:", list(anthropic_body))
print("Messages sent: ", len(openai_body["messages"]), "vs", len(anthropic_body["messages"]))
```

Output: OpenAI keys: ['model', 'messages', 'max_completion_tokens'] then Anthropic keys: ['model', 'system', 'messages', 'max_tokens', 'temperature'] then Messages sent: 4 vs 3.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support bot builds a new body for every turn. It adds the system prompt and the last ten turns of history and the new user message. It also adds a tools list for order lookup and an output token limit. Older turns are summarised into one short message so the body does not keep growing.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example validates a body with Pydantic before sending it. It then posts it to a fake API built with httpx MockTransport so it runs offline. It also shows what happens when an unvalidated body is missing a required field.

```python
import json
from typing import Literal

import httpx
from pydantic import BaseModel, Field, ValidationError


class Message(BaseModel):
    role: Literal["system", "user", "assistant"]
    content: str = Field(min_length=1)


class ChatRequest(BaseModel):
    model: str
    messages: list[Message] = Field(min_length=1)
    temperature: float | None = Field(default=None, ge=0, le=2)
    max_completion_tokens: int | None = Field(default=None, gt=0)


def fake_api(request: httpx.Request) -> httpx.Response:
    body = json.loads(request.content)
    if "model" not in body or "messages" not in body:
        return httpx.Response(400, json={"error": "model and messages are required"})
    return httpx.Response(200, json={"received_fields": sorted(body)})


client = httpx.Client(base_url="https://llm.example.com", transport=httpx.MockTransport(fake_api))

good = ChatRequest(
    model="gpt-5-mini",
    messages=[{"role": "user", "content": "Summarise GST in one line"}],
    temperature=0.2,
)
payload = good.model_dump(exclude_none=True)
resp = client.post("/v1/chat/completions", json=payload)
print("Good body:", resp.status_code, resp.json())
print("Body size:", len(resp.request.content), "bytes")

try:
    ChatRequest(model="gpt-5-mini", messages=[{"role": "customer", "content": "Hi"}], temperature=3)
except ValidationError as err:
    print("Caught before sending:", err.error_count(), "errors")
    for e in err.errors():
        print(" -", ".".join(str(p) for p in e["loc"]), e["type"])

resp = client.post("/v1/chat/completions", json={"messages": [{"role": "user", "content": "Hi"}]})
print("Unvalidated body:", resp.status_code, resp.json())
```

Output: Good body: 200 {'received_fields': ['messages', 'model', 'temperature']} then Body size: 107 bytes. Then Caught before sending: 2 errors with - messages.0.role literal_error and - temperature less_than_equal. The last line is Unvalidated body: 400 {'error': 'model and messages are required'}.

### 7.2 Code explanation

- ChatRequest describes a valid body. Roles are limited to system or user or assistant and temperature must be between 0 and 2.
- model_dump(exclude_none=True) drops unset optional fields so the body only carries what you chose.
- The bad request with role customer and temperature 3 is caught locally with two clear errors. No API call is wasted.
- The unvalidated body without model reaches the server and comes back as 400 Bad Request.

### 7.3 Best coding practices

- Include every required field the provider documents and use the exact field names for that API version.
- Validate bodies you build by hand before sending them.
- Send only the fields you need. Leave out optional parameters you are not tuning.
- Do not send parameters a model does not support such as a custom temperature on reasoning models.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider SDKs such as openai and anthropic build the body from typed function arguments.
- Pydantic from the Structured Outputs module validates bodies you build yourself.
- LiteLLM translates one OpenAI style body into the format of many other providers.

### 8.2 Frameworks

LangChain and other frameworks covered later in this course build request bodies for you. They map their own message objects to each provider's format.

### 8.3 Tools

Postman and Bruno let you edit a JSON body and resend it quickly. curl sends a body with -d and a JSON string. The SDKs can also log the exact body they send when debug logging is turned on.

### 8.4 When to use each

Use the official SDK for normal calls. Build the body by hand only for raw HTTP calls or for debugging. Use a translation layer such as LiteLLM when you must support several providers with one code path.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A JSON body can carry nested structures such as message lists and tool schemas.
- Clear field names make bodies easy to build in code and easy to read in logs.

### 9.2 Drawbacks

- A missing or wrongly named field causes a 400 error.
- Each provider and API version uses slightly different field names and structure.
- Long histories make the body grow and raise token cost on every turn.

### 9.3 Trade-offs

A JSON body gives precise control over generation. The price is learning each provider's exact schema and keeping the body small.

### 9.4 Common mistakes

- Missing a required field such as model or Anthropic's max_tokens.
- Copying a body from one provider to another without changing field names or the place of the system prompt.
- Sending max_tokens or a custom temperature to a reasoning model that expects max_completion_tokens and a default temperature.
- Sending the full chat history forever until the context window overflows.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice builds bodies through the official SDK or one validated internal client. Field choices stay consistent across the whole app.

### 10.2 Optimization techniques

Keep the body lean. Trim or summarise old turns and drop unused optional fields. Apply the prompt compression lessons from earlier in this course to large context.

### 10.3 Performance recommendations

Validate bodies locally before sending them so mistakes fail in milliseconds instead of after a network round trip.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API generateContent body uses a contents list of parts and a separate systemInstruction field. Settings such as temperature and maxOutputTokens go inside generationConfig.

### 11.2 OpenAI

OpenAI's Chat Completions body uses model and messages with optional fields such as max_completion_tokens and tools and response_format. The newer Responses API uses input instead of messages and max_output_tokens for the limit.

### 11.3 Anthropic

Anthropic's Messages API body requires model and messages and max_tokens. The system prompt goes in a top-level system field and not inside messages.

### 11.4 LiteLLM

LiteLLM is an open source library and proxy. It accepts one OpenAI style body and converts it to the body format of over a hundred providers.

### 11.5 Amazon

Amazon Bedrock's InvokeModel takes a body in each model provider's own format. Its Converse API offers one common body format across models.

### 11.6 Microsoft

Azure OpenAI uses the same body as OpenAI's API. The main difference is that the deployment name in the URL selects the model.

### 11.7 Production architecture

A typical production setup builds every body in one shared client. It validates the body and trims the history to a token budget. It then logs the body size and token counts for each call.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a request body builder that supports a system prompt and chat history and generation settings for two providers.

### 12.2 Step-by-step implementation

1. Write a Pydantic model for a chat request with model and messages and optional generation settings.
2. Add a function that converts it into an OpenAI Chat Completions body.
3. Add a second function that converts it into an Anthropic Messages body with a top-level system field and max_tokens.
4. Trim the history so the body stays under a fixed character or token budget.
5. Send both bodies to an httpx MockTransport and print the fields the fake server received.

### 12.3 Production-ready approach

A production-ready approach builds bodies through the SDK or a validated internal client. It trims history to a budget and never sends unsupported parameters.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a missing required field and a field name from the wrong provider. Another is a parameter the chosen model does not support. All of them come back as 400 Bad Request.

### 13.2 Debugging techniques

Read the error message first because most APIs name the bad field. Then print the exact JSON sent and compare it field by field with the provider's API reference.

### 13.3 Monitoring

Track 400 errors and average input tokens per call. A sudden rise in either usually means a body construction bug or runaway history.

### 13.4 Logging

Log body size and token counts for every call. Log the full body only for failed requests and with personal data masked.

### 13.5 Security

Bodies often contain user messages with personal data. Do not log them in plain text. Send only the context the model needs.

### 13.6 Cost optimization

Every token in the body is billed as input. Trim old turns and drop unused fields. Reuse a stable system prompt prefix so provider prompt caching can apply.

---

## 14. Summary

### 14.1 Key takeaways

- The request body is the JSON content of an API call.
- It holds the model name and the messages and the generation settings.
- Field names and structure differ between providers and API versions.

### 14.2 Important points to remember

- Include every required field the provider documents.
- Keep the body lean because its size drives token cost.
- Validate hand-built bodies before sending.
- The next lesson covers the response body. It is the structured content returned by the server.

### 14.3 Quick revision

The request body is the JSON content of an LLM API call. It holds the model and the messages and settings such as temperature and an output token limit. Field names differ by provider so check the API reference and validate before sending. The next lesson covers the response body.

