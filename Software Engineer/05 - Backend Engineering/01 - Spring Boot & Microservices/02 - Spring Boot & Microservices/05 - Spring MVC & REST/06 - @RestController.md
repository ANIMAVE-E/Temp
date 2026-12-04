# @RestController

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-restcontroller

*The previous topic explained how a plain Controller returns a view name by default. This topic explains exactly why every controller written throughout the rest of this course skips that behaviour entirely through RestController.*

![RestController combining Controller and ResponseBody together](../images/spring-boot-microservices-a-to-z-restcontroller/1787210925155-386352307.png)

---

## 1. What is @RestController?

RestController is a meta-annotation combining Controller and ResponseBody into one so every method in the class returns its value as the actual response body rather than a logical view name.

Nothing about RestController is a separate mechanism from what was covered in the previous topic. It is purely a convenience that saves annotating every single method with ResponseBody individually.

> 💡 **Definition**
> 
> RestController is a Spring stereotype meta-annotation that combines Controller and ResponseBody so every method in the annotated class has its return value serialised directly into the response body rather than treated as a logical view name.

---

## 2. Why Do We Need It?

A REST API class where every single method returns data rather than a view would otherwise need ResponseBody repeated on every method which quickly becomes noisy boilerplate.

### 2.1 What RestController Saves

- One annotation on the class instead of ResponseBody repeated on every method
- A clear immediate signal to any reader that this entire class is a REST resource
- Consistency across a whole codebase where every REST class follows the same pattern
- Less room for a forgotten ResponseBody accidentally leaving one method returning a broken view name

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Vending Machine**
> 
> A vending machine hands over the actual item requested immediately with no indirection and no separate step to go retrieve it from somewhere else. RestController behaves the same way for every single method in the class. A request comes in and the actual data goes straight back out serialised directly with nothing pointing anywhere else in between.

![A customer receiving an item dispensed directly from a vending machine](../images/spring-boot-microservices-a-to-z-restcontroller/1787210925995-425028972.png)

---

## 4. Core Concepts

Being a meta-annotation means RestController itself carries no unique logic. It simply bundles two existing annotations together and Spring treats a class carrying it exactly as if both were applied individually.

![RestController as a meta-annotation making every method return the response body](../images/spring-boot-microservices-a-to-z-restcontroller/1787210926059-626494012.png)

---

## 5. How It Works

1. A method inside a RestController annotated class returns a plain object
2. The ResponseBody semantics bundled into RestController tell Spring to skip the ViewResolver step entirely
3. An appropriate HttpMessageConverter is selected based on the object type and the request's Accept header
4. That converter serialises the object and writes it directly into the response body

![A method return value passing through an HttpMessageConverter and being written directly to the response body](../images/spring-boot-microservices-a-to-z-restcontroller/1787210926114-627658656.png)

---

## 6. Architecture & Components

RequestResponseBodyMethodProcessor is the component that detects the ResponseBody semantics on a return value and takes over from the normal view resolution path entirely rather than ever handing a logical view name to a ViewResolver.

![RequestResponseBodyMethodProcessor detecting ResponseBody semantics and skipping the ViewResolver entirely](../images/spring-boot-microservices-a-to-z-restcontroller/1787210926163-603328777.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3. RestController is available immediately in any Spring MVC project.

---

## 8. Basic Implementation

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @GetMapping("/{id}") public Order getOrder(@PathVariable Long id) { return orderService.findById(id); }
}
```

The returned Order object serialises directly into the response body as JSON with no view name and no template rendering anywhere in this path.

---

## 9. Advanced Concepts

### 9.1 Returning ResponseEntity

A method can still return ResponseEntity to control status codes and headers explicitly while the body inside it still goes through the exact same HttpMessageConverter serialisation covered in this topic.

### 9.2 Content Negotiation

The same returned object can serialise to JSON or XML depending purely on which HttpMessageConverter matches the caller's Accept header without the controller method itself needing to know or care which format was chosen.

---

## 10. Practical / Real-World Usage

![OrderController annotated with RestController producing a JSON response](../images/spring-boot-microservices-a-to-z-restcontroller/1787210926216-205919511.png)

Every REST controller written throughout the remainder of this module and course uses RestController exactly this way. It is the standard starting point for any Spring Boot REST API.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 406 Not Acceptable returned | No registered HttpMessageConverter matches the requested Accept header |
| Response body is empty for a void method | Nothing was ever going to be written since the method produces no return value |
| An object serialises with unexpected fields | Jackson defaults are exposing getters that were not meant to be part of the response |
| Wrong content type in the response | The Accept header did not match what was expected during content negotiation |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc can assert directly on the serialised JSON body of a RestController method without needing a real running server or a real HTTP client.

### 12.2 Performance

Skipping view resolution entirely makes RestController methods slightly cheaper per request than an equivalent template rendering Controller method.

### 12.3 Security

Returning a full entity directly risks serialising sensitive fields never meant to leave the server which is exactly why the upcoming DTO topics in this module matter for any real REST API.

---

## 13. Best Practices

- Default to RestController for any class dedicated to a REST API
- Avoid returning a raw entity directly and prefer a dedicated response type once this module reaches DTOs
- Use ResponseEntity when explicit status codes or headers matter
- Keep RestController classes thin and delegate real logic to a Service as covered in Module 1

### Key Takeaway

1. RestController is a meta-annotation combining Controller and ResponseBody
2. Every method in a RestController class skips view resolution and serialises its return value directly
3. An HttpMessageConverter chosen through content negotiation performs that actual serialisation
4. ResponseEntity still works normally for explicit status and header control

