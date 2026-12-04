# JSON Generation

*AI Engineer › Prompting & APIs › Structured Outputs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/json-generation

The previous lesson on multi-agent prompting closed the Advanced Prompting Techniques module. This lesson starts a new module Structured Outputs which covers getting a model to answer in formats that code can read directly rather than free form text. It begins with JSON generation which is the most common structured output format in AI applications.

![A free-form text response requested as structured JSON instead resulting in a response parseable directly by an application](../images/json-generation/1785880891170-874195553.png)

*This is exactly what JSON generation does: turning a free-form response into structured JSON that an application can parse directly.*

---

## 1. Introduction

### 1.1 What is it?

JSON generation means getting a model to reply with a valid JSON object (or array) that has the exact keys and value types your code expects. JSON (JavaScript Object Notation) is a text format made of objects in curly braces with "key": value pairs and arrays in square brackets. Strings use double quotes and the only literal values are true and false and null. There are three levels of control. You can ask for JSON in the prompt alone. You can turn on a provider's JSON mode which guarantees syntactically valid JSON. Or you can use schema enforced structured outputs which also guarantee the keys and types (covered in the schema-based outputs lesson).

### 1.2 Why does it exist?

Applications need to use model output in code: save it to a database or show it in a form or pass it to another API. Free text like "The mug is Rs 299 and it is in stock" would need fragile string matching. A JSON reply such as {"product": "Blue Mug", "price_inr": 299, "in_stock": true} turns into a Python dictionary with one call to json.loads and every language has a JSON parser built in.

### 1.3 Why should you learn it?

JSON generation is one of the most practically important techniques in this category since nearly every real application integrating a language model needs its output in a reliable structured format at some point.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A filled-out form with clearly labeled fields is far easier for someone else to process than a free-form paragraph describing the same information. JSON generation gets a model to produce that same kind of clearly labeled structured output.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's invoice extraction tool asked the model to "list the vendor and amount and due date". Replies came back in many shapes: sentences or bullet lists or tables. The parser broke every few hundred invoices. Switching to a JSON reply with fixed keys and checking every reply in code before saving it made failures rare and easy to catch and retry.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The output format lesson in the first module introduced the idea of telling the model how to shape its answer. JSON generation is the most common concrete use of that idea when the reader of the answer is a program rather than a person.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| JSON | A text format for data made of objects (key and value pairs in curly braces) and arrays (lists in square brackets) |
| Key (field) | A named piece of data within a JSON object like "name" or "price" |
| Valid JSON | Text that a JSON parser accepts: double quoted keys and strings and no trailing commas and lowercase true and false and null |
| JSON mode | A provider setting that guarantees the reply is valid JSON but not that it has your keys |
| Structured outputs | A provider setting that forces the reply to match a JSON schema you supply |
| Validation | Checking in code that the parsed data has the required keys and value types |

### 3.2 Fundamental principles

Free form text is readable by humans but hard to parse reliably. JSON output is structured and predictable and easy for code to parse. Two ideas follow. First a model generates JSON one token at a time just like any text so a prompt only instruction is a strong hint and not a guarantee. Second parsing and validation are separate steps: json.loads tells you the text is valid JSON while validation tells you it has the data you need.

![Free-form text being readable by humans but hard to parse reliably compared with JSON output being structured predictable and easy for code to parse](../images/json-generation/1785880893449-694935397.png)

*This comparison shows exactly why JSON generation matters whenever a model's output needs to be consumed programmatically rather than just read.*

### 3.3 Important components

- Explicitly named keys with their types telling the model exactly what data to include.
- A clear instruction to reply with only JSON plus one small example object.
- A parser that tolerates small wrappers such as code fences around the object.
- Validation that checks required keys and types and a retry or fallback when it fails.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the exact fields needed.
> - Instruct the model to respond in JSON with those fields.
> - The model generates a JSON object.
> - The application parses the JSON directly.

### 4.2 Internal processing

Without any provider feature the model simply predicts JSON looking tokens because the prompt and the example make that the likely continuation. This usually works but models sometimes add a sentence before the object or wrap it in ```json fences or use Python style single quotes and True. JSON mode and structured outputs work differently. The serving system restricts which tokens the model is allowed to pick at each step (constrained decoding) so an invalid character can never be generated. That is why provider features are more reliable than instructions alone.

![Defining the exact fields needed instructing the model to respond in JSON model generating a JSON object application parsing the JSON directly](../images/json-generation/1785880895582-995148488.png)

*This flow is exactly the practical process behind getting a model's output into a form an application can use immediately.*

### 4.3 Data flow

JSON generation helps most for data extraction tasks and for feeding results into another system or API and for any response needing reliable automated parsing. The data flows from the prompt to the raw reply text to the extracted JSON text to a parsed dictionary to a validated record that your application can save or use.

![Where JSON generation helps most including data extraction tasks feeding results into another system or API and any response needing reliable automated parsing](../images/json-generation/1785880897215-123543777.png)

*Recognizing these situations is exactly what tells you when requesting JSON output is worth the extra structure.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing machine-readable output requests a JSON object with named fields in the prompt. The model generates JSON matching that request and the application parses and uses the JSON directly.

![An application needing machine-readable output prompt requesting a JSON object with named fields model generating JSON matching the request application parsing and using the JSON directly](../images/json-generation/1785880898967-446658441.png)

*This end-to-end view is exactly how JSON generation fits into a real application pipeline needing structured usable data.*

### 5.2 Component interaction

- The next lesson covers XML generation a different structured format for certain use cases.
- This connects directly to output format covered in an earlier module as the specific widely-used implementation of that broader idea.
- It also connects to schema-based outputs and Pydantic models covered later in this module for stricter validated JSON structure.

### 5.3 Scalability considerations

JSON output scales well across many requests since the same parsing and validation code handles every reply. At high volume even a 1 percent failure rate means many broken records a day so log failures and retry them rather than silently dropping them.

### 5.4 Where it fits in production

Production systems integrating a language model with other services almost always rely on JSON output for smooth reliable data exchange.

---

## 6. Examples

### 6.1 Beginner example

Extract a product's name and price from a sentence. The prompt lists the keys with their types and shows one example object.

```text
Prompt:
Extract product details from the text. Respond with only a JSON object.
Use exactly these keys: "product" (string), "price_inr" (number).
Text: The Blue Mug costs Rs 299.

Reply:
{"product": "Blue Mug", "price_inr": 299}
```

### 6.2 Intermediate example

Extract an order with nested data: a customer name and a list of items where each item has a name and a quantity and a price. Show the nested shape in the example so the model knows that items is an array of objects.

```json
{
  "customer": "Priya Sharma",
  "items": [
    {"name": "Basmati Rice 5 kg", "quantity": 1, "price_inr": 640},
    {"name": "Toor Dal 1 kg", "quantity": 2, "price_inr": 165}
  ],
  "payment_method": "UPI"
}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An invoice processing system asks for JSON with keys for vendor name and GSTIN and total amount and due date. Each reply is parsed and validated and only valid records go into the accounting system. Invalid replies are retried once with the error message and then sent to a person for manual entry.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below builds a JSON prompt and then runs four realistic model replies through a tolerant parser and a validator. The replies are simulated so the file runs without an API key and they show the failure cases you will actually meet.

```python
import json

FIELDS = {"product": str, "price_inr": (int, float), "in_stock": bool}


def build_json_prompt(text: str) -> str:
    return (
        "Extract product details from the text below.\n"
        "Respond with only a JSON object. No explanation and no code fences.\n"
        'Use exactly these keys: "product" (string), "price_inr" (number), "in_stock" (true or false).\n'
        'Example: {"product": "Steel Bottle", "price_inr": 349, "in_stock": true}\n\n'
        f"Text: {text}"
    )


def extract_json_text(response_text: str) -> str:
    start = response_text.find("{")
    end = response_text.rfind("}")
    if start == -1 or end == -1:
        raise ValueError("no JSON object found")
    return response_text[start:end + 1]


def parse_product(response_text: str) -> dict:
    data = json.loads(extract_json_text(response_text))
    for key, expected_type in FIELDS.items():
        if key not in data:
            raise ValueError(f"missing key {key!r}")
        if not isinstance(data[key], expected_type):
            raise ValueError(f"{key!r} has wrong type {type(data[key]).__name__}")
    return data


if __name__ == "__main__":
    print(build_json_prompt("The Blue Mug costs Rs 299 and is available right now."))
    print()
    responses = {
        "clean": '{"product": "Blue Mug", "price_inr": 299, "in_stock": true}',
        "fenced": 'Here is the JSON:\n```json\n{"product": "Blue Mug", "price_inr": 299, "in_stock": true}\n```',
        "single quotes": "{'product': 'Blue Mug', 'price_inr': 299, 'in_stock': True}",
        "price as text": '{"product": "Blue Mug", "price_inr": "Rs 299", "in_stock": true}',
    }
    for name, text in responses.items():
        try:
            print(f"{name}: OK {parse_product(text)}")
        except (json.JSONDecodeError, ValueError) as error:
            print(f"{name}: FAILED {error}")
```

Expected output:

```text
Extract product details from the text below.
Respond with only a JSON object. No explanation and no code fences.
Use exactly these keys: "product" (string), "price_inr" (number), "in_stock" (true or false).
Example: {"product": "Steel Bottle", "price_inr": 349, "in_stock": true}

Text: The Blue Mug costs Rs 299 and is available right now.

clean: OK {'product': 'Blue Mug', 'price_inr': 299, 'in_stock': True}
fenced: OK {'product': 'Blue Mug', 'price_inr': 299, 'in_stock': True}
single quotes: FAILED Expecting property name enclosed in double quotes: line 1 column 2 (char 1)
price as text: FAILED 'price_inr' has wrong type str
```

With a real model add the function below to the same file. It turns on OpenAI's JSON mode through the text format option of the Responses API so the reply is always valid JSON. JSON mode does not check your keys so parse_product still runs and on failure the function retries once with the error message. OpenAI requires the word JSON to appear in the prompt when JSON mode is on and our prompt already contains it.

```python
import json

from openai import OpenAI

client = OpenAI()


def extract_product(text: str, max_attempts: int = 2) -> dict:
    prompt = build_json_prompt(text)
    for attempt in range(max_attempts):
        response = client.responses.create(
            model="gpt-5-mini",
            input=prompt,
            text={"format": {"type": "json_object"}},
        )
        try:
            return parse_product(response.output_text)
        except (json.JSONDecodeError, ValueError) as error:
            prompt = f"{build_json_prompt(text)}\n\nYour last reply was invalid: {error}. Return corrected JSON only."
    raise ValueError("model did not return valid JSON")
```

### 7.2 Code explanation

- build_json_prompt lists every key with its type and gives one example object which is the most reliable prompt only technique.
- extract_json_text keeps only the text from the first { to the last } so a leading sentence or code fences do not break parsing.
- parse_product parses with json.loads and then checks every required key and its type. Parsing alone would accept a price written as "Rs 299".
- The four simulated replies show a clean reply and a fenced reply that is rescued and two replies that must be rejected.
- extract_product calls a real model with JSON mode and retries once with the error message before giving up.

### 7.3 Best coding practices

- Always wrap JSON parsing in error handling since a model can still produce invalid or incomplete JSON.
- Validate keys and types after parsing and never trust a parsed object just because json.loads succeeded.
- Use provider native structured outputs (covered in the schema-based outputs lesson of this module and the OpenAI structured outputs lesson later in this category) when strict compliance matters.
- Retry with the error message once or twice and then fall back to a safe path such as manual review.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's built in json module for parsing and the jsonschema package for checking data against a JSON schema.
- Pydantic covered later in this module for defining the expected structure as a Python class and validating it in one step.

### 8.2 Frameworks

LangChain covered later in this category offers with_structured_output which asks a chat model for output matching a schema and returns parsed data. It also keeps JsonOutputParser in langchain_core for prompt only JSON.

### 8.3 Tools

For self hosted models the serving engine does the enforcement. Ollama accepts a format option ("json" or a JSON schema) and vLLM and llama.cpp support constrained decoding with a JSON schema or a grammar.

### 8.4 When to use each

Use a prompt with keys and an example for quick prototypes and simple extraction. Use JSON mode when you need valid JSON every time. Use schema enforced structured outputs (or Pydantic with a provider that supports it) when the exact keys and types are critical. Always keep your own validation in code whichever you choose.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- JSON output is directly usable by nearly any application without additional parsing complexity.
- JSON is a widely supported well-understood format across virtually every programming language and system.

### 9.2 Drawbacks

- Without enforcement a model can produce invalid JSON especially for long or deeply nested structures or when the reply is cut off by the max output token limit.
- Keys and quotes and braces add tokens and repeating the same keys for every item in a long array adds up.

### 9.3 Trade-offs

JSON generation trades some extra tokens and the work of parsing and validation for output that a program can use directly and reliably.

### 9.4 Common mistakes

- Not handling potential JSON parsing errors letting a rare invalid response crash downstream code.
- Requesting overly complex nested JSON structures the model struggles to produce reliably.
- Describing the keys in words but not giving an example object.
- Setting a low max output token limit so long JSON gets cut off in the middle.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice requests JSON output for any response that needs to be consumed programmatically pairing it with robust parsing and validation.

### 10.2 Optimization techniques

Keep the requested JSON structure as simple as the task allows since overly complex nesting increases the risk of malformed output.

### 10.3 Performance recommendations

Use provider native structured output enforcement when available since it is more reliable than instruction alone. Give long JSON replies enough output tokens and check the finish reason so a cut off reply is retried rather than parsed.

---

## 11. Real Company Usage

### Google

The Gemini API can return JSON when you set the response MIME type to application/json and it can follow a response schema that you supply.

### OpenAI

OpenAI offers JSON mode for valid JSON and Structured Outputs which forces replies to match a supplied JSON schema. Structured Outputs is covered later in this category.

### Meta

Meta's open Llama models have no API of their own for this. JSON enforcement depends on the serving setup such as Ollama or vLLM or llama.cpp which can constrain generation to a schema or grammar.

### Anthropic

Anthropic's Claude API can return structured data by defining a tool with a JSON schema for its input and having the model call that tool. The tool call arguments arrive as JSON that matches the schema.

### Amazon

Amazon Bedrock's Converse API supports tool use with JSON schemas for its supported models which is a common way to get structured JSON output from models hosted there.

### Microsoft

Azure OpenAI in Microsoft's Azure AI services offers the same JSON mode and structured outputs options as OpenAI for supported model versions.

### 11.7 Production architecture

A typical production architecture requests JSON output with a clearly defined field structure validates it and handles parsing errors gracefully.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small data extraction tool that requests JSON output for a set of named fields and safely parses the result.

### 12.2 Step-by-step implementation

1. Choose an extraction task such as product details or invoice fields and list the keys and types.
2. Write a prompt with the keys and one example object.
3. Write a tolerant extractor and a validator for keys and types.
4. Test it on clean and fenced and broken replies like the ones in section 7.
5. Add a retry that sends the error message back and count how often the retry fixes the reply.

### 12.3 Production-ready approach

A production-ready approach requests JSON with a clear field structure validates the response handles parsing errors gracefully and uses provider-native enforcement where available.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a reply wrapped in code fences or preceded by a sentence and Python style values such as single quotes or True and None and a reply cut off at the output token limit. Each one makes json.loads raise an error so downstream code crashes if the error is not caught.

### 13.2 Debugging techniques

When JSON parsing fails log the raw response text to see exactly what malformed structure the model produced.

### 13.3 Monitoring

Monitor the rate of JSON parsing failures over time since a rising rate can signal a prompt or model change worth investigating.

### 13.4 Logging

Log both the raw response and the parsing result making JSON-related issues straightforward to diagnose after the fact.

### 13.5 Security

Treat parsed JSON as untrusted input. Text inside a document can steer the model into returning unexpected values so validate types and allowed values before using them. Never pass a value into SQL or a shell command or eval without checking it.

### 13.6 Cost optimization

Request only the fields genuinely needed since unnecessary fields add tokens without adding value.

---

## 14. Summary

### 14.1 Key takeaways

- JSON generation gets a model to reply with structured JSON that code can parse directly.
- A prompt with keys and an example works most of the time while JSON mode and structured outputs enforce validity at the token level.
- Always parse inside error handling and validate keys and types before using the data.

### 14.2 Important points to remember

- Always handle potential JSON parsing errors gracefully.
- Use provider-native structured output support when strict compliance matters.
- The next lesson covers XML generation a different structured format for certain use cases.

### 14.3 Quick revision

JSON generation requests structured machine-parseable output from a model making responses directly usable by an application with robust parsing and validation still needed. The next lesson covers XML generation a different structured format for certain use cases.

