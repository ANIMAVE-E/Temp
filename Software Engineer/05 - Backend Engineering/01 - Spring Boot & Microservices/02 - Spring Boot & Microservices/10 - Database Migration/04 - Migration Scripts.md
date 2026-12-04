# Migration Scripts

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-migration-scripts

*A migration script is the actual file containing the exact change a migration tool applies to a database.*

![An identified change written as one focused script and applied by a migration tool to the database](../images/spring-boot-microservices-a-to-z-migration-scripts/1787982141154-30976521.png)

---

## 1. What is Migration Scripts?

A migration script is the actual file containing the exact change a migration tool applies to a database.

It might create a table add a column or backfill values depending on what the change requires.

Every migration tool covered so far ultimately boils down to running a sequence of these individual scripts.

How a migration script is written matters just as much as which tool eventually runs it.

> 💡 **Definition**
> 
> A migration script is the single file describing one specific database change that a migration tool applies and tracks.

---

## 2. Why Migration Scripts Matter

A poorly written migration script can lock a large table for minutes or silently corrupt data during a backfill.

Writing scripts carefully is what keeps migrations safe rather than just automated.

### What A Good Script Gets Right

- One focused logical change rather than several unrelated ones bundled together
- A clear descriptive name explaining exactly what the script does
- Awareness of how long the change will lock affected tables
- A safe path forward if the change needs correcting later

---

## 3. Analogy: A Single Step Instruction Card In A Multi Step Recipe

Think of a migration script like one instruction card in a recipe describing exactly one step rather than the whole dish at once.

> 💡 **Analogy**
> 
> A card that says add the flour and also somehow bake the cake and also plate it invites confusion and mistakes. A card focused on exactly one step is easy to follow and easy to redo if something goes wrong. A good migration script stays just as focused.

![A cook following an instruction card with one clear step compared to several steps bundled confusingly together](../images/spring-boot-microservices-a-to-z-migration-scripts/1787982142613-999814548.png)

---

## 4. Core Concepts

A handful of principles separate a safe migration script from a risky one.

### 4.1 DDL Versus DML Scripts

DDL scripts change structure like tables and columns while DML scripts change actual data like backfilling a new column.

### 4.2 Single Purpose Scripts

Each script should describe exactly one logical change rather than bundling several unrelated changes together.

### 4.3 Forward Only Convention

Most modern teams treat migrations as forward only writing a new corrective script rather than editing or reverting an old one.

### 4.4 Locking Awareness

A script that adds a column with a default value can lock an entire large table depending on the specific database engine.

| Script Type | Typical Risk |
|---|---|
| Schema DDL | Table locking during structural changes |
| Data DML | Long running updates on large tables |
| Combined DDL and DML | Harder to review and more likely to fail partway |

![Schema DDL data DML and combined scripts each carrying a different level of risk](../images/spring-boot-microservices-a-to-z-migration-scripts/1787982143399-485309662.png)

---

## 5. How It Works

Writing a good migration script follows a short deliberate process rather than just typing SQL directly.

That process is what keeps every script focused reviewable and safe to apply.

1. A developer identifies exactly one change the schema or data needs
2. They write a single script describing that one change clearly
3. The script is named and versioned following the migration tool's convention
4. The migration tool applies and records it exactly once

![A single identified change written as a focused script named and versioned then applied and recorded by the tool](../images/spring-boot-microservices-a-to-z-migration-scripts/1787982144148-953065567.png)

---

## 6. Architecture & Components

A migration script sits at the center of everything a migration tool does.

Every other piece exists to apply track and preserve its history correctly.

- The migration script file itself containing the actual SQL or changeset
- The migration tool responsible for applying and tracking it
- The target database whose schema or data the script changes
- The source control history recording exactly when the script was introduced

---

## 7. Setup & Configuration

No special dependency is needed beyond whichever migration tool a project already uses such as Flyway or Liquibase.

**text**

```text
V12__add_category_to_product.sql
V13__backfill_product_category.sql
```

A clear descriptive filename convention like this one makes a script's purpose obvious before even opening it.

---

## 8. Basic Implementation

A focused DDL script adding one new column.

**sql**

```sql
ALTER TABLE product ADD COLUMN category VARCHAR(100);
```

A separate focused DML script backfilling that new column afterward.

**sql**

```sql
UPDATE product SET category = 'UNCATEGORIZED' WHERE category IS NULL;
```

---

## 9. Advanced Concepts

A single script touching every row of a very large table can lock it for far longer than a deployment window allows.

Splitting that same change into smaller pieces avoids that risk entirely.

### 9.1 Splitting Large Backfills Into Batches

A single UPDATE touching millions of rows can lock a table for far too long so large backfills are often split into smaller batched scripts instead.

![A large backfill split into batch one and batch two each applied separately against the database](../images/spring-boot-microservices-a-to-z-migration-scripts/1787982144889-753336347.png)

### 9.2 Backward Compatible Schema Changes

A column rename split into add new column backfill then drop old column keeps the application deployable at every step of the migration.

---

## 10. Practical / Real-World Usage

These principles apply the exact same way regardless of which specific migration tool a project uses.

- Adding a new nullable column safely without locking a large table
- Backfilling a new column in small batches to avoid long running locks
- Splitting a risky rename into several backward compatible smaller scripts

![A risky column rename split into adding a new column backfilling values and dropping the old column later](../images/spring-boot-microservices-a-to-z-migration-scripts/1787982145730-119266412.png)

---

## 11. Error Handling & Troubleshooting

Most migration script incidents trace back to a change that was too large or too tightly coupled to running application code.

| Problem | Likely Cause | Fix |
|---|---|---|
| A migration locks a table for an unacceptably long time | A DDL change touched a very large table directly | Test the change against a production sized dataset beforehand |
| A backfill script times out or overwhelms the database | An unbatched UPDATE tried to touch every row at once | Split the backfill into smaller batched scripts |
| The application breaks mid deployment | A schema change was not backward compatible with the still running old code | Use an additive change first then a separate cleanup script later |
| A script partially applies before failing | DDL and DML were bundled together and one half failed | Separate DDL and DML into their own focused scripts |

> **Note**
> 
> Always test a migration script against a dataset sized close to production before running it there. Small local tables hide locking and performance problems entirely.

---

## 12. Testing Performance & Security

### Testing

Test every script against a realistic copy of production sized data before it ships to a real environment.

### Performance

Measure how long a script will lock its target table before running it against a live production database.

### Security

Review scripts touching sensitive columns just as carefully as any other application code change.

---

## 13. Best Practices

- Keep every script focused on exactly one logical change
- Name scripts descriptively enough to understand their purpose without opening them
- Split large backfills into smaller batched scripts
- Prefer additive backward compatible changes over risky in place renames
- Test every script against production sized data before it ships

### Key Takeaway

1. A migration script is the file describing exactly one database change
2. Good scripts stay focused single purpose and clearly named
3. Large backfills and risky renames deserve splitting into safer smaller steps
4. Careful script writing matters as much as the migration tool applying it

