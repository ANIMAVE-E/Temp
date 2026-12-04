# Versioning

*AI Engineer › RAG & Vector Search › Production RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/versioning

The previous lesson covered incremental indexing which updates an index by processing only what changed. This lesson covers versioning: recording exactly which content, chunking settings, embedding model and prompt produced the index and answers you are serving, so you can compare versions and roll back in minutes when a change goes wrong.

![An index progressing through version one two and three tracked and comparable](../images/versioning/1785845487390-122592303.png)

*This is exactly what versioning does: it tracks changes to an index or system over time in a way that can be compared or rolled back.*

---

## 1. Introduction

### 1.1 What is it?

In a RAG system a version is more than a document revision. The behaviour of the system depends on the corpus snapshot, the chunking settings, the embedding model, the index settings, the retriever settings, the prompt template and the LLM. Versioning means giving each combination an ID, recording it in a manifest and storing enough to restore it.

The most common pattern for indexes is blue green deployment with an alias. You build the new index next to the old one, test it, then switch an alias such as kb_live to point at it. The application always queries kb_live. Rolling back is just pointing the alias at the old index again, which takes seconds and needs no rebuild.

### 1.2 Why does it exist?

A RAG system changes all the time: new documents, a new chunk size, a cheaper embedding model, a reworded prompt. Any of these can lower answer quality. Without versions you cannot tell which change caused a regression, and you cannot go back without rebuilding the old index from scratch, which might take hours.

### 1.3 Why should you learn it?

Versioning lets you experiment safely. You can build a candidate, compare it with the live version on the same test set from the evaluation module, ship it with one switch and undo it with another. It also lets you answer audit questions such as which documents and model produced this answer last Tuesday.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Developers use Git so they can see what changed and go back to the last working commit when a release breaks. Versioning gives a RAG system the same safety net for its data, index and configuration, not only its code.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team switches to a cheaper embedding model and re-chunks the corpus in the same release. Next morning support tickets about wrong answers double. Because the old index was overwritten in place, rolling back means re-embedding two million chunks with the old model, which takes most of a day. With a versioned index and an alias the rollback would have taken one command.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without versioning every change to a RAG system is a one way door. You cannot compare old and new behaviour or undo a bad change quickly, and you cannot explain which configuration produced a given answer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Version | An ID for one combination of corpus snapshot, chunking, embedding model, index and prompt settings |
| Manifest | A record of everything that went into a version, stored next to it |
| Snapshot | A saved copy of an index or dataset at a point in time |
| Alias | A stable name such as kb_live that points to one concrete index version |
| Blue green deployment | Building the new version beside the old one and switching traffic with an alias |
| Rollback | Pointing traffic back to the previous known good version |
| Retention policy | How many old versions you keep and for how long |

### 3.2 Fundamental principles

What gets versioned includes document content, the embedding model and the index itself. In practice you also version chunking settings, retriever settings and prompts, because each of them changes answers.

![What gets versioned including document content versions embedding model versions and index snapshot versions](../images/versioning/1785797759854-671946223.png)

*Tracking all three of these together is exactly what gives a team the full picture needed to understand and reverse any specific change confidently.*

### 3.3 Important components

- Version IDs, ideally derived from the configuration and corpus hash so the same inputs always give the same ID.
- A manifest per version: embedding model and dimension, chunking settings, corpus hash, build time and evaluation scores.
- Separate physical indexes or collections per version.
- An alias that the application queries, plus a history of alias changes.
- A retention policy that deletes old versions after a safe period.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Change one thing, such as chunk size or embedding model, and build a new index version beside the live one.
> - Write its manifest with model, settings and corpus hash.
> - Evaluate the candidate on the same test set used for the live version.
> - If it is at least as good, point the alias to it and record the switch.
> - Watch quality metrics after the switch; if they fall, point the alias back.
> - Delete versions older than the retention period.

### 4.2 Internal processing

When a new index version is deployed and a quality regression is detected, the alias is pointed back to the previous version and service is restored without rebuilding anything.

![A new index version deployed quality regression detected rolling back to previous known-good version service restored](../images/versioning/1785797761435-266427838.png)

*This detect-and-rollback flow is exactly the safety mechanism versioning enables turning a potentially serious incident into a quick manageable recovery.*

### 4.3 Data flow

Without versioning you cannot roll back or compare after a bad change. With versioning it is safe to experiment and easy to recover.

![No versioning meaning you cannot roll back or compare after a bad change and proper versioning meaning safe to experiment and easy to recover](../images/versioning/1785797762944-561606694.png)

*This safety net is exactly why versioning matters so much for enabling confident ongoing improvement of a production RAG system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An embedding model upgrade is the clearest case for versioning. Query vectors must come from the same model as the index vectors. If the query path reads the model name from the live version's manifest, the alias switch changes both together and they can never be mixed.

![An embedding model upgrade having versioning prevent mixing old and new incompatible embeddings](../images/versioning/1785797764366-279319113.png)

*This connection ties versioning directly back to the model version awareness covered in the embedding cache lesson applying the same principle at the index level.*

### 5.2 Component interaction

- Incremental indexing from the previous lesson updates a version in place for small content changes; a new version is built when the model, chunking or index settings change.
- The embedding cache from earlier in this module keys vectors by model name, which fits naturally with model versioned indexes.
- Response cache keys should include the index version so cached answers from an old version are not served after a switch.
- Security in the next lesson benefits from versioning because a change that exposed restricted documents can be rolled back immediately.

### 5.3 Scalability considerations

Keeping two full indexes during a blue green switch doubles storage for a while. For very large indexes keep only the previous version hot, archive older ones as snapshots in object storage, and delete them after a fixed period such as 30 days.

### 5.4 Where it fits in production

Versioning belongs in the deployment pipeline: every index build produces a manifest, every switch goes through an evaluation gate, and every answer logs the index version and prompt version that produced it.

---

## 6. Examples

### 6.1 Beginner example

Build two collections from the same documents with different chunk sizes. Query both with the same questions and compare which document comes back first. Point a variable called live at one of them and switch it back and forth. That variable is your alias.

### 6.2 Intermediate example

Automate it. Generate the version ID from a hash of the configuration and corpus, store a manifest, run your retrieval test set before every switch and refuse to switch if the hit rate drops.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common setup on Elasticsearch or OpenSearch is to build documents_v42 beside documents_v41, run the retrieval test set against it and then move the documents alias in a single atomic alias update. If metrics drop the alias is moved back. Qdrant and Milvus support collection aliases that are used the same way for vector indexes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example of blue green index versioning with manifests, an alias, an evaluation check and rollback. It uses in memory Chroma collections and two HashingVectorizer settings standing in for two embedding models so it runs offline. Chroma has no built in aliases, so a small registry plays that role.

```python
import hashlib
import json
from datetime import datetime, timezone

import chromadb
from sklearn.feature_extraction.text import HashingVectorizer

EMBEDDERS = {
    "words-v1": HashingVectorizer(n_features=1024, alternate_sign=False, norm="l2", stop_words="english"),
    "chars-v2": HashingVectorizer(n_features=1024, alternate_sign=False, norm="l2", analyzer="char", ngram_range=(2, 2)),
}

client = chromadb.EphemeralClient()
registry = {"aliases": {}, "versions": {}, "history": []}


def embed(model, texts):
    return EMBEDDERS[model].transform(texts).toarray().tolist()


def build_version(docs, model, chunk_words):
    config = {"model": model, "chunk_words": chunk_words,
              "corpus_hash": hashlib.sha256(json.dumps(docs, sort_keys=True).encode()).hexdigest()[:8]}
    version = "kb_" + hashlib.sha256(json.dumps(config, sort_keys=True).encode()).hexdigest()[:8]
    collection = client.get_or_create_collection(version)
    ids, chunks = [], []
    for doc_id, text in docs.items():
        words = text.split()
        for i in range(0, len(words), chunk_words):
            ids.append(f"{doc_id}:{i}")
            chunks.append(" ".join(words[i:i + chunk_words]))
    collection.add(ids=ids, documents=chunks, embeddings=embed(model, chunks))
    registry["versions"][version] = {**config, "chunks": len(chunks),
                                     "built_at": datetime.now(timezone.utc).isoformat(timespec="seconds")}
    return version


def point_alias(alias, version):
    registry["history"].append((alias, registry["aliases"].get(alias), version))
    registry["aliases"][alias] = version


def rollback(alias):
    _, previous, _ = registry["history"][-1]
    point_alias(alias, previous)


def search(version, query):
    model = registry["versions"][version]["model"]
    collection = client.get_collection(version)
    hit = collection.query(query_embeddings=embed(model, [query]), n_results=1)
    return hit["ids"][0][0]


def hit_rate(version, test_set):
    return sum(search(version, q).split(":")[0] == doc for q, doc in test_set) / len(test_set)


docs = {
    "returns": "You can return any unused item within 30 days of delivery for a full refund.",
    "shipping": "Every order ships in 2 days and will reach metro cities like Mumbai in 3 to 5 working days.",
    "warranty": "Electronics have a one year warranty that covers manufacturing defects only.",
}
test_set = [("how many days to return an item", "returns"),
            ("when will my order reach Mumbai", "shipping"),
            ("is a broken screen covered under warranty", "warranty")]

v1 = build_version(docs, model="words-v1", chunk_words=20)
point_alias("kb_live", v1)
print(f"Live {v1} hit rate {hit_rate(v1, test_set):.2f}")

broken_export = {k: v for k, v in docs.items() if k != "warranty"}
v2 = build_version(broken_export, model="chars-v2", chunk_words=8)
print(f"Candidate {v2} hit rate {hit_rate(v2, test_set):.2f}")
point_alias("kb_live", v2)
print("Promoted without checking, live is", registry["aliases"]["kb_live"])

rollback("kb_live")
live = registry["aliases"]["kb_live"]
print(f"Rolled back, live is {live} hit rate {hit_rate(live, test_set):.2f}")
for version, meta in registry["versions"].items():
    print(version, meta["model"], meta["chunk_words"], meta["chunks"], "chunks")
```

Output:

```text
Live kb_2808ed94 hit rate 1.00
Candidate kb_0bb9be45 hit rate 0.67
Promoted without checking, live is kb_0bb9be45
Rolled back, live is kb_2808ed94 hit rate 1.00
kb_2808ed94 words-v1 20 3 chunks
kb_0bb9be45 chars-v2 8 5 chunks
```

The candidate was built from a broken export that lost the warranty document, so its hit rate fell to 0.67. It was promoted without checking and the rollback restored the old version instantly. In a real pipeline the evaluation result would block the switch in the first place.

### 7.2 Code explanation

- build_version derives the version ID from a hash of the model, chunk size and corpus, so the same inputs always produce the same ID and nothing is overwritten.
- Each version gets its own collection and a manifest entry recording model, chunk size, chunk count and build time.
- search reads the embedding model from the version's manifest, so a query is always embedded with the same model as the index it searches.
- point_alias records every switch, and rollback points the alias back to the previous version without rebuilding anything.
- hit_rate is a tiny version of the retrieval evaluation from the evaluation module, used here as the gate.

### 7.3 Best coding practices

- Never rebuild the live index in place; build a new version and switch an alias.
- Store the manifest with the index and log the version with every answer.
- Read the embedding model from the manifest in the query path.
- Gate every switch on the same evaluation test set.
- Keep at least one previous version ready for instant rollback and test the rollback regularly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Elasticsearch and OpenSearch index aliases for atomic switches between index versions.
- Qdrant and Milvus collection aliases for vector indexes.
- DVC or lakeFS for versioning the source datasets and chunked outputs.
- MLflow for tracking embedding model versions and the settings of each build.

### 8.2 Frameworks

LLMOps tools such as LangSmith and Langfuse support versioned prompts and link traces to them, so you can see which prompt version produced an answer.

### 8.3 Tools

Most vector databases provide snapshots or backups that can be stored in object storage. Use them for archived versions and disaster recovery, and use aliases for fast day to day rollback.

### 8.4 When to use each

Use aliases and blue green builds for model, chunking and index setting changes. Use incremental updates within a version for routine content changes. Use dataset versioning tools when you need to reproduce exactly which documents were indexed.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Rollback in seconds by switching an alias.
- Side by side comparison of two versions on the same test set.
- Clear audit trail of which configuration produced each answer.
- Embedding models can never be mixed when the query path reads the manifest.

### 9.2 Drawbacks

- Extra storage while two or more versions are kept.
- Content updates arriving during a rebuild must also be applied to the new version before the switch.
- Requires discipline: manifests, version logging and retention must be automated to stay reliable.

### 9.3 Trade-offs

Versioning trades storage and some pipeline complexity for safe changes and fast recovery. For a production system the trade is almost always worth it.

### 9.4 Common mistakes

- Rebuilding the live index in place so there is nothing to roll back to.
- Versioning the index but not the embedding model used for queries.
- Forgetting to replay content updates that arrived while the new version was building.
- Not including the index version in response cache keys.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is blue green index builds behind an alias, a manifest per version, an evaluation gate before every switch, version IDs in logs and a fixed retention policy.

### 10.2 Optimization techniques

Build new versions from a change log position, such as a Kafka offset or a watermark, and replay changes after that position before switching. This keeps the new version as current as the old one at the moment of the switch.

### 10.3 Performance recommendations

Practise rollbacks in staging on a schedule. A rollback path that has never been tested often fails when it is needed.

---

## 11. Real Company Usage

### 11.1 Elasticsearch and OpenSearch

Both document index aliases and recommend reindexing into a new index and then switching the alias atomically, which is the classic zero downtime reindex pattern.

### 11.2 Qdrant

Qdrant documents collection aliases for switching between collections without changing application code, explicitly for cases such as moving to a new embedding model.

### 11.3 Milvus

Milvus supports collection aliases that can be altered to point at a new collection, used for the same blue green pattern.

### 11.4 DVC and lakeFS

DVC and lakeFS are open source tools that bring Git style versioning to datasets, so the documents behind an index version can be reproduced exactly.

### 11.5 MLflow

MLflow's model registry tracks model versions and their metadata, and is often used to record which embedding model a pipeline used.

### 11.6 Prompt management tools

LangSmith and Langfuse both offer prompt versioning, so a RAG answer can be traced to the exact prompt version alongside the index version.

### 11.7 Production architecture

A typical production RAG system builds each new index version beside the live one, records a manifest, evaluates it, switches an alias, logs index and prompt versions with each answer and keeps one previous version ready for rollback.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a versioning and rollback system for a RAG index and use it to recover from a simulated bad update.

### 12.2 Step-by-step implementation

1. Build version 1 of an index with a manifest and point an alias at it.
2. Build version 2 with a different chunk size or a deliberately broken export.
3. Run your retrieval test set on both versions and record the scores in the manifests.
4. Switch the alias to version 2, observe the drop, then roll back.
5. Log the index version with every query and confirm you can tell which version answered each one.

### 12.3 Production-ready approach

A production ready approach automates builds, manifests, evaluation gates, alias switches, rollbacks and retention in the deployment pipeline and records versions in every trace.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is switching the alias to an index built with a new embedding model while the query service still uses the old model from its own config file. Results become random. Read the model from the live version's manifest instead.

### 13.2 Debugging techniques

If quality drops after a release, compare the manifests of the old and new versions to see exactly what changed, then run the test set on both to confirm the cause before rolling back or fixing forward.

### 13.3 Monitoring

Track quality metrics, hit rate and user feedback split by index version. A clear step change at the moment of an alias switch points straight to the cause.

### 13.4 Logging

Log every build, alias switch and rollback with who did it and why, and log the index and prompt version on every answer.

### 13.5 Security

If a version accidentally indexes restricted documents, roll back immediately and then delete that version and its snapshots. Keeping it in retention would keep the leaked data around.

### 13.6 Cost optimization

Keep only one previous version hot. Archive older versions as compressed snapshots in object storage and delete them after the retention period.

---

## 14. Summary

### 14.1 Key takeaways

- A RAG version covers corpus, chunking, embedding model, index settings and prompt, not just documents.
- Build new versions beside the live one and switch with an alias.
- Rollback is pointing the alias back, which takes seconds.
- Read the query embedding model from the live version's manifest.

### 14.2 Important points to remember

- Gate every switch on the same evaluation test set.
- Log the index and prompt version with every answer.
- Test rollbacks before you need them.
- The next lesson covers security and how to protect a RAG system from misuse and attack.

### 14.3 Quick revision

Versioning records exactly what produced each index and answer, and blue green builds behind an alias make switching and rolling back nearly instant. Manifests keep query and index models in step and evaluation gates catch bad versions before users do. The next lesson covers security and how to protect a RAG system from misuse and attack.

