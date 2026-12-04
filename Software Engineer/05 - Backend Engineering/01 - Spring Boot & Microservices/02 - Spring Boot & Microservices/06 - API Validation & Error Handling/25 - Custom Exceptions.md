# Custom Exceptions

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-custom-exceptions

*Custom Exceptions are application specific error types that describe exactly what went wrong instead of relying on generic Java exceptions that carry no domain meaning.*

![Custom exception extending RuntimeException and carrying meaningful context](../images/spring-boot-microservices-a-to-z-custom-exceptions/1787257414664-15308839.png)

---

## 1. What are Custom Exceptions?

A Custom Exception is a class you define yourself extending an existing exception type to represent one specific failure condition in your application's domain.

Instead of throwing a generic RuntimeException with a plain string message a custom exception has a meaningful name and can carry structured data relevant to that specific failure.

They work naturally with ExceptionHandler and RestControllerAdvice since a specific exception type is exactly what a handler method matches against.

> 💡 **Definition**
> 
> A Custom Exception is an application defined exception class representing one specific failure condition with a meaningful name and relevant context.

---

## 2. Why Custom Exceptions Matter

Generic exceptions like RuntimeException or IllegalStateException carry no domain meaning making it hard to handle different failures differently.

### What Custom Exceptions give you

- A clear self documenting name describing exactly what went wrong
- The ability to carry structured context relevant to that failure
- Precise matching in exception handlers instead of broad catch alls
- Code that reads naturally where business rules are enforced
- A foundation for building a complete error handling strategy

---

## 3. Analogy: The Labeled Folder

Think of a Custom Exception like a labeled folder for one specific type of complaint instead of throwing everything into a generic miscellaneous pile.

> 💡 **Analogy**
> 
> A folder labeled billing dispute is found instantly compared to digging through a pile labeled miscellaneous just like a specific exception is matched instantly by a handler.

![Labeled folder for a specific complaint type instead of a generic misc pile](../images/spring-boot-microservices-a-to-z-custom-exceptions/1787257415164-880940175.png)

---

## 4. Core Concepts

A few conventions define a well designed custom exception.

- Extend RuntimeException so it does not need to be declared everywhere
- Give it a meaningful name ending in Exception
- Carry relevant fields like an id or a violated business rule
- Keep the constructor simple and focused on setting up that context

![Extend RuntimeException with a meaningful name carrying relevant fields](../images/spring-boot-microservices-a-to-z-custom-exceptions/1787257415365-101142524.png)

---

## 5. How It Works

When a business rule is violated somewhere in the service layer the code throws the specific custom exception for that exact situation.

That exception then propagates up through the call stack exactly like any other exception until it reaches a matching handler.

![Business rule violated custom exception thrown propagating to a handler](../images/spring-boot-microservices-a-to-z-custom-exceptions/1787257415477-370476085.png)

---

## 6. Architecture & Components

Custom exceptions are usually grouped into their own package with a shared base class for common behavior.

- A base ApplicationException class for shared fields or behavior
- Specific subclasses for each distinct failure condition
- Constructors accepting whatever context that exception needs
- Matching ExceptionHandler methods in the global handler class

---

## 7. Setup & Configuration

No dependency is needed since custom exceptions are plain Java classes built on top of standard exception types.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A simple custom exception carrying the missing order's id.

**java**

```java
public class OrderNotFoundException extends RuntimeException { public OrderNotFoundException(Long orderId) { super("Order not found with id: " + orderId); }
}
```

---

## 9. Advanced Concepts

Building an exception hierarchy with a shared ApplicationException base class lets related handlers share common logic while still allowing specific subclasses like NotFoundException and ConflictException to be handled differently.

Custom exceptions can also carry extra fields beyond a message such as an error code or a list of violated fields making it easy to build a rich structured response in the handler.

![ApplicationException as a base class extended by NotFoundException and ConflictException](../images/spring-boot-microservices-a-to-z-custom-exceptions/1787257415605-931395371.png)

---

## 10. Practical / Real-World Usage

An InsufficientStockException carrying the productId and the requested quantity is a common real world case giving the handler everything needed for a clear error message.

![InsufficientStockException carrying productId and quantity with a clear error returned](../images/spring-boot-microservices-a-to-z-custom-exceptions/1787257415722-921286268.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Exception not caught by intended handler | Handler declared for the wrong exception type or a parent class | Confirm the ExceptionHandler value matches the thrown class exactly |
| Exception carries no useful context | Only a plain message passed with no structured fields | Add relevant fields like an id to the exception constructor |
| Too many nearly identical exception classes | No shared base class capturing common behavior | Introduce a base ApplicationException class for shared logic |
| Checked exception forces try catch everywhere | Custom exception extends Exception instead of RuntimeException | Extend RuntimeException so it does not need to be declared everywhere |

> **Note**
> 
> Extending RuntimeException instead of Exception is a deliberate choice. It avoids forcing every calling method to declare or catch the exception explicitly.

---

## 12. Testing, Performance & Security

### Testing

Test that each custom exception is thrown under the correct condition and carries the expected context fields for its handler to use.

### Performance

Custom exceptions have the same negligible cost as any other exception. Creating a plain object with a message and a few fields is cheap.

### Security

Avoid putting sensitive data directly into an exception message. The handler decides what reaches the client not the exception itself.

---

## 13. Best Practices

- Extend RuntimeException for application specific exceptions
- Give every custom exception a clear descriptive name
- Carry structured context rather than just a plain message
- Group related exceptions under a shared base class
- Keep sensitive data out of exception messages entirely

### Key Takeaway

1. Custom Exceptions give each failure mode a meaningful specific type
2. They extend RuntimeException and carry relevant context
3. They match naturally with ExceptionHandler and RestControllerAdvice
4. A shared base class keeps a growing exception hierarchy organized

