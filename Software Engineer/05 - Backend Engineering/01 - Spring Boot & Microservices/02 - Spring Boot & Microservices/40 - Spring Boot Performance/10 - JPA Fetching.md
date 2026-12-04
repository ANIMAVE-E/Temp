# JPA Fetching

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-jpa-fetching

*JPA fetching strategies control exactly when and how related entities get loaded from the database.*

![An entity query choosing between an eager fetch strategy loading associations immediately or a lazy strategy loading on first access](../images/spring-boot-microservices-a-to-z-jpa-fetching/1788694675460-782112072.png)

---

## 1. What is JPA Fetching?

JPA fetching is the set of rules deciding when a related entity or collection actually gets loaded from the database.

Every association in a JPA entity is either lazy or eager by default depending on its type.

The previous topic in this module described the N+1 problem which fetching strategy choices directly cause or fix.

Choosing the right strategy for each specific association is one of the highest leverage decisions in a JPA model.

Getting this wrong is the single most common source of both the N+1 problem and unnecessary over fetching.

> 💡 **Definition**
> 
> JPA fetching is the configuration that determines whether a related entity or collection loads immediately with its parent or only later on first access.

---

## 2. Why JPA Fetching Matters

The default fetch type for many association types is not always the right choice for every situation.

Picking deliberately instead of accepting the default avoids both wasted eager loads and accidental N+1 chains.

### What Deliberate Fetching Provides

- Predictable and intentional database access patterns
- Fewer accidental N+1 chains in production
- Less wasted work loading data a request never actually uses
- Clearer reasoning about exactly what a given query will cost

---

## 3. Analogy: Ordering A Combo Meal Versus Ordering Separately

Getting everything you need in one order beats making several separate trips to the counter.

> 💡 **Analogy**
> 
> A customer who knows they want a burger fries and a drink can order all three together as one combo. The counter prepares everything in a single trip and hands it over at once. A customer who is not sure what else they want orders just the burger first and decides on fries and a drink later if they change their mind. JPA fetching offers this exact same choice for every association. An eager fetch is the combo order bringing everything back together. A lazy fetch waits and only goes back to the counter if that extra item actually gets requested.

![An order being placed either as one combo bringing everything together or as separate items fetched later](../images/spring-boot-microservices-a-to-z-jpa-fetching/1788694676094-410453590.png)

---

## 4. Core Concepts

A handful of concrete mechanisms give a developer full control over fetching behavior.

### 4.1 FetchType.LAZY And FetchType.EAGER

These two values on @OneToMany @ManyToOne and similar annotations set the default fetching behavior for that association.

### 4.2 JOIN FETCH In JPQL

A JOIN FETCH clause in a JPQL query loads a specific association together with its parent in one single query.

### 4.3 @EntityGraph

An @EntityGraph declares which associations to fetch eagerly for one specific repository method without changing the entity's default mapping.

### 4.4 Batch Fetching

The hibernate.default_batch_fetch_size property groups multiple lazy loads together into fewer batched queries.

---

## 5. How It Works

A repository method's fetch behavior depends on which of these mechanisms it actually uses.

1. A query executes and loads the requested parent entities
2. If the association is EAGER or a JOIN FETCH was used the related data loads in that same query
3. If the association is LAZY and no fetch join exists Hibernate creates a proxy instead of real data
4. Accessing that proxy for the first time triggers a separate query on demand
5. An @EntityGraph applied to the method changes this behavior for that specific call only
6. Batch fetching groups any remaining lazy loads together rather than firing one at a time

---

## 6. Architecture & Components

Several mechanisms give fine grained control over exactly how an association gets fetched.

- FetchType declared directly on the association mapping
- JOIN FETCH used inside a custom JPQL query
- @EntityGraph declared on a repository method
- hibernate.default_batch_fetch_size as a global batching fallback

| Strategy | Query Count | Best Fit |
|---|---|---|
| Default LAZY with no fetch help | One plus N on access | Associations rarely needed |
| JOIN FETCH | One | Associations always needed together |
| @EntityGraph | One for that method only | Associations needed only in specific use cases |
| Batch fetching | One plus a small number | Many lazy associations needed but a join is impractical |

---

## 7. Setup & Configuration

Batch fetching is enabled globally through a single Hibernate property.

**yaml**

```yaml
spring:
  jpa:
    properties:
      hibernate:
        default_batch_fetch_size: 25
```

This value groups up to twenty five pending lazy loads into a single IN clause instead of firing twenty five separate queries.

---

## 8. Basic Implementation

An @EntityGraph is a clean way to eagerly fetch an association only for the specific method that actually needs it.

**java**

```java
public interface AuthorRepository extends JpaRepository<Author, Long> {

    @EntityGraph(attributePaths = "books")
    List<Author> findAll();

    @Query("select a from Author a join fetch a.books where a.id = :id")
    Optional<Author> findWithBooksById(@Param("id") Long id);
}
```

The first method eagerly loads books only through this specific findAll override. The second uses an explicit JOIN FETCH for the same effect targeted at a single author.

---

## 9. Advanced Concepts

Two nuances come up often once fetching strategies move beyond a single simple association.

### 9.1 Fetching Multiple Collections At Once

Fetch joining two separate collection associations in the same query can create a cartesian product and inflate the result set dramatically.

### 9.2 Choosing Per Use Case Rather Than Globally

The right fetch strategy often differs between a listing endpoint and a detail endpoint for the exact same entity.

---

## 10. Practical / Real-World Usage

Picture an author detail page that needs both books and a biography while a listing page needs neither.

- The listing endpoint uses the plain lazy findAll method and never touches the books association
- The detail endpoint calls findWithBooksById using a JOIN FETCH to load books in the same query
- Neither endpoint pays for data it does not actually need
- Both endpoints stay fast regardless of how many books or authors exist

---

## 11. Error Handling & Troubleshooting

Fetching related issues tend to cluster around a small number of very recognizable mistakes.

| Problem | Likely Cause | Fix |
|---|---|---|
| LazyInitializationException outside a transaction | A lazy association was accessed after the session already closed | Fetch the needed data inside the transaction or use a fetch join |
| Query returns far more rows than expected | Fetch joining two collections at once creates a cartesian product | Fetch only one collection eagerly per query |
| Every request loads data it never actually uses | An association is marked EAGER globally without real justification | Switch to LAZY and fetch selectively per use case |

> **Note**
> 
> A LazyInitializationException almost always means the fix belongs at the query level not by making everything eager.

---

## 12. Testing Performance & Security

### Testing

Test each repository method's actual query count to confirm the intended fetch strategy is really in effect.

### Performance

Choosing the right fetch strategy per use case is directly responsible for avoiding both the N+1 problem and unnecessary over fetching.

### Security

Avoid eagerly fetching sensitive related data that a given endpoint should never expose in the first place.

---

## 13. Best Practices

- Default new associations to LAZY unless a strong reason says otherwise
- Use JOIN FETCH or @EntityGraph for the specific use cases that actually need eager data
- Never fetch join two collections in the same query
- Enable batch fetching as a safety net for remaining lazy access patterns
- Choose fetch strategy per endpoint rather than applying one global rule everywhere

### Key Takeaway

1. JPA fetching controls exactly when related data gets loaded from the database
2. LAZY by default with targeted eager fetching per use case is the safest general approach
3. JOIN FETCH and @EntityGraph give precise per query control
4. Correct fetching strategy is the direct fix for the N+1 problem covered earlier in this module

