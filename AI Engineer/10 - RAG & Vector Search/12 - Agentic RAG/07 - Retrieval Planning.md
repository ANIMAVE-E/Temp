# Retrieval Planning

*AI Engineer › RAG & Vector Search › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/retrieval-planning

The previous lesson covered dynamic routing which sends a request to the right agent. This lesson covers retrieval planning. Once a request reaches an agent the agent decides what exactly to retrieve. That means which sources and which search method and which filters and how many results and in which order before any search runs.

![An agent planning what and how to retrieve possibly in steps so retrieval happens deliberately rather than blindly](../images/retrieval-planning/1785845290707-844822535.png)

*This is exactly what retrieval planning does: it lets an agent think through what it actually needs to retrieve before doing it.*

---

## 1. Introduction

### 1.1 What is it?

Retrieval planning is the step where an agent turns a question into a concrete set of retrieval actions. For each action it chooses a source (a vector index or a SQL table or web search or a knowledge graph) and a method (semantic or keyword or hybrid or a SQL query) and a query string and metadata filters such as year and how many results to fetch.

It also decides whether to retrieve at all. A greeting or a question about the previous answer needs no search. A comparison across two years needs two filtered searches. A question that needs a person's own data plus a policy needs a database step and a document step. Planning in the earlier lesson was about the agent's whole task. Retrieval planning zooms in on the retrieval part of that task.

### 1.2 Why does it exist?

A single default search treats every question the same. It searches the vector index with the raw question and the top 4 chunks. That fails in predictable ways. Error codes need exact keyword matches. Questions about 2024 rules return 2025 documents because there is no year filter. Questions that need personal records cannot be answered from documents at all.

### 1.3 Why should you learn it?

Retrieval planning brings together techniques from earlier modules such as hybrid search and metadata filtering and query decomposition and multi-hop retrieval. It is where you decide which of them a given question needs. Getting this decision right often improves answers more than changing the embedding model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When a CA prepares your income tax return they do not search one big pile of papers. For salary they look at Form 16 for that financial year. For interest income they check bank statements. For a new rule they check the latest CBDT circular. They pick the source and the year for each piece before they start reading. Retrieval planning gives an agent the same habit.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An HR assistant answers leave questions from policy PDFs. Employees ask how many leave days they took this year and how many they can carry forward. The PDFs cannot answer the first part because it lives in the leave database. The second part keeps returning last year's policy because both years use similar words. A retrieval plan with a database step and a year filtered policy step fixes both.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Questions differ in what they need. Some need exact terms and some need meaning. Some need one year and some need several. Some need private records and some need public facts. A fixed retrieval recipe gets some of these right by luck. A plan gets them right on purpose.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retrieval planning | Deciding the retrieval actions for a question before running them |
| Source selection | Choosing where to search such as a vector index or SQL table or web or a knowledge graph |
| Method selection | Choosing how to search such as semantic or keyword (BM25) or hybrid or SQL |
| Metadata filter | A condition on document fields such as year or department applied during search |
| Query decomposition | Splitting a question into smaller queries that can each be retrieved separately |
| Self-query | Having a model extract both a search query and metadata filters from a natural language question |

### 3.2 Fundamental principles

A retrieval plan answers four questions for every step. Where to search. How to search. What to search for with which filters. How many results to bring back. Steps can depend on each other just like the plans in the planning lesson. A plan with zero steps is also valid when the question needs no retrieval.

![Retrieval planning decisions including which source vector DB graph or web that method semantic keyword or hybrid and how many passes single or multi-hop](../images/retrieval-planning/1785795605335-856435782.png)

*Each of these decisions draws directly on techniques covered throughout the retrieval re-ranking and advanced RAG modules earlier in this course.*

### 3.3 Important components

- A catalogue of sources with a one line description and the fields that can be filtered.
- A planner which can be rules or a model with structured output that writes the retrieval steps.
- An executor that runs each step against the right backend with the right filters.
- Default plans for when the planner is unsure such as a hybrid search with no filters.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide whether the question needs retrieval at all.
> - Split the question into the pieces of information it needs.
> - For each piece choose a source and a method and write the query.
> - Add filters such as year or department and choose how many results to fetch.
> - Run the steps in dependency order or in parallel when they are independent.
> - Collect the evidence with source ids and pass it to the answer step.

### 4.2 Internal processing

The planner reads the question and the source catalogue and returns structured steps. The executor never trusts the plan blindly. It checks that each source exists and fills in values the model must not choose such as the logged in employee id. It also applies access rules before running each step.

![A question received planning retrieval approach executing planned retrieval producing well-matched results](../images/retrieval-planning/1785795606922-428656203.png)

*This plan-then-execute sequence is exactly what distinguishes retrieval planning from simply defaulting to a single generic retrieval approach every time.*

### 4.3 Data flow

With a single default search the raw question goes to one index and the top chunks come back whatever they are. With a plan each piece of the question goes to the backend that can answer it with the right filters. The answer model then receives fewer but more relevant pieces of evidence.

![Generic one-size retrieval being sometimes mismatched to actual need and planned retrieval being matched to this specific questions needs](../images/retrieval-planning/1785795608405-536812097.png)

*This better match is exactly the practical value retrieval planning adds over a fixed generic default approach.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

All the retrieval methods from earlier modules become options for the planner. Dense vector search and BM25 and hybrid fusion and metadata filters and graph queries and SQL. The planner's job is to pick the cheapest combination that will find the needed evidence.

![Every retrieval technique covered throughout this course being available for retrieval planning to choose among](../images/retrieval-planning/1785795611237-736119550.png)

*This is exactly why retrieval planning serves as a fitting near-final topic tying together the full breadth of retrieval techniques covered throughout the course into one intelligent decision-making layer.*

### 5.2 Component interaction

- Retrieval planning draws on the retrieval and re-ranking and advanced RAG modules. Hybrid search and multi-hop retrieval and knowledge graph queries are all choices it can make.
- It runs inside an agent that dynamic routing from the previous lesson has already selected.
- Function calling in the next lesson is the mechanism the agent uses to actually run each retrieval step as a tool call with typed arguments.

### 5.3 Scalability considerations

A rule based planner adds almost no latency. A model based planner adds one call so use a small model and cache plans for common question shapes. Independent steps can run in parallel so a two source plan does not take twice as long as one search.

### 5.4 Where it fits in production

Retrieval planning pays off when you have several sources or documents that differ by year or region or product. For a single small FAQ index a fixed hybrid search is usually enough.

---

## 6. Examples

### 6.1 Beginner example

Start with simple rules. This planner skips retrieval for small talk and uses keyword search for error codes and extracts year filters and fetches more results for comparisons.

```python
import re

SMALL_TALK = {"hi", "hello", "thanks", "thank you", "ok"}


def plan_retrieval(question):
    if question.lower().strip(" ?!.") in SMALL_TALK:
        return {"retrieve": False}
    plan = {"retrieve": True, "method": "semantic", "filters": {}, "top_k": 4}
    if re.search(r"\b[A-Z]{2,}-\d+\b", question):
        plan["method"] = "keyword"
    years = sorted({int(y) for y in re.findall(r"\b20\d\d\b", question)})
    if years:
        plan["filters"]["year"] = years
    if len(years) > 1 or "compare" in question.lower():
        plan["top_k"] = 4 * max(len(years), 2)
    return plan


for q in ["Thanks", "What does error code ERR-4031 mean?", "What was the travel allowance policy in 2024?", "Compare the 2024 and 2025 leave rules"]:
    print(f"{q:<46} {plan_retrieval(q)}")
```

Output:

```text
Thanks                                         {'retrieve': False}
What does error code ERR-4031 mean?            {'retrieve': True, 'method': 'keyword', 'filters': {}, 'top_k': 4}
What was the travel allowance policy in 2024?  {'retrieve': True, 'method': 'semantic', 'filters': {'year': [2024]}, 'top_k': 4}
Compare the 2024 and 2025 leave rules          {'retrieve': True, 'method': 'semantic', 'filters': {'year': [2024, 2025]}, 'top_k': 8}
```

Rules like these are cheap and predictable. They also show the decisions a model based planner should make so you can use them as test cases later.

### 6.2 Intermediate example

A model can plan for many more question shapes. This planner uses OpenAI structured output with Literal types so each step can only name a real source and method. The year field is nullable so the model can leave it empty. It needs an API key so run it in your own project.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class RetrievalStep(BaseModel):
    id: str
    source: Literal["policy_docs", "leave_db", "web"]
    method: Literal["semantic", "keyword", "hybrid", "sql"]
    query: str
    year: int | None
    top_k: int
    depends_on: list[str]


class RetrievalPlan(BaseModel):
    needs_retrieval: bool
    steps: list[RetrievalStep]


SOURCES = """policy_docs: HR policy PDFs with a year field. Use keyword for exact clause names and semantic otherwise.
leave_db: SQL table leaves(employee_id, start_date, days, type). Write the query as plain English, code turns it into SQL.
web: public web search. Use only for public facts such as national holidays."""


def plan_retrieval(question, employee_id):
    response = client.responses.parse(
        model=MODEL,
        instructions=(
            "Plan the retrieval needed to answer an employee question. Sources:\n" + SOURCES
            + "\nUse the fewest steps. Set needs_retrieval false for greetings or questions about the conversation itself. "
            "Set year when the question names one. Use depends_on when a step needs another step's result."
        ),
        input=f"Employee {employee_id} asks: {question}",
        text_format=RetrievalPlan,
    )
    return response.output_parsed


plan = plan_retrieval("How many earned leave days did I take in 2025 and how many can I carry forward?", "EMP-1042")
for step in plan.steps:
    print(step.model_dump())
```

For the sample question a good plan has two independent steps. A leave_db step for days taken in 2025 and a policy_docs step for the carry forward rule. Notice the employee id is passed in by your code. Never let the model choose whose records to read.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LangChain's self-query retriever and LlamaIndex's auto retrieval both use a model to turn a question into a search query plus metadata filters. The Adaptive-RAG paper (Jeong and colleagues 2024) trained a small classifier to choose between no retrieval and single step retrieval and multi step retrieval for each question. Both are retrieval planning in practice.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable executor for a two step retrieval plan. The plan is what the planner from 6.2 might return for the leave question. One step queries a SQLite leave table and the other runs a year filtered BM25 keyword search over policy documents.

```python
import sqlite3

from rank_bm25 import BM25Okapi

DOCS = [
    {"id": "HR-2024-7", "year": 2024, "text": "Earned leave carry forward: up to 15 days can be carried forward to the next year."},
    {"id": "HR-2025-7", "year": 2025, "text": "Earned leave carry forward: up to 30 days can be carried forward to the next year."},
    {"id": "HR-2025-9", "year": 2025, "text": "Sick leave cannot be carried forward and lapses on 31 December."},
    {"id": "HR-2025-2", "year": 2025, "text": "Employees earn 1.5 days of earned leave for every month worked."},
]
db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE leaves (employee_id TEXT, start_date TEXT, days INTEGER, type TEXT)")
db.executemany("INSERT INTO leaves VALUES (?, ?, ?, ?)", [
    ("EMP-1042", "2025-03-10", 3, "earned"),
    ("EMP-1042", "2025-10-20", 5, "earned"),
    ("EMP-1042", "2025-07-02", 2, "sick"),
    ("EMP-1042", "2024-12-26", 4, "earned"),
])

PLAN = [
    {"id": "R1", "source": "leave_db", "method": "sql", "year": 2025,
     "query": "total earned leave days taken"},
    {"id": "R2", "source": "policy_docs", "method": "keyword", "year": 2025,
     "query": "earned leave carry forward", "top_k": 1},
]


def run_sql_step(step, employee_id):
    sql = ("SELECT COALESCE(SUM(days), 0) FROM leaves WHERE employee_id = ? "
           "AND type = 'earned' AND substr(start_date, 1, 4) = ?")
    (total,) = db.execute(sql, (employee_id, str(step["year"]))).fetchone()
    return [f"{employee_id} took {total} earned leave days in {step['year']}"]


def run_doc_step(step):
    docs = [d for d in DOCS if step.get("year") is None or d["year"] == step["year"]]
    bm25 = BM25Okapi([d["text"].lower().split() for d in docs])
    scores = bm25.get_scores(step["query"].lower().split())
    ranked = sorted(zip(scores, docs), key=lambda pair: pair[0], reverse=True)
    return [f"[{d['id']}] {d['text']}" for _, d in ranked[: step["top_k"]]]


def execute(plan, employee_id):
    evidence = {}
    for step in plan:
        if step["source"] == "leave_db":
            evidence[step["id"]] = run_sql_step(step, employee_id)
        elif step["source"] == "policy_docs":
            evidence[step["id"]] = run_doc_step(step)
        else:
            raise ValueError(f"unknown source {step['source']}")
    return evidence


for step_id, items in execute(PLAN, "EMP-1042").items():
    for item in items:
        print(step_id, item)
```

Output:

```text
R1 EMP-1042 took 8 earned leave days in 2025
R2 [HR-2025-7] Earned leave carry forward: up to 30 days can be carried forward to the next year.
```

### 7.2 Code explanation

- PLAN has two independent steps. R1 reads the leave table and R2 searches the policy documents.
- run_sql_step uses a fixed parameterised SQL query. The employee id comes from the session not from the plan. The 2024 leave and the sick leave are correctly left out so the total is 3 plus 5 which is 8.
- run_doc_step applies the year filter before ranking. Without it the 2024 rule with 15 days scores just as high as the 2025 rule with 30 days and the answer could quote the wrong limit.
- BM25Okapi from rank_bm25 is the keyword method. The planner chose keyword because carry forward is an exact clause name.
- execute rejects unknown sources so a bad plan fails loudly instead of silently searching the wrong place.

### 7.3 Best coding practices

- Use structured output with fixed source and method names.
- Apply security values such as user id in code not in the plan.
- Apply metadata filters inside the search not after it.
- Have a default plan for unclear questions.
- Run independent steps in parallel.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain self-query retriever for extracting filters from questions and LangGraph for planner and executor nodes.
- LlamaIndex auto retrieval and sub question query engine for filters and decomposition.
- rank_bm25 for keyword search and vector databases such as Qdrant and Weaviate and Elasticsearch and pgvector for filtered and hybrid search.
- DSPy for optimising the prompts of a planner against a labelled set.

### 8.2 Frameworks

Most vector databases support metadata filters during search and many support hybrid dense plus keyword search in one query. A retrieval planner mostly decides which of these features to switch on for each question.

### 8.3 Tools

Evaluate the planner with retrieval metrics such as recall at k on questions labelled with their correct source documents. Compare against a fixed default search to prove the planner helps.

### 8.4 When to use each

Use rules when question shapes are few and predictable. Use a model planner when questions vary a lot or need decomposition. Use a fixed hybrid search when there is only one source and no meaningful metadata.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each part of a question goes to the source that can answer it.
- Filters stop old or irrelevant documents from crowding out the right ones.
- Skipping retrieval for small talk saves cost and avoids irrelevant context.

### 9.2 Drawbacks

- A planner call adds latency and cost.
- A wrong filter can hide the right document completely.
- More moving parts to test than a single search.

### 9.3 Trade-offs

Planning improves precision but a wrong plan fails harder than a broad search. A wrong year filter returns nothing useful while a plain search would at least return something close. Keep a fallback broad search when a filtered step returns nothing.

### 9.4 Common mistakes

- Letting the model choose user ids or other security values.
- Applying filters after retrieving top k so the right documents were never fetched.
- Planning many steps for simple single source questions.
- Never comparing the planner with a simple default search.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a small source catalogue and structured plans and code enforced security values. Teams add a fallback search when a filtered step returns nothing and evaluate recall at k with and without the planner.

### 10.2 Optimization techniques

Cache plans for common question patterns. Run independent steps in parallel. Use rules for the easy decisions and the model only for complex questions.

### 10.3 Performance recommendations

Log the plan and the result count of each step. Steps that often return zero results point to bad filters or missing data.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain's self-query retriever uses a model to write a structured query with metadata filters for vector stores such as Chroma and Qdrant and Pinecone. It is a widely used building block for retrieval planning.

### 11.2 LlamaIndex

LlamaIndex offers auto retrieval which infers metadata filters from a question and a sub question query engine which splits a question and sends each part to the right index.

### 11.3 Adaptive-RAG

Adaptive-RAG (Jeong and colleagues NAACL 2024) showed that classifying question complexity first and then choosing no retrieval or single step or multi step retrieval gave a better balance of accuracy and cost than always using one strategy.

### 11.4 IRCoT

IRCoT (Trivedi and colleagues 2023) interleaves retrieval with chain of thought reasoning so each reasoning step decides the next search. It improved multi step question answering over one shot retrieval.

### 11.5 Microsoft

Azure AI Search added agentic retrieval in 2025 where a model breaks a conversation into focused subqueries and runs them in parallel against the index before merging results.

### 11.6 Elastic

Elasticsearch supports filtered and hybrid search with keyword and vector scoring in one query so a planner can choose filters and methods per step without separate systems.

### 11.7 Production architecture

A typical production design has a planner node that writes structured retrieval steps and an executor that runs them in parallel with code enforced filters and access rules. A fallback broad search catches empty results and every step is logged with its result count.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an HR assistant that plans retrieval across a leave database and year tagged policy documents.

### 12.2 Step-by-step implementation

1. Load a few policy documents with year metadata and a small leave table in SQLite.
2. Write the rule planner from 6.1 and the model planner from 6.2.
3. Implement the executor from section 7 with a fallback broad search for empty results.
4. Write twenty questions that need the database or a specific year or no retrieval at all.
5. Measure whether the correct evidence was retrieved with the planner and with a single default search.
6. Inspect every question where the planner was worse and fix the source descriptions.

### 12.3 Production-ready approach

A production ready version keeps the source catalogue in configuration and enforces access rules in the executor. It runs steps in parallel and falls back to a broad search when a filtered step is empty. It reports retrieval recall per question type.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a filter that silently removes everything such as a year stored as a string in the index and an integer in the plan. Another is the planner inventing a source name that the executor quietly ignores.

### 13.2 Debugging techniques

When evidence is wrong print the plan and the result count of each step. Check filters first and then the method and then the query wording. Run the same step without filters to see if the document exists at all.

### 13.3 Monitoring

Monitor how often each source and method is chosen and the share of steps that return nothing and the share of questions that need the fallback.

### 13.4 Logging

Log the question and the full plan and each step's result ids. These logs make it easy to replay a plan after fixing an index or a filter.

### 13.5 Security

Enforce user scope and access rules in the executor for every source. The planner can suggest what to search but must never decide whose data can be read.

### 13.6 Cost optimization

Skip retrieval for questions that do not need it. Use rules before model calls. Cache plans and results for repeated questions.

---

## 14. Summary

### 14.1 Key takeaways

- Retrieval planning decides sources and methods and queries and filters and result counts before searching.
- It also decides when no retrieval is needed.
- Code enforces security values and validates the plan before running it.

### 14.2 Important points to remember

- Use filters during search not after it.
- Keep a fallback broad search for empty results.
- Measure retrieval recall with and without the planner.
- The next lesson covers function calling which is how an agent runs each retrieval step as a typed tool call.

### 14.3 Quick revision

Retrieval planning turns a question into concrete retrieval steps with the right source and method and filters for each piece of information. It skips retrieval when it is not needed and runs independent steps in parallel. The next lesson covers function calling which is the mechanism an agent uses to run these steps as tool calls.

