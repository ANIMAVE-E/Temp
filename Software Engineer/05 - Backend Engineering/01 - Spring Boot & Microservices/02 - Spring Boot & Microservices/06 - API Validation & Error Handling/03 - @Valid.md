# @Valid

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-valid

*@Valid is the annotation that switches on Bean Validation for a specific method parameter. It tells Spring MVC to run every constraint on that object before the controller method body executes.*

![Valid placed before a parameter triggering the validation engine](../images/spring-boot-microservices-a-to-z-valid/1787222405959-943116812.png)

---

## 1. What is @Valid?

@Valid is a standard Jakarta Validation annotation placed directly before a method parameter. It instructs the framework to validate that parameter's constraints before the method runs.

Without @Valid an object annotated with constraints like @NotBlank or @Size is never checked. The constraint annotations alone declare rules and @Valid is what triggers their enforcement.

In Spring MVC @Valid is most commonly paired with @RequestBody. It also works with @ModelAttribute parameters and cascades into nested objects when those nested fields are themselves annotated with @Valid.

> 💡 **Definition**
> 
> @Valid is the annotation that triggers Bean Validation on a specific method parameter or nested field enforcing whatever constraints are declared on it.

---

## 2. Why @Valid Matters

It is easy to add constraint annotations to a DTO and assume they are automatically enforced. Forgetting @Valid means those constraints silently do nothing.

### What understanding @Valid gives you

- Confidence that constraint annotations are being enforced
- Awareness of exactly where validation triggers in the request flow
- The ability to cascade validation into nested objects correctly
- A clear mental model of why a request fails with a 400 response
- Precision about which parameters are validated and which are not

---

## 3. Analogy: The Quality Control Stamp

Think of @Valid like a quality control stamp on a shipment. A product might meet certain standards. Until it is checked and stamped though nothing stops a defective item from shipping.

> 💡 **Analogy**
> 
> The constraint annotations are the standards. @Valid is the actual stamp that forces the check to happen before anything moves forward.

![Valid annotation analogy as a quality control stamp checked before shipment](../images/spring-boot-microservices-a-to-z-valid/1787222406606-386562363.png)

---

## 4. Core Concepts

A few placement rules determine exactly how @Valid behaves.

- Works directly on a RequestBody parameter to validate incoming JSON
- Works on a ModelAttribute parameter to validate bound form fields
- Cascades into nested objects but only if the nested field also has Valid
- Placed before the parameter type right alongside RequestBody or ModelAttribute

![Valid works with RequestBody ModelAttribute and cascades into nested objects](../images/spring-boot-microservices-a-to-z-valid/1787222407256-66406430.png)

---

## 5. How It Works

When a request arrives at a handler method with a @Valid annotated parameter Spring MVC binds the incoming data onto that parameter. It then immediately triggers Bean Validation against it.

If any constraint fails Spring throws a MethodArgumentNotValidException before the controller method body ever runs. A global exception handler typically converts this into a clean 400 response.

![Request arrives Valid triggers validator exception thrown if invalid](../images/spring-boot-microservices-a-to-z-valid/1787222407922-158041401.png)

---

## 6. Architecture & Components

@Valid participates in Spring MVC's argument resolution process. This is where request data is bound to controller method parameters before the method executes.

- HandlerMethodArgumentResolver binds and validates annotated parameters
- Validator is the underlying engine that runs each constraint check
- MethodArgumentNotValidException is thrown when validation fails
- BindingResult is an alternative way to inspect errors without an exception

---

## 7. Setup & Configuration

No special configuration beyond the validation starter is needed for @Valid to work.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

The standard pattern is Valid paired with RequestBody on a controller method.

**java**

```java
public class CreateUserRequestDTO { @NotBlank private String name; @Email private String email;
} @PostMapping("/users")
public ResponseEntity<Void> createUser(@Valid @RequestBody CreateUserRequestDTO request) { userService.create(request); return ResponseEntity.ok().build();
}
```

---

## 9. Advanced Concepts

@Validated is a Spring specific alternative that supports validation groups. It allows different rules to apply for different operations which @Valid alone cannot express.

Adding a BindingResult parameter right after a @Valid parameter changes the behavior entirely. Validation errors are captured into BindingResult instead of throwing an exception letting the controller method handle them manually.

![Valid compared with Validated which adds group support](../images/spring-boot-microservices-a-to-z-valid/1787222408546-956105805.png)

---

## 10. Practical / Real-World Usage

A common real world case is an order request containing a nested address object. Marking the address field itself with @Valid ensures its fields are checked too and not just the top level order fields.

![OrderRequestDTO with Valid on the address field cascading into address fields](../images/spring-boot-microservices-a-to-z-valid/1787222409172-891927030.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Constraints never enforced | Valid annotation missing on the parameter | Add Valid immediately before the RequestBody or ModelAttribute parameter |
| Nested object not validated | Nested field itself missing Valid | Annotate the nested field with Valid in the parent DTO |
| No exception thrown on invalid input | BindingResult parameter present, capturing errors silently | Check BindingResult explicitly if it is declared in the method |
| Valid has no effect on a path variable | Valid does not validate simple parameters the same way | Use Validated at the class level for path variable validation |

> **Note**
> 
> Adding a BindingResult parameter right after the Valid parameter suppresses the automatic exception. Remember to check it explicitly if you use this pattern.

---

## 12. Testing, Performance & Security

### Testing

Test both valid and invalid payloads against every Valid annotated endpoint. Confirm the expected 400 response and error details for invalid cases.

### Performance

Validation triggered by Valid adds negligible overhead per request. It is well worth the cost of catching invalid data early.

### Security

Never forget Valid on a parameter that needs validation. An unvalidated request body is an unvalidated point of entry for malformed or malicious input.

---

## 13. Best Practices

- Always pair Valid with RequestBody or ModelAttribute where validation matters
- Cascade Valid into every nested object that needs its own validation
- Pair Valid with a global exception handler for clean error responses
- Use Validated instead when validation groups are needed
- Double check that Valid is present on every request accepting endpoint

### Key Takeaway

1. Valid is what triggers Bean Validation and not the constraints alone
2. It works on RequestBody and ModelAttribute parameters
3. It cascades into nested fields only when those fields are also annotated
4. Forgetting Valid means constraint annotations silently do nothing

