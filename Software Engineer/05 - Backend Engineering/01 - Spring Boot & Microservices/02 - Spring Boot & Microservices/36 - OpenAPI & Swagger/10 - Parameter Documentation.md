# Parameter Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-parameter-documentation

*Parameter documentation describes every path query and header value an endpoint reads outside of its request body.*

![An endpoint signature documenting a path variable a query parameter and a header parameter all rendered as editable form fields](../images/spring-boot-microservices-a-to-z-parameter-documentation/1788501289457-240189359.png)

---

## 1. What is Parameter Documentation?

Parameter documentation covers path variables query parameters and header values an endpoint reads.

Each parameter is documented with its location its type whether it is required and an optional description.

It is generated from the method signature's own annotations such as PathVariable and RequestParam.

> 💡 **Definition**
> 
> Parameter documentation describes every input an endpoint reads outside its request body including path variables query parameters and headers. Each parameter's location type and required status are inferred from its Spring annotation. Descriptions and constraints can be added explicitly through a Parameter annotation for extra clarity.

---

## 2. Why Parameter Documentation Matters

A caller who cannot tell whether a query parameter is required or what values it accepts will guess incorrectly more often than not.

Clear parameter documentation removes that guesswork entirely for every non body input an endpoint expects.

### What Clear Parameter Documentation Enables

- Immediate clarity on which parameters are required versus optional
- Confidence about valid values especially for enum typed parameters
- Fewer malformed requests caused by guessing at parameter names or formats
- A working try it out form pre populated with sensible defaults

---

## 3. Analogy: The Airport Check In Kiosk

An airport kiosk asks for a booking reference clearly. It optionally asks for a seat preference letting the traveler proceed with clear instructions.

> 💡 **Analogy**
> 
> An airport check in kiosk does not present a blank screen with no guidance. It clearly asks for a required booking reference and separately offers an optional seat preference field. Parameter documentation gives an API the same clarity. A caller sees exactly which inputs are required and which are optional before making a single request.

![An airport check in kiosk asking for a required booking reference and an optional seat preference letting the traveler proceed with clear instructions](../images/spring-boot-microservices-a-to-z-parameter-documentation/1788501290380-417363112.png)

---

## 4. Core Concepts

A parameter's location determines much about how it behaves and how it should be documented.

### 4.1 Path Parameters

A path variable is always required by definition since it forms part of the URL structure itself.

### 4.2 Query And Header Parameters

Query parameters are often optional with sensible defaults while header parameters frequently carry authentication tokens or tracing identifiers.

![Parameter location split into path always required query often optional with a default and header frequently used for auth or tracing](../images/spring-boot-microservices-a-to-z-parameter-documentation/1788501291145-229999474.png)

---

## 5. How It Works

Parameter documentation is derived directly from the annotations already present on the method signature.

1. The documentation library scans the controller method's signature
2. PathVariable or RequestParam annotations are detected on each parameter
3. The parameter's location is inferred from which annotation is present
4. An optional Parameter annotation is read for an explicit description or example

![A method signature scanned detecting PathVariable or RequestParam annotations inferring parameter location and reading an optional Parameter annotation before rendering the field](../images/spring-boot-microservices-a-to-z-parameter-documentation/1788501291845-647216077.png)

---

## 6. Architecture & Components

Several Spring and documentation annotations together produce a complete parameter description.

- PathVariable and RequestParam determining a parameter's location automatically
- The Parameter annotation adding an explicit description example or deprecation notice
- Bean Validation constraints on the parameter contributing to documented restrictions
- Default values on RequestParam reflected directly in the generated documentation

| Annotation | Documented Location |
|---|---|
| PathVariable | path |
| RequestParam | query |
| RequestHeader | header |

---

## 7. Setup & Configuration

No extra dependency is needed beyond the documentation library already generating the rest of the document.

**xml**

```xml
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.5.0</version>
</dependency>
```

Parameter descriptions come from the Parameter annotation available in the same io.swagger.v3.oas.annotations package used elsewhere in documentation.

---

## 8. Basic Implementation

Path and query parameters are documented automatically with an optional description for extra clarity.

**java**

```java
@GetMapping("/search")
public List<OrderResponse> searchOrders(
        @Parameter(description = "Filter by order status") @RequestParam(required = false) OrderStatus status,
        @Parameter(description = "Maximum number of results to return") @RequestParam(defaultValue = "20") int limit) {
    return orderService.search(status, limit);
}
```

The status parameter documents itself as an optional enum while limit shows a documented default value of twenty.

---

## 9. Advanced Concepts

Enum typed and defaulted parameters get special rendering that makes manual testing meaningfully faster.

### 9.1 Enum Parameters As Dropdowns

A parameter typed as an enum renders as a dropdown of valid values in Swagger UI instead of a free text field prone to typos.

### 9.2 Default Values

A defaultValue set on RequestParam pre fills the try it out form letting a tester run a quick request without typing every field manually.

![A default value pre filling the try it out form and an enum typed parameter rendering as a dropdown of valid values both speeding up manual testing](../images/spring-boot-microservices-a-to-z-parameter-documentation/1788501292495-467234601.png)

---

## 10. Practical / Real-World Usage

A QA engineer testing a search endpoint shows parameter documentation enabling thorough coverage quickly.

- A QA engineer opens the search endpoint's documentation
- They see every filter parameter documented with its type and valid values
- They test every realistic combination of parameters directly from the try it out form
- They catch an edge case bug early before it ever reaches production

![A QA engineer opening documentation seeing every filter parameter testing combinations and catching an edge case bug early](../images/spring-boot-microservices-a-to-z-parameter-documentation/1788501293228-758589275.png)

---

## 11. Error Handling & Troubleshooting

Parameter documentation gaps usually mean a missing description or an incorrectly inferred location.

| Problem | Likely Cause | Fix |
|---|---|---|
| A parameter shows no description | No Parameter annotation was added to explain its purpose | Add a Parameter annotation with a clear description |
| An enum parameter shows a free text field instead of a dropdown | The parameter type is a raw String instead of the actual enum type | Change the parameter type to the proper enum class |
| A required path parameter shows as optional | A mismatch exists between the URL template and the PathVariable name | Align the path template placeholder with the PathVariable name exactly |
| Default value shown does not match real behavior | The documented defaultValue was changed in code without updating tests or examples | Verify the defaultValue attribute matches the actual runtime default |

> **Note**
> 
> A parameter's documented location comes directly from its Spring annotation. Mixing up PathVariable and RequestParam produces documentation that misleads a caller about how to send that value.

---

## 12. Testing Performance & Security

### Testing

Assert generated parameter documentation includes every expected field with the correct required flag as part of a build check.

### Performance

Parameter documentation generation adds no measurable runtime cost since it happens once during document generation.

### Security

Avoid documenting internal only header parameters such as service to service tokens in a document exposed to external consumers.

---

## 13. Best Practices

- Add clear descriptions to every non obvious parameter through the Parameter annotation
- Use proper enum types instead of raw strings so valid values render as a dropdown
- Set sensible default values on optional query parameters
- Keep documented defaults synchronized with actual runtime behavior
- Avoid exposing internal only header parameters in public facing documentation

### Key Takeaway

1. Parameter documentation describes every path query and header input an endpoint reads
2. Location and required status are inferred automatically from Spring's own parameter annotations
3. Enum types and default values improve the generated try it out experience meaningfully
4. Clear parameter documentation eliminates most of the guesswork a caller would otherwise face

