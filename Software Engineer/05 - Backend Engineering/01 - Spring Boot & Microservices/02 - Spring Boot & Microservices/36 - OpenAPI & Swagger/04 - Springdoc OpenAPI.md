# Springdoc OpenAPI

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-springdoc-openapi

*Springdoc OpenAPI is the library that generates an OpenAPI document from a running Spring Boot application by inspecting its mapped endpoints directly.*

![A Spring Boot application scanned by the springdoc-openapi library building an OpenAPI bean and serving both the document and the UI](../images/spring-boot-microservices-a-to-z-springdoc-openapi/1788500722584-102535865.png)

---

## 1. What is Springdoc OpenAPI?

Springdoc OpenAPI is a Java library that generates an OpenAPI document directly from a Spring Boot application's mapped controllers.

It inspects Spring's own RequestMappingHandlerMapping infrastructure rather than requiring a separate manually maintained specification file.

It also bundles Swagger UI so the generated document is immediately browsable without any extra setup.

> 💡 **Definition**
> 
> Springdoc OpenAPI is a library that builds an OpenAPI document by reflecting over a Spring application's controllers request mappings and model classes at runtime. It requires no annotations for basic endpoints to appear correctly. Optional annotations let a team enrich the generated document with descriptions examples and additional metadata.

---

## 2. Why Springdoc OpenAPI Matters

Manually maintaining a separate OpenAPI YAML file alongside a Spring codebase means every controller change requires a matching manual edit.

Springdoc removes that duplication entirely by deriving the document from the same source of truth as the running application.

### What Springdoc Eliminates

- A hand maintained specification file that must be kept in sync manually
- Duplicate effort describing types that Spring's own reflection can already read
- A separate deployment step just to publish documentation
- Drift between what is documented and what the application really does

---

## 3. Analogy: The Court Reporter

A court reporter listens to every proceeding and transcribes it automatically. Nobody writes the transcript by hand afterward.

> 💡 **Analogy**
> 
> A courtroom does not rely on someone remembering and writing up what was said after the fact. A court reporter transcribes everything as it happens producing an accurate record with no manual reconstruction. Springdoc plays the same role for an API. It listens to the application's real mapped endpoints and produces the document automatically as the application runs.

![A court reporter listening to every proceeding and transcribing it automatically producing an accurate record without manual effort](../images/spring-boot-microservices-a-to-z-springdoc-openapi/1788500724119-555095133.png)

---

## 4. Core Concepts

Springdoc combines automatic detection with an optional annotation layer for finer control.

### 4.1 Automatic Detection

Every mapped endpoint parameter and return type is discovered automatically through reflection with no annotations required.

### 4.2 Enrichment Annotations

Annotations such as Operation Parameter and Schema let a team add descriptions examples and constraints beyond what reflection alone can infer.

![Springdoc annotations including Operation Parameter and Schema all enriching the metadata that was auto detected](../images/spring-boot-microservices-a-to-z-springdoc-openapi/1788500725150-501968036.png)

---

## 5. How It Works

Springdoc builds its document once the application context has fully started.

1. The application context refreshes and springdoc inspects every mapped handler
2. Parameter and return types are read through reflection
3. Any explicit annotations present on controllers or models are merged into that reflected metadata
4. The resulting document is cached and served on request through the configured api-docs path

![The application context refreshing springdoc inspecting mapped handlers reading types merging annotations and caching the resulting document for serving](../images/spring-boot-microservices-a-to-z-springdoc-openapi/1788500726118-655000646.png)

---

## 6. Architecture & Components

Springdoc layers on top of Spring MVC or WebFlux without requiring any change to how controllers are written.

- An OpenApiResourceController serving the generated document itself
- A reflection based scanner reading Spring's handler mapping metadata
- An optional annotation layer for descriptions examples and schema refinement
- A bundled Swagger UI static resource serving the interactive page

| Dependency Artifact | Provides |
|---|---|
| springdoc-openapi-starter-webmvc-ui | Document generation plus Swagger UI for Spring MVC |
| springdoc-openapi-starter-webflux-ui | The same for reactive Spring WebFlux applications |

---

## 7. Setup & Configuration

A single starter dependency is normally enough to get both document generation and Swagger UI working.

**xml**

```xml
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.5.0</version>
</dependency>
```

Package scanning and path customization are controlled through configuration properties.

**yaml**

```yaml
springdoc:
  packages-to-scan: com.example.orders.api
  paths-to-match: /orders/**
  api-docs:
    path: /v3/api-docs
```

---

## 8. Basic Implementation

Annotations enrich an endpoint's documentation without changing its actual behavior.

**java**

```java
@Operation(summary = "Fetch an order by id", description = "Returns the order matching the given identifier")
@GetMapping("/{id}")
public OrderResponse getOrder(
        @Parameter(description = "The order identifier") @PathVariable Long id) {
    return orderService.findById(id);
}
```

A model class can carry Schema annotations describing individual fields more precisely than the raw type alone conveys.

**java**

```java
public class OrderResponse {

    @Schema(description = "Unique order identifier", example = "1024")
    private Long id;

    @Schema(description = "Current order status", example = "SHIPPED")
    private String status;
}
```

---

## 9. Advanced Concepts

Larger applications often need to split one giant document into logical groupings.

### 9.1 API Grouping

A GroupedOpenApi bean can split a large application's endpoints into separate documents such as a public group and an internal group each with its own dedicated page.

### 9.2 Customizing The Generated Document

An OpenApiCustomizer bean can programmatically modify the generated document adding global metadata that annotations alone cannot easily express.

![A multi module application split into a public API group and an internal API group each producing its own separate documentation page](../images/spring-boot-microservices-a-to-z-springdoc-openapi/1788500727102-185865168.png)

---

## 10. Practical / Real-World Usage

An order service shows springdoc turning a normal controller into onboarding ready documentation with minimal extra effort.

- OrderController is deployed and its endpoints are auto detected on startup with zero extra code
- Key fields and operations receive targeted annotations for extra clarity
- A new team member reads the generated documentation instead of the controller source
- They integrate correctly on their first attempt using only what the documentation shows

![OrderController auto detected on startup with key fields annotated letting a new team member read the docs and integrate correctly on the first try](../images/spring-boot-microservices-a-to-z-springdoc-openapi/1788500727981-301242324.png)

---

## 11. Error Handling & Troubleshooting

Springdoc problems usually come from scanning configuration or a startup failure caused by an ambiguous mapping.

| Problem | Likely Cause | Fix |
|---|---|---|
| No endpoints appear in the generated document | packages-to-scan or paths-to-match excludes the controller's package or path | Adjust scanning configuration to include the intended controllers |
| Application fails to start after adding springdoc | A version mismatch exists between springdoc and the Spring Boot version in use | Align the springdoc version with the current Spring Boot version |
| Generated schema is missing field descriptions | Model classes lack Schema annotations on their fields | Add Schema annotations with clear descriptions to important fields |
| Multiple groups show overlapping endpoints unexpectedly | GroupedOpenApi path patterns overlap between groups | Tighten each group's path pattern to avoid overlapping matches |

> **Note**
> 
> Springdoc reads live application metadata at request time by default. A change to a controller is reflected in the generated document on the very next restart with no separate regeneration step needed.

---

## 12. Testing Performance & Security

### Testing

Assert the generated document at v3 api-docs contains expected paths and schemas as part of an automated build check.

### Performance

Document generation happens once per application context and is cached afterward so it adds negligible ongoing cost.

### Security

Restrict scanning to intended packages so internal or administrative endpoints do not accidentally appear in a public facing document.

---

## 13. Best Practices

- Scope packages-to-scan deliberately rather than scanning the entire application by default
- Add Operation and Schema annotations to endpoints and fields that need extra clarity
- Split large applications into logical groups using GroupedOpenApi
- Keep the springdoc version aligned with the Spring Boot version to avoid startup issues
- Treat the generated document as the real contract and fix code rather than papering over gaps with extra annotations

### Key Takeaway

1. Springdoc OpenAPI generates a document directly from a Spring application's real mapped endpoints
2. Automatic detection covers the basics while annotations enrich descriptions and examples
3. GroupedOpenApi and customizer beans support larger applications with multiple logical API surfaces
4. Because generation reads live metadata the document naturally stays in sync with the deployed code

