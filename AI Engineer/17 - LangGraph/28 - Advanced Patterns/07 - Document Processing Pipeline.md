# Document Processing Pipeline

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/document-processing-pipeline

The previous topic Code Generation Pipeline was a capstone for writing and checking code. This topic is a capstone for a very different job. You take a real unstructured document such as a PDF invoice and turn it into a clean structured record in a database. To do that you wire together three things you already built in this course. Document loading and chunking from Module 18. Structured extraction with Pydantic from Module 19. Storage choices from Module 22.

This pattern shows up in almost every business that handles paper. Invoices from vendors. Purchase orders. Rental agreements. Resumes. Bank statements. Each one arrives as a file that a person has to read before anyone can search it filter it or total it. A Document Processing Pipeline does that reading for them and hands the uncertain cases to a person instead of guessing.

![Document Processing Pipeline load chunk extract store a complete document capstone agent](../images/document-processing-pipeline/1786095802055-392496987.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine the accounts team of a mid sized distributor in Pune. Around 400 vendor invoices arrive every week as PDFs on email. Two people spend most of their week copying the vendor name invoice number total and due date into a spreadsheet. A Document Processing Pipeline loads each PDF and asks the model for exactly those fields through a Pydantic schema. It stores each valid record in MongoDB and pushes anything it cannot read cleanly into a small review queue. The team now checks a handful of flagged invoices a day instead of typing every single one.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Documents arrive as unstructured files but the business needs structured fields. Copying those fields by hand is slow and error prone. A single wrong digit in an amount or a wrong due date leads to late fees or double payments. The work also grows linearly with volume so every new vendor means more manual hours.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An LLM can read messy layouts that rule based parsers struggle with. On its own though it can return a wrong field or a badly formatted date. The pipeline wraps the model with a schema that defines the output and validation that rejects bad records. A review path catches failures. That combination is what makes automated extraction safe enough to trust with real money.

---

## 2. Core Concepts

### 2.1 Loading and chunking from Module 18

Loading turns a file into plain text. A text based PDF can be read with a library such as pypdf. A scanned PDF is just an image of a page so it needs OCR first or a multimodal model that reads images. Chunking splits long text into smaller pieces. A two page invoice fits easily in one model call so it needs no chunking. A sixty page contract may not fit or may bury the key clause in the middle. For such documents you split the text and run extraction per chunk then merge the results.

### 2.2 Structured extraction from Module 19

A Pydantic schema lists the exact fields the business needs along with their types. For an invoice that means vendor invoice number amount currency and due date. Passing the schema to with_structured_output makes the model return an object of that class instead of free text. Field descriptions matter here because the model reads them as instructions. A description like Due date as YYYY-MM-DD removes a whole class of date format problems.

### 2.3 Choosing storage from Module 22

Pick storage based on how consistent your fields are. If every document type produces the same columns PostgreSQL gives you strong typing and easy reporting. If each document type has a different set of fields MongoDB lets you store them without schema migrations. Many teams keep the original file in object storage such as S3 and store only its path next to the extracted record. That way a reviewer can always open the source.

### 2.4 Validating before storing

Validation is the gate between the model and your database. Pydantic checks types and simple rules such as amount greater than zero or a date pattern. This is the same idea as output filtering in Module 25 applied to data instead of user facing text. A record that fails validation should never reach the main table.

### 2.5 Safe re-runs and a review queue

Pipelines get re-run after crashes and the same invoice often arrives twice. Writing with an upsert keyed on vendor and invoice number keeps one record per invoice instead of duplicates. Documents that fail extraction go to a review queue with the error attached. A person fixes them and the queue also tells you which layouts your prompt or schema handles badly.

| Stage | Built In | What can go wrong |
|---|---|---|
| Loading the document | Module 18 RAG Integration | Scanned pages give empty text without OCR |
| Chunking long documents | Module 18 RAG Integration | Fields split across chunks need merging |
| Extracting structured fields | Module 19 Structured Output | Wrong field or wrong date format |
| Validating and routing | Module 19 and Module 5 Conditional Routing | Bad records stored if this step is skipped |
| Storing the record | Module 22 Persistence | Duplicates when the same file is processed twice |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Document Processing Pipeline**
> 
> - Load the raw file and convert it to text using OCR for scanned pages.
> - Chunk the text only if the document is too long for one model call.
> - Extract the needed fields with with_structured_output and a Pydantic schema.
> - Route on the result. A valid record goes to storage and a failed one goes to the review queue.
> - Store the record with an upsert so re-runs never create duplicates.

![A document uploaded loaded and chunked structured fields extracted then stored in MongoDB or files](../images/document-processing-pipeline/1786095804013-223558226.png)

---

## 4. Architecture & System Design

### 4.1 A mostly linear pipeline with one branch

Unlike the looping patterns earlier in this module such as the Reflection Agent this capstone has no revision cycle. Load feeds extract through normal edges from Module 4. After extraction one conditional edge from Module 5 sends the document either to store or to review. Both paths end the run. Each document is one independent graph run so you can process many invoices at once with graph.batch or a job queue as covered in Module 27.

The state carries only what the next node needs. The file path. The loaded text. The extracted fields. An error message if extraction failed. A final status. Keeping the state small also keeps checkpoints small if you add a checkpointer from Module 11 to resume after a crash.

---

## 5. Examples

### 5.1 A simple example

Before extraction you need text in pieces the model can handle. This example builds a long contract like text and splits it with RecursiveCharacterTextSplitter from the langchain_text_splitters package.

```python
from langchain_text_splitters import RecursiveCharacterTextSplitter

contract = "\n\n".join(
    f"Clause {n}. The supplier shall deliver item batch {n} within 30 days of the purchase order "
    f"and the buyer shall pay within 45 days of a valid invoice for batch {n}."
    for n in range(1, 41)
)

splitter = RecursiveCharacterTextSplitter(chunk_size=1000, chunk_overlap=100)
chunks = splitter.split_text(contract)

print(f"Characters in document: {len(contract)}")
print(f"Chunks created: {len(chunks)}")
print(f"First chunk starts with: {chunks[0][:40]}")

# Output:
# Characters in document: 6451
# Chunks created: 7
# First chunk starts with: Clause 1. The supplier shall deliver ite

```

A contract of about 6,400 characters becomes 7 overlapping chunks. A short invoice would come back as a single chunk which is why most invoice pipelines skip this step.

### 5.2 A slightly bigger example

The Pydantic schema is also your validation layer. This example checks one good record and one bad record without calling any model so you can see exactly what gets rejected.

```python
from pydantic import BaseModel, Field, ValidationError

class InvoiceData(BaseModel):
    vendor: str = Field(description="Company that issued the invoice")
    invoice_number: str = Field(description="Invoice number as printed")
    amount: float = Field(gt=0, description="Total amount payable")
    currency: str = Field(description="Three letter currency code such as INR")
    due_date: str = Field(pattern=r"^\d{4}-\d{2}-\d{2}$", description="Due date as YYYY-MM-DD")

good = {"vendor": "Sharma Traders", "invoice_number": "ST-2291", "amount": 48500.0,
        "currency": "INR", "due_date": "2026-12-15"}
bad = {"vendor": "Sharma Traders", "invoice_number": "ST-2292", "amount": -10,
       "currency": "INR", "due_date": "20 Dec 2026"}

print(InvoiceData.model_validate(good).model_dump())

try:
    InvoiceData.model_validate(bad)
except ValidationError as err:
    for e in err.errors():
        print(e["loc"][0], "->", e["msg"])

# Output:
# {'vendor': 'Sharma Traders', 'invoice_number': 'ST-2291', 'amount': 48500.0, 'currency': 'INR', 'due_date': '2026-12-15'}
# amount -> Input should be greater than 0
# due_date -> String should match pattern '^\d{4}-\d{2}-\d{2}$'

```

The negative amount and the date written as 20 Dec 2026 are both caught before anything reaches the database. In the full pipeline this is the point where a document is routed to review.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A legal operations team can run every incoming vendor contract through the same pipeline. The schema asks for the parties the effective date the renewal date and the notice period. Each record lands in MongoDB with a link to the original file in S3. Contracts with a missing renewal date go to the review queue. The team can then answer a question like which contracts renew next month with one database query instead of reading folders of PDFs.

---

## 6. Code Implementation

The core of the pipeline is one function. It extracts the invoice fields with a schema and stores the validated record.

```python
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from pymongo import MongoClient

db = MongoClient("mongodb://localhost:27017")["documents"]

class InvoiceData(BaseModel):
    vendor: str = Field(description="Company that issued the invoice")
    invoice_number: str = Field(description="Invoice number as printed")
    amount: float = Field(gt=0, description="Total amount payable")
    currency: str = Field(description="Three letter currency code such as INR")
    due_date: str = Field(pattern=r"^\d{4}-\d{2}-\d{2}$", description="Due date as YYYY-MM-DD")

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
structured_model = model.with_structured_output(InvoiceData)

def process_invoice(document_text: str) -> dict:
    extracted = structured_model.invoke(
        "Extract the invoice fields from this document.\n\n" + document_text
    )
    record = extracted.model_dump()
    db.invoices.insert_one(dict(record))
    return record

```

Two details matter here. model_dump is the Pydantic v2 method and replaces the old dict method which is deprecated. insert_one adds an _id field to the dictionary you pass in so the code inserts a copy and returns the clean record to the caller.

---

## 7. Libraries & Ecosystem

- pypdf for reading text from text based PDF files.
- An OCR tool such as Tesseract through pytesseract for scanned pages or a multimodal model that reads page images directly.
- langchain_text_splitters for RecursiveCharacterTextSplitter when documents are long.
- pydantic for the extraction schema and its validation rules.
- langchain_openai or any chat model integration that supports with_structured_output.
- pymongo or a PostgreSQL driver for storing the final records.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes repetitive manual data entry for high volume document types.
- Turns files that nobody can search into structured data you can query and total.
- Handles varied layouts better than fixed rule based parsers because the model reads the page like a person.
- The review queue keeps humans in charge of the uncertain cases.

### 8.2 Limitations

- Accuracy depends on input quality. Poor scans and handwritten notes reduce extraction quality.
- Every document costs at least one model call so cost grows with volume.
- The model can still return a valid looking but wrong value such as the subtotal instead of the total. Schema validation cannot catch that so spot checks are still needed.
- Very long documents need chunking and a merge step which adds complexity.

### 8.3 Alternatives to consider

Managed document AI services such as Amazon Textract and Azure AI Document Intelligence offer prebuilt invoice and receipt extraction. They can be cheaper and more predictable for standard forms. An LLM pipeline is more flexible for unusual layouts and custom fields. If your task is automating a whole business process with many steps rather than reading individual documents look at the next topic Workflow Automation.

---

## 9. Best Practices

- Write clear field descriptions in the schema including the exact format you expect for dates and currency.
- Set temperature to 0 for extraction so the same document gives the same answer.
- Validate every record before storing and send failures to a review queue with the error message.
- Use an upsert keyed on a natural identifier such as vendor plus invoice number so re-runs stay safe.
- Keep the original file and store its path with the record for audits.

---

## 10. Real Company Usage

Document extraction is common enough that every major cloud sells it as a managed service. Amazon Textract Azure AI Document Intelligence and Google Cloud Document AI all ship prebuilt models for invoices and receipts.

Finance legal and HR teams use this pattern for invoices contracts and resumes. The usual design matches this lesson. A schema per document type. Automatic validation. A human review queue for anything the system is unsure about.

Teams also keep the source file and the extracted record linked. Auditors and reviewers can then compare the two whenever a value looks wrong.

---

## 11. Hands-on Project

Here is a complete graph that loads an invoice file extracts the fields validates them through the schema and then either stores the record or sends the document to review. It needs an OpenAI API key a local MongoDB server and pypdf installed if you want to load PDF files.

```python
from pathlib import Path
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from pymongo import MongoClient

class InvoiceData(BaseModel):
    vendor: str = Field(description="Company that issued the invoice")
    invoice_number: str = Field(description="Invoice number as printed")
    amount: float = Field(gt=0, description="Total amount payable")
    currency: str = Field(description="Three letter currency code such as INR")
    due_date: str = Field(pattern=r"^\d{4}-\d{2}-\d{2}$", description="Due date as YYYY-MM-DD")

class State(TypedDict, total=False):
    path: str
    text: str
    extracted: dict
    error: str
    status: str

db = MongoClient("mongodb://localhost:27017")["documents"]
model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
extractor = model.with_structured_output(InvoiceData, include_raw=True)

def load_node(state: State) -> dict:
    path = Path(state["path"])
    if path.suffix.lower() == ".pdf":
        from pypdf import PdfReader
        text = "\n".join(page.extract_text() or "" for page in PdfReader(path).pages)
    else:
        text = path.read_text(encoding="utf-8")
    return {"text": text}

def extract_node(state: State) -> dict:
    prompt = (
        "Extract the invoice fields from this document. "
        "Write the due date as YYYY-MM-DD and the currency as a 3 letter code.\n\n"
        + state["text"]
    )
    out = extractor.invoke(prompt)
    if out["parsing_error"] is not None:
        return {"extracted": {}, "error": str(out["parsing_error"])}
    return {"extracted": out["parsed"].model_dump(), "error": ""}

def route_after_extract(state: State) -> str:
    return "review" if state["error"] else "store"

def store_node(state: State) -> dict:
    record = {**state["extracted"], "source_file": state["path"]}
    key = {"vendor": record["vendor"], "invoice_number": record["invoice_number"]}
    db.invoices.update_one(key, {"$set": record}, upsert=True)
    return {"status": "stored"}

def review_node(state: State) -> dict:
    db.review_queue.insert_one({"source_file": state["path"], "error": state["error"]})
    return {"status": "sent to manual review"}

builder = StateGraph(State)
builder.add_node("load", load_node)
builder.add_node("extract", extract_node)
builder.add_node("store", store_node)
builder.add_node("review", review_node)
builder.add_edge(START, "load")
builder.add_edge("load", "extract")
builder.add_conditional_edges("extract", route_after_extract, ["store", "review"])
builder.add_edge("store", END)
builder.add_edge("review", END)
graph = builder.compile()

Path("invoice_st2291.txt").write_text(
    "TAX INVOICE\nSharma Traders Pvt Ltd\nInvoice No: ST-2291\n"
    "Total payable: Rs 48,500.00\nDue date: 15 December 2026\n",
    encoding="utf-8",
)
result = graph.invoke({"path": "invoice_st2291.txt"})
print(result["status"])
print(result["extracted"])

```

include_raw=True makes with_structured_output return a dictionary with raw parsed and parsing_error keys instead of raising an exception. That is what lets the graph route a bad extraction to review. For the sample invoice the run should print stored followed by the extracted record with vendor Sharma Traders Pvt Ltd amount 48500.0 currency INR and due date 2026-12-15. Try changing the file so the total is missing and watch the document land in the review_queue collection instead.

---

## 12. Production Tips & Debugging

- Check the length of the loaded text first. Empty text from a PDF almost always means a scanned file that needs OCR.
- Log the parsing error and the source file for every failed extraction so you can spot layouts the schema handles badly.
- Compare a small sample of stored records against the source files each week to catch values that are valid but wrong.
- Track cost per document and the share of documents sent to review as your two main health metrics.

> **Common mistake**
> 
> Storing every extraction without validation. One badly scanned invoice can then put a negative amount or an unreadable date into a table that finance reports depend on. Always validate first and route failures to review.

---

## 13. Summary

A Document Processing Pipeline loads a document extracts the fields the business needs through a Pydantic schema validates them and stores clean records while sending failures to a human review queue.

- It reuses document loading from Module 18 structured output from Module 19 and storage from Module 22.
- Validation before storage and an upsert key keep the database clean and safe to re-run.
- include_raw=True plus a conditional edge turns extraction failures into review tasks instead of crashes.
- The next topic Workflow Automation applies a similar capstone structure to a whole business process rather than a single document.

