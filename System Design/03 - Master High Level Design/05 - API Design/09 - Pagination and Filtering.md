# Pagination and Filtering

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/pagination-and-filtering

The story starts with a query that worked perfectly in development.

**You're building a social media platform**. You write `SELECT * FROM posts ORDER BY created_at DESC`. It runs in 2ms. You ship it. Users start joining. The posts table grows to 50 million rows. The same query now takes 45 seconds, transfers 8 gigabytes of data, and crashes the client trying to parse it.

![A query that runs in milliseconds during development times out once the table reaches tens of millions of rows](../images/pagination-and-filtering/1785275745688-324560975.png)

You fix it with LIMIT 20.** Now the query is fast. But your mobile client needs to show more posts when the user scrolls down. How does it ask for the next 20? And if someone posted something new between the first and second page, does the user see it twice, or miss it entirely?

Then a product manager asks: "**Can we add a filter so users can see only posts from people they follow, within the last 7 days, with more than 10 likes, sorted by engagement?**"

These are the two problems this topic is about. Pagination is how you break large result sets into manageable chunks. Filtering is how you let clients specify which subset of data they need. Together they're one of the most underestimated surfaces of API design and one of the places where bad decisions compound expensively over time.

---

## 1. Why both matter together

**Pagination without filtering:** you return 20 items per page from a table with 50 million rows. Getting to page 2,500,000 takes 30 seconds. The client can't find what it needs without scrolling forever.

Filtering without pagination: you add `WHERE category = 'news'` and there are 3 million news posts. You return all 3 million in one response. The server runs out of memory. The network transfer takes minutes.

> **They compose:** filter the dataset to a manageable subset, then paginate through that subset. Done well, every page fetch is fast. Done badly, both problems survive.

---

## 2. Pagination: the three strategies

Fetch the next page by skipping a fixed number of rows and returning the following records.

### Strategy 1: Offset pagination

![Offset pagination skips a fixed number of rows before returning the next page](../images/pagination-and-filtering/1785396028050-286239461.png)

Offset pagination is the oldest and simplest pagination technique.

**The idea is straightforward: **skip a certain number of rows and return the next set of rows.

**javascript**

```javascript
SELECT * FROM posts
ORDER BY created_at DESC
LIMIT 20 OFFSET 400;
```

This query means, "**Skip the first 400 rows and return the next 20 rows.**" If each page contains 20 items, this is equivalent to requesting page 21.

### 1. API:

**javascript**

```javascript
GET /posts?page=21&per_page=20

GET /posts?offset=400&limit=20
```

#### 

### 2. What works well

Offset pagination is easy to understand and implement. Users can directly jump to any page number, such as page 10 or page 500, without visiting the previous pages first. It also works nicely with page navigation like "Page 1 of 2,400" because the system can easily calculate page numbers.

---

### 3. What breaks

The database cannot directly jump to row 401. To execute `OFFSET 400`, it still scans the first 400 rows, discards them, and then returns the next 20 rows. As the offset grows, the query becomes slower.

For example:

**javascript**

```javascript
LIMIT 20 OFFSET 1000000
```

The database scans and discards one million rows before returning only 20 rows. Deep pages become extremely expensive.

Another problem is **data drift**. Suppose a user opens page 1 and, before opening page 2, a new row is inserted at the top. All subsequent rows shift by one position. The user may see a duplicate row on page 2 or completely miss a row.

This makes offset pagination unsuitable for frequently changing datasets.

> **When to use: **Offset pagination works well for admin dashboards, reports, and search results where users want page numbers and data does not change frequently. It should generally be avoided for infinite scrolling feeds, social media timelines, and very large datasets with frequent inserts and updates.

---

### Strategy 2: Cursor Pagination (Keyset Pagination)

![Cursor pagination remembers the last item and fetches forward from it, never skipping rows](../images/pagination-and-filtering/1785275749274-96847752.png)

Cursor pagination does not skip rows like offset pagination. Instead, it remembers the position of the last item returned and fetches the next set of records starting from that point. The database query becomes "give me the next 20 rows after this cursor."

**javascript**

```javascript
First Page

SELECT *
FROM posts
ORDER BY created_at DESC
LIMIT 20;

Next Page

SELECT *
FROM posts
WHERE created_at < '2024-01-15 10:23:45'
ORDER BY created_at DESC
LIMIT 20;

```

### 1. API

**javascript**

```javascript
GET /posts?limit=20
```

### 2. Why it matters

The database does not scan and discard old rows. It uses an index to jump directly to the cursor position. Because of this, page 5,000,000 is almost as fast as page 1. Performance remains consistent even on datasets containing millions of rows.

Another major advantage is stability. If new posts are inserted while the user is scrolling, pages do not shift. Users do not see duplicate records or miss any records.

#### 

### 3. What works well

Cursor pagination is extremely efficient for large datasets because every request performs an index seek instead of scanning millions of rows. It also works perfectly for continuously changing data because new inserts do not affect the results that the user has already seen.

#### 

### 4. What breaks

Cursor pagination does not support random page access. A user cannot directly jump to page 500 because the system needs the cursor from page 499 first. It also does not work well with page-number navigation like "Page 42 of 500."

Another requirement is that the cursor column must be indexed and sortable. If multiple rows can have the same cursor value, additional handling is required.

#### 

### 5. Cursor implementation: Handling duplicate values

![Using only a timestamp as the cursor breaks down the moment two rows share the exact same value](../images/pagination-and-filtering/1785275750936-907684617.png)

A common mistake is using only `created_at` as the cursor. Multiple posts may have exactly the same timestamp, which can lead to duplicate or missing records.

The solution is to use a **composite cursor:**

**javascript**

```javascript
SELECT *
FROM posts
WHERE (created_at, id) < ('2024-01-15 10:23:45', 'post-123')
ORDER BY created_at DESC, id DESC
LIMIT 20;
```

The cursor now contains both `created_at` and `id`, guaranteeing unique ordering.

> **When to use: **Cursor pagination is the preferred choice for infinite scrolling feeds, social media timelines, chat applications, notification feeds, and any large dataset that changes frequently. It should generally be avoided when users need page numbers or need to jump directly to a specific page.

---

### Strategy 3: Seek Method (Page Tokens)

![The seek method hands the client an opaque page token that resumes exactly where the last response left off](../images/pagination-and-filtering/1785396028050-442011936.png)

The seek method is commonly used by search engines such as Elasticsearch, Solr, and Algolia. Instead of using page numbers or offsets, the server returns a page token with the first response. The client sends this token back to fetch the next page of results.

**javascript**

```javascript
Request:

GET /search?q=distributed+systems&limit=20



Response:

{
  "data": [...],
  "next_page_token": "eyJzb3J0IjpbMTcxNTQzMjAwMCwiZG9jLTEyMyJdfQ==",
  "has_more": true
}
```

Next **Request**:

**javascript**

```javascript
GET /search?q=distributed+systems&limit=20&page_token=eyJzb3J0IjpbMTcxNTQzMjAwMCwiZG9jLTEyMyJdfQ==
```

The page token usually contains the sort values of the last document returned and is opaque to the client.

---

### 1. Why it matters

Search engines cannot efficiently support deep pagination using `OFFSET`. A query like page 10,000 would require scanning and sorting millions of documents. Page tokens allow the search engine to continue from the last result directly, making pagination fast and scalable.

---

### 2. What works well

Performance remains consistent even for deep pages because the search engine does not need to re-scan earlier results. It also works well with distributed search systems where results come from multiple shards.

---

### 3. What breaks

There is no random page access. Users cannot jump directly to page 500 because they need the token from page 499 first.

Page tokens are also tied to a particular search result and sorting order. If the search query changes, the old token becomes invalid.

---

> **When to use: **The seek method is ideal for search engines, full-text search, log analytics, and document search systems built on Elasticsearch, Solr, or Algolia.

For normal database-backed APIs, cursor pagination is usually the simpler and preferred approach.

---

## 3. Filtering: designing the query interface

Filtering lets clients express "which subset of data do I want?" The design question is: how do you express complex filter logic in an HTTP API without reinventing SQL?

### 1. Simple Field-Based Filtering

Filtering allows clients to request only the records they are interested in by adding conditions to the URL.

**javascript**

```javascript
GET /posts?author_id=123
GET /posts?status=published
GET /posts?category=tech&status=published
GET /posts?min_likes=100&max_likes=1000
GET /posts?created_after=2024-01-01&created_before=2024-02-01
```

The server converts these query parameters into database conditions and returns only the matching records. This approach is simple, easy to understand, and works for most APIs.

---

### 2. Sorting

Sorting controls the order in which the records are returned.

**javascript**

```javascript
GET /posts?sort=created_at:desc
GET /posts?sort=-created_at          (minus prefix = descending)
GET /posts?sort=likes:desc,created_at:desc  (multi-field)
GET /posts?order_by=likes&order=desc
```

The same data can be returned in different orders, such as newest posts first or most liked posts first. Sorting is almost always used together with filtering and pagination.

Internally: build a whitelist of sortable fields. Never allow arbitrary SQL injection via sort parameters:

**javascript**

```javascript
import java.util.Set;

public class SortUtil {

    private static final Set<String> SORTABLE_FIELDS =
            Set.of("created_at", "likes", "title", "author_name");

    private static final Set<String> SORT_DIRECTIONS =
            Set.of("asc", "desc");

    public static String buildOrderClause(String sortParam) {
        String[] parts = sortParam.split(":", 2);

        String field = parts[0];
        String direction = parts.length > 1 ? parts[1] : "asc";

        if (!SORTABLE_FIELDS.contains(field)) {
            throw new IllegalArgumentException("Cannot sort by " + field);
        }

        if (!SORT_DIRECTIONS.contains(direction.toLowerCase())) {
            throw new IllegalArgumentException("Invalid sort direction");
        }

        return field + " " + direction.toUpperCase();
    }

    public static void main(String[] args) {
        System.out.println(buildOrderClause("likes:desc"));
        // Output: likes DESC

        System.out.println(buildOrderClause("title"));
        // Output: title ASC
    }
}
```

### 

### 3. Field Selection (Sparse Fieldsets)

Field selection allows clients to request only the fields they need instead of the entire object.

**javascript**

```javascript
GET /posts?fields=id,title,author.name,likes
GET /users?include=name,email&exclude=password_hash,internal_notes
```

Instead of returning every field of a post, the server returns only `id`, `title`, and `likes`. This reduces response size, saves network bandwidth, and improves performance, especially for mobile applications.

---

### 4. Complex Filtering

Complex filtering is used when simple query parameters are not enough to express the required conditions.

**javascript**

```javascript
POST /posts/search

{  "category": "tech",  "min_likes": 1000,  "author_ids": [1, 2, 3]}
```

This approach supports complex conditions such as OR logic, nested filters, and multiple combinations that are difficult to represent in a URL. It is commonly used in search systems, analytics platforms, and reporting APIs.

**javascript**

```javascript
# What you want to express:
# posts where (category = 'tech' OR likes > 1000) AND author_id IN (1,2,3)

# Hard to express cleanly in query params
# ?category=tech&min_likes=1000   -- this is AND, not OR

# GraphQL handles it naturally:
query {
  posts(
    where: {
      OR: [
        { category: { eq: "tech" } }
        { likes: { gt: 1000 } }
      ]
      author_id: { in: [1, 2, 3] }
    }
  ) { id title }
}
```

If your filtering requirements are this complex, consider GraphQL (which makes arbitrary filter expressions natural) or OData

(which has a standardised filter syntax: `$filter=(category eq 'tech' or likes gt 1000) and author_id in (1,2,3)`).

For most REST APIs, the point where filter complexity exceeds what query parameters handle cleanly is the signal to accept a POST body with a filter object, or to evaluate GraphQL.

---

## 4. Database indexing: Where pagination and filtering actually live

Pagination and filtering are only fast when the database has the right indexes. Without indexes, the database ends up scanning millions of rows, and even a perfectly designed API becomes slow.

---

### 1. Index the Sort Column

If you sort by `created_at`, that column should be indexed.

**javascript**

```javascript
SELECT *
FROM posts
ORDER BY created_at DESC
LIMIT 20;
```

**javascript**

```javascript
CREATE INDEX idx_posts_time
ON posts(created_at DESC);
```

Without the index, the database scans the entire table and then sorts the results. With the index, it can directly read the rows in the correct order.

---

### 2. Index Filterable Columns

If clients frequently filter by a column, that column should be indexed.

**javascript**

```javascript
SELECT *FROM posts
WHERE category = 'tech';
```

**javascript**

```javascript
CREATE INDEX idx_posts_category
ON posts(category);
```

Without the index, the database checks every row in the table. With the index, it jumps directly to the matching rows.

---

### 3. Composite Indexes

Many APIs filter and sort at the same time.

**javascript**

```javascript
SELECT *FROM posts
WHERE author_id = 123
ORDER BY created_at DESC
LIMIT 20;
```

**javascript**

```javascript
CREATE INDEX idx_posts_author_time
ON posts(author_id, created_at DESC);
```

The database first filters by `author_id` and then immediately gets the rows in the correct order. No additional sorting step is needed.

---

**javascript**

```javascript
SELECT *FROM posts
WHERE status = 'published'  AND author_id = 123ORDER 
BY created_at DESC
LIMIT 20;
```

**javascript**

```javascript
CREATE INDEX idx_posts_status_author_time
ON posts(status, author_id, created_at DESC);
```

This single index handles both filtering and sorting efficiently.

---

### 4. Cursor Pagination Index

Cursor pagination usually needs an index on both the sort column and the primary key.

**javascript**

```javascript
SELECT *FROM posts
WHERE (created_at, id) < (:created_at, :id)
ORDER BY created_at DESC, id DESC
LIMIT 20;
```

**javascript**

```javascript
CREATE INDEX idx_posts_time
ON posts(created_at DESC, id DESC);
```

The database can directly seek to the cursor position instead of scanning previous rows, which makes cursor pagination extremely fast.

---

### 5. Covering Indexes

Sometimes the API only returns a few columns.

**javascript**

```javascript
SELECT id, title, likes
FROM posts
WHERE author_id = 123
ORDER BY created_at DESC
LIMIT 20;
```

**javascript**

```javascript
CREATE INDEX idx_posts_cover
ON posts(author_id, created_at DESC)
INCLUDE (id, title, likes);
```

All required data already exists inside the index. The database can answer the query by reading only the index and never touching the main table, making the query even faster.

---

## 5. Common mistakes and how to avoid them

- Allowing arbitrary offsets without limits.** A client requests `OFFSET 50000000 LIMIT 20`. Your database tries to scan 50 million rows. Set a maximum offset (e.g., 10,000) and return an error beyond that, with a message suggesting filters to narrow the result set.
- No default ordering.** `SELECT * FROM posts LIMIT 20` with no `ORDER BY` returns rows in arbitrary order often primary key order, but not guaranteed by SQL. Pagination is undefined without a deterministic sort. Always specify an order.
- Trusting client-provided sort fields without whitelisting.** `GET /posts?sort=password_hash` or `GET /posts?sort=1;DROP TABLE posts--`. Always validate sort field names against an explicit whitelist.
- Returning too many fields by default.** Returning all 50 columns including large text blobs on a list endpoint is wasteful. Have explicit list and detail views, or support sparse fieldsets.
- The N+1 query in filtering.** The filter returns 20 posts. Then you make 20 separate queries to fetch each post's author. Always JOIN or batch-fetch related data.
- Not including the cursor in the API response.** Clients need the `next_cursor` from the server they should not construct it themselves. The cursor format is an internal detail. Encode it opaquely (base64 JSON) so you can change the implementation without breaking clients.

---

## 6. Combining everything A real API design

**javascript**

```javascript
# List posts with filtering, sorting, and cursor pagination

GET /posts
  ?author_id=123          # filter: specific author
  &status=published        # filter: published only
  &category=tech           # filter: tech category
  &min_likes=10            # filter: minimum engagement
  &created_after=2024-01-01 # filter: date range
  &sort=likes:desc         # sort: most liked first
  &limit=20                # page size
  &cursor=eyJ...           # cursor from previous page
  &fields=id,title,likes   # sparse fieldsets

# Response

{
  "data": [
    {"id": "p1", "title": "...", "likes": 450},
    {"id": "p2", "title": "...", "likes": 380},
    ...
  ],

  "next_cursor": "eyJsaWtlcyI6MzgwLCJpZCI6InAyIn0=",
  "prev_cursor": "eyJsaWtlcyI6NDUwLCJpZCI6InAxIn0=",
  "has_more": true,
  "page_size": 20,
  "filters_applied": {
    "author_id": "123",
    "status": "published",
    "category": "tech",
    "min_likes": 10,
    "created_after": "2024-01-01"
  }
}
```

The `filters_applied` in the response is a useful practice it echoes back what filters were actually applied, making it easy to debug and helps clients confirm their filters were understood correctly.

---

## 7. HLD interview How to talk about this

When designing a social media feed, search API, or any data-heavy system, pagination and filtering should come up naturally.

- Name the choice and justify it.** "For the user's home feed infinite scroll through posts from followed accounts I'd use cursor pagination. Offset pagination has two problems here: performance degrades at depth (users who scroll a lot hit slow pages), and new posts cause duplicates or gaps as the user scrolls. Cursor pagination anchors to a specific position in the dataset and is O(log n) at any depth."
- Show you know when to use offset.** "For the admin dashboard showing all orders, I'd use offset pagination with page numbers. Admins want to jump to page 50 to find an order from last Tuesday. The dataset is smaller, admins rarely go past page 100, and they need the total count to know how many orders are in the system."
- Address filtering and indexing together.** "The filter combinations drive the index design. If users frequently filter by author, status, and sort by time which is the most common feed query I'd create a composite index on (author_id, status, created_at DESC). Without that index, every feed load is a full table scan on a 50-million-row table."
- Mention the total count problem.** "Cursor pagination doesn't naturally support total count you'd need a separate COUNT() which is expensive on large filtered datasets. For the feed, I'd omit total count entirely and just return has_more. For the search results page where users expect '1,234 results found,' I'd either accept the COUNT(*) cost with caching, or use an approximate count from the search engine."
- Handle the edge cases.** "Two things to get right: the cursor must be a composite of sort value + ID to handle ties in the sort column. And filters must be validated against a whitelist before hitting the database you can't let arbitrary client-supplied field names reach your SQL."

**The depth that separates strong answers:** knowing not just which strategy to use, but why the other strategies fail for the specific use case, and how the database layer (indexing, query planning) determines whether the strategy actually performs in production.
