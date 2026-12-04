# Content Negotiation

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-content-negotiation

*Content Negotiation lets a single endpoint serve the same underlying data in different formats. It decides between JSON XML or others based on what the client asks for.*

![Content negotiation choosing format through Accept header URL suffix or query parameter](../images/spring-boot-microservices-a-to-z-content-negotiation/1787222121865-278895886.png)

---

## 1. What is Content Negotiation?

Content Negotiation is the process by which a server decides which representation format to return for a resource. This is based on signals the client sends in the request most commonly the Accept header.

Unlike versioning which usually concerns the shape or meaning of data content negotiation concerns the format the same logical data is expressed in. JSON versus XML is the classic example.

Spring MVC has built in support for content negotiation through its HttpMessageConverter mechanism. This is also what makes automatic JSON serialization with Jackson work in the first place.

> 💡 **Definition**
> 
> Content Negotiation is the mechanism a server uses to choose a response format that matches what the client requested typically driven by the Accept header.

---

## 2. Why Content Negotiation Matters

Different clients sometimes need different formats from the exact same endpoint. A browser might want HTML a mobile app might want JSON and a legacy system might still expect XML.

### What Content Negotiation gives you

- One endpoint serving multiple client needs without duplicating logic
- A standards based mechanism using the Accept header
- Graceful support for legacy formats alongside modern JSON
- Flexibility to add new formats later without breaking existing clients
- Cleaner APIs than maintaining separate endpoints per format

---

## 3. Analogy: The Restaurant Menu

Think of Content Negotiation like a restaurant menu printed in several languages. The dish itself never changes. Only the language the description is served in changes based on what the customer asks for.

> 💡 **Analogy**
> 
> The kitchen prepares one dish the same underlying data. The menu card handed to each customer is translated to the language they requested though.

![Content negotiation analogy as a restaurant menu served in the requested language](../images/spring-boot-microservices-a-to-z-content-negotiation/1787222122579-829759825.png)

---

## 4. Core Concepts

A few Spring MVC pieces work together to make content negotiation possible.

- Accept header is the standard HTTP way a client requests a format
- produces attribute declares which formats a handler method supports
- HttpMessageConverter is the component that serializes the response
- Default format fallback when no Accept header is present

![Content negotiation core pieces Accept header produces attribute HttpMessageConverter](../images/spring-boot-microservices-a-to-z-content-negotiation/1787222123198-985356740.png)

---

## 5. How It Works

A client sends a request with an Accept header describing the media types it can handle such as application/json.

Spring MVC compares that header against the media types each candidate handler method produces. It then selects a matching HttpMessageConverter to serialize the response body in that format.

![Accept application json matched to a converter which serializes the response](../images/spring-boot-microservices-a-to-z-content-negotiation/1787222123814-510866006.png)

---

## 6. Architecture & Components

Spring Boot registers a set of HttpMessageConverters automatically based on what is on the classpath. Jackson for JSON is the default.

- MappingJackson2HttpMessageConverter handles JSON by default
- Jaxb2RootElementHttpMessageConverter can handle XML if configured
- ContentNegotiationManager coordinates the overall negotiation process
- Custom converters can be registered for formats like CSV or PDF

---

## 7. Setup & Configuration

JSON support comes with the web starter automatically. XML support needs an additional dependency.

**xml**

```xml
<dependency> <groupId>com.fasterxml.jackson.dataformat</groupId> <artifactId>jackson-dataformat-xml</artifactId>
</dependency>
```

---

## 8. Basic Implementation

Declaring which formats an endpoint supports with the produces attribute.

**java**

```java
@RestController
@RequestMapping("/api/products")
public class ProductController { @GetMapping(value = "/{id}", produces = { MediaType.APPLICATION_JSON_VALUE, MediaType.APPLICATION_XML_VALUE }) public ProductDTO getProduct(@PathVariable Long id) { return productService.findById(id); }
}
```

---

## 9. Advanced Concepts

Beyond the Accept header Spring MVC can also negotiate format through a URL path extension like.json or.xml or through a query parameter. The Accept header remains the standards compliant approach though.

Custom HttpMessageConverters let you support entirely custom formats such as CSV exports or PDF reports. They use the exact same negotiation mechanism as JSON and XML.

![One resource exposed as both a JSON representation and an XML representation](../images/spring-boot-microservices-a-to-z-content-negotiation/1787222124463-14617263.png)

---

## 10. Practical / Real-World Usage

A reporting endpoint is a common real world case. The same underlying report data can return as JSON for a dashboard client or as CSV for a client that wants to open it in a spreadsheet chosen purely by the Accept header.

![api report checking the Accept header and returning JSON or CSV](../images/spring-boot-microservices-a-to-z-content-negotiation/1787222125147-767397793.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| 406 Not Acceptable response | No converter matches the requested Accept header | Register a converter for that format or adjust produces values |
| XML support not working | Missing jackson-dataformat-xml dependency | Add the XML dataformat dependency to the classpath |
| Wrong format returned by default | No Accept header sent and default not configured | Configure a sensible default format for missing Accept headers |
| Custom format like CSV not returned | No custom HttpMessageConverter registered | Implement and register a converter for that media type |

> **Note**
> 
> If a client sends no Accept header at all Spring MVC falls back to the first configured converter. Make that fallback intentional rather than accidental.

---

## 12. Testing, Performance & Security

### Testing

Test each supported format explicitly by setting the Accept header in requests. Confirm the response body and Content-Type match the requested format.

### Performance

Negotiation itself is fast. But some formats like XML are more expensive to serialize than JSON. Factor that into performance sensitive endpoints.

### Security

Restrict produced formats to only what is needed. Exposing unnecessary converters like ones that render server side templates can widen the attack surface.

---

## 13. Best Practices

- Default to JSON unless there is a real need to support other formats
- Only add XML or other converters where actual consumers need them
- Prefer the Accept header over URL suffixes for standards compliance
- Test every declared produces format not just the default one
- Keep custom converters focused and well tested

### Key Takeaway

1. Content Negotiation picks a response format based on client signals
2. The Accept header is the standard and most reliable signal to use
3. Spring MVC's HttpMessageConverters do the actual serialization work
4. One endpoint can serve JSON XML or custom formats without duplication

