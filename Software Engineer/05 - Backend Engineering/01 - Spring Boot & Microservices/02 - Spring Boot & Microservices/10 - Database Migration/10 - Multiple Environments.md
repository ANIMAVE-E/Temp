# Multiple Environments

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-multiple-environments

*Multiple environments means running the exact same migration history across development staging and production while keeping certain environment specific pieces separate.*

![The same core migration script flowing from development through staging into production](../images/spring-boot-microservices-a-to-z-multiple-environments/1787982764840-243935181.png)

---

## 1. What is Multiple Environments?

Multiple environments means running the exact same migration history across development staging and production while keeping certain environment specific pieces separate.

The core schema migrations should apply identically everywhere while things like seed data only belong in development.

Spring profiles combined with a migration tool's own context or location features are what separate those environment specific pieces.

Getting this separation right is what lets a migration get proven safe in staging before it ever touches production.

> 💡 **Definition**
> 
> Multiple environments is the practice of applying the same core migration history everywhere while keeping environment specific pieces like seed data properly separated.

---

## 2. Why Multiple Environments Matters

A migration that only ever ran locally carries real risk the first time it touches a production sized database.

Promoting the exact same script through development staging and then production is what proves it safe before it matters.

### What Environment Separation Protects

- Production never accidentally receiving development only seed data
- A migration getting validated against realistic data before it reaches production
- Every environment ending up with the exact same core schema history
- Environment specific credentials and connection details staying properly isolated

---

## 3. Analogy: A Play Rehearsed On A Smaller Stage Before Opening Night

Think of promoting a migration through environments like rehearsing a play on a smaller stage before it ever reaches opening night.

> 💡 **Analogy**
> 
> The rehearsal stage lets the cast catch mistakes where a bad reaction costs nothing. Opening night uses the exact same script only after it has already proven itself. Migrations move through staging the exact same way before ever reaching production.

![A theater cast rehearsing on a small stage until the script is proven safe before opening night](../images/spring-boot-microservices-a-to-z-multiple-environments/1787982765920-743072219.png)

---

## 4. Core Concepts

A small set of mechanisms give a project control over what runs in each environment.

### 4.1 Spring Profiles

Spring profiles select which application properties file including database connection details apply for a given environment.

### 4.2 Flyway Locations Per Environment

Flyway can load migrations from separate folders per profile keeping development only seed scripts out of staging and production entirely.

### 4.3 Liquibase Contexts

Liquibase contexts tag individual changeSets so they only run in the environments they are meant for.

### 4.4 Promotion Order

A migration should always move through development staging and then production in that exact same order without skipping a stage.

| Environment | Typical Migration Content |
|---|---|
| Development | Core schema plus seed and test data |
| Staging | Core schema only validated against realistic data |
| Production | Core schema only applied after staging validation |

![Development staging and production environments all sharing the same underlying migration content](../images/spring-boot-microservices-a-to-z-multiple-environments/1787982766687-877844975.png)

---

## 5. How It Works

A migration follows the same short journey every single time regardless of how small or large the change is.

Skipping any step in that journey defeats the entire point of having separate environments.

1. A developer writes and tests a migration locally against a development database
2. The same script is promoted unchanged to a staging environment for validation
3. Staging runs it against a realistic dataset confirming timing and locking behavior
4. The identical script is finally promoted to production once staging confirms it is safe

![A migration written locally promoted unchanged to staging validated then promoted identically to production](../images/spring-boot-microservices-a-to-z-multiple-environments/1787982767418-488785045.png)

---

## 6. Architecture & Components

Environment separation relies on configuration rather than on any special infrastructure of its own.

The deployment pipeline is what enforces the correct promotion order between environments.

- Environment specific application properties selecting the right DataSource
- A shared core migration folder applied identically everywhere
- An environment scoped folder or context for anything that should not reach production
- A deployment pipeline enforcing the development staging production promotion order

---

## 7. Setup & Configuration

No extra dependency is required beyond the profile mechanism already built into Spring Boot.

**properties**

```properties
spring.profiles.active=dev
spring.flyway.locations=classpath:db/migration,classpath:db/migration/dev
```

Each environment's own properties file simply points at the migration locations appropriate for it.

---

## 8. Basic Implementation

Flyway locations configured to include a development only seed folder locally.

**properties**

```properties
spring.profiles.active=dev
spring.flyway.locations=classpath:db/migration,classpath:db/migration/dev
```

The same property in production pointing only at the core migration folder.

**properties**

```properties
spring.profiles.active=prod
spring.flyway.locations=classpath:db/migration
```

---

## 9. Advanced Concepts

Staging only earns trust when its data resembles what production will throw at a migration.

A handful of sparse test rows cannot expose the locking or timing problems a real production sized table would.

### 9.1 Keeping Staging Data Realistic

Staging validation only catches real problems when its data volume and shape resembles production rather than a handful of test rows.

![Staging with a production sized realistic data copy producing trustworthy validation compared to sparse test rows producing unreliable results](../images/spring-boot-microservices-a-to-z-multiple-environments/1787982768117-484473214.png)

### 9.2 Never Testing A Different Script In Production

The migration that runs in production must be byte for byte the same one already validated in staging never a quick edit made under pressure.

---

## 10. Practical / Real-World Usage

This exact environment separation pattern shows up across nearly every team running a serious deployment pipeline.

- Development environments including generous seed data migrations for local testing
- Staging environments validating real world timing before anything reaches production
- Production environments running only the exact core scripts already proven safe

![A development team's seed data migration staying local while its core migration reaches both staging and production databases](../images/spring-boot-microservices-a-to-z-multiple-environments/1787982768834-765954109.png)

---

## 11. Error Handling & Troubleshooting

Most environment related incidents come from configuration bleeding across boundaries that should have stayed separate.

| Problem | Likely Cause | Fix |
|---|---|---|
| Seed data accidentally appears in production | A development only migration folder was included in the production configuration | Restrict production's migration locations to the core folder only |
| A migration behaves differently in staging than in production | Staging's data volume or shape did not resemble production | Keep staging data closer to a realistic production sized copy |
| A migration was edited after passing staging | Someone modified the script under pressure before the production run | Never edit a script once it has passed staging validation |
| Environment credentials leak between environments | A shared properties file accidentally included another environment's secrets | Keep each environment's credentials in its own isolated configuration |

> **Note**
> 
> Never skip the development staging production promotion order and never let production run a script that differs even slightly from what staging already validated.

---

## 12. Testing Performance & Security

### Testing

Validate every migration against a staging environment with realistic data before it ever reaches production.

### Performance

Environment separation itself costs nothing extra since it is purely a configuration decision.

### Security

Keep each environment's database credentials fully isolated from every other environment's configuration.

---

## 13. Best Practices

- Promote the exact same migration script through every environment in order
- Keep development only seed data isolated from staging and production entirely
- Keep staging data volume and shape close to a realistic production copy
- Never edit a migration script after it has passed staging validation
- Isolate credentials and connection details cleanly per environment

### Key Takeaway

1. Multiple environments share the same core migration history by design
2. Spring profiles and tool specific contexts separate environment specific pieces
3. Migrations must promote unchanged through development staging then production
4. Realistic staging data is what makes that promotion step trustworthy

