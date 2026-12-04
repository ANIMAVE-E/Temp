# Rollback

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-rollback-m10

*Rolling back a migration means reverting an already applied schema change back to how the database looked before it ran.*

![An already applied migration either rolled back through a native rollback definition or corrected through a new forward migration](../images/spring-boot-microservices-a-to-z-rollback-m10/1787982550133-44923090.png)

---

## 1. What is Rollback?

Rolling back a migration means reverting an already applied schema change back to how the database looked before it ran.

Unlike a transaction rollback which undoes work that was never committed a migration rollback undoes a change that already became permanent.

Liquibase supports rollback natively either through an explicit rollback block or an automatically generated one for common change types.

Flyway's free edition has no built in rollback for versioned migrations and instead expects a new forward migration to correct anything.

> 💡 **Definition**
> 
> Migration rollback is the act of reverting an already applied and committed schema change back to the database's prior structure.

---

## 2. Why Rollback Matters

A migration that ships a genuine mistake needs some path back to a correct schema.

Whether that path is a true rollback or a new corrective migration depends heavily on whether any data would be lost.

### What Rollback Has To Consider

- Whether the change being undone ever destroyed any data
- Whether other already deployed code still depends on the new structure
- Whether the migration tool in use even supports rollback natively
- Whether rolling forward with a new migration is the safer choice

---

## 3. Analogy: Trying To Unpour Concrete After It Has Set

Think of rolling back a destructive migration like trying to unpour concrete after it has already set.

> 💡 **Analogy**
> 
> Wet concrete can still be reshaped or poured elsewhere without much trouble. Concrete that has already set into its final form cannot be poured back into the truck no matter how badly someone wants it undone. A migration that already dropped a column or deleted data faces that exact same one way problem.

![Wet concrete that can still be reshaped compared to already set concrete that is permanent and unrecoverable](../images/spring-boot-microservices-a-to-z-rollback-m10/1787982551908-891583850.png)

---

## 4. Core Concepts

Different migration tools and different kinds of changes carry very different rollback stories.

### 4.1 Liquibase Native Rollback

Liquibase can roll back a changeSet automatically for change types it understands or through an explicit rollback block for anything else.

### 4.2 Flyway Roll Forward Convention

Flyway's community edition has no built in undo for versioned migrations so teams write a brand new migration to correct a mistake instead.

### 4.3 Destructive Versus Non Destructive Changes

A non destructive change like adding a column rolls back cleanly while a destructive change like dropping one may have already lost real data.

### 4.4 Rollback Tags And Points

Liquibase tags let a team mark a specific point in history and roll back everything applied after that exact tag.

| Change Type | Rollback Safety |
|---|---|
| Add a table or column | Rolls back cleanly with no data lost |
| Drop a column or table | Data already gone unless a backup exists |
| Backfilled data update | Original values already gone unless a backup exists |

![Adding a table or column rolling back safely compared to dropping or backfilling carrying real data loss risk](../images/spring-boot-microservices-a-to-z-rollback-m10/1787982552923-451805783.png)

---

## 5. How It Works

How a rollback plays out depends entirely on which migration tool a project has chosen.

That choice decides whether the tool itself can reverse the change or whether a person has to write a new one.

1. A team identifies a migration that needs to be undone
2. They check whether the tool in use supports rolling that specific change back safely
3. Liquibase runs the changeSet's rollback block or generated equivalent against the database
4. Flyway style tools instead apply a brand new forward migration reversing the change

![A migration to undo identified checked for rollback support then reverted through Liquibase or corrected through a new Flyway migration](../images/spring-boot-microservices-a-to-z-rollback-m10/1787982553922-352704740.png)

---

## 6. Architecture & Components

Rollback ultimately depends on whatever reversal definition already exists for the original change.

Where none exists the only real option is writing a brand new corrective change instead.

- The original changeSet or script whose effect needs undoing
- An explicit or auto generated rollback definition where the tool supports one
- The migration tool executing that rollback or the new corrective migration
- The recorded history table updated to reflect the reversal or correction

---

## 7. Setup & Configuration

No special setup is required beyond the migration tool's own rollback command already available once the tool is installed.

**yaml**

```yaml
- changeSet: id: add-category author: himanshu changes: - addColumn: tableName: product columns: - column: name: category type: VARCHAR(100) rollback: - dropColumn: tableName: product columnName: category
```

That same explicit rollback block is exactly what a rollback command executes when invoked later.

---

## 8. Basic Implementation

A Liquibase changeSet with an explicit rollback undoing a column addition.

**yaml**

```yaml
- changeSet: id: add-sku author: himanshu changes: - addColumn: tableName: product columns: - column: name: sku type: VARCHAR(50) rollback: - dropColumn: tableName: product columnName: sku
```

A Flyway style forward correction instead of a true rollback.

**sql**

```sql
ALTER TABLE product DROP COLUMN sku;
```

---

## 9. Advanced Concepts

Once a destructive migration has run and touched real production data a migration tool's rollback command cannot bring that data back.

The only genuine recovery path at that point is restoring from a backup taken before the migration ran.

### 9.1 Rolling Back After Data Loss

Once a destructive change has run in production the only real recovery path is restoring from a backup rather than any migration tool's rollback command.

![A destructive change that already lost data either recovered through a backup or permanently lost when no backup exists](../images/spring-boot-microservices-a-to-z-rollback-m10/1787982555320-764304985.png)

### 9.2 Forward Only Migration Philosophy

Many teams deliberately treat production migrations as forward only relying on careful review rather than rollback as their real safety net.

---

## 10. Practical / Real-World Usage

How teams recover from a bad migration depends heavily on their tooling and how quickly the problem was caught.

- Liquibase teams rolling back a recent tag after catching an issue quickly
- Flyway teams shipping a corrective forward migration instead of a true rollback
- Restoring from a backup when a destructive migration already destroyed data

![An issue caught quickly resolved through a Liquibase rollback to a tag or a Flyway corrective migration against the database](../images/spring-boot-microservices-a-to-z-rollback-m10/1787982556299-861622962.png)

---

## 11. Error Handling & Troubleshooting

Most rollback related incidents come from assuming a reversal is possible when it is not.

| Problem | Likely Cause | Fix |
|---|---|---|
| A rollback command fails with no rollback defined | The changeSet never specified an explicit rollback block | Write an explicit rollback for that specific change type |
| The rolled back schema no longer matches deployed code | Application code already assumed the newer schema was present | Roll back the code deployment together with the schema |
| Data appears permanently lost after a rollback | The original change had already dropped or overwritten it | Restore the lost data from a backup instead of relying on rollback |
| A Flyway rollback attempt fails in the free edition | Undo migrations are a Flyway Teams only feature | Write a new forward migration instead |

> **Note**
> 
> Always test a rollback against a staging copy of production before ever trusting it against the real database. A rollback that has never been tested is a guess not a guarantee.

---

## 12. Testing Performance & Security

### Testing

Test rollback against a staging copy of production before ever trusting it in production.

### Performance

Rollback itself typically runs about as quickly as the original forward change did.

### Security

Treat a destructive migration rollback with the same caution as any operation touching sensitive data.

---

## 13. Best Practices

- Write an explicit rollback for any change a migration tool cannot auto reverse
- Take a backup before any migration with genuine destructive potential
- Test rollback in staging before ever relying on it in production
- Coordinate schema rollback with the matching application code rollback
- Prefer a forward correcting migration once real data has already changed

### Key Takeaway

1. Migration rollback reverts an already applied and committed schema change
2. Liquibase supports native rollback while Flyway's free edition relies on forward fixes
3. Destructive changes may already have lost data no rollback command can restore
4. A tested backup remains the real safety net behind any migration rollback

