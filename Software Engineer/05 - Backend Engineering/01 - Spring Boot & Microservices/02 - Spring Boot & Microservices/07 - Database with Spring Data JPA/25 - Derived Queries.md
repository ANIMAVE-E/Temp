# Derived Queries

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-derived-queries

*Derived Queries are the actual queries Spring Data builds by parsing a repository method's name against its supported keyword grammar.*

![Derived query built from method signature no query string written](../images/spring-boot-microservices-a-to-z-derived-queries/1787293185593-358527561.png)

---

## 1. What is a Derived Query?

A derived query is the concrete JPQL or SQL query produced from parsing a query method's name.

The name itself never contains any actual query syntax. Every piece of logic comes purely from recognized keywords.

Understanding the underlying keyword grammar makes it possible to express fairly rich logic through naming alone.

> 💡 **Definition**
> 
> A Derived Query is the concrete query Spring Data generates by parsing a repository method name's keyword structure.

---

## 2. Why Derived Queries Matter

Knowing the grammar in depth avoids trial and error guessing when naming a new repository method.

### What understanding derivation gives you

- Confidence naming methods that parse correctly on the first try
- The ability to express filtering sorting and counting through naming
- A clear sense of when a name is approaching its practical limit
- Fewer runtime PropertyReferenceException surprises
- Faster iteration without switching to explicit queries prematurely

---

## 3. Analogy: The Mad Libs Template

Think of a derived query like a Mad Libs template. Filling in the blanks with the right words assembles the full sentence automatically.

> 💡 **Analogy**
> 
> The template already knows the sentence structure. Supplying the right words in the right slots is all that is required.

![Mad libs template fill in the blanks sentence assembles itself](../images/spring-boot-microservices-a-to-z-derived-queries/1787293186163-313047208.png)

---

## 4. Core Concepts

Three broad keyword categories make up the full derivation grammar.

- Subject keywords like findBy countBy and existsBy
- Predicate keywords like And Or and Between joining conditions
- Comparison keywords like GreaterThan Like and IsNull
- Result modifiers like OrderBy and Top for shaping output

![Subject keywords predicate keywords comparison keywords](../images/spring-boot-microservices-a-to-z-derived-queries/1787293186259-723379457.png)

---

## 5. How It Works

The provider parses a method's full signature including its name and parameter list at startup.

That parsing builds an internal predicate tree which then gets translated directly into the final JPQL query.

![Method signature parsed predicate tree built jpql generated from tree](../images/spring-boot-microservices-a-to-z-derived-queries/1787293186410-187794667.png)

---

## 6. Architecture & Components

Derivation sits as a translation layer between the method signature and the final executed query.

- The keyword grammar defining every recognized term
- The parser matching a method name against that grammar
- The predicate tree representing the parsed logical structure
- The JPQL generator translating that tree into a real query

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A derived query combining a comparison keyword with sorting.

**java**

```java
public interface ProductRepository extends JpaRepository<Product, Long> { List<Product> findByPriceGreaterThanOrderByPriceAsc(Double price);
}
```

---

## 9. Advanced Concepts

The OrderBy keyword lets sorting logic get baked directly into the method name rather than being passed as a separate Sort parameter.

This works well for a fixed always applied sort order but becomes awkward the moment sorting needs to vary at runtime.

![Order by keyword in name sorting baked into the query](../images/spring-boot-microservices-a-to-z-derived-queries/1787293186551-713716417.png)

---

## 10. Practical / Real-World Usage

findByPriceGreaterThanOrderByPriceAsc combining a comparison and a fixed sort into a single derived query is a common real world example.

![Find by price greater than order by price ascending filter and sort combined](../images/spring-boot-microservices-a-to-z-derived-queries/1787293186646-43225235.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| PropertyReferenceException at startup | Keyword misapplied to a field of an incompatible type | Check the field type supports the keyword being used |
| Query returns nothing unexpectedly | Comparison keyword logic does not match the intended condition | Re-verify the keyword expresses the intended comparison |
| OrderBy has no effect | Sort keyword misspelled or field name does not match | Correct the OrderBy segment to match the exact field name |
| Method fails to parse entirely | Grammar exceeded by an overly complex combination of keywords | Simplify the name or switch to an explicit Query annotation |

> **Note**
> 
> Every derived query keyword has documented type requirements worth checking before combining unfamiliar ones together.

---

## 12. Testing, Performance & Security

### Testing

Test derived queries with edge case inputs confirming the generated logic behaves exactly as the method name implies.

### Performance

Derived queries perform identically to equivalent hand written JPQL since they compile down to the same execution path.

### Security

Parameters bound through derived queries are automatically parameterized offering the same injection protection as any prepared statement.

---

## 13. Best Practices

- Learn the core keyword grammar rather than guessing method names
- Keep OrderBy in a method name only for a fixed sort order
- Verify field types support the comparison keywords being used
- Switch to Query once combined keywords hurt readability
- Test derived queries as rigorously as explicitly written ones

### Key Takeaway

1. Derived queries are built entirely from a parsed method name
2. A defined keyword grammar covers subjects predicates and comparisons
3. OrderBy can bake a fixed sort order directly into the method name
4. Well understood grammar avoids trial and error naming mistakes

