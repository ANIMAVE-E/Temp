# What is Vector Search in the context of Vertex AI and when would you use it

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-vector-search-in-the-context-of-vertex-ai-and-when-would-you-use-it

#### **Interviewer:**

What is Vector Search in the context of Vertex AI and when would you use it?

#### **Himanshu:**

Vector Search finds similar items by comparing their embeddings rather than matching exact keywords or values.

You would use it for semantic search recommendation or retrieval tasks where similarity of meaning matters more than exact text matching.

#### **Interviewer:**

Why does comparing embeddings for similarity matter more than exact keyword matching for a task like semantic search?

#### **Himanshu:**

- Exact keyword matching misses results that are conceptually related but phrased using different words
- Embeddings capture that conceptual similarity letting a search find relevant results despite different phrasing
- That capability significantly improves search quality for queries where meaning matters more than literal word overlap

#### **Interviewer:**

What kind of search result would exact keyword matching miss that Vector Search's embedding based approach would successfully find?

#### **Himanshu:**

A document discussing the same concept using entirely different terminology than the exact words used in the search query.

Vector Search finds that conceptually related result by comparing meaning rather than requiring literal keyword overlap.

#### **Interviewer:**

Would you use Vector Search for a simple lookup where you already know the exact identifier of the item you need?

#### **Himanshu:**

No a direct lookup by exact identifier is simpler and faster than Vector Search's similarity based approach for that specific case.

Vector Search earns its value specifically for similarity based retrieval rather than exact identifier lookups.

#### **Interviewer:**

Have you implemented Vector Search for a real semantic search or recommendation use case and seen it outperform keyword matching?

#### **Himanshu:**

Yes a search feature using plain keyword matching was missing conceptually relevant results phrased differently than the search query.

Switching to Vector Search's embedding based approach surfaced those previously missed results significantly improving perceived search quality.

That improvement directly validated moving from keyword matching to a similarity based retrieval approach for that specific use case.
