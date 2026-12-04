# Swagger

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-swagger

*Swagger is the toolset that grew up around API documentation years before OpenAPI became the name of the underlying specification it reads.*

![The name Swagger covering both the original specification that became OpenAPI and a tooling family including Swagger UI Editor and Codegen](../images/spring-boot-microservices-a-to-z-swagger/1788500625684-556015447.png)

---

## 1. What is Swagger?

Swagger began as both a specification format and a set of tools for describing and exploring REST APIs.

The specification part was donated to the OpenAPI Initiative and renamed OpenAPI starting at version three.

The Swagger name lives on today mainly as the tooling family such as Swagger UI Swagger Editor and Swagger Codegen that reads OpenAPI documents.

> 💡 **Definition**
> 
> Swagger today refers to a family of tools built around the OpenAPI specification rather than the specification itself. Swagger UI renders an interactive documentation page from an OpenAPI document. Swagger Editor and Swagger Codegen provide authoring and client generation built on the same underlying format.

---

## 2. Why Swagger Matters

A specification document alone is only machine readable text without a tool to render it usefully for a human.

Swagger UI turned that raw document into the interactive try it out page most developers picture when they hear the word Swagger.

### What Swagger Tooling Provides

- An interactive documentation page a developer can browse and test directly
- An editor for authoring and validating an OpenAPI document by hand when needed
- A code generator producing client libraries in many languages from the same document
- A familiar consistent experience shared across countless APIs in the industry

---

## 3. Analogy: The Car Brand And Its Models

A car brand is instantly recognized by name even though it produces several distinct models under that same name.

> 💡 **Analogy**
> 
> A well known car brand does not sell just one product. It sells several distinct models that all carry the same recognizable brand name. Swagger works the same way today. Swagger UI Swagger Editor and Swagger Codegen are distinct tools that all carry the Swagger name while working from the OpenAPI standard underneath.

![A car brand producing two distinct models both instantly recognized by the same brand name](../images/spring-boot-microservices-a-to-z-swagger/1788500626724-23029762.png)

---

## 4. Core Concepts

Three tools make up the core of what most developers mean when they say Swagger today.

### 4.1 Swagger UI

Swagger UI renders an OpenAPI document as an interactive page letting a developer browse endpoints and send real test requests.

### 4.2 Swagger Editor And Codegen

Swagger Editor provides a live authoring and validation environment for an OpenAPI document while Swagger Codegen turns that same document into generated client or server code.

![Swagger tooling made of Swagger UI rendering docs Swagger Editor authoring specs and Swagger Codegen building clients all reading an OpenAPI document](../images/spring-boot-microservices-a-to-z-swagger/1788500627553-750012075.png)

---

## 5. How It Works

In a Spring Boot project Swagger UI is typically wired up automatically through a documentation library.

1. The Spring Boot application runs and springdoc generates an OpenAPI document
2. Swagger UI is served automatically at a fixed path bundled with the same library
3. A developer opens that path in a browser
4. Endpoints can be tried directly from the page without any separate API client tool

![A Spring Boot app generating an OpenAPI document serving Swagger UI at a fixed path where a developer opens it and tries an endpoint directly](../images/spring-boot-microservices-a-to-z-swagger/1788500628328-846562042.png)

---

## 6. Architecture & Components

Swagger UI itself is a static single page application that fetches and renders whatever OpenAPI document it is pointed at.

- A bundled JavaScript application rendering the specification visually
- A configured URL pointing at the live OpenAPI document to render
- Built in request execution letting a user send real HTTP calls from the page
- An authorize flow supporting API key or bearer token entry for protected endpoints

| Tool | Purpose |
|---|---|
| Swagger UI | Interactive documentation and manual testing page |
| Swagger Editor | Live authoring and validation of an OpenAPI document |
| Swagger Codegen | Generates client or server code from an OpenAPI document |

---

## 7. Setup & Configuration

The springdoc starter dependency bundles both OpenAPI document generation and Swagger UI in one package.

**xml**

```xml
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.5.0</version>
</dependency>
```

The UI path and underlying document path can both be customized through configuration properties.

**yaml**

```yaml
springdoc:
  swagger-ui:
    path: /swagger-ui.html
  api-docs:
    path: /v3/api-docs
```

---

## 8. Basic Implementation

No dedicated Swagger annotations are required for a basic endpoint to appear correctly in the rendered page.

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController {

    @GetMapping("/{id}")
    public OrderResponse getOrder(@PathVariable Long id) {
        return orderService.findById(id);
    }
}
```

This endpoint appears automatically in Swagger UI complete with a working try it out button once the application starts.

---

## 9. Advanced Concepts

Swagger UI's authorize flow makes testing protected endpoints practical directly from the browser.

### 9.1 Authorize Button For Secured Endpoints

Once a security scheme is declared Swagger UI shows an authorize button letting a developer enter a token once and have it applied to every subsequent request from the page.

### 9.2 Customizing The UI

Swagger UI supports theming and layout options through configuration letting a team match the page to their branding or preferred layout.

![A security scheme configured showing an authorize button where a token entered once is carried by every subsequent try it out request](../images/spring-boot-microservices-a-to-z-swagger/1788500629042-120302084.png)

---

## 10. Practical / Real-World Usage

A new engineer onboarding onto an existing service shows Swagger UI's value in the first day on a team.

- A new engineer joins the team and opens the service's Swagger UI page
- They explore every available endpoint visually without reading controller source code
- They try a real call directly from the browser to see an actual response
- They become productive integrating with the service within their first day

![A new engineer opening Swagger UI exploring endpoints and trying a real call becoming productive within the first day](../images/spring-boot-microservices-a-to-z-swagger/1788500629746-171074024.png)

---

## 11. Error Handling & Troubleshooting

Most Swagger UI issues involve the page failing to load or requests failing due to missing authorization.

| Problem | Likely Cause | Fix |
|---|---|---|
| Swagger UI page shows a blank screen | The underlying OpenAPI document URL configured in the UI is unreachable | Verify the api-docs path resolves correctly before checking the UI itself |
| Try it out calls fail with unauthorized | No security scheme was declared or the authorize button token was never entered | Declare the security scheme and authorize before testing protected endpoints |
| Some endpoints never appear on the page | Those controllers sit outside the package the documentation library scans | Confirm the scanning configuration covers every controller package |
| The UI loads an outdated set of endpoints | A stale build is being served instead of the current deployment | Redeploy and verify the served version matches the latest code |

> **Note**
> 
> Swagger UI only renders whatever OpenAPI document it is pointed at. A problem that looks like a UI bug is very often a problem with the underlying generated document instead.

---

## 12. Testing Performance & Security

### Testing

Use Swagger UI during manual exploratory testing but rely on automated tests for anything that needs to run repeatedly.

### Performance

Swagger UI is a lightweight static page so it adds negligible load beyond serving the underlying document it renders.

### Security

Disable or restrict Swagger UI in production since an exposed try it out page against real data is a meaningful attack surface.

---

## 13. Best Practices

- Keep Swagger UI available in development and staging for fast manual exploration
- Restrict or disable Swagger UI access in production environments
- Declare accurate security schemes so the authorize flow reflects real requirements
- Use Swagger Codegen output as a starting point rather than hand editing generated code
- Treat a broken Swagger UI page as a signal to check the underlying OpenAPI document first

### Key Takeaway

1. Swagger today refers to a tooling family built around the OpenAPI specification
2. Swagger UI renders an interactive documentation and testing page from an OpenAPI document
3. Swagger Editor and Codegen support authoring and client generation on the same format
4. Production access to Swagger UI should be restricted since it exposes a live testing surface

