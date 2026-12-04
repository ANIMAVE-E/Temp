# HTTP Error Mapping

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-http-error-mapping

*HTTP Error Mapping is the discipline of choosing the exact right status code for every exception instead of defaulting everything to a generic 400 or 500.*

![Exception type deliberately mapped to the correct status code](../images/spring-boot-microservices-a-to-z-http-error-mapping/1787257835474-666149490.png)

---

## 1. What is HTTP Error Mapping?

HTTP Error Mapping is the deliberate practice of matching each distinct exception type to the status code that most precisely communicates what went wrong.

It sits on top of the mechanics by ExceptionHandler and RestControllerAdvice. Those tools catch the exception while mapping decides which status code to send back.

Getting this right means a client can react programmatically to a status code alone without needing to parse the message text to understand the category of failure.

> 💡 **Definition**
> 
> HTTP Error Mapping is the practice of choosing the most precise HTTP status code for each distinct exception type in an application.

---

## 2. Why HTTP Error Mapping Matters

A duplicate email returning the same 400 status as a missing field forces clients to parse error text to tell the two situations apart.

### What careful HTTP Error Mapping gives you

- Clients that can branch on status code alone without parsing text
- A response that follows established HTTP conventions
- Clearer intent communicated through the response itself
- Fewer surprises for developers integrating against the API
- Better compatibility with tools and libraries expecting standard codes

---

## 3. Analogy: Postal Sorting

Think of HTTP Error Mapping like postal sorting by exact destination code instead of dumping every parcel into one big undifferentiated bin.

> 💡 **Analogy**
> 
> A precise postal code routes a parcel exactly where it needs to go just like a precise status code routes a client to the right handling logic.

![Postal sorting by exact destination code instead of one big bin](../images/spring-boot-microservices-a-to-z-http-error-mapping/1787257835978-436602978.png)

---

## 4. Core Concepts

A handful of status codes cover most real world error mapping needs.

- 400 for malformed or invalid request data
- 404 for a resource that does not exist
- 409 for a conflict like a duplicate unique value
- 422 for a request that is well formed but semantically invalid

![400 and 404 for common client errors 409 and 422 for conflicts 500 for server errors](../images/spring-boot-microservices-a-to-z-http-error-mapping/1787257836065-725586115.png)

---

## 5. How It Works

Each exception is first understood as belonging to a category such as validation not found or conflict.

That category is then matched to the corresponding status family and the handler builds a response carrying exactly that code.

![Exception category identified matched to status family response built](../images/spring-boot-microservices-a-to-z-http-error-mapping/1787257836153-89804262.png)

---

## 6. Architecture & Components

Mapping decisions typically live inside the same handler methods already responsible for catching each exception type.

- A specific exception type representing one failure category
- A handler method deciding the exact status code for that type
- A shared ErrorResponse or ProblemDetail carrying that status
- Documentation describing which status maps to which situation

---

## 7. Setup & Configuration

No extra dependency is needed since status code mapping happens entirely inside existing exception handling code.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

Two handlers mapping different exceptions to their correct status codes.

**java**

```java
@ExceptionHandler(OrderNotFoundException.class)
public ResponseEntity<ErrorResponse> handleNotFound(OrderNotFoundException ex) { return ResponseEntity.status(HttpStatus.NOT_FOUND).body(new ErrorResponse(404, ex.getMessage()));
} @ExceptionHandler(DuplicateEmailException.class)
public ResponseEntity<ErrorResponse> handleDuplicate(DuplicateEmailException ex) { return ResponseEntity.status(HttpStatus.CONFLICT).body(new ErrorResponse(409, ex.getMessage()));
}
```

---

## 9. Advanced Concepts

ResponseStatus can be placed directly on a custom exception class fixing its default status code without needing an explicit handler for the simple case.

For more nuanced situations an explicit status set inside the handler method still wins giving full control when the fixed class level default is not flexible enough.

![ResponseStatus on the exception class compared with explicit status in the handler](../images/spring-boot-microservices-a-to-z-http-error-mapping/1787257836256-776196291.png)

---

## 10. Practical / Real-World Usage

A DuplicateEmailException correctly mapped to 409 Conflict instead of a generic 400 is a common real world case that helps clients distinguish a conflict from a plain invalid request.

![DuplicateEmailException mapped correctly to 409 Conflict not a generic 400](../images/spring-boot-microservices-a-to-z-http-error-mapping/1787257836344-258911320.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Every error returns the same generic status | No deliberate mapping decided per exception type | Choose a specific status code for each distinct exception category |
| Duplicate resource returns 400 instead of 409 | Conflict treated the same as a plain validation error | Map conflict specific exceptions to 409 explicitly |
| Client cannot distinguish similar failures | Status codes reused across unrelated failure types | Assign a distinct status per distinct failure category |
| ResponseStatus ignored in favor of a wrong code | Handler method explicitly overrides it with the wrong status | Ensure explicit handler status codes match the intended mapping |

> **Note**
> 
> Resist the temptation to default everything to 400 or 500. A few extra minutes choosing the right code pays off for every client integrating against the API.

---

## 12. Testing, Performance & Security

### Testing

Test that each distinct exception type produces its intended specific status code rather than falling back to a generic one.

### Performance

Choosing a status code has zero performance cost. It is purely a decision made while building the response.

### Security

Avoid leaking existence information through status codes for sensitive resources. Sometimes a uniform 404 is safer than distinguishing between not found and forbidden.

---

## 13. Best Practices

- Map each distinct exception category to its own specific status code
- Use 409 for conflicts and 404 for missing resources
- Reserve 500 strictly for truly unexpected server side failures
- Document the mapping so client developers know what to expect
- Consider security implications before revealing existence through status

### Key Takeaway

1. HTTP Error Mapping means choosing the most precise status per exception
2. Precise mapping lets clients branch on status alone
3. ResponseStatus and explicit handler status both control the outcome
4. Avoid defaulting everything to a generic 400 or 500

