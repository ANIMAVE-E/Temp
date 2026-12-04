# JSON Output

*AI Engineer › RAG & Vector Search › Prompt Engineering for RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/json-output

The previous lesson covered structured output getting the model's answer in a predictable format. This lesson covers JSON output specifically one of the most widely used and well-supported structured formats in real applications.

![A model constrained to output valid JSON with a strict format enforced directly usable by a program](../images/json-output/1785845141019-565298119.png)

*This is exactly what JSON output does: it constrains the model to a strict machine-readable format.*

---

## 1. Introduction

### 1.1 What is it?

JSON output means getting a language model to produce its answer as valid JSON a widely used data format understood by nearly every programming language.

A JSON object is a set of key and value pairs inside curly braces. Keys are strings in double quotes. Values can be strings or numbers or true and false or null or lists in square brackets or other objects. Python reads JSON with json.loads which turns an object into a dict and a list into a list. Because the rules are strict a single missing quote or an extra comma makes the whole response unreadable which is why this lesson spends most of its time on validation.

### 1.2 Why does it exist?

JSON output exists because JSON is a universal well-supported standard for structured data making it an obvious choice for machine-readable model responses.

Your FastAPI backend already returns JSON. Your React frontend already reads JSON. Your logs and your database documents are often JSON too. If the model answers in JSON its answer drops straight into that stack without a custom parser.

### 1.3 Why should you learn it?

JSON output is the most common and practical way to implement structured output in real production RAG systems given its near-universal support across tools and languages.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Filling out an application using a standard digital form rather than a custom one-off paper format means any system built to read standard forms can process it correctly. JSON output gives a language model this same universally recognized format.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a structured output format that every part of their existing technology stack already knows how to parse without inventing a custom format. JSON output solves this by using the same widely supported standard already used everywhere else.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without using a standard format like JSON teams would need to build and maintain custom parsing logic instead of relying on the well-tested universal tools already available.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| JSON | A widely used human-readable data format for structured information |
| JSON mode | An API setting that makes the model produce syntactically valid JSON but does not check which keys it uses |
| JSON schema | A standard way to describe which keys and types and allowed values a JSON object must have |
| Schema mode | An API setting such as OpenAI Structured Outputs that makes the output match a supplied JSON schema |
| Schema validation | Checking that JSON output matches an expected structure before use |
| finish_reason | The field in an API response that says why generation stopped. A value of length means the output was cut off |

### 3.2 Fundamental principles

A model answer gets formatted as JSON producing structured fields like answer confidence and sources within a standard JSON object.

![A model answer being formatted as JSON producing answer confidence and sources fields](../images/json-output/1785793723298-35780731.png)

*This exact JSON shape is what makes the model's output immediately usable by any system that understands the JSON standard.*

### 3.3 Important components

- A JSON schema defining the exact fields and types expected in the output.
- A JSON generation method either through prompt instructions or native API support.
- A validation step confirming the output is actually valid well-formed JSON.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a JSON schema specifying the exact fields and types expected.
> - Instruct the model to produce output in this JSON format or use native JSON mode if available.
> - Generate the response.
> - Parse and validate the JSON output before using it in application code.

### 4.2 Internal processing

JSON output can be achieved in three ways. A prompt instruction simply asks for JSON and hopes the model complies. JSON mode makes the API return valid JSON syntax but the keys can still be wrong or missing. Schema mode makes the API return JSON that matches your schema. Schema mode is the strongest option and is the one to use when your provider supports it.

![JSON output methods including prompt instruction asking nicely for JSON and native JSON mode where API enforces valid JSON](../images/json-output/1785793724823-49155691.png)

*Native JSON mode is generally more reliable than prompt instructions alone since it enforces validity at the API level rather than relying purely on the model following instructions.*

### 4.3 Data flow

Raw model output gets parsed as JSON. If valid the parsed data gets used directly. If invalid the system retries or falls back to a default response. Two failure cases survive even native modes. If the response hits the max token limit the JSON is cut off halfway. If the model refuses for safety reasons the reply may contain a refusal instead of your object. Check for both before parsing.

![Raw model output being parsed as JSON using parsed data if valid and retrying or falling back if invalid](../images/json-output/1785793726354-694143975.png)

*This validation step is exactly what makes JSON output reliable enough for production use catching and handling any malformed responses.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The JSON format is understood by nearly every programming language making it an especially practical choice for structured output.

![The JSON format being understood by nearly every programming language](../images/json-output/1785793727871-802149706.png)

*This universal compatibility is exactly why JSON output has become the default choice for structured output in most production systems.*

### 5.2 Component interaction

- JSON output is the format used by the general structured output idea covered in the previous lesson. Native schema features send your Pydantic class to the API as a JSON schema.
- The sources list holds the document ids attached to each chunk during prompt construction so citations reach the frontend as a clean JSON array.
- The next lesson starts the Advanced RAG module with naive RAG. Every RAG variant you meet there still ends in an answer step where these JSON techniques apply.

### 5.3 Scalability considerations

Native modes scale reliably since they enforce validity at the API level rather than depending purely on prompt compliance. JSON also costs tokens. Every quote and brace and key name is generated on every response so short key names and no unused fields keep output cost down.

### 5.4 Where it fits in production

JSON output fits into essentially every production RAG system whose answers feed into other software given its near-universal parsing support.

---

## 6. Examples

### 6.1 Beginner example

Here is what json.loads does with five outputs that models really produce. Only the first one parses. The others show the classic failures of prompt only JSON.

```python
import json

samples = {
    "clean": '{"answer": "7 days", "sources": ["doc-3"]}',
    "code fence": '```json\n{"answer": "7 days", "sources": ["doc-3"]}\n```',
    "trailing comma": '{"answer": "7 days", "sources": ["doc-3"],}',
    "single quotes": "{'answer': '7 days', 'sources': ['doc-3']}",
    "cut off": '{"answer": "7 days", "sources": ["doc-',
}

for name, text in samples.items():
    try:
        data = json.loads(text)
        print(f"{name}: ok -> {data['answer']}")
    except json.JSONDecodeError as error:
        print(f"{name}: invalid -> {error.msg}")
```

```text
clean: ok -> 7 days
code fence: invalid -> Expecting value
trailing comma: invalid -> Expecting property name enclosed in double quotes
single quotes: invalid -> Expecting property name enclosed in double quotes
cut off: invalid -> Unterminated string starting at
```

Code fences and chatty text around the object are the most common problem with prompt only JSON. Trailing commas and single quotes come from the model imitating Python or JavaScript. Cut off output happens when max tokens is too small.

### 6.2 Intermediate example

A robust parser pulls out the object between the first opening brace and the last closing brace and then parses it and then validates it with Pydantic. When anything fails it builds a retry message that tells the model exactly what was wrong.

```python
import json
from typing import Literal

from pydantic import BaseModel, ValidationError


class RagAnswer(BaseModel):
    answer: str
    confidence: Literal["high", "medium", "low"]
    sources: list[str]


def extract_json_text(raw):
    start = raw.find("{")
    end = raw.rfind("}")
    if start == -1 or end < start:
        return None
    return raw[start:end + 1]


def parse_answer(raw):
    text = extract_json_text(raw)
    if text is None:
        return None, "no JSON object found"
    try:
        data = json.loads(text)
    except json.JSONDecodeError as error:
        return None, f"invalid JSON: {error.msg}"
    try:
        return RagAnswer.model_validate(data), None
    except ValidationError as error:
        problems = [f"{e['loc'][0]}: {e['msg']}" for e in error.errors()]
        return None, "; ".join(problems)


def retry_message(error_text):
    return f"Your last reply could not be used because of: {error_text}. Reply again with only the JSON object."


raw_outputs = [
    'Here you go:\n```json\n{"answer": "Phones can be returned within 7 days.", "confidence": "high", "sources": ["doc-3"]}\n```',
    '{"answer": "Phones can be returned within 7 days.", "confidence": "sure", "sources": "doc-3"}',
    '{"answer": "Phones can be returned within',
]

for raw in raw_outputs:
    parsed, error = parse_answer(raw)
    if parsed:
        print("OK", parsed.model_dump())
    else:
        print("RETRY", retry_message(error))
```

```text
OK {'answer': 'Phones can be returned within 7 days.', 'confidence': 'high', 'sources': ['doc-3']}
RETRY Your last reply could not be used because of: confidence: Input should be 'high', 'medium' or 'low'; sources: Input should be a valid list. Reply again with only the JSON object.
RETRY Your last reply could not be used because of: no JSON object found. Reply again with only the JSON object.
```

The first output had a code fence and a chatty first line but the extractor still found the object. The second was valid JSON with wrong values which only schema validation catches. The third was cut off so the parser asked for a retry.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A food delivery support bot returns JSON with an answer and a list of source ids and an escalate flag. The backend uses the provider schema mode and still validates every reply with the same Pydantic class. Replies that were cut off or refused or failed validation get one retry and then a fixed fallback message that hands the chat to a human agent.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the production version using the OpenAI Chat Completions API. The first call uses JSON mode. It checks finish_reason before parsing because a cut off reply is never valid JSON. The second call uses schema mode through the parse helper with the Pydantic class and checks for a refusal before reading the parsed object. This needs an API key so it is shown without output.

```python
import json
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel


class RagAnswer(BaseModel):
    answer: str
    confidence: Literal["high", "medium", "low"]
    sources: list[str]


client = OpenAI()
documents = '<doc id="doc-3">Electronics can be returned within 7 days of delivery.</doc>'
messages = [
    {"role": "system", "content": "Answer only from the documents. Reply in JSON with keys answer and confidence and sources."},
    {"role": "user", "content": f"{documents}\n\nQuestion: How long do I have to return a phone?"},
]

json_mode = client.chat.completions.create(
    model="gpt-4.1-mini",
    messages=messages,
    response_format={"type": "json_object"},
)
choice = json_mode.choices[0]
if choice.finish_reason == "length":
    raise RuntimeError("output was cut off so the JSON is incomplete")
data = json.loads(choice.message.content)
print(data)

schema_mode = client.chat.completions.parse(
    model="gpt-4.1-mini",
    messages=messages,
    response_format=RagAnswer,
)
message = schema_mode.choices[0].message
if message.refusal:
    print("model refused:", message.refusal)
else:
    print(message.parsed.sources)
```

### 7.2 Code explanation

- response_format with type json_object turns on JSON mode. OpenAI requires the word JSON to appear somewhere in the messages when you use it which is why the system message says reply in JSON.
- finish_reason equal to length means the model hit the token limit and the JSON is incomplete. Raise max tokens or shorten the answer rather than trying to repair it.
- chat.completions.parse with a Pydantic class uses schema mode. The SDK sends the class as a strict JSON schema and returns message.parsed as a RagAnswer object.
- message.refusal is set when the model declines for safety reasons. In that case parsed is empty so the code checks refusal first.
- The Responses API offers the same features through responses.parse with text_format as shown in the previous lesson.

### 7.3 Best coding practices

- Prefer schema mode over JSON mode and JSON mode over prompt instructions whenever the language model API supports it.
- Always validate parsed JSON against the expected schema before trusting its contents even in schema mode.
- Check finish_reason and refusals before parsing.
- Never use eval or ast.literal_eval to read model output. Use json.loads and a schema.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The json module in the Python standard library parses and writes JSON.
- Pydantic defines schemas as classes and validates parsed JSON with model_validate or raw JSON text with model_validate_json.
- The jsonschema package validates data against a JSON schema document when you are not using Pydantic.
- The OpenAI and Anthropic and Gemini SDKs all offer native JSON or schema modes.

### 8.2 Frameworks

LangChain chat models offer with_structured_output and LangChain also ships JsonOutputParser for prompt only JSON. LlamaIndex offers structured output through Pydantic programs. Both use the provider native modes when they are available.

### 8.3 Tools

Validate every response in code and track the failure rate as a metric. Evaluation tools such as promptfoo can assert that every output in a test set is valid JSON and matches a schema.

### 8.4 When to use each

Use JSON output as the default structured output format whenever the language model and downstream systems both support it well.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Universally supported across nearly every programming language and tool.
- Native JSON mode where available guarantees valid output reliably.

### 9.2 Drawbacks

- JSON mode guarantees valid syntax only. Keys can still be missing or misspelled unless you use schema mode.
- Without native support prompt-instructed JSON can occasionally produce invalid output such as code fences or trailing commas.
- JSON syntax adds some token overhead compared to a more minimal custom format.

### 9.3 Trade-offs

JSON output trades a small amount of token overhead for near-universal compatibility and reliable parsing across the technology stack.

### 9.4 Common mistakes

- Not validating JSON output before trusting its contents risking application errors on malformed responses.
- Relying only on prompt instructions for JSON formatting when native JSON mode is available and more reliable.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to use schema mode where available and to always validate the result against the same schema in application code.

### 10.2 Optimization techniques

Keep JSON schemas reasonably simple reducing the chance of malformed output even without native JSON mode support.

### 10.3 Performance recommendations

Implement a retry or fallback strategy for the rare case where generated JSON fails validation.

---

## 11. Real Company Usage

The points below come from public documentation that you can read yourself.

### 11.1 Google

The Gemini API can return JSON when you set the response mime type to application/json and can follow a response schema you provide in the generation config.

### 11.2 OpenAI

OpenAI introduced JSON mode in 2023 and Structured Outputs in 2024. Its documentation explains that JSON mode ensures valid JSON but not schema adherence while Structured Outputs with strict mode guarantees the schema. It also documents that JSON mode needs the word JSON in the context.

### 11.3 Anthropic

Anthropic documents several ways to get JSON from Claude including tool use with an input schema and structured outputs on newer models. Its guides also show prefilling the assistant reply with an opening brace as an older prompt only technique.

### 11.4 Ollama

Ollama lets you run open weight models locally and accepts a format parameter that can be json or a full JSON schema so local models can give structured replies too.

### 11.5 Amazon

Amazon Bedrock offers a Converse API where you can define a tool with a JSON input schema and force the model to call it which is a common way to get schema shaped JSON from Bedrock models.

### 11.6 Microsoft

Azure OpenAI supports JSON mode and Structured Outputs for supported model versions and documents the same limits as OpenAI.

### 11.7 Production architecture

A typical production RAG system uses native JSON mode as its default structured output format with robust validation before use.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a JSON output system and measure how reliably it produces valid well-formed JSON.

### 12.2 Step-by-step implementation

1. Define a JSON schema for a RAG answer with fields for answer confidence and sources.
2. Generate answers for a set of test questions using JSON output.
3. Parse and validate each response against the schema.
4. Measure the rate of valid versus invalid JSON output across the test set.

### 12.3 Production-ready approach

A production-ready approach uses native JSON mode where available with a robust fallback strategy for any remaining edge cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is trusting JSON output without validating it causing downstream application errors on malformed responses.

### 13.2 Debugging techniques

If JSON parsing fails inspect the raw model output to identify exactly what caused the invalid formatting.

### 13.3 Monitoring

Monitor JSON validity rate in production catching any drift toward increasingly malformed output.

### 13.4 Logging

Log both the raw and parsed JSON output making it easier to debug validation failures.

### 13.5 Security

Validate JSON output strictly against its schema before using any of its values in downstream logic. Never build SQL queries or shell commands by pasting JSON values into strings. Use parameterised queries and allow lists because a prompt injection in retrieved text can steer what the model puts into each field.

### 13.6 Cost optimization

Use native modes where available reducing the need for costly retries caused by malformed output. Keep key names short and drop fields the application never reads since every character of JSON is billed as output tokens.

---

## 14. Summary

### 14.1 Key takeaways

- JSON output produces answers in the widely supported universal JSON format.
- Native JSON mode where available is more reliable than prompt instructions alone.
- Always validate JSON output against an expected schema before trusting it.

### 14.2 Important points to remember

- Prefer schema mode then JSON mode then prompt instructions in that order.
- Check for cut off output and refusals and validate every reply.
- The next lesson starts the Advanced RAG module with naive RAG the basic retrieve then generate pipeline that every advanced pattern improves on.

### 14.3 Quick revision

JSON output produces model answers in the widely supported universal JSON format ideally using schema mode for reliability and always validated before use in application code. The next lesson covers naive RAG which starts the Advanced RAG module by revisiting the simplest retrieve then generate pipeline and its weaknesses.

