# Transaction Boundary

*Spring Boot & Microservices › Transactions in Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-33-transactions-in-microservices/spring-boot-microservices-a-to-z-transaction-boundary

*A transaction boundary marks exactly where a commit or rollback decision applies since drawing that boundary carelessly creates many of the problems just described.*

![Distributed difficulty covered why coordination across services is hard while a transaction boundary marks exactly where a commit or rollback decision applies since drawing that boundary carelessly creates many of the problems just described](../images/spring-boot-microservices-a-to-z-transaction-boundary/1788416704345-874543460.png)

---

## 1. What is a Transaction Boundary?

A transaction boundary starts when the first database write begins.

It ends at an explicit commit or an automatic rollback on failure.

Anything outside that boundary is not protected by the same all or nothing guarantee.

> 💡 **Definition**
> 
> A transaction boundary is the scope where a transaction boundary starts when the first database write begins it ends at an explicit commit or an automatic rollback on failure and anything outside that boundary is not protected by the same all or nothing guarantee.

---

## 2. Why Transaction Boundaries Matter

Calling a remote service from inside a local transaction boundary leaves the transaction holding database locks while waiting on an unrelated network call.

Keeping remote calls outside the transaction boundary instead lets the database transaction stay short while the remote call is handled separately.

### What A Well Drawn Boundary Provides

- Short database transactions that release locks quickly
- Clear separation between local consistency and remote coordination
- Fewer requests queued up waiting on locks held during a slow call
- A design that scales cleanly as more remote dependencies get added

---

## 3. Analogy: A Fence Marking Property Responsibility

Picture a fence marking exactly which part of a property one owner is responsible for where without a clear fence neighbors argue over who must fix what after a damage event and a clear fence line makes responsibility obvious before anything goes wrong.

> 💡 **Analogy**
> 
> A fence marking exactly which part of a property one owner is responsible for has without a clear fence neighbors argue over who must fix what after a damage event. A clear fence line makes responsibility obvious before anything goes wrong at all. A transaction boundary gives a codebase that same clear line of responsibility.

![A fence marking exactly which part of a property one owner is responsible for where without a clear fence neighbors argue over who must fix what after a damage event and a clear fence line makes responsibility obvious before anything goes wrong](../images/spring-boot-microservices-a-to-z-transaction-boundary/1788416704927-358718433.png)

---

## 4. Core Concepts

A few core ideas define exactly how a transaction boundary behaves.

### 4.1 Where It Starts

A transaction boundary starts when the first database write begins.

### 4.2 Where It Ends

It ends at an explicit commit or an automatic rollback on failure.

### 4.3 What Falls Outside It

Anything outside that boundary is not protected by the same all or nothing guarantee.

![Core boundary ideas including a transaction boundary starts when the first database write begins it ends at an explicit commit or an automatic rollback on failure and anything outside that boundary is not protected by the same all or nothing guarantee](../images/spring-boot-microservices-a-to-z-transaction-boundary/1788416705563-686292430.png)

---

## 5. How It Works

A remote call placed inside a transactional method sits outside the database guarantee even though it shares the same method.

1. A developer marks a method as transactional defining where the boundary begins
2. Database writes inside that method share one transaction context
3. Any call to a remote service made inside that method sits outside the database transaction
4. If the remote call fails after a write already committed the boundary cannot undo it

![Developer marking a method as transactional defining where the boundary begins database writes inside that method sharing one transaction context any call to a remote service made inside that method sitting outside the database transaction and if the remote call fails after a write already committed the boundary cannot undo it](../images/spring-boot-microservices-a-to-z-transaction-boundary/1788416706246-448635879.png)

---

## 6. Architecture & Components

Drawing boundaries well means separating database writes from remote calls into distinct steps.

- A transactional method scoped tightly around local database writes only
- Remote calls placed outside the transactional method boundary
- A saga or coordination layer handling the remote steps separately
- Monitoring that flags transactions held open longer than expected

| Boundary Placement Choice | Tradeoff |
|---|---|
| Calling a remote service from inside a local transaction boundary | Leaves the transaction holding database locks while waiting on an unrelated network call |
| Keeping remote calls outside the transaction boundary instead | Lets the database transaction stay short while the remote call is handled separately |

---

## 7. Setup & Configuration

Scoping a transaction tightly around only the local writes it needs keeps its boundary short and predictable.

**java**

```java
@Transactional
public void saveOrder(Order order) {
    orderRepository.save(order);
}
```

This exact method keeps its transaction boundary scoped only to the local order write with no remote call inside it.

---

## 8. Basic Implementation

Placing a remote call after the transactional method returns keeps the database lock window as short as possible.

**java**

```java
public void checkout(Order order) {
    saveOrder(order);
    paymentClient.charge(order);
}
```

This exact flow commits the local order write first and only then makes the remote payment call outside any open transaction.

---

## 9. Advanced Concepts

Choosing to call remote services inside versus outside a transaction changes how long database locks stay held.

### 9.1 Remote Calls Inside The Boundary

Calling a remote service from inside a local transaction boundary leaves the transaction holding database locks while waiting on an unrelated network call.

### 9.2 Remote Calls Outside The Boundary

Keeping remote calls outside the transaction boundary instead lets the database transaction stay short while the remote call is handled separately.

![Calling a remote service from inside a local transaction boundary leaving the transaction holding database locks while waiting on an unrelated network call compared to keeping remote calls outside the transaction boundary instead which lets the database transaction stay short while the remote call is handled separately](../images/spring-boot-microservices-a-to-z-transaction-boundary/1788416706879-451371870.png)

---

## 10. Practical / Real-World Usage

A slow payment call inside a transaction shows exactly how a poorly drawn boundary degrades the whole service.

- A method calls a payment service while holding an open database transaction
- The payment call hangs for several seconds while rows stay locked
- Other requests queue up behind those locks and the whole service slows down
- Moving the payment call outside the transaction resolves the slowdown entirely

![Method calling a payment service while holding an open database transaction the payment call hanging for several seconds while rows stay locked and other requests queuing up behind those locks and the whole service slowing down](../images/spring-boot-microservices-a-to-z-transaction-boundary/1788416707461-649944026.png)

---

## 11. Error Handling & Troubleshooting

Most transaction boundary issues trace back to a remote call placed inside a transactional method or a boundary drawn far too broadly.

| Problem | Likely Cause | Fix |
|---|---|---|
| Database locks are held far longer than expected | A remote call sits inside the transactional method boundary | Move the remote call outside the transaction boundary |
| A transaction spans far more logic than intended | Transactional annotation was placed too high up the call stack | Scope the transactional boundary tightly around only related writes |
| Requests queue up during a slow downstream dependency | Database locks are held while waiting on that slow dependency | Remove any remote calls from inside the open transaction |
| A rollback fails to undo a remote side effect | The remote call was outside the boundary and already committed | Use a compensating action rather than expecting automatic rollback |

> **Note**
> 
> A transaction boundary only protects what happens strictly inside it and never automatically extends to remote calls.

---

## 12. Testing Performance & Security

### Testing

Verify a transactional method never makes a remote call while its database transaction is still open.

### Performance

Short well scoped transactions release database locks quickly keeping throughput high under concurrent load.

### Security

Long held transactions can become a denial of service risk if an attacker deliberately triggers slow paths inside the boundary.

---

## 13. Best Practices

- Scope transaction boundaries tightly around only related local writes
- Never make a remote call from inside an open transaction
- Monitor transactions held open longer than expected
- Use compensating actions for anything outside the boundary
- Review transactional method placement during code review

### Key Takeaway

1. A transaction boundary marks where an all or nothing guarantee applies
2. Remote calls belong outside that boundary not inside it
3. Careless boundaries create the exact coordination problems seen earlier
4. The next topic covers data consistency across service boundaries

