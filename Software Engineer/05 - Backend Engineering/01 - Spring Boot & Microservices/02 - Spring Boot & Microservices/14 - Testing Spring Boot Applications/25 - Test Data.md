# Test Data

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-test-data

*Test data loads a known dataset directly into a real test database through SQL scripts rather than constructing objects in memory the way test fixtures do.*

![A SQL script loading a known dataset into a real test database before a test runs](../images/spring-boot-microservices-a-to-z-test-data/1788094263424-190745249.png)

---

## 1. What is Test Data?

Test data specifically refers to loading a known dataset directly into a real database rather than constructing in memory objects.

This complements the test fixtures which focus on in memory object construction rather than database seeding.

Spring's Sql annotation lets a test execute a SQL script before or after a test method runs.

The data.sql and schema.sql naming conventions also let Spring Boot automatically seed a database at application startup.

> 💡 **Definition**
> 
> Test data loads a known dataset directly into a real database through SQL scripts using the Sql annotation or the data.sql and schema.sql naming conventions.

---

## 2. Why Test Data Matters

A repository test verifying a complex query needs realistic data present in the database rather than a single object constructed by hand.

Loading a known dataset through a script gives a test predictable data to query against without depending on whatever a previous test happened to leave behind.

### What Test Data Provides

- A predictable known dataset for testing queries against realistic data volumes
- A repeatable starting state independent of whatever a previous test left behind
- Support for loading data before a test and cleaning it up afterward
- A natural fit for verifying complex multi row query behavior

---

## 3. Analogy: Pre Loading A Warehouse With A Known Standard Inventory Before An Audit Drill

Think of test data like pre loading a warehouse's shelves with a known standard inventory count before running an audit drill rather than starting from completely empty shelves.

> 💡 **Analogy**
> 
> An audit drill practiced against empty shelves teaches nothing useful about counting real inventory. Pre loading a known standard inventory count gives the drill something realistic and predictable to verify against. Test data gives a database query test that same realistic predictable starting point.

![A warehouse pre loaded with a known standard inventory count instead of starting from empty shelves before an audit drill](../images/spring-boot-microservices-a-to-z-test-data/1788094263972-154590632.png)

---

## 4. Core Concepts

A few mechanisms cover the standard ways to load test data into a real database.

### 4.1 The Sql Annotation

This annotation on a test class or method executes a specified SQL script at a configurable point relative to the test.

### 4.2 The data.sql Convention

Spring Boot automatically executes a file named data.sql on the classpath to seed data during application startup.

### 4.3 The schema.sql Convention

Similarly a file named schema.sql automatically creates the database schema before data.sql populates it with rows.

![Test data loading mechanisms including the Sql annotation the data sql convention and the schema sql convention](../images/spring-boot-microservices-a-to-z-test-data/1788094264526-500100325.png)

---

## 5. How It Works

The Sql annotation's execution phase determines exactly when a script runs relative to the test method.

1. A test method begins running
2. The configured Sql execution phase is checked
3. BEFORE_TEST_METHOD runs the script before the test method's own logic executes
4. The test method then runs against that freshly loaded known dataset
5. AFTER_TEST_METHOD if configured runs a cleanup script once the test method finishes

![A test method's Sql execution phase determining whether a script runs before or after the test method's own logic](../images/spring-boot-microservices-a-to-z-test-data/1788094265104-660833842.png)

---

## 6. Architecture & Components

A few pieces cooperate to make SQL script based test data loading practical.

- The Sql annotation itself specifying which script to run and when
- A SQL script file typically placed on the test classpath
- The configurable execution phase controlling before or after timing
- The real test database the script loads data into

| Mechanism | Typical Use |
|---|---|
| Sql annotation | Loading a known dataset for one specific test |
| data.sql | Seeding baseline data automatically at application startup |
| schema.sql | Creating the database schema before data.sql populates it |

---

## 7. Setup & Configuration

A basic Sql annotation loads a script before a specific test method runs.

**java**

```java
@Test
@Sql("/orders-test-data.sql")
void findByStatusReturnsMatchingOrders() {
}
```

This script runs automatically before the test method's own logic begins by default.

---

## 8. Basic Implementation

A simple SQL script populates several known rows for a test to query against.

**sql**

```sql
INSERT INTO orders (product_name, status) VALUES ('widget', 'PENDING');
INSERT INTO orders (product_name, status) VALUES ('gadget', 'SHIPPED');
INSERT INTO orders (product_name, status) VALUES ('sprocket', 'PENDING');
```

A repository test can now query against exactly these three known rows and assert precisely on the expected result.

---

## 9. Advanced Concepts

Controlling the exact execution phase and cleaning up afterward matter for keeping tests fully isolated.

### 9.1 Configuring The Execution Phase

**java**

```java
@Test
@Sql(scripts = "/cleanup-orders.sql", executionPhase = Sql.ExecutionPhase.AFTER_TEST_METHOD)
void createsOrderSuccessfully() {
}
```

### 9.2 Cleanup Scripts

An explicit cleanup script running after a test guarantees no leftover data leaks into a later test even without relying purely on automatic transaction rollback.

![A BEFORE_TEST_METHOD script loading data and an AFTER_TEST_METHOD script cleaning up to keep every test isolated](../images/spring-boot-microservices-a-to-z-test-data/1788094265639-779283515.png)

---

## 10. Practical / Real-World Usage

Verifying a status filtering query against a known dataset shows test data loading solving a genuine testing need.

- A Sql annotation loads three known orders before the test method runs
- findByStatus is called querying specifically for pending orders
- The test asserts precisely against the two known pending orders from that script
- No ambiguity exists about what data the query is running against

![A findByStatus test loading three known orders through a Sql script and verifying the query result against them](../images/spring-boot-microservices-a-to-z-test-data/1788094266188-725613456.png)

---

## 11. Error Handling & Troubleshooting

Most test data problems come from script path mistakes or leftover data between tests.

| Problem | Likely Cause | Fix |
|---|---|---|
| A Sql script never seems to load any data | The script path does not correctly point to the actual file on the classpath | Verify the exact classpath location matches where the script lives |
| A test fails due to leftover data from a previous test | No cleanup script or automatic rollback isolated this test properly | Add an explicit cleanup script or rely on DataJpaTest's automatic rollback |
| A script fails with a duplicate key error | The same script ran twice without an intervening cleanup | Ensure cleanup runs reliably between test executions |
| schema.sql conflicts with Hibernate's automatic schema generation | Both mechanisms tried to create the same tables | Disable one of the two schema creation mechanisms explicitly |

> **Note**
> 
> Combine Sql scripts with DataJpaTest's automatic transaction rollback earlier in this module for the most reliable test isolation.

---

## 12. Testing Performance & Security

### Testing

Use Sql scripts specifically for tests that need realistic multi row data rather than every simple repository test.

### Performance

Loading a SQL script adds a small amount of overhead per test so keep scripts focused on exactly the rows a given test scenario needs.

### Security

Never place real production data or genuine credentials inside a test data script committed to source control.

---

## 13. Best Practices

- Use Sql scripts for tests that need realistic known multi row data
- Keep scripts focused on exactly the data a given test scenario requires
- Combine with DataJpaTest's automatic rollback for reliable test isolation
- Never place real production data or credentials in a committed test script
- Prefer test fixtures for simple single object needs and Sql scripts for genuine dataset needs

### Key Takeaway

1. Test data loads a known dataset directly into a real database through SQL scripts
2. The Sql annotation controls exactly which script runs and when relative to a test
3. data.sql and schema.sql provide automatic seeding at application startup
4. This complements rather than replaces the in memory test fixtures covered earlier

