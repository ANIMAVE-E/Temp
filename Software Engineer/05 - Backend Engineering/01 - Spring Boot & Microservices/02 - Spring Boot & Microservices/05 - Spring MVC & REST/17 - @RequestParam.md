# @RequestParam

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-requestparam

*Query Parameters covered why an optional key value pair rides along in a URL. This topic covers the actual annotation that pulls one of those values into a controller method exactly the way PathVariable did for the URL path itself.*

![A status query parameter bound to a method parameter through RequestParam](../images/spring-boot-microservices-a-to-z-requestparam/1787212576403-71098828.png)

---

## 1. What is @RequestParam?

RequestParam is the annotation that binds a query string value directly onto a controller method parameter with the same automatic type conversion PathVariable provides for the URL path.

> 💡 **Definition**
> 
> RequestParam is the annotation that extracts a named query string value and binds it onto a controller method parameter supporting a default value a required flag and automatic type conversion.

---

## 2. Why Do We Need It?

A query parameter is optional by nature which means the annotation reading it needs to handle absence gracefully in a way a path variable rarely has to since a path variable is conventionally always present.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Optional Checkbox On A Form**
> 
> An optional checkbox on a form can be left unchecked without breaking the rest of the form. Whoever processes that form simply treats an unchecked box as its own valid outcome rather than an error. RequestParam treats a missing query parameter the same way whenever it is optional. A default value or a required false flag lets the method handle absence gracefully rather than failing outright.

![An optional checkbox on a form being safely skipped when left unchecked](../images/spring-boot-microservices-a-to-z-requestparam/1787212576706-641781665.png)

---

## 4. Core Concepts

- required controls whether the request fails if the parameter is missing
- defaultValue supplies a fallback used whenever the parameter is absent
- name or value names the actual query key when it differs from the parameter name

![RequestParam carrying required defaultValue and name attributes](../images/spring-boot-microservices-a-to-z-requestparam/1787212576763-705742837.png)

---

## 5. How It Works

1. The named value is extracted from the query string
2. A ConversionService converts that raw text into the parameter's declared type
3. The converted value binds directly onto the method parameter

![A query parameter extracted converted to the target type and bound to the method parameter](../images/spring-boot-microservices-a-to-z-requestparam/1787212576824-188007608.png)

---

## 6. Architecture & Components

RequestParamMethodArgumentResolver is the specific resolver handling RequestParam annotated parameters as part of the exact same argument resolution chain PathVariable relies on covered earlier in this module.

![RequestParamMethodArgumentResolver as part of the same argument resolution chain as PathVariable](../images/spring-boot-microservices-a-to-z-requestparam/1787212576971-863626641.png)

---

## 7. Setup & Configuration

No extra setup is required beyond spring-boot-starter-web 3.

---

## 8. Basic Implementation

**java**

```java
@GetMapping("/orders")
public List<Order> listOrders( @RequestParam(required = false) String status, @RequestParam(defaultValue = "10") int limit) { return orderService.search(status, limit);
}
```

---

## 9. Advanced Concepts

**java**

```java
@GetMapping("/tickets")
public List<Ticket> search(@RequestParam List<String> tag) { }
```

A parameter typed as a List rather than a single value captures every occurrence of a repeated query key together rather than only the last one supplied.

![A repeated tag query parameter captured together as a list of string](../images/spring-boot-microservices-a-to-z-requestparam/1787212577029-700469419.png)

---

## 10. Practical / Real-World Usage

Nearly every filtering sorting and pagination endpoint in a real REST API relies on RequestParam exactly the way the basic implementation example in this topic does.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 400 Bad Request for a missing optional filter | required was left at its default true instead of being set false |
| Value is always the default even when supplied | A typo in the query key does not match the name attribute |
| Only the last of several repeated values is used | The parameter type is a single value instead of a List or array |
| Type conversion fails on a valid looking value | The supplied text does not match the declared parameter type |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can attach or omit a given query parameter to verify both the supplied and default value paths behave correctly.

### 12.2 Performance

Query parameter extraction and conversion costs a negligible amount of work per request and is not a meaningful performance concern.

### 12.3 Security

A query parameter feeding directly into a database query needs the same validation and sanitisation discipline as any other untrusted input reaching the persistence layer.

---

## 13. Best Practices

- Mark a optional parameter as required false rather than forcing every caller to supply it
- Always give a pagination style parameter a sensible defaultValue
- Bind a repeated query key to a List or array rather than a single value
- Validate query parameter values the same way any other request input is validated

### Key Takeaway

1. RequestParam binds a query string value onto a controller method parameter
2. required and defaultValue together handle a optional value gracefully
3. A List or array parameter captures every occurrence of a repeated query key
4. RequestParamMethodArgumentResolver resolves it through the same chain PathVariable uses

