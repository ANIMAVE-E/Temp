# API Metadata

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-api-metadata

*API metadata is the descriptive information at the top of an OpenAPI document that tells a reader what the API is who owns it and where to reach it.*

![An OpenAPI bean holding an info block with title version contact license and a server list all rendered at the top of Swagger UI](../images/spring-boot-microservices-a-to-z-api-metadata/1788500938202-105680658.png)

---

## 1. What is API Metadata?

API metadata is the set of descriptive fields in an OpenAPI document's info block such as title version description contact and license.

It also includes the server list describing which base URLs the API is reachable at across environments.

None of this metadata changes how the API behaves at runtime. It shapes how a reader understands and trusts the document.

> 💡 **Definition**
> 
> API metadata is the descriptive information carried in an OpenAPI document's info and servers sections. It includes the API's title version description contact details license and the list of base URLs it can be reached at. This information appears prominently at the top of Swagger UI before any endpoint detail.

---

## 2. Why API Metadata Matters

A consumer landing on unfamiliar documentation needs quick answers to basic questions like which version this is and who to contact about it.

Missing or generic metadata makes an API feel unfinished and untrustworthy even when the underlying endpoints are solid.

### What Good Metadata Provides

- Immediate clarity on which version of the API a consumer is looking at
- A clear point of contact for questions or reported issues
- License information clarifying how the API may be used
- A ready list of base URLs across environments without needing to ask separately

---

## 3. Analogy: The Book Title Page

A published book's title page lists the author and edition number. A reader trusts the source before reading a single chapter.

> 💡 **Analogy**
> 
> A book without a title page feels unfinished even if the chapters inside are well written. A title page listing the author and edition gives a reader confidence in the source before they even start reading. API metadata plays the same role. It gives a consumer confidence in the document before they explore a single endpoint.

![A published book's title page listing the author and edition number giving the reader trust in the source](../images/spring-boot-microservices-a-to-z-api-metadata/1788500939321-373417881.png)

---

## 4. Core Concepts

Some metadata fields are required by the OpenAPI specification while others are optional but strongly recommended.

### 4.1 Required Fields

Title and version are the only fields the OpenAPI specification strictly requires for a document to be valid.

### 4.2 Recommended Optional Fields

Description contact and license are optional but they turn a bare minimal document into one a consumer can trust and act on.

![Metadata fields split between required title and version producing a minimal valid document and optional description contact and license producing a richer document](../images/spring-boot-microservices-a-to-z-api-metadata/1788500940096-36919153.png)

---

## 5. How It Works

Metadata is set once on an OpenAPI bean and merged automatically into the generated document.

1. A configuration class defines an OpenAPI bean with info fields set programmatically
2. Springdoc merges that bean with the automatically generated paths and schemas
3. The complete document combining both is produced on request
4. Swagger UI renders the metadata prominently at the top of the page above every endpoint

![An OpenAPI bean with info fields set programmatically merged with generated paths and schemas producing a complete document rendered at the top of the UI](../images/spring-boot-microservices-a-to-z-api-metadata/1788500940851-287371531.png)

---

## 6. Architecture & Components

Metadata configuration is a small isolated piece of the overall document generation pipeline.

- The info object holding title version description contact and license
- The servers array listing every reachable base URL with a short description
- An externalDocs field linking out to a fuller reference document when needed
- A single configuration bean that centralizes all of this rather than scattering it across controllers

| Field | Required |
|---|---|
| title | Yes |
| version | Yes |
| description contact license | No but recommended |

---

## 7. Setup & Configuration

Metadata is typically set through a single OpenAPI bean rather than scattered across many controllers.

**java**

```java
@Bean
public OpenAPI orderServiceOpenApi() {
    return new OpenAPI()
        .info(new Info()
            .title("Order Service API")
            .version("1.2.0")
            .description("Endpoints for managing customer orders")
            .contact(new Contact().name("Platform Team").email("platform@example.com"))
            .license(new License().name("Apache 2.0").url("https://www.apache.org/licenses/LICENSE-2.0")));
}
```

This one bean sets everything a consumer sees at the top of the rendered documentation page.

---

## 8. Basic Implementation

Basic properties can also be set through configuration instead of Java code for simple cases.

**yaml**

```yaml
springdoc:
  swagger-ui:
    path: /swagger-ui.html
spring:
  application:
    name: order-service
```

For anything beyond a title and version the OpenAPI bean approach gives more complete control over every metadata field.

**java**

```java
@Bean
public OpenAPI minimalOpenApi() {
    return new OpenAPI().info(new Info().title("Order Service API").version("1.0"));
}
```

---

## 9. Advanced Concepts

The servers list becomes especially useful once an API is deployed across multiple environments.

### 9.1 Multiple Server Entries

Listing development staging and production servers together lets a consumer switch base URLs directly inside Swagger UI without editing configuration.

### 9.2 External Documentation Links

The externalDocs field links out to a fuller guide or architecture document for consumers who need more context than the API reference alone provides.

![Development staging and production server entries all appearing together in a server dropdown inside Swagger UI](../images/spring-boot-microservices-a-to-z-api-metadata/1788500941546-81273476.png)

---

## 10. Practical / Real-World Usage

An external partner integrating with an order service shows metadata answering questions before they need to be asked.

- A partner team opens the order service's documentation for the first time
- They read the contact and license information in the metadata section
- They immediately know which team owns the API and how it may be used
- They contact the right team directly instead of guessing who to reach out to

![An external partner team reading contact and license metadata knowing who owns the API and contacting the right team directly](../images/spring-boot-microservices-a-to-z-api-metadata/1788500942246-286291013.png)

---

## 11. Error Handling & Troubleshooting

Metadata problems are rarely functional bugs but they still hurt the consumer experience meaningfully.

| Problem | Likely Cause | Fix |
|---|---|---|
| Documentation shows a generic placeholder title | No custom OpenAPI bean was defined to override the default | Define an OpenAPI bean setting a clear title and description |
| Version shown does not match the deployed release | The version field is hardcoded and forgotten during releases | Bind the version field to a build property updated automatically per release |
| Consumers cannot find who to contact about the API | The contact field was left empty | Set a contact name and email on the info block |
| Server dropdown shows an unreachable URL | A server entry was left pointing at a decommissioned environment | Review and prune the servers list as environments change |

> **Note**
> 
> A version field that never changes across real releases quietly becomes useless. Tie it to the build process rather than a manually typed constant.

---

## 12. Testing Performance & Security

### Testing

Assert the generated document's info block contains the expected title and version as part of a build pipeline check.

### Performance

Metadata fields add negligible size to the generated document and have no measurable runtime performance impact.

### Security

Avoid listing internal only server URLs in a document that might be shared externally.

---

## 13. Best Practices

- Set title version description contact and license through one dedicated OpenAPI bean
- Bind the version field to the actual build or release process instead of a static string
- List only server URLs relevant to the document's intended audience
- Keep contact information current as team ownership changes over time
- Use externalDocs to point at deeper guides rather than cramming everything into the description

### Key Takeaway

1. API metadata is the descriptive info and servers content at the top of an OpenAPI document
2. Title and version are required while description contact and license are strongly recommended
3. A single OpenAPI bean is the cleanest place to centralize all of this metadata
4. Accurate metadata builds consumer trust even before they explore a single endpoint

