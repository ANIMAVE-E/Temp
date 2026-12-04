# Real-Time Updates

*AI Engineer › RAG & Vector Search › Production RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/real-time-updates

The previous lesson covered observability which helps you understand what a RAG system is doing from its logs, metrics and traces. This lesson covers real-time updates: keeping the index in step with source content so that a change made at 10:00 is reflected in answers by 10:01, not tomorrow morning.

![New or changed data arriving with the index updated near instantly keeping search fresh and accurate](../images/real-time-updates/1785845483154-384996513.png)

*This is exactly what real-time updates do: they keep the index current as data changes without a lag.*

---

## 1. Introduction

### 1.1 What is it?

Real-time updates mean that when a source document is created, edited or deleted, the RAG index reflects the change within seconds or minutes. The pipeline detects the change, re-chunks and re-embeds the new version, removes the old chunks and writes the new ones. In practice this is near real time: the goal is a small, known delay called update latency or freshness lag.

The key detail beginners miss is that one document becomes many chunks. If an edit changes a document from three chunks to one, upserting by document ID is not enough. You must delete every old chunk of that document and then insert the new ones, or two chunks of stale text stay searchable.

### 1.2 Why does it exist?

Source content changes all the time: prices, policies, stock levels, tickets and wiki pages. A nightly rebuild means answers can be up to a day old. For a pricing page or an outage notice that is too slow, and users lose trust the first time the bot quotes an old price.

### 1.3 Why should you learn it?

Real-time updates combine ideas from earlier lessons: chunking, embedding, vector updates and caching. Getting them right needs event handling skills such as ordering, retries and idempotency, which are exactly the skills production AI engineering roles test.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A railway enquiry board that is updated only at midnight would show trains that were cancelled hours ago. Stations update the board the moment a train is delayed. Real-time updates do the same for the knowledge a RAG system reads.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A SaaS company raises its Pro plan price from 499 to 599 rupees. The help centre page is edited at 10 AM, but the RAG index is rebuilt only at 2 AM. For sixteen hours the support bot quotes the old price and customers screenshot it. Event driven updates would have reflected the change within a minute.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without real-time updates the index drifts out of sync with the source. Edited text stays wrong, deleted pages keep being cited, and new pages cannot be found until the next rebuild.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Real-time updates | Reflecting source changes in the index within seconds or minutes |
| Change detection | Finding out that a source document was created, edited or deleted |
| Webhook | An HTTP call the source system makes to your service when something changes |
| Change data capture (CDC) | Reading a database's change log to stream every insert, update and delete |
| Update latency | Time from a source change to the change being searchable |
| Idempotent update | An update that gives the same result if applied twice |
| Tombstone | A delete event that tells the index to remove a document |

### 3.2 Fundamental principles

When content changes the system detects the change, re-chunks and re-embeds the new version, replaces the old chunks in the index and the next query sees the new text.

![Content changing the system detecting the change re-embedding and updating the index the index reflecting the change quickly](../images/real-time-updates/1785797592681-341639247.png)

*This detect-and-update pipeline is exactly what defines real-time updates minimizing the gap between a content change and its reflection in the RAG system.*

### 3.3 Important components

- A change source: webhooks from a CMS, CDC from a database, or polling with a last modified timestamp.
- A queue such as Kafka, SQS or Redis Streams that buffers events and retries failures.
- A worker that chunks, embeds and writes to the vector store, deleting old chunks first.
- A version number per document so late or duplicate events can be ignored.
- A step that invalidates response cache entries built from the changed document.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive a change event through a webhook, CDC stream or poll and verify it really came from the source.
> - Put the event on a queue so bursts and failures do not lose updates.
> - In the worker, skip the event if its version is not newer than the one already applied.
> - Delete all existing chunks for the document.
> - For create or edit events, chunk and embed the new content and insert the chunks with doc_id and version in metadata.
> - Invalidate cached answers that used this document and record the update latency.

### 4.2 Internal processing

There are two broad approaches. Batch updates rebuild or re-sync the index on a schedule, which is simple but stale between runs. Streaming updates process each change as an event, which keeps lag low but needs queues, retries and ordering. Many systems use both: streaming for fast changes and a nightly batch reconciliation to fix anything the stream missed.

![Update approaches including batch periodic bulk reindexing and streaming continuous near-instant updates](../images/real-time-updates/1785797594165-31907104.png)

*Choosing between these two approaches depends on how time-sensitive the application's content actually is and what update latency is acceptable.*

### 4.3 Data flow

A slow update pipeline means users see outdated information. A fast one means users see current information. What counts as fast depends on the content: stock levels may need seconds, policies may be fine with minutes.

![A slow update pipeline meaning users see outdated information and a fast update pipeline meaning users see current accurate information](../images/real-time-updates/1785797595619-942090354.png)

*This directness is exactly why real-time update speed matters so much for user trust in any RAG system dealing with frequently changing content.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Vector updates from an earlier module describe how to change stored embeddings. Real-time updates wrap that mechanism in an event pipeline. Note that many vector databases make new writes searchable after a short refresh interval, so even a perfect pipeline has some lag. Measure it end to end.

![Vector updates covered in an earlier module having real-time updates apply this at production speed and scale](../images/real-time-updates/1785797597163-775579244.png)

*This direct connection confirms exactly how real-time updates extend the vector update concept covered earlier into a full production capability.*

### 5.2 Component interaction

- Real-time updates apply the vector update operations from an earlier module inside an event driven pipeline.
- Observability from the previous lesson is how you see update latency, queue depth and failed events.
- The embedding cache means unchanged chunks of an edited document cost nothing to re-embed.
- Incremental indexing in the next lesson handles adding and syncing content efficiently without full rebuilds.

### 5.3 Scalability considerations

Change volume decides the design. A few hundred edits a day fit a simple webhook and worker. Millions of product updates a day need a partitioned queue, several workers and batched embedding calls. Partition by document ID so events for the same document are processed in order.

### 5.4 Where it fits in production

Real-time updates matter most where content changes during the day and stale answers cause harm: pricing, inventory, incident notices, support tickets and news. For a static archive a nightly or weekly sync is enough.

---

## 6. Examples

### 6.1 Beginner example

Index one help page, ask a question about it, edit the page so it has fewer chunks and re-index with delete then insert. Query again and confirm only the new text appears. Then try upsert by chunk ID without the delete and watch the leftover old chunk still show up.

### 6.2 Intermediate example

Build a webhook endpoint that verifies an HMAC signature, puts events on a queue and processes them in a worker. Send events out of order and confirm the version check skips the stale one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many support teams connect their help centre to the RAG index through publish webhooks. When an article is published, edited or archived the platform calls the webhook, a worker re-indexes that article and cached answers that cited it are cleared. A nightly job compares article IDs in the CMS and the index to catch any missed events.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It uses an in memory Chroma collection, a stateless HashingVectorizer in place of a real embedding model so it runs offline, HMAC signature checks and per document versions.

```python
import hashlib
import hmac
import json

import chromadb
from sklearn.feature_extraction.text import HashingVectorizer

WEBHOOK_SECRET = b"replace-with-a-secret-from-env"
vectorizer = HashingVectorizer(n_features=256, alternate_sign=False, norm="l2")


def embed(texts):
    return vectorizer.transform(texts).toarray().tolist()


def chunk(text, max_words=12):
    words = text.split()
    return [" ".join(words[i:i + max_words]) for i in range(0, len(words), max_words)]


client = chromadb.EphemeralClient()
collection = client.get_or_create_collection("help_docs", metadata={"hnsw:space": "cosine"})
applied_versions = {}


def verify_signature(body, signature):
    expected = hmac.new(WEBHOOK_SECRET, body, hashlib.sha256).hexdigest()
    return hmac.compare_digest(expected, signature)


def apply_change(event):
    doc_id, version = event["doc_id"], event["version"]
    if version <= applied_versions.get(doc_id, 0):
        return f"skipped stale event {doc_id} v{version}"
    collection.delete(where={"doc_id": doc_id})
    if event["type"] == "delete":
        applied_versions[doc_id] = version
        return f"deleted {doc_id}"
    chunks = chunk(event["content"])
    collection.add(
        ids=[f"{doc_id}#v{version}#{i}" for i in range(len(chunks))],
        documents=chunks,
        embeddings=embed(chunks),
        metadatas=[{"doc_id": doc_id, "version": version} for _ in chunks],
    )
    applied_versions[doc_id] = version
    return f"indexed {doc_id} v{version} as {len(chunks)} chunks"


def webhook_handler(body, signature):
    if not verify_signature(body, signature):
        return "rejected: bad signature"
    return apply_change(json.loads(body))


def send(event, secret=WEBHOOK_SECRET):
    body = json.dumps(event).encode()
    signature = hmac.new(secret, body, hashlib.sha256).hexdigest()
    return webhook_handler(body, signature)


def top_hit(question):
    result = collection.query(query_embeddings=embed([question]), n_results=1)
    if not result["documents"][0]:
        return "no results"
    return result["documents"][0][0]


print(send({"type": "upsert", "doc_id": "pricing", "version": 1,
            "content": "Pro plan costs 499 rupees per month. Annual billing gives two months free. "
                       "Students get a 20 percent discount with a valid college ID card."}))
print("Chunks stored:", collection.count())
print("Answer source:", top_hit("How much does the Pro plan cost per month?"))

print(send({"type": "upsert", "doc_id": "pricing", "version": 2,
            "content": "Pro plan costs 599 rupees per month from 1 December."}))
print("Chunks stored:", collection.count())
print("Answer source:", top_hit("How much does the Pro plan cost per month?"))

print(send({"type": "upsert", "doc_id": "pricing", "version": 1, "content": "old text arriving late"}))
print(send({"type": "upsert", "doc_id": "pricing", "version": 3, "content": "fake"}, secret=b"wrong"))
print(send({"type": "delete", "doc_id": "pricing", "version": 3}))
print("Chunks stored:", collection.count())
```

Output:

```text
indexed pricing v1 as 3 chunks
Chunks stored: 3
Answer source: Pro plan costs 499 rupees per month. Annual billing gives two months
indexed pricing v2 as 1 chunks
Chunks stored: 1
Answer source: Pro plan costs 599 rupees per month from 1 December.
skipped stale event pricing v1
rejected: bad signature
deleted pricing
Chunks stored: 0
```

### 7.2 Code explanation

- verify_signature recomputes the HMAC of the request body with a shared secret and compares it in constant time, so forged webhooks are rejected.
- apply_change ignores any event whose version is not newer than the last applied one. This makes updates idempotent and safe when events arrive late or twice.
- Before writing, it deletes every chunk whose metadata doc_id matches. Version 1 had three chunks and version 2 has one, so without the delete two stale chunks would remain.
- Chunk IDs include the version so new chunks never collide with old ones.
- A delete event removes all chunks for the document, so deleted pages stop being cited.

### 7.3 Best coding practices

- Store doc_id and version in chunk metadata so you can delete and audit by document.
- Delete old chunks before inserting new ones, or write new chunks first and then delete old versions if you cannot tolerate a short gap.
- Make every update idempotent with version checks.
- Verify webhook signatures and put events on a queue instead of doing heavy work inside the webhook request.
- Send failed events to a dead letter queue and alert on it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Kafka, Amazon SQS, Google Pub/Sub and Redis Streams for queuing change events.
- Debezium for change data capture from databases such as PostgreSQL and MySQL.
- Vector databases such as Qdrant, Pinecone, Weaviate, Milvus and pgvector all support upserts and delete by ID or metadata filter.

### 8.2 Frameworks

Frameworks such as LlamaIndex offer document management that tracks document hashes so a re-run updates only changed documents. LangChain offers an indexing API with a record manager for the same purpose. Both still need you to trigger them when content changes.

### 8.3 Tools

CMS platforms like Confluence, Notion, Zendesk and SharePoint provide webhooks or change APIs. Database CDC tools stream row changes. Choose the one your source system supports reliably.

### 8.4 When to use each

Use webhooks or CDC for content where minutes matter. Use scheduled polling with last modified timestamps when the source has no events. Always add a periodic reconciliation job because events do get lost.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers reflect edits, new pages and deletions within minutes.
- Deleted or retracted content stops being cited quickly.
- Only changed documents are re-embedded, which keeps cost proportional to change volume.

### 9.2 Drawbacks

- Needs extra infrastructure: queues, workers, retries and monitoring.
- Event ordering and duplicates must be handled carefully.
- Very frequent edits to the same document can waste embedding calls unless you debounce them.

### 9.3 Trade-offs

Real-time updates trade infrastructure complexity for freshness. Match the freshness target to the content: seconds for inventory, minutes for policies, a day for an archive.

### 9.4 Common mistakes

- Upserting by document ID when each document has many chunks, leaving stale chunks behind.
- Ignoring delete events so removed pages are still retrieved.
- Processing events without version checks so a late old event overwrites new content.
- Forgetting to clear cached responses built from the old content.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is event driven updates through a queue, version checked idempotent writes, deletes by document ID, cache invalidation and a nightly reconciliation job.

### 10.2 Optimization techniques

Debounce rapid edits: if a page is saved five times in a minute, process only the last version. Batch embedding calls across documents processed together, and use the embedding cache so unchanged chunks are not re-embedded.

### 10.3 Performance recommendations

Track update latency as a percentile, for example p95 under two minutes, rather than an average. Alert when queue depth keeps growing.

---

## 11. Real Company Usage

### 11.1 Debezium

Debezium is a widely used open source CDC platform that streams row level changes from databases into Kafka. It is a common source of change events for search and RAG indexes.

### 11.2 Elasticsearch and OpenSearch

Elasticsearch documents a near real time model where new writes become searchable after a refresh, by default about one second. It is a well known example that freshness always has some lag.

### 11.3 Vector databases

Qdrant, Pinecone, Weaviate and Milvus document upsert and delete operations, including delete by metadata filter, which are the building blocks of real-time RAG updates.

### 11.4 LangChain indexing API

LangChain's indexing API uses a record manager to track content hashes and can delete chunks from documents that changed or disappeared.

### 11.5 Help centre platforms

Support platforms such as Zendesk provide webhooks for article events, which teams use to re-index articles when they are published or updated.

### 11.6 Streaming platforms

Managed streaming services such as Amazon Kinesis, Google Pub/Sub and Confluent Cloud are commonly used to carry change events to indexing workers.

### 11.7 Production architecture

A typical production setup is source webhooks or CDC into a queue, workers that delete and re-insert chunks with version checks, response cache invalidation, latency dashboards and a nightly reconciliation job.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a real-time update pipeline for a small help centre and measure how quickly an edit appears in answers.

### 12.2 Step-by-step implementation

1. Create a webhook endpoint that verifies an HMAC signature and pushes events to a queue.
2. Write a worker that deletes old chunks by doc_id and inserts new chunks with version metadata.
3. Send edits, deletes and an out of order event and confirm the index is correct after each.
4. Measure the time from edit to searchable for 20 edits and report p50 and p95.
5. Add a reconciliation script that compares source IDs with index IDs.

### 12.3 Production-ready approach

A production ready approach uses a durable queue partitioned by document ID, idempotent workers, a dead letter queue, cache invalidation and alerts on update latency.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is upserting new chunks by position, such as doc#0 and doc#1, when the old version had five chunks. Chunks doc#2 to doc#4 stay in the index with stale text and keep being retrieved.

### 13.2 Debugging techniques

If users see outdated information, find the document's chunks in the index and compare their version metadata with the source. If the version is old, check whether the event arrived, whether it failed in the worker or whether a cached answer was served.

### 13.3 Monitoring

Monitor update latency, queue depth, worker error rate, dead letter queue size and the reconciliation job's count of mismatched documents.

### 13.4 Logging

Log each event with doc_id, version, event type, chunks deleted, chunks added and the time taken. This makes it easy to answer when did this page last update.

### 13.5 Security

Verify webhook signatures and only accept events from known sources, otherwise an attacker can inject content into the index. Re-apply access control metadata on every update so a permission change on a document is reflected as quickly as a text change.

### 13.6 Cost optimization

Debounce repeated edits, batch embedding calls and rely on the embedding cache. Most of an edited document's chunks are usually unchanged.

---

## 14. Summary

### 14.1 Key takeaways

- Real-time updates reflect source changes in the index within seconds or minutes.
- A document has many chunks, so delete old chunks by doc_id before inserting new ones.
- Version checks make updates idempotent and safe against late events.
- Pair streaming updates with a periodic reconciliation job and cache invalidation.

### 14.2 Important points to remember

- Verify webhooks and queue events instead of processing them inline.
- Handle delete events, not only edits.
- Monitor update latency as a percentile.
- The next lesson covers incremental indexing which adds and syncs content without rebuilding everything.

### 14.3 Quick revision

Real-time updates keep the index in step with the source by turning every change into an event that deletes old chunks and writes new ones, with version checks, signature checks and cache invalidation. The next lesson covers incremental indexing and how to add new content efficiently without rebuilding the entire index.

