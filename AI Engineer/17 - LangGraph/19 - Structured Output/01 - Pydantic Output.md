# Pydantic Output

*AI Engineer › LangGraph › Structured Output* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/pydantic-output

Module 8's Structured Prompts topic asked the model for JSON in the prompt and then parsed the reply with json.loads inside a try and except block. That works most of the time but nothing forces the model to follow the shape. This module covers structured output enforced by code. It starts with the most common approach which is a Pydantic model passed to with_structured_output.

with_structured_output takes a schema such as a Pydantic model from Module 2's Pydantic State topic. It returns a new runnable that sends the schema to the provider and parses the reply. You get back a validated Pydantic object instead of a string you have to clean up.

![with_structured_output taking a Pydantic model as the schema the model returning a real validated instance](../images/pydantic-output/1786090243003-103769954.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A hiring platform used a prompt that asked for JSON with title and years_required. Most replies were fine. Some used yearsRequired instead or wrote "5+" as a string or wrapped the JSON in a markdown code fence. json.loads passed on some of these and failed on others and the bad values broke the ranking code later. Switching to with_structured_output with a Pydantic model fixed the field names and types at the source. The rare reply that still broke a rule now failed with a clear validation error at the node instead of corrupting data downstream.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Valid JSON is not the same as correct data. A reply can parse cleanly and still have a wrong field name or a string where a number belongs or a rating of 7 on a 1 to 5 scale. Code that trusts such data fails far from the cause and is hard to debug.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Agents pass model output to tools and routers and databases. Each of those needs data in an exact shape. A Pydantic schema states that shape once and both guides the model and checks the result.

---

## 2. Core Concepts

### 2.1 with_structured_output binds a schema

model.with_structured_output(ProductReview) returns a new runnable. The original model is unchanged. Under the hood LangChain turns the Pydantic model into a JSON schema with model_json_schema. The class docstring becomes the schema description and each Field description tells the model what to put in that field. For ChatOpenAI the default method is json_schema which uses OpenAI's Structured Outputs feature in strict mode. Other providers use tool calling to get the same result. You can choose with the method argument which accepts json_schema or function_calling or json_mode.

### 2.2 The return value is a real object

invoke returns an instance of your Pydantic class. You read result.rating and result.summary with attribute access and your editor can autocomplete them. model_dump() turns it into a dict when you need one such as for logging or an API response. Nested models and list fields work too. A field typed list[str] comes back as a real Python list.

### 2.3 Validation still runs on the reply

Pydantic validates the parsed reply against every type and constraint such as ge=1 and le=5. Strict schema mode makes the provider follow the structure. Pydantic is still the final check for rules the provider may not enforce. If validation fails invoke raises an error. Pass include_raw=True to get a dict with raw and parsed and parsing_error keys instead. Your node can then handle the failure without an exception. The Validation topic later in this module covers custom validators.

### 2.4 Optional fields and strict mode

OpenAI's strict mode requires every field to be present in the reply. LangChain and the OpenAI SDK mark all fields as required in the schema and allow null for fields typed with None. So for something that may be missing write company: str | None = None. The model then returns null instead of making up a value. Prefer that over a plain str field that forces the model to invent a company name.

| Approach | What It Catches |
|---|---|
| Module 8 prompt plus json.loads | Broken JSON only |
| with_structured_output with a Pydantic model | Wrong field names and wrong types and broken constraints |
| include_raw=True | Same checks but failures come back as data instead of exceptions |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a Pydantic model with a docstring and a clear description for every field.
> - Use str | None for fields that may be missing in the input.
> - Call model.with_structured_output(YourModel) once and reuse the result.
> - Call invoke with the input text and read attributes on the returned object.
> - Use include_raw=True in graph nodes where a failed parse should be handled instead of raised.

![Module 8 structured prompts asking nicely and parsing manually versus with_structured_output enforcing and validating automatically](../images/pydantic-output/1786090246034-211314663.png)

---

## 4. Architecture & System Design

### 4.1 A node returning typed data

In LangGraph an extraction node calls the structured model and writes the Pydantic object into state. State can hold the object itself as a field typed JobPosting | None. Later nodes and conditional edges then read job.is_remote or job.years_required directly. Routing on typed fields is much safer than routing on text.

Create the structured model once at module level as Module 7 taught for clients. Keep the Pydantic schemas in one shared file. The same class can describe an API response and a database row as well as the model output so the shape is defined in one place.

---

## 5. Examples

### 5.1 A simple example

Printing the JSON schema that a Pydantic model produces. This is close to what with_structured_output sends to the provider. Notice that the docstring and the Field descriptions and the minimum and maximum all appear in it.

```python
import json
from pydantic import BaseModel, Field


class ProductReview(BaseModel):
    """Structured details extracted from one customer review."""

    rating: int = Field(ge=1, le=5, description="Star rating from 1 to 5")
    sentiment: str = Field(description="positive or negative or neutral")
    summary: str = Field(description="One sentence summary of the review")


print(json.dumps(ProductReview.model_json_schema(), indent=2))
```

Output:

```text
{
  "description": "Structured details extracted from one customer review.",
  "properties": {
    "rating": {
      "description": "Star rating from 1 to 5",
      "maximum": 5,
      "minimum": 1,
      "title": "Rating",
      "type": "integer"
    },
    "sentiment": {
      "description": "positive or negative or neutral",
      "title": "Sentiment",
      "type": "string"
    },
    "summary": {
      "description": "One sentence summary of the review",
      "title": "Summary",
      "type": "string"
    }
  },
  "required": [
    "rating",
    "sentiment",
    "summary"
  ],
  "title": "ProductReview",
  "type": "object"
}
```

### 5.2 A slightly bigger example

What Pydantic validation does with three possible replies. The first is correct. The second breaks the rating limit. The third has a wrong type and a missing field. This runs offline and shows the checks that with_structured_output applies to every reply.

```python
from pydantic import BaseModel, Field, ValidationError


class ProductReview(BaseModel):
    rating: int = Field(ge=1, le=5, description="Star rating from 1 to 5")
    sentiment: str = Field(description="positive or negative or neutral")
    summary: str = Field(description="One sentence summary of the review")


raw_outputs = [
    '{"rating": 5, "sentiment": "positive", "summary": "Fast laptop with great battery"}',
    '{"rating": 7, "sentiment": "positive", "summary": "Loved it"}',
    '{"rating": "four", "sentiment": "neutral"}',
]

for raw in raw_outputs:
    try:
        review = ProductReview.model_validate_json(raw)
        print("OK:", review.rating, review.sentiment, "|", review.summary)
    except ValidationError as error:
        problems = [f"{'.'.join(map(str, e['loc']))}: {e['msg']}" for e in error.errors()]
        print("Rejected:", problems)
```

Output:

```text
OK: 5 positive | Fast laptop with great battery
Rejected: ['rating: Input should be less than or equal to 5']
Rejected: ['rating: Input should be a valid integer, unable to parse string as an integer', 'summary: Field required']
```

A plain json.loads would have accepted all three of these. Each error message names the field and the rule so logs point straight at the problem.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A resume screening agent extracts candidate details with a Pydantic model. years_experience is an int with ge=0 and current_company is str | None. skills is a list[str]. Every extracted object is valid before it reaches the ranking node. Resumes that fail extraction go to a review queue instead of being scored with bad data.

---

## 6. Code Implementation

A Pydantic model bound as structured output. The reply is a ProductReview object.

```python
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI


class ProductReview(BaseModel):
    """Structured details extracted from one customer review."""

    rating: int = Field(ge=1, le=5, description="Star rating from 1 to 5")
    sentiment: str = Field(description="positive or negative or neutral")
    summary: str = Field(description="One sentence summary of the review")


model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
structured_model = model.with_structured_output(ProductReview)

result = structured_model.invoke(
    "Review: This laptop is amazing. Fast performance and great battery life. Five stars!"
)
print(type(result).__name__)
print(result.rating, result.sentiment)
print(result.model_dump())
```

This needs an OPENAI_API_KEY. The first line prints ProductReview. The rating should be 5 and the sentiment positive. The exact summary wording will vary from run to run.

---

## 7. Libraries & Ecosystem

- with_structured_output on any LangChain chat model that supports tool calling or native structured output.
- pydantic.BaseModel and Field from Module 2's Pydantic State topic.
- The method argument which accepts json_schema or function_calling or json_mode and include_raw for error handling.
- Provider support from Module 7. OpenAI and Anthropic and Gemini and Groq and Ollama models all work through LangChain though the method used underneath differs.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches wrong names and types and broken constraints that json.loads misses.
- Returns a typed object with attribute access and editor support.
- One schema guides the model and validates the result.
- include_raw lets a node handle failures as data.

### 8.2 Limitations

- A valid shape does not mean correct content. The model can still extract the wrong value in the right type.
- Very large or deeply nested schemas cost more tokens and are harder for the model to fill.
- Some JSON schema features are not supported by every provider's strict mode.
- Small local models follow schemas less reliably than large hosted models.

### 8.3 Alternatives to consider

If you only need a plain dict and not a Pydantic object you can pass a TypedDict or a JSON schema dict instead. The next topic JSON Output covers that lighter option.

---

## 9. Best Practices

- Write a docstring and a specific description for every field because the model reads them.
- Use str | None for values that may be absent so the model is not pushed to invent them.
- Keep temperature at 0 for extraction tasks.
- Use include_raw=True in production nodes and route failures to a fallback.
- Test with messy real inputs and not only clean examples.

---

## 10. Real Company Usage

OpenAI introduced Structured Outputs in August 2024 so that replies follow a supplied JSON schema in strict mode. Its Python SDK accepts Pydantic models directly for this. LangChain's ChatOpenAI uses that feature by default in with_structured_output.

Anthropic and Google document tool use and JSON schema responses for the same purpose. LangChain wraps each provider's mechanism behind the same with_structured_output call. The Instructor library offers a similar Pydantic based approach outside LangChain and is widely used for extraction.

Teams commonly keep Pydantic schemas in a shared module that both the agent code and the API layer import. A change to a field then shows up in type checks across the codebase instead of failing at run time.

---

## 11. Hands-on Project

Here is a LangGraph node that extracts job posting details into a Pydantic object stored in state. It uses include_raw=True so a bad reply becomes an error field instead of a crash. The company field is optional and skills is a list.

```python
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END


class JobPosting(BaseModel):
    """Key facts from a job posting."""

    title: str = Field(description="The job title")
    company: str | None = Field(default=None, description="Company name if mentioned")
    years_required: int = Field(ge=0, description="Minimum years of experience required")
    is_remote: bool = Field(description="True only if the role is fully remote")
    skills: list[str] = Field(description="Technical skills mentioned in the posting")


model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
extractor = model.with_structured_output(JobPosting, include_raw=True)


class State(TypedDict):
    posting_text: str
    job: JobPosting | None
    error: str | None


def extract_job_info(state: State) -> dict:
    output = extractor.invoke(
        "Extract the job details from this posting.\n\n" + state["posting_text"]
    )
    if output["parsing_error"] is not None:
        return {"job": None, "error": str(output["parsing_error"])}
    return {"job": output["parsed"], "error": None}


builder = StateGraph(State)
builder.add_node("extract_job_info", extract_job_info)
builder.add_edge(START, "extract_job_info")
builder.add_edge("extract_job_info", END)
graph = builder.compile()

postings = [
    "PayNest is hiring a Senior Backend Engineer. Fully remote. At least 5 years with Go and PostgreSQL.",
    "Data Analyst needed in our Pune office. Freshers welcome. SQL and Excel required.",
]
for text in postings:
    result = graph.invoke({"posting_text": text, "job": None, "error": None})
    job = result["job"]
    if job is None:
        print("Extraction failed:", result["error"])
    else:
        print(job.title, "|", job.company, "|", job.years_required, "yrs | remote:", job.is_remote, "|", job.skills)
```

Run this with an OPENAI_API_KEY set. The first posting should give PayNest with 5 years and remote True and skills such as Go and PostgreSQL. The second should give company None and 0 years and remote False because freshers are welcome and the role is in an office. If you ever see Extraction failed the error text names the field that broke the schema. The graph and the error path were tested offline by replacing the model with a stub.

---

## 12. Production Tips & Debugging

- When a field keeps coming back wrong improve its description before changing the model.
- Log raw replies for failed parses. include_raw=True gives you the raw message.
- Watch for invented values in fields that should be None and make those fields optional.
- Pin the model version in production because schema following can change between versions.

> **Common mistake**
> 
> Treating a successful parse as proof the data is right. with_structured_output guarantees shape and types and your constraints. It does not guarantee the model read the input correctly. Spot check real outputs and add validators for business rules.

---

## 13. Summary

with_structured_output with a Pydantic model makes the model return a validated typed object instead of free text.

- The schema's docstring and Field descriptions guide the model and Pydantic validates the reply.
- ChatOpenAI uses strict json_schema mode by default and other providers use tool calling.
- Use str | None for optional fields and include_raw=True to handle failures in a node.
- The next topic JSON Output covers returning plain dicts with TypedDict or JSON schema.

