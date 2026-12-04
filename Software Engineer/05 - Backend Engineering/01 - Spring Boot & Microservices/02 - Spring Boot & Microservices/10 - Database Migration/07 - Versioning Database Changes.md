# Versioning Database Changes

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-versioning-database-changes

*Versioning database changes means giving every schema change a specific ordered identifier so its exact position in history is never ambiguous.*

![A developer picking a version identifier embedding it in a filename and the migration tool sorting and applying scripts in order](../images/spring-boot-microservices-a-to-z-versioning-database-changes/1787982442563-936046862.png)

---

## 1. What is Versioning Database Changes?

Versioning database changes means giving every schema change a specific ordered identifier so its exact position in history is never ambiguous.

That identifier might be a simple sequential number or a timestamp depending on the strategy a team chooses.

The chosen strategy directly affects how safely multiple developers can add migrations at the same time.

A schema's version and the application code expecting that schema effectively travel together through every deployment.

> 💡 **Definition**
> 
> Versioning database changes means assigning every migration a specific ordered identifier so its exact place in the schema's history is always unambiguous.

---

## 2. Why Versioning Database Changes Matters

Two developers adding a migration on separate branches at the same time can easily pick the exact same version number by accident.

The versioning strategy a team chooses decides whether that collision is likely or effectively impossible.

### What Versioning Strategy Affects

- How likely two developers are to accidentally collide on the same version
- How clearly a schema version maps back to a specific application release
- How easy it is to tell at a glance which changes are newer
- How painful merging two branches with new migrations is

---

## 3. Analogy: A Git Commit Log For The Database Schema

Think of schema versioning like a git commit log where every migration is one commit building directly on the state before it.

> 💡 **Analogy**
> 
> A commit log never lets two commits pretend to be the exact same point in history. Each one builds on a specific known parent state. Schema versioning gives a database that exact same unambiguous linear history.

![A new migration building directly on a known parent state producing an unambiguous linear history](../images/spring-boot-microservices-a-to-z-versioning-database-changes/1787982443728-67303225.png)

---

## 4. Core Concepts

Teams typically choose between a small number of established versioning strategies.

### 4.1 Sequential Integer Versioning

Sequential integer versioning numbers migrations one two three and so on in the order they are meant to apply.

### 4.2 Timestamp Versioning

Timestamp versioning names each migration after the exact moment it was written which all but eliminates accidental collisions.

### 4.3 Version To Release Mapping

Some teams tag migrations with the application release they belong to keeping schema and code history visibly aligned.

### 4.4 Deterministic Ordering

Whatever strategy is chosen the migration tool must be able to sort every version into one single deterministic order.

| Strategy | Collision Risk |
|---|---|
| Sequential integers | High when developers work in parallel |
| Timestamps | Very low even under heavy parallel work |

![Sequential integer versioning carrying high collision risk compared to timestamp versioning carrying very low risk](../images/spring-boot-microservices-a-to-z-versioning-database-changes/1787982444510-523403464.png)

---

## 5. How It Works

A migration's version identifier does its real work the moment the migration tool needs to decide what order to apply scripts in.

That ordering decision happens the same way on every single run regardless of the versioning strategy chosen.

1. A developer picks a new version identifier following the team's chosen strategy
2. They name the migration script with that version as its prefix
3. The migration tool sorts every script by its version before applying anything
4. It applies scripts strictly in that sorted order regardless of when each was written

![A version identifier picked named into a script sorted by the migration tool then applied in that sorted order](../images/spring-boot-microservices-a-to-z-versioning-database-changes/1787982445299-654316688.png)

---

## 6. Architecture & Components

Versioning is ultimately a naming convention rather than a separate piece of infrastructure.

Its effectiveness depends entirely on the migration tool respecting that convention consistently.

- The version identifier itself embedded in each migration's filename
- The migration tool's sorting logic determining final application order
- The recorded history table storing exactly which versions have run
- Source control merging multiple developers' versioned scripts together

---

## 7. Setup & Configuration

No special dependency is required beyond the migration tool already chosen for the project since this is purely a naming decision.

**text**

```text
V1__create_product_table.sql
V2__add_category_column.sql
```

The exact naming pattern simply needs to match whatever convention the chosen migration tool expects.

---

## 8. Basic Implementation

Sequential integer versioned filenames for two related changes.

**text**

```text
V1__create_product_table.sql
V2__add_category_column.sql
```

Timestamp versioned filenames for the exact same two changes.

**text**

```text
V20260810090000__create_product_table.sql
V20260812141500__add_category_column.sql
```

---

## 9. Advanced Concepts

Source control merging two branches cleanly does not guarantee their migration versions are also conflict free.

A migration collision can slip through a clean git merge entirely unnoticed until it reaches a shared database.

### 9.1 Merge Conflicts Between Branches

Two branches each adding sequential version three can merge cleanly in git yet still collide the moment both land on the same database.

![Branch A and branch B both adding version three merging into main and triggering a version collision](../images/spring-boot-microservices-a-to-z-versioning-database-changes/1787982446370-363287747.png)

### 9.2 Coordinating Versions Across A Team

Teams using sequential numbering often adopt a quick check in continuous integration that rejects a duplicate version before it ever merges.

---

## 10. Practical / Real-World Usage

Both major versioning strategies show up regularly depending on a team's size and how much parallel migration work happens.

- Small teams using simple sequential integers with low collision risk
- Larger teams using timestamps to avoid any coordination overhead at all
- Release tagged migrations helping trace a schema version back to a specific deployment

![A release tagged migration's version identifier deployed alongside its matching application code against the database](../images/spring-boot-microservices-a-to-z-versioning-database-changes/1787982447337-670644560.png)

---

## 11. Error Handling & Troubleshooting

Most versioning problems trace back to two people independently choosing the same identifier.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two migrations share the same version number | Sequential numbering collided across parallel branches | Switch to timestamp based versioning or add a CI check |
| Migrations apply in an unexpected order | Version identifiers did not sort the way the team assumed | Verify the exact sort behavior of the chosen versioning format |
| A merge introduces a silent duplicate version | Two branches picked the same sequential number independently | Catch it with an automated duplicate version check in CI |
| A schema version does not match the deployed code version | Migrations were not coordinated with the corresponding release | Tag migrations with their intended release explicitly |

> **Note**
> 
> A CI check that scans for duplicate migration versions catches collisions long before they ever reach a shared database.

---

## 12. Testing Performance & Security

### Testing

Add a CI check verifying no two migration files share the same version identifier before a merge is allowed.

### Performance

The versioning strategy chosen has no runtime performance impact on the database itself.

### Security

A clear versioned history makes it easy to audit exactly when a schema change shipped and by whom.

---

## 13. Best Practices

- Choose timestamp versioning for teams with frequent parallel migration work
- Add an automated CI check catching duplicate version identifiers
- Keep migration versions and application releases coordinated deliberately
- Document the team's chosen versioning convention clearly
- Never rename an already applied migration's version identifier

### Key Takeaway

1. Versioning gives every schema change an unambiguous ordered identifier
2. Sequential integers are simple but collide easily under parallel work
3. Timestamp versioning nearly eliminates that collision risk entirely
4. An automated duplicate check catches collisions before they reach a shared database

