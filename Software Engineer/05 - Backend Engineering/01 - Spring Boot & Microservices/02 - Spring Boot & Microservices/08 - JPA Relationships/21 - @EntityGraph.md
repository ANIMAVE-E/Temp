# @EntityGraph

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-entitygraph

*@EntityGraph supports both an inline ad hoc form and a reusable named form declared once on the entity class itself.*

![Entity graph details type fetch or load value references a name](../images/spring-boot-microservices-a-to-z-entitygraph/1787579040995-340809974.png)

---

## 1. What is @EntityGraph in Depth?

Beyond the basic attributePaths form @EntityGraph also exposes a type attribute controlling exactly how it interacts with the entity's default fetch settings.

It can reference a NamedEntityGraph declared once on the entity class instead of listing paths inline every time.

Understanding both forms helps decide when reuse pays off versus a quick inline declaration.

> 💡 **Definition**
> 
> @EntityGraph supports an inline ad hoc form and a reusable named form referencing a NamedEntityGraph on the entity.

---

## 2. Why Its Deeper Options Matter

The type attribute changes real behavior for associations not listed in the graph at all.

### What understanding these options gives you

- Clarity on the difference between FETCH and LOAD semantics
- The ability to reuse a consistent fetch shape across methods
- Confidence choosing named versus ad hoc entity graphs
- Fewer surprises around associations left out of the graph
- A cleaner repository interface through reusable named graphs

---

## 3. Analogy: The Named Template Reused Often

Think of a named entity graph like a template reused often across several documents instead of retyping the same layout each time.

> 💡 **Analogy**
> 
> A one off document does not need a saved template. A frequently repeated layout absolutely benefits from being saved once.

![Named template reused often ad hoc one off version too both forms available](../images/spring-boot-microservices-a-to-z-entitygraph/1787579041504-98397003.png)

---

## 4. Core Concepts

A handful of ideas cover the deeper mechanics of EntityGraph.

- EntityGraphType.FETCH treating listed paths as the complete fetch plan
- EntityGraphType.LOAD keeping default fetch behavior for everything else
- NamedEntityGraph declared once directly on the entity class
- The value attribute on EntityGraph referencing that name

![Entity graph type fetch entity graph type load named entity graph on entity](../images/spring-boot-microservices-a-to-z-entitygraph/1787579041654-487411880.png)

---

## 5. How It Works

A named graph gets declared once through NamedEntityGraph on the entity and referenced later by its string name.

An ad hoc graph instead gets declared directly inline on the repository method without any separate named declaration at all.

![Named graph declared once referenced by string value ad hoc graph declared inline](../images/spring-boot-microservices-a-to-z-entitygraph/1787579041773-860218492.png)

---

## 6. Architecture & Components

EntityGraph's deeper form interacts with both the entity class and the repository interface.

- NamedEntityGraph declared on the entity class itself
- Its name referenced later through EntityGraph's value attribute
- The type attribute choosing FETCH or LOAD semantics
- The generated query respecting whichever semantics apply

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

A named entity graph declared on Order and reused across a repository method.

**java**

```java
@Entity
@NamedEntityGraph(name = "Order.withItems", attributeNodes = @NamedAttributeNode("items"))
public class Order { // fields
} public interface OrderRepository extends JpaRepository<Order, Long> { @EntityGraph(value = "Order.withItems") List<Order> findAll();
}
```

---

## 9. Advanced Concepts

With type FETCH any association not listed in the graph is treated as excluded and effectively loaded lazily.

With type LOAD associations not listed simply keep their normal default fetch behavior as declared on the entity itself.

![Fetch excludes unlisted associations load keeps default fetch for rest](../images/spring-boot-microservices-a-to-z-entitygraph/1787579041870-329028124.png)

---

## 10. Practical / Real-World Usage

A NamedEntityGraph called Order.withItems referenced consistently across multiple repository methods for a stable reused fetch shape is a common real world usage of the named form.

![Named entity graph order with items referenced in multiple methods consistent reused fetch shape](../images/spring-boot-microservices-a-to-z-entitygraph/1787579041969-319510323.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Named entity graph not found | Name mismatch between NamedEntityGraph and EntityGraph value | Match the referenced name exactly to the declared graph |
| Unexpected lazy association after applying FETCH type | Association simply excluded from the listed attribute nodes | Add the missing attribute node or switch to LOAD type |
| Duplicate graph definitions causing confusion | Similar named graphs declared inconsistently across the codebase | Consolidate to a single well documented named graph |
| Ad hoc graph feels repetitive across methods | Same attribute paths repeated inline on multiple methods | Convert to a named entity graph for shared reuse |

> **Note**
> 
> Choose FETCH when a strict fetch plan is required. Choose LOAD when only adding to existing defaults matters.

---

## 12. Testing, Performance & Security

### Testing

Test both named and ad hoc entity graphs confirming the intended associations load as expected in each case.

### Performance

Named entity graphs reduce duplicated configuration without adding any extra runtime overhead compared to ad hoc ones.

### Security

No special security consideration applies beyond the general care already needed around eagerly loaded data.

---

## 13. Best Practices

- Use named entity graphs when the same fetch shape repeats often
- Reserve ad hoc graphs for one off loading needs
- Choose FETCH or LOAD deliberately based on the actual intent
- Keep NamedEntityGraph declarations close to the entity they describe
- Document the purpose of each named graph for future readers

### Key Takeaway

1. EntityGraph supports both ad hoc and reusable named forms
2. FETCH excludes unlisted associations while LOAD keeps their defaults
3. NamedEntityGraph is declared once on the entity and referenced by name
4. Choosing the right form and type avoids repetitive configuration

