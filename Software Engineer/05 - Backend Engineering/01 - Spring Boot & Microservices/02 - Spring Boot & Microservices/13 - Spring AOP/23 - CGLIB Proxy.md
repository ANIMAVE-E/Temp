# CGLIB Proxy

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-cglib-proxy

*A CGLIB proxy is a runtime generated subclass of the target class itself letting Spring advise a bean even when it implements no interface at all.*

![A concrete target class extended by a CGLIB generated subclass requiring no interface at all](../images/spring-boot-microservices-a-to-z-cglib-proxy/1788011353719-305380138.png)

---

## 1. What is a CGLIB Proxy?

CGLIB stands for Code Generation Library and it generates a subclass of the target class at runtime rather than implementing an interface.

This subclass overrides every advisable public method to insert advice logic before delegating to the original implementation.

Unlike JDK dynamic proxies this strategy requires no interface at all since it works directly against the concrete class.

CGLIB ships bundled directly with Spring since Spring 3.2 so no separate dependency is needed to use it.

> 💡 **Definition**
> 
> A CGLIB proxy is a runtime generated subclass of the target concrete class overriding its methods to insert advice without requiring any interface at all.

---

## 2. Why CGLIB Proxy Matters

Not every bean implements an interface and CGLIB is exactly what makes those beans advisable too.

Spring Boot also defaults to CGLIB proxying across the board since version 2 which makes understanding its behavior essential even for interface implementing beans.

### What CGLIB Proxy Provides

- Proxying support for beans that implement no interface at all
- A bundled dependency requiring no separate library addition
- Consistent proxying behavior when Spring Boot's default configuration is used
- A well established mature mechanism for generating runtime subclasses

---

## 3. Analogy: An Understudy That Subclasses The Actor Directly

Think of a CGLIB proxy like an understudy who learns to directly step into an actor's exact role by studying and extending their specific performance rather than following a separate generic script.

> 💡 **Analogy**
> 
> An understudy without a shared script to follow instead studies the original actor's specific performance directly and extends it. There is no abstract role to reference. A CGLIB proxy works the exact same way subclassing the concrete target directly instead of relying on a shared interface.

![An understudy subclassing an original actor's performance directly without needing a separate script](../images/spring-boot-microservices-a-to-z-cglib-proxy/1788011354348-154560456.png)

---

## 4. Core Concepts

A few defining properties describe how CGLIB proxying works.

### 4.1 Runtime Subclass Generation

CGLIB dynamically generates a subclass of the target class at runtime rather than requiring any interface implementation.

### 4.2 Bundled With Spring

CGLIB ships directly inside Spring's own dependencies so no extra library needs to be added to a project.

### 4.3 No Interface Requirement

This strategy works against the concrete class directly which is exactly why it can advise beans that implement no interface at all.

![CGLIB proxy pieces including runtime subclass generation being bundled with Spring and requiring no interface](../images/spring-boot-microservices-a-to-z-cglib-proxy/1788011354963-820758788.png)

---

## 5. How It Works

CGLIB overrides methods on a generated subclass rather than implementing an interface.

1. Spring determines CGLIB should be used either because no interface exists or proxyTargetClass is set
2. CGLIB generates a subclass of the target concrete class at runtime
3. Every advisable public method is overridden on that generated subclass
4. A caller invokes a method reaching the overridden version first
5. The overridden method runs matched advice and calls the superclass implementation for the real logic

![CGLIB generating a subclass overriding methods and running advice before calling the real superclass implementation](../images/spring-boot-microservices-a-to-z-cglib-proxy/1788011355592-289857119.png)

---

## 6. Architecture & Components

This strategy relies on generating and loading a new class at runtime.

- The concrete target class CGLIB subclasses directly
- The dynamically generated subclass overriding advisable methods
- Spring's advice logic woven into each overridden method
- proxyTargetClass controlling whether CGLIB is forced even for interface implementing beans

| Aspect | CGLIB Proxy |
|---|---|
| Requires an interface | No |
| Extra dependency | None. Bundled directly with Spring |
| Proxy type | A generated subclass of the concrete target class |
| Cannot proxy | Final classes and final methods |

---

## 7. Setup & Configuration

No extra dependency is needed since CGLIB ships bundled with Spring itself.

**java**

```java
@Configuration
@EnableAspectJAutoProxy(proxyTargetClass = true)
public class AopConfig {
}
```

Setting proxyTargetClass to true forces CGLIB even for beans that implement an interface which Spring Boot itself already does by default.

---

## 8. Basic Implementation

A concrete class with no interface still receives full advice through a generated CGLIB subclass.

**java**

```java
@Service
public class PaymentService { public Receipt chargeCard(CardDetails details) { // real payment logic return new Receipt(); }
}
```

PaymentService implements no interface here yet Spring can still advise it automatically through a generated CGLIB subclass.

---

## 9. Advanced Concepts

Subclassing brings its own genuine limitations worth understanding.

### 9.1 The Final Class And Method Limitation

A final class cannot be subclassed at all and a final method cannot be overridden which means CGLIB simply cannot advise either one.

### 9.2 Spring Boot's Default To CGLIB

Since Spring Boot 2 the framework defaults proxyTargetClass to true meaning CGLIB is used for most beans by default even ones implementing an interface.

![A final class and a final method both unable to be subclassed or overridden preventing any CGLIB advice from applying](../images/spring-boot-microservices-a-to-z-cglib-proxy/1788011356262-503774178.png)

---

## 10. Practical / Real-World Usage

A concrete payment service without any interface shows CGLIB stepping in automatically.

- PaymentService is written as a plain concrete class with no interface at all
- CGLIB generates a subclass of PaymentService at application startup
- A controller injecting PaymentService receives that generated subclass
- Advice applies transparently despite there being no interface anywhere in the picture

![A concrete PaymentService class with no interface receiving advice through a generated CGLIB subclass injected into a controller](../images/spring-boot-microservices-a-to-z-cglib-proxy/1788011356897-827521217.png)

---

## 11. Error Handling & Troubleshooting

Most CGLIB problems come from final classes methods or a missing accessible constructor.

| Problem | Likely Cause | Fix |
|---|---|---|
| A final class receives no advice at all | CGLIB cannot subclass a final class under any circumstances | Remove the final modifier from any class that needs advice |
| A final method never gets advised | CGLIB cannot override a final method | Remove the final modifier from any method that needs advice |
| Proxy creation fails with a constructor related error | The target class lacks an accessible no argument constructor in older CGLIB setups | Provide an accessible constructor or rely on the newer Objenesis based instantiation |
| Unexpected CGLIB proxying appears for an interface implementing bean | Spring Boot's default proxyTargetClass true setting is applying | Set proxyTargetClass explicitly to false if JDK dynamic proxies are preferred |

> **Note**
> 
> Never mark a class or method final if it needs to be advised through CGLIB. This is one of the most common silent AOP failures.

---

## 12. Testing Performance & Security

### Testing

Test that a concrete class without an interface still receives its expected advice by loading the real Spring application context.

### Performance

CGLIB proxy creation involves slightly more work at startup than JDK dynamic proxies but the difference is negligible for typical applications.

### Security

A security sensitive class accidentally marked final would silently lose all AOP based protection which makes this a genuine security review item.

---

## 13. Best Practices

- Avoid marking a class or its methods final if AOP advice needs to apply
- Understand that Spring Boot defaults to CGLIB proxying across the board
- Set proxyTargetClass explicitly rather than relying silently on framework defaults
- Test advice coverage on any concrete class lacking an interface
- Review classes for the final modifier specifically when advice unexpectedly fails to apply

### Key Takeaway

1. A CGLIB proxy is a generated runtime subclass of the target concrete class
2. It requires no interface and ships bundled directly with Spring
3. It cannot advise final classes or final methods under any circumstances
4. Spring Boot defaults to CGLIB proxying for most beans since version 2

