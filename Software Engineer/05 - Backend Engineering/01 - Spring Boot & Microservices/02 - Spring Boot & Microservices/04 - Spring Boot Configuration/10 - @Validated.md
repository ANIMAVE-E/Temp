# @Validated

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-validated

*Configuration validation in the previous topic leaned on constraint annotations like Min and NotNull without ever naming the annotation that switches validation on. That annotation is Validated and it does more than just trigger the check covered earlier.*

![Validated placed on a configuration class and a service method both triggering validation](../images/spring-boot-microservices-a-to-z-validated/1787205872224-336995311.png)

---

## 1. What is @Validated?

Validated is Spring's own validation trigger annotation. Placed on a ConfigurationProperties class it activates the constraint checking. Placed on a Service or Controller class it switches on validation for individual method parameters as well.

Validated is a Spring specific annotation rather than a standard Jakarta Bean Validation one. It builds on top of the same underlying validation engine while adding capability the standard annotations do not offer on their own.

Without spring-boot-starter-validation on the classpath none of this activates at all since the underlying Bean Validation implementation simply is not present to do the actual checking.

> 💡 **Definition**
> 
> Validated is Spring's annotation that triggers Bean Validation checking. On a configuration class it activates constraint checking after binding. On a Service or Controller class it enables per method parameter validation and adds support for validation groups that the standard Valid annotation does not provide.

---

## 2. Why Do We Need @Validated?

Constraint annotations like Min and NotNull only describe rules. Something still has to run those rules against a real value and Validated is that trigger.

### 2.1 Two Separate Jobs In One Annotation

- On a configuration class it activates the binding time validation covered in the previous topic
- On a Service or Controller class it wraps every public method with argument validation
- Both jobs share the same underlying constraint annotations and the same failure behaviour

### 2.2 Why Not Just Use @Valid Everywhere

Valid is the standard Jakarta Bean Validation annotation and it works for simple cases. Validated adds validation groups on top of that same mechanism which lets different rule subsets apply in different situations for the exact same class.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Airport Security Checkpoint**
> 
> A traveller without any checkpoint could carry anything onto a plane unchecked. A security checkpoint stops every traveller and inspects their bags against a fixed set of rules before anyone boards. Validated is that checkpoint. It sits in front of a configuration class or a service method and inspects every incoming value against its constraint annotations before letting anything through. A traveller who clears the check boards normally. One who fails gets flagged immediately rather than causing trouble somewhere mid flight.

![A traveller passing through a security checkpoint either getting cleared or flagged mirroring Validated inspecting values before letting them through](../images/spring-boot-microservices-a-to-z-validated/1787205872560-834626648.png)

---

## 4. Core Concepts

### 4.1 @Valid Versus @Validated

Valid is the standard annotation with no group support. Validated is Spring's own annotation that adds validation groups and works at both the class level and the method parameter level.

| @Valid | @Validated |
|---|---|
| Standard Jakarta Bean Validation annotation | Spring specific annotation |
| No validation group support | Supports validation groups |
| Typically used on a single parameter or field | Used on classes for method level validation and on nested fields |
| Works anywhere Bean Validation is present | Requires Spring validation infrastructure to be active |

### 4.2 Class Level Versus Method Level

On a ConfigurationProperties class Validated triggers validation once right after binding. On a Service or Controller class it triggers validation on every call to every public method carrying constraint annotated parameters.

![Valid shown with no group support compared to Validated adding groups and working at both class and method level](../images/spring-boot-microservices-a-to-z-validated/1787205872619-941500956.png)

---

## 5. How It Works

Method level validation relies on a proxy sitting in front of the real bean rather than any special logic inside the bean itself.

1. A method carrying constraint annotated parameters gets called through the proxy
2. The proxy checks every annotated argument against its constraints before the real method runs
3. A passing check lets the call through to the real method exactly as written
4. A failing check throws a ConstraintViolationException and the real method never runs at all

![A method call passing through a validation proxy which checks arguments and either lets the method run or throws an exception](../images/spring-boot-microservices-a-to-z-validated/1787205872677-271592185.png)

---

## 6. Architecture & Components

MethodValidationPostProcessor is the bean post processor responsible for wrapping any Validated annotated bean in the proxy described above.

### 6.1 Where This Proxy Comes From

Spring Boot auto configuration registers MethodValidationPostProcessor automatically the moment spring-boot-starter-validation is present on the classpath which means this wiring needs no manual setup in a typical project.

![MethodValidationPostProcessor as a bean post processor wrapping a bean in a proxy that applies validation per call](../images/spring-boot-microservices-a-to-z-validated/1787205872734-446366403.png)

---

## 7. Setup & Configuration

Method level validation needs one dependency and one annotation on the target class.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

Adding Validated to a Service class switches on parameter validation for every method carrying its own constraint annotations.

**java**

```java
@Validated
@Service
public class OrderService { public void placeOrder(@NotBlank String sku, @Positive int quantity) { // real method body never runs if either argument fails its constraint }
}
```

Calling placeOrder with a blank sku or a zero quantity throws a ConstraintViolationException before a single line inside the method body ever executes.

---

## 9. Advanced Concepts

### 9.1 Validation Groups

A single class can carry constraints that only apply under certain conditions by tagging them with a group interface and passing that same interface to Validated at the point of use.

**java**

```java
public interface OnCreate {} public class UserForm { @Null(groups = OnCreate.class) private Long id;
} // Only constraints tagged with OnCreate run here
public void createUser(@Validated(OnCreate.class) UserForm form) { }
```

### 9.2 Nested Object Validation

A nested field inside an already validated object needs its own Valid annotation before its constraints get checked too since validation does not cascade into nested objects automatically.

---

## 10. Practical / Real-World Usage

![OrderService annotated with Validated enforcing a positive quantity rule and rejecting a bad order early](../images/spring-boot-microservices-a-to-z-validated/1787205872790-137117038.png)

- ConfigurationProperties classes use Validated to catch bad startup configuration
- Service classes use Validated to reject invalid arguments before business logic runs
- Controller classes use Validated combined with request parameter constraints
- Validation groups let one form class serve both a create flow and an update flow with different rules

---

## 11. Error Handling & Troubleshooting

| Error | What It Usually Means |
|---|---|
| ConstraintViolationException | A method parameter failed validation outside a web request context |
| MethodArgumentNotValidException | A request body failed validation inside a Controller |
| Validation silently not running | spring-boot-starter-validation is missing or Validated was left off the class |
| Nested field constraint ignored | The nested field is missing its own Valid annotation |

> **Debugging Tip**
> 
> If a constraint annotation seems to do nothing check two things first. Confirm spring-boot-starter-validation is on the classpath and confirm Validated sits on the class itself rather than only on an individual method.

---

## 12. Testing Performance & Security

### 12.1 Testing

A ConstraintViolationException thrown from a plain unit test confirms the proxy and constraints are wired correctly without needing a full ApplicationContext for that check alone.

### 12.2 Performance

Constraint checking runs in microseconds per call which stays negligible next to typical business logic or database work happening in the same method.

### 12.3 Security

Validated is not a security mechanism by itself but rejecting malformed input early does remove an entire category of bugs that a malicious or careless caller could otherwise trigger deeper in the system.

---

## 13. Best Practices

- Put Validated on every Service or Controller class whose methods carry constraint annotated parameters
- Reach for validation groups only when a class needs different rules in different situations
- Remember nested objects need their own Valid annotation since validation never cascades automatically
- Keep spring-boot-starter-validation as a standard dependency across services that bind external configuration

### Key Takeaway

1. Validated triggers the constraint checking that Min NotNull and similar annotations only describe
2. It works on ConfigurationProperties classes and on Service or Controller method parameters
3. It extends the standard Valid annotation with validation group support
4. A MethodValidationPostProcessor backed proxy is what applies method level validation

