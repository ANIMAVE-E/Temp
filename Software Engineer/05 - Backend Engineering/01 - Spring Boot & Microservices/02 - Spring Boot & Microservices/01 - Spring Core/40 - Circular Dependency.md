# Circular Dependency

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-circular-dependency

*The Autowired topic mentioned a circular dependency error only briefly as one possible startup failure without explaining what causes it. This topic finally gives that error the full attention it deserves covering exactly why two beans needing each other creates a genuine problem and what to do about it.*

![Bean A requiring Bean B while Bean B simultaneously requires Bean A leaving neither one able to finish construction first](../images/spring-boot-microservices-a-to-z-circular-dependency/1787169982123-235827622.png)

---

## 1. What is Circular Dependency?

A circular dependency happens when two or more beans depend on each other either directly or through a longer chain creating a loop the container cannot resolve in any straightforward order.

The simplest case involves exactly two beans where Bean A needs Bean B to finish constructing itself while Bean B simultaneously needs Bean A for the exact same reason.

Real codebases rarely present this cleanly though. A cycle often hides behind several layers of indirection making it harder to spot just by reading either class in isolation.

An OrderService and a PaymentService that both ended up needing each other's logic is a realistic example of how this kind of loop tends to appear in a growing codebase.

This kind of coupling tends to creep in gradually as two classes each pick up one small piece of functionality that really belonged somewhere else entirely.

> 💡 **Definition**
> 
> A circular dependency is a loop where two or more beans depend on each other either directly or through a chain leaving the container unable to construct any of them first.

---

## 2. Why Do We Need To Understand It?

A circular dependency is not a feature to use deliberately. It is a problem to recognise quickly and resolve correctly before it blocks an application from starting at all.

### 2.1 What Understanding This Problem Makes Possible

- Recognising the exact error message this specific problem produces
- Understanding why constructor injection catches this problem immediately
- Knowing the difference between a quick workaround and a proper structural fix
- Designing bean relationships from the start in a way that avoids this loop entirely

### 2.2 What Would Be Lost Without Understanding It

Without recognising this problem for what it is a developer might waste significant time chasing what looks like a random startup failure rather than the real underlying design issue.

| Without Understanding Circular Dependency | With Understanding Circular Dependency |
|---|---|
| A confusing startup error feels random and hard to trace | The exact cause is recognised immediately from the error |
| A quick workaround might paper over a real design flaw | The underlying design problem gets addressed properly |
| The same loop might reappear elsewhere in the codebase | The pattern is recognised and avoided going forward |

Building this recognition once means a developer can spot the early warning signs of a forming cycle long before the container ever throws its own exception.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Two Employees Each Waiting For The Other's Report First**
> 
> Picture two coworkers each writing a report that depends on reading the other person's report first. Employee One refuses to start writing until Employee Two hands over their report. Employee Two refuses to start for the exact same reason waiting on Employee One instead. Neither report ever gets written because both people are stuck waiting on each other. A circular dependency between two beans creates exactly this same deadlock. Bean A cannot finish being built until Bean B exists and Bean B cannot finish being built until Bean A exists. Neither one can ever go first which is precisely why the container has no way to resolve this loop on its own.

A manager stepping in to break the deadlock between the two coworkers plays exactly the role a developer plays when refactoring two beans out of their own circular trap.

![Two employees each refusing to start their report until the other hands theirs over first creating a deadlock mirroring two beans each needing the other to exist before either can finish construction](../images/spring-boot-microservices-a-to-z-circular-dependency/1787169982549-359081628.png)

---

## 4. Core Concepts

A handful of rules explain exactly how Spring reacts to this kind of loop.

### 4.1 Two Or More Beans Depending On Each Other

The loop does not need to involve exactly two beans. A longer chain of three or more beans can circle back to the first one just as easily.

A three bean cycle where Bean A needs Bean B which needs Bean C which needs Bean A back again is just as real a problem despite looking less obvious at first glance.

### 4.2 Constructor Injection Fails Immediately

Because a constructor needs every dependency resolved before it can even run the container has no partially built object to hand over breaking the cycle instantly with a clear error.

This strictness is a feature rather than a limitation since it guarantees a fully constructed object is always safe to use the moment its constructor finishes running.

### 4.3 Setter Or Field Injection Can Sometimes Work Around It

Since a setter or field runs after construction the container can sometimes hand over a partially built bean first letting the cycle technically resolve at the cost of relying on incomplete state briefly.

This same flexibility that makes the workaround possible is exactly what makes it risky since the partially built bean might be used before its setter dependency arrives.

### 4.4 Almost Always A Sign Of A Design Problem

Even when a workaround exists a circular dependency usually signals that two classes are too tightly coupled and would benefit from a cleaner separation of responsibilities.

### 4.5 Longer Cycles Are Harder To Spot

A cycle running through three or four beans is much easier to miss during a code review than the simple two bean case since the loop is not obvious from looking at either end alone.

![A circular dependency involving two or more beans where constructor injection fails immediately while setter or field injection can sometimes work around it though it almost always signals a design problem](../images/spring-boot-microservices-a-to-z-circular-dependency/1787169982634-157833852.png)

---

## 5. How It Works

The container follows a short sequence before giving up and reporting the exact problem it ran into.

1. The container starts constructing Bean A
2. It discovers Bean A needs Bean B and starts constructing Bean B
3. It discovers Bean B needs Bean A which is still not finished being built
4. Neither bean can complete and the container throws a clear exception

![The container trying to build Bean A needing Bean B trying to build Bean B needing Bean A with neither able to finish construction resulting in a BeanCurrentlyInCreationException](../images/spring-boot-microservices-a-to-z-circular-dependency/1787169982781-678655489.png)

---

## 6. Architecture & Components

A minimal example shows exactly the kind of code that triggers this specific failure through constructor injection.

**java**

```java
@Service
public class OrderService { private final PaymentService paymentService; public OrderService(PaymentService paymentService) { this.paymentService = paymentService; }
} @Service
public class PaymentService { private final OrderService orderService; public PaymentService(OrderService orderService) { this.orderService = orderService; }
}
```

Starting this application fails immediately since OrderService needs PaymentService and PaymentService needs OrderService with neither constructor able to run first.

| Injection Style | Behaviour With A Cycle |
|---|---|
| Constructor injection | Fails immediately with a clear exception |
| Setter or field injection | May resolve through a partially built bean |

---

## 7. Setup & Configuration

The proper fix almost always involves removing the loop entirely rather than working around it.

**java**

```java
@Service
public class NotificationService { // logic both OrderService and PaymentService needed
}
```

Extracting the shared logic both services needed into this new NotificationService breaks the loop completely since neither original service needs the other anymore.

---

## 8. Basic Implementation

A slightly larger example shows the refactored version of the earlier broken pair now depending on the shared service instead of each other.

**java**

```java
@Service
public class OrderService { private final NotificationService notificationService; public OrderService(NotificationService notificationService) { this.notificationService = notificationService; }
} @Service
public class PaymentService { private final NotificationService notificationService; public PaymentService(NotificationService notificationService) { this.notificationService = notificationService; }
}
```

Both OrderService and PaymentService now depend only on NotificationService which depends on nothing circular at all letting the application start cleanly.

Neither class lost any real functionality in this refactor. The shared piece of logic simply found a proper home instead of being duplicated or awkwardly cross referenced.

---

## 9. Advanced Concepts

Two points round out the full picture of how this problem can be handled when a true structural fix is not immediately possible.

### 9.1 Setter Injection As A Last Resort

Switching one side of the loop to setter injection lets the container hand over a partially constructed bean first technically breaking the deadlock though this should be treated as a temporary measure rather than a real solution.

A team choosing this route should treat it as a stopgap and schedule the real refactor rather than letting the workaround quietly become permanent.

![Two beans needing each other resolved by extracting shared logic into a third bean or replacing the direct dependency with an application event with setter injection remaining only as a last resort workaround](../images/spring-boot-microservices-a-to-z-circular-dependency/1787169982867-625572461.png)

### 9.2 Application Events As An Alternative

Replacing a direct dependency with an application event lets one bean announce something happened without needing a direct reference back to whatever bean reacts to that announcement.

This decoupling often turns out to be a genuine architectural improvement beyond simply fixing the immediate circular dependency error.

---

## 10. Practical / Real-World Usage

Real applications encounter this problem most often once two services grow organically toward needing pieces of each other's logic.

- OrderService and PaymentService discovered to be circularly dependent during a refactor
- A shared NotificationService extracted to break that exact loop cleanly
- An application event used instead of a direct reference for a one way notification
- A code review catching a new circular dependency before it ever reaches production

Every one of these examples shows the same underlying pattern where recognising the loop early made the eventual fix far simpler than untangling it after the fact.

![OrderService and PaymentService originally circularly dependent on each other resolved by extracting a shared NotificationService both can depend on instead](../images/spring-boot-microservices-a-to-z-circular-dependency/1787169982960-43439034.png)

---

## 11. Error Handling & Troubleshooting

Circular dependency related problems are usually easy to spot once a developer knows exactly what to look for in the error message.

| Symptom | What It Usually Means |
|---|---|
| BeanCurrentlyInCreationException at startup | Two or more beans form a circular dependency through constructor injection |
| A longer unexplained chain of bean names in the error | The cycle involves three or more beans rather than just two |
| Circular dependency disappears after switching to setter injection | The workaround succeeded but the underlying coupling still exists |
| The same cycle reappears after a refactor elsewhere | The root design problem was never truly addressed |

> **Debugging Tip**
> 
> A BeanCurrentlyInCreationException lists every bean involved in the cycle directly in its message making it usually straightforward to trace exactly which beans need to be decoupled.

---

## 12. Testing Performance & Security

### 12.1 Testing

Loading the full application context in a test reliably catches a circular dependency early exactly the same way it catches any other startup failure covered in earlier topics.

This is one more reason a full context loading test earns its place in a test suite even when most day to day testing happens at a narrower unit level.

### 12.2 Performance

A circular dependency itself has no runtime performance cost since the application never starts successfully in the first place until the loop is resolved.

### 12.3 Security

A circular dependency worked around through setter injection can leave a bean briefly using a null or partially initialised dependency which is worth reviewing carefully for anything security sensitive.

Reviewing exactly when each field becomes safe to use is worth documenting clearly for any bean that relies on this kind of workaround rather than a proper structural fix.

---

## 13. Best Practices

- Treat a circular dependency as a design signal rather than a bug to silence quickly
- Prefer extracting shared logic into a new bean over reaching for setter injection
- Use application events for one way notifications instead of a direct back reference
- Review new dependencies during code review to catch a forming cycle early
- Avoid relying on partially initialised beans even when a workaround technically works

Following these practices keeps a codebase free of hidden deadlocks between beans as new features naturally introduce new dependencies over time.

### Key Takeaway

1. A circular dependency is a loop where two or more beans depend on each other directly or indirectly
2. Constructor injection catches this problem immediately with a clear exception at startup
3. Setter or field injection can sometimes work around it but usually just hides the real design issue
4. Extracting shared logic into a new bean is almost always the correct long term fix

