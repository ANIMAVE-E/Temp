# Migration Validation

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-migration-validation

*Migration validation is the safety check a migration tool runs before applying anything comparing what is on disk against what has already been recorded.*

![A migrate call running validation first checking checksums and either applying migrations or halting on a mismatch](../images/spring-boot-microservices-a-to-z-migration-validation/1787983015825-374958230.png)

---

## 1. What is Migration Validation?

Migration validation is the safety check a migration tool runs before applying anything comparing what is on disk against what has already been recorded.

It catches edited scripts naming mistakes and unexpected gaps before a single statement executes.

Flyway runs this check automatically before every migrate call unless it is explicitly turned off.

Liquibase performs the same kind of checksum comparison against its own recorded history.

> 💡 **Definition**
> 
> Migration validation is the safety check comparing pending and already applied migrations against their recorded checksums and structure before anything is applied.

---

## 2. Why Migration Validation Matters

A migration script edited after it was already applied elsewhere is exactly the kind of silent mistake validation exists to catch.

Catching that mistake before applying anything is far safer than discovering it only after a broken deployment.

### What Validation Catches

- An already applied script whose content was edited after the fact
- A naming convention violation that would otherwise sort incorrectly
- An unexpected gap or mismatch between disk and recorded history
- A migration that would apply in a unintended order

---

## 3. Analogy: Proofreading A Document Before It Goes To Print

Think of migration validation like proofreading a document carefully before it goes to print rather than after thousands of copies already exist.

> 💡 **Analogy**
> 
> A typo caught during proofreading costs nothing more than a quick correction. The exact same typo caught only after printing means the entire print run is already wrong. Validation catches a migration's mistakes at that same cheap earlier stage.

![An editor catching a mistake before printing at low cost compared to catching it after printing at high cost](../images/spring-boot-microservices-a-to-z-migration-validation/1787983017130-781201254.png)

---

## 4. Core Concepts

Validation covers a small handful of distinct checks even though it is often thought of as one single step.

### 4.1 Checksum Comparison

Validation recomputes each applied script's checksum and compares it against what was recorded when it originally ran.

### 4.2 validateOnMigrate

Flyway's validateOnMigrate setting runs validation automatically immediately before every migrate call.

### 4.3 Naming Convention Checks

Validation also confirms every script follows the expected naming pattern the tool relies on for ordering.

### 4.4 CI Level Validation

Running the entire migration history against a completely fresh database in CI is its own broader form of validation.

| Validation Type | What It Confirms |
|---|---|
| Checksum validation | Applied scripts were never edited after the fact |
| Naming validation | Every script follows the expected pattern |
| CI validation | The full history applies cleanly from an empty database |

![Checksum validation naming validation and CI validation together building confidence in the schema history](../images/spring-boot-microservices-a-to-z-migration-validation/1787983017899-990710306.png)

---

## 5. How It Works

Validation runs the exact same short comparison every single time regardless of how large the migration history has grown.

Any single mismatch anywhere in that comparison is enough to stop the entire process before anything runs.

1. The migration tool loads every recorded checksum from its history table
2. It recomputes the checksum for each corresponding script currently on disk
3. It compares every recomputed checksum against its recorded counterpart
4. It halts before applying anything if any comparison reveals a mismatch

![Recorded checksums loaded recomputed compared and either halted on mismatch or allowed to proceed](../images/spring-boot-microservices-a-to-z-migration-validation/1787983018831-632989954.png)

---

## 6. Architecture & Components

Validation depends entirely on the same checksum data a migration tool already stores for other purposes.

CI adds one more layer of validation entirely outside the migration tool itself.

- The recorded checksum stored for every previously applied script
- The migration tool's validation step run before the actual apply step
- The naming convention check confirming scripts sort as expected
- A CI pipeline step applying the full history against a fresh database

---

## 7. Setup & Configuration

No extra dependency is required beyond the migration tool's existing validation feature already enabled by default.

**properties**

```properties
spring.flyway.validate-on-migrate=true
```

Leaving this property at its default true value is the correct choice for essentially every project.

---

## 8. Basic Implementation

Standard configuration leaving Flyway's automatic validation enabled.

**properties**

```properties
spring.flyway.validate-on-migrate=true
```

A CI pipeline step running validation explicitly against a fresh database before deployment.

**text**

```text
flyway validate
flyway migrate
```

---

## 9. Advanced Concepts

A validation failure is not automatically a disaster once it is properly understood.

The important distinction is understanding whether it caught a genuine mistake or a deliberate confirmed change.

### 9.1 Repairing A Failed Validation

A validation failure caused by a genuine edit sometimes needs a repair command to realign recorded history before migrations can proceed again.

![A validation failure investigated and confirmed as a genuine edit before running a repair command to realign history](../images/spring-boot-microservices-a-to-z-migration-validation/1787983019647-979309040.png)

### 9.2 Validation Versus Testing

Validation confirms migrations have not been tampered with while testing confirms they produce the intended correct schema.

---

## 10. Practical / Real-World Usage

Validation quietly protects nearly every migration run whether or not a team is consciously thinking about it.

- Automatic startup validation catching an accidentally edited script immediately
- CI pipelines validating the full migration history before every merge
- Repair commands used deliberately after a confirmed and understood edit

![A CI pipeline running a validate command against a fresh database before deployment proceeds](../images/spring-boot-microservices-a-to-z-migration-validation/1787983020362-398254900.png)

---

## 11. Error Handling & Troubleshooting

Most validation failures trace back to an edited script or a history table that has drifted from disk.

| Problem | Likely Cause | Fix |
|---|---|---|
| The application fails to start on a checksum mismatch | An applied script's content was edited after the fact | Restore the original content or add a new corrective script instead |
| Validation passes locally but fails in another environment | That environment's recorded history has drifted from what disk contains | Investigate and repair the specific environment's history table |
| Naming validation rejects a new script | The filename does not follow the tool's expected pattern | Rename the script to match the required convention exactly |
| A repair command gets used routinely to bypass validation | Repair became a habit instead of a rare deliberate fix | Treat every repair as an investigation not a routine workaround |

> **Note**
> 
> Never routinely disable validateOnMigrate to get past a failure. Investigate the actual mismatch first since it usually points at a genuine problem.

---

## 12. Testing Performance & Security

### Testing

Run migration validation as an explicit CI step before every deployment rather than only relying on it at application startup.

### Performance

Checksum comparison is fast and adds negligible time even across a large migration history.

### Security

Validation is what detects a maliciously or accidentally tampered migration script before it can reach a real database.

---

## 13. Best Practices

- Leave validateOnMigrate enabled in every environment
- Run explicit validation as its own CI step before deployment
- Investigate every checksum mismatch rather than repairing it automatically
- Treat repair as a rare deliberate action not a routine workaround
- Run the full migration history against a fresh database regularly

### Key Takeaway

1. Migration validation compares disk and recorded history before anything applies
2. It catches edited scripts naming mistakes and unexpected gaps early
3. A validation failure should always be investigated before being repaired
4. CI level validation adds an extra layer of confidence beyond startup checks alone

