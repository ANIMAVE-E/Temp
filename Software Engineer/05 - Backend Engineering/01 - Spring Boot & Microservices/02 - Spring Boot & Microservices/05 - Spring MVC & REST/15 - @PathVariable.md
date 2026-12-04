# @PathVariable

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-pathvariable

*The previous topic covered why a path variable exists at the API design level. This topic covers the actual annotation that pulls that value out of the URL and hands it to a controller method as a real typed Java value.*

![A path placeholder id bound to a method parameter through PathVariable](../images/spring-boot-microservices-a-to-z-pathvariable/1787212222522-291634122.png)

---

## 1. What is @PathVariable?

PathVariable is the annotation that binds a captured URL path segment directly onto a controller method parameter converting it from raw text into whatever target type that parameter declares.

> 💡 **Definition**
> 
> PathVariable is the annotation that extracts a named segment from the URL path pattern declared in a mapping annotation and binds its value onto a controller method parameter with automatic type conversion applied.

---

## 2. Why Do We Need It?

A URL path is always raw text. PathVariable is what turns that raw text into a properly typed Java value a controller method can work with directly rather than parsing manually.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Claim Ticket Number**
> 
> A claim ticket carries a number matched against a numbered slot to retrieve exactly the right item without anyone needing to search through every slot manually. PathVariable works the same way. It matches a named placeholder in the URL pattern against the actual value in the request and hands back exactly the right piece of data as a method parameter.

![A claim ticket number matched against a numbered slot retrieving the correct item](../images/spring-boot-microservices-a-to-z-pathvariable/1787212222793-529773421.png)

---

## 4. Core Concepts

- Implicit name matching when the parameter name matches the placeholder name exactly
- An explicit name attribute when the parameter name needs to differ from the placeholder
- Automatic type conversion from raw text into the declared parameter type

![PathVariable supporting implicit name matching an explicit name attribute and type conversion](../images/spring-boot-microservices-a-to-z-pathvariable/1787212222855-436810092.png)

---

## 5. How It Works

1. The raw text segment is extracted from the matched URL pattern
2. A ConversionService converts that raw text into the parameter's declared type
3. The converted value is bound directly onto the method parameter

![A raw segment extracted converted to the target type and bound to the method parameter](../images/spring-boot-microservices-a-to-z-pathvariable/1787212222915-464037492.png)

---

## 6. Architecture & Components

PathVariableMethodArgumentResolver is the specific resolver responsible for handling PathVariable annotated parameters as part of the broader argument resolution process already introduced in the Controller topic earlier in this module.

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@GetMapping("/orders/{id}")
public Order getOrder(@PathVariable Long id) { } @GetMapping("/orders/{orderId}")
public Order getOrderExplicit(@PathVariable("orderId") Long id) { }
```

---

## 9. Advanced Concepts

**java**

```java
@GetMapping("/orders/{id}/items/{itemId}")
public Item getItem(@PathVariable Map<String, String> allVars) { String id = allVars.get("id"); String itemId = allVars.get("itemId"); return itemService.find(id, itemId);
}
```

PathVariable applied to a Map parameter captures every declared path variable at once rather than listing each one individually.

![A map of string to string capturing every path variable at once without needing to list each one](../images/spring-boot-microservices-a-to-z-pathvariable/1787212223057-279415175.png)

---

## 10. Practical / Real-World Usage

![A PathVariable UUID orderId parameter automatically converted from a raw string and used type safely](../images/spring-boot-microservices-a-to-z-pathvariable/1787212223125-822735296.png)

Binding a path variable directly to a UUID or an enum rather than a plain String lets a controller method work with a properly typed value immediately without any manual parsing code.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 400 Bad Request on a valid looking URL | The captured text could not be converted into the declared parameter type |
| Value is always null | The parameter name does not match the placeholder and no explicit name attribute was given |
| MissingPathVariableException at startup | A declared placeholder in the mapping has no corresponding PathVariable parameter |
| Wrong value bound to the parameter | Two placeholders share a similar name and the explicit name attribute was left off |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can target a path variable directly with both a valid value and a deliberately malformed one to verify conversion behaves correctly.

### 12.2 Performance

Type conversion for a path variable costs a negligible amount of work per request and is not a meaningful performance concern in practice.

### 12.3 Security

Binding directly to a strict type like Long or UUID rejects malformed input automatically before it ever reaches business logic which is a small but genuine defensive benefit over accepting a raw String everywhere.

---

## 13. Best Practices

- Let the parameter name match the placeholder name whenever possible to avoid the extra explicit name attribute
- Bind to the most specific type that represents the value rather than always using String
- Reach for the Map form only when the number of path variables is dynamic
- Keep placeholder names consistent with the path variable naming conventions covered in the previous topic

### Key Takeaway

1. PathVariable extracts a named URL segment and binds it onto a method parameter
2. Automatic type conversion turns raw text into the declared parameter type
3. An explicit name attribute is needed only when the parameter name differs from the placeholder
4. A Map parameter can capture every declared path variable at once

