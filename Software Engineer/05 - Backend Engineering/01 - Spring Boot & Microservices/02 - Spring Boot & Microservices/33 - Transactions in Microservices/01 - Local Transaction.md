# Local Transaction

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-local-transaction

*A local transaction keeps a group of changes inside one database consistent since a single service with its own database can rely on one simple guarantee.*

![Module 32 secured every call between services and clients while a local transaction keeps a group of changes inside one database consistent since a single service with its own database can rely on one simple guarantee](../images/spring-boot-microservices-a-to-z-local-transaction/1788416320244-640558912.png)

---

## 1. What is a Local Transaction?

All statements inside the transaction run against one database connection.

The database itself enforces atomicity consistency isolation and durability.

A commit or rollback decision applies to the whole group at once.

> 💡 **Definition**
> 
> A local transaction is a database mechanism where all statements inside the transaction run against one database connection the database itself enforces atomicity consistency isolation and durability and a commit or rollback decision applies to the whole group at once.

---

## 2. Why Local Transactions Matter

Running each update as its own separate transaction for convenience leaves related rows inconsistent if a middle update fails partway.

Grouping related updates into one local transaction instead guarantees related rows either all change or none change at all.

### What A Local Transaction Provides

- A simple guarantee that related changes never end up half applied
- Automatic rollback handled entirely by the database engine
- No custom compensation logic needed for a single database service
- A foundation that most business logic can rely on without extra thought

---

## 3. Analogy: Two Drawers In One Cash Register

Picture moving money between two drawers inside the same cash register where both drawers belong to one register operated by one person and either both drawers update together or neither drawer changes at all.

> 💡 **Analogy**
> 
> Moving money between two drawers inside the same cash register has both drawers belong to one register operated by one person. Either both drawers update together or neither drawer changes at all if something interrupts the move. A local transaction gives a database that same all or nothing guarantee.

![Moving money between two drawers inside the same cash register where both drawers belong to one register operated by one person and either both drawers update together or neither drawer changes at all](../images/spring-boot-microservices-a-to-z-local-transaction/1788416321081-75908415.png)

---

## 4. Core Concepts

A few core ideas define exactly how a local transaction behaves.

### 4.1 One Shared Connection

All statements inside the transaction run against one database connection.

### 4.2 Acid Guarantees

The database itself enforces atomicity consistency isolation and durability.

### 4.3 A Single Outcome

A commit or rollback decision applies to the whole group at once.

![Core local transaction ideas including all statements inside the transaction run against one database connection the database itself enforces atomicity consistency isolation and durability and a commit or rollback decision applies to the whole group at once](../images/spring-boot-microservices-a-to-z-local-transaction/1788416322089-720851425.png)

---

## 5. How It Works

Every statement inside the boundary shares one outcome decided only after all of them have run.

1. A service method begins a transaction before making any changes
2. Multiple inserts or updates run against the same database connection
3. If every statement succeeds the transaction commits all changes together
4. If any statement fails the database rolls back every change in the group

![Service method beginning a transaction before making any changes multiple inserts or updates running against the same database connection if every statement succeeds the transaction committing all changes together and if any statement fails the database rolling back every change in the group](../images/spring-boot-microservices-a-to-z-local-transaction/1788416323050-47196705.png)

---

## 6. Architecture & Components

A local transaction relies entirely on the database driver and connection already used by the service.

- A single database connection scoped to the transaction boundary
- A transaction manager coordinating commit and rollback decisions
- Isolation levels controlling how concurrent transactions interact
- A rollback trigger fired automatically on any unhandled exception

| Transaction Grouping Choice | Tradeoff |
|---|---|
| Running each update as its own separate transaction for convenience | Leaves related rows inconsistent if a middle update fails partway |
| Grouping related updates into one local transaction instead | Guarantees related rows either all change or none change at all |

---

## 7. Setup & Configuration

Enabling transaction management in Spring Boot needs only the standard data starter with no extra configuration for most cases.

**java**

```java
@Transactional
public void placeOrder(Order order, int quantity) {
    orderRepository.save(order);
    inventoryRepository.decrementStock(order.getSku(), quantity);
}
```

This exact method groups both writes into one local transaction so either both succeed together or neither takes effect.

---

## 8. Basic Implementation

Letting an exception propagate out of a transactional method is the standard way to trigger an automatic rollback.

**java**

```java
@Transactional
public void transferFunds(String from, String to, BigDecimal amount) {
    accountRepository.debit(from, amount);
    accountRepository.credit(to, amount);
}
```

This exact method rolls back both the debit and the credit automatically if either database call throws an exception.

---

## 9. Advanced Concepts

Choosing separate transactions versus one grouped transaction changes whether related rows can ever end up half applied.

### 9.1 Separate Transactions

Running each update as its own separate transaction for convenience leaves related rows inconsistent if a middle update fails partway.

### 9.2 One Grouped Transaction

Grouping related updates into one local transaction instead guarantees related rows either all change or none change at all.

![Running each update as its own separate transaction for convenience leaving related rows inconsistent if a middle update fails partway compared to grouping related updates into one local transaction instead which guarantees related rows either all change or none change at all](../images/spring-boot-microservices-a-to-z-local-transaction/1788416323840-811681924.png)

---

## 10. Practical / Real-World Usage

Placing an order shows exactly how a local transaction prevents an order from existing without a matching stock decrement.

- An order service creates an order row and decrements stock in the same call
- A constraint violation on the stock update triggers a rollback
- The order row disappears too since both changes shared one transaction
- No orphaned order record is ever left behind without matching stock

![Order service creating an order row and decrementing stock in the same call a constraint violation on the stock update triggering a rollback and the order row disappearing too since both changes shared one transaction](../images/spring-boot-microservices-a-to-z-local-transaction/1788416324724-143193591.png)

---

## 11. Error Handling & Troubleshooting

Most local transaction issues trace back to a caught exception swallowing the rollback trigger or a method missing the transactional boundary.

| Problem | Likely Cause | Fix |
|---|---|---|
| A failure leaves partial data behind despite an exception | The exception was caught and swallowed inside the method | Let the exception propagate or trigger rollback manually |
| A method silently commits changes even after an error | The method was never marked transactional in the first place | Add the transactional annotation to the method boundary |
| Related updates end up inconsistent under concurrent access | The isolation level allows unwanted interleaving between transactions | Choose an isolation level appropriate for the consistency needed |
| A transaction commits changes from an unrelated earlier operation | Transaction boundaries were drawn too broadly across unrelated logic | Scope transaction boundaries tightly around truly related changes |

> **Note**
> 
> A local transaction only protects consistency within one database and cannot coordinate changes across separate services on its own.

---

## 12. Testing Performance & Security

### Testing

Verify a forced failure partway through a transactional method rolls back every change in the group.

### Performance

Keeping transactions short and focused avoids holding database locks longer than necessary under load.

### Security

Scope transaction boundaries carefully so a rollback never leaves sensitive audit data in an inconsistent state.

---

## 13. Best Practices

- Group truly related database changes into one transaction
- Let exceptions propagate rather than swallowing rollback triggers
- Keep transaction boundaries short to reduce lock contention
- Choose isolation levels deliberately rather than relying on defaults
- Test rollback behavior explicitly for every transactional method

### Key Takeaway

1. A local transaction keeps related changes consistent within one database
2. The database itself enforces atomicity through commit and rollback
3. It cannot coordinate changes across separate services on its own
4. The next topic covers distributed transactions across multiple services

