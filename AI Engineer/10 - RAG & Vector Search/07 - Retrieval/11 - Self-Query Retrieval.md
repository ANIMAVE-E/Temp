# Self-Query Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/self-query-retrieval

The previous lesson covered multi-query retrieval generating several query variations for one question. This lesson covers self-query retrieval letting a language model automatically generate structured metadata filters from a natural language question.

![A natural language query automatically parsed by a model into filters and search terms producing precise structured retrieval](../images/self-query-retrieval/1785844982934-28478968.png)

*This is exactly what self-query retrieval does: it lets a model automatically extract structured filters from a natural language question.*

---

## 1. Introduction

### 1.1 What is it?

Self-query retrieval uses an LLM to turn a natural language question into two parts. The first is search text that goes to semantic or keyword search. The second is a structured metadata filter such as category equals pricing and date after 1 October. The retriever then runs the search only over documents that pass the filter.

### 1.2 Why does it exist?

Self-query retrieval exists because users mix topic and constraints in one sentence. In pricing docs from last month the topic is pricing and last month is a date constraint. An embedding of the whole sentence cannot do date maths. It will happily return a pricing document from 2023 because it is similar in meaning. A real filter on the date field removes those documents completely.

### 1.3 Why should you learn it?

Self-query retrieval automates the metadata filtering covered earlier in this module. It is also your first look at a pattern used everywhere in AI engineering. An LLM produces structured output that matches a schema and normal code validates and executes it. The same pattern powers text to SQL and tool calling.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Telling a librarian I want a mystery novel published after 2020 lets them separate the topic from the specific constraints without you filling out a separate form. Self-query retrieval does this same separation automatically.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user asks for pricing docs from last month but the system has no easy way to turn that into a proper date filter without manual form fields. Self-query retrieval solves this by having a language model extract the filter automatically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without self-query retrieval users would need to manually specify structured filters through separate form fields rather than simply asking in natural language.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Self-query retrieval | Using an LLM to extract search text and structured filters from a natural language query |
| Metadata schema | The list of filterable fields with their types allowed values and descriptions |
| Query parsing | Splitting a question into its search part and its filter part |
| Structured output | LLM output that must match a JSON schema such as a Pydantic model |
| Relative date | A phrase like last month or this year that needs today's date to turn into real dates |
| Fallback | Running plain search without filters when parsing fails or the filter returns nothing |

### 3.2 Fundamental principles

A natural query like pricing docs from last month gets parsed by an LLM into search text pricing and a filter of category equals pricing with a date range for last month. The LLM can only work out which month that is if the prompt tells it today's date.

![A natural query for pricing docs from last month being parsed by a language model into search text pricing and a metadata filter for date range last 30 days](../images/self-query-retrieval/1785791624950-517151443.png)

*This automatic parsing is exactly what makes self-query retrieval so convenient compared to manually specifying filters.*

### 3.3 Important components

- An LLM that parses the question into search text and filters.
- A metadata schema describing which fields exist their types and their allowed values.
- A validator such as Pydantic that rejects fields or values not in the schema.
- The metadata retrieval mechanism covered earlier in this module that executes the filter in the vector database.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Provide a language model with the metadata schema describing available fields.
> - Pass the user's natural language question to the model.
> - Have the model output a search text portion and a structured filter portion.
> - Execute the search text through vector similarity and the filter through metadata retrieval combining both.

### 4.2 Internal processing

A parsed query splits into a text search component and a metadata filter component both of which get executed together as a combined query producing precise results.

![A parsed query splitting into a text search component and a metadata filter component executed as a combined query producing precise results](../images/self-query-retrieval/1785791626435-370719815.png)

*This combined execution is exactly how self-query retrieval ties back into the metadata retrieval covered earlier in this module.*

### 4.3 Data flow

Manual metadata filtering requires the user to specify filters explicitly. Self-query retrieval instead infers filters directly from natural language.

![Manual metadata filtering requiring users to specify filters explicitly and self-query retrieval inferring filters from natural language](../images/self-query-retrieval/1785791628081-224210130.png)

*This automation is the key convenience self-query retrieval adds on top of the manual metadata filtering covered earlier in this module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Giving a model the metadata schema lets it know exactly which fields are available to filter on that is essential for generating valid usable filters.

![A model given the metadata schema knowing available fields to filter on](../images/self-query-retrieval/1785791629540-438249480.png)

*Without this schema awareness a model could generate filters referencing fields that do not actually exist in the data.*

### 5.2 Component interaction

- Self-query retrieval builds directly on the metadata retrieval covered earlier in this module automating its filter creation step.
- It relies on a language model similar to the ones used in query rewriting and transformation both covered in earlier lessons.
- Multi-hop retrieval covered in the next lesson chains several retrieval steps together for more complex information needs.

### 5.3 Scalability considerations

Self-query retrieval adds one LLM call before retrieval. A small fast model is usually enough because the task is short and well defined. A wrong filter is a bigger risk than latency because it silently removes the right documents. Measure how often the filtered search returns nothing and fall back to unfiltered search in that case.

### 5.4 Where it fits in production

Self-query retrieval fits well in production systems with rich metadata letting users express structured constraints naturally without separate filter forms.

---

## 6. Examples

### 6.1 Beginner example

The beginner example skips the LLM call and starts from the JSON an LLM would return. It shows the two steps that are always your code's job. Validate the JSON against the schema and then apply the filter before ranking.

```python
from datetime import date
from typing import Literal, Optional
from pydantic import BaseModel, ValidationError

class SearchRequest(BaseModel):
    search_text: str
    category: Optional[Literal["pricing", "legal", "hr"]] = None
    date_from: Optional[date] = None

documents = [
    {"text": "Pricing for the Pro plan rises to Rs 999", "category": "pricing", "date": date(2026, 10, 12)},
    {"text": "Old pricing table for the Pro plan", "category": "pricing", "date": date(2025, 3, 1)},
    {"text": "Leave policy for new joiners", "category": "hr", "date": date(2026, 10, 20)},
]

def run(request):
    matches = [d for d in documents
               if (request.category is None or d["category"] == request.category)
               and (request.date_from is None or d["date"] >= request.date_from)]
    words = request.search_text.lower().split()
    matches.sort(key=lambda d: sum(w in d["text"].lower() for w in words), reverse=True)
    return [d["text"] for d in matches]

llm_output = '{"search_text": "pro plan pricing", "category": "pricing", "date_from": "2026-10-01"}'
request = SearchRequest.model_validate_json(llm_output)
print(request)
print(run(request))

bad_output = '{"search_text": "pricing", "category": "finance"}'
try:
    SearchRequest.model_validate_json(bad_output)
except ValidationError as e:
    print("Rejected:", e.errors()[0]["loc"], e.errors()[0]["type"])
```

Output:

```text
search_text='pro plan pricing' category='pricing' date_from=datetime.date(2026, 10, 1)
['Pricing for the Pro plan rises to Rs 999']
Rejected: ('category',) literal_error
```

The old 2025 pricing table is removed by the date filter even though its text is very similar. The second output tries to use a category called finance that does not exist so validation rejects it before it can reach the database.

### 6.2 Intermediate example

Extend the schema to three fields such as category date and author and test 20 questions. Include some with no constraint at all such as how do refunds work. A good parser leaves every filter empty for those. Count how often each field is filled correctly and how often a filter is added that the user never asked for.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company knowledge base stores each document with team owner and published date. When an employee types recent contracts from the legal team the parser sets category to legal and a date range and the vector search runs only inside that slice. This is far more reliable than hoping the embedding of the word recent finds new documents.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using the OpenAI Responses API with a Pydantic schema. The Literal type limits category to known values and Field descriptions tell the model what each field means. Today's date is passed in the instructions so relative dates work. It needs an OPENAI_API_KEY.

```python
from datetime import date
from typing import Literal, Optional
from openai import OpenAI
from pydantic import BaseModel, Field

client = OpenAI()

class SearchRequest(BaseModel):
    search_text: str = Field(description="What the documents should be about, without dates or categories")
    category: Optional[Literal["pricing", "legal", "hr"]] = Field(None, description="Team that owns the document")
    date_from: Optional[date] = Field(None, description="Earliest publish date, inclusive")
    date_to: Optional[date] = Field(None, description="Latest publish date, inclusive")

documents = [
    {"text": "Pricing for the Pro plan rises to Rs 999", "category": "pricing", "date": date(2026, 10, 12)},
    {"text": "Old pricing table for the Pro plan", "category": "pricing", "date": date(2025, 3, 1)},
    {"text": "Vendor contract renewal terms", "category": "legal", "date": date(2026, 10, 5)},
    {"text": "Leave policy for new joiners", "category": "hr", "date": date(2026, 10, 20)},
]

def self_query_parse(question, today):
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=(
            f"Today is {today.isoformat()}. Turn the user's question into a search request. "
            "Put topic words in search_text. Use the filters only when the question clearly asks for them."
        ),
        input=question,
        text_format=SearchRequest,
    )
    return response.output_parsed

def apply_filters(request):
    return [
        d for d in documents
        if (request.category is None or d["category"] == request.category)
        and (request.date_from is None or d["date"] >= request.date_from)
        and (request.date_to is None or d["date"] <= request.date_to)
    ]

request = self_query_parse("pricing docs from last month", today=date(2026, 11, 30))
print(request)
for doc in apply_filters(request):
    print(doc["date"], doc["text"])
```

For pricing docs from last month with today set to 30 November 2026 the model should return search_text about pricing with category pricing and a date range from 1 October to 31 October 2026. Only the Pro plan pricing document from 12 October passes the filter.

### 7.2 Code explanation

- SearchRequest is the metadata schema. Field descriptions and Literal values are sent to the model as a JSON schema.
- responses.parse with text_format uses structured outputs so the reply is parsed into a SearchRequest object. Optional fields come back as None when the question does not mention them.
- The instructions include today's date. Without it the model has to guess what last month means.
- apply_filters runs the structured part. In a real system you would translate it into your vector database's filter syntax and run the search text through vector search.

### 7.3 Best coding practices

- Validate the parsed output against the schema before executing the filter even when using structured outputs.
- Fall back to plain search when parsing fails or the filtered search returns nothing.
- Store dates in a form your vector database can compare. Chroma for example only supports $gte and $lte on numbers so store dates as integers like 20261012 or as timestamps.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain providing SelfQueryRetriever with AttributeInfo field descriptions. In LangChain 1.x it lives in langchain_classic.retrievers.
- LlamaIndex offering VectorIndexAutoRetriever which infers metadata filters from a question using a VectorStoreInfo description.
- Pydantic and the structured output features of OpenAI Anthropic and Gemini APIs for building your own parser.

### 8.2 Frameworks

Self-query works with any vector database that supports metadata filters such as Chroma Qdrant Pinecone Weaviate and pgvector. LangChain translates its generic filter into each database's own syntax through query translators.

### 8.3 Tools

Pydantic validates the parsed request. A small labelled set of questions with their expected filters lets you measure parsing accuracy each time you change the prompt or the model.

### 8.4 When to use each

Use self-query retrieval when a dataset has rich well-defined metadata and users naturally express constraints in their questions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets users express structured constraints naturally without separate filter forms.
- Automates a task filter creation that would otherwise require manual specification.

### 9.2 Drawbacks

- A language model can occasionally misparse a query producing an incorrect filter.
- Requires a well-defined metadata schema to work reliably.

### 9.3 Trade-offs

Self-query retrieval trades some risk of misparsing for significantly more natural convenient user queries.

### 9.4 Common mistakes

- Not validating the model's parsed filter output before executing it.
- Using an overly complex or poorly documented metadata schema confusing the parsing step.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice validates parsed filters against the actual schema before execution catching parsing mistakes early.

### 10.2 Optimization techniques

Provide clear well-documented field descriptions in the schema helping the model parse queries more accurately.

### 10.3 Performance recommendations

Cache parsed results for repeated or similar queries avoiding redundant language model calls.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain popularised the name self-query retrieval through its SelfQueryRetriever which turns a question into a structured query with a filter and supports many vector stores.

### 11.2 LlamaIndex

LlamaIndex offers the same idea as auto retrieval. Its VectorIndexAutoRetriever reads a description of the metadata fields and produces filters and a query string.

### 11.3 OpenAI

OpenAI's structured outputs feature guarantees that model output matches a JSON schema. That makes self-query parsers much more reliable than asking for JSON in plain text.

### 11.4 Pinecone and Qdrant

Vector databases such as Pinecone and Qdrant document metadata filtering during vector search. That filtering is what a self-query parser feeds.

### 11.5 E-commerce search

Shopping sites have long turned queries like red shoes under 2000 into a colour filter and a price filter. LLM based self-query does the same thing for any schema without hand written rules.

### 11.6 Text to SQL

Text to SQL tools apply the same idea to databases. An LLM turns a question into a structured query and code validates and runs it.

### 11.7 Production architecture

A typical production RAG system with rich metadata uses self-query retrieval to let users express structured constraints naturally.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a self-query retrieval system over a small document set with metadata fields like category and date.

### 12.2 Step-by-step implementation

1. Define a metadata schema with fields like category and date for a small document set.
2. Implement a self-query parsing function using a language model and this schema.
3. Test the function with natural language queries that include implicit filters.
4. Execute the parsed search text and filters together and verify the results are correct.

### 12.3 Production-ready approach

A production-ready approach validates parsed filters against the schema and gracefully falls back to plain search if parsing fails.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is trusting the parsed filter without checking it. Another is not giving the model today's date so last month becomes a random month. A third is a filter that is too strict such as an exact match on a title so the search returns nothing.

### 13.2 Debugging techniques

If results look wrong inspect the parsed search text and filter separately to see which part misinterpreted the query.

### 13.3 Monitoring

Monitor how often parsing fails or produces invalid filters helping identify schema or prompt improvements needed.

### 13.4 Logging

Log the original query alongside its parsed search text and filters making debugging much easier.

### 13.5 Security

Never let the parsed filter replace access control. Add the user's permission filter in code after parsing and combine it with AND. Otherwise a question like show documents from all teams could widen the search beyond what the user may read.

### 13.6 Cost optimization

Cache parsed results for common or repeated query patterns reducing redundant language model calls.

---

## 14. Summary

### 14.1 Key takeaways

- Self-query retrieval uses a language model to parse natural language into search text and structured filters.
- It automates the metadata filtering covered earlier in this module.
- It requires a well-defined metadata schema and careful validation of parsed output.

### 14.2 Important points to remember

- Always validate parsed filters against the actual schema before execution.
- Provide clear field descriptions to improve parsing accuracy.
- The next lesson covers multi-hop retrieval chaining several retrieval steps together.

### 14.3 Quick revision

Self-query retrieval uses a language model to automatically parse natural language questions into search text and structured metadata filters automating what would otherwise require manual filter specification. The next lesson covers multi-hop retrieval exploring how chaining several retrieval steps together handles more complex information needs.

