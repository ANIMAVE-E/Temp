# Jackson Configuration

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-jackson-configuration

*Jackson Configuration is how you tune the way Spring Boot converts Java objects to JSON and back. This happens either through simple properties or through a fully custom ObjectMapper bean.*

![Jackson configuration through properties file config bean and annotations](../images/spring-boot-microservices-a-to-z-jackson-configuration/1787222205757-550646656.png)

---

## 1. What is Jackson Configuration?

Jackson Configuration refers to the settings that control how Spring Boot's ObjectMapper behaves globally. This includes things like naming strategy date formatting and how unknown JSON fields are treated.

Spring Boot picks sensible defaults so Jackson works out of the box. Almost every real project needs to override at least a few of these defaults to match its API conventions though.

Configuration can happen in application.properties for simple cases or through a Jackson2ObjectMapperBuilderCustomizer bean for programmatic fine grained control.

> 💡 **Definition**
> 
> Jackson Configuration is the set of global settings either property based or bean based that change how the shared ObjectMapper serializes and deserializes JSON across the whole application.

---

## 2. Why Jackson Configuration Matters

Without global configuration you would need to repeat the same annotations on every single DTO field across your codebase. This is repetitive and easy to get inconsistent.

### What global configuration gives you

- One consistent naming convention across every API response
- One consistent date and time format across every endpoint
- Control over whether unknown JSON fields cause errors or are ignored
- Less repetition since you configure once instead of per field
- A single place to change behavior when API conventions evolve

---

## 3. Analogy: The Camera Settings Menu

Think of Jackson Configuration like a camera's settings menu. The camera works fine with defaults. The settings menu lets you adjust things like exposure and format once though so every photo you take afterward follows the same rules.

> 💡 **Analogy**
> 
> Just like adjusting a camera's global settings changes every future photo without touching each photo individually Jackson configuration changes every future JSON response without touching each DTO.

![Jackson configuration analogy as a camera settings menu](../images/spring-boot-microservices-a-to-z-jackson-configuration/1787222206567-514026369.png)

---

## 4. Core Concepts

A small set of properties covers most global Jackson configuration needs.

- property-naming-strategy changes how field names appear in JSON such as SNAKE_CASE
- date-format sets the default pattern for date and time serialization
- default-property-inclusion controls whether null or empty fields appear
- fail-on-unknown-properties controls strictness during deserialization

![Core Jackson configuration properties naming strategy date format unknown properties](../images/spring-boot-microservices-a-to-z-jackson-configuration/1787222207267-482888276.png)

---

## 5. How It Works

Spring Boot reads Jackson related properties from application.properties or application.yml during startup. It applies them to the auto configured ObjectMapper bean before it is used anywhere.

This means every controller every message converter and every manual ObjectMapper injection automatically picks up the same global settings with no extra wiring needed.

![application.properties flowing through Spring Boot autoconfiguration into a customized ObjectMapper](../images/spring-boot-microservices-a-to-z-jackson-configuration/1787222208154-414349386.png)

---

## 6. Architecture & Components

Behind the simple properties Spring Boot uses a builder pattern to construct the ObjectMapper. This is what makes deep customization possible.

- JacksonProperties binds values from application.properties
- Jackson2ObjectMapperBuilder assembles the ObjectMapper step by step
- Jackson2ObjectMapperBuilderCustomizer beans can hook into that builder
- The final ObjectMapper bean is shared across the whole application

![Jackson2ObjectMapperBuilderCustomizer enabling fine grained bean tuning](../images/spring-boot-microservices-a-to-z-jackson-configuration/1787222208934-760030010.png)

---

## 7. Setup & Configuration

The simplest way to configure Jackson globally is through application.properties.

**properties**

```properties
spring.jackson.property-naming-strategy=SNAKE_CASE
spring.jackson.default-property-inclusion=non_null
spring.jackson.deserialization.fail-on-unknown-properties=false
spring.jackson.date-format=yyyy-MM-dd'T'HH:mm:ss
```

---

## 8. Basic Implementation

For control that properties alone cannot express define a customizer bean.

**java**

```java
@Configuration
public class JacksonConfig { @Bean public Jackson2ObjectMapperBuilderCustomizer customizer() { return builder -> { builder.simpleDateFormat("yyyy-MM-dd"); builder.modules(new JavaTimeModule()); }; }
}
```

---

## 9. Advanced Concepts

For complete control you can define your own ObjectMapper bean directly and mark it as @Primary replacing Spring Boot's auto configured one entirely. This is powerful but it means you lose the sensible defaults Spring Boot normally provides.

You can also register custom modules for project specific types or plug in custom serializers and deserializers through SimpleModule for types Jackson does not handle well by default.

---

## 10. Practical / Real-World Usage

A very common real world setup is enforcing snake_case JSON everywhere while keeping Java code in camelCase. Frontend and backend teams then agree on one convention without scattering @JsonProperty annotations across every DTO.

![Global naming strategy avoiding per field annotations for a snake_case API contract](../images/spring-boot-microservices-a-to-z-jackson-configuration/1787222209597-522110006.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Custom ObjectMapper not applied | A manually created ObjectMapper bean is not marked Primary | Add @Primary or use a customizer bean instead |
| Naming strategy ignored on one field | A JsonProperty annotation overrides the global strategy on that field | Remove the field level annotation if global naming is intended |
| Date format still wrong after config | JavaTimeModule not registered for java.time types | Register JavaTimeModule through a customizer bean |
| Unknown property errors in tests | fail-on-unknown-properties left at its default true value | Set spring.jackson.deserialization.fail-on-unknown-properties=false |

> **Note**
> 
> Field level annotations like JsonProperty always take priority over global configuration since they are more specific.

---

## 12. Testing, Performance & Security

### Testing

Test global configuration by serializing a sample object with the actual application context loaded. Confirm the naming strategy and date format appear as expected in the output JSON.

### Performance

Global configuration has no meaningful performance cost since it is applied once at startup when the ObjectMapper bean is built and not on every request.

### Security

Keep default-property-inclusion and field visibility settings tight enough that internal or sensitive fields never leak into JSON responses by accident.

---

## 13. Best Practices

- Prefer application.properties for simple project wide settings
- Use a customizer bean instead of replacing the ObjectMapper entirely
- Pick one naming strategy for the whole API and stick to it
- Document the chosen date and time format for API consumers
- Reserve field level annotations for genuine field specific exceptions

### Key Takeaway

1. Jackson Configuration controls ObjectMapper behavior across the whole app
2. Simple properties cover naming dates and inclusion rules
3. Jackson2ObjectMapperBuilderCustomizer gives fine grained programmatic control
4. Global consistency beats scattering annotations across every DTO

