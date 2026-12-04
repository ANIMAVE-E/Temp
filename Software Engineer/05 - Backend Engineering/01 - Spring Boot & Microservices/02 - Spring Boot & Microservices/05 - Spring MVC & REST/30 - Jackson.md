# Jackson

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-jackson

*Jackson is the JSON library that Spring Boot uses under the hood to convert Java objects into JSON and JSON back into Java objects. It powers almost every REST API you build with Spring.*

![Jackson overview showing serialization and deserialization](../images/spring-boot-microservices-a-to-z-jackson/1787222210313-291489369.png)

---

## 1. What is Jackson?

Jackson is a Java library for working with JSON. It has three core jobs. It reads JSON into Java objects writes Java objects out as JSON and lets you tune how that conversion happens through annotations and configuration.

Spring Boot ships with Jackson as its default JSON engine. As soon as you add spring-boot-starter-web to your project Jackson comes along with it and Spring wires up an ObjectMapper bean for you automatically.

You rarely call Jackson directly in everyday controller code. Spring MVC uses Jackson behind the scenes whenever a controller method returns an object that needs to become a JSON response or accepts a request body that needs to become a Java object.

> 💡 **Definition**
> 
> Jackson is the JSON processing library Spring Boot uses by default to convert between Java objects and JSON. It is centered around a class called ObjectMapper.

---

## 2. Why Jackson Matters

Every REST API exchanges data as JSON over HTTP. Without a library like Jackson you would have to manually parse JSON strings and build them field by field which is slow and error prone.

### What Jackson gives you

- Automatic conversion between Java objects and JSON with no manual parsing
- Annotations to control field names ignored fields and date formats
- Support for complex types like nested objects lists and maps
- Good performance since it is a mature and heavily optimized library
- Extensibility through custom serializers and modules

---

## 3. Analogy: The Universal Translator

Think of Jackson as a universal translator that sits between your Java application and the outside world. Your application speaks Java objects and the outside world speaks JSON text. Jackson translates in both directions without you writing the translation rules by hand.

> 💡 **Analogy**
> 
> Jackson is like an interpreter at a conference who converts a speaker's words into another language on the fly and converts the audience's questions back. Both sides can talk without knowing each other's language.

![Jackson analogy as a universal translator engine](../images/spring-boot-microservices-a-to-z-jackson/1787222210997-509194291.png)

---

## 4. Core Concepts

A handful of annotations cover most day to day Jackson usage in a Spring Boot project.

- @JsonProperty renames a Java field to a different JSON key
- @JsonIgnore excludes a field from JSON output completely
- @JsonFormat controls how dates and times are formatted
- @JsonInclude controls whether null or empty fields are included
- @JsonCreator marks a constructor used during deserialization

![Jackson core annotations JsonProperty JsonIgnore JsonFormat](../images/spring-boot-microservices-a-to-z-jackson/1787222211853-729963237.png)

---

## 5. How It Works

Spring Boot auto configures a single ObjectMapper bean when Jackson is on the classpath. This bean is injectable anywhere you need it and Spring MVC uses it internally through message converters for every JSON request and response.

When a controller returns an object Spring MVC passes it to Jackson's ObjectMapper which walks the object's fields using reflection and writes out matching JSON. When a request body arrives the reverse happens and JSON text is read and mapped onto a new Java object.

![ObjectMapper auto configured as a Spring bean](../images/spring-boot-microservices-a-to-z-jackson/1787222212682-167763599.png)

---

## 6. Architecture & Components

Jackson is organized as a set of modules on top of a core streaming API. Spring Boot activates useful modules automatically based on what is on the classpath.

- jackson-databind provides the ObjectMapper and object binding
- jackson-core provides low level JSON parsing and generation
- jackson-datatype-jsr310 adds support for java.time types through JavaTimeModule
- Custom modules can be registered to handle project specific types

![JavaTimeModule registered automatically for LocalDate and LocalDateTime](../images/spring-boot-microservices-a-to-z-jackson/1787222213398-600033049.png)

---

## 7. Setup & Configuration

Jackson needs no extra setup for basic use since spring-boot-starter-web already includes it. You can still customize its behavior through application properties or a configuration bean.

**properties**

```properties
spring.jackson.property-naming-strategy=SNAKE_CASE
spring.jackson.default-property-inclusion=non_null
spring.jackson.date-format=yyyy-MM-dd
```

---

## 8. Basic Implementation

A plain Java class with getters and setters is enough for Jackson to serialize it as JSON. No annotations are required for the simple case.

**java**

```java
public class Product { private Long id; private String name; private Double price; // getters and setters
} @GetMapping("/products/{id}")
public Product getProduct(@PathVariable Long id) { return productService.findById(id);
}
```

---

## 9. Advanced Concepts

For fine grained control you can define a custom ObjectMapper bean that overrides Spring Boot's default register custom modules or write your own serializers and deserializers for types that need special handling.

Jackson also supports polymorphic type handling through @JsonTypeInfo and @JsonSubTypes. This is useful when a JSON field can represent one of several possible Java subclasses.

---

## 10. Practical / Real-World Usage

A common real world need is exposing a Java field under a different JSON key for example keeping camelCase in Java while the API contract uses snake_case for JSON. @JsonProperty solves this cleanly without renaming the Java field itself.

![JsonProperty renaming a Java field to a different JSON key](../images/spring-boot-microservices-a-to-z-jackson/1787222214098-943376334.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| HttpMessageNotReadableException | Malformed or unexpected JSON in request body | Check the request payload against the expected DTO shape |
| UnrecognizedPropertyException | JSON has a field not present in the Java class | Add the field or ignore unknown fields globally |
| InvalidFormatException | JSON value type does not match the field type | Check date formats and numeric types in the payload |
| Empty JSON output for a field | Missing getter or field marked JsonIgnore | Add a getter or remove the JsonIgnore annotation |

> **Note**
> 
> Enabling spring.jackson.deserialization.fail-on-unknown-properties=false lets your API accept extra fields in a request body without throwing an error.

---

## 12. Testing, Performance & Security

### Testing

Use ObjectMapper directly in unit tests to check that a class serializes to the expected JSON string. Confirm a JSON string also deserializes back into the expected object.

### Performance

Jackson is fast for typical payload sizes. Reuse a single ObjectMapper instance instead of creating new ones repeatedly since ObjectMapper is thread safe and expensive to construct.

### Security

Avoid enabling polymorphic deserialization with untrusted input without restricting allowed types. It can open the door to deserialization based attacks otherwise.

---

## 13. Best Practices

- Use DTOs instead of exposing entity classes directly through Jackson
- Prefer @JsonInclude(NON_NULL) to keep API responses clean
- Keep date and time formatting consistent across the whole API
- Avoid exposing sensitive fields by using @JsonIgnore or a dedicated DTO
- Reuse the shared ObjectMapper bean rather than creating new instances

### Key Takeaway

1. Jackson is the default JSON engine behind Spring Boot's REST support
2. ObjectMapper is auto configured and injectable anywhere
3. Annotations like JsonProperty and JsonIgnore give fine grained control
4. Use DTOs and consistent formatting to keep APIs clean and safe

