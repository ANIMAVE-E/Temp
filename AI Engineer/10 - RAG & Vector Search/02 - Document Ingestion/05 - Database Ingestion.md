# Database Ingestion

*AI Engineer › RAG & Vector Search › Document Ingestion* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/database-ingestion

Earlier lessons in this module covered unstructured sources such as web pages and PDF files. This lesson covers database ingestion which pulls structured records directly out of a database to feed a RAG system.

![Database records pulled into the RAG pipeline ready to be chunked and indexed](../images/database-ingestion/1785844612629-980559448.png)

*This is exactly what database ingestion does: it brings structured records from a database into the RAG pipeline.*

---

## 1. Introduction

### 1.1 What is it?

Database ingestion reads rows from a database table (or the result of a join across tables) and turns each record into a text document with metadata. A RAG system can then chunk embed and retrieve those documents like any other source.

The key idea is that a language model and an embedding model both read text. A row such as (42 | Refund Policy | Refunds are processed within 7 working days) means little on its own. Written as "Refund Policy: Refunds are processed within 7 working days." it becomes something a retriever can match to the question "How long does a refund take?".

### 1.2 Why does it exist?

A large share of company knowledge lives in databases rather than files. Product catalogues FAQ tables support tickets HR policies and order rules usually sit in PostgreSQL MySQL SQL Server or MongoDB. Database ingestion exists to bring that knowledge into the retrieval index in a controlled way so the assistant can quote it.

### 1.3 Why should you learn it?

Almost every real RAG project at an Indian product company or IT services firm touches at least one database. Knowing how to pick the right columns turn rows into readable text keep personal data out and sync only changed rows is what separates a demo from a system you can actually run in production.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A spreadsheet full of neatly organized rows and columns is far easier to read accurately than a handwritten note since its structure is already clear and predictable. A database offers this same advantage making its structured data more reliable to extract than messier unstructured sources.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company stores product details customer records and support tickets in a database and wants their assistant to answer questions using this information. Database ingestion solves this by pulling relevant rows and converting them into text the assistant can retrieve.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without database ingestion a huge and often highly reliable source of organizational knowledge would remain locked away from a RAG system entirely.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Row | A single record in a database table |
| Query | A request that selects specific rows or fields from a database |
| Structured data | Data organized into clear predictable fields unlike free-form text |
| Parameterised query | A query where values are passed separately (for example with ?) so user input can never change the SQL itself |
| Row template | The pattern that turns one row into text such as "Title: content" |
| Watermark | A stored value such as the last updated_at seen which tells the next run where to continue |
| Change data capture (CDC) | Reading the database change log to learn exactly which rows were inserted updated or deleted |

### 3.2 Fundamental principles

A relational database gets queried to select relevant rows. These rows convert into text documents leaving them ready for the chunking and embedding steps covered later in this category.

![A relational database being queried to select rows converting them into text documents ready for chunking and embedding](../images/database-ingestion/1785785691681-647601887.png)

*This conversion from structured database rows into plain text is exactly what makes database content usable within a RAG system.*

### 3.3 Important components

- A database connection allowing queries to run against the stored data.
- A query selecting exactly which rows and fields are relevant to ingest.
- A formatting step converting structured rows into readable natural text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Connect to the target database.
> - Write a query selecting the specific rows and fields relevant to the RAG system.
> - Convert each returned row into a readable text document.
> - Pass these documents forward into the rest of the ingestion pipeline.

### 4.2 Internal processing

A row like id 42 with title Refund Policy and its content field gets formatted into a readable sentence. The text part holds what the user may ask about. The id and dates go into metadata so they can be used for filtering citations and updates without cluttering the embedded text.

![A database row with id name and content fields being formatted into a readable sentence starting with Refund Policy states that](../images/database-ingestion/1785785693228-892936868.png)

*This formatting step is exactly what turns a raw database row into something a language model can actually read and use naturally.*

Two choices matter most here. First decide the unit of a document. One row per document suits FAQs and policies. A join is better when meaning is split across tables such as a ticket and its replies. Second label the fields in the text (for example "Issue:" and "Resolution:") because labels help both the embedding model and the LLM understand which value is which.

### 4.3 Data flow

Rows flow out of the database through a query get reformatted into text and flow into the same chunking and embedding pipeline used for every other data source.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A structured source like a database has clear fields making extraction easy and reliable. An unstructured source like a PDF or web page needs more effort to extract properly.

![A structured database source having clear fields easy to extract reliably and an unstructured source like a PDF or web page needing more effort to extract](../images/database-ingestion/1785785695737-386484640.png)

*This reliability advantage is exactly why database ingestion tends to be more straightforward than the unstructured sources covered in earlier lessons.*

### 5.2 Component interaction

- Database ingestion is one source type in this module alongside web crawling and PDF parsing.
- Rows converted into text still flow through the same data cleaning and chunking steps covered later as any other source.
- API ingestion covered in the next lesson handles data reached through external services rather than direct database access.

### 5.3 Scalability considerations

A large database may need incremental ingestion tracking which rows have changed since the last run rather than reprocessing the entire table every time.

### 5.4 Where it fits in production

Production RAG systems commonly connect directly to internal databases keeping their retrievable knowledge synchronized with live operational data.

---

## 6. Examples

### 6.1 Beginner example

Querying a small FAQ table and converting each row into one question and answer document. Short rows like these usually need no further chunking.

```python
import sqlite3

connection = sqlite3.connect(":memory:")
connection.execute("CREATE TABLE faqs (question TEXT, answer TEXT)")
connection.executemany(
    "INSERT INTO faqs VALUES (?, ?)",
    [("How do I reset my password?", "Use the Forgot password link on the login page."),
     ("Do you offer EMI?", "Yes. EMI is available on orders above Rs 3000.")],
)

documents = [
    f"Question: {question}\nAnswer: {answer}"
    for question, answer in connection.execute("SELECT question, answer FROM faqs")
]
connection.close()
print(documents[1])
```

Output:

```text
Question: Do you offer EMI?
Answer: Yes. EMI is available on orders above Rs 3000.
```

### 6.2 Intermediate example

Ingesting a support ticket table. Only resolved tickets with a written resolution are useful for answers and the customer phone column must never reach the index. Rows are read in batches with fetchmany so a table with millions of tickets does not load into memory at once.

```python
import sqlite3

connection = sqlite3.connect(":memory:")
connection.executescript("""
    CREATE TABLE tickets (id INTEGER PRIMARY KEY, subject TEXT, resolution TEXT,
                          customer_phone TEXT, status TEXT, closed_at TEXT);
    INSERT INTO tickets VALUES
        (101, 'UPI payment failed but money debited', 'Auto refund within 48 hours from the bank side.', '98xxxxxx01', 'resolved', '2026-11-02'),
        (102, 'App crashes on login', NULL, '98xxxxxx02', 'open', NULL),
        (103, 'Wrong size delivered', 'Free exchange pickup booked from the orders page.', '98xxxxxx03', 'resolved', '2026-11-18');
""")

def fetch_in_batches(connection, batch_size=1000):
    cursor = connection.execute(
        "SELECT id, subject, resolution, closed_at FROM tickets "
        "WHERE status = ? AND resolution IS NOT NULL ORDER BY id",
        ("resolved",),
    )
    while True:
        rows = cursor.fetchmany(batch_size)
        if not rows:
            break
        yield from rows

documents = []
for ticket_id, subject, resolution, closed_at in fetch_in_batches(connection):
    documents.append({
        "text": f"Issue: {subject}\nResolution: {resolution}",
        "metadata": {"ticket_id": ticket_id, "closed_at": closed_at},
    })
connection.close()
print(len(documents), "tickets ingested")
print(documents[0]["text"])
```

Output:

```text
2 tickets ingested
Issue: UPI payment failed but money debited
Resolution: Auto refund within 48 hours from the bank side.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Customer support assistants commonly ingest a company's ticket history database directly letting the assistant retrieve and reference how similar issues were resolved in the past.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It builds a small in memory SQLite table so it runs as shown then ingests only the safe columns as text plus metadata.

```python
import sqlite3

def create_sample_db():
    connection = sqlite3.connect(":memory:")
    connection.executescript("""
        CREATE TABLE policies (
            id INTEGER PRIMARY KEY,
            title TEXT,
            content TEXT,
            internal_note TEXT,
            updated_at TEXT
        );
        INSERT INTO policies VALUES
            (1, 'Refund Policy', 'Refunds are processed within 7 working days.', 'Escalate to Priya', '2026-11-01'),
            (2, 'Shipping Policy', 'Orders above Rs 499 ship free across India.', 'Courier contract ends March', '2026-11-20');
    """)
    return connection

def ingest_from_database(connection):
    connection.row_factory = sqlite3.Row
    rows = connection.execute(
        "SELECT id, title, content, updated_at FROM policies ORDER BY id"
    )
    documents = []
    for row in rows:
        documents.append({
            "text": f"{row['title']}: {row['content']}",
            "metadata": {"source": "policies", "row_id": row["id"], "updated_at": row["updated_at"]},
        })
    return documents

connection = create_sample_db()
docs = ingest_from_database(connection)
connection.close()
for doc in docs:
    print(doc["text"])
print(docs[0]["metadata"])
```

Output:

```text
Refund Policy: Refunds are processed within 7 working days.
Shipping Policy: Orders above Rs 499 ship free across India.
{'source': 'policies', 'row_id': 1, 'updated_at': '2026-11-01'}
```

### 7.2 Code explanation

- The original code connected to a company.db file that does not exist so it could not run. This version creates the table in memory first.
- The SELECT names the exact columns needed. The internal_note column is never read so it can never leak into retrieval.
- sqlite3.Row lets the code read columns by name which is safer than unpacking positions when the table changes.
- Each document keeps the readable text separate from metadata. The row id and updated_at are what later lessons on metadata extraction and incremental ingestion rely on.

### 7.3 Best coding practices

- Select only the fields actually relevant for retrieval avoiding unnecessary or sensitive columns. Avoid SELECT *.
- Format rows into natural readable text rather than passing raw field values directly.
- Pass values with parameters (? in sqlite3 or %s in psycopg) and never build SQL with f-strings.
- Read large tables in batches with fetchmany or a server side cursor instead of fetchall.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- SQLAlchemy providing one interface for PostgreSQL MySQL SQL Server SQLite and many other databases.
- Driver libraries such as psycopg for PostgreSQL and pymongo for MongoDB when you want direct control.
- LangChain (SQLDatabaseLoader in langchain-community) and LlamaIndex (DatabaseReader) offering ready made loaders that run a query and return documents.

### 8.2 Frameworks

Most RAG frameworks provide dedicated connectors for popular database systems simplifying the ingestion setup.

### 8.3 Tools

Change data capture tools such as Debezium read the database change log (the PostgreSQL WAL or the MySQL binlog) and emit an event for every inserted updated or deleted row. This supports efficient incremental ingestion without scanning the table.

### 8.4 When to use each

Use direct database ingestion when the knowledge is mostly text stored in columns such as policies descriptions and ticket resolutions. When users ask for exact numbers such as "How many orders shipped yesterday?" embedding rows is the wrong tool. Those questions are better answered by running a real SQL query at question time (text to SQL) which is covered later in the course.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Structured data extracts reliably since fields are already clearly defined.
- Databases often hold an organization's most current and authoritative information.

### 9.2 Drawbacks

- Poorly designed queries can pull irrelevant or excessive data.
- Converting structured rows into natural readable text requires careful formatting choices.

### 9.3 Trade-offs

Checking whether a row changed since the last ingestion lets a system re-ingest only what actually needs updating skipping rows that are already current.

![A database row being checked for whether it changed since last ingestion re-ingesting if yes and skipping if already up to date](../images/database-ingestion/1785785697649-221272557.png)

*This kind of change tracking is exactly what keeps database ingestion efficient at scale avoiding unnecessary reprocessing.*

### 9.4 Common mistakes

- Ingesting sensitive fields that should never be exposed through retrieval.
- Reprocessing an entire large table on every run instead of tracking and ingesting only changed rows.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice carefully selects which database fields are safe and useful to expose through retrieval rather than ingesting entire tables blindly.

### 10.2 Optimization techniques

Track row-level changes to support efficient incremental ingestion rather than reprocessing everything on every run.

### 10.3 Performance recommendations

Run ingestion queries against a read replica when one exists so heavy reads do not slow down the live application. Order by the primary key and read in batches. Make sure the column used for change tracking (such as updated_at) is indexed or every incremental run turns into a full table scan.

---

## 11. Real Company Usage

### 11.1 Microsoft

Azure AI Search provides indexers that pull rows from Azure SQL Database and Azure Cosmos DB on a schedule. For Azure SQL they can use the database change tracking feature or a high water mark column so each run picks up only changed rows.

### 11.2 Google

Vertex AI Search on Google Cloud can build a search data store directly from BigQuery tables which is a managed form of database ingestion.

### 11.3 Amazon

Amazon Bedrock Knowledge Bases can connect to structured data stores such as Amazon Redshift. Instead of embedding every row they turn a natural language question into SQL which shows the trade-off described in section 8.4.

### 11.4 Open source

Debezium is a widely used open source change data capture platform. Teams pair it with Kafka to stream row changes from PostgreSQL or MySQL into the pipeline that updates their vector index.

### 11.5 Production architecture

A typical production system runs a scheduled job (or a CDC stream) against a read replica. It selects approved columns turns rows into text plus metadata and upserts the documents into the vector store keyed by table name and row id.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small database ingestion pipeline that converts rows from a sample table into retrievable text documents.

### 12.2 Step-by-step implementation

1. Create a small sample database table with a few relevant rows.
2. Write a query to select the relevant fields from this table.
3. Convert each returned row into a natural readable text document.
4. Confirm the resulting documents are ready to pass into chunking and embedding.

### 12.3 Production-ready approach

A production-ready approach tracks changed rows for efficient incremental ingestion and carefully filters which fields get exposed through retrieval.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally ingesting sensitive fields like internal notes or personal data that should never be retrievable.

### 13.2 Debugging techniques

If retrieval surfaces unexpected or inappropriate content check exactly which database fields the ingestion query actually selected.

### 13.3 Monitoring

Monitor ingestion job success and row counts watching for unexpected drops or spikes that could signal a query or connection issue.

### 13.4 Logging

Log the query and row count for each ingestion run supporting easier auditing and debugging later.

### 13.5 Security

Connect with a read only database user that can see only the tables and columns being ingested. Mask or drop personal data such as phone numbers Aadhaar numbers and email addresses before anything is embedded. If different users may see different rows store an access field (such as team or region) in metadata and filter on it at retrieval time.

### 13.6 Cost optimization

Use incremental ingestion based on row changes avoiding the cost of reprocessing an entire large table on every run.

---

## 14. Summary

### 14.1 Key takeaways

- Database ingestion pulls structured rows and converts them into retrievable text documents.
- Structured data is generally easier and more reliable to extract than unstructured sources.
- Incremental ingestion tracking changed rows keeps this process efficient at scale.

### 14.2 Important points to remember

- Carefully select which fields are safe and relevant to expose through retrieval.
- Format rows into natural readable text rather than raw field values.
- The next lesson covers API ingestion pulling data from external services.

### 14.3 Quick revision

Database ingestion pulls structured rows out of a database and converts them into readable text documents benefiting from the reliability of already well-organized data. The next lesson covers API ingestion a related technique for pulling data from external services rather than directly from a database.

