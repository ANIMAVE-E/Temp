# Accept Header

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-accept-header

*Content-Type covered the header describing a request body. This topic covers its exact counterpart which describes what format a client wants sent back in the response.*

![An Accept header declaring the wanted response format so the server responds accordingly](../images/spring-boot-microservices-a-to-z-accept-header/1787214588586-496027664.png)

---

## 1. What is the Accept Header?

Accept is the request header a client sends to declare which response format it can handle such as JSON or XML letting the server pick a format the caller understands.

> 💡 **Definition**
> 
> Accept is the request header declaring which response media types a client can handle used by the server during content negotiation to choose the actual format of the response body.

---

## 2. Why Do We Need It?

Different clients sometimes need different response formats from the exact same endpoint. Accept lets one single endpoint serve every one of them correctly without needing a separate URL per format.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Stating A Dietary Preference**
> 
> A customer at a restaurant states a dietary preference before ordering and the kitchen prepares the dish accordingly without the customer needing to specify the exact recipe. Accept plays that same role. A client states the format it can handle and the server prepares a response matching that preference without the client needing to know anything about how the server produces it.

![A customer stating a dietary preference and the kitchen preparing a matching dish](../images/spring-boot-microservices-a-to-z-accept-header/1787214588918-131492935.png)

---

## 4. Core Concepts

produces already introduced alongside consumes in the RequestMapping topic restricts which response formats an endpoint can offer while quality values inside the Accept header itself let a client rank multiple acceptable formats by preference.

![The produces attribute restricting response format while q values rank client preference](../images/spring-boot-microservices-a-to-z-accept-header/1787214588976-928812110.png)

---

## 5. How It Works

The server reads the Accept header and compares it against every format its registered converters can produce choosing the best available match.

![The Accept header compared against available converters to choose the best match](../images/spring-boot-microservices-a-to-z-accept-header/1787214589035-453275886.png)

---

## 6. Architecture & Components

ContentNegotiationManager combines the Accept header with other signals such as a URL extension to resolve the final response format a request receives.

![ContentNegotiationManager combining the Accept header and URL extension to resolve the final format](../images/spring-boot-microservices-a-to-z-accept-header/1787214589095-978489445.png)

---

## 7. Setup & Configuration

No extra setup is required. JSON response support through Accept application/json is enabled automatically by spring-boot-starter-web covered in Module 3.

---

## 8. Basic Implementation

**text**

```text
GET /orders/5
Accept: application/json
```

---

## 9. Advanced Concepts

**java**

```java
@GetMapping(value = "/orders/{id}", produces = MediaType.APPLICATION_JSON_VALUE)
public Order getOrder(@PathVariable Long id) { }
```

This restricts the endpoint to responding only with JSON regardless of any other format a client's Accept header might also list.

---

## 10. Practical / Real-World Usage

![The same endpoint returning XML when the client sends an Accept header requesting application/xml](../images/spring-boot-microservices-a-to-z-accept-header/1787214589215-706770805.png)

An endpoint supporting both JSON and XML converters lets every different client consume the exact response format it needs from that one single URL.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 406 Not Acceptable | No registered converter can satisfy any format listed in the Accept header |
| Wrong format returned despite a correct Accept header | produces on the mapping restricts the endpoint to a different format entirely |
| Accept header seemingly ignored | A default Accept sent by the client tooling did not match expectations |
| XML response fails to parse on the client | No XML converter was registered on the server despite Accept requesting it |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can set Accept explicitly to verify an endpoint responds correctly with every supported format.

### 12.2 Performance

Content negotiation adds a negligible amount of work per request and is never a meaningful performance bottleneck in practice.

### 12.3 Security

Restricting produces explicitly on a sensitive endpoint prevents a caller from requesting an unexpected format that a less carefully tested converter might handle incorrectly.

---

## 13. Best Practices

- Send an explicit Accept header from every client rather than relying on a default
- Use the produces attribute to restrict an endpoint to exactly the formats it supports
- Test every supported response format explicitly rather than assuming they all behave identically
- Keep the number of supported formats on any one endpoint intentional rather than accidental

### Key Takeaway

1. Accept declares which response formats a client can handle
2. It is the direct counterpart to Content-Type which describes the request body instead
3. produces restricts which response formats an endpoint offers
4. ContentNegotiationManager resolves the final format from Accept and other available signals

