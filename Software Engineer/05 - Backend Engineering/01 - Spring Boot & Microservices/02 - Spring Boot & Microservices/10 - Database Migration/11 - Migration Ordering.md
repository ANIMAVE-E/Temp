# Migration Ordering

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-migration-ordering

*Migration ordering is the exact sequence a migration tool follows when deciding which script to apply next.*

![Pending scripts discovered sorted by an ordering rule compared against history then applied strictly in order to the database](../images/spring-boot-microservices-a-to-z-migration-ordering/1787982872958-338438422.png)

---

## 1. What is Migration Ordering?

Migration ordering is the exact sequence a migration tool follows when deciding which script to apply next.

Flyway derives that order directly from each script's version number while Liquibase follows the literal order changeSets appear in the changelog.

By default most tools refuse to apply a script whose version is lower than the highest version already applied.

That strict default exists specifically to stop migrations from silently running in a different order than intended.

> 💡 **Definition**
> 
> Migration ordering is the exact deterministic sequence a migration tool follows to decide which pending script or changeSet applies next.

---

## 2. Why Migration Ordering Matters

A migration that alters a table must always run after the migration that first created that table.

Getting the order wrong even once can leave a database in a state no script was ever designed to handle.

### What Ordering Guarantees

- Every dependent change always applies after whatever it depends on
- The exact same sequence runs identically across every environment
- A strict default that rejects migrations landing out of their expected sequence
- A predictable and reproducible path from an empty database to the current schema

---

## 3. Analogy: Airport Boarding Groups Called In Strict Sequence

Think of migration ordering like airport boarding groups called out in a strict fixed sequence rather than everyone rushing the gate at once.

> 💡 **Analogy**
> 
> Group one boards before group two which boards before group three with no exceptions under normal circumstances. A passenger who missed their group still eventually boards through a deliberate exception rather than chaos. Migration ordering enforces that exact same strict sequence with its own deliberate exception for rare cases.

![Boarding group one called before boarding group two with passengers boarding in strict order](../images/spring-boot-microservices-a-to-z-migration-ordering/1787982874197-51439650.png)

---

## 4. Core Concepts

Each migration tool implements ordering slightly differently even though the underlying goal is identical.

### 4.1 Version Based Ordering

Flyway sorts scripts purely by the version number embedded in each filename regardless of when the file was created.

### 4.2 Changelog Order Based Ordering

Liquibase applies changeSets in the literal order they appear inside the changelog including everything pulled in through includes.

### 4.3 Strict Ordering By Default

Both tools reject a migration that would need to apply behind one already recorded as applied unless explicitly told otherwise.

### 4.4 Out Of Order Migrations

Flyway's outOfOrder setting allows a lower versioned script discovered later to still apply even after higher versions already ran.

| Tool | Ordering Basis |
|---|---|
| Flyway | Version number embedded in the filename |
| Liquibase | Literal position inside the changelog structure |

![Flyway ordering by version number and Liquibase ordering by changelog position both producing an applied sequence](../images/spring-boot-microservices-a-to-z-migration-ordering/1787982874963-776248409.png)

---

## 5. How It Works

Every ordering decision goes through the same short predictable process before a single statement runs.

That process is what guarantees a schema always ends up built in exactly the intended sequence.

1. The migration tool discovers every pending script or changeSet
2. It sorts them according to its own ordering rule version or changelog position
3. It compares that sorted list against what has already been recorded as applied
4. It applies only the pending ones strictly in that sorted order

![Pending items discovered sorted compared against history then applied strictly in order to the database](../images/spring-boot-microservices-a-to-z-migration-ordering/1787982875812-528467333.png)

---

## 6. Architecture & Components

Ordering relies entirely on information the migration already carries rather than on any separate scheduling system.

A single override setting exists specifically for the rare legitimate exception to strict ordering.

- The version number or changelog position each script carries
- The migration tool's sorting logic applied before anything runs
- The recorded history table used to detect already applied entries
- An explicit override setting for the rare legitimate out of order case

---

## 7. Setup & Configuration

No extra dependency is required beyond the migration tool's own ordering configuration already available by default.

**properties**

```properties
spring.flyway.out-of-order=false
```

Leaving this setting at its strict default is the right choice for the overwhelming majority of projects.

---

## 8. Basic Implementation

Flyway configured to reject any out of order migration by default.

**properties**

```properties
spring.flyway.out-of-order=false
```

Flyway explicitly allowing a hotfix migration to fill a gap left by an earlier branch.

**properties**

```properties
spring.flyway.out-of-order=true
```

---

## 9. Advanced Concepts

Real teams working across multiple branches occasionally run into a genuine gap in their version sequence.

How that gap is handled says a lot about whether a team's ordering strategy is robust.

### 9.1 The Hotfix Branch Problem

A hotfix branch merged and deployed quickly can leave a gap that an in progress feature branch's earlier versioned migration needs to fill later.

![A hotfix branch deployed first and a feature branch merged later leaving a gap filled through an out of order migration](../images/spring-boot-microservices-a-to-z-migration-ordering/1787982877368-614831193.png)

### 9.2 Dependency Ordering Beyond Version Numbers

Two migrations can share a technically valid version order yet still violate an actual dependency if one needs the other's table to already exist.

---

## 10. Practical / Real-World Usage

Strict ordering by default is the norm while out of order handling stays reserved for rare situations.

- Teams running strict default ordering to catch accidental sequencing mistakes early
- Occasional controlled use of out of order settings for legitimate hotfix scenarios
- Careful changelog organization in Liquibase projects to keep dependency order correct

![A development team relying on strict ordering by default to catch sequencing mistakes early before they reach the database](../images/spring-boot-microservices-a-to-z-migration-ordering/1787982878734-320228254.png)

---

## 11. Error Handling & Troubleshooting

Most ordering problems trace back either to a genuine sequencing mistake or an override left enabled longer than it should have been.

| Problem | Likely Cause | Fix |
|---|---|---|
| The migration tool refuses to apply a script citing out of order versions | A lower versioned script arrived after a higher version already ran | Merge branches more frequently or enable out of order deliberately |
| A migration fails because a table it expects does not exist yet | Two migrations were ordered incorrectly relative to their real dependency | Reorder or re version the scripts to match their actual dependency |
| ChangeSets apply in an unexpected sequence | Include directives were listed in the wrong order inside the changelog | Reorder the include directives to match the intended sequence |
| The out of order setting hides a genuine mistake | Out of order was left enabled permanently rather than for a specific known case | Re-disable it once the specific gap has been resolved |

> **Note**
> 
> Treat out of order settings as a deliberate temporary exception rather than a permanent default. Leaving it enabled indefinitely hides genuine sequencing mistakes.

---

## 12. Testing Performance & Security

### Testing

Verify the full migration history applies in the exact same order against a fresh database every single time.

### Performance

Ordering checks themselves are effectively instantaneous compared to running the actual migrations.

### Security

A strict enforced order prevents a maliciously or accidentally reordered script from silently changing schema history.

---

## 13. Best Practices

- Leave strict ordering enabled as the default for every environment
- Merge branches frequently to minimize the chance of a real version gap
- Enable out of order handling only temporarily for a specific known case
- Organize Liquibase changelogs so their include order matches real dependencies
- Verify the full migration history against a fresh database regularly

### Key Takeaway

1. Migration ordering is the deterministic sequence a tool applies scripts in
2. Flyway orders by version number while Liquibase orders by changelog position
3. Strict ordering by default catches sequencing mistakes before they cause harm
4. Out of order handling exists for rare cases and should never become the norm

