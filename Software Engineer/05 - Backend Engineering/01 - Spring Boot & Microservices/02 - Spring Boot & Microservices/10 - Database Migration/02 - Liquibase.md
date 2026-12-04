# Liquibase

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-liquibase

*Liquibase is an open source tool that tracks and applies database schema changes through structured changelog files.*

![A master changelog read by the Liquibase runtime which checks applied history and applies pending changesets to the database](../images/spring-boot-microservices-a-to-z-liquibase/1787981946080-528703620.png)

---

## 1. What is Liquibase?

Liquibase is an open source tool that tracks and applies database schema changes through structured changelog files.

Every change is written as a changeSet carrying its own id author and the actual change to apply.

It records every applied changeSet inside its own DATABASECHANGELOG table so it never reapplies the same change twice.

Changelogs can be written in XML YAML JSON or plain SQL depending on a team's preference.

> 💡 **Definition**
> 
> Liquibase is a schema migration tool that applies database changes defined as changeSets inside a changelog and tracks exactly which ones have already run.

---

## 2. Why Liquibase Matters

Liquibase brings the same discipline covered in the previous topic through a specific well established tool rather than custom scripting.

Its changeSet model adds structure that plain SQL scripts alone do not naturally provide.

### What Liquibase Adds

- A dedicated changelog format describing changes independent of raw SQL syntax
- Automatic tracking of exactly which changeSets have already been applied
- Built in and custom rollback support for many change types
- A locking mechanism preventing two instances from migrating at the same time

---

## 3. Analogy: A Lab Notebook Where Every Entry Is Signed And Reversible

Think of Liquibase changelogs like a lab notebook where every experiment entry is signed dated and written so it can be undone.

> 💡 **Analogy**
> 
> Each signed entry records exactly who ran which experiment and when. If an experiment needs undoing the notebook already describes exactly how to reverse it. Liquibase changeSets keep that same signed reversible record for schema changes.

![A scientist writing a signed dated notebook entry that includes its own reversal steps building a trusted reproducible record](../images/spring-boot-microservices-a-to-z-liquibase/1787981947312-929073143.png)

---

## 4. Core Concepts

A handful of specific terms describe how Liquibase structures its changes.

### 4.1 Changelog

A changelog is the master file listing every changeSet that makes up a database's full change history.

### 4.2 ChangeSet

A changeSet is one atomic unit of change identified by a unique id and author combination.

### 4.3 DATABASECHANGELOG Table

Liquibase records every successfully applied changeSet inside its own DATABASECHANGELOG table.

### 4.4 Rollback Support

Many built in change types generate their own rollback automatically while others need an explicit rollback block written by hand.

| Concept | Purpose |
|---|---|
| Changelog | Lists every changeSet making up the schema history |
| ChangeSet | One atomic identified unit of schema change |
| DATABASECHANGELOG | Tracks which changeSets have already run |

![A changelog listing changeSet one and changeSet two both tracked inside the DATABASECHANGELOG table](../images/spring-boot-microservices-a-to-z-liquibase/1787981947996-104234509.png)

---

## 5. How It Works

Liquibase follows the same predictable sequence on every run regardless of how many changeSets already exist.

That sequence is what guarantees a schema never receives the same change twice.

1. Liquibase reads the master changelog file listing every changeSet
2. It checks the DATABASECHANGELOG table for which ones already ran
3. It applies every changeSet not yet recorded in strict order
4. It records each newly applied changeSet before moving to the next one

![A master changelog read checked against applied history pending changesets applied in order and each one recorded](../images/spring-boot-microservices-a-to-z-liquibase/1787981948683-421693875.png)

---

## 6. Architecture & Components

Liquibase introduces two of its own tracking tables alongside the application's regular schema.

Those tables are what let it run safely and predictably across repeated deployments.

- The master changelog file referencing every individual changeSet file
- The Liquibase runtime reading and applying pending changeSets
- The DATABASECHANGELOG table tracking applied history
- The DATABASECHANGELOGLOCK table preventing concurrent migration runs

---

## 7. Setup & Configuration

Adding liquibase-core to the classpath is enough for Spring Boot to detect and use it automatically.

**xml**

```xml
<dependency> <groupId>org.liquibase</groupId> <artifactId>liquibase-core</artifactId>
</dependency>
```

Spring Boot autodetects Liquibase on the classpath and runs pending changeSets automatically on startup.

---

## 8. Basic Implementation

A changelog written in YAML creating a table through one changeSet.

**yaml**

```yaml
databaseChangeLog: - changeSet: id: 1 author: himanshu changes: - createTable: tableName: product columns: - column: name: id type: BIGINT constraints: primaryKey: true - column: name: name type: VARCHAR(255)
```

A second changeSet adding a column with its own explicit rollback.

**yaml**

```yaml
- changeSet: id: 2 author: himanshu changes: - addColumn: tableName: product columns: - column: name: category type: VARCHAR(100) rollback: - dropColumn: tableName: product columnName: category
```

---

## 9. Advanced Concepts

Not every changeSet should run identically across every environment.

Liquibase provides a few mechanisms specifically for controlling that per environment behavior.

### 9.1 Contexts And Labels

Contexts and labels let a changeSet run only in specific environments such as skipping test only seed data in production.

![A changeSet with a context matching dev and getting applied while the same changeSet is skipped under a prod context](../images/spring-boot-microservices-a-to-z-liquibase/1787981949350-529120202.png)

### 9.2 Preconditions

A precondition guards a changeSet so it only runs when a specific condition about the current schema is true.

---

## 10. Practical / Real-World Usage

Liquibase shows up frequently in larger enterprise codebases that value its structured changelog format.

- Enterprise applications favoring Liquibase's structured XML or YAML changelogs
- Teams needing fine grained rollback defined per changeSet
- Multi database projects relying on Liquibase's database agnostic change types

![An enterprise team's Liquibase changelog repository running against multiple databases and keeping schemas consistent](../images/spring-boot-microservices-a-to-z-liquibase/1787981950063-555717991.png)

---

## 11. Error Handling & Troubleshooting

Most Liquibase problems trace back to edited history or a crashed run leaving the lock table stuck.

| Problem | Likely Cause | Fix |
|---|---|---|
| Liquibase reports a checksum validation failure | An already applied changeSet was edited after the fact | Never edit an applied changeSet and add a new one instead |
| The migration lock never releases | A previous run crashed while holding DATABASECHANGELOGLOCK | Clear the lock table manually once the crash is confirmed |
| A changeSet fails partway through | One referenced column or table does not exist yet | Verify changeSet ordering matches the actual dependency order |
| A rollback command fails | No rollback was defined for that specific changeSet | Write an explicit rollback block for that change |

> **Note**
> 
> Liquibase validates each applied changeSet against a stored checksum. Editing an already applied changeSet breaks that checksum and blocks future runs.

---

## 12. Testing Performance & Security

### Testing

Run the full changelog against a fresh throwaway database in continuous integration to catch ordering or dependency issues early.

### Performance

Incremental changeSets run quickly once earlier history is already recorded since only new ones need applying.

### Security

The required author attribute on every changeSet gives a clear auditable record of who introduced each schema change.

---

## 13. Best Practices

- Never edit an already applied changeSet after the fact
- Write an explicit rollback for any change Liquibase cannot auto reverse
- Use contexts to keep environment specific changes clearly separated
- Run the full changelog against a fresh database regularly in CI
- Keep each changeSet focused on one specific atomic change

### Key Takeaway

1. Liquibase tracks schema changes as changeSets inside a structured changelog
2. It records applied history in its own DATABASECHANGELOG table
3. Contexts labels and preconditions control how changeSets apply per environment
4. It is a common choice for teams needing structured rollback and multi database support

