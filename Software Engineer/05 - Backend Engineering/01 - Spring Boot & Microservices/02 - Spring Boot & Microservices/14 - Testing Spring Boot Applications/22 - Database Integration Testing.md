# Database Integration Testing

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-database-integration-testing

*Database integration testing verifies complete persistence behavior across several related entities and repositories working together against a real database.*

![Several related entities and repositories exercised together against a real test database to verify complete persistence behavior](../images/spring-boot-microservices-a-to-z-database-integration-testing/1788094028714-419349686.png)

---

## 1. What is Database Integration Testing?

Database integration testing extends beyond the single repository focus in the earlier repository testing and DataJpaTest topics.

It verifies how several related entities and repositories behave together including cascading operations and constraint enforcement.

This is where cascade delete orphan removal and foreign key constraints already touched on in earlier modules get their real end to end verification.

It can also verify that a real migration script produces a schema the application works correctly against.

> 💡 **Definition**
> 
> Database integration testing verifies complete persistence behavior across multiple related entities and repositories including cascading operations and constraint enforcement against a real database.

---

## 2. Why Database Integration Testing Matters

A single repository test in isolation cannot catch a problem that only appears from the interaction between several related entities.

Cascade behavior and constraint enforcement in particular only reveal themselves when multiple related pieces interact together.

### What Database Integration Testing Provides

- Verification of cascading operations across related entities
- Confirmation that foreign key and other constraints are enforced
- Confidence that a multi step business operation leaves the database in a consistent state
- Validation that a real migration script produces a working schema

---

## 3. Analogy: A Full Supply Chain Dry Run Through Every Real Warehouse Stage

Think of database integration testing like running a full supply chain dry run moving goods through every real warehouse stage rather than testing just one shelf in isolation.

> 💡 **Analogy**
> 
> Testing one shelf confirms items can be placed and retrieved there but says nothing about how goods flow from receiving through storage to shipping. A full dry run through every real stage catches problems that only show up from that genuine end to end flow. Database integration testing gives persistence logic that same complete verification.

![A full supply chain dry run moving goods through every real warehouse stage rather than testing one shelf in isolation](../images/spring-boot-microservices-a-to-z-database-integration-testing/1788094029256-416452376.png)

---

## 4. Core Concepts

A few concerns cover what database integration testing focuses on beyond a single repository.

### 4.1 Multiple Related Entities Together

A test exercises several related entities and their repositories in the same scenario rather than one in isolation.

### 4.2 Cascading Operations

Deleting or updating a parent entity should correctly cascade to related child entities exactly as configured.

### 4.3 Constraint Enforcement

Foreign key constraints and other database level rules need to be verified as enforced rather than assumed.

![Database integration test scope covering multiple related entities cascading operations and constraint enforcement](../images/spring-boot-microservices-a-to-z-database-integration-testing/1788094029824-38854007.png)

---

## 5. How It Works

A database integration test saves related data and then exercises a multi step operation against it.

1. A parent entity is saved to a real test database
2. Related child entities are saved and properly linked to that parent
3. A multi step operation such as an order cancellation is exercised
4. The test verifies data remains consistent across every related table
5. Any cascading or constraint related behavior is confirmed to have applied

![A parent and related child entities saved a multi step operation exercised and data consistency verified across every related table](../images/spring-boot-microservices-a-to-z-database-integration-testing/1788094030405-989418938.png)

---

## 6. Architecture & Components

Database integration testing builds directly on the tools earlier in this module.

- DataJpaTest or SpringBootTest providing the loaded persistence context
- Test Containers when genuine database fidelity is needed for this verification
- Multiple related repository interfaces exercised together
- Real migration scripts producing the schema under test

| Concern | What Gets Verified |
|---|---|
| Cascade delete | Deleting a parent correctly removes related children |
| Orphan removal | A child removed from a parent collection is deleted |
| Foreign key constraints | An invalid reference is rejected by the database |
| Migration correctness | A real migration script produces a schema the application works against |

---

## 7. Setup & Configuration

A database integration test typically combines DataJpaTest with the repositories under test.

**java**

```java
@DataJpaTest
class OrderCascadeTest { @Autowired private OrderRepository orderRepository; @Autowired private OrderItemRepository orderItemRepository;
}
```

Both repositories are loaded together allowing the test to exercise their genuine interaction rather than testing either one in isolation.

---

## 8. Basic Implementation

A cascade delete test verifies that removing an order also removes its related items.

**java**

```java
@Test
void deletingOrderCascadesToOrderItems() { Order order = new Order("widget"); order.addItem(new OrderItem("widget", 2)); orderRepository.saveAndFlush(order); orderRepository.delete(order); orderRepository.flush(); assertTrue(orderItemRepository.findByOrderId(order.getId()).isEmpty());
}
```

This test confirms the cascade configuration works rather than just assuming the annotation alone guarantees correct behavior.

---

## 9. Advanced Concepts

Verifying real migration scripts and orphan removal round out a thorough database integration testing approach.

### 9.1 Testing Migration Scripts Against A Real Schema

Running the actual Liquibase or Flyway migration scripts covered in an earlier module against a real test database confirms the schema they produce works with the application's entity mappings.

### 9.2 Testing Orphan Removal

Removing a child from its parent's collection should delete that child from the database when orphan removal is configured which a direct test can confirm rather than assume.

![A real migration script producing a real schema that an integration test then runs against](../images/spring-boot-microservices-a-to-z-database-integration-testing/1788094030939-361799199.png)

---

## 10. Practical / Real-World Usage

Verifying cascade delete on an order shows database integration testing catching a genuine multi entity concern.

- An order with related order items is saved to the test database
- The order is deleted through the real repository
- The test confirms cascade delete configuration removed the related items
- A separate check confirms orphan removal behaves correctly for items removed individually

![An order deletion cascading to remove related order items with orphan removal separately verified](../images/spring-boot-microservices-a-to-z-database-integration-testing/1788094031493-778796482.png)

---

## 11. Error Handling & Troubleshooting

Most database integration testing problems come from an assumed rather than verified cascade or constraint configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| Cascade delete does not remove related children | The cascade configuration on the entity relationship was set incorrectly | Review and correct the cascade type on the relationship annotation |
| A constraint violation is never triggered in a test | The test never attempted the specific invalid operation that should violate it | Write an explicit test attempting the exact operation the constraint should reject |
| A migration test fails against a real database but passed against an embedded one | A vendor specific SQL difference was never caught by the embedded database | Rely on Test Containers for migration verification requiring genuine fidelity |
| Data appears inconsistent across related tables after a multi step operation | A transaction boundary was missing somewhere in the business logic | Review the transactional boundaries covered in the earlier transactions module |

> **Note**
> 
> Never assume a cascade or constraint configuration works correctly just because the annotation looks right. Write an explicit test that exercises the behavior.

---

## 12. Testing Performance & Security

### Testing

Cover every meaningful multi entity scenario including cascade delete orphan removal and constraint violations explicitly rather than assuming they work.

### Performance

Database integration tests are naturally heavier than single repository tests so use them deliberately for scenarios that need this broader scope.

### Security

Database integration tests are the right place to verify that a query correctly enforces tenant isolation or other data scoping constraints across related entities.

---

## 13. Best Practices

- Explicitly test cascade and orphan removal behavior rather than assuming annotations alone guarantee it
- Verify constraint enforcement with a test that deliberately attempts the invalid operation
- Use Test Containers when migration or vendor specific behavior needs verification
- Keep database integration tests focused on genuine multi entity concerns
- Reserve this broader scope for scenarios single repository tests structurally cannot catch

### Key Takeaway

1. Database integration testing verifies multi entity persistence behavior together
2. Cascading operations and constraint enforcement need explicit direct verification
3. Real migration scripts can be tested against a real schema for genuine confidence
4. This complements rather than replaces the single repository testing

