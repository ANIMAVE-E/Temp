# @RequestMapping

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-requestmapping

*GetMapping and its siblings covered next in this module all look like standalone annotations at first glance. RequestMapping is the actual general purpose annotation every one of them quietly builds on top of and this topic covers it directly before its shortcuts.*

![RequestMapping combining a path and an HTTP method together](../images/spring-boot-microservices-a-to-z-requestmapping/1787211068755-882091868.png)

---

## 1. What is @RequestMapping?

RequestMapping is the original general purpose Spring MVC annotation for mapping a request to a controller method using any combination of path HTTP method headers parameters and content type together.

> 💡 **Definition**
> 
> RequestMapping is the general purpose request mapping annotation supporting path HTTP method headers request parameters consumes and produces attributes together that the shortcut annotations like GetMapping build on top of as narrower convenience forms.

---

## 2. Why Do We Need It?

A single URL path is rarely the whole story for routing a request correctly. Matching also needs to consider the HTTP method and sometimes the content type or specific headers involved.

### 2.1 What RequestMapping Provides

- A single annotation flexible enough to express any combination of matching criteria
- A shared class level base path every method level mapping builds on top of
- The foundation every shortcut annotation like GetMapping is defined in terms of
- Support for mapping one method to more than one HTTP method at once when needed

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Mailbox Label With A Delivery Rule**
> 
> A plain address only tells a courier where to deliver something. A label adding a delivery rule such as weekdays only or signature required narrows exactly which mail gets accepted at that address. RequestMapping works the same way. The path alone is just the address. Adding a method attribute or a consumes attribute narrows exactly which requests match that mapping.

![A mailbox label combining an address with a delivery rule so only matching mail is accepted](../images/spring-boot-microservices-a-to-z-requestmapping/1787211069007-364408723.png)

---

## 4. Core Concepts

- value or path names the URL pattern being matched
- method restricts matching to one or more specific HTTP methods
- consumes restricts matching based on the request's content type
- produces restricts matching based on what content type the response can provide

![RequestMapping carrying value or path method consumes and produces attributes together](../images/spring-boot-microservices-a-to-z-requestmapping/1787211069066-192655153.png)

---

## 5. How It Works

1. A request arrives carrying its own path method and headers
2. Every declared attribute on a candidate mapping is checked against that request
3. A candidate whose path matches is checked next against its method attribute
4. Only a candidate satisfying every declared attribute together gets selected as the handler

![A request checked for a matching path and then a matching method before a handler is finally selected](../images/spring-boot-microservices-a-to-z-requestmapping/1787211069125-897567217.png)

---

## 6. Architecture & Components

GetMapping and every sibling shortcut covered next in this module are themselves meta-annotations of RequestMapping with the method attribute already fixed to their respective HTTP verb.

![GetMapping shown as a meta-annotation of RequestMapping with method fixed to GET](../images/spring-boot-microservices-a-to-z-requestmapping/1787211069185-517198481.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@RestController
public class OrderController { @RequestMapping(value = "/orders", method = RequestMethod.GET) public List<Order> listOrders() { return orderService.findAll(); }
}
```

This is exactly equivalent to writing GetMapping directly on that same method. The next topics in this module reach for that shorter form for every single method mapped to one HTTP verb.

---

## 9. Advanced Concepts

### 9.1 Mapping Multiple Methods At Once

**java**

```java
@RequestMapping(value = "/ping", method = {RequestMethod.GET, RequestMethod.HEAD})
```

No shortcut annotation supports this directly which is exactly the kind of case that still calls for RequestMapping itself.

### 9.2 consumes And produces

consumes narrows matching based on the incoming Content-Type while produces narrows based on what the endpoint can return which the upcoming Content-Type and Accept Header topics in this module cover in full depth.

---

## 10. Practical / Real-World Usage

![A class level RequestMapping to orders shared by both a GET method and a POST method](../images/spring-boot-microservices-a-to-z-requestmapping/1787211069244-855793682.png)

The overwhelmingly common pattern is a class level RequestMapping supplying a shared base path while every individual method uses the shorter GetMapping PostMapping and similar annotations covered next.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Ambiguous mapping exception at startup | Two methods declare an identical combination of path and method |
| 405 Method Not Allowed | The path matched but no mapping accepts the HTTP method used |
| 415 Unsupported Media Type | The request Content-Type does not satisfy a declared consumes attribute |
| 406 Not Acceptable | No response format satisfies a declared produces attribute against the Accept header |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can target any specific combination of path method and headers directly to verify a RequestMapping resolves exactly as intended.

### 12.2 Performance

Mapping resolution is built once at startup regardless of whether RequestMapping or a shortcut annotation was used which means both carry identical runtime cost.

### 12.3 Security

A method attribute left too permissive can accidentally accept an HTTP method never meant to be supported for that endpoint which is worth double checking on anything mutating state.

---

## 13. Best Practices

- Prefer GetMapping PostMapping and similar shortcuts for any method mapped to exactly one HTTP verb
- Reach for RequestMapping directly only when a genuine need like multiple HTTP methods exists
- Use a class level RequestMapping to supply one shared base path rather than repeating it everywhere
- Be explicit about consumes and produces on any endpoint where content type matters

### Key Takeaway

1. RequestMapping is the general purpose foundation every shortcut mapping annotation builds on
2. It can match on path method headers consumes and produces together
3. GetMapping and its siblings are meta-annotations fixing the method attribute to their own verb
4. A class level RequestMapping combines with each method level mapping into the final resolved path

