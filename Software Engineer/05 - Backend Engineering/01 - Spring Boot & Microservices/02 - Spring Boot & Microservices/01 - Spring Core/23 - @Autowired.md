# @Autowired

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-autowired

*Earlier topics in this course explained constructor injection setter injection and field injection as general ideas without naming the exact annotation that triggers each one. Autowired is that missing piece. This topic explains how a single annotation tells Spring to find a matching bean and hand it to a constructor a setter or a field without a developer ever writing new keyword construction code by hand.*

![A constructor field or setter marked Autowired becoming an injection point where the Spring container searches for and injects a matching bean](../images/spring-boot-microservices-a-to-z-autowired/1787168159105-841000724.png)

---

## 1. What is @Autowired?

Autowired is an annotation that marks a spot in a class where Spring should inject a dependency automatically. That spot can be a constructor parameter a setter method or a field directly.

Once a class carrying this annotation is picked up by the container Spring looks through every registered bean searches for one matching the required type and hands it over without any manual wiring code.

Every earlier example in this course that showed a Service depending on a Repository or a Controller depending on a Service was quietly relying on this exact annotation behind the scenes.

Recognising this single annotation behind so many earlier examples helps tie together everything covered about injection into one concrete mechanism instead of several separate ideas.

> 💡 **Definition**
> 
> Autowired is an annotation that marks a constructor setter or field as an injection point where Spring automatically finds and supplies a matching bean from the container.

---

## 2. Why Do We Need It?

Without automatic wiring every dependency would need to be constructed by hand inside the class that needs it defeating the entire purpose of a container that manages object creation centrally.

### 2.1 What Autowired Makes Possible

- Injecting a dependency without writing any manual construction code
- Letting the container decide which concrete bean satisfies a given type
- Keeping a class focused on its own logic instead of on building its own dependencies
- Making dependencies easy to swap by simply registering a different bean

### 2.2 What Would Be Lost Without It

Without Autowired every class would need to call new directly on every dependency it needs tightly coupling that class to one specific implementation and losing every benefit the container provides.

| Without @Autowired | With @Autowired |
|---|---|
| Dependencies constructed manually with new | Dependencies supplied automatically by the container |
| Class tightly coupled to one concrete implementation | Class depends only on a type the container resolves |
| Swapping an implementation requires editing the class | Swapping an implementation only requires a different bean |

This last point is what makes automatic wiring so valuable in a growing codebase. A test double or an alternate implementation can be swapped in without touching the class that depends on it.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Staffing Agency**
> 
> A hiring manager does not personally search through every resume in the city to fill an open role. They post the requirements and a staffing agency automatically matches a suitable candidate from its pool sending that person straight to the role. Autowired plays the exact role of the staffing agency inside a Spring application. A class simply states the type of dependency it needs and the container automatically searches its pool of registered beans finds one that matches and places it directly into the constructor setter or field that asked for it.

Neither the hiring manager nor the class doing the injecting needs to know exactly which candidate or bean will show up. Both simply trust the matching process to find something suitable.

![A staffing agency automatically matching a candidate from its pool to an open role posting mirroring Autowired automatically matching a registered bean to an injection point](../images/spring-boot-microservices-a-to-z-autowired/1787168159500-231320474.png)

---

## 4. Core Concepts

A handful of rules explain exactly how Autowired behaves once the container encounters it.

### 4.1 Works On Constructor Setter Or Field

Autowired can be placed on a constructor parameter a setter method or a field directly giving a developer flexibility in how injection is expressed.

### 4.2 Resolves By Type First

The container looks for a bean matching the declared type of the injection point before considering anything else such as a bean name.

Only when type based matching alone cannot narrow things down to a single candidate does the container consider anything beyond type such as an explicit qualifier or a bean name.

### 4.3 Required By Default

Unless told otherwise Spring expects to find exactly one matching bean and throws an exception during startup if no match exists.

This strict default is deliberate since a silently missing dependency is far harder to debug later than a loud failure the moment the application tries to start.

### 4.4 Can Be Marked Optional

Setting required to false on Autowired tells Spring it is acceptable for no matching bean to exist leaving the injection point unset instead of failing startup.

### 4.5 No Explicit Annotation Needed On Single Constructors

When a class has exactly one constructor Spring treats it as implicitly Autowired without the annotation being written at all which is why many modern examples skip it entirely.

![Autowired working on a constructor setter or field resolving by type first required by default and able to be marked optional](../images/spring-boot-microservices-a-to-z-autowired/1787168159679-604327376.png)

---

## 5. How It Works

The container follows a short and predictable sequence whenever it encounters an Autowired injection point.

1. Spring container finds an injection point marked Autowired
2. It searches every registered bean for one matching the declared type
3. Exactly one matching bean is found
4. That bean is injected into the constructor setter or field

![Spring container finding an Autowired injection point searching registered beans by type finding exactly one match and injecting that bean](../images/spring-boot-microservices-a-to-z-autowired/1787168159871-395834418.png)

---

## 6. Architecture & Components

Looking at how Autowired is declared shows it stands apart from the stereotype annotations covered earlier since it targets an injection point rather than a whole class.

**java**

```java
@Target({ElementType.CONSTRUCTOR, ElementType.METHOD, ElementType.FIELD})
@Retention(RetentionPolicy.RUNTIME)
public @interface Autowired { boolean required() default true;
}
```

The required attribute is the only configurable part of this annotation and it controls exactly the optional behaviour described earlier in this topic.

| Placement | Typical Use |
|---|---|
| Constructor | Preferred for required dependencies and easy testing |
| Setter | Useful for optional dependencies set after construction |
| Field | Convenient but harder to test in isolation |

---

## 7. Setup & Configuration

The most common way to use Autowired today is directly on a constructor without needing the annotation written explicitly at all when a class has exactly one constructor.

**java**

```java
@Service
public class OrderService { private final OrderRepository orderRepository; @Autowired public OrderService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }
}
```

Spring finds the OrderRepository bean matching this parameter type and passes it into the constructor the moment OrderService is created.

Because orderRepository is declared final the compiler itself guarantees it can never be reassigned after construction adding an extra layer of safety on top of what the container already provides.

---

## 8. Basic Implementation

A slightly larger example shows Autowired supplying two dependencies through one constructor.

**java**

```java
@Service
public class OrderService { private final OrderRepository orderRepository; private final PaymentGateway paymentGateway; @Autowired public OrderService(OrderRepository orderRepository, PaymentGateway paymentGateway) { this.orderRepository = orderRepository; this.paymentGateway = paymentGateway; }
}
```

Both parameters are resolved independently against the container's registered beans and both are supplied together the moment this constructor runs.

If either OrderRepository or PaymentGateway has no matching bean registered the whole application fails to start with a clear error naming the missing type.

---

## 9. Advanced Concepts

Two situations reveal behaviour that goes beyond the simple single match case covered so far.

### 9.1 Multiple Matching Beans

When more than one bean matches the same type Spring cannot decide which one to inject and throws a NoUniqueBeanDefinitionException unless the ambiguity is resolved with Qualifier or Primary covered in their own dedicated topics next.

This situation comes up often once an application defines more than one implementation of the same interface for different purposes such as two separate payment gateway beans.

### 9.2 Optional Dependencies

Setting required to false lets an injection point stay unset when no matching bean exists which is useful for a dependency that stays optional across different environments.

![Two beans matching the same type causing a NoUniqueBeanDefinitionException resolved with Qualifier or Primary compared to an optional Autowired injection point that stays unset when no bean matches](../images/spring-boot-microservices-a-to-z-autowired/1787168159964-652366084.png)

---

## 10. Practical / Real-World Usage

Real applications lean on Autowired constantly to wire together every layer covered throughout this course.

- An OrderService constructor injecting both an OrderRepository and a PaymentGateway
- A Controller injecting the Service it delegates work to
- A Repository injecting a DataSource bean produced by a Configuration class
- Every dependency resolved automatically without a single manual construction call

This pattern repeats at every layer of a typical Spring application letting each class stay focused purely on its own responsibility while the container handles every connection between them.

![An OrderService constructor marked Autowired injecting an OrderRepository bean connected to the database layer and a PaymentGateway bean connected to an external payment API](../images/spring-boot-microservices-a-to-z-autowired/1787168160061-820218572.png)

---

## 11. Error Handling & Troubleshooting

Autowired related problems usually trace back to a missing bean or an unresolved ambiguity between several matching beans.

Reading the exact exception message carefully almost always points straight at the missing or duplicated type rather than requiring a long guessing process.

| Symptom | What It Usually Means |
|---|---|
| NoSuchBeanDefinitionException | No bean exists matching the required injection point type |
| NoUniqueBeanDefinitionException | More than one bean matches the same type without a way to choose |
| Field stays null despite Autowired | The class was constructed manually and bypassed the container entirely |
| Circular dependency error at startup | Two beans depend on each other through constructor injection |

> **Debugging Tip**
> 
> A field staying null even though it carries Autowired almost always means the enclosing object was created with new somewhere instead of being requested from the Spring container.

---

## 12. Testing Performance & Security

### 12.1 Testing

Constructor based Autowired makes unit testing simple since a test can construct the class directly passing in mock dependencies without needing the Spring container at all.

Field based Autowired makes the same kind of test harder since there is no constructor to call directly forcing a test to either use reflection or start a partial Spring context instead.

### 12.2 Performance

Resolving an Autowired dependency happens once during bean creation so the cost is paid entirely at startup with no ongoing overhead while the application handles requests.

This one time cost stands in sharp contrast to manually constructing a fresh dependency on every method call which would repeat that cost throughout the life of the application.

### 12.3 Security

Autowired itself carries no security behaviour but the beans it injects such as a security filter or an authentication provider are exactly the kind of components wired together this way.

Reviewing which beans get injected where is still a useful security practice since a wrongly wired dependency can quietly expose data or bypass a check that was assumed to be in place.

---

## 13. Best Practices

- Prefer constructor injection over field injection for easier testing
- Keep the number of Autowired dependencies on one class small and focused
- Use required false only for a dependency that is truly optional
- Resolve ambiguity explicitly with Qualifier or Primary rather than relying on luck
- Avoid circular dependencies by rethinking the responsibilities of the classes involved

Following these practices keeps a class dependent only on the abstractions it truly needs while leaving every construction detail to the container as intended.

### Key Takeaway

1. Autowired marks a constructor setter or field as a point where Spring should inject a dependency
2. The container resolves the match by type and expects exactly one matching bean by default
3. Setting required to false allows an injection point to remain unset when no bean matches
4. Multiple matching beans require Qualifier or Primary to resolve the resulting ambiguity

