# Why Database Migration

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-why-database-migration

*Database migration is the practice of tracking every schema change as a versioned script instead of editing tables by hand.*

![A developer's schema change turned into a versioned migration script applied consistently across dev staging and production databases](../images/spring-boot-microservices-a-to-z-why-database-migration/1787981848435-978433358.png)

---

## 1. What is Why Database Migration?

Database migration is the practice of tracking every schema change as a versioned script rather than editing tables by hand.

Each script describes exactly one change and gets applied in a strict predictable order.

Tools like Flyway and Liquibase automate applying those scripts consistently across every environment.

Understanding why this discipline exists matters before diving into any specific migration tool.

> 💡 **Definition**
> 
> Database migration is the discipline of recording every schema change as a versioned script applied consistently and in order across every environment.

---

## 2. Why Database Migration Matters

A schema changed manually in one environment and forgotten in another quietly drifts out of sync over time.

That drift eventually causes a deployment to fail in production for reasons nobody can reproduce locally.

### What Migration Discipline Prevents

- Schema drift between development staging and production databases
- Manual changes applied inconsistently or forgotten entirely in one environment
- No reliable record of exactly what changed and when it changed
- Deployments failing because the target schema does not match what code expects

---

## 3. Analogy: A Written Numbered Blueprint Instead Of Verbal Instructions

Think of database migration like renovating a building from a written numbered blueprint instead of passing along verbal instructions.

> 💡 **Analogy**
> 
> Verbal instructions repeated across several teams drift and produce a different result every time. A written numbered blueprint produces the exact same result no matter who follows it or when. Database migration scripts are that same numbered blueprint for a schema.

![A renovator following verbal instructions producing a different result each time compared to following a written numbered blueprint consistently](../images/spring-boot-microservices-a-to-z-why-database-migration/1787981849730-362245114.png)

---

## 4. Core Concepts

A handful of ideas repeat across every migration tool regardless of which one a project chooses.

### 4.1 Versioned Scripts

Every schema change is written as its own small versioned script rather than as an ad hoc manual edit.

### 4.2 Ordered Application

Scripts apply in a strict agreed order so every environment ends up with the exact same schema history.

### 4.3 A Recorded History Table

The migration tool keeps its own table recording exactly which scripts have already run against a given database.

### 4.4 Repeatable Automated Application

Applying migrations becomes a single automated step rather than a manual task someone has to remember.

| Approach | Consistency Across Environments |
|---|---|
| Manual schema edits | Drifts apart over time |
| Migration tool managed scripts | Stays consistent by design |

![Manual schema changes drifting apart compared to migration tool managed changes staying consistent across environments](../images/spring-boot-microservices-a-to-z-why-database-migration/1787981850470-256837237.png)

---

## 5. How It Works

A migration workflow follows the same short cycle regardless of the specific tool chosen.

That cycle is what keeps every environment's schema aligned over time.

1. A developer identifies a schema change that is needed
2. They write that change as a small versioned migration script
3. The script is committed to source control alongside the application code
4. A migration tool applies it automatically wherever the application runs

![A schema change written as a versioned script committed to source control then applied by a migration tool](../images/spring-boot-microservices-a-to-z-why-database-migration/1787981851265-665040936.png)

---

## 6. Architecture & Components

Migration tooling introduces only a small number of new moving pieces around an otherwise familiar deployment process.

Every piece exists specifically to keep schema changes tracked and reproducible.

- The versioned migration scripts themselves stored in source control
- The migration tool responsible for applying them in order
- A history table inside the database recording what has already run
- The deployment pipeline step that triggers migrations automatically

---

## 7. Setup & Configuration

A migration tool like Flyway is added as a dependency and picks up scripts from a conventional folder automatically.

**xml**

```xml
<dependency> <groupId>org.flywaydb</groupId> <artifactId>flyway-core</artifactId>
</dependency>
```

Spring Boot detects that dependency and runs pending migrations automatically on application startup.

---

## 8. Basic Implementation

A first versioned migration script creating a table.

**sql**

```sql
CREATE TABLE product ( id BIGINT PRIMARY KEY, name VARCHAR(255) NOT NULL, price DECIMAL(10, 2) NOT NULL
);
```

A second script adding a column on top of the first one in a later version.

**sql**

```sql
ALTER TABLE product ADD COLUMN category VARCHAR(100);
```

---

## 9. Advanced Concepts

A team of several developers each making schema changes independently needs a shared agreed history rather than isolated local edits.

Migration tooling is what makes that shared history possible without constant manual coordination.

### 9.1 Coordinating Schema Changes Across A Team

Every developer's migration script becomes part of one shared ordered history the moment it is committed and merged.

![Multiple developers contributing to one shared migration history applied in one agreed order across every environment](../images/spring-boot-microservices-a-to-z-why-database-migration/1787981852063-361220803.png)

### 9.2 Migrations As Part Of The Deployment Pipeline

Running migrations automatically as part of deployment removes the last manual step where drift could still creep in.

---

## 10. Practical / Real-World Usage

Migration tooling underpins schema management for essentially every serious Spring Boot application in production.

- New table and column changes shipped alongside the code that needs them
- Deployment pipelines running migrations automatically before releasing new code
- Onboarding a new developer to an identical schema with one command

![A deployment pipeline running migrations automatically against staging and production before verifying the schema](../images/spring-boot-microservices-a-to-z-why-database-migration/1787981852762-31858205.png)

---

## 11. Error Handling & Troubleshooting

Most migration related problems trace back to schema drift or scripts applied out of the expected order.

| Problem | Likely Cause | Fix |
|---|---|---|
| A deployment fails because a column is missing | A migration was applied locally but never committed | Ensure every schema change ships as a committed migration script |
| Two environments report different schema states | Manual changes were made directly against one environment | Stop manual changes and route every change through migrations |
| A migration tool refuses to apply a script | Its checksum no longer matches what was previously recorded | Never edit an already applied migration script after the fact |
| New developer's local schema does not match the team's | Migrations were never run against their local database | Run the full migration history against every new environment |

> **Note**
> 
> Never edit a migration script after it has already been applied anywhere. Add a new script instead so the recorded history stays trustworthy.

---

## 12. Testing Performance & Security

### Testing

Run the full migration history against a fresh test database to confirm it produces the exact expected schema.

### Performance

Migrations typically run once at startup or deployment so their overhead rarely matters compared to runtime query performance.

### Security

A tracked migration history gives a clear audit trail of exactly who changed the schema and when they changed it.

---

## 13. Best Practices

- Route every schema change through a versioned migration script
- Never edit an already applied migration script after the fact
- Run migrations automatically as part of the deployment pipeline
- Keep each migration script focused on one specific change
- Test the full migration history against a fresh database regularly

### Key Takeaway

1. Database migration tracks schema changes as versioned ordered scripts
2. It prevents schema drift between development staging and production
3. A migration tool automates applying scripts consistently everywhere
4. It is standard practice for any serious production Spring Boot application

