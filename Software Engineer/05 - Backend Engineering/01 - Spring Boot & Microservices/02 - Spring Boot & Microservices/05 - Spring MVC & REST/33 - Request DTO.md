# Request DTO

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-request-dto

*A Request DTO is the object shape a Spring Boot controller expects to receive from a client. It carries incoming data and the validation rules that data must satisfy.*

![Request DTO receiving client input being validated and mapped to entity](../images/spring-boot-microservices-a-to-z-request-dto/1787222324721-587019238.png)

---

## 1. What is a Request DTO?

A Request DTO is a plain class that represents the exact fields a client is allowed to send when calling an endpoint. It is bound automatically from the incoming JSON body using @RequestBody.

Because a Request DTO models only what comes in it usually excludes fields the client should never set directly like an auto generated id or a createdAt timestamp.

Request DTOs are also the natural place to attach validation annotations. The whole point of the object is to describe what a valid incoming request looks like.

> 💡 **Definition**
> 
> A Request DTO is a DTO used specifically to receive and validate data coming into a Spring Boot endpoint from a client.

---

## 2. Why Request DTOs Matter

Binding request bodies directly to entities lets clients set fields they should never control. It also skips a natural place to enforce input rules.

### What Request DTOs give you

- A clear explicit definition of what a client is allowed to send
- A natural home for validation annotations like NotBlank and Email
- Protection against clients setting fields like id or role directly
- Different shapes for create and update operations on the same resource
- Cleaner error messages when validation fails at the boundary

---

## 3. Analogy: The Order Form

Think of a Request DTO like an order form at a shop counter. The customer fills in only the fields the form provides. The staff then checks the form is complete and correct before processing the order.

> 💡 **Analogy**
> 
> The order form only asks for what is needed to place the order and nothing more. It gets checked before anything happens just like a Request DTO and its validation.

![Request DTO analogy as an order form filled and checked](../images/spring-boot-microservices-a-to-z-request-dto/1787222326347-741307918.png)

---

## 4. Core Concepts

Validation annotations from Jakarta Bean Validation are what turn a plain Request DTO into a self documenting self enforcing contract.

- @NotBlank ensures a string field is present and not empty
- @Email ensures a string field looks like a valid email address
- @Size restricts the length of a string or the size of a collection
- @Min and @Max restrict numeric ranges

![Request DTO validation annotations NotBlank Email Size](../images/spring-boot-microservices-a-to-z-request-dto/1787222328566-398852035.png)

---

## 5. How It Works

When a request arrives Spring MVC reads the JSON body. Because the parameter is annotated with @RequestBody it binds it onto a new instance of the Request DTO class.

Adding @Valid right before the DTO parameter tells Spring to run the DTO through bean validation immediately after binding before the controller method body even executes.

![Client JSON body validated through RequestBody and Valid into a Request DTO](../images/spring-boot-microservices-a-to-z-request-dto/1787222330313-279208614.png)

---

## 6. Architecture & Components

A Request DTO usually sits right at the controller method signature. Its validated data is then passed into the service layer often after being mapped onto an entity.

- Controller method parameter annotated with @RequestBody and @Valid
- MethodArgumentNotValidException is thrown automatically on failed validation
- A global exception handler turns that exception into a clean error response
- Service layer receives already validated data from the DTO

---

## 7. Setup & Configuration

Validation on Request DTOs needs the validation starter on the classpath.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A typical Request DTO with validation bound and validated in a controller.

**java**

```java
public class CreateUserRequestDTO { @NotBlank private String name; @Email @NotBlank private String email; // getters and setters
} @PostMapping("/users")
public UserResponseDTO createUser(@Valid @RequestBody CreateUserRequestDTO request) { return userService.create(request);
}
```

---

## 9. Advanced Concepts

Request DTOs can contain nested objects. Marking a nested field with @Valid ensures validation cascades into that nested DTO too and not just the top level fields.

Validation groups let a single DTO class apply different rules for different operations. A password might be required on create but not on update without needing two entirely separate classes.

![Valid on a nested field cascading validation into a nested DTO](../images/spring-boot-microservices-a-to-z-request-dto/1787222331420-282505680.png)

---

## 10. Practical / Real-World Usage

A signup endpoint is a classic real world Request DTO collecting username email and password each with its own validation rules before an account is ever created.

![SignupRequestDTO with username email and password fields](../images/spring-boot-microservices-a-to-z-request-dto/1787222332129-493583970.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Validation silently skipped | Missing Valid annotation before the DTO parameter | Add @Valid right before the RequestBody parameter |
| Generic 400 error with no detail | No handler for MethodArgumentNotValidException | Add a global exception handler returning field level errors |
| Nested object not validated | Missing Valid annotation on the nested field itself | Annotate the nested field with @Valid in the parent DTO |
| Client can set internal fields | Entity used directly instead of a dedicated Request DTO | Introduce a Request DTO excluding internal only fields |

> **Note**
> 
> Always pair @Valid with a global exception handler. Otherwise clients receive a generic 400 response with no indication of which field failed.

---

## 12. Testing, Performance & Security

### Testing

Write tests that send both valid and intentionally invalid payloads. Confirm valid ones succeed and invalid ones return the expected validation error response.

### Performance

Bean validation adds a small constant overhead per request. This is negligible compared to the cost of processing invalid data further down the stack.

### Security

Request DTOs are a key defense against mass assignment since clients can only set fields the DTO exposes and never fields that exist only on the entity.

---

## 13. Best Practices

- Always pair @RequestBody with @Valid for incoming data
- Keep Request DTOs separate from Response DTOs and from entities
- Use separate Request DTOs for create and update where rules differ
- Write clear validation messages that help clients fix their input
- Cascade validation into nested DTOs with @Valid where needed

### Key Takeaway

1. A Request DTO defines exactly what a client is allowed to send
2. @RequestBody with @Valid binds and validates it in one step
3. Validation annotations make the contract explicit and self enforcing
4. Request DTOs protect against mass assignment and bad input

