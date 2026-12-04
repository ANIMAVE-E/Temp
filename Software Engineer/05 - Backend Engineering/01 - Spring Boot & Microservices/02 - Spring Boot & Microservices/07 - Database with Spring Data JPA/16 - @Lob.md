# @Lob

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-lob

*@Lob marks a field as a large object telling the database to use a storage type built for oversized text or binary data.*

![Lob annotation marks large object field stored beyond normal limits](../images/spring-boot-microservices-a-to-z-lob/1787292094128-50885819.png)

---

## 1. What is @Lob?

Regular columns have practical size limits that make them unsuitable for very large content.

@Lob signals that a field needs a large object column type instead of a normal bounded one.

The exact database type chosen depends on the field's Java type. It ends up either text based or binary.

> 💡 **Definition**
> 
> @Lob marks a field for storage as a large object using a CLOB or BLOB column depending on its type.

---

## 2. Why @Lob Matters

Some real world data such as long documents or images simply will not fit in an ordinary column.

### What @Lob gives you

- Storage for content with no practical fixed size limit
- Correct database type selection for large text or binary data
- A clean way to store files and long documents directly
- Compatibility across databases with different large object support
- Clear signaling of intent to future readers of the entity

---

## 3. Analogy: The Storage Locker

Think of @Lob like a storage locker for oversized items. It exists separately from the regular shelves nearby.

> 💡 **Analogy**
> 
> A regular shelf works fine for small boxes. Oversized items need a dedicated locker built specifically for their size.

![Storage locker for oversized items separate from regular shelf](../images/spring-boot-microservices-a-to-z-lob/1787292094489-679203431.png)

---

## 4. Core Concepts

Two large object types cover the two broad categories of oversized data.

- CLOB used for large character based text content
- BLOB used for large binary content such as files
- No fixed length limit compared to a normal column
- The Java field type deciding which type gets used

![CLOB for large text BLOB for binary data no fixed length limit](../images/spring-boot-microservices-a-to-z-lob/1787292094580-929589069.png)

---

## 5. How It Works

When the provider maps a field annotated with @Lob it inspects the field's Java type.

Based on that type it maps the field to either a CLOB or BLOB column and the database stores that value separately from normal row data.

![Field annotated lob provider maps to large type database stores it separately](../images/spring-boot-microservices-a-to-z-lob/1787292094643-321071514.png)

---

## 6. Architecture & Components

@Lob interacts closely with both the Java type system and the database's large object storage mechanism.

- The annotated field holding potentially large content
- The chosen CLOB or BLOB column type underneath
- The database's own large object storage subsystem
- The fetch strategy controlling when it loads

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard JPA API already available through Spring Data JPA.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

An Article entity storing a long body of text as a CLOB.

**java**

```java
@Entity
public class Article { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private String title; @Lob private String body; // getters and setters
}
```

---

## 9. Advanced Concepts

Large object fields should almost always be marked for lazy fetching rather than loading eagerly with every query.

Eager loading a large CLOB or BLOB on every simple entity fetch wastes bandwidth and memory unnecessarily.

![Lazy fetching recommended avoids loading large data eagerly](../images/spring-boot-microservices-a-to-z-lob/1787292094793-166986297.png)

---

## 10. Practical / Real-World Usage

Storing a profile picture as a BLOB and a long article body as a CLOB is a typical real world pattern. Both stay loaded lazily only when needed.

![Profile picture as blob article body as clob loaded only when needed](../images/spring-boot-microservices-a-to-z-lob/1787292094857-295522237.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Large content silently truncated | Regular column used instead of a Lob mapped one | Add @Lob to the field holding the large content |
| Every simple query loads huge amounts of data | Lob field mapped as eager instead of lazy | Mark the field for lazy fetching explicitly |
| Out of memory error loading an entity | Very large binary content loaded entirely into memory at once | Stream the content instead of loading it fully where possible |
| Unsupported type error at startup | Lob applied to a field type the provider cannot map | Use a supported type like String or byte array for the field |

> **Note**
> 
> Byte array fields typically map to BLOB while String fields typically map to CLOB when annotated with @Lob.

---

## 12. Testing, Performance & Security

### Testing

Save and reload a large content field confirming its full content round trips correctly without truncation.

### Performance

Lazy fetching large object fields prevents unnecessary data transfer on queries that never use them.

### Security

Uploaded binary content stored as a BLOB should still be validated for type and size before it ever reaches persistence.

---

## 13. Best Practices

- Always mark Lob fields for lazy loading rather than eager
- Keep large object fields on their own entity when practical
- Validate uploaded content before storing it as a Lob
- Prefer external file storage over Lob for very large binary files
- Test that large content survives a full save and reload cycle

### Key Takeaway

1. @Lob marks a field for large object storage in the database
2. CLOB handles large text while BLOB handles large binary data
3. Lazy fetching is strongly recommended for Lob fields
4. Very large files are often better stored outside the database entirely

