# Changelog

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-changelog

*A changelog is the file that lists every database change in the exact order it should be applied.*

![A master changelog including individual changelog files flattened into one sequence applied to the database](../images/spring-boot-microservices-a-to-z-changelog/1787982241903-493636066.png)

---

## 1. What is Changelog?

A changelog is the file that lists every database change in the exact order it should be applied.

It acts as the single source of truth a migration tool reads to know what the target schema should look like.

A large project typically splits its changelog into several smaller files linked together through one master file.

Liquibase calls this file a changelog explicitly while other tools express the same idea through a folder of ordered scripts.

> 💡 **Definition**
> 
> A changelog is the file or set of files listing every database change in the exact order a migration tool should apply them.

---

## 2. Why Changelog Matters

Without one authoritative ordered list two developers could easily apply schema changes in a different order on their own machines.

A changelog is what keeps that order identical everywhere the migration tool runs.

### What A Changelog Provides

- One authoritative ordered list of every schema change
- A single place documenting the full history of a database's structure
- A natural place to organize related changes by feature or release
- A foundation the migration tool relies on to avoid reapplying anything

---

## 3. Analogy: A Table Of Contents That Locks In Reading Order

Think of a changelog like a table of contents that locks in the exact order chapters must be read rather than leaving it to guesswork.

> 💡 **Analogy**
> 
> A reader who skips around a table of contents risks missing context an earlier chapter set up. Following it in order guarantees every chapter makes sense when it is reached. A changelog locks a database's change history into that exact same guaranteed order.

![A reader following a table of contents in order understanding the story compared to skipping around and losing context](../images/spring-boot-microservices-a-to-z-changelog/1787982243016-336200348.png)

---

## 4. Core Concepts

A few structural ideas make a changelog manageable even as a project's history grows large.

### 4.1 The Master Changelog

The master changelog is the single top level file a migration tool reads first to discover every other change.

### 4.2 Include And IncludeAll

Include and includeAll directives pull in individual changelog files or entire folders of them into the master changelog.

### 4.3 Changelog Formats

A changelog can be written in XML YAML JSON or plain SQL depending on the tool and a team's own preference.

### 4.4 Organizing By Feature Or Release

Splitting changelogs into folders per feature or release keeps a large history easier to navigate than one enormous file.

| Format | Common With |
|---|---|
| XML | Liquibase's original format |
| YAML | Liquibase teams preferring lighter syntax |
| Plain SQL scripts | Flyway and SQL first Liquibase changelogs |

![XML YAML and plain SQL changelog formats all read by the same migration tool](../images/spring-boot-microservices-a-to-z-changelog/1787982243983-608657801.png)

---

## 5. How It Works

A migration tool needs one deterministic way to discover every change no matter how many files a project splits its changelog into.

Following include directives from a single entry point is exactly how it achieves that.

1. The migration tool opens the master changelog file first
2. It follows every include or includeAll directive to discover the full change list
3. It flattens that discovery into one complete ordered sequence of changes
4. It applies whichever of those changes have not already been recorded

![A master changelog opened include directives followed flattened into one sequence then unrecorded changes applied](../images/spring-boot-microservices-a-to-z-changelog/1787982244752-756884461.png)

---

## 6. Architecture & Components

The changelog structure introduces a clean separation between organization on disk and the flat sequence a database sees.

That separation is what lets a project reorganize its files without touching what the database receives.

- The master changelog file acting as the entry point
- Individual included changelog files organized by feature or release
- The migration tool resolving includes into one flattened change sequence
- The recorded history table confirming what has already been applied

---

## 7. Setup & Configuration

No special dependency is needed beyond the migration tool already chosen for the project.

**yaml**

```yaml
databaseChangeLog: - include: file: db/changelog/product-schema.yaml
```

The master changelog path itself is typically the only configuration a migration tool needs pointed at it.

---

## 8. Basic Implementation

A master changelog including two feature specific changelog files.

**yaml**

```yaml
databaseChangeLog: - include: file: db/changelog/product-schema.yaml - include: file: db/changelog/order-schema.yaml
```

An includeAll directive pulling in every changelog file inside a versioned folder.

**yaml**

```yaml
databaseChangeLog: - includeAll: path: db/changelog/releases/2026-08/
```

---

## 9. Advanced Concepts

A project spanning years of schema changes needs a deliberate organizing structure rather than one continuously growing file.

Grouping changes by release is one of the most common ways teams keep that structure manageable.

### 9.1 Changelog Organization At Scale

Large projects often organize changelogs into one folder per release so a full history stays navigable even after years of changes.

![A changelog root organizing release folder one and release folder two into one full ordered history](../images/spring-boot-microservices-a-to-z-changelog/1787982245496-294082292.png)

### 9.2 Changelog As Living Documentation

A well organized changelog doubles as a readable history of exactly how a schema evolved over time.

---

## 10. Practical / Real-World Usage

This exact organizing pattern appears across nearly every project that has been evolving its schema for more than a few months.

- A master changelog assembling every feature team's schema changes into one history
- Release folders grouping changesets that shipped together
- Onboarding new developers by pointing them at one master changelog file

![A new developer pointed at the master changelog discovering the full schema history and applying it locally](../images/spring-boot-microservices-a-to-z-changelog/1787982246384-162088232.png)

---

## 11. Error Handling & Troubleshooting

Most changelog problems come from broken include paths or an accidental duplicate inclusion.

| Problem | Likely Cause | Fix |
|---|---|---|
| The migration tool cannot find an included file | A relative path in an include directive is wrong | Verify the include path matches the actual file location |
| Changes appear out of the intended order | includeAll relied on file naming that did not sort as expected | Name included files so their alphabetical order matches the intended order |
| The same change gets applied twice | The same file was accidentally included from two different places | Search the master changelog for duplicate include entries |
| The changelog becomes unreadable over time | Every change was left inside one enormous flat file | Split it into per feature or per release files |

> **Note**
> 
> Include paths are almost always relative to the changelog file that references them. A path that works from one location can silently break from another.

---

## 12. Testing Performance & Security

### Testing

Verify the flattened changelog produces the exact expected schema when applied against a completely fresh database.

### Performance

A large flattened changelog costs nothing extra at runtime once its history is already caught up.

### Security

A changelog's full history doubles as an audit trail of every structural change ever made to a database.

---

## 13. Best Practices

- Keep one clear master changelog as the single entry point
- Organize included files by feature or release rather than one flat list
- Name files so their sort order matches the intended application order
- Watch for accidental duplicate includes across a large changelog tree
- Treat the changelog as living documentation worth keeping readable

### Key Takeaway

1. A changelog lists every database change in the exact order to apply them
2. A master changelog assembles smaller included files into one sequence
3. Organizing by feature or release keeps a large history navigable
4. It serves as both a migration input and a readable record of schema history

