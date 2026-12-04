# Swagger UI

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-swagger-ui

*Swagger UI is the interactive browser page that turns a static OpenAPI document into something a person can explore and click through directly.*

![A browser opening the Swagger UI path fetching the OpenAPI document and rendering endpoints as an expandable tree with a try it out button](../images/spring-boot-microservices-a-to-z-swagger-ui/1788500833222-105944054.png)

---

## 1. What is Swagger UI?

Swagger UI is a single page web application that renders an OpenAPI document as a browsable interactive page.

It groups endpoints by tag lets a user expand each one for full request and response detail and can send real requests directly from the browser.

In a Spring Boot project it usually ships bundled with the same library that generates the OpenAPI document itself.

> 💡 **Definition**
> 
> Swagger UI is a static JavaScript application that fetches an OpenAPI document and renders it as an interactive page. A user can browse every endpoint view its request and response shapes and send a real test request without leaving the browser. It requires no separate server side code beyond serving the document it points at.

---

## 2. Why Swagger UI Matters

A raw JSON specification document is precise but unreadable to most people without tooling to render it.

Swagger UI turns that same document into something a non technical stakeholder or a new engineer can browse comfortably in minutes.

### What Swagger UI Provides

- A readable browsable view of every endpoint without needing to parse raw JSON
- A working try it out flow for sending real test requests directly from the page
- A models section showing shared schemas without repeating them per endpoint
- A consistent familiar layout shared across countless APIs in the industry

---

## 3. Analogy: The Car Showroom Test Drive

A showroom lets a customer sit inside a car and take it for a test drive. A brochure alone could never give the same confidence.

> 💡 **Analogy**
> 
> A car brochure describes specifications on paper but a showroom lets a customer sit inside and take a real test drive before buying. Swagger UI gives an API the same kind of hands on experience. A developer does not just read about an endpoint on paper. They send a real request and see a real response before writing any integration code.

![A car showroom where a customer sits inside a car and takes a test drive becoming confident before buying](../images/spring-boot-microservices-a-to-z-swagger-ui/1788500835450-906224170.png)

---

## 4. Core Concepts

Swagger UI's page is organized into a few consistent sections regardless of which API it renders.

### 4.1 Endpoint List And Models

Endpoints are grouped by tag and expandable for full detail while a separate models section shows every shared schema once.

### 4.2 Authorize Section

A dedicated authorize section lets a user enter credentials once and have them applied automatically to every subsequent try it out request.

![A Swagger UI page split into an endpoint list section a models section and an authorize section each supporting a different exploration task](../images/spring-boot-microservices-a-to-z-swagger-ui/1788500836900-107494224.png)

---

## 5. How It Works

The try it out flow is what turns Swagger UI from documentation into a working test client.

1. A user clicks try it out on a specific endpoint
2. Request fields become editable directly in the page
3. The user fills in values and clicks execute
4. The browser sends a real HTTP request and the actual response is rendered in the page

![A user clicking try it out filling editable request fields clicking execute and seeing a real HTTP response rendered in the page](../images/spring-boot-microservices-a-to-z-swagger-ui/1788500838632-853232640.png)

---

## 6. Architecture & Components

Swagger UI itself performs no server side logic beyond fetching and rendering a document.

- A bundled static JavaScript bundle requiring no backend beyond serving the spec
- A configured URL pointing at the OpenAPI document to render
- Request execution built directly into the browser using standard fetch calls
- Configuration options controlling sorting filtering and default expansion behavior

| Feature | What It Does |
|---|---|
| Try it out | Sends a real HTTP request from the browser |
| Authorize | Applies entered credentials to every subsequent request |
| Deep linking | Lets a shared URL jump directly to one specific operation |

---

## 7. Setup & Configuration

In a springdoc based Spring Boot project Swagger UI ships automatically with the starter dependency.

**yaml**

```yaml
springdoc:
  swagger-ui:
    path: /swagger-ui.html
    operations-sorter: alpha
    tags-sorter: alpha
    display-request-duration: true
```

Sorting and display options like these control how the page presents information without touching any application code.

---

## 8. Basic Implementation

A standard controller needs no special configuration to appear correctly in Swagger UI once the dependency is present.

**java**

```java
@RestController
@RequestMapping("/orders")
@Tag(name = "Orders", description = "Order management endpoints")
public class OrderController {

    @GetMapping("/{id}")
    public OrderResponse getOrder(@PathVariable Long id) {
        return orderService.findById(id);
    }
}
```

The Tag annotation here groups every endpoint on this controller under a clearly labeled Orders section in the rendered page.

---

## 9. Advanced Concepts

A few configuration options meaningfully change how the page behaves for larger APIs.

### 9.1 Deep Linking

Deep linking lets a shared URL jump directly to one operation with its section already expanded useful for pointing a colleague at a specific endpoint.

### 9.2 Sorting And Filtering

Alphabetical sorting and a search filter box become important once an API grows past a handful of endpoints and simple scrolling stops being practical.

![A deep link auto expanding a specific operation alongside alphabetical sorting and search filtering both leading to faster review for shared links](../images/spring-boot-microservices-a-to-z-swagger-ui/1788500840494-49198485.png)

---

## 10. Practical / Real-World Usage

A support engineer investigating a production bug shows Swagger UI's value beyond initial onboarding.

- A support engineer investigating a customer reported bug opens the service's Swagger UI page
- They find the exact endpoint involved in the reported issue
- They reproduce the request with the same parameters directly from the browser
- They diagnose the root cause quickly without writing any test script first

![A support engineer opening Swagger UI finding the relevant endpoint reproducing the exact request and diagnosing the root cause quickly](../images/spring-boot-microservices-a-to-z-swagger-ui/1788500842539-822794678.png)

---

## 11. Error Handling & Troubleshooting

Most Swagger UI problems trace back to the underlying document rather than the page itself.

| Problem | Likely Cause | Fix |
|---|---|---|
| Page loads but shows no endpoints | The configured document URL does not match where the spec is served | Verify the swagger-ui path is pointed at the correct api-docs URL |
| Try it out requests fail with a CORS error | The browser blocks cross origin requests to a different host than the page itself | Configure CORS on the API or serve the UI from the same origin |
| Authorize token does not apply to requests | The security scheme name in the document does not match what the endpoint requires | Align the declared security scheme with the real authentication mechanism |
| Page is extremely slow to render for a large API | Hundreds of endpoints are rendered without filtering enabled | Enable the search filter and consider splitting the API into groups |

> **Note**
> 
> Swagger UI runs entirely in the browser and sends requests directly from there. Any network restriction that blocks the browser from reaching the API will block try it out calls the same way it blocks any other client.

---

## 12. Testing Performance & Security

### Testing

Use Swagger UI for fast manual exploratory checks but keep automated regression coverage in a proper test suite instead.

### Performance

Rendering performance depends mostly on document size so grouping or splitting very large APIs keeps the page responsive.

### Security

A publicly reachable Swagger UI page against production data is a real attack surface and should be restricted or disabled outside trusted environments.

---

## 13. Best Practices

- Tag controllers clearly so the rendered page groups endpoints in a meaningful way
- Enable sorting and filtering once an API grows past a small number of endpoints
- Use deep links when pointing colleagues at a specific operation
- Restrict Swagger UI access outside development and staging environments
- Treat a broken try it out flow as a signal to check CORS and security scheme configuration first

### Key Takeaway

1. Swagger UI renders an OpenAPI document as an interactive browsable page
2. Try it out lets a user send real requests and see real responses without extra tooling
3. Sorting filtering and deep linking keep the page usable as an API grows larger
4. Access to Swagger UI should be restricted in production since it is a real testing surface

