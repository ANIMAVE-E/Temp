# @Controller

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-controller

*The last two topics covered the middle and bottom layers of a typical Spring application. Service handles business logic and Repository handles data access. This topic completes that picture by covering the top layer the one an incoming request touches first. Controller is where the outside world meets a Spring application and understanding it properly ties together everything this course has covered about beans injection and layered design into one working request.*

![A web handling class marked with Controller becoming a registered bean ready to receive incoming requests](../images/spring-boot-microservices-a-to-z-controller/1787204951342-569162753.png)

---

## 1. What is @Controller?

Controller is a stereotype annotation that marks a class as responsible for handling incoming web requests. Like Service and Repository it is built on top of Component and it signals that this particular class sits at the entry point of a Spring web application.

A class marked Controller typically defines methods mapped to specific URLs receiving incoming HTTP requests and deciding what should happen next usually by delegating the real work to a Service bean rather than doing that work itself.

Every OrderController and similar class referenced throughout earlier topics in this course was quietly relying on exactly this annotation to become the entry point that eventually called into a Service.

A Controller class does not need to implement any interface or extend any base class of its own. The annotation alone is enough for Spring to recognize it during component scanning and register it as a bean.

Once registered a Controller bean behaves like any other bean covered earlier in this course. It can have dependencies injected through its constructor exactly the way a Service or Repository does.

> 💡 **Definition**
> 
> Controller is a stereotype annotation built on top of Component that marks a class as responsible for handling incoming web requests and typically returning a view name that Spring resolves into an HTML response.

---

## 2. Why Do We Need It?

Web requests need somewhere specific to land. Without a dedicated stereotype for this role a framework would have no clean way to distinguish a class meant to handle HTTP traffic from any other kind of bean.

### 2.1 What A Dedicated Entry Point Provides

- A clear place where incoming HTTP requests get matched to specific handler methods
- A natural boundary between raw web concerns and the business logic living in a Service
- A consistent place to apply request mapping annotations covered in later topics
- A clean separation that keeps a Service reusable even outside a web context

### 2.2 What Would Be Lost Without It

Without Controller a class handling web requests would look identical to every other bean leaving Spring MVC with no reliable way to know which beans should participate in handling HTTP traffic.

| Without @Controller | With @Controller |
|---|---|
| No clear entry point for incoming requests | A dedicated class clearly marked as a request handler |
| Web concerns risk mixing into business logic | Web handling stays separate from the Service layer |
| Harder for Spring MVC to identify request handlers | Spring MVC reliably discovers and wires up handler methods |

This separation matters most as an application grows. A Service written without any awareness of HTTP can be reused behind a REST endpoint a scheduled job or a message listener without any changes.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Restaurant Host Stand**
> 
> A restaurant guest does not walk straight into the kitchen to place an order. They stop at the host stand first. The host greets them figures out what they need and either seats them at the right table or passes their request back to the kitchen without cooking a single dish themselves. A Controller plays exactly this host role for a web application. It receives the incoming request first works out what is being asked for and either returns a view directly or passes the real work along to a Service the equivalent of the kitchen. The Controller itself never does the heavy lifting. It simply directs traffic to the right place.

This same host stand idea explains why a Controller should never contain business rules directly. A good host does not decide what goes into a dish they only make sure the right request reaches the right place.

![A restaurant guest greeted at the host stand and directed either to a table or to the kitchen mirroring a Controller receiving a request and directing it to a view or a Service](../images/spring-boot-microservices-a-to-z-controller/1787204951621-323778946.png)

---

## 4. Core Concepts

A handful of ideas cover what makes this stereotype distinct from Service and Repository.

### 4.1 Handles Incoming HTTP Requests

A Controller method is typically mapped to a specific URL pattern and HTTP method becoming the code that runs when a matching request arrives.

### 4.2 Extends Component Underneath

Controller carries Component internally just like every other stereotype covered in this course which is why it gets discovered through the exact same scanning mechanism.

### 4.3 Delegates Logic To Service

A well designed Controller stays thin calling into a Service to do the real work rather than embedding business rules directly inside a request handling method.

### 4.4 Returns A View Or Data

By default a plain Controller method returns a view name that Spring resolves into an HTML page. This distinguishes it from RestController which returns raw data directly covered fully in its own dedicated topic.

### 4.5 Method Parameters

A Controller method can accept a range of parameters that Spring fills in automatically including path variables request parameters and the request body itself all covered in their own dedicated topics later in this course.

![Controller handling incoming HTTP requests extending Component underneath delegating logic to a Service and returning a view or data](../images/spring-boot-microservices-a-to-z-controller/1787204951686-460927214.png)

---

## 5. How It Works

An incoming request travels through a short and predictable path before reaching a Controller method.

1. An HTTP request arrives at the application
2. DispatcherServlet receives it and looks for a matching handler
3. The request is matched to a specific Controller method based on its URL and HTTP method
4. That Controller method runs and produces a response often after delegating to a Service

![An HTTP request reaching DispatcherServlet being matched to a Controller method which runs and produces a response](../images/spring-boot-microservices-a-to-z-controller/1787204951749-267851399.png)

---

## 6. Architecture & Components

Looking at Controller's own declaration reveals the exact same inheritance pattern already seen with Service and Repository.

**java**

```java
@Target(ElementType.TYPE)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@Component
public @interface Controller {
}
```

Component sits inside this declaration too. Every stereotype covered across this cluster of topics shares this exact same foundation differing only in the extra meaning and occasional behaviour layered on top.

| Stereotype | Typical Layer |
|---|---|
| Controller | Web layer handling incoming requests |
| Service | Business logic layer |
| Repository | Data access layer |

---

## 7. Setup & Configuration

A minimal Controller needs only the annotation itself along with a method mapped to a specific URL.

HomeController above needs no constructor and no injected dependencies. Not every Controller needs a Service behind it since a static page can be served with nothing more than a single mapped method.

**java**

```java
@Controller
public class HomeController { @GetMapping("/home") public String home() { return "home"; }
}
```

Returning the string home tells Spring to resolve and render a view named home typically an HTML template configured elsewhere in the application.

---

## 8. Basic Implementation

A slightly larger example shows a Controller delegating to a Service matching the layered pattern established throughout this course.

**java**

```java
@Service
public class GreetingService { public String buildGreeting(String name) { return "Hello " + name; }
}
```

**java**

```java
@Controller
public class GreetingController { private final GreetingService greetingService; public GreetingController(GreetingService greetingService) { this.greetingService = greetingService; } @GetMapping("/greet") public String greet(Model model) { model.addAttribute("message", greetingService.buildGreeting("World")); return "greeting"; }
}
```

GreetingController never builds the real greeting text itself. It simply asks GreetingService for that value and passes it along to the view staying exactly as thin as a well designed Controller should.

Notice that GreetingController depends on GreetingService through its constructor exactly the same injection pattern used throughout every earlier topic in this course.

---

## 9. Advanced Concepts

A couple of deeper points connect Controller to a closely related annotation covered fully in its own topic later in this course.

### 9.1 Controller Versus RestController

RestController extends Controller and implicitly applies ResponseBody to every method. This means return values are written directly into the HTTP response body as data rather than being resolved as a view name.

![Controller being extended by RestController which implies ResponseBody on every single method inside it](../images/spring-boot-microservices-a-to-z-controller/1787204951810-945295424.png)

### 9.2 Mixing View And Data Responses

A plain Controller can still return raw data from a specific method by adding ResponseBody directly to that one method without needing the whole class to become a RestController.

This flexibility is useful during a gradual migration where an older server rendered application slowly adds a handful of REST endpoints without rewriting every existing Controller.

---

## 10. Practical / Real-World Usage

Real applications often mix both flavours of Controller depending on what each part of the application needs to return.

- A PageController rendering traditional server side HTML views for a small admin dashboard
- An OrderController exposing REST endpoints for a mobile app to consume as raw data
- Both kinds of Controller calling into the exact same underlying Service classes
- The distinction living entirely at the web layer without touching business logic

Both flavours of Controller ultimately rely on the exact same underlying request mapping and dependency injection machinery covered throughout this topic.

![An OrderController calling an OrderService for a REST style API compared to a PageController rendering a traditional HTML view](../images/spring-boot-microservices-a-to-z-controller/1787204951874-20305358.png)

---

## 11. Error Handling & Troubleshooting

Controller related problems usually come down to request mapping mismatches or confusion between view and data responses.

| Symptom | What It Usually Means |
|---|---|
| 404 for a URL you expect to work | No Controller method is mapped to that exact path or HTTP method |
| Raw view name appearing as plain text in the response | ResponseBody was applied when a real HTML view was intended |
| Whitelabel error page appearing | The returned view name could not be resolved to an actual template |
| Business logic accidentally sitting inside a Controller method | The class is not delegating properly to a Service |

> **Debugging Tip**
> 
> A Whitelabel error page almost always means the view name returned by a Controller method could not be found. Double check the exact template name and its location before assuming anything more complicated is wrong.

A missing GetMapping or a typo inside a mapped URL is by far the most common reason a Controller method never runs at all. Checking the exact path first saves a lot of wasted debugging time.

---

## 12. Testing Performance & Security

### 12.1 Testing

Controllers are commonly tested with MockMvc which simulates HTTP requests without starting a real server letting request mapping and response handling be verified quickly.

A typical MockMvc test sends a simulated GET or POST to a mapped URL and checks the resulting status code and returned view name without ever starting a real embedded server.

### 12.2 Performance

Controller itself adds no meaningful overhead beyond the same discovery cost every stereotype annotated class already pays. Real performance concerns usually live inside whatever Service or Repository a Controller ends up calling.

Because Controller beans are typically singletons by default a single instance handles every incoming request making the class itself lightweight and cheap to keep around.

### 12.3 Security

A common pattern restricts an entire Controller class or specific methods within it to particular roles using security annotations covered in their own dedicated topics later in this course.

Controllers are a natural place to apply request level security rules since this is exactly the layer where an incoming request first meets the application before any business logic runs.

---

## 13. Best Practices

- Keep Controller methods thin and delegate real work to a Service
- Choose between Controller and RestController based on whether a view or raw data is being returned
- Avoid embedding business rules directly inside a request handling method
- Use MockMvc for fast focused tests against request mapping and response behaviour
- Apply request level security checks at this layer rather than scattering them deeper in the application

Following these practices keeps a Controller doing exactly one job routing incoming requests to the right place while leaving every other concern to the layer built to handle it.

### Key Takeaway

1. Controller is a stereotype annotation built on Component that marks a class as the entry point for web requests
2. It typically returns a view name that Spring resolves into an HTML response
3. A well designed Controller stays thin and delegates real work to a Service bean
4. RestController extends this same annotation while implying ResponseBody for returning raw data instead of a view

