# Incremental Ingestion

*AI Engineer › RAG & Vector Search › Document Ingestion* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/incremental-ingestion

The previous lesson covered deduplication removing repeated or near-identical content. This final lesson of the Document Ingestion module covers incremental ingestion updating a knowledge base efficiently over time without reprocessing everything from scratch.

![A full corpus with only new or changed documents processed faster than reprocessing everything](../images/incremental-ingestion/1785844621630-464513681.png)

*This is exactly what incremental ingestion does: it processes only what actually changed instead of the entire corpus every time.*

---

## 1. Introduction

### 1.1 What is it?

Incremental ingestion updates a knowledge base by processing only what has changed added or been removed since the last ingestion run rather than reprocessing everything.

### 1.2 Why does it exist?

Incremental ingestion exists because reprocessing an entire large knowledge base every time even a small update happens is slow wasteful and simply impractical at scale.

### 1.3 Why should you learn it?

Every RAG system that lives longer than a demo faces the same question: how do new and edited documents reach the index and how do deleted ones leave it? Re-embedding a million chunks every night costs real money in embedding API calls and hours of compute. Getting change detection wrong is worse. The assistant keeps quoting a policy that was withdrawn last month.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Updating just the changed pages of a large reference book is far more practical than reprinting the entire book every time one detail changes. Incremental ingestion applies this same efficient targeted approach to updating a knowledge base.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's knowledge base has grown to millions of documents and reprocessing everything every night takes far too long and costs too much. Incremental ingestion solves this by updating only the documents that actually changed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without incremental ingestion keeping a large knowledge base current would become increasingly slow and expensive as the total amount of content grows.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Incremental ingestion | Processing only changed added or removed content since the last run |
| Change detection | Identifying exactly which documents are new updated or deleted |
| Watermark | The last modified time or id seen in the previous run. The next run asks only for items after it |
| Content hash | A fingerprint of the text used to confirm whether a document really changed |
| Ingestion state | A stored record per document of its hash and the ids of the chunks created from it |
| Full reingestion | Reprocessing every document from scratch regardless of what changed |

### 3.2 Fundamental principles

Full reingestion reprocesses every document that is slow and wasteful for large sources. Incremental ingestion processes only changes making it fast and efficient even at scale.

![Full reingestion reprocessing every document being slow and wasteful for large sources and incremental ingestion processing only changes being fast and efficient at scale](../images/incremental-ingestion/1785786230167-197957799.png)

*This efficiency difference is exactly why incremental ingestion becomes essential as a knowledge base grows large.*

### 3.3 Important components

- A change detection mechanism identifying exactly what has changed since the last ingestion run.
- A tracking system recording what state the knowledge base was in previously.
- An update process applying only the necessary additions replacements and removals.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Track the state of the knowledge base after each ingestion run like a timestamp or content hash per document.
> - On the next run compare the current source state against this tracked state.
> - Identify exactly which documents are new updated unchanged or deleted.
> - Apply only the necessary changes to the knowledge base skipping anything unchanged.

### 4.2 Internal processing

For each document incremental ingestion decides what to do: add a new document to the index replace an updated one skip an unchanged one entirely or remove a deleted one from the index.

![A document being added if new replaced if updated skipped if unchanged or removed if deleted](../images/incremental-ingestion/1785786231879-54711045.png)

*This decision process is exactly what keeps incremental ingestion targeted and efficient touching only what genuinely needs attention.*

An update is really a delete plus an add at chunk level. If a policy had three chunks and the new version splits into two then all three old chunks must be removed before the two new ones are added. Otherwise the old third chunk stays in the index and keeps being retrieved. This is why the ingestion state stores the chunk ids created from each document.

### 4.3 Data flow

Only changed added or deleted content flows through the ingestion pipeline on each incremental run while unchanged content simply gets skipped entirely.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A source system gets its last ingested timestamp or hash tracked. This tracked state gets compared against the current state identifying exactly what changed since the previous run.

![A source system having its last ingested timestamp or hash tracked compared against current state to identify exactly what changed](../images/incremental-ingestion/1785786233701-463082229.png)

*This tracking and comparison mechanism is exactly what allows incremental ingestion to know precisely what work actually needs doing.*

In practice two signals are combined. A cheap signal such as a modified timestamp an HTTP ETag or an API filter like updated_since narrows down candidates without downloading everything. A content hash then confirms a real change so a file that was only touched is not re-embedded. Deletions need their own signal because a deleted item never shows up as recently modified. Either compare the full list of current ids against the stored state or read a soft delete flag or change log from the source.

### 5.2 Component interaction

- Incremental ingestion applies to every data source type covered throughout this module from web pages and PDFs to databases and APIs.
- It works alongside deduplication covered in the previous lesson to keep the knowledge base both current and clean.
- Chunking covered in the next module only needs to process the specific documents incremental ingestion identifies as new or changed.
- A full reingestion is still needed when the embedding model or the chunking settings change because old and new vectors cannot be mixed.

### 5.3 Scalability considerations

Incremental ingestion is precisely what makes ingestion scale well over time since processing cost grows with the amount of actual change not the total size of the knowledge base.

### 5.4 Where it fits in production

Nearly every production RAG system relies on incremental ingestion to keep its knowledge base current without incurring the full cost of reprocessing everything regularly.

---

## 6. Examples

### 6.1 Beginner example

Using a timestamp watermark. Only files modified after the last run are picked up.

```python
from datetime import datetime

last_run = datetime(2026, 11, 28, 2, 0)
files = {
    "leave.md": datetime(2026, 11, 29, 10, 30),
    "travel.md": datetime(2026, 10, 2, 9, 0),
    "wfh.md": datetime(2026, 11, 28, 18, 45),
}
to_process = [name for name, modified in files.items() if modified > last_run]
print(to_process)
```

Output:

```text
['leave.md', 'wfh.md']
```

### 6.2 Intermediate example

LangChain ships an indexing API that does this bookkeeping for you. A record manager remembers a hash of every document it has written and with cleanup="incremental" it deletes the old version of any source that is re-indexed. In run 2 the travel document is skipped the old leave text is deleted and the new one is added.

```python
from langchain_core.documents import Document
from langchain_core.embeddings import DeterministicFakeEmbedding
from langchain_core.indexing import InMemoryRecordManager, index
from langchain_core.vectorstores import InMemoryVectorStore

record_manager = InMemoryRecordManager(namespace="hr-docs")
record_manager.create_schema()
vector_store = InMemoryVectorStore(DeterministicFakeEmbedding(size=8))

run_1 = [
    Document(page_content="Leave: 21 days a year.", metadata={"source": "leave.md"}),
    Document(page_content="Travel: claim within 30 days.", metadata={"source": "travel.md"}),
]
print(index(run_1, record_manager, vector_store, cleanup="incremental", source_id_key="source", key_encoder="sha256"))

run_2 = [
    Document(page_content="Leave: 24 days a year.", metadata={"source": "leave.md"}),
    Document(page_content="Travel: claim within 30 days.", metadata={"source": "travel.md"}),
]
print(index(run_2, record_manager, vector_store, cleanup="incremental", source_id_key="source", key_encoder="sha256"))
```

Output:

```text
{'num_added': 2, 'num_updated': 0, 'num_skipped': 0, 'num_deleted': 0}
{'num_added': 1, 'num_updated': 0, 'num_skipped': 1, 'num_deleted': 1}
```

DeterministicFakeEmbedding and InMemoryRecordManager keep the example offline. In production you would use a real embedding model and a persistent record manager such as SQLRecordManager. Note that cleanup="incremental" does not remove a source that disappears completely. A periodic run with cleanup="full" handles that.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise knowledge assistants run incremental ingestion jobs continuously keeping their retrieval knowledge current with document changes across the organization within minutes or hours rather than waiting for periodic full reprocessing.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It saves state to a JSON file between runs stores the chunk ids created for each document and on the second run adds wfh replaces leave (removing its stale second chunk) skips travel and deletes canteen.

```python
import hashlib
import json
from pathlib import Path
from tempfile import TemporaryDirectory

def content_hash(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()

def split_into_chunks(text):
    return [part.strip() for part in text.split("\n\n") if part.strip()]

def incremental_ingest(current_docs, state_file, index):
    previous = json.loads(state_file.read_text()) if state_file.exists() else {}
    report = {"new": [], "updated": [], "unchanged": [], "deleted": []}
    new_state = {}

    for doc_id, text in current_docs.items():
        digest = content_hash(text)
        old = previous.get(doc_id)
        if old and old["hash"] == digest:
            report["unchanged"].append(doc_id)
            new_state[doc_id] = old
            continue
        if old:
            for chunk_id in old["chunk_ids"]:
                index.pop(chunk_id, None)
        chunk_ids = []
        for n, chunk in enumerate(split_into_chunks(text)):
            chunk_id = f"{doc_id}#{n}"
            index[chunk_id] = chunk
            chunk_ids.append(chunk_id)
        report["updated" if old else "new"].append(doc_id)
        new_state[doc_id] = {"hash": digest, "chunk_ids": chunk_ids}

    for doc_id in previous.keys() - current_docs.keys():
        for chunk_id in previous[doc_id]["chunk_ids"]:
            index.pop(chunk_id, None)
        report["deleted"].append(doc_id)

    state_file.write_text(json.dumps(new_state))
    return report

with TemporaryDirectory() as folder:
    state_file = Path(folder) / "ingest_state.json"
    index = {}

    run_1 = {"leave": "Leave: 21 days a year.\n\nCarry forward up to 10 days.",
             "travel": "Claim travel within 30 days.",
             "canteen": "Canteen opens at 8 am."}
    print("run 1:", incremental_ingest(run_1, state_file, index))

    run_2 = {"leave": "Leave: 24 days a year.",
             "travel": "Claim travel within 30 days.",
             "wfh": "WFH allowed on Fridays."}
    print("run 2:", incremental_ingest(run_2, state_file, index))
    print(sorted(index))
```

Output:

```text
run 1: {'new': ['leave', 'travel', 'canteen'], 'updated': [], 'unchanged': [], 'deleted': []}
run 2: {'new': ['wfh'], 'updated': ['leave'], 'unchanged': ['travel'], 'deleted': ['canteen']}
['leave#0', 'travel#0', 'wfh#0']
```

### 7.2 Code explanation

- The original version compared against placeholder strings such as abc123hash so every existing document was always reported as updated. It also never saved the new state and never touched the index so it only listed changes.
- The state file stores a hash and the chunk ids for every document. It is written at the end of each run so the next run starts from it.
- An updated document first has all its old chunks removed. leave had two chunks in run 1 and one in run 2 and the final index has no leave#1.
- Deleted documents are found by comparing stored ids with current ids and their chunks are removed. A dictionary stands in for the vector store here. With a real store you would call its delete and upsert methods with the same ids.

### 7.3 Best coding practices

- Persist the tracked state reliably between ingestion runs since losing it forces an unnecessary full reprocessing.
- Handle deletions explicitly removing content from the knowledge base rather than just leaving it stale.
- Use stable chunk ids derived from the document id so old chunks can be found and deleted.
- Write the new state only after the index update succeeds so a failed run is retried instead of being marked done.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain indexing API (index with a record manager) for skip update and delete bookkeeping.
- LlamaIndex IngestionPipeline with a docstore which skips unchanged documents and can upsert and delete changed ones.
- Workflow orchestration tools like Airflow commonly used to schedule and manage incremental ingestion jobs.
- Change data capture tools such as Debezium helping detect database inserts updates and deletes efficiently.

### 8.2 Frameworks

Many RAG frameworks provide built-in support for tracking ingestion state and running incremental updates.

### 8.3 Tools

Monitoring dashboards help track how much content changes on each incremental ingestion run over time.

### 8.4 When to use each

Use incremental ingestion for any knowledge base expected to grow or change over time reserving full reingestion for rare major restructuring events.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically reduces the cost and time needed to keep a knowledge base current.
- Scales well even as the total size of a knowledge base grows very large.

### 9.2 Drawbacks

- Requires reliably tracking and persisting state between ingestion runs.
- Bugs in change detection can silently miss updates or deletions.

### 9.3 Trade-offs

A rarely changing source can run incremental ingestion on a longer schedule while a frequently changing source needs a shorter schedule to stay reasonably current.

![A rarely changing source running incremental ingestion on a longer schedule and a frequently changing source running it on a shorter schedule](../images/incremental-ingestion/1785786235354-619840729.png)

*Matching schedule frequency to how often a source actually changes avoids both stale data and unnecessary processing overhead.*

### 9.4 Common mistakes

- Losing track of previous ingestion state forcing an unnecessary and expensive full reprocessing.
- Not handling deletions leaving removed content stale and retrievable long after it should be gone.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice runs incremental ingestion on a schedule matched to how frequently each specific data source actually changes.

### 10.2 Optimization techniques

Use cheap change signals such as modified timestamps ETags or updated_since filters to find candidates and confirm with a content hash before re-embedding.

### 10.3 Performance recommendations

Reserve full reingestion for rare situations such as a new embedding model new chunking settings or a major schema change where incremental logic genuinely cannot apply. Build the new index alongside the old one and switch over once it is complete.

---

## 11. Real Company Usage

### 11.1 Google

Google described its Percolator system in a 2010 paper. It replaced batch rebuilding of the web search index with incremental processing so newly crawled pages reach the index much sooner. The same idea of processing only changes underlies incremental ingestion for RAG.

### 11.2 Microsoft

Azure AI Search indexers support a change detection policy (a high water mark column or SQL change tracking) and a separate deletion detection policy (a soft delete column) which matches the two signal design in section 5.1.

### 11.3 Amazon

Amazon Bedrock Knowledge Bases run sync jobs against their data source and each sync processes only the documents that were added modified or deleted since the previous sync.

### 11.4 Open source

The LangChain indexing API and the LlamaIndex IngestionPipeline both ship built in record keeping so teams do not have to write the state tracking from scratch.

### 11.5 Production architecture

A typical production system runs incremental ingestion jobs on a regular schedule (or from a change stream). It stores per document hashes and chunk ids alongside the vector store and runs a periodic full comparison to catch any deletions the change signals missed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small incremental ingestion system that tracks state and correctly identifies new updated and deleted documents across two runs.

### 12.2 Step-by-step implementation

1. Ingest an initial set of documents tracking their content hashes.
2. Modify one document add a new one and remove another.
3. Run incremental ingestion again and confirm it correctly identifies each type of change.
4. Apply only these specific changes to the knowledge base.

### 12.3 Production-ready approach

A production-ready approach persists ingestion state reliably schedules incremental runs appropriately for each source and monitors for missed changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not handling deletions properly leaving removed content stale and still retrievable long after it was actually deleted from the source.

### 13.2 Debugging techniques

If the knowledge base seems out of sync with its source check whether the tracked state was persisted and compared correctly.

### 13.3 Monitoring

Monitor how much content changes on each incremental run watching for unexpected drops that could signal a tracking failure.

### 13.4 Logging

Log exactly what was added updated and deleted on each incremental run supporting easier auditing and debugging.

### 13.5 Security

Ensure deleted content actually gets removed from the retrievable knowledge base promptly especially for sensitive information.

### 13.6 Cost optimization

Incremental ingestion directly reduces compute costs by processing only genuine changes rather than reprocessing an entire growing knowledge base repeatedly.

---

## 14. Summary

### 14.1 Key takeaways

- Incremental ingestion updates a knowledge base by processing only what has actually changed.
- It relies on tracking previous state and comparing it against the current source.
- It scales far better than full reingestion as a knowledge base grows large.

### 14.2 Important points to remember

- This wraps up the Document Ingestion module covering web crawling through incremental ingestion.
- Handling deletions properly is just as important as handling additions and updates.
- The next module covers chunking splitting text into retrievable pieces.

### 14.3 Quick revision

Incremental ingestion updates a knowledge base by processing only new changed or deleted content since the last run making it far more efficient than reprocessing everything from scratch. This wraps up the Document Ingestion module. The next module covers chunking exploring how to split ingested text into retrievable pieces.

