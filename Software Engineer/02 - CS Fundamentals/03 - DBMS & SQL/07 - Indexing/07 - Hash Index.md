# Hash Index

*DBMS & SQL › Indexing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/hash-index

The previous topic covered the B-Tree, the default, general purpose index structure. This topic covers the hash index, a more specialized structure built purely for extremely fast exact equality lookups, at the cost of not supporting range queries at all.

Knowing when a hash index genuinely helps, and when it simply cannot do the job a B-Tree can, rounds out your understanding of index structures.

![A value passed through a hash function, landing directly in a bucket for a fast, direct lookup](../images/hash-index/1786040491759-937876946.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a session lookup system needed extremely fast exact matches on a session token, always looked up by its exact value, never by a range or a sorted scan. A hash index on that session token column gave them a direct, constant time lookup, computing a hash of the token and jumping straight to the right bucket, without the multiple step tree traversal a B-Tree would need. Since they never needed a range query on session tokens, this specialized tradeoff genuinely paid off.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A general purpose B-Tree index, while excellent for both range and equality queries, is not always the absolute fastest option for a workload that only ever needs exact equality lookups.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A hash index trades away range query support entirely, in exchange for extremely fast exact equality lookups, a deliberate, specialized tradeoff worth understanding for the right use case.

---

## 2. Core Concepts

### 2.1 What a hash index is

A hash index applies a hash function to the indexed value, converting it into a fixed size number that directly determines which bucket to store, and later look up, that value in.

### 2.2 Hash function

A hash function takes an input value and produces a fixed size, effectively unique number, used to determine the bucket location for a fast, direct lookup.

### 2.3 Only supports equality

Because a hash function scrambles the input value into a bucket location, a hash index has no meaningful concept of order, which means it cannot support range queries at all, only exact equality matches.

### 2.4 Constant time lookup

A hash index lookup is effectively constant time, computing the hash and jumping directly to the bucket, generally faster than the multiple step traversal a B-Tree needs, for the specific case of exact equality.

### 2.5 When to actually use one

A hash index makes sense specifically when a column is only ever queried with exact equality, never with a range, a sort, or a partial match.

| Query Type | Hash Index | B-Tree Index |
|---|---|---|
| Exact equality (WHERE x = value) | Very fast | Fast |
| Range (WHERE x BETWEEN a AND b) | Not supported | Fast |
| Sorting (ORDER BY x) | Not supported | Fast |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, a hash index lookup**
> 
> - A query filters on exact equality, like WHERE session_token equals a specific value.
> - The database applies the hash function to that value.
> - The hash function output points directly to a specific bucket.
> - The database checks that bucket, finding the matching row pointer directly, without traversing a tree structure at all.

![An email address passed through a hash function, producing a fixed size number that determines the bucket location](../images/hash-index/1786040493782-666925208.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A hash index is genuinely great for exact equality lookups, but is completely useless for a range query, since scrambled hash values carry no meaningful order.

![A hash index working well for an exact equality match, but being useless for a range query](../images/hash-index/1786040495467-891929000.png)

A B-Tree supports both equality and range queries with one structure, while a hash index supports only equality, but can be very fast specifically for that one case.

![A B-Tree supporting both equality and range queries, a hash index supporting only equality, but very fast for it](../images/hash-index/1786040497099-281360629.png)

---

## 5. Examples

### 5.1 A simple example

A hash index on a session_token column, used exclusively for exact token lookups during authentication.

### 5.2 A slightly bigger example

A hash index on an API key column, used only for exact matching during request authentication, never for a range or sorted query.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Caching systems and session stores commonly rely on hash based lookups internally, precisely because their access pattern is always an exact key match, never a range. Relational databases offer this same hash index option for columns with that exact same access pattern, though in practice many teams simply use the default B-Tree, since it still performs well for equality lookups and keeps the option open for range queries later.

---

## 6. Code Implementation

Creating a hash index explicitly for a column used only in exact equality lookups.

```sql
-- Explicitly creating a hash index in PostgreSQL.
CREATE INDEX idx_sessions_token_hash ON sessions USING HASH (session_token);

-- This works well, an exact equality match.
SELECT * FROM sessions WHERE session_token = 'abc123xyz';

-- This cannot use the hash index at all, no range support.
-- SELECT * FROM sessions WHERE session_token BETWEEN 'a' AND 'z';
```

---

## 7. Libraries & Ecosystem

- PostgreSQL, supporting hash indexes explicitly through the USING HASH clause.
- MySQL with the Memory storage engine, using hash indexes by default for in memory tables.
- Redis and similar key-value stores, relying on hashing internally for their core, exact key lookup behavior.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A hash index offers very fast, effectively constant time lookups for exact equality matches.
- It can be smaller and simpler than a B-Tree for a purely equality focused workload.
- It is a genuinely good fit for token, key, or session style lookups.

### 8.2 Limitations

- It offers no support at all for range queries or sorting.
- It is used far less often in practice than the default, more flexible B-Tree index.
- Choosing a hash index locks you out of ever running an efficient range query on that column later, without adding a different index.

### 8.3 Alternatives to consider

For most real, everyday columns, a B-Tree already handles equality lookups well enough, and keeps range query support available for the future, making it the safer, more flexible default choice.

---

## 9. Best Practices

- Use a hash index only for columns genuinely, exclusively queried by exact equality, never by range or sort.
- Default to a B-Tree index unless you have a specific, measured reason to choose a hash index instead.
- Reconsider a hash index choice if future requirements might ever need range queries on that same column.

---

## 10. Real Company Usage

Authentication and session systems sometimes use hash indexes specifically for token and key based lookups.

Most production applications default to B-Tree indexes even for equality heavy columns, favoring flexibility.

Specialized, high volume exact match systems, like caching layers, lean on hashing as their core lookup mechanism.

---

## 11. Hands-on Project

Practice creating and comparing a hash index against a B-Tree index.

1. Create a sessions table with a session_token column.
2. Add a hash index on session_token, and run an exact match query, checking EXPLAIN.
3. Attempt a range query on the same column, and observe it cannot use the hash index.
4. Compare this against a B-Tree index on the same column, which supports both query types.

---

## 12. Production Tips & Debugging

- Only choose a hash index after confirming, with real query patterns, that a column is genuinely never used in a range query.
- Watch for future requirements that might introduce a range query need on a hash indexed column.
- When in doubt, default to a B-Tree, its equality performance is already strong enough for most real needs.

> **Common mistake**
> 
> Choosing a hash index for a column purely for a small equality performance gain, without realizing it permanently rules out ever running an efficient range query on that column without adding a separate index later.

---

## 13. Summary

A hash index uses a hash function to enable extremely fast exact equality lookups, at the cost of not supporting range queries or sorting at all.

- It fits a narrow but genuine use case, columns queried exclusively by exact match, like tokens or keys.
- The default B-Tree remains the safer, more flexible choice for most real, everyday columns.
- The next topic covers index tradeoffs directly, pulling together the cost and benefit considerations across every index type covered in this module.

