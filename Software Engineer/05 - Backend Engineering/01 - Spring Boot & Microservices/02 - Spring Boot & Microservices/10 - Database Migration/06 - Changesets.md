# Changesets

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-changesets

*A changeSet is the smallest atomic unit of change inside a Liquibase changelog identified by a unique id and author pair.*

![A changelog file's changeSet identified by its id author and file path applying its changes as one unit to the database](../images/spring-boot-microservices-a-to-z-changesets/1787982345209-42025750.png)

---

## 1. What is Changesets?

A changeSet is the smallest atomic unit of change inside a Liquibase changelog identified by a unique id and author pair.

Everything a changeSet describes either applies completely or does not apply at all.

Once a changeSet has been successfully applied anywhere its content is expected to never change again.

Its id and author together with the changelog file path form the unique key Liquibase uses to track it.

> 💡 **Definition**
> 
> A changeSet is one atomic uniquely identified unit of schema change inside a changelog that either fully applies or does not apply at all.

---

## 2. Why Changesets Matter

Treating each change as one atomic identified unit is what makes reliable tracking and safe reruns possible in the first place.

Without that atomic boundary a migration tool could not reliably know exactly what has and has not been applied.

### What Changesets Guarantee

- Exactly one atomic identified unit of change per changeSet
- A stable checksum guarding against silent edits after the fact
- Fine grained control over rollback context and execution conditions
- A clear audit trail of who authored which specific change

---

## 3. Analogy: A Single Numbered Passport Stamp

Think of a changeSet like one numbered stamp in a passport recording exactly one border crossing that already happened.

> 💡 **Analogy**
> 
> Each stamp is unique dated and cannot be quietly altered after the fact without raising suspicion. A new crossing gets a brand new stamp rather than modifying an old one. ChangeSets record schema history with that same permanent numbered honesty.

![A traveler receiving a new numbered stamp on a passport page creating a permanent dated record](../images/spring-boot-microservices-a-to-z-changesets/1787982346463-786937870.png)

---

## 4. Core Concepts

A handful of specific attributes give a changeSet its identity and behavior.

### 4.1 id And author

The id and author attributes together with the changelog file path form the unique identity Liquibase tracks a changeSet by.

### 4.2 changes

The changes block is the actual list of one or more operations the changeSet performs such as createTable or addColumn.

### 4.3 Checksum Immutability

Liquibase computes and stores a checksum for every applied changeSet and rejects a future run if that content ever changes.

### 4.4 Execution Attributes

Attributes like runOnChange runAlways and failOnError fine tune exactly how and when a changeSet executes.

| Attribute | Purpose |
|---|---|
| id | Uniquely identifies the changeSet together with author |
| author | Records who introduced the change |
| runOnChange | Reruns the changeSet whenever its content changes |
| failOnError | Controls whether a failure stops the whole migration |

![ChangeSet attributes id author runOnChange and failOnError together shaping the changeSet's behavior](../images/spring-boot-microservices-a-to-z-changesets/1787982347162-845336450.png)

---

## 5. How It Works

A changeSet's unique key is what lets Liquibase reliably know whether it has already run anywhere before.

That check happens the exact same way for every single changeSet regardless of how many changes it contains.

1. Liquibase reads a changeSet's id author and file path to build its unique key
2. It checks that key against the DATABASECHANGELOG table
3. If the key is new it applies every change inside the changeSet as one unit
4. It records the applied key and its checksum before moving to the next changeSet

![A changeSet's key read checked against history applied as one unit then its key and checksum recorded](../images/spring-boot-microservices-a-to-z-changesets/1787982348162-657598582.png)

---

## 6. Architecture & Components

A changeSet is a small self contained block sitting inside a larger changelog file.

Everything needed to identify apply and later audit it lives right there in that same block.

- The changeSet block itself inside a changelog file
- Its id author and file path forming the tracked unique key
- The changes list describing the actual operations to perform
- The DATABASECHANGELOG row recording the applied checksum

---

## 7. Setup & Configuration

No special dependency is needed beyond Liquibase itself in an earlier topic.

**yaml**

```yaml
databaseChangeLog: - changeSet: id: 3 author: himanshu changes: - addColumn: tableName: product columns: - column: name: sku type: VARCHAR(50)
```

No configuration beyond the changeSet's own attributes is required for the common case.

---

## 8. Basic Implementation

A changeSet with a descriptive id and an explicit rollback block.

**yaml**

```yaml
- changeSet: id: add-sku-to-product author: himanshu changes: - addColumn: tableName: product columns: - column: name: sku type: VARCHAR(50) rollback: - dropColumn: tableName: product columnName: sku
```

A changeSet using runOnChange for a view definition that should always reflect the latest content.

**yaml**

```yaml
- changeSet: id: active-product-view author: himanshu runOnChange: true changes: - createView: viewName: active_product_view selectQuery: SELECT id, name FROM product WHERE active = true
```

---

## 9. Advanced Concepts

Not every changeSet should run unconditionally against every database.

Preconditions and careful splitting give a team fine control over exactly when and how large each change is.

### 9.1 Preconditions On A ChangeSet

A precondition can guard an individual changeSet so it only runs when a specific condition about the schema is true.

![A changeSet with a precondition applying when the condition is true and being skipped when the condition is false](../images/spring-boot-microservices-a-to-z-changesets/1787982348846-350071569.png)

### 9.2 Splitting Large Changes Into Multiple ChangeSets

A large schema change is often split into several smaller changeSets so a partial failure leaves a clearer smaller blast radius.

---

## 10. Practical / Real-World Usage

ChangeSets show up as the fundamental unit inside every Liquibase driven project regardless of its size.

- One changeSet per table creation keeping each addition independently trackable
- runOnChange changeSets managing views and stored procedures that evolve often
- Preconditioned changeSets guarding against reapplying a change on legacy databases

![A development team writing many focused changeSets for table creation and runOnChange views all reaching the database](../images/spring-boot-microservices-a-to-z-changesets/1787982349577-55619717.png)

---

## 11. Error Handling & Troubleshooting

Most changeSet problems trace back to broken uniqueness or a checksum that no longer matches.

| Problem | Likely Cause | Fix |
|---|---|---|
| A checksum validation failure appears on startup | An applied changeSet's content was edited after the fact | Never edit an applied changeSet and add a new one instead |
| A duplicate id error appears at migration time | Two changeSets accidentally reused the same id and author pair | Give every changeSet a unique id |
| A changeSet applies but rollback fails | No rollback block was defined for that specific change type | Write an explicit rollback block for that changeSet |
| Migration halts unexpectedly on a minor issue | failOnError defaulted to true for a changeSet that could safely continue | Set failOnError false where a failure is tolerable |

> **Note**
> 
> The id and author pair together with the file path must stay unique across the entire changelog tree. A collision anywhere silently breaks Liquibase's tracking.

---

## 12. Testing Performance & Security

### Testing

Apply the full changeSet history against a fresh database and confirm the resulting schema matches expectations exactly.

### Performance

Many small changeSets add negligible overhead since each only runs once and is then simply skipped on future runs.

### Security

The author attribute on every changeSet gives a durable per change audit trail of who introduced each schema modification.

---

## 13. Best Practices

- Keep every changeSet focused on exactly one logical change
- Give each changeSet a unique and descriptive id
- Write explicit rollback blocks for changes Liquibase cannot auto reverse
- Use runOnChange only for objects like views meant to always reflect the latest definition
- Never edit an applied changeSet and add a new one instead

### Key Takeaway

1. A changeSet is one atomic uniquely identified unit of schema change
2. Its id author and file path together form the key Liquibase tracks it by
3. A stored checksum guards against silently editing an applied changeSet
4. Preconditions and focused splitting give teams fine grained control over each change

