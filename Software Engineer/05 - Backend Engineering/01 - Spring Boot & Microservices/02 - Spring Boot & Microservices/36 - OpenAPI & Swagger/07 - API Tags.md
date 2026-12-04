# API Tags

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-api-tags

*API tags group related endpoints together in generated documentation so a large API stays navigable instead of turning into one long flat list.*

![Many controllers with each endpoint tagged as either orders or payments grouped into a distinct section in Swagger UI](../images/spring-boot-microservices-a-to-z-api-tags/1788501022725-675763648.png)

---

## 1. What are API Tags?

API tags are labels assigned to endpoints that group them into named sections inside generated documentation.

A tag is usually applied at the controller class level so every endpoint in that controller shares the same grouping by default.

Swagger UI renders each distinct tag as its own collapsible section rather than one long unbroken list of endpoints.

> 💡 **Definition**
> 
> An API tag is a label associated with one or more endpoints that controls how they are grouped in generated documentation. Tags are commonly declared once at the controller class level and can be overridden per method when needed. Swagger UI renders one section per distinct tag letting a reader collapse and expand groups independently.

---

## 2. Why API Tags Matter

A service with dozens of endpoints becomes overwhelming to browse as one continuous unorganized list.

Tags turn that flat list into a navigable structure a reader can scan and jump through quickly.

### What Tags Improve

- Faster navigation through a large API's documentation page
- A visual structure that mirrors how the API is organized conceptually
- Independent collapsing and expanding of unrelated endpoint groups
- A consistent grouping convention shared across every service that follows it

---

## 3. Analogy: The Library Aisle System

A library organizes books by section. A reader finds a book fast by walking straight to the right aisle.

> 💡 **Analogy**
> 
> A library does not shelve every book in one giant undifferentiated row. Books are organized into sections like fiction and history letting a reader walk directly to the right aisle. API tags organize endpoints the same way. A reader jumps straight to the orders section instead of scrolling through every unrelated endpoint first.

![A library organized into fiction and history sections letting a reader find a book fast](../images/spring-boot-microservices-a-to-z-api-tags/1788501023692-630900584.png)

---

## 4. Core Concepts

Tags can be assigned at two different levels depending on how much control is needed.

### 4.1 Class Level Tags

A tag annotation on the controller class applies to every endpoint inside it by default without repeating the annotation per method.

### 4.2 Method Level Overrides

An individual endpoint can override its inherited tag when it logically belongs in a different group than the rest of its controller.

![A class level tag annotation grouping every endpoint by default and a method level override regrouping one specific endpoint](../images/spring-boot-microservices-a-to-z-api-tags/1788501024450-31551483.png)

---

## 5. How It Works

Tag grouping is computed automatically once the documentation library scans every controller.

1. The documentation library scans every controller class
2. The tag annotation is read for each endpoint whether inherited or overridden
3. A distinct list of tags is built from every value found across the application
4. Swagger UI renders one collapsible section per tag in the final page

![A documentation library scanning controllers reading tag annotations building a distinct tag list and rendering one collapsible section per tag](../images/spring-boot-microservices-a-to-z-api-tags/1788501025275-708850636.png)

---

## 6. Architecture & Components

Tag support is a thin layer on top of the same annotation scanning that generates the rest of the document.

- The Tag annotation applied at the class or method level
- A global tag definition list optionally declared once with descriptions
- The generated document's top level tags array listing every distinct tag
- Swagger UI's rendering logic that groups operations by their assigned tag

| Level | Effect |
|---|---|
| Class level Tag | Applies to every endpoint in the controller by default |
| Method level Tag | Overrides the class level tag for one specific endpoint |

---

## 7. Setup & Configuration

A global tag definition with a description can be declared once through the OpenAPI bean.

**java**

```java
@Bean
public OpenAPI orderServiceOpenApi() {
    return new OpenAPI()
        .addTagsItem(new io.swagger.v3.oas.models.tags.Tag()
            .name("Orders")
            .description("Endpoints for creating and managing customer orders"));
}
```

This description appears alongside the tag name in Swagger UI giving the whole section extra context.

---

## 8. Basic Implementation

A class level Tag annotation groups every endpoint in that controller with one line of code.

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

A single endpoint can override that inherited tag when it belongs in a different logical group.

**java**

```java
@Tag(name = "Admin")
@PostMapping("/{id}/force-cancel")
public void forceCancel(@PathVariable Long id) {
    orderService.forceCancel(id);
}
```

---

## 9. Advanced Concepts

Larger APIs benefit from tag ordering and descriptions that go beyond a bare name.

### 9.1 Controlling Tag Order

Explicitly declaring tags in a chosen order on the OpenAPI bean keeps section ordering consistent instead of depending on scan order which can vary.

### 9.2 Rich Tag Descriptions

A tag description can include a short summary of the resource it groups helping a reader understand the section before expanding any endpoint inside it.

![A global tag definition bean adding a description and controlling display order producing consistent section ordering across reloads](../images/spring-boot-microservices-a-to-z-api-tags/1788501026041-805185014.png)

---

## 10. Practical / Real-World Usage

A large e-commerce API shows tags making a sprawling set of endpoints navigable in practice.

- The API exposes dozens of endpoints across orders payments and inventory
- Each controller is tagged so its endpoints group into a matching section
- A developer opens the documentation looking for a specific inventory endpoint
- They find the relevant section in seconds instead of scrolling through every unrelated endpoint

![A large e-commerce API organized into orders payments and inventory sections letting a developer find a relevant endpoint in seconds](../images/spring-boot-microservices-a-to-z-api-tags/1788501026711-498698833.png)

---

## 11. Error Handling & Troubleshooting

Tag related problems are almost always cosmetic issues in how the documentation page organizes itself.

| Problem | Likely Cause | Fix |
|---|---|---|
| An endpoint appears in an unexpected section | A method level Tag annotation overrides the class level default unintentionally | Remove the unintended method level override or correct its value |
| Tag sections appear in an inconsistent order between reloads | No explicit tag order was declared so scan order is used instead | Declare tags explicitly on the OpenAPI bean in the desired order |
| A tag section shows no description | No global tag definition with a description was registered | Add a Tag entry with a description through the OpenAPI bean |
| Two different controllers accidentally share one tag | Both controllers happen to use the same tag name by coincidence | Rename one tag to reflect its actual distinct resource grouping |

> **Note**
> 
> A tag name is just a string. Two completely unrelated controllers using the same tag name by accident will merge into one section with no warning from the tooling.

---

## 12. Testing Performance & Security

### Testing

Assert the generated document's tags array matches the expected set of groupings as part of a build pipeline check.

### Performance

Tag grouping is a rendering concern only and adds no measurable runtime cost to the application itself.

### Security

Avoid grouping sensitive administrative endpoints under the same tag as public facing ones to prevent accidental exposure through documentation.

---

## 13. Best Practices

- Apply tags at the class level as the default and override sparingly at the method level
- Give each tag a clear description rather than leaving it as a bare name
- Declare tags explicitly on the OpenAPI bean to control display order
- Keep tag names consistent with how the team talks about the API's resources day to day
- Separate sensitive administrative endpoints into their own clearly labeled tag

### Key Takeaway

1. API tags group related endpoints into named collapsible sections in documentation
2. Class level tags set a default that method level tags can override for one endpoint
3. Explicit tag declarations control section order and add helpful descriptions
4. Well chosen tags keep a large API's documentation navigable instead of one long list

