# @Repository

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-repository

*The last topic covered Service as the stereotype for business logic. This topic moves one layer deeper to the classes that talk to a database. Repository has quietly appeared in nearly every layered example throughout this course as the thing a Service calls into and unlike Service this particular stereotype carries one truly useful piece of extra behaviour worth understanding properly.*

![A data access class marked with Repository becoming a registered bean through the same discovery mechanism as every other stereotype](../images/spring-boot-microservices-a-to-z-repository/1787204874490-170147034.png)

---

## 1. What is @Repository?

Repository is a stereotype annotation that marks a class as belonging to the data access layer of an application. Like Service it is built on top of Component but unlike Service it adds one concrete piece of runtime behaviour rather than existing purely for communication.

A class marked Repository typically talks directly to a database or another storage system and handles the raw details of fetching and saving data so the Service layer above it never has to deal with those details directly.

This clean separation is exactly what let OrderService in the previous topic stay completely unaware of how OrderRepository stored anything underneath it.

The one real behaviour Repository adds is exception translation covered fully later in this topic which converts storage specific errors into a single consistent family of exceptions regardless of which actual database technology sits underneath.

> 💡 **Definition**
> 
> Repository is a stereotype annotation built on top of Component that marks a class as belonging to the data access layer and enables Spring to automatically translate storage specific exceptions into a single consistent exception family.

---

## 2. Why Do We Need It?

Data access code tends to throw very specific low level exceptions tied to whatever database driver happens to be in use. Without something standardising these exceptions every catch block in an application would need to know about the specific database technology underneath it.

This same problem shows up regardless of team size but becomes far more painful once several teams share a codebase and each team assumes a different database technology sits underneath the code they are reading.

### 2.1 What Inconsistent Exceptions Would Cost

- Business logic would need to catch driver specific exception types directly
- Switching database technology would mean rewriting exception handling throughout the codebase
- No single consistent way to distinguish a duplicate key error from a connection failure
- Harder to write generic error handling that works regardless of storage technology

### 2.2 What Repository Gives Back

A class marked Repository gets wrapped so that whatever low level exception a database driver throws gets translated into one of Spring's own consistent DataAccessException family and this lets the rest of the application handle data errors the same way no matter what storage technology sits underneath.

| Without @Repository | With @Repository |
|---|---|
| Driver specific exceptions leak into business logic | Exceptions get translated into a consistent family |
| Switching databases risks breaking exception handling | Exception handling stays stable across database changes |
| No standard way to distinguish error categories | DataAccessException subtypes describe the failure clearly |

### 2.3 A Concrete Payoff Example

Imagine a project migrating from one database vendor to another. Business logic written against DataAccessException keeps working unchanged through that entire migration since the translation layer absorbs the difference while logic written against a vendor specific exception type would need to be rewritten everywhere it appears.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Library Front Desk**
> 
> A visitor to a library does not wander into the storage stacks themselves searching through thousands of shelves alone. They approach the front desk describe what they need and the librarian handles locating the actual book whether it lives on the second floor or in an offsite storage building. The visitor never needs to know exactly where or how that book was stored. A Repository plays exactly this librarian role for data. The Service layer simply asks for what it needs. The Repository handles the actual details of talking to the database and whatever specific problems might occur back there get translated into language the rest of the application already understands just like a librarian would explain a missing book in plain terms rather than in shelving jargon.

![A visitor asking a library front desk for a book which the librarian retrieves from the shelves mirroring a Repository fetching data from a database on behalf of a Service](../images/spring-boot-microservices-a-to-z-repository/1787204874730-278475260.png)

---

## 4. Core Concepts

A handful of ideas cover everything worth knowing about this particular stereotype.

### 4.1 Signals Data Access Role

Repository communicates that a class is responsible for talking to a data store and matches the exact same communication purpose Service serves for business logic.

### 4.5 Recognising This Pattern Elsewhere

The same naming instinct applies well beyond Spring itself. Any codebase using a Repository style name for its data layer is almost always borrowing this exact idea of hiding storage details behind a clean boundary.

### 4.2 Extends Component Underneath

Repository is annotated with Component internally and that is why component scanning discovers Repository classes through the same mechanism used for every other stereotype.

### 4.3 Enables Exception Translation

This is the one truly extra piece of behaviour Repository provides beyond plain Component and it wraps the bean so storage specific exceptions get converted automatically.

### 4.4 Talks Directly To Storage

A Repository typically sits at the very bottom of the layered structure and makes the actual calls to a database driver or an ORM tool rather than delegating that work further down.

![Repository signalling a data access role extending Component underneath enabling exception translation and talking directly to storage](../images/spring-boot-microservices-a-to-z-repository/1787204874792-910926762.png)

---

## 5. How It Works

Exception translation works through the same proxy mechanism covered in earlier AOP related topics of this course.

1. A method on a Repository bean throws a low level storage specific exception
2. The proxy Spring wraps around the Repository bean intercepts that exception
3. The proxy translates it into the matching Spring DataAccessException subtype
4. The caller receives this consistent translated exception instead of the original driver specific one

![A driver specific exception being intercepted by a Repository proxy and translated into Spring's own consistent DataAccessException before reaching the caller](../images/spring-boot-microservices-a-to-z-repository/1787204874849-898118412.png)

---

## 6. Architecture & Components

Looking at Repository's actual declaration shows the exact same inheritance pattern already seen with Service.

**java**

```java
@Target(ElementType.TYPE)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@Component
public @interface Repository {
}
```

Component sits inside Repository's own declaration just as it did inside Service. Every Repository bean is discovered through this same inherited marker while the exception translation behaviour is layered on separately through Spring's own infrastructure.

### 6.1 Where Exception Translation Lives

The translation logic itself is not baked into the annotation. It comes from a separate piece of Spring infrastructure called a PersistenceExceptionTranslationPostProcessor that specifically looks for Repository annotated beans and wraps them accordingly.

---

## 7. Setup & Configuration

A hand written Repository needs nothing beyond the annotation itself though most real projects lean on Spring Data JPA repositories instead and that is covered fully in a later dedicated topic.

**java**

```java
@Repository
public class CustomerRepository { public Customer findById(Long id) { return new Customer(id, "Sample Customer"); }
}
```

This bean is discovered and registered exactly like any other stereotype annotated class with exception translation quietly available the moment a real database call is added.

---

## 8. Basic Implementation

A small example shows a Service depending on a Repository matching the layered pattern already established throughout this course.

**java**

```java
@Repository
public class OrderRepository { public boolean exists(String orderId) { return true; }
}
```

**java**

```java
@Service
public class OrderService { private final OrderRepository orderRepository; public OrderService(OrderRepository orderRepository) { this.orderRepository = orderRepository; } public boolean orderExists(String orderId) { return orderRepository.exists(orderId); }
}
```

OrderService never touches a database directly. It simply calls OrderRepository and stays completely unaware of whatever storage technology sits behind that call.

Swap OrderRepository for an entirely different implementation later and OrderService needs no changes at all as long as the same method signatures stay in place.

---

## 9. Advanced Concepts

A couple of deeper details connect Repository to features covered more fully in later topics of this course.

### 9.1 Spring Data JPA Repositories

Rather than writing a Repository class by hand most modern Spring projects define a simple interface extending JpaRepository and Spring Data generates a full working implementation automatically at runtime.

### 9.3 Why This Still Matters Even With Spring Data

Understanding plain Repository first makes Spring Data JPA feel far less like magic later since the generated interfaces are simply automating the exact pattern this topic has been walking through by hand.

![A custom repository interface extending JpaRepository with Spring Data automatically generating the actual implementation at runtime](../images/spring-boot-microservices-a-to-z-repository/1787204874906-579079222.png)

### 9.2 Repository Without Repository

Interfaces generated by Spring Data JPA still get exception translation applied even though a developer never manually wrote the Repository annotation since Spring Data applies this same infrastructure automatically to the beans it creates.

---

## 10. Practical / Real-World Usage

A typical layered application organises its Repository classes around the entities they manage.

- OrderRepository handling all data access related to orders
- CustomerRepository handling all data access related to customers
- Both Repositories being called from their respective Service classes rather than directly from Controllers
- Any database technology change staying contained inside these Repository classes alone

This containment is precisely what makes swapping a database technology a realistic option later rather than a theoretical one that nobody ever attempts in practice.

![An OrderService calling into both an OrderRepository and a CustomerRepository which each talk to the same underlying database](../images/spring-boot-microservices-a-to-z-repository/1787204874959-541745422.png)

---

## 11. Error Handling & Troubleshooting

Problems around Repository classes tend to fall into a small number of recurring patterns.

| Symptom | What It Usually Means |
|---|---|
| Raw driver exception appearing instead of a translated one | The bean was never marked as a Repository or discovered by scanning |
| NoSuchBeanDefinitionException for a Repository | The class sits outside the scanned package or is missing the annotation |
| DataIntegrityViolationException on save | A database constraint such as a unique key was violated |
| Confusing behaviour switching database technology | Some part of the code bypassed the Repository layer and talked to storage directly |

> **Debugging Tip**
> 
> If a raw database specific exception appears instead of a translated DataAccessException check whether that particular bean is truly marked Repository and being managed by the container rather than constructed manually somewhere.

### A Habit Worth Building

- Catch DataAccessException in business logic rather than a specific driver exception type
- Check whether a bean is truly managed by the container before assuming exception translation failed
- Keep raw query logic contained inside the Repository layer rather than letting it leak upward

---

## 12. Testing Performance & Security

### 12.1 Testing

Repository classes are commonly tested against a real or in memory database using integration style tests since the real value of this layer lies in correctly talking to storage rather than in isolated logic.

### 12.2 Performance

Repository itself adds negligible overhead beyond the proxy wrapping needed for exception translation. Any real performance concern usually comes from the underlying queries rather than from the stereotype annotation.

### 12.3 Security

Repository classes are a natural place to enforce data level access rules such as ensuring a query only ever returns records belonging to the currently authenticated user.

### 12.4 Why This Layer Specifically

Enforcing this kind of rule at the Repository layer means every caller automatically benefits from it rather than trusting every Service method to individually remember to apply the same restriction correctly.

---

## 13. Best Practices

- Reserve Repository specifically for classes that talk directly to a data store
- Let a Service depend on a Repository rather than letting a Controller talk to data access code directly
- Prefer Spring Data JPA interfaces over hand written Repository classes when the standard query methods are enough
- Catch DataAccessException rather than a specific driver exception wherever possible
- Keep database specific logic contained entirely within the Repository layer

### Key Takeaway

1. Repository is a stereotype annotation built on Component that marks a class as belonging to the data access layer
2. It uniquely enables automatic translation of storage specific exceptions into Spring's own consistent exception family
3. A typical Repository sits directly above the actual database or ORM technology in a layered application
4. Spring Data JPA interfaces receive this same exception translation automatically even without the annotation written by hand

