# MongoDB

*AI Engineer › LangGraph › Persistence* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/mongodb

SQLite and PostgreSQL store data in tables with fixed columns. MongoDB stores documents. Each document is a JSON-like record and two documents in the same collection can have different fields. That suits the varied output an AI agent often produces such as the Module 19 structured extractions where an invoice and a resume have nothing in common.

LangGraph also has a MongoDB checkpointer called MongoDBSaver. This topic shows it briefly but focuses on MongoDB for your application's own data. That is the data that does not fit neatly into the fixed schema PostgreSQL expects.

![MongoDB flexible document-shaped business records a natural fit for varied evolving agent output](../images/mongodb/1786091819279-536987395.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a fintech team in Mumbai that extracts data from uploaded documents using the Module 19 structured output pattern. An invoice gives vendor and GSTIN and total amount. A rent agreement gives landlord and tenant and monthly rent. A salary slip gives employer and gross pay. In PostgreSQL they needed either one wide table full of empty columns or a new table for every document type. In MongoDB each extraction is one document that holds exactly the fields its type produced.

### 1.2 The business problem

> 💡 **The business problem**
> 
> AI extracted data changes shape often. A new document type appears or the team adds a field to a Pydantic model. With a relational schema every change needs a migration before the agent can store results. That slows the team down.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> MongoDB accepts documents of different shapes in one collection. You can still index and query any field. Your Pydantic model becomes the schema and model_dump() turns it straight into a document.

---

## 2. Core Concepts

### 2.1 Documents over rigid rows

A MongoDB database holds collections and a collection holds documents. A document is stored as BSON which is a binary form of JSON with extra types such as dates and ObjectId. Every document gets a unique _id field. Documents can nest objects and arrays so one extraction with a list of line items stays one document.

### 2.2 A natural fit for Module 19 output

Module 19 used Pydantic models with with_structured_output. A validated Pydantic object turns into a plain dict with model_dump(). That dict can go straight into insert_one. Store the document type and a schema_version next to the data so you know which model produced it.

### 2.3 Querying by field not fixed schema

You query with a filter document. {"data.total_amount": {"$gt": 1000}} matches invoices over one thousand using dot notation into nested fields. Documents without that field simply do not match. Operators such as $exists find documents that have a field at all. Querying an array field with a single value matches any document whose array contains it.

### 2.4 Flexible does not mean schemaless

MongoDB lets you add a $jsonSchema validator to a collection so bad documents are rejected at write time. It also has indexes and multi document transactions. What it does not have is foreign keys. If your data has many stable relationships that must always stay consistent PostgreSQL from the previous topic is usually the better fit.

### 2.5 MongoDBSaver for checkpoints

The langgraph-checkpoint-mongodb package provides MongoDBSaver. You create it with MongoDBSaver(client) or the MongoDBSaver.from_conn_string context manager. By default it writes to a checkpoints collection and a checkpoint_writes collection in a database called checkpointing_db. You can pass db_name to keep checkpoints next to your own collections.

| Data shape | Best fit | Why |
|---|---|---|
| Fixed stable relational structure | PostgreSQL from the previous topic | Foreign keys and joins and strict columns |
| Varied or fast changing AI output | MongoDB this topic | Each document holds its own fields |
| Short lived counters and cache | Redis from the previous topic | In memory speed and TTL |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using MongoDB for flexible agent data**
> 
> - Define a Pydantic model for each kind of output as in Module 19.
> - Validate the model output and call model_dump() to get a dict.
> - Insert it with document_type and schema_version and created_at fields.
> - Create indexes on the fields you filter by such as document_type and data.total_amount.
> - Query with filter documents and dot notation. Keep data with strict relationships in PostgreSQL.

![PostgreSQL offering a fixed consistent relational schema versus MongoDB offering a flexible evolving document shape](../images/mongodb/1786091821285-280399228.png)

---

## 4. Architecture & System Design

### 4.1 Choosing the right storage shape

Pick the database by the shape of the data and not by habit. This is the same judgement you used in Module 2 when choosing between TypedDict and Pydantic and dataclass state. Many production apps use both. User accounts and billing live in PostgreSQL while extraction results and agent traces live in MongoDB.

### 4.2 Envelope plus data

A useful pattern is an envelope with fixed fields and a data field that varies. The envelope holds doc_id and document_type and schema_version and created_at and maybe user_id. Every document has these so you can index and filter them the same way. The data field holds whatever the model extracted. When you change a Pydantic model you bump schema_version so old and new documents can be told apart.

---

## 5. Examples

### 5.1 A simple example

Two Pydantic models with completely different fields are stored in one collection using the envelope pattern. It needs the pymongo package and a MongoDB server.

```python
from datetime import datetime, timezone
from pydantic import BaseModel
from pymongo import MongoClient

class InvoiceExtraction(BaseModel):
    vendor: str
    gstin: str
    total_amount: float

class ResumeExtraction(BaseModel):
    candidate: str
    years_experience: int
    skills: list[str]

client = MongoClient("mongodb://localhost:27017")
extractions = client["agent_data"]["extractions_v2"]
extractions.delete_many({})

outputs = [
    ("invoice", InvoiceExtraction(vendor="Sharma Traders", gstin="27AAPFU0939F1ZV", total_amount=11800.0)),
    ("resume", ResumeExtraction(candidate="Priya Nair", years_experience=4, skills=["Python", "LangGraph"])),
]
for doc_type, output in outputs:
    extractions.insert_one({
        "document_type": doc_type,
        "schema_version": 1,
        "created_at": datetime.now(timezone.utc),
        "data": output.model_dump(),
    })

for doc in extractions.find({}, {"_id": 0, "created_at": 0}):
    print(doc)
```

Output:

```text
{'document_type': 'invoice', 'schema_version': 1, 'data': {'vendor': 'Sharma Traders', 'gstin': '27AAPFU0939F1ZV', 'total_amount': 11800.0}}
{'document_type': 'resume', 'schema_version': 1, 'data': {'candidate': 'Priya Nair', 'years_experience': 4, 'skills': ['Python', 'LangGraph']}}
```

### 5.2 A slightly bigger example

Querying by fields that only some documents have. One invoice has a po_number and the others do not. The resume has a skills array. An index on document_type and data.total_amount keeps the main query fast.

```python
from pymongo import MongoClient, ASCENDING

client = MongoClient("mongodb://localhost:27017")
extractions = client["agent_data"]["extractions_v2"]
extractions.delete_many({})
extractions.insert_many([
    {"document_type": "invoice", "data": {"vendor": "Sharma Traders", "total_amount": 11800.0}},
    {"document_type": "invoice", "data": {"vendor": "Mehta Foods", "total_amount": 450.0}},
    {"document_type": "invoice", "data": {"vendor": "Rao Steel", "total_amount": 96000.0, "po_number": "PO-7781"}},
    {"document_type": "resume", "data": {"candidate": "Priya Nair", "skills": ["Python", "LangGraph"]}},
])
extractions.create_index([("document_type", ASCENDING), ("data.total_amount", ASCENDING)])

big = extractions.find(
    {"document_type": "invoice", "data.total_amount": {"$gt": 1000}},
    {"_id": 0, "data.vendor": 1, "data.total_amount": 1},
).sort("data.total_amount", -1)
for doc in big:
    print(doc["data"])

with_po = extractions.count_documents({"data.po_number": {"$exists": True}})
python_people = extractions.count_documents({"data.skills": "Python"})
print("Invoices with a PO number:", with_po)
print("Resumes listing Python:", python_people)
```

Output:

```text
{'vendor': 'Rao Steel', 'total_amount': 96000.0}
{'vendor': 'Sharma Traders', 'total_amount': 11800.0}
Invoices with a PO number: 1
Resumes listing Python: 1
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document processing pipeline reads invoices and contracts and resumes. Each type has its own Pydantic model and its own extraction node. All results go into one extractions collection with the envelope fields. The analytics team filters by document_type and then by the fields that type has. A $jsonSchema validator makes sure every document has document_type and schema_version and data.

---

## 6. Code Implementation

The smallest version. Two records with different fields go into one collection. update_one with upsert=True keyed on doc_id makes the script safe to run again without creating duplicates.

```python
from pymongo import MongoClient

client = MongoClient("mongodb://localhost:27017")
db = client["agent_data"]
extractions = db["extractions"]

records = [
    {"doc_id": "inv-2026-118", "document_type": "invoice", "total_amount": 1500.0, "vendor": "Acme Supplies"},
    {"doc_id": "cv-0042", "document_type": "resume", "years_experience": 5, "primary_skill": "Python"},
]
for record in records:
    extractions.update_one({"doc_id": record["doc_id"]}, {"$set": record}, upsert=True)

for doc in extractions.find({}, {"_id": 0}).sort("doc_id", 1):
    print(doc)
```

Output:

```text
{'doc_id': 'cv-0042', 'document_type': 'resume', 'years_experience': 5, 'primary_skill': 'Python'}
{'doc_id': 'inv-2026-118', 'document_type': 'invoice', 'total_amount': 1500.0, 'vendor': 'Acme Supplies'}
```

The projection {"_id": 0} hides the generated _id so the output stays readable.

---

## 7. Libraries & Ecosystem

- pymongo which is the official Python driver. It includes an async client AsyncMongoClient for async servers.
- langgraph-checkpoint-mongodb which provides MongoDBSaver for checkpoints.
- Pydantic from Module 19 to validate model output before it is stored.
- MongoDB Atlas the managed cloud service. It also offers vector search for RAG.
- mongomock for unit tests that need a fake in-memory MongoDB.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Different document types live in one collection without empty columns.
- A Pydantic model maps straight to a document with model_dump().
- Adding a field needs no migration.
- Scales out with sharding for very large collections.

### 8.2 Limitations

- No foreign keys so related data can drift out of sync.
- Without discipline inconsistent documents pile up. Use validation and schema_version.
- Joins across collections with $lookup are slower and clumsier than SQL joins.

### 8.3 Alternatives to consider

For large binary files such as PDFs and images and generated reports rather than structured records look at File Storage which is the next topic in this module.

---

## 9. Best Practices

- Choose MongoDB for varied or fast changing data and not as a default over PostgreSQL.
- Validate with Pydantic before storing and add a $jsonSchema validator for the envelope fields.
- Store document_type and schema_version and created_at on every document.
- Index the fields you filter and sort by.
- Use upserts keyed on your own id when a job may run twice.

---

## 10. Real Company Usage

MongoDB Atlas is widely used for AI applications because it combines document storage with vector search in one service. MongoDB and LangChain jointly maintain the langchain-mongodb and langgraph-checkpoint-mongodb packages.

Document processing and content extraction pipelines often store their results in a document database because the extracted fields vary by document type.

Many teams run PostgreSQL and MongoDB side by side. Each holds the data whose shape suits it.

---

## 11. Hands-on Project

This project is a LangGraph node that uses Module 19 structured output to extract a contract and store it in MongoDB. The same MongoDB client also backs MongoDBSaver so checkpoints and extractions live in one database. It calls the OpenAI API so you need an OPENAI_API_KEY and the langchain-openai package.

```python
from datetime import datetime, timezone
from typing import TypedDict
from pydantic import BaseModel, Field
from pymongo import MongoClient
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.mongodb import MongoDBSaver

client = MongoClient("mongodb://localhost:27017")
extractions = client["agent_data"]["extractions"]

class ContractExtraction(BaseModel):
    party_a: str = Field(description="The first party in the contract")
    party_b: str = Field(description="The second party in the contract")
    effective_date: str = Field(description="Effective date in YYYY-MM-DD format")

model = ChatOpenAI(model="gpt-5-mini")
structured_model = model.with_structured_output(ContractExtraction)

class State(TypedDict):
    doc_id: str
    document_text: str
    stored_id: str

def extract_and_store(state: State) -> dict:
    result = structured_model.invoke(state["document_text"])
    inserted = extractions.insert_one({
        "doc_id": state["doc_id"],
        "document_type": "contract",
        "schema_version": 1,
        "created_at": datetime.now(timezone.utc),
        "data": result.model_dump(),
    })
    return {"stored_id": str(inserted.inserted_id)}

builder = StateGraph(State)
builder.add_node("extract_and_store", extract_and_store)
builder.add_edge(START, "extract_and_store")
builder.add_edge("extract_and_store", END)

checkpointer = MongoDBSaver(client, db_name="agent_data")
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "contract-run-1"}}
result = graph.invoke(
    {
        "doc_id": "ctr-2026-007",
        "document_text": "This agreement is between Acme Corp and Beta Industries and takes effect on 1 January 2026.",
    },
    config,
)
saved = extractions.find_one({"doc_id": "ctr-2026-007"}, {"_id": 0, "created_at": 0})
print("Stored id:", result["stored_id"])
print("Retrieved:", saved)
print("Collections:", sorted(client["agent_data"].list_collection_names()))
```

The output will look like this. The stored id changes on every run and the date format depends on the model following the field description.

```text
Stored id: 6750f1c2a9e4b3d2c1a0f9e8
Retrieved: {'doc_id': 'ctr-2026-007', 'document_type': 'contract', 'schema_version': 1, 'data': {'party_a': 'Acme Corp', 'party_b': 'Beta Industries', 'effective_date': '2026-01-01'}}
Collections: ['checkpoint_writes', 'checkpoints', 'extractions']
```

Pydantic validated the model output before it reached MongoDB. find_one uses doc_id instead of just document_type so it returns this run's contract and not an older one. The collection list shows the checkpoint collections next to your own extractions.

---

## 12. Production Tips & Debugging

- Validate with Pydantic before storing so flexible documents stay consistent.
- Create indexes explicitly. Run explain() on slow queries to check an index is used.
- Store datetimes as timezone aware UTC values so they become proper BSON dates.
- Keep documents well below the 16 MB document size limit. Store large files elsewhere and keep only a link.
- Choose MongoDB on purpose based on the data shape and not by default.

> **Common mistake**
> 
> Storing raw model text or unvalidated JSON straight into MongoDB. One bad response with a missing field or a number stored as a string then sits in the collection and breaks queries later. Validate with the Module 19 Pydantic model first.

---

## 13. Summary

MongoDB stores documents whose fields can differ from one record to the next. That fits varied AI extraction results well.

- Pydantic models from Module 19 map straight to documents with model_dump().
- Use an envelope with document_type and schema_version and index the fields you query.
- Keep strongly related data in PostgreSQL and use MongoDBSaver if you also want checkpoints in MongoDB.
- The next topic File Storage covers large binary files rather than structured records.

