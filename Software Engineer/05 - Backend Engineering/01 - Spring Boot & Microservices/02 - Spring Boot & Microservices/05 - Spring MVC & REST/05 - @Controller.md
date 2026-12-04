# @Controller

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-controller-annotation-m5

*Every controller written so far in this module used RestController without stopping to explain what plain Controller does differently. This topic covers that exact difference since REST APIs are not the only thing Spring MVC was originally built to serve.*

![Controller returning a view name that resolves into a rendered page](../images/spring-boot-microservices-a-to-z-controller-annotation-m5/1787210728877-785037737.png)

---

## 1. What is @Controller?

Controller is the original Spring MVC stereotype where a method's return value is treated as a logical view name by default rather than the actual response body itself.

This is the exact opposite default behaviour from RestController which was covered back in Module 1 as adding an implicit ResponseBody to every single method.

> 💡 **Definition**
> 
> Controller is the Spring MVC stereotype annotation whose methods return a logical view name by default that a ViewResolver turns into an actual rendered page rather than treating the return value as the response body directly.

---

## 2. Why Do We Still Need Plain @Controller?

REST APIs are not the only kind of web application Spring MVC serves. Plenty of real applications still render server side pages directly rather than returning JSON for a separate frontend to consume.

### 2.1 Where Plain Controller Still Fits

- A traditional server rendered web application using a template engine like Thymeleaf
- An admin dashboard rendered directly by the backend rather than a separate frontend application
- Error pages and redirect endpoints that need to produce an actual page
- A hybrid application mixing a handful of rendered pages alongside a larger REST API

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Tour Guide Versus A Vending Machine**
> 
> A tour guide does not hand a visitor the actual museum exhibit. They hand over a program pointing toward where that exhibit can be found and someone else does the actual showing. A vending machine skips that indirection entirely and hands over the actual item requested immediately. Controller is the tour guide handing back a view name pointing at where the real content lives. RestController is the vending machine handing back the actual content directly.

![A tour guide handing over a program compared to a vending machine handing over the item directly](../images/spring-boot-microservices-a-to-z-controller-annotation-m5/1787210729125-782501447.png)

---

## 4. Core Concepts

| @Controller | @RestController |
|---|---|
| Return value treated as a logical view name | Return value treated as the response body directly |
| Needs a ViewResolver to render anything | Needs no ViewResolver since a message converter serialises the value |
| Suited to traditional server rendered pages | Suited to REST APIs returning JSON or similar formats |
| A method can opt into body behaviour with ResponseBody | Body behaviour applies to every method by default |

![Controller returning a view name compared to RestController returning the response body directly](../images/spring-boot-microservices-a-to-z-controller-annotation-m5/1787210729248-425391486.png)

---

## 5. How It Works

1. A Controller annotated method returns a plain String logical view name
2. DispatcherServlet passes that name to a registered ViewResolver
3. The ViewResolver locates the actual template matching that logical name
4. The template renders using whatever data was placed into the Model beforehand

![A method returning a string handled by a ViewResolver locating and rendering the matching template](../images/spring-boot-microservices-a-to-z-controller-annotation-m5/1787210729300-673941258.png)

---

## 6. Architecture & Components

More than one ViewResolver can be registered together forming a chain where each one gets a chance to resolve a given view name until the first successful match wins.

![A ViewResolver chain checking a Thymeleaf resolver and a JSP resolver until the first match wins](../images/spring-boot-microservices-a-to-z-controller-annotation-m5/1787210729349-656088162.png)

---

## 7. Setup & Configuration

**properties**

```properties
spring.thymeleaf.prefix=classpath:/templates/
spring.thymeleaf.suffix=.html
```

---

## 8. Basic Implementation

**java**

```java
@Controller
public class OrderPageController { @GetMapping("/orders/{id}") public String showOrder(@PathVariable Long id, Model model) { model.addAttribute("order", orderService.findById(id)); return "order-detail"; }
}
```

order-detail here is a logical view name not a file path directly. The configured Thymeleaf resolver turns it into templates order-detail.html automatically based on the prefix and suffix set earlier.

---

## 9. Advanced Concepts

### 9.1 Mixing Views And Bodies In One Class

A Controller annotated class is not forced to render views on every method. Adding ResponseBody directly to one specific method flips that single method back to returning its value as the response body.

### 9.2 Redirect Views

Prefixing a returned view name with redirect colon tells the ViewResolver to issue an actual HTTP redirect to that path rather than rendering a template at all.

---

## 10. Practical / Real-World Usage

![A Controller class where most methods return views while one method uses ResponseBody to return raw JSON instead](../images/spring-boot-microservices-a-to-z-controller-annotation-m5/1787210729402-729066932.png)

- A server rendered admin dashboard using Controller throughout for every page
- A hybrid application mixing rendered pages with a handful of ResponseBody endpoints for AJAX calls
- A custom error page controller rendering a friendly page rather than a raw exception
- A login flow relying on redirect views after a successful form submission

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Raw view name printed as the response body | RestController was used by mistake instead of Controller |
| 500 error saying the view could not be resolved | No ViewResolver matches that logical view name |
| Template renders but data is missing | The value was never added to the Model before returning |
| JSON expected but an HTML page returns instead | ResponseBody was left off a method meant to return raw data |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc can assert on the resolved view name and the model attributes directly without ever needing to render the template during a test.

### 12.2 Performance

Template rendering adds real cost compared to plain JSON serialisation which is one practical reason REST APIs backing a separate frontend often outperform a fully server rendered equivalent.

### 12.3 Security

Data placed into the Model and rendered through a template needs the same careful escaping any templating engine provides to avoid cross site scripting exactly like any other user facing HTML output.

---

## 13. Best Practices

- Reach for RestController by default for anything building a REST API
- Reserve plain Controller specifically for genuine server rendered pages
- Keep a hybrid class small if mixing views and ResponseBody methods together
- Trust the templating engine's own escaping rather than manually sanitising model data

### Key Takeaway

1. Controller treats a method's return value as a logical view name by default
2. RestController flips that default to treat the return value as the response body
3. ResponseBody on an individual method inside a Controller class overrides that default locally
4. A ViewResolver is what turns a logical view name into a rendered page

