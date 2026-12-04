# Retrieval Routing

*AI Engineer › AI Agents & Tool Calling › RAG + Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/retrieval-routing

The previous lesson covered query planning deciding upfront how to break a question into searches. This lesson covers retrieval routing a related but distinct problem: sending each query or part of a query to the right knowledge source when several are available.

![A query needing information from one of several knowledge sources sent by retrieval routing to the right source automatically resulting in the query answered using the actually relevant source](../images/retrieval-routing/1785918100111-276196768.png)

*This is exactly what retrieval routing does: automatically sending a query to whichever knowledge source genuinely fits it.*

---

## 1. Introduction

### 1.1 What is it?

Retrieval routing decides which of several knowledge sources fits an incoming query and sends the query there instead of searching every source. A source is not always a vector index. It can be a SQL database for counts and totals or a web search tool for public recent facts or a keyword index for exact codes and ids. The router's job is to match the shape of the question to the right one.

### 1.2 Why does it exist?

Retrieval routing exists because a real application often has several distinct sources. Searching all of them for every query is slower and costs more. It is also less accurate. Chunks from the wrong source compete with the right ones for the few top slots and the model then answers from the wrong material. A question like how many orders did we get last week cannot be answered by any vector search at all. It needs a SQL query.

### 1.3 Why should you learn it?

This builds on the router pattern from the Advanced Agent Patterns module and on routing prompts from the Prompting & APIs course. It applies the same routing idea to retrieval. Almost every serious RAG system ends up with more than one source so this is a decision you will make in nearly every project.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian directing you to the technical section for a manual and the fiction section for a novel rather than searching the entire library shelf by shelf saves real time. Retrieval routing does the same for knowledge sources.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's assistant searched every knowledge base for every question slowing responses and occasionally surfacing irrelevant results from the wrong source. Adding retrieval routing sent each question to the correct source directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Query planning covered in the previous lesson breaks a question into focused searches. Retrieval routing instead decides which knowledge source each of those searches should actually go to.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Knowledge source | A distinct collection of content that can be searched |
| Routing decision | Choosing which knowledge source a query should be sent to |
| Source-specific retrieval | Searching only the chosen knowledge source not every available one |
| Route description | A short plain text description of what a source contains that the router reads when deciding |
| Routing confidence | How sure the router is about its choice used to decide between one source and several |
| Fallback route | Where a query goes when no source clearly fits such as searching every source or asking the user |

### 3.2 Fundamental principles

With a single knowledge source every query searches the same store. Retrieval routing sends each query to the source that fits. There are three common ways to build the router. Rule based routers match keywords or regular expressions and are fast and free but brittle. Embedding routers compare the query embedding with a few example queries per source and pick the closest. LLM routers read short descriptions of each source and return a structured choice. They handle unusual wording best but add one model call.

![Single knowledge source having every query search the same one store regardless compared with retrieval routing sending each query to the knowledge source that actually fits](../images/retrieval-routing/1785918102224-107936419.png)

*This comparison shows exactly what retrieval routing adds: sending a query to the right source instead of always searching the same one.*

### 3.3 Important components

- Multiple knowledge sources each covering a distinct area of content.
- A router analyzing an incoming query to determine the best-fitting source.
- Source-specific retrieval searching only the chosen source for the query.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Query arrives needing information from some knowledge source.
> - Router determines which source genuinely fits this query.
> - Query sent specifically to that knowledge source.
> - Answer retrieved from the source best suited to this query.

### 4.2 Internal processing

Inside the router each source gets a score. If the best score is clearly ahead the query goes to that source alone. If two sources are close the query goes to both and the results are merged. If nothing scores at all the query takes the fallback route. Routing to two sources when unsure costs a little more but avoids the worst failure which is confidently searching the wrong place and returning nothing useful.

![Query arriving needing information from some knowledge source router determining which source genuinely fits this query query sent specifically to that knowledge source answer retrieved from the source best suited to this query](../images/retrieval-routing/1785918103817-79568420.png)

*This flow is exactly the practical process behind sending a query to the knowledge source that actually fits it.*

### 4.3 Data flow

Examples of multiple knowledge sources include a product documentation knowledge base a billing and account policy knowledge base and a technical troubleshooting knowledge base.

![Examples of multiple knowledge sources including a product documentation knowledge base a billing and account policy knowledge base and a technical troubleshooting knowledge base](../images/retrieval-routing/1785918105586-364388981.png)

*Recognizing these examples together is exactly what a developer needs to see why retrieval routing genuinely matters in a real application.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application with several distinct knowledge sources available analyzes an incoming query to determine the best-fitting source. The query is routed specifically to that source and an answer is retrieved using the source genuinely relevant to the query.

![An application with several distinct knowledge sources available incoming query analyzed to determine the best-fitting source query routed specifically to that knowledge source answer retrieved using the source genuinely relevant to the query](../images/retrieval-routing/1785918107160-385131379.png)

*This end-to-end view is exactly how retrieval routing fits into a real application with several distinct available knowledge sources.*

### 5.2 Component interaction

- The next lesson covers research agent an agent dedicated to gathering and synthesizing information.
- This builds directly on the router pattern covered in the Advanced Agent Patterns module.
- It also connects to query planning covered in the previous lesson since a decomposed query's individual parts may each need routing to a different source.

### 5.3 Scalability considerations

As the number of sources grows keep each source's scope clear and write a one line description for each. Past about ten sources a flat router gets confused. A two level router (first the domain and then the source inside it) keeps accuracy up.

### 5.4 Where it fits in production

Production applications use retrieval routing whenever they maintain more than one distinct knowledge source avoiding unnecessary searches across sources that clearly don't apply.

---

## 6. Examples

### 6.1 Beginner example

The beginner version is a keyword lookup with a default. A billing word goes to the billing knowledge base and a technical word goes to the technical one. Anything else goes to a general source.

```python
ROUTES = {"refund": "billing_kb", "invoice": "billing_kb", "crash": "tech_kb", "error": "tech_kb"}


def route(query):
    for keyword, source in ROUTES.items():
        if keyword in query.lower():
            return source
    return "general_kb"


for q in ["Where is my refund?", "App crash on startup", "What are your office hours?"]:
    print(q, "->", route(q))
```

Output:

```text
Where is my refund? -> billing_kb
App crash on startup -> tech_kb
What are your office hours? -> general_kb
```

### 6.2 Intermediate example

The intermediate version routes each sub-query from the query planning lesson with an LLM. The allowed sources are a Literal type so the model cannot invent a source name. Each sub-query can go to one or two sources and the reason field is logged for debugging. The code needs an API key so it only defines the functions.

```python
from typing import Literal

from pydantic import BaseModel, Field
from openai import OpenAI

client = OpenAI()

Source = Literal["billing_kb", "tech_kb", "orders_sql", "web_search"]

SOURCE_GUIDE = """billing_kb: refunds, invoices, GST, payment methods and plans
tech_kb: error messages, crashes, API and login problems
orders_sql: counts, totals and trends over order data (needs a SQL query)
web_search: anything public and recent that is not about our product"""


class RouteDecision(BaseModel):
    sources: list[Source] = Field(min_length=1, max_length=2)
    reason: str


def route(sub_query: str) -> RouteDecision:
    response = client.responses.parse(
        model="gpt-5-mini",
        input=[
            {"role": "system", "content": "Pick the one or two best sources for the query.\n" + SOURCE_GUIDE},
            {"role": "user", "content": sub_query},
        ],
        text_format=RouteDecision,
    )
    return response.output_parsed


def route_plan(sub_queries: list[str]) -> dict[str, RouteDecision]:
    return {q: route(q) for q in sub_queries}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform routes billing questions to a payments knowledge base and technical questions to a troubleshooting knowledge base keeping both retrieval accuracy and response speed high across its whole knowledge system.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a scored router over three sources: a billing knowledge base and a technical knowledge base and an orders SQL database. Each source gets a score. Ties go to both sources and a zero score goes to the fallback.

```python
import re

SOURCES = {
    "billing_kb": {"refund", "invoice", "charged", "payment", "gst", "upi", "plan"},
    "tech_kb": {"error", "crash", "bug", "timeout", "api", "login", "500"},
    "orders_sql": {"how", "many", "count", "orders", "total", "last", "week", "month"},
}
FALLBACK = "search_all"


def tokens(text):
    return set(re.findall(r"[a-z0-9]+", text.lower()))


def route(query, min_hits=1, tie_margin=0):
    words = tokens(query)
    scores = {name: len(words & keywords) for name, keywords in SOURCES.items()}
    ranked = sorted(scores.items(), key=lambda item: item[1], reverse=True)
    best_name, best_score = ranked[0]
    if best_score < min_hits:
        return [FALLBACK], scores
    chosen = [name for name, score in ranked if best_score - score <= tie_margin and score > 0]
    return chosen, scores


queries = [
    "Why was I charged twice on my last invoice?",
    "Login API returns a 500 error",
    "How many orders did we get last week?",
    "UPI payment failed with a timeout error",
    "Do you have an office in Pune?",
]
for q in queries:
    targets, scores = route(q)
    print(f"{q!r} -> {targets} {scores}")
```

Running the file prints:

```text
'Why was I charged twice on my last invoice?' -> ['billing_kb'] {'billing_kb': 2, 'tech_kb': 0, 'orders_sql': 1}
'Login API returns a 500 error' -> ['tech_kb'] {'billing_kb': 0, 'tech_kb': 4, 'orders_sql': 0}
'How many orders did we get last week?' -> ['orders_sql'] {'billing_kb': 0, 'tech_kb': 0, 'orders_sql': 5}
'UPI payment failed with a timeout error' -> ['billing_kb', 'tech_kb'] {'billing_kb': 2, 'tech_kb': 2, 'orders_sql': 0}
'Do you have an office in Pune?' -> ['search_all'] {'billing_kb': 0, 'tech_kb': 0, 'orders_sql': 0}
```

### 7.2 Code explanation

- SOURCES maps each source to words typical of the queries it should handle. orders_sql stands for a database that answers counts and totals.
- route counts how many query words hit each source and ranks them.
- If the best score is 0 the query goes to search_all. If two sources tie both are returned and searched.
- The UPI timeout query hits billing and technical words equally so it goes to both sources. The Pune office query matches nothing and takes the fallback.

### 7.3 Best coding practices

- Handle the case where no source clearly fits routing to a sensible general default rather than failing.
- Keep each knowledge source's scope clear and distinct improving routing accuracy.
- Return a list of sources rather than one so ties and multi-topic questions are handled cleanly.
- Log the scores or the LLM's reason with every decision so misroutes can be traced.
- Keep a labelled set of 50 to 100 real queries and check routing accuracy whenever you add or change a source.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LlamaIndex (introduced in the Prompting & APIs course) has a RouterQueryEngine and RouterRetriever with LLM selectors that pick one or several indexes from their descriptions.
- semantic-router from Aurelio AI routes by comparing the query embedding with example utterances for each route. It is fast and needs no LLM call.
- Provider SDKs with structured outputs for LLM routers that return a fixed set of source names.

### 8.2 Frameworks

LangGraph (introduced in the Prompting & APIs course and taught fully in the LangGraph course) models retrieval routing as a router node followed by add_conditional_edges. The routing function returns the name of the next retrieval node. Returning a list of Send objects sends one query to several sources in parallel.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse record each routing decision with the query. Filtering traces by route shows quickly which source gets misrouted traffic.

### 8.4 When to use each

Use retrieval routing whenever an application maintains more than one distinct knowledge source with genuinely different scopes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Retrieval routing improves both accuracy and speed by searching only the genuinely relevant knowledge source.
- It scales cleanly as more distinct knowledge sources are added over time.

### 9.2 Drawbacks

- A misrouted query can miss the actually relevant source entirely.
- Overlapping knowledge source scopes can confuse routing decisions.

### 9.3 Trade-offs

Retrieval routing trades some added routing logic complexity for meaningfully faster more accurate retrieval across multiple sources.

### 9.4 Common mistakes

- Defining knowledge sources with overlapping scopes making routing decisions ambiguous.
- Not handling the case where a query doesn't clearly fit any single source.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps knowledge source scopes clear and distinct and handles the no-clear-match case with a sensible default.

### 10.2 Optimization techniques

Use cheap rules first for obvious cases such as order ids or error codes. Send only the remaining queries to an embedding or LLM router. Cache routing decisions for frequent queries.

### 10.3 Performance recommendations

Test routing accuracy against a range of realistic queries especially after adding a new knowledge source to the system.

---

## 11. Real Company Usage

### 11.1 LlamaIndex

LlamaIndex ships router query engines with LLM selectors. Each index gets a description and the selector picks one or more indexes for each query. Its documentation uses this to send summary questions and specific fact questions to different indexes.

### 11.2 LangChain

LangChain's routing guides show an LLM with structured output choosing a datasource such as Python docs or JavaScript docs before retrieval. The adaptive RAG tutorial for LangGraph routes questions between a vector store and web search.

### 11.3 Aurelio AI

Aurelio AI maintains the open source semantic-router library. It routes queries with embeddings and example utterances instead of an LLM call which keeps routing fast and cheap.

### 11.4 Research methods

Adaptive-RAG (Jeong et al. 2024) trains a small classifier to route each question to no retrieval or single step retrieval or multi-step retrieval based on its complexity. It is a clear published example of routing that saves cost on easy questions.

### 11.5 Production architecture

A typical production setup keeps clearly scoped sources with short descriptions. Rules catch the obvious cases and an embedding or LLM router handles the rest. Close calls go to two sources and the no match case goes to a fallback. Every decision is logged.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool routing sample queries to the correct knowledge source among a defined set.

### 12.2 Step-by-step implementation

1. Define at least two knowledge sources with distinct keyword sets.
2. Write a function routing a query to the correct source based on those keywords.
3. Test the tool with a few different sample queries including one that matches no source.
4. Discuss how you would handle overlapping knowledge source scopes.

### 12.3 Production-ready approach

A production-ready approach keeps knowledge sources clearly scoped tests routing accuracy regularly and handles the no-clear-match case with a sensible default.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Two sources have overlapping scopes so similar queries flip between them.
- A first match router depends on dictionary order so the same query routes differently after a refactor.
- An LLM router returns a source name that does not exist because the output was not constrained.
- Counting or trend questions are sent to a vector store that can never answer them instead of the SQL source.

### 13.2 Debugging techniques

When a query seems misrouted review the scopes of the involved knowledge sources for ambiguity or overlap.

### 13.3 Monitoring

Monitor routing accuracy over time especially after adding a new knowledge source to the system.

### 13.4 Logging

Log every routing decision and the query it was based on supporting debugging of misrouted queries.

### 13.5 Security

Ensure routing respects any access restrictions a knowledge source might have never surfacing content a user shouldn't see.

### 13.6 Cost optimization

Routing avoids the wasted cost of searching every knowledge source for every query searching only the one that genuinely fits.

---

## 14. Summary

### 14.1 Key takeaways

- Retrieval routing sends a query to the knowledge source that genuinely fits it.
- It improves both accuracy and speed compared to searching every source for every query.
- Clear non-overlapping knowledge source scopes are essential for reliable routing.

### 14.2 Important points to remember

- Keep knowledge source scopes clear and distinct.
- Handle the case where no source clearly fits a query.
- The next lesson covers research agent an agent dedicated to gathering and synthesizing information.

### 14.3 Quick revision

Retrieval routing sends a query to the knowledge source that genuinely fits it improving accuracy and speed across multiple available sources. The next lesson covers research agent an agent dedicated to gathering and synthesizing information.

