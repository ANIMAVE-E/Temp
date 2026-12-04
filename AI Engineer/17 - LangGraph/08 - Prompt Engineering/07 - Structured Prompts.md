# Structured Prompts

*AI Engineer › LangGraph › Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/structured-prompts

Few-shot prompting showed a model a pattern through examples. Structured prompts take a more direct route. They organise the prompt into clear labelled parts and ask the model to reply in a specific well-defined shape such as JSON with named fields so code can parse the result afterwards.

This is a prompt-level technique. You ask clearly and then check what comes back. Module 19 Structured Output later in this course covers the stronger code-enforced version of this idea. It is worth knowing both because the checks you learn here are still needed there.

![A prompt explicitly requesting a specific well-defined output shape reliably parseable by code](../images/structured-prompts/1786084892239-496092458.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed a model's output parsed automatically into a downstream database record. Asking plainly for a summary in prose produced text that was nearly impossible to parse reliably. Explicitly requesting JSON with specific named fields and showing the exact shape wanted produced consistently parseable output instead.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Free-form prose is hard for code to parse. A downstream system that expects fields like rating and sentiment cannot use a paragraph that says the customer seemed quite happy overall.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Structured prompts close the gap between a model that writes text and code that needs data. A clear format request plus a strict parse and check turns model output into something a database or API can safely accept.

---

## 2. Core Concepts

### 2.1 Explicitly requesting a specific shape

Rather than asking a general question a structured prompt explicitly specifies the desired output format like JSON with named fields directly in the instructions.

### 2.2 Showing the exact shape wanted

Combining a structured prompt with one example of the exact JSON shape from the previous topic sets the format far more reliably than instructions alone. Show real field names and real value types such as true and 3 and not placeholders like boolean and number.

### 2.3 Parsing the result afterward

Even with a well-structured prompt the reply is still plain text. Parse it with json.loads and then validate it. Validation means checking that the result is a JSON object and that every required field is present with the right type. Chat models also often wrap JSON in a markdown code fence like ```json so strip that before parsing.

### 2.4 The limits of prompt-only structure

A model can still return the wrong shape now and then. It may add a sentence before the JSON or write 5+ where you wanted the number 5. That gap is what Module 19 closes with schema-enforced output through with_structured_output. Until then defensive parsing is your safety net.

### 2.5 Structuring the prompt itself

Structure applies to the input as well as the output. Put instructions and data in clearly labelled parts so the model never mixes them up. A common way is to wrap the data in XML-style tags named review so the review text sits between an opening tag and a closing tag and to place the output format rule in its own short section at the end. This also makes it harder for text inside the data to be mistaken for an instruction.

| Prompt part | What it holds |
|---|---|
| Task | One line saying what to do |
| Data | The input wrapped in clear tags |
| Output format | Field names and types plus one example |
| Fallback rule | What to return when a field is unknown such as null |

| Technique | Reliability Level |
|---|---|
| Structured prompts | Asks clearly usually works occasional deviation possible |
| Code-enforced structured output (Module 19) | Validated and enforced at the code level |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing a structured prompt**
> 
> - Clearly specify the exact output format wanted like JSON with named fields.
> - Optionally show one example of the exact shape combining with few-shot prompting.
> - Parse the model's response with json.loads or similar.
> - Validate the parsed result before trusting it downstream.

![Asking for JSON with named fields the model producing matching structure](../images/structured-prompts/1786084894249-106055429.png)

---

## 4. Architecture & System Design

### 4.1 Structured prompts versus code-enforced structured output

Structured prompts are a prompt-level technique where you ask clearly and then parse and check in your own code. Module 19's structured output goes further. It passes a schema to the model provider and validates the reply into a Pydantic object for you.

![Structured prompts as a prompt-level technique versus Module 19's enforced code-level validation](../images/structured-prompts/1786084895941-866370287.png)

---

## 5. Examples

### 5.1 A simple example

A strict parser for a model's JSON reply. It strips a markdown fence if present then checks that the result is an object and that each field has the right type. It runs on four sample replies so you can see each failure reason without calling a model.

```python
import json

REQUIRED = {"title": str, "years_required": int, "remote": bool}

def parse_job_json(raw: str):
    text = raw.strip()
    if text.startswith("```"):
        text = text.strip("`")
        text = text.removeprefix("json").strip()
    try:
        data = json.loads(text)
    except json.JSONDecodeError:
        return None, "not valid JSON"
    if not isinstance(data, dict):
        return None, "JSON is not an object"
    for key, kind in REQUIRED.items():
        if key not in data:
            return None, f"missing field {key}"
        if type(data[key]) is not kind:
            return None, f"{key} should be {kind.__name__}"
    return data, "ok"

replies = [
    '{"title": "Backend Developer", "years_required": 5, "remote": true}',
    '```json\n{"title": "Data Analyst", "years_required": 2, "remote": false}\n```',
    '{"title": "SRE", "years_required": "3+", "remote": true}',
    'Sure! Here is the JSON you asked for.',
]
for raw in replies:
    print(parse_job_json(raw))

```

```text
({'title': 'Backend Developer', 'years_required': 5, 'remote': True}, 'ok')
({'title': 'Data Analyst', 'years_required': 2, 'remote': False}, 'ok')
(None, 'years_required should be int')
(None, 'not valid JSON')
```

The third reply is valid JSON but years_required is the text 3+ so it is rejected. The fourth reply is chat text with no JSON at all. Both are common in real logs.

### 5.2 A slightly bigger example

Section 11 combines the pieces. It puts a shown example shape in the prompt inside a LangGraph node and then parses and validates the reply before setting is_valid in state. A later conditional edge can route invalid results to a retry or a human.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A resume screening tool asked a model for JSON with the fields years_experience and primary_skill and education_level. Each reply was parsed into a record for a ranking system. A validation step rejected replies where years_experience was text like five plus and sent those resumes for a second attempt.

---

## 6. Code Implementation

A structured prompt requesting JSON output parsed and validated after the model call.

```python
import json
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    review_text: str
    parsed: dict

def extract_structured(state: State) -> dict:
    prompt = (
        "Extract information from this review as JSON with exactly these fields: "
        'rating (1-5 integer), sentiment (positive, negative, or neutral). '
        "Respond with only the JSON object, nothing else.\n\n"
        f"Review: {state['review_text']}"
    )
    response = model.invoke(prompt)
    text = response.content.strip().removeprefix("```json").removesuffix("```").strip()
    try:
        parsed = json.loads(text)
    except json.JSONDecodeError:
        parsed = {"rating": None, "sentiment": "unknown"}
    return {"parsed": parsed}

builder = StateGraph(State)
builder.add_node("extract_structured", extract_structured)
builder.add_edge(START, "extract_structured")
builder.add_edge("extract_structured", END)

graph = builder.compile()
result = graph.invoke({
    "review_text": "Absolutely loved this, five stars, will buy again",
    "parsed": {},
})
print(result["parsed"])
```

---

## 7. Libraries & Ecosystem

- The standard library json module for parsing a model's structured text output.
- ChatPromptTemplate or PromptTemplate from earlier in this module for asking for the same output shape on every call.
- JsonOutputParser in langchain_core.output_parsers which parses JSON and also handles replies wrapped in a markdown code fence.
- Module 19 Structured Output which covers with_structured_output and Pydantic models for schema-enforced output.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Produces output that code can reliably parse and use programmatically.
- A simple direct technique needing no extra library beyond the standard json module.
- Combines naturally with few-shot prompting showing the exact structure wanted.

### 8.2 Limitations

- A model can still occasionally deviate from the requested format requiring a fallback for parsing failures.
- Prompt-only structure alone is not fully reliable for genuinely critical must-never-fail parsing needs.

### 8.3 Alternatives to consider

For genuinely critical use cases needing guaranteed structure Module 19 Structured Output covers LangChain tools that enforce and validate output shape at the code level more reliable than prompting alone.

---

## 9. Best Practices

- Always wrap parsing in a try-except block like the Error Handling Node pattern from Module 3 so an occasional malformed reply does not crash the graph.
- Validate types and not only keys. A string where an integer was expected is the most common silent failure.
- Combine structured prompts with a shown example for the most reliable results you can get through prompting alone.
- Move to Module 19's schema-enforced output for critical parsing that must never fail.

---

## 10. Real Company Usage

OpenAI and Anthropic both document prompting for JSON output and both also offer stronger options. OpenAI has JSON mode and Structured Outputs with a JSON schema. Anthropic recommends clear XML tags in prompts and supports tool use with an input schema to get structured data.

Teams that build data pipelines from model output almost always add parsing error handling because even a good structured prompt sometimes returns a malformed reply.

Structured prompts are often the starting point that teams later move to schema-enforced tools once reliability requirements grow. The parsing and validation habits carry over unchanged.

---

## 11. Hands-on Project

Here is a working graph using a structured prompt with a shown example parsing and validating the model's JSON response.

```python
import json
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    job_description: str
    parsed: dict
    is_valid: bool

def extract_job_info(state: State) -> dict:
    prompt = (
        'Extract job info as JSON with exactly these fields: '
        '{"title": string, "years_required": integer, "remote": boolean}. '
        'Example: {"title": "Software Engineer", "years_required": 3, "remote": true}\n'
        "Respond with only the JSON object.\n\n"
        f"Job description: {state['job_description']}"
    )
    response = model.invoke(prompt)
    text = response.content.strip().removeprefix("```json").removesuffix("```").strip()
    try:
        parsed = json.loads(text)
    except json.JSONDecodeError:
        return {"parsed": {}, "is_valid": False}
    valid = (
        isinstance(parsed, dict)
        and isinstance(parsed.get("title"), str)
        and type(parsed.get("years_required")) is int
        and isinstance(parsed.get("remote"), bool)
    )
    return {"parsed": parsed if isinstance(parsed, dict) else {}, "is_valid": valid}

builder = StateGraph(State)
builder.add_node("extract_job_info", extract_job_info)
builder.add_edge(START, "extract_job_info")
builder.add_edge("extract_job_info", END)

graph = builder.compile()
result = graph.invoke({
    "job_description": "Seeking a Senior Backend Developer with 5+ years experience, fully remote position",
    "parsed": {}, "is_valid": False,
})
print(result["parsed"])
print("Valid:", result["is_valid"])
```

Run this script and check both printed values. The example in the prompt sets the exact field names and types. The validation step checks that the reply is an object and that title is a string and years_required is an integer and remote is a boolean before is_valid is set to True.

---

## 12. Production Tips & Debugging

- Always validate parsed output has every required key before using it downstream not just that json.loads succeeded.
- Show an exact example of the desired JSON shape in the prompt for the most reliable results.
- Log any parsing failure explicitly tracking how often the model deviates from the requested structure in production.

> **Common mistake**
> 
> Trusting a successful json.loads as proof that the output is correct. The model can return valid JSON with the wrong shape such as a list or a missing field or a number written as text. Always check the shape and the types too.

---

## 13. Summary

Structured prompts explicitly request a specific parseable output shape bridging free-form model text and code that needs reliable structured data.

- Always parse defensively and validate the result before trusting it downstream.
- It combines naturally with few-shot prompting for the most reliable results achievable through prompting alone.
- This completes the Prompt Engineering module. Module 19 Structured Output later in this course covers a stronger code-enforced version of this same idea. The next module Tool Calling covers connecting a model to real external actions in depth.

