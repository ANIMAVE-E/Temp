# What if search must scale to billions of records?

*HLD › Storage*

Difficulty: **Hard** · Read: 10 min · Tags: search, invertedindex, sharding

> Scaling full text search with an inverted index, sharding, replication, and an async indexing pipeline.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-search-scales-to-billions

#### **Interviewer:**

What if your search must work over billions of records?

#### **Himanshu:**

Running a text search with a normal database query that scans rows does not work at this scale, because scanning billions of records for every search is far too slow. Search systems instead use a special structure called an inverted index, and they spread that index across many machines so each search only touches a small part of the data.

The two core ideas are:

- build an inverted index so you look up matching documents instantly instead of scanning
- shard and replicate that index so billions of records and heavy query load are spread out

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of the index at the back of a textbook. To find every page that mentions a word, you do not read the whole book, you flip to the index, find the word, and it lists the exact pages. Finding the word takes a moment no matter how thick the book is.

An inverted index does the same for documents: for each word it stores the list of documents that contain it, so a search is a quick lookup rather than a full scan.

#### **Interviewer:**

How does it scale to billions of records?

#### **Himanshu:**

By splitting the index into shards and copying each shard for safety and speed.

- partition the index into shards, each holding a slice of the documents
- a search runs on all shards in parallel, and the results are merged and ranked
- replicate each shard so queries can be served from copies and a failure does not lose data
- add more shards and replicas as data and traffic grow

#### **Interviewer:**

How do new or updated records get into the search index?

#### **Himanshu:**

Indexing is kept separate from searching so heavy index updates do not slow down queries. When a record changes, an event is published, and a background pipeline updates the index asynchronously. This means search results may lag the source data by a short time, which is an acceptable trade off because users care far more about fast search than about results being current to the millisecond.

#### **Interviewer:**

How do you return the most relevant results, not just any match?

#### **Himanshu:**

Matching is only half the job, ranking is the other half. The index stores signals like how often a term appears and how rare it is, and the search engine scores documents so the most relevant ones come first. You can add more signals like popularity or recency. For huge query volume you also cache the results of common searches so they do not hit the index every time.

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Searching billions of records needs an inverted index instead of scanning, spread across many machines.

My approach is to:

- use an inverted index so matches are instant lookups, not full scans
- shard the index so each query touches only a slice, and replicate for safety and load
- update the index asynchronously through a background pipeline
- rank results by relevance and cache popular searches

The key idea is to precompute where every term lives so search becomes a fast lookup over a distributed index.
