# Content-Type

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-content-type

*Request Headers and Request Body both mentioned Content-Type in passing without giving it a dedicated close look. This topic covers exactly that one header directly since it silently decides how every request body in this course gets parsed.*

![A Content-Type header declaring the body format so the server parses it accordingly](../images/spring-boot-microservices-a-to-z-content-type/1787214411900-795213453.png)

---

## 1. What is Content-Type?

Content-Type is the request header that declares exactly what format the request body is in such as JSON XML or form encoded data.

> 💡 **Definition**
> 
> Content-Type is the header that declares the media type of a request body telling the server exactly how to interpret the bytes that follow before any parsing can safely begin.

---

## 2. Why Do We Need It?

Raw bytes alone carry no inherent meaning. Content-Type is what tells a server whether those bytes should be read as JSON XML or something else entirely before parsing can even start.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Label On A Food Package**
> 
> A sealed food package carries a label declaring exactly what is inside so it gets stored and prepared correctly. Nobody has to guess by opening it first. Content-Type is that same label for a request body. It declares the format up front so the server knows exactly how to prepare and read it correctly.

![A food package label declaring its contents so it gets prepared correctly](../images/spring-boot-microservices-a-to-z-content-type/1787214412341-221288285.png)

---

## 4. Core Concepts

Content-Type describes the request body specifically while Accept covered in the next topic describes what format the client wants back in the response. The two are easy to confuse but describe opposite directions.

![Content-Type describing the request body compared to Accept describing the wanted response](../images/spring-boot-microservices-a-to-z-content-type/1787214412397-755601430.png)

---

## 5. How It Works

A request arrives carrying a Content-Type header which Spring MVC checks against every registered HttpMessageConverter to find the one capable of parsing that specific format.

![A request arriving with Content-Type leading to a matching HttpMessageConverter parsing the body](../images/spring-boot-microservices-a-to-z-content-type/1787214412522-170634248.png)

---

## 6. Architecture & Components

The consumes attribute already introduced in the RequestMapping topic earlier in this module explicitly restricts a mapping to one or more Content-Type values rejecting anything else with a 415 status.

![The consumes attribute restricting a mapping to a Content-Type and returning 415 on a mismatch](../images/spring-boot-microservices-a-to-z-content-type/1787214412610-589451609.png)

---

## 7. Setup & Configuration

No extra setup is required. JSON support through Content-Type application/json is enabled automatically by spring-boot-starter-web covered in Module 3.

---

## 8. Basic Implementation

**text**

```text
POST /orders
Content-Type: application/json { "sku": "ABC123" }
```

---

## 9. Advanced Concepts

**java**

```java
@PostMapping(value = "/orders", consumes = MediaType.APPLICATION_JSON_VALUE)
public Order createOrder(@RequestBody Order order) { }
```

This explicitly rejects any request whose Content-Type is not application/json rather than silently attempting to parse it anyway.

---

## 10. Practical / Real-World Usage

![A multipart form data file upload request parsed as a binary part separately from other fields](../images/spring-boot-microservices-a-to-z-content-type/1787214412662-243711413.png)

File upload endpoints covered later in this module rely on multipart/form-data as their Content-Type since a JSON body cannot represent raw binary content directly.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 415 Unsupported Media Type | The Content-Type sent does not match any registered converter or the consumes attribute |
| Body parses incorrectly despite looking valid | The wrong Content-Type was declared for the actual format of the body |
| Client forgot to set Content-Type entirely | Many HTTP clients default to a different type than the server expects |
| File upload fails with a parsing error | multipart/form-data was not used for an endpoint accepting binary content |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can set Content-Type explicitly to verify both the correct format and a deliberately wrong one both behave as expected.

### 12.2 Performance

Converter selection based on Content-Type happens once per request and costs a negligible amount of work.

### 12.3 Security

Explicitly restricting consumes on a mapping reduces the surface area a malicious payload could exploit by ruling out formats an endpoint was never meant to accept.

---

## 13. Best Practices

- Always set Content-Type explicitly on any client sending a request body
- Use the consumes attribute to restrict an endpoint to exactly the format it expects
- Reach for multipart/form-data specifically for file upload endpoints
- Never assume a default Content-Type without verifying what the client sends

### Key Takeaway

1. Content-Type declares the format of the request body specifically
2. It differs from Accept which describes the wanted response format instead
3. The consumes attribute restricts a mapping to specific accepted formats
4. multipart/form-data is the correct Content-Type for file upload endpoints

