# Database Migration in Spring Boot

*Spring Boot & Microservices › Database Migration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-10-database-migration/spring-boot-microservices-a-to-z-database-migration-in-spring-boot

*Spring Boot autoconfigures whichever migration tool it finds on the classpath and runs it automatically before the application starts serving traffic.*

![Spring Boot startup detecting a migration tool running migrations first then making the DataSource ready before serving traffic](../images/spring-boot-microservices-a-to-z-database-migration-in-spring-boot/1787982661978-662933086.png)

---

## 1. What is Database Migration in Spring Boot?

Spring Boot autoconfigures whichever migration tool it finds on the classpath and runs it automatically before the application starts serving traffic.

It does this by wiring the migration step as a dependency of the DataSource so nothing else touches the database until migrations finish.

Both Flyway and Liquibase plug into this exact same autoconfiguration pattern.

Getting this integration right is what makes schema migrations feel like a completely automatic part of every deployment.

> 💡 **Definition**
> 
> Database migration in Spring Boot is the framework's autoconfiguration that detects a migration tool and runs it automatically before any other component touches the database.

---

## 2. Why Database Migration in Spring Boot Matters

Running migrations automatically at startup removes the last manual step where a developer might forget to apply a pending schema change.

It also guarantees the schema is ready before Hibernate or any repository tries to use it.

### What Spring Boot's Integration Provides

- Automatic migration execution before the application starts serving traffic
- One guaranteed ordering between schema migration and everything else that touches the database
- Simple property based configuration instead of manual wiring
- A natural place to disable Hibernate's own schema management entirely

---

## 3. Analogy: A Building Inspector Who Signs Off Before Tenants Move In

Think of Spring Boot's migration integration like a building inspector who must sign off on a property before any tenant is allowed to move in.

> 💡 **Analogy**
> 
> No tenant unpacks a single box until the inspector has confirmed the building meets code. That same strict order protects the database here. Nothing touches it until the migration step has finished confirming the schema is correct.

![A building inspector signing off before tenants move in compared to tenants waiting outside when approval has not yet happened](../images/spring-boot-microservices-a-to-z-database-migration-in-spring-boot/1787982663745-681655091.png)

---

## 4. Core Concepts

A handful of specific behaviors define exactly how Spring Boot wires migrations in.

### 4.1 Autoconfiguration Detection

Spring Boot detects Flyway or Liquibase on the classpath and configures the matching bean automatically with no manual setup.

### 4.2 Migration Before DataSource Use

The migration bean is wired as a dependency other DataSource consumers depend on so migrations always run first.

### 4.3 Coordinating With Hibernate ddl auto

Setting hibernate ddl auto to validate or none stops Hibernate from ever trying to manage a schema migrations already own.

### 4.4 Default File Locations

Flyway looks under classpath colon db slash migration while Liquibase looks for a master changelog under classpath colon db slash changelog.

| Property | Purpose |
|---|---|
| spring.flyway.enabled | Turns Flyway's autoconfiguration on or off |
| spring.liquibase.enabled | Turns Liquibase's autoconfiguration on or off |
| spring.jpa.hibernate.ddl-auto | Controls whether Hibernate also tries to manage the schema |

![Spring Boot configuration properties for Flyway Liquibase and Hibernate ddl auto all shaping startup behavior](../images/spring-boot-microservices-a-to-z-database-migration-in-spring-boot/1787982664859-60973291.png)

---

## 5. How It Works

The exact same startup sequence runs regardless of whether a project uses Flyway or Liquibase.

That consistent sequence is what guarantees the database is always ready before anything else tries to use it.

1. Spring Boot detects a migration tool on the classpath during startup
2. It configures that tool's bean using properties supplied in application configuration
3. It wires that bean as a dependency ahead of the DataSource and JPA layer
4. The application only starts serving traffic once the migration step completes successfully

![A migration tool detected configured wired ahead of other consumers then completing before the application serves traffic](../images/spring-boot-microservices-a-to-z-database-migration-in-spring-boot/1787982665665-517158883.png)

---

## 6. Architecture & Components

Spring Boot's integration touches only a small number of pieces beyond what a project already has configured.

That small footprint is exactly why the integration feels automatic rather than like extra infrastructure.

- The autoconfigured Flyway or Liquibase bean itself
- The underlying DataSource both migrations and the application share
- An initializer bean enforcing migration runs before other DataSource consumers
- Hibernate configured to validate rather than manage the migration owned schema

---

## 7. Setup & Configuration

No additional bean definition is required beyond a small set of properties for the common case.

**properties**

```properties
spring.flyway.enabled=true
spring.flyway.locations=classpath:db/migration
spring.jpa.hibernate.ddl-auto=validate
```

Setting ddl auto to validate confirms Hibernate's entity mappings match the schema without ever letting it modify that schema.

---

## 8. Basic Implementation

Standard Flyway configuration alongside Hibernate set to validate only.

**properties**

```properties
spring.flyway.enabled=true
spring.flyway.locations=classpath:db/migration
spring.jpa.hibernate.ddl-auto=validate
```

A custom FlywayMigrationStrategy bean overriding the default migrate call.

**java**

```java
@Bean
public FlywayMigrationStrategy flywayMigrationStrategy() { return flyway -> { flyway.repair(); flyway.migrate(); };
}
```

---

## 9. Advanced Concepts

Not every environment needs the exact same migration behavior a production deployment relies on.

Tests and larger deployment pipelines often make different choices about when and how migrations run.

### 9.1 Disabling Migrations For Tests

Some test setups disable Flyway entirely and let Hibernate generate a throwaway schema instead for pure unit style tests.

![A test profile choosing between running real migrations or letting Hibernate generate a schema against a test database](../images/spring-boot-microservices-a-to-z-database-migration-in-spring-boot/1787982666692-977362567.png)

### 9.2 Running Migrations Separately From Application Startup

Larger teams sometimes run migrations as a distinct deployment pipeline step rather than letting every application instance attempt them at startup.

---

## 10. Practical / Real-World Usage

This exact integration pattern shows up in nearly every Spring Boot service that talks to a relational database.

- Typical Spring Boot services running Flyway automatically on every startup
- CI pipelines applying migrations against a test database before running integration tests
- Production deployments coordinating a dedicated migration step ahead of scaling up new instances

![A CI pipeline applying migrations against a test database before integration tests run](../images/spring-boot-microservices-a-to-z-database-migration-in-spring-boot/1787982667569-243407995.png)

---

## 11. Error Handling & Troubleshooting

Most problems here come from Hibernate and the migration tool disagreeing about who owns the schema.

| Problem | Likely Cause | Fix |
|---|---|---|
| Hibernate tries to alter a table migrations already manage | ddl-auto was left at update or create instead of validate | Set ddl-auto to validate once migrations own the schema |
| The application fails to start with a migration error | A migration script itself failed against the target database | Fix the failing script and repair the schema history if needed |
| Multiple application instances race to migrate at once | No locking coordinated migrations across parallel instance startups | Rely on the migration tool's own locking or run migrations as a separate step |
| Migrations are silently skipped in a test profile | spring.flyway.enabled was set to false for that profile | Confirm the intended profile wants migrations disabled |

> **Note**
> 
> Coordinate migrations carefully during rolling deployments. Multiple instances starting simultaneously can race to apply the same migration unless the tool's own locking handles it.

---

## 12. Testing Performance & Security

### Testing

Run migrations against a fresh embedded or containerized database in CI before every integration test suite.

### Performance

Migration execution adds a small fixed cost to startup time proportional to how many pending scripts exist.

### Security

Keep database credentials used for migrations managed just as securely as any other application credential.

---

## 13. Best Practices

- Set hibernate ddl-auto to validate once migrations own the schema
- Let Spring Boot's autoconfiguration handle the common case without manual bean wiring
- Coordinate migration execution carefully across rolling deployments
- Run migrations against realistic test databases in CI before every merge
- Keep migration credentials managed with the same rigor as production secrets

### Key Takeaway

1. Spring Boot autoconfigures Flyway or Liquibase automatically from the classpath
2. Migrations run before any other component can touch the database
3. Hibernate should be set to validate rather than manage a migration owned schema
4. Careful coordination matters most during rolling and multi instance deployments

