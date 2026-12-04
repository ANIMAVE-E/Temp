# Structured Output

*AI Engineer › RAG & Vector Search › Prompt Engineering for RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/structured-output

The previous lesson covered chain of thought prompting the model to reason step by step. This lesson covers structured output getting the model's final answer in a predictable machine-readable format.

![A model instructed to follow a specific format structuring its response accordingly easy for downstream code to parse](../images/structured-output/1785845139626-236004702.png)

*This is exactly what structured output does: it asks the model to respond in a predictable format that code can reliably parse.*

---

## 1. Introduction

### 1.1 What is it?

Structured output is a technique for getting a language model to produce its answer in a predictable well-defined format such as specific labeled fields.

There are two ways to get it. The first is prompting. You describe the format in the prompt and then parse and validate what comes back. The second is native structured output. You hand the API a schema and the provider restricts generation so the model can only produce output that fits the schema. This lesson shows both and explains when each is enough.

### 1.2 Why does it exist?

Structured output exists because application code needs predictable parseable answers not free-form text that varies unpredictably in structure.

A RAG answer rarely goes straight to a chat window in a real product. A support ticket system wants the answer plus a confidence level to decide whether to auto reply. A compliance dashboard wants the list of source ids to show reviewers. A frontend wants the citations separate from the text so it can render them as links. All of these need fields that code can read without guessing.

### 1.3 Why should you learn it?

Structured output is essential for reliably integrating a RAG system's answers into real application code dashboards or downstream automated processes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Filling out a standardized form with clearly labeled fields is far easier to process automatically than reading a free-form paragraph and guessing which parts mean what. Structured output asks a language model to fill out this same kind of clear form.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Application code needs to reliably extract an answer a confidence level and a list of sources from a model's response but free-form text makes this unpredictable and fragile. Structured output solves this by defining exact fields the model must fill in.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without structured output integrating a language model's answers into real software reliably would require fragile error-prone text parsing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Structured output | Getting a model to produce its answer in a predictable well-defined format |
| Schema | A definition of the exact fields and types an output should contain |
| Parsing | Extracting specific fields from a model's output for use in application code |
| Validation | Checking that parsed fields have the right types and allowed values and rejecting output that does not |
| Constrained decoding | A generation method where the provider only allows tokens that keep the output valid for the schema |
| Pydantic model | A Python class that defines a schema with type hints and validates data against it |

### 3.2 Fundamental principles

A free-form answer gets enforced against an output schema producing structured fields such as answer confidence and sources. With prompting alone the schema is only a request and the model can drift. With constrained decoding the provider masks out any next token that would break the schema so the shape is guaranteed. The content inside each field can still be wrong so grounding and evaluation still matter.

![A free-form answer having an output schema enforced producing structured fields including answer confidence and sources](../images/structured-output/1785793642970-204978175.png)

*This schema enforcement is exactly what turns an unpredictable text response into something application code can reliably work with.*

### 3.3 Important components

- A defined schema specifying exactly which fields the output should contain.
- An instruction directing the model to follow this schema precisely.
- A parsing step extracting the structured fields from the model's response.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a clear schema specifying the exact fields the output should contain.
> - Instruct the model explicitly to produce output matching this schema.
> - Generate the answer using this instruction.
> - Parse the response to extract each defined field for use in application code.

### 4.2 Internal processing

Free-form text is hard for code to parse reliably. Structured output is easy for code to parse reliably.

![Output format including free-form text hard for code to parse and structured output easy for code to parse](../images/structured-output/1785793644372-747815339.png)

*This ease-of-parsing difference is exactly why structured output matters so much for reliable software integration.*

### 4.3 Data flow

A structured answer lets application code process its fields directly. For example the code can auto send answers with high confidence and at least one source and route everything else to a human agent. The routing rule is two lines of code because the fields are already separated.

![A structured answer letting application code process fields directly producing reliable predictable integration](../images/structured-output/1785793645802-370825271.png)

*This reliable integration is exactly the practical payoff that makes structured output worth the added prompt design effort.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A defined schema might specify a string field for answer a number field for confidence and a list field for sources each with a clear expected type.

![A defined schema with field answer as string field confidence as number and field sources as list](../images/structured-output/1785793647404-830914522.png)

*This precise field definition is exactly what removes ambiguity about how the model's output should be structured and interpreted.*

### 5.2 Component interaction

- Structured output often extracts a clean final result from the reasoning produced by chain of thought covered in the previous lesson. With native schemas you can include a reasoning field before the answer field so the model still thinks first.
- The sources field carries the document ids that your prompt construction attached to each retrieved chunk so citations stay machine readable.
- JSON output covered in the next lesson goes deeper into JSON which is the format almost every native structured output feature uses under the hood.

### 5.3 Scalability considerations

Structured output adds a small amount of instruction overhead but pays off through significantly more reliable parsing at scale. With native schemas the first request using a new schema can take longer while the provider prepares it and later requests with the same schema are fast. Keep a small fixed set of schemas rather than building a new one per request.

### 5.4 Where it fits in production

Structured output fits into essentially every production RAG system whose answers need to be processed programmatically rather than just displayed as free text.

---

## 6. Examples

### 6.1 Beginner example

Start with the prompt only approach. Describe a three field text format and parse it line by line.

```python
FORMAT_INSTRUCTION = """Respond using exactly this format and nothing else:
Answer: <one or two sentences>
Confidence: <high or medium or low>
Sources: <source ids separated by commas>"""


def parse_fields(response_text):
    result = {}
    for line in response_text.strip().splitlines():
        key, sep, value = line.partition(":")
        if sep:
            result[key.strip().lower()] = value.strip()
    return result


model_response = """Answer: The return window for electronics is 7 days from delivery.
Confidence: high
Sources: doc-3, doc-7"""

print(parse_fields(model_response))
```

```text
{'answer': 'The return window for electronics is 7 days from delivery.', 'confidence': 'high', 'sources': 'doc-3, doc-7'}
```

This works when the model follows the format exactly. Notice that sources is still one string and nothing checks that confidence is one of the three allowed values. The next example fixes both.

### 6.2 Intermediate example

Pydantic turns the format into a real schema with types and allowed values. The parser splits sources into a list and normalises the confidence word. Validation then rejects any output that drifted from the format so bad data never reaches your application.

```python
from typing import Literal

from pydantic import BaseModel, Field, ValidationError


class RagAnswer(BaseModel):
    answer: str = Field(description="Short answer based only on the documents")
    confidence: Literal["high", "medium", "low"]
    sources: list[str] = Field(description="Ids of the documents used")


def parse_fields(response_text):
    fields = {}
    for line in response_text.strip().splitlines():
        key, sep, value = line.partition(":")
        if sep and key.strip().lower() in {"answer", "confidence", "sources"}:
            fields[key.strip().lower()] = value.strip()
    if "sources" in fields:
        fields["sources"] = [s.strip() for s in fields["sources"].split(",") if s.strip()]
    if "confidence" in fields:
        fields["confidence"] = fields["confidence"].lower()
    return fields


def to_rag_answer(response_text):
    try:
        return RagAnswer(**parse_fields(response_text)), None
    except ValidationError as error:
        return None, error


good = """Answer: The return window for electronics is 7 days from delivery.
Confidence: High
Sources: doc-3, doc-7"""

drifted = """Sure! Here is the answer.
Answer: The return window is 7 days.
Confidence: very sure"""

for name, text in [("good", good), ("drifted", drifted)]:
    parsed, error = to_rag_answer(text)
    if parsed:
        print(name, "->", parsed.model_dump())
    else:
        print(name, "-> failed on", [e["loc"][0] for e in error.errors()])
```

```text
good -> {'answer': 'The return window for electronics is 7 days from delivery.', 'confidence': 'high', 'sources': ['doc-3', 'doc-7']}
drifted -> failed on ['confidence', 'sources']
```

The drifted response added a chatty first line and used a confidence word that is not allowed and forgot the sources line. Validation caught all of it. In production you would retry the request once or fall back to a safe default answer.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support desk for an Indian telecom company uses a native schema with answer and confidence and sources and a needs_human flag. Replies with high confidence and sources go out automatically. Everything else lands in an agent queue with the suggested answer and the source documents already filled in so the agent only has to check and send.

---

## 7. Code Implementation

### 7.1 Complete implementation

Native structured output is the production approach. The same Pydantic class is passed to the OpenAI SDK which converts it to a JSON schema and asks the API to enforce it. The SDK then parses the reply back into a RagAnswer object. This needs an API key so it is shown without output.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel


class RagAnswer(BaseModel):
    answer: str
    confidence: Literal["high", "medium", "low"]
    sources: list[str]


documents = "<doc id=\"doc-3\">Electronics can be returned within 7 days of delivery.</doc>"

client = OpenAI()
response = client.responses.parse(
    model="gpt-5-mini",
    instructions="Answer only from the documents. Put the ids of the documents you used in sources.",
    input=f"{documents}\n\nQuestion: How long do I have to return a phone?",
    text_format=RagAnswer,
)
result = response.output_parsed
print(result.answer, result.confidence, result.sources)
```

You can print the schema the SDK derives from the class. This is what the provider receives.

```python
from typing import Literal

from pydantic import BaseModel


class RagAnswer(BaseModel):
    answer: str
    confidence: Literal["high", "medium", "low"]
    sources: list[str]


schema = RagAnswer.model_json_schema()
print(schema["required"])
print(schema["properties"]["confidence"])
print(schema["properties"]["sources"])
```

```text
['answer', 'confidence', 'sources']
{'enum': ['high', 'medium', 'low'], 'title': 'Confidence', 'type': 'string'}
{'items': {'type': 'string'}, 'title': 'Sources', 'type': 'array'}
```

### 7.2 Code explanation

- The Pydantic class is the single source of truth. The same class documents the format and validates it and is sent to the API as a schema.
- Literal["high","medium","low"] becomes an enum in the schema so the model cannot invent a fourth confidence level.
- responses.parse with text_format asks for strict schema enforcement and returns the parsed object in output_parsed so you never call a JSON parser yourself.
- The Anthropic SDK offers the same pattern with messages.parse and an output_format argument. LangChain chat models offer with_structured_output which takes a Pydantic class.

### 7.3 Best coding practices

- Prefer native structured output when your provider and model support it. Fall back to prompting plus validation only for models that do not.
- Always validate with a schema even when the provider enforces it because the model can still return a refusal or be cut off by max tokens.
- Keep the schema as simple as possible while still capturing everything the application actually needs.
- Give every field a clear name and a short description because the model reads them as instructions.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic is the standard way in Python to define and validate structured output schemas and the OpenAI and Anthropic SDKs accept Pydantic classes directly.
- LangChain chat models expose with_structured_output which accepts a Pydantic class or a JSON schema.
- Instructor is a popular library that adds Pydantic based structured output with automatic retries on top of many providers.
- Outlines and similar libraries do constrained decoding for open weight models that you host yourself.

### 8.2 Frameworks

Most major LLM APIs now offer native structured output. OpenAI calls it Structured Outputs and supports it through a strict JSON schema. Gemini accepts a response schema in its generation config. Anthropic offers structured outputs on its newer Claude models. Inference servers such as vLLM support guided decoding with a JSON schema for open weight models.

### 8.3 Tools

Use your schema library to validate every response in tests and in production. Track the share of responses that fail validation as a metric. Evaluation tools such as promptfoo can assert that outputs match a JSON schema across a whole test set.

### 8.4 When to use each

Use structured output whenever a RAG system's answers need to be processed programmatically rather than just displayed as free text.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables reliable predictable integration with application code.
- Reduces the fragility that comes with parsing unpredictable free-form text.

### 9.2 Drawbacks

- A model can occasionally deviate slightly from the requested schema requiring robust parsing.
- Overly rigid schemas can sometimes constrain the model's ability to express nuanced answers.

### 9.3 Trade-offs

Structured output trades some answer expressiveness for significantly more reliable programmatic integration.

### 9.4 Common mistakes

- Not handling cases where the model's output slightly deviates from the exact expected format.
- Defining an overly complex schema that the model struggles to follow consistently.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to use native structured output where available rather than relying purely on prompt instructions and to keep schema validation in the application as a second safety net.

### 10.2 Optimization techniques

Keep schemas simple and well-tested reducing the chance of the model deviating from the expected format.

### 10.3 Performance recommendations

Build parsing logic that handles minor formatting deviations and retries once with the validation error included in the prompt before giving up. A single retry fixes most prompt only failures.

---

## 11. Real Company Usage

The points below come from public documentation that you can read yourself.

### 11.1 Google

The Gemini API supports a response schema and a JSON response mime type so the model returns data that matches the schema you provide.

### 11.2 OpenAI

OpenAI introduced Structured Outputs in 2024. With strict schema enforcement the model output is guaranteed to match the supplied JSON schema. The Python SDK accepts Pydantic classes and returns parsed objects.

### 11.3 Anthropic

Anthropic supports structured outputs on its newer Claude models and its Python SDK offers messages.parse with a Pydantic output format. Before that the common approach with Claude was to define a tool with an input schema and force the model to call it which is still a valid pattern.

### 11.4 vLLM

The open source vLLM inference server supports guided decoding with JSON schemas and regular expressions so self hosted open weight models can also give schema valid output.

### 11.5 Instructor

Instructor is an open source Python library built around Pydantic. It patches provider clients so you pass a response model and get a validated object back with automatic retries when validation fails.

### 11.6 Microsoft

Azure OpenAI supports the same Structured Outputs feature for supported model versions. Microsoft Semantic Kernel can map responses to typed classes using it.

### 11.7 Production architecture

A typical production RAG system uses structured output whenever answers feed into downstream application logic dashboards or automated workflows.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a structured output system and test how reliably the model follows the defined schema.

### 12.2 Step-by-step implementation

1. Define a schema with fields for answer confidence and sources.
2. Write an instruction directing the model to follow this schema precisely.
3. Generate answers for a set of test questions and parse the structured output.
4. Measure how often the model's output successfully matches the expected schema.

### 12.3 Production-ready approach

A production-ready approach uses native structured output support where available and includes robust graceful parsing for any edge cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is writing brittle parsing logic that breaks entirely when the model's output slightly deviates from the exact expected format.

### 13.2 Debugging techniques

If parsing fails unexpectedly inspect the raw model output to see exactly how it deviated from the defined schema.

### 13.3 Monitoring

Monitor parsing success rate in production catching cases where the model increasingly deviates from the expected schema.

### 13.4 Logging

Log both the raw model output and the parsed result making it easier to debug format-related issues.

### 13.5 Security

Validate parsed structured output before using it in downstream logic. A schema only checks shape and not truth. If a field drives an action such as issuing a refund or updating a record check the value against your own business rules and permissions first.

### 13.6 Cost optimization

A well-defined simple schema reduces the chance of needing costly retries due to malformed output.

---

## 14. Summary

### 14.1 Key takeaways

- Structured output gets a model to produce its answer in a predictable well-defined format.
- It enables reliable integration with application code unlike unpredictable free-form text.
- Robust parsing logic should handle occasional minor deviations gracefully.

### 14.2 Important points to remember

- Use native structured output support where the language model API provides it.
- Keep schemas simple and validate every response with Pydantic or a similar library.
- The next lesson covers JSON output the format that almost every structured output feature uses.

### 14.3 Quick revision

Structured output gets a model to produce its answer in a predictable well-defined format enabling reliable integration with application code instead of fragile free-text parsing. Prompting plus validation works with any model while native schemas with constrained decoding guarantee the shape. The next lesson covers JSON output exploring JSON mode and parsing and the common ways JSON responses go wrong.

