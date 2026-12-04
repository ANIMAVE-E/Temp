# Output Parsing

*AI Engineer › LangGraph › Structured Output* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/output-parsing

Every earlier topic in this module used with_structured_output and let LangChain and the provider handle the structure for you. Output parsing is the older text based approach. You ask the model for a format in the prompt and then a parser turns the model's free form text into a Python value. You still need it when a model or provider has no native structured output (many small local models) or when you are reading text that was never meant to be structured.

This closes the module by showing the fallback path. It also helps you read older LangChain code which used output parsers everywhere before native structured output became common.

![Raw model text an output parser a genuinely usable Python value](../images/output-parsing/1786090540126-263805760.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team ran a small open weights model on their own server for cost reasons. The model had no native structured output support. They used PydanticOutputParser with its format instructions in the prompt and caught OutputParserException with one retry. That gave them usable structured data from a model that could only return text.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Not every provider or every situation supports with_structured_output directly and a team still needs a reliable way to turn a model's free-form text into usable structured data.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Output parsing provides the fallback mechanism for turning free-form model text into usable data when with_structured_output is not available or not the right fit.

---

## 2. Core Concepts

### 2.1 LangChain's built-in output parsers

LangChain ships ready made parsers in langchain_core.output_parsers. StrOutputParser returns the plain text. JsonOutputParser returns a dict and copes with JSON wrapped in markdown code fences. PydanticOutputParser goes one step further and validates that JSON into your Pydantic class. All of them are Runnables so you can chain them after a model with the | operator.

### 2.2 Parsers can generate their own format instructions

A parser's get_format_instructions() method returns prompt text that tells the model exactly what JSON to produce including the JSON schema of your Pydantic class. You put that text in the prompt. Because the instructions contain curly braces pass them with .partial() on a ChatPromptTemplate instead of writing them into the template string.

### 2.3 Defensive parsing as in Module 8's discipline

Text parsing can fail and LangChain signals every failure with one exception type: OutputParserException from langchain_core.exceptions. Bad JSON raises it and so does JSON that fails Pydantic validation (the parser wraps the ValidationError). Catch it explicitly as Module 8's Structured Prompts topic taught and decide whether to retry or give up.

### 2.4 with_structured_output as the preferred default

Wherever with_structured_output works it remains the better default. With native structured output the provider constrains generation (see Schema Enforcement) so format failures are rare. An output parser depends only on the model following instructions in plain text so it fails more often. Reach for manual parsing as the fallback.

| Approach | When to Use |
|---|---|
| with_structured_output | The default preferred approach whenever supported |
| Manual output parsing | A fallback when structured output is unavailable or unsuitable |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using manual output parsing**
> 
> - Choose an appropriate LangChain output parser for your target structure.
> - Include the parser's format instructions in your prompt as in Module 8's Prompt Engineering discipline.
> - Call the model then pass its raw text response through the parser.
> - Handle a parsing failure defensively as in Module 8's guidance.

![with_structured_output used directly as the default versus a dedicated output parser as the fallback](../images/output-parsing/1786090542134-303879337.png)

---

## 4. Architecture & System Design

### 4.1 Closing the loop on this entire module

Native structured output and output parsers reach the same goal in different ways. with_structured_output sends your schema to the provider which constrains generation and returns parsed JSON. An output parser sends the schema as prompt text and parses whatever text comes back. Knowing both lets you debug either path. If a native call fails you can switch to a parser chain and see the raw text the model produced.

---

## 5. Examples

### 5.1 A simple example

A PydanticOutputParser chained after a model. FakeListChatModel from langchain_core returns a fixed reply so you can run this without an API key. Notice that the parser strips the chatty prefix and the markdown fence on its own.

```python
from pydantic import BaseModel, Field
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.output_parsers import PydanticOutputParser

class MovieReview(BaseModel):
    title: str = Field(description="The movie title")
    rating: int = Field(description="Rating out of 10")

parser = PydanticOutputParser(pydantic_object=MovieReview)

fake_model = FakeListChatModel(responses=[
    'Here you go:\n```json\n{"title": "3 Idiots", "rating": 9}\n```'
])

chain = fake_model | parser
review = chain.invoke("Extract the title and rating from: 3 Idiots was a solid 9 for me.")
print(type(review).__name__, review.title, review.rating)
print(parser.get_format_instructions()[:60])
```

Output:

```text
MovieReview 3 Idiots 9
The output should be formatted as a JSON instance that confo
```

### 5.2 A slightly bigger example

The same pattern with defensive error handling. The first fake reply is plain prose so JsonOutputParser raises OutputParserException. The loop catches it and tries again and the second reply parses.

```python
from langchain_core.exceptions import OutputParserException
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.output_parsers import JsonOutputParser

fake_model = FakeListChatModel(responses=[
    "Sure! The city is Pune and the pincode is 411001.",
    '{"city": "Pune", "pincode": "411001"}',
])
chain = fake_model | JsonOutputParser()

for attempt in range(1, 3):
    try:
        data = chain.invoke("Return the city and pincode as JSON")
        print(f"Attempt {attempt} parsed:", data)
        break
    except OutputParserException as e:
        print(f"Attempt {attempt} failed:", str(e).splitlines()[0])
```

Output:

```text
Attempt 1 failed: Invalid json output: Sure! The city is Pune and the pincode is 411001.
Attempt 2 parsed: {'city': 'Pune', 'pincode': '411001'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team that supports several model providers can build a shared extraction helper. It uses with_structured_output for providers that support it and a PydanticOutputParser chain for the rest. Both paths return the same Pydantic class so the rest of the graph never knows which one ran.

---

## 6. Code Implementation

A parser chain with format instructions passed into the prompt through .partial(). The chain is prompt | model | parser so the parser receives the model's message directly. You need an OPENAI_API_KEY to run it.

```python
from pydantic import BaseModel, Field
from langchain_core.exceptions import OutputParserException
from langchain_core.output_parsers import PydanticOutputParser
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI

class MovieReview(BaseModel):
    title: str = Field(description="The movie title")
    rating: int = Field(description="Rating out of 10")

parser = PydanticOutputParser(pydantic_object=MovieReview)
model = ChatOpenAI(model="gpt-4o-mini")

prompt = ChatPromptTemplate.from_messages([
    ("system", "Extract the movie title and rating.\n{format_instructions}"),
    ("human", "{review}"),
]).partial(format_instructions=parser.get_format_instructions())

chain = prompt | model | parser

try:
    result = chain.invoke({"review": "I watched Inception last night, easily a 9 out of 10 for me."})
    print("Title:", result.title)
    print("Rating:", result.rating)
except OutputParserException as e:
    print("Parsing failed:", e)
```

---

## 7. Libraries & Ecosystem

- langchain_core.output_parsers: StrOutputParser JsonOutputParser PydanticOutputParser and others. All are Runnables you chain with |.
- langchain_core.exceptions.OutputParserException: the single exception every parser raises on failure.
- A parser's get_format_instructions() method which produces prompt text guiding the model toward parseable output.
- OutputFixingParser and RetryOutputParser which ask a model to repair a bad output. In LangChain 1.x they live in the langchain_classic package.
- FakeListChatModel from langchain_core.language_models.fake_chat_models for testing parser chains without an API key.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Works even when with_structured_output is unavailable for a specific provider or situation.
- Format instructions help guide the model toward parseable output.
- Gives full manual control over the exact parsing logic when needed.

### 8.2 Limitations

- less reliable than with_structured_output since it depends on the model correctly following format instructions in free text.
- Requires explicit defensive error handling as in Module 8's guidance since parsing failures are a real expected possibility.

### 8.3 Alternatives to consider

Wherever available with_structured_output covered throughout every earlier topic in this module remains the simpler more reliable default choice over manual output parsing.

---

## 9. Best Practices

- Prefer with_structured_output as the default wherever your provider supports it.
- Reserve manual output parsing specifically as a fallback for unsupported providers or special cases.
- Always wrap manual parsing in defensive error handling as in Module 8's Structured Prompts discipline.

---

## 10. Real Company Usage

LangChain's own documentation still lists output parsers for models that do not support structured output natively. Its recommended default for models that do support it is with_structured_output.

Older LangChain tutorials and codebases written before native structured output became common use PydanticOutputParser heavily. You will meet it when maintaining such code.

When a structured output call misbehaves running the same prompt through a plain parser chain shows you the raw text the model produced. That is often the quickest way to see what went wrong.

---

## 11. Hands-on Project

Here is a manual output parsing helper that retries once with a stricter hint when parsing fails. If the second attempt also fails the OutputParserException is raised to the caller. You need an OPENAI_API_KEY to run it.

```python
from pydantic import BaseModel, Field
from langchain_core.exceptions import OutputParserException
from langchain_core.output_parsers import PydanticOutputParser
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI

class ContactInfo(BaseModel):
    name: str = Field(description="The person's full name")
    email: str = Field(description="The person's email address")

parser = PydanticOutputParser(pydantic_object=ContactInfo)
model = ChatOpenAI(model="gpt-4o-mini")

prompt = ChatPromptTemplate.from_messages([
    ("system", "Extract contact info.\n{format_instructions}\n{hint}"),
    ("human", "Text: {text}"),
]).partial(format_instructions=parser.get_format_instructions())

chain = prompt | model | parser

def extract_contact(text: str) -> ContactInfo:
    try:
        return chain.invoke({"text": text, "hint": ""})
    except OutputParserException as e:
        print("First attempt failed, retrying with a stricter hint:", str(e).splitlines()[0])
        return chain.invoke({
            "text": text,
            "hint": "Respond with ONLY the JSON object. No markdown, no explanation.",
        })

result = extract_contact("Please reach out to Rohan Verma at rohan.verma@example.com for details")
print("Name:", result.name)
print("Email:", result.email)
```

Run this script and check the printed contact information. Usually the first attempt parses. When a model adds extra prose the first attempt raises OutputParserException and the second attempt runs with a stricter instruction. Only one retry is allowed so a model that cannot follow the format does not loop forever.

---

## 12. Production Tips & Debugging

- Always check whether with_structured_output works for your provider before reaching for manual parsing.
- Include clear format instructions in the prompt directly improving the model's ability to produce parseable output.
- Wrap every manual parsing call in defensive error handling as in Module 8's discipline with a sensible retry or fallback.

> **Common mistake**
> 
> Reaching for manual output parsing by default without first checking whether with_structured_output covered throughout this entire module works for your provider adding unnecessary complexity and a less reliable extraction path when the simpler stronger option was actually available.

---

## 13. Summary

Output parsing provides the fallback mechanism for turning a model's free-form text into usable structured data when with_structured_output is unavailable or unsuitable.

- Prefer with_structured_output as the default wherever supported reserving manual parsing for the fallback case.
- Always wrap manual parsing in defensive error handling as in Module 8's discipline.
- This completes the Structured Output module. The next module Error Handling covers building resilient graphs across every kind of failure not just structured output.

