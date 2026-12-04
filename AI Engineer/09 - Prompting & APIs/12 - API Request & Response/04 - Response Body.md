# Response Body

*AI Engineer › Prompting & APIs › API Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/response-body

The previous lesson covered the request body you send to the API. This lesson covers its counterpart. The response body is the JSON the server sends back. It carries the model's reply along with metadata such as token usage and the reason generation stopped.

![A model finishing generating a response structured into a JSON response body resulting in the application parsing the body to extract the generated text](../images/response-body/1785910582072-862552134.png)

*This is exactly what a response body carries: the model's generated content structured as JSON ready for the application to parse and use.*

---

## 1. Introduction

### 1.1 What is it?

The response body is the JSON object an LLM API returns after a request. It holds the generated message and a stop or finish reason. It also holds a usage object with token counts plus ids such as the response id and the exact model version that answered.

### 1.2 Why does it exist?

An application needs more than the text. It needs to know whether the reply is complete or was cut off. It needs to know whether the model wants to call a tool and how many tokens the call cost. Putting all of this in one structured JSON object makes it easy to parse in code.

### 1.3 Why should you learn it?

Every LLM feature you build reads a response body. Silent bugs such as showing a truncated answer or missing a tool call or under-counting cost all come from reading the body carelessly. Each provider also nests the text differently so you must know where to look.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A completed order confirmation includes not just the item you asked for but also useful details like order number and estimated arrival. A response body provides that same combination of the actual requested content plus useful supporting metadata.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Chennai edtech team read only choices[0].message.content from every response. Their monthly bill surprised them because they never stored the usage field. Some answers also stopped mid-sentence. finish_reason was length and nobody checked it. Reading the full response body fixed both problems.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The request body from the previous lesson is what you send. The response body is what comes back. Together they complete one request and response cycle.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Response body | The JSON object an API sends back after a request |
| choices or content | Where the reply lives. OpenAI Chat Completions uses a choices list. Anthropic uses a content list of blocks |
| Finish or stop reason | Why generation stopped. Examples are stop or end_turn for a normal finish and length or max_tokens when the limit was hit and tool_calls or tool_use when the model wants a tool |
| Usage | Token counts for the call. OpenAI reports prompt_tokens and completion_tokens. Anthropic reports input_tokens and output_tokens |
| id and model | The unique response id and the exact model version that produced the reply |

### 3.2 Fundamental principles

The request body is what you send to the model. The response body is what comes back. It is also JSON and it has a documented schema of its own. A successful call returns the reply. A failed call returns an error object instead.

![The request body being what you send to the model compared with the response body being what the model sends back to you](../images/response-body/1785910583972-54905845.png)

*This comparison shows exactly the complementary relationship between these two structures together forming the full request-response cycle.*

### 3.3 Important components

- The reply. In Chat Completions it is choices[0].message.content. In Anthropic's Messages API it is the text blocks in content. Content can be empty when the model returns tool calls instead.
- The usage object with input and output token counts. Reasoning models also report reasoning tokens that are billed as output.
- The finish or stop reason that tells you whether the reply is complete.
- Metadata such as id and model and created that help with logging and support.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model completes generating a response.
> - The response gets structured as a JSON object.
> - The object includes generated text and metadata.
> - The application parses the body to extract what it needs.

### 4.2 Internal processing

The server collects the generated tokens and decodes them to text. It wraps them in a JSON object with the stop reason and usage counts and sends it back with Content-Type: application/json. The SDK then turns that JSON into a typed Python object. With raw HTTP you call response.json() and read the fields yourself.

![Model completing a response response structured as a JSON object with generated text and metadata application parsing the body to extract what it needs](../images/response-body/1785910585549-835512641.png)

*This flow is exactly the practical process behind receiving and using a model's generated content in a real application.*

### 4.3 Data flow

Your code reads three things from every response. It reads the reply text or tool calls and then the finish reason. It also reads the usage counts. Logs also store the response id and model name.

![Common fields in an LLM API response body including the generated text or message token usage and a finish reason explaining why generation stopped](../images/response-body/1785910587191-365575376.png)

*Recognizing these common fields is exactly what a developer needs to correctly extract everything useful from a real API response.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The model finishes generating and the API wraps the result in a JSON body. One shared parser in your app pulls out the text and the stop reason and the usage. The text goes to the user. Usage goes to cost tracking and the stop reason decides whether to retry or call a tool.

![A model completing a generation request response structured into a JSON body with standard fields application parsing the body to extract content and metadata application using it to power its feature](../images/response-body/1785910588843-480108255.png)

*This end-to-end view is exactly how the response body connects a model's completed generation back to the application that will actually use it.*

### 5.2 Component interaction

- The next lesson covers status codes. They tell you whether a request succeeded before you even parse the body.
- The request body from the previous lesson and this response body complete one request and response cycle.
- The output validation lesson in the Structured Outputs module checks the parsed reply before your app trusts it.

### 5.3 Scalability considerations

Parse every response through one shared and tested function. When a provider adds a field or you add a second provider only that function changes.

### 5.4 Where it fits in production

Production apps read responses through the SDK's typed objects. They store usage for cost dashboards and check the stop reason on every call.

---

## 6. Examples

### 6.1 Beginner example

Parse a sample Chat Completions response stored as a Python dictionary. The shape matches what the API returns.

```python
raw = {
    "id": "chatcmpl-abc123",
    "object": "chat.completion",
    "created": 1764480000,
    "model": "gpt-5-mini",
    "choices": [
        {
            "index": 0,
            "message": {"role": "assistant", "content": "New Delhi is the capital of India."},
            "finish_reason": "stop",
        }
    ],
    "usage": {"prompt_tokens": 14, "completion_tokens": 9, "total_tokens": 23},
}

choice = raw["choices"][0]
print("Text:", choice["message"]["content"])
print("Finish reason:", choice["finish_reason"])
print("Tokens:", raw["usage"]["prompt_tokens"], "in +", raw["usage"]["completion_tokens"], "out")
```

Output: Text: New Delhi is the capital of India. then Finish reason: stop then Tokens: 14 in + 9 out.

### 6.2 Intermediate example

The openai SDK turns raw JSON into a typed ChatCompletion object. This example builds that object offline with model_validate and checks for a cut-off reply.

```python
from openai.types.chat import ChatCompletion

raw = {
    "id": "chatcmpl-xyz789",
    "object": "chat.completion",
    "created": 1764480000,
    "model": "gpt-5-mini",
    "choices": [
        {
            "index": 0,
            "message": {"role": "assistant", "content": "GST stands for Goods and Services"},
            "finish_reason": "length",
        }
    ],
    "usage": {"prompt_tokens": 20, "completion_tokens": 8, "total_tokens": 28},
}

completion = ChatCompletion.model_validate(raw)
choice = completion.choices[0]
print(type(completion).__name__, completion.model)
print("Text:", choice.message.content)
if choice.finish_reason == "length":
    print("Warning: reply was cut off at the token limit")
print("Output tokens:", completion.usage.completion_tokens)
```

Output: ChatCompletion gpt-5-mini then Text: GST stands for Goods and Services then Warning: reply was cut off at the token limit then Output tokens: 8.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production app parses every response to get the reply and logs usage for cost dashboards. It checks the stop reason. A reply cut off by the length limit triggers a follow-up request or a higher limit. A tool call stop reason sends the request to the tool runner instead of the user.

---

## 7. Code Implementation

### 7.1 Complete implementation

This parser turns OpenAI and Anthropic responses into one common Reply object. It computes the cost from usage with example prices and raises a clear error when the shape is unexpected. Real prices differ by model so take them from your provider's pricing page.

```python
from dataclasses import dataclass

PRICE_PER_MILLION = {"input": 0.25, "output": 2.00}


@dataclass
class Reply:
    text: str
    stop: str
    input_tokens: int
    output_tokens: int

    @property
    def cost_usd(self):
        return (self.input_tokens * PRICE_PER_MILLION["input"] + self.output_tokens * PRICE_PER_MILLION["output"]) / 1_000_000


def from_openai(body):
    choice = body["choices"][0]
    usage = body.get("usage", {})
    return Reply(
        text=choice["message"].get("content") or "",
        stop=choice["finish_reason"],
        input_tokens=usage.get("prompt_tokens", 0),
        output_tokens=usage.get("completion_tokens", 0),
    )


def from_anthropic(body):
    text = "".join(block["text"] for block in body["content"] if block["type"] == "text")
    return Reply(
        text=text,
        stop=body["stop_reason"],
        input_tokens=body["usage"]["input_tokens"],
        output_tokens=body["usage"]["output_tokens"],
    )


def parse(provider, body):
    try:
        return from_openai(body) if provider == "openai" else from_anthropic(body)
    except (KeyError, IndexError, TypeError) as err:
        raise ValueError(f"Unexpected {provider} response shape: missing {err}") from err


openai_body = {
    "choices": [{"message": {"role": "assistant", "content": "Use UPI for small payments."}, "finish_reason": "stop"}],
    "usage": {"prompt_tokens": 120, "completion_tokens": 30, "total_tokens": 150},
}
anthropic_body = {
    "type": "message",
    "role": "assistant",
    "content": [{"type": "text", "text": "Use UPI for small payments."}],
    "stop_reason": "end_turn",
    "usage": {"input_tokens": 118, "output_tokens": 28},
}

for provider, body in [("openai", openai_body), ("anthropic", anthropic_body)]:
    r = parse(provider, body)
    print(f"{provider:<9} stop={r.stop:<8} tokens={r.input_tokens}+{r.output_tokens} cost=${r.cost_usd:.6f}")

try:
    parse("openai", {"error": {"message": "Rate limit reached"}})
except ValueError as err:
    print(err)
```

Output: openai stop=stop tokens=120+30 cost=$0.000090 then anthropic stop=end_turn tokens=118+28 cost=$0.000086. The last line is Unexpected openai response shape: missing 'choices'.

### 7.2 Code explanation

- from_openai reads choices[0].message and the finish_reason and the prompt_tokens and completion_tokens counts.
- from_anthropic joins the text blocks in content and reads stop_reason and input_tokens and output_tokens.
- content or an empty string guards against a null content field that appears when the model returns only tool calls.
- parse turns KeyError and IndexError into one clear ValueError so an error body never crashes the app silently.

### 7.3 Best coding practices

- Check the stop reason on every response and handle length and tool calls explicitly.
- Store usage from every response because it is the source of truth for cost.
- Never assume content is a non-empty string. It can be null or a list of blocks.
- Check the status code before parsing so you do not read an error body as a reply.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Provider SDKs such as openai and anthropic return typed objects. Their fields autocomplete in your editor and are validated by Pydantic.
- Pydantic from the Structured Outputs module validates the JSON your prompt asked the model to return inside the reply text.

### 8.2 Frameworks

LangChain and other frameworks covered later in this course convert each provider's response into a common message object. It has the text and the tool calls and usage metadata.

### 8.3 Tools

Postman and curl show the raw response body so you can see the real structure before writing a parser. jq helps pick fields out of a JSON response in the terminal.

### 8.4 When to use each

Use the SDK's typed objects in application code. Read the raw JSON when debugging or when calling an API that has no SDK.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Structured JSON makes it easy to pull out the reply and the metadata reliably.
- Usage and stop reason give information you cannot get from the text alone.

### 9.2 Drawbacks

- Parsing raw JSON by hand is more error-prone than using typed objects.
- Each provider nests the reply and names the usage fields differently.

### 9.3 Trade-offs

A structured response body takes a little learning per provider. In return you get reliable access to the reply and its cost and its completion state.

### 9.4 Common mistakes

- Reading only the text and ignoring usage and the finish reason.
- Showing a reply cut off by the length limit as if it were complete.
- Crashing on a null content when the model returned tool calls.
- Parsing an error body as if it were a successful reply.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice parses responses through typed SDK objects or one shared parser. It records usage and stop reason for every call.

### 10.2 Optimization techniques

Log usage from every response and feed it into the cost optimisation practices from the Prompt Optimization module.

### 10.3 Performance recommendations

Check the finish reason. A reply cut off at the length limit may need a follow-up request or a higher output token limit.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API returns a candidates list. The text sits in candidates[0].content.parts with a finishReason such as STOP or MAX_TOKENS. Token counts are in usageMetadata.

### 11.2 OpenAI

OpenAI's Chat Completions returns choices with message and finish_reason plus a usage object. The Responses API returns an output list and the SDK adds an output_text helper that joins the text.

### 11.3 Anthropic

Anthropic's Messages API returns a content list of blocks such as text and tool_use. It also returns a stop_reason such as end_turn or max_tokens or tool_use and a usage object with input_tokens and output_tokens.

### 11.4 LiteLLM

LiteLLM converts responses from many providers into the OpenAI Chat Completions shape. Apps can then use one parser for all of them.

### 11.5 Amazon

Amazon Bedrock's Converse API returns one common shape with output.message and stopReason and usage across models. InvokeModel returns each model provider's own format.

### 11.6 Microsoft

Azure OpenAI returns the same response shape as OpenAI. It adds content filter results that show whether any part of the prompt or reply was flagged.

### 11.7 Production architecture

A typical production setup parses every response in one shared client and maps it to an internal Reply type. It stores usage in a metrics system and alerts when the share of length-limited replies rises.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a response parser that supports two providers and computes cost and handles bad responses gracefully.

### 12.2 Step-by-step implementation

1. Save sample responses from OpenAI and Anthropic as JSON files.
2. Write one function per provider that returns a common Reply object.
3. Compute cost from usage using your provider's current prices.
4. Flag replies that stopped because of the length limit.
5. Test the parser with an error body and a response that has null content.

### 12.3 Production-ready approach

A production-ready approach uses typed SDK objects or one shared parser. It records usage and handles every stop reason and fails with a clear error on unexpected shapes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is code that assumes content is always a string. It then breaks when the model returns tool calls and content is null. Another is treating a length-limited reply as complete.

### 13.2 Debugging techniques

When parsing fails log the raw response body and compare it with the provider's API reference. Check the status code first. The body may be an error object rather than a reply.

### 13.3 Monitoring

Track parsing failures and the share of replies with each stop reason. A jump in length stops usually means the output limit is too low or prompts grew.

### 13.4 Logging

Log the response id and model and usage and stop reason for every call. Log the full body only when parsing fails and mask user data.

### 13.5 Security

Treat the reply text as untrusted input. Validate it before using it in SQL or shell commands or HTML. The output validation lesson in the Structured Outputs module covers this.

### 13.6 Cost optimization

The usage field is the most reliable source for cost per call. Sum it per feature and per user to find where tokens are going.

---

## 14. Summary

### 14.1 Key takeaways

- The response body is the JSON an LLM API returns. It holds the reply and the stop reason and token usage.
- Each provider nests the reply differently. Chat Completions uses choices and Anthropic uses content blocks.
- Parse responses through typed SDK objects or one shared parser.

### 14.2 Important points to remember

- Always store token usage for cost tracking.
- Check the finish reason to catch cut-off replies and tool calls.
- Content can be null when the model returns tool calls.
- The next lesson covers status codes. They tell you whether a request succeeded or failed.

### 14.3 Quick revision

The response body is the JSON an LLM API sends back. It holds the reply and a finish or stop reason and token usage. Read all three on every call and parse them through one shared function. The next lesson covers status codes.

