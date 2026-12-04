# Flyway

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-flyway

*Flyway is an open source migration tool that applies plain SQL scripts named with a strict version prefix in order.*

![A migration folder read by the Flyway runtime checking its schema history and applying pending scripts to the database](../images/spring-boot-microservices-a-to-z-flyway/1787982042111-157828896.png)

---

## 1. What is Flyway?

Flyway is an open source migration tool that applies plain SQL scripts named with a strict version prefix in order.

Each script's filename itself carries its version and description rather than a separate changelog file describing it.

It records every applied script inside its own flyway_schema_history table.

Its simpler convention over configuration approach makes it one of the most widely adopted migration tools in the Spring ecosystem.

> 💡 **Definition**
> 
> Flyway is a migration tool that applies versioned SQL scripts in strict filename order and tracks them inside its own schema history table.

---

## 2. Why Flyway Matters

Flyway's plain SQL approach means a developer writes the exact same SQL they would run manually with almost no extra syntax to learn.

Its strict naming convention alone is enough to guarantee scripts always apply in the same predictable order.

### What Flyway Offers

- Plain SQL migrations requiring no special changelog syntax to learn
- A strict filename convention that itself enforces ordering
- Automatic tracking through its own flyway_schema_history table
- Repeatable migrations for objects like views that should always reflect the latest definition

---

## 3. Analogy: A Strict Filing Cabinet That Only Accepts Numbered Folders In Order

Think of Flyway like a filing cabinet that only accepts folders labeled with a strict number and refuses anything filed out of sequence.

> 💡 **Analogy**
> 
> Folder one goes in first followed by folder two then folder three with no exceptions and no reordering allowed. Any attempt to file folder two again is simply rejected since it is already there. Flyway enforces that exact same strict numbered filing on every migration script.

![A filing clerk filing numbered folders in order and having them accepted while an out of sequence folder gets rejected](../images/spring-boot-microservices-a-to-z-flyway/1787982043380-501189050.png)

---

## 4. Core Concepts

A small naming convention carries most of the information Flyway needs to operate correctly.

### 4.1 Versioned Migrations

A versioned migration file is named with a V prefix a version number two underscores and a description.

### 4.2 Repeatable Migrations

A repeatable migration uses an R prefix and reruns automatically whenever its file content changes.

### 4.3 flyway_schema_history

Flyway records every applied script's version checksum and success status inside flyway_schema_history.

### 4.4 Checksums

Flyway computes a checksum for every script and refuses to reapply a script whose content has changed after being recorded.

| Prefix | Meaning |
|---|---|
| V | A versioned migration applied exactly once in order |
| R | A repeatable migration rerun whenever its content changes |
| U | An undo migration available only in Flyway Teams |

![V R and U migration prefixes each reaching the database in their own way](../images/spring-boot-microservices-a-to-z-flyway/1787982044098-398612714.png)

---

## 5. How It Works

Flyway follows the same predictable scan compare and apply sequence on every single run.

Nothing outside that sequence is needed to keep a schema up to date.

1. Flyway scans the configured migration folder for scripts
2. It compares those scripts against flyway_schema_history to find pending ones
3. It applies pending versioned migrations in strict version order
4. It applies any repeatable migrations whose checksum has changed since last run

![A migration folder scanned compared against history versioned scripts applied then changed repeatable scripts applied](../images/spring-boot-microservices-a-to-z-flyway/1787982044829-442601990.png)

---

## 6. Architecture & Components

Flyway keeps its footprint deliberately small compared to a fully structured changelog tool.

Its schema history table is the single source of truth for everything it has already applied.

- The versioned and repeatable SQL migration files themselves
- The Flyway runtime scanning and applying pending scripts
- The flyway_schema_history table tracking every applied script
- Spring Boot's autoconfiguration triggering Flyway automatically at startup

---

## 7. Setup & Configuration

Adding flyway-core to the classpath is enough for Spring Boot to detect and use it automatically.

**xml**

```xml
<dependency> <groupId>org.flywaydb</groupId> <artifactId>flyway-core</artifactId>
</dependency>
```

Spring Boot looks for migration scripts under classpath colon db slash migration by default.

---

## 8. Basic Implementation

A first versioned migration file named V1__create_product_table.sql.

**sql**

```sql
CREATE TABLE product ( id BIGINT PRIMARY KEY, name VARCHAR(255) NOT NULL, price DECIMAL(10, 2) NOT NULL
);
```

A repeatable migration recreating a view whenever its definition changes.

**sql**

```sql
CREATE OR REPLACE VIEW active_product_view AS
SELECT id, name, price FROM product WHERE active = true;
```

---

## 9. Advanced Concepts

An existing database that already has tables before Flyway is introduced needs a starting point rather than replaying its entire history.

Flyway's baseline feature exists specifically for that situation.

### 9.1 Baseline For Existing Databases

baselineOnMigrate lets Flyway start managing a database that already has a schema without requiring every past change to be replayed.

![An existing database using baselineOnMigrate to skip replaying past history and start tracking changes from that point forward](../images/spring-boot-microservices-a-to-z-flyway/1787982045562-487295559.png)

### 9.2 Undoing A Change Without Undo Migrations

The free version has no rollback for versioned migrations so undoing a change means writing a brand new forward migration instead.

---

## 10. Practical / Real-World Usage

Flyway is a common default choice across a large share of Spring Boot projects for its simplicity.

- Spring Boot projects favoring Flyway's simple SQL first convention
- Teams that prefer writing raw SQL over a structured changelog format
- Microservices each owning a small self contained Flyway migration folder

![A microservice with its own migration folder applying its own scripts against its own database](../images/spring-boot-microservices-a-to-z-flyway/1787982046295-458547887.png)

---

## 11. Error Handling & Troubleshooting

Most Flyway problems trace back to edited history or a migration that failed midway leaving the schema in a dirty state.

| Problem | Likely Cause | Fix |
|---|---|---|
| Flyway reports a checksum mismatch | An already applied script was edited after the fact | Never edit an applied script and add a new versioned script instead |
| Migration fails partway with a dirty schema error | A previous migration failed leaving the schema history in a dirty state | Repair the schema history table before retrying |
| baselineOnMigrate has no effect | It was only set after Flyway already attempted to run against existing tables | Set it before the very first Flyway run against that database |
| A repeatable migration never reruns | Its file content did not change so the checksum matched | Change the script content to trigger a rerun |

> **Note**
> 
> Flyway's repair command fixes a schema history left in a dirty state after a failed migration. Run it before retrying rather than editing the history table by hand.

---

## 12. Testing Performance & Security

### Testing

Run the full migration folder against a fresh database in continuous integration to confirm every script still applies cleanly in order.

### Performance

Flyway only applies pending scripts so repeated runs stay fast once the schema history is already caught up.

### Security

The schema history table's installed_by column records exactly who ran which migration for auditing purposes.

---

## 13. Best Practices

- Never edit an already applied migration script after the fact
- Keep each versioned migration focused on one specific change
- Use repeatable migrations only for objects like views that should always reflect the latest definition
- Run repair before retrying after a failed migration left the schema dirty
- Run the full migration folder against a fresh database regularly in CI

### Key Takeaway

1. Flyway applies plain SQL migrations named with a strict version prefix
2. flyway_schema_history tracks exactly which scripts have already run
3. Repeatable migrations rerun automatically whenever their content changes
4. Its simple convention over configuration approach makes it a common Spring Boot default

