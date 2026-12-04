# @Primary

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-primary

*The previous topic introduced Qualifier as the explicit way to name exactly which bean an injection point should receive. That approach works well but writing a Qualifier at every single injection point becomes repetitive once one implementation is clearly the common case. Primary solves this by marking one bean as the default choice so most of the application never needs to mention Qualifier at all.*

![Two beans of the same type with one marked Primary becoming the default candidate whenever no Qualifier is given at the injection point](../images/spring-boot-microservices-a-to-z-primary/1787168361645-680908.png)

---

## 1. What is @Primary?

Primary is an annotation placed on a bean that marks it as the default choice whenever multiple beans of the same type exist and no Qualifier is given at the injection point.

Instead of every single class needing to name the exact bean it wants only the classes that need something other than the default have to say so explicitly through Qualifier.

A payment gateway setup with one dominant provider and a rarely used alternative is a natural place to reach for Primary.

Marking the dominant provider Primary means only the small handful of classes that truly need the alternative gateway ever have to mention Qualifier at all.

> 💡 **Definition**
> 
> Primary is an annotation that marks one bean among several matching the same type as the default candidate the container injects whenever no Qualifier names a different bean explicitly.

---

## 2. Why Do We Need It?

Naming a Qualifier everywhere works but adds repetitive noise across a codebase once one implementation clearly serves most use cases while only a handful of classes need something different.

A codebase with dozens of classes depending on the same ambiguous type would otherwise repeat the exact same Qualifier string over and over purely out of necessity.

### 2.1 What Primary Makes Possible

- Letting most classes depend on a type without naming a specific bean at all
- Reserving Qualifier only for the classes that truly need a different implementation
- Reducing repetitive annotations spread across a large codebase
- Making the dominant implementation obvious by marking it directly

### 2.2 What Would Be Lost Without It

Without Primary every single injection point touching an ambiguous type would need an explicit Qualifier even when the vast majority of them want the exact same common implementation.

| Without @Primary | With @Primary |
|---|---|
| Every injection point needs an explicit Qualifier | Only the exceptions need an explicit Qualifier |
| No clear signal for which bean is the common default | The dominant bean is marked directly and visibly |
| Codebase grows noisier as ambiguous types multiply | Codebase stays clean for the common injection case |

This cleanliness compounds as an application grows since every new class depending on the common type simply works without needing to learn about the ambiguity at all.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: The Default On Call Engineer**
> 
> A support team does not name a specific engineer on every single ticket that comes in. Most tickets simply go to whoever is currently the default on call engineer. Only a ticket that truly needs a particular specialist gets routed to that person by name instead. Primary plays exactly this default on call role inside a Spring application. Most classes asking for a dependency never bother naming a specific bean. They simply receive the bean marked Primary automatically. Only the rare class that truly needs a different implementation reaches for Qualifier to name that specialist bean explicitly.

Nobody has to remind every ticket submitter who the default engineer is and nobody has to write Qualifier on every ordinary injection point either. Both systems quietly handle the common case.

![An unassigned support ticket going to the default on call engineer unless a specific engineer was named mirroring an injection point receiving the Primary bean unless a Qualifier names a different one](../images/spring-boot-microservices-a-to-z-primary/1787168362020-95525823.png)

---

## 4. Core Concepts

A handful of rules explain exactly how Primary behaves once the container encounters an ambiguous type.

### 4.1 Placed On A Class Or A Bean Method

Primary can sit directly on a stereotype annotated class or on a Bean method inside a Configuration class depending on how that particular bean is defined.

### 4.2 Marks The Default Candidate Among Matches

Among every bean sharing the same type the one carrying Primary becomes the automatic choice for any injection point that does not specify otherwise.

This selection happens automatically during startup so there is no runtime cost involved in deciding which bean counts as the default at the moment an injection point needs it.

### 4.3 Overridden By An Explicit Qualifier

A Qualifier at a specific injection point always wins over Primary letting a class opt out of the default whenever it truly needs a different implementation.

### 4.4 Only One Primary Allowed Per Type

Marking two beans of the same type Primary creates a fresh ambiguity of its own and causes the application to fail at startup.

### 4.5 Primary Does Not Remove The Other Bean

A bean that is not marked Primary still exists fully in the container and remains reachable through an explicit Qualifier exactly as before.

![Primary placed on a class or a Bean method marking the default candidate among matches overridden by an explicit Qualifier with only one Primary allowed per type](../images/spring-boot-microservices-a-to-z-primary/1787168362114-715035163.png)

---

## 5. How It Works

The container follows a short and predictable sequence once it reaches an injection point with multiple matching beans.

1. Spring container finds multiple beans matching the same type
2. It checks whether a Qualifier is present at the injection point
3. No Qualifier is found for this particular injection point
4. The container falls back to the bean marked Primary

![Spring container finding multiple beans matching the same type checking for a Qualifier finding none and falling back to the bean marked Primary](../images/spring-boot-microservices-a-to-z-primary/1787168362203-972956578.png)

---

## 6. Architecture & Components

Looking at how Primary is declared shows it is a simple marker annotation without any attributes of its own.

**java**

```java
@Target({ElementType.TYPE, ElementType.METHOD})
@Retention(RetentionPolicy.RUNTIME)
public @interface Primary {
}
```

Unlike Qualifier there is no value to configure here. A bean either carries Primary or it does not and the container simply looks for that marker when resolving an ambiguous injection point.

| Annotation | Configurable Value |
|---|---|
| Primary | None marks a bean as the default only |
| Qualifier | A string naming the exact bean identifier |

---

## 7. Setup & Configuration

A minimal Primary usage sits directly above the dominant implementation among two competing beans.

**java**

```java
@Primary
@Service("stripeGateway")
public class StripeGateway implements PaymentGateway {
} @Service("paypalGateway")
public class PaypalGateway implements PaymentGateway {
}
```

Any class that simply asks for a PaymentGateway without a Qualifier now automatically receives StripeGateway since it is the one marked Primary.

Notice that PaypalGateway never needed to change at all. Its own declaration stays exactly the same whether or not another bean nearby carries Primary.

---

## 8. Basic Implementation

A slightly larger example shows Primary and Qualifier working together across two different classes.

**java**

```java
@Service
public class CheckoutService { private final PaymentGateway paymentGateway; public CheckoutService(PaymentGateway paymentGateway) { this.paymentGateway = paymentGateway; }
} @Service
public class RefundService { private final PaymentGateway paymentGateway; public RefundService(@Qualifier("paypalGateway") PaymentGateway paymentGateway) { this.paymentGateway = paymentGateway; }
}
```

CheckoutService receives StripeGateway automatically through Primary while RefundService explicitly overrides that default with PaypalGateway through Qualifier.

Neither class needed to know about the other bean at all. CheckoutService simply trusts the container to supply a sensible default while RefundService states its exact requirement.

---

## 9. Advanced Concepts

Two situations reveal behaviour that goes beyond the simple default case covered so far.

### 9.1 Primary On A Bean Method

Inside a Configuration class Primary can be placed directly above a Bean method exactly the same way it sits above a stereotype annotated class.

This works identically whether the underlying bean was registered through a stereotype annotation or through a factory method giving a developer the same flexibility in both styles.

![Primary winning whenever no Qualifier is present with Qualifier always winning over Primary at a specific injection point and two beans marked Primary causing a startup failure](../images/spring-boot-microservices-a-to-z-primary/1787168362299-890799363.png)

### 9.2 Conflicting Primary Beans

If two beans of the same type both carry Primary the container has two equally valid defaults and fails at startup exactly like the original ambiguity Primary was meant to resolve.

Spring treats this exactly like the original problem Primary was meant to solve since two equally valid defaults leave the container with no way to break the tie.

---

## 10. Practical / Real-World Usage

Real applications reach for Primary the moment one implementation clearly serves the majority of use cases.

- A stripeGateway bean marked Primary serving most of the checkout flow
- A paypalGateway bean reached only through an explicit Qualifier in RefundService
- A default DataSource marked Primary alongside a secondary read replica DataSource
- New classes automatically receiving the sensible default without extra annotations

This pattern scales cleanly since adding a brand new class that depends on PaymentGateway never requires touching PaymentConfig or thinking about which bean to name.

![A stripeGateway bean marked Primary automatically injected into CheckoutService and a paypalGateway bean reached only through an explicit Qualifier inside RefundService](../images/spring-boot-microservices-a-to-z-primary/1787168362389-532261799.png)

---

## 11. Error Handling & Troubleshooting

Primary related problems usually trace back to a missing default or two beans competing for the same role.

| Symptom | What It Usually Means |
|---|---|
| NoUniqueBeanDefinitionException despite one Primary bean | A second bean was also accidentally marked Primary |
| Wrong implementation injected unexpectedly | A stray Primary sits on the wrong bean somewhere in the codebase |
| Primary appears to have no effect | A Qualifier at the injection point is silently overriding it |
| New team members confused about the default bean | The Primary marking is not documented or easy to find |

> **Debugging Tip**
> 
> When the wrong bean gets injected unexpectedly search the codebase for every use of Primary on that type since a stray marking on the wrong class is the most common cause.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can override which bean is Primary by registering a differently configured test context letting a mock implementation become the default only within that test.

This flexibility is especially useful when a slower real implementation needs to be replaced with a faster in memory version purely for the duration of a test suite.

### 12.2 Performance

Resolving Primary happens once during bean creation exactly like Qualifier resolution so it adds no measurable overhead once the application has started.

This matches the same one time resolution cost already seen with plain Autowired and Qualifier since all three ultimately resolve during the same bean creation phase at startup.

### 12.3 Security

Primary is worth reviewing carefully for security sensitive types since an accidental default can quietly route sensitive data through the wrong implementation without any error being raised.

A quick search across the codebase for every occurrence of Primary is often enough to confirm that sensitive types resolve to the implementation a security review expects.

---

## 13. Best Practices

- Mark Primary only on the implementation that truly represents the common case
- Keep the number of Primary beans small and easy to track across a codebase
- Document why a particular bean was chosen as the default
- Prefer Qualifier over Primary when no implementation is clearly dominant
- Review Primary usage carefully for any type touching sensitive data

Following these practices keeps the meaning of Primary obvious to anyone reading the codebase for the first time rather than becoming a hidden source of confusion later.

### Key Takeaway

1. Primary marks one bean as the default choice among several matching the same type
2. It applies only when no Qualifier is given at the injection point
3. An explicit Qualifier always overrides Primary at that specific injection point
4. Only one bean per type should ever carry Primary to avoid a fresh ambiguity

