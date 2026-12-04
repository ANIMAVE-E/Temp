# Spring MVC Architecture

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-spring-mvc-architecture

*Every module so far has covered how Spring Boot wires beans and reads configuration without ever handling an actual HTTP request. This module starts that next layer and this topic covers the overall architecture every web request travels through before this course goes annotation by annotation.*

![A client sending a request through DispatcherServlet to a controller and back as a response](../images/spring-boot-microservices-a-to-z-spring-mvc-architecture/1787209999846-433221389.png)

---

## 1. What is Spring MVC Architecture?

Spring MVC is Spring's implementation of the Model View Controller pattern built around a single front controller that every incoming request passes through before reaching any actual handler code.

Model refers to the data a request works with. View refers to how that data gets rendered back to the caller. Controller refers to the code deciding what happens in between. Spring MVC coordinates all three through one central component.

> 💡 **Definition**
> 
> Spring MVC architecture is the request handling design built around a single front controller called DispatcherServlet that routes every incoming request to the correct handler coordinates the Model View and Controller layers and returns the resulting response.

---

## 2. Why Do We Need This Architecture?

Handling web requests without any shared structure means every endpoint reinvents its own request parsing response formatting and error handling from scratch.

### 2.1 What A Front Controller Provides

- One single entry point every request passes through consistently
- A shared place for cross cutting concerns like exception handling to live once
- A consistent way to map a URL to the exact right piece of code that should handle it
- Clean separation between deciding what happens and how the result gets rendered back

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Building Receptionist**
> 
> A visitor arriving at a large building does not wander the halls looking for the right department alone. A receptionist at the front desk listens to what they need and directs them to exactly the right department every single time. DispatcherServlet is that receptionist. Every request arrives at this one front desk first and gets routed to exactly the right controller rather than controllers each fending for themselves.

![A visitor greeted by a receptionist and directed to the correct department mirroring how DispatcherServlet routes every request](../images/spring-boot-microservices-a-to-z-spring-mvc-architecture/1787210000197-201591729.png)

---

## 4. Core Concepts

### 4.1 DispatcherServlet

The single front controller every request passes through first covered in full detail in the next topic.

### 4.2 HandlerMapping

Decides which controller method should handle a given incoming request URL.

### 4.3 HandlerAdapter

Knows how to invoke the controller method once HandlerMapping has identified it.

### 4.4 ViewResolver

Turns a logical view name returned by a controller into an actual renderable view for traditional web pages.

![DispatcherServlet flowing through HandlerMapping HandlerAdapter and finally ViewResolver](../images/spring-boot-microservices-a-to-z-spring-mvc-architecture/1787210000255-889709085.png)

---

## 5. How It Works

1. A request arrives and reaches DispatcherServlet first
2. HandlerMapping finds the matching controller method for that request
3. The controller method runs and populates the model with whatever data the response needs
4. A view renders that model back into the actual response sent to the caller

![A request arriving being matched to a handler running the controller populating the model and rendering the view](../images/spring-boot-microservices-a-to-z-spring-mvc-architecture/1787210000312-622041620.png)

---

## 6. Architecture & Components

Model and Controller sit together as the code driven half of the pattern while View sits separately as the rendering half whether that view produces an HTML page or a JSON payload.

![Model and Controller grouped together feeding into a separate View layer whether a template or JSON](../images/spring-boot-microservices-a-to-z-spring-mvc-architecture/1787210000453-430133113.png)

---

## 7. Setup & Configuration

spring-boot-starter-web 3 pulls in the entire Spring MVC stack automatically with zero manual configuration required for a typical project.

---

## 8. Basic Implementation

**java**

```java
@RestController
public class GreetingController { @GetMapping("/greeting") public String greet() { return "Hello from Spring MVC"; }
}
```

This tiny controller already relies on the entire architecture covered in this topic even though none of DispatcherServlet HandlerMapping or HandlerAdapter is ever mentioned directly in the code.

---

## 9. Advanced Concepts

### 9.1 Customising The Architecture

WebMvcConfigurer lets a project customise pieces of this architecture such as adding interceptors or custom argument resolvers without replacing the whole mechanism.

### 9.2 Servlet Versus Reactive

This entire architecture describes the traditional servlet based Spring MVC stack. A separate reactive stack called WebFlux exists for non blocking use cases and follows a different set of rules entirely.

---

## 10. Practical / Real-World Usage

![A REST API skipping view resolution entirely and returning JSON directly](../images/spring-boot-microservices-a-to-z-spring-mvc-architecture/1787210000510-278153981.png)

Modern REST APIs like the one this entire module focuses on skip the view resolution step almost entirely since RestController returns data serialised directly rather than a logical view name for a template.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 404 for a URL that should exist | No HandlerMapping matched that exact URL pattern |
| 500 error with no obvious cause | An exception was thrown inside the controller method itself |
| Response body is empty | Controller returned void or a logical view name instead of actual data |
| Wrong content type returned | No matching HttpMessageConverter for the requested format |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc exercises this entire architecture without starting a real HTTP server which makes controller testing fast while still covering the real request handling path.

### 12.2 Performance

DispatcherServlet adds negligible overhead per request since handler resolution is cached after the first lookup for a given URL pattern.

### 12.3 Security

Every request passing through one central DispatcherServlet gives security filters and interceptors a single reliable place to enforce rules consistently across an entire application.

---

## 13. Best Practices

- Trust the auto configured Spring MVC stack rather than wiring DispatcherServlet manually
- Keep controllers thin and delegate real logic to a Service as covered in Module 1
- Reach for RestController for APIs and reserve Controller with view resolution for traditional server rendered pages
- Use MockMvc for fast controller level tests rather than always starting a full server

### Key Takeaway

1. Spring MVC centres on DispatcherServlet as a single front controller for every request
2. HandlerMapping finds the right controller and HandlerAdapter invokes it
3. ViewResolver renders the result for traditional pages while REST APIs skip that step entirely
4. This same architecture backs even the simplest RestController method written in this course

