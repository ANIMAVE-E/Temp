# N+1 Problem

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-n-1-problem

*The N+1 problem happens when loading one list of records quietly triggers a separate query for every single item in that list.*

![One query loading a list followed by a loop that triggers one extra query per item resulting in many extra queries](../images/spring-boot-microservices-a-to-z-n-1-problem/1788694674196-719484434.png)

---

## 1. What is the N+1 Problem?

The N+1 problem is a pattern where fetching N parent records results in one extra query for each of those N records.

It is one of the most common performance mistakes in any application built on JPA or Hibernate.

A single innocent looking loop over lazily loaded associations is almost always the culprit.

The previous topic covered general query optimization while this topic zooms in on this one specific pattern.

The next topic in this module covers JPA fetching strategies which are the direct fix for this exact problem.

> 💡 **Definition**
> 
> The N+1 problem is a pattern where one query loads N parent records and a separate additional query then fires for each of those N records individually.

---

## 2. Why the N+1 Problem Matters

A page that should cost one or two queries can silently cost hundreds once real data volume appears.

The problem is invisible with a handful of test rows and painfully obvious the moment real production data shows up.

### What Fixing It Provides

- A fixed small number of queries regardless of how many rows are returned
- Response times that stay stable as data volume grows
- Reduced load on the database from unnecessary round trips
- Fewer surprises between a small test dataset and real production data

---

## 3. Analogy: A Courier Making One Trip Per Package

A courier who drives across town separately for every single package is wasting almost the entire day driving.

> 💡 **Analogy**
> 
> A delivery company picks up ten packages heading to the same neighborhood. A poorly run courier drives back to the warehouse and back out again for every single package resulting in ten separate round trips. A well run courier loads all ten packages into one truck and delivers them in a single trip. The N+1 problem is the poorly run courier. One query fetches the list of parents and then a separate trip to the database fires for every single related record instead of fetching them all together.

![Ten packages either being delivered as ten separate trips or loaded into one truck for a single efficient trip](../images/spring-boot-microservices-a-to-z-n-1-problem/1788694674849-897714560.png)

---

## 4. Core Concepts

Understanding why this happens requires understanding how lazy loading actually behaves.

### 4.1 Lazy Loading

A lazily loaded association is not fetched until the exact moment code first accesses it.

### 4.2 The Loop Trigger

Iterating over a list of parents and accessing a lazy association inside that loop triggers one query per iteration.

### 4.3 Detecting It

Enabling SQL logging quickly reveals a suspicious repeating pattern of nearly identical queries.

### 4.4 The General Fix

Fetching the needed associations up front in the original query removes the extra per row queries entirely.

---

## 5. How It Works

The problem unfolds in a very predictable sequence.

1. A repository method loads a list of parent entities with one query
2. Application code loops over that list to display or process each parent
3. Inside the loop code accesses a lazily loaded association on each parent
4. Hibernate fires a brand new query to load that association for the current row
5. The exact same pattern repeats for every single row in the original list
6. What should have been one or two queries becomes N plus one queries total

---

## 6. Architecture & Components

A few pieces combine to create the conditions for this problem.

- The original query loading the list of parent entities
- Lazy associations mapped with FetchType.LAZY
- Application code that iterates and accesses those associations
- Hibernate's session which silently issues each extra query on demand

| Pattern | Query Count For 100 Parents |
|---|---|
| Naive loop over lazy associations | One hundred and one queries |
| Fetch join or entity graph used up front | One single query |

---

## 7. Setup & Configuration

Enabling SQL logging is the fastest way to actually confirm this problem is happening.

**yaml**

```yaml
logging:
  level:
    org.hibernate.SQL: DEBUG
    org.hibernate.orm.jdbc.bind: TRACE
```

A repeating burst of nearly identical single row queries in the log is the clearest possible signal of N+1 in progress.

---

## 8. Basic Implementation

A naive repository method combined with a naive loop is a textbook example of the problem.

**java**

```java
List<Author> authors = authorRepository.findAll();
for (Author author : authors) {
    System.out.println(author.getBooks().size());
}
```

Each call to getBooks triggers a fresh query since the books association stays lazy unless configured otherwise. One list load turns into one query per author.

---

## 9. Advanced Concepts

Two techniques go beyond simply noticing the problem and actually solve it well.

### 9.1 Fetch Joins And Entity Graphs

A JOIN FETCH clause or an @EntityGraph loads the parent and its association together in a single query. The next topic covers both in depth.

### 9.2 Batch Fetching

The hibernate.default_batch_fetch_size property groups many individual lazy loads into far fewer batched queries when a full fetch join is not practical.

---

## 10. Practical / Real-World Usage

Picture an author listing page that grows dramatically slower the moment real production data arrives.

- SQL logging reveals one query per author instead of a single combined query
- The team adds a JOIN FETCH clause to the repository query loading books alongside authors
- The exact same page now issues one single query regardless of how many authors exist
- Response time on the page becomes stable even as the author list keeps growing

---

## 11. Error Handling & Troubleshooting

This problem is usually easy to fix once it is actually identified correctly.

| Problem | Likely Cause | Fix |
|---|---|---|
| Page gets much slower with more rows | A lazy association is being accessed inside a loop | Fetch the association up front with a JOIN FETCH or entity graph |
| SQL log shows repeated nearly identical queries | Classic N+1 pattern triggered by lazy loading | Apply batch fetching or a fetch join depending on the case |
| Fetch join returns duplicate parent rows | A join against a collection multiplies parent rows | Use DISTINCT in the query or switch to an entity graph |

> **Note**
> 
> The clearest sign of N+1 is a burst of nearly identical queries appearing right after one initial query in the log.

---

## 12. Testing Performance & Security

### Testing

Assert on the actual number of queries issued during a test using a query counting tool to catch regressions early.

### Performance

N+1 problems are one of the most common causes of an application that performs fine in testing but poorly in production.

### Security

No direct security impact exists here beyond the general risk of any endpoint becoming slow enough to enable denial of service.

---

## 13. Best Practices

- Enable SQL logging during development to catch this pattern early
- Prefer a fetch join or entity graph whenever a collection will definitely be accessed
- Use batch fetching when a full fetch join is not practical
- Test with realistic data volume rather than a handful of rows
- Add automated query count assertions to critical endpoints

### Key Takeaway

1. The N+1 problem turns one intended query into N extra queries
2. Lazy loading accessed inside a loop is almost always the direct cause
3. Fetch joins entity graphs and batch fetching are the standard fixes
4. This problem is invisible with small test data and severe with real production data

