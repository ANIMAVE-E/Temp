# Request Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-request-documentation

*Request documentation describes exactly what an endpoint expects to receive so a caller can build a correct request without trial and error.*

![An endpoint definition documenting its request body schema required headers and path and query parameters as one documented request shape](../images/spring-boot-microservices-a-to-z-request-documentation/1788501104005-288374122.png)

---

## 1. What is Request Documentation?

Request documentation covers everything an endpoint expects a caller to send such as the request body its headers and its parameters.

It is generated largely from the controller method's own parameter types and validation annotations.

Good request documentation tells a caller which fields are required which are optional and what shape each one takes.

> 💡 **Definition**
> 
> Request documentation is the part of generated API documentation describing an endpoint's expected inputs. This includes the request body schema path and query parameters and required headers. It is derived from controller method signatures and enriched through Bean Validation and schema annotations.

---

## 2. Why Request Documentation Matters

A caller who guesses at a request shape wastes time on failed attempts and confusing validation error responses.

Clear request documentation turns that guesswork into a straightforward first attempt that succeeds.

### What Clear Request Documentation Prevents

- Repeated failed calls caused by guessing at required fields
- Confusion between path parameters query parameters and body fields
- Ambiguity about which fields are truly required versus optional
- Support requests asking basic questions the documentation should already answer

---

## 3. Analogy: The Government Form

A government office hands out a blank form with clear field labels. Required fields are marked so an applicant fills it correctly the first time.

> 💡 **Analogy**
> 
> A well designed government form marks every required field clearly so an applicant does not need to call the office asking what to fill in. A poorly designed form leads to rejected submissions and repeated visits. Request documentation plays the same role for an API. A clear form of fields and requirements gets the request right on the first attempt.

![A government office handing out a blank form with required fields clearly marked letting an applicant fill it correctly on the first try](../images/spring-boot-microservices-a-to-z-request-documentation/1788501105071-646299122.png)

---

## 4. Core Concepts

Three pieces together give a caller a complete picture of what to send.

### 4.1 Body Schema And Required Fields

The request body's schema lists every field its type and whether Bean Validation marks it as required.

### 4.2 Example Values

An example payload shows a realistic filled in request giving a caller a concrete starting point rather than an abstract schema alone.

![Request documentation built from a body schema with field types required versus optional flags and an example payload producing a clear contract](../images/spring-boot-microservices-a-to-z-request-documentation/1788501105925-152318691.png)

---

## 5. How It Works

Request documentation is derived directly from the controller method's own signature.

1. The documentation library inspects the controller method's parameter types
2. The request body type is inferred from the RequestBody parameter
3. Bean Validation annotations such as NotNull are read to mark required fields
4. A schema is built with required fields flagged and rendered with a working try it out form

![A controller method signature having its request body type inferred and validation annotations read to build a schema rendered with a try it out form](../images/spring-boot-microservices-a-to-z-request-documentation/1788501106805-190257275.png)

---

## 6. Architecture & Components

Request documentation draws from several different sources on a controller method.

- The RequestBody parameter type providing the base schema structure
- Bean Validation annotations such as NotNull and Size marking constraints
- Parameter annotations documenting path and query parameters explicitly
- Schema annotations adding descriptions and example values to individual fields

| Source | Contributes |
|---|---|
| Request body type | Base field list and types |
| Bean Validation annotations | Required versus optional flags and constraints |
| Schema annotations | Descriptions and example values |

---

## 7. Setup & Configuration

No special configuration is required beyond the documentation library already generating the rest of the document.

**xml**

```xml
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.5.0</version>
</dependency>
```

Bean Validation must be on the classpath for constraint annotations to influence the generated required field flags.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A request DTO annotated with Bean Validation constraints documents itself automatically.

**java**

```java
public class CreateOrderRequest {

    @NotNull
    private Long customerId;

    @NotEmpty
    private List<OrderItem> items;

    @Schema(description = "Optional promotional code applied to the order", example = "SAVE10")
    private String promoCode;
}
```

The generated documentation marks customerId and items as required while promoCode is shown as optional with a helpful example.

**java**

```java
@PostMapping
public OrderResponse createOrder(@RequestBody @Valid CreateOrderRequest request) {
    return orderService.create(request);
}
```

---

## 9. Advanced Concepts

Complex request shapes with nested objects or arrays still render clearly with the right annotations.

### 9.1 Nested Object Documentation

A field whose type is another class renders as a nested schema letting a caller see the full structure without guessing at inner field names.

### 9.2 Array And Collection Fields

A List or array field renders with its item schema shown clearly so a caller knows exactly what each entry in the collection should look like.

![A nested request body rendering a nested object schema and an array field rendering with its item schema for full structure visibility](../images/spring-boot-microservices-a-to-z-request-documentation/1788501110872-687048283.png)

---

## 10. Practical / Real-World Usage

A mobile developer building a checkout flow shows request documentation preventing the usual trial and error cycle.

- A mobile developer opens the create order endpoint's documentation
- They read the documented request shape including required fields and examples
- They build the correct payload on their very first attempt
- No trial and error against the live API is needed to discover the correct shape

![A mobile developer reading the documented request shape building a correct payload on the first try with no trial and error against the API](../images/spring-boot-microservices-a-to-z-request-documentation/1788501111676-526996863.png)

---

## 11. Error Handling & Troubleshooting

Request documentation gaps usually mean a missing validation annotation or an undocumented parameter.

| Problem | Likely Cause | Fix |
|---|---|---|
| A required field shows as optional in the documentation | No Bean Validation annotation such as NotNull is present on the field | Add the appropriate constraint annotation to the field |
| A query parameter is missing from the documentation | The parameter lacks explicit documentation and was not inferred correctly | Add a Parameter annotation describing the query parameter explicitly |
| Example values look unrealistic or unhelpful | No example was set through a Schema annotation on the field | Add realistic example values through Schema annotations |
| Nested object fields do not appear in the schema | The nested class itself lacks any documented fields or annotations | Ensure the nested class's fields are public or have proper getters recognized by the scanner |

> **Note**
> 
> Bean Validation annotations serve two purposes at once. They enforce real runtime validation and they simultaneously drive the required field flags shown in generated documentation.

---

## 12. Testing Performance & Security

### Testing

Verify the generated schema marks the correct fields as required by comparing it against the actual validation behavior in a test.

### Performance

Request schema generation happens once during document generation and adds no runtime cost to actual request handling.

### Security

Avoid documenting internal or administrative only fields in a request schema exposed to external consumers.

---

## 13. Best Practices

- Apply Bean Validation constraints consistently so required fields are accurately documented
- Add realistic example values rather than leaving fields with only a bare type
- Document path and query parameters explicitly when their meaning is not obvious from the name alone
- Keep request DTOs focused on exactly what the endpoint needs rather than reusing internal entities directly
- Review generated request documentation as part of code review for new endpoints

### Key Takeaway

1. Request documentation describes an endpoint's expected body headers and parameters
2. Bean Validation annotations drive both real validation and required field flags in the docs
3. Example values and clear descriptions turn an abstract schema into an actionable guide
4. Well documented requests eliminate the trial and error a caller would otherwise need

