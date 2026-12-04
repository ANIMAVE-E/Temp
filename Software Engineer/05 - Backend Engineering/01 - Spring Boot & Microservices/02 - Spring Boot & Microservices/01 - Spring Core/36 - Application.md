# Application

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-application

*Session scope just covered a bean tied to one user's visit across many requests. Application scope stretches even further binding a bean to the entire web application itself rather than to any one container. This topic explains the subtle difference between application scope and the singleton default covered many topics ago and exactly when that difference matters.*

![One servlet context holding one shared instance reachable from every Spring container and every request across the entire web application](../images/spring-boot-microservices-a-to-z-application/1787169642915-663013880.png)

---

## 1. What is Application Scope?

Application scope is a bean scope where exactly one instance is created for the entire web application and that instance is shared across the whole ServletContext rather than one single Spring container.

This sounds identical to singleton at first glance and for most ordinary Spring Boot applications it behaves exactly the same way since those applications only ever run one Spring container.

Keeping this near identical behaviour in mind is helpful context before diving into the more technical distinction covered later in this topic.

A GlobalAppMetrics counter meant to track activity across an entire deployed application regardless of internal container boundaries is exactly the kind of object application scope was designed to hold.

Without this scope such a counter risks silently splitting into several disconnected totals the moment more than one Spring container happens to be running side by side.

> 💡 **Definition**
> 
> Application scope is a bean scope where exactly one instance is created for the entire ServletContext and shared across every Spring container running inside that same web application.

---

## 2. Why Do We Need It?

A classic Spring MVC setup can run more than one Spring container inside a single web application such as a root context alongside a separate servlet specific context.

### 2.1 What Application Scope Makes Possible

- Sharing one instance across multiple Spring containers inside the same web application
- Providing a truly global piece of state that outlives any one container boundary
- Matching the behaviour developers already expect from singleton in the common single container case
- Covering the rare but real scenario where more than one container shares a web application

### 2.2 What Would Be Lost Without It

Without application scope a multi container setup would risk ending up with several separate singleton instances of what was meant to be one truly shared piece of state.

| Without Application Scope | With Application Scope |
|---|---|
| Multiple containers risk separate singleton copies | One instance is shared across every container reliably |
| No clean way to model truly global web app state | Application scope models that global state directly |
| Confusion between container scoped and app scoped state | The distinction is explicit and easy to reason about |

This clarity matters most to a team maintaining an older multi context deployment where the difference between container scoped and truly global state is not always obvious at a glance.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: The Building's Central Notice Board**
> 
> A large office building has several separate departments each with its own private bulletin board for department specific announcements. The same building also has one central notice board in the lobby that every department shares regardless of which floor or which office they work from. Application scope behaves exactly like that central lobby board. Even if a web application runs several separate Spring containers each with their own singleton beans an application scoped bean still behaves like that one shared lobby board reachable from every single one of those containers rather than staying private to just one of them.

Just as no department gets its own private copy of the lobby board no individual Spring container gets its own private copy of a truly application scoped bean either.

![A central notice board in a building lobby shared by every department regardless of which floor they work on mirroring an application scoped bean shared across every Spring container in the same web application](../images/spring-boot-microservices-a-to-z-application/1787169643287-103449415.png)

---

## 4. Core Concepts

A handful of rules explain exactly how application scope differs from the singleton default covered many topics ago.

### 4.1 Bound To The ServletContext Not One Container

Application scope stores its single instance directly on the ServletContext itself rather than inside any individual Spring container's own bean registry.

This storage location is the single technical detail that explains every other difference between application scope and singleton scope covered throughout this topic.

### 4.2 Behaves Like A Global Singleton For The Whole Web App

Any code able to reach the ServletContext can reach this exact same instance regardless of which Spring container that code happens to belong to.

This reach extends beyond Spring itself to any other framework or plain servlet code running inside the same web application that happens to know where to look.

### 4.3 Rarely Needed In A Typical Single Container App

A standard Spring Boot application runs exactly one Spring container which means application scope and singleton scope produce identical observable behaviour in that common case.

This single container design is a deliberate simplification modern Spring Boot made compared to the more flexible but more complex multi container model of classic Spring MVC.

### 4.4 Matters When Multiple Spring Containers Share One Web App

Only once a web application truly runs more than one Spring container does the distinction between application scope and singleton scope start to matter.

### 4.5 Recognising When It Matters

A quick way to tell whether application scope matters for a given project is to check whether that project ever configures more than one DispatcherServlet or a separate root context.

![Application scope binding to the ServletContext rather than one container behaving like a global singleton for the whole web app while rarely mattering in a typical single container application](../images/spring-boot-microservices-a-to-z-application/1787169643364-370526901.png)

---

## 5. How It Works

The container follows a check tied to the ServletContext rather than to its own internal bean registry.

1. A bean is requested from any Spring container inside the web application
2. The container checks the ServletContext for an already stored instance
3. If one exists it is returned directly regardless of which container asked
4. If none exists it is created once and stored on the ServletContext for every container to share

![A bean being requested the container checking the ServletContext for an existing instance and either returning it or creating and storing a new one there for every container to share](../images/spring-boot-microservices-a-to-z-application/1787169643448-653612243.png)

---

## 6. Architecture & Components

Declaring application scope uses the exact same Scope annotation covered throughout this entire cluster of topics with yet another value.

**java**

```java
@Component
@Scope("application")
public class GlobalAppMetrics { private int totalRequestsHandled;
}
```

This single value tells the container GlobalAppMetrics should be tied to the lifetime of the whole web application rather than to any one Spring container running inside it.

| Scope | Shared Boundary |
|---|---|
| singleton | One Spring container |
| application | The whole ServletContext across every container |

---

## 7. Setup & Configuration

In the overwhelming majority of Spring Boot applications declaring application scope changes nothing observable compared to leaving a bean at the singleton default.

**java**

```java
@Component
@Scope("application")
public class FeatureFlagRegistry { private final Map<String, Boolean> flags = new HashMap<>();
}
```

Because a typical Spring Boot application runs one embedded container FeatureFlagRegistry here behaves identically to a plain singleton bean in every practical sense.

This is precisely why so many developers go an entire career without ever needing to reach for application scope explicitly despite it existing as a documented option.

---

## 8. Basic Implementation

A slightly larger example shows how application scope would matter in a classic multi container setup that a typical Spring Boot application does not use.

**java**

```java
// Root context bean registry and a separate servlet context bean registry
// both resolving the exact same GlobalAppMetrics instance
// because it is stored on the shared ServletContext rather than in either registry
```

In that classic setup a plain singleton bean declared identically inside both the root context and the servlet context would produce two separate instances rather than one shared instance.

Switching that same bean to application scope instead collapses those two separate instances back down into the single shared one the application truly intended.

---

## 9. Advanced Concepts

One comparison ties this entire topic back to the very first scope covered in this cluster of topics.

### 9.1 Application Scope Versus Singleton Scope

Singleton scope guarantees one instance per Spring container while application scope guarantees one instance per ServletContext which only differ once more than one container exists side by side.

![Singleton scope producing one instance per Spring container compared to application scope producing one instance per ServletContext shared across every container with a typical Spring Boot app usually only running one container anyway](../images/spring-boot-microservices-a-to-z-application/1787169643522-247989747.png)

### 9.2 Why Modern Spring Boot Rarely Needs It

Modern Spring Boot applications almost universally run a single embedded container which is exactly why application scope appears far less often in current codebases than it did in older multi container Spring MVC deployments.

This shift toward a single embedded container is itself part of why application scope has quietly faded from everyday use compared to the earlier era of multi context Spring MVC deployments.

---

## 10. Practical / Real-World Usage

Real applications reach for application scope only in the rare case where more than one Spring container truly coexists.

- GlobalAppMetrics tracking activity across every container in a legacy multi context deployment
- FeatureFlagRegistry ensuring every container sees the exact same flag values
- A shared cache meant to stay consistent regardless of internal container boundaries
- Most modern applications simply using singleton since only one container ever exists

Recognising this pattern is mostly useful for reading and maintaining older Spring MVC codebases rather than for writing brand new application code today.

![GlobalAppMetrics and FeatureFlagRegistry both shared across the whole web application through application scope reachable from every request regardless of container](../images/spring-boot-microservices-a-to-z-application/1787169643604-895874439.png)

---

## 11. Error Handling & Troubleshooting

Application scope related problems are rare in modern applications and usually trace back to a misunderstanding of what this scope changes.

| Symptom | What It Usually Means |
|---|---|
| No observable difference from singleton scope | The application runs only one Spring container which is the common case |
| Two instances appear where only one was expected | A legacy multi container setup is using singleton instead of application scope |
| BeanCreationException mentioning no ServletContext | The bean was resolved outside a real running web application |
| Confusion during a code review about which scope to use | The distinction was not documented clearly for the team |

> **Debugging Tip**
> 
> If application scope and singleton scope appear to behave identically that almost always means the application only runs one Spring container which is expected for the overwhelming majority of modern Spring Boot applications.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can simply treat an application scoped bean exactly like a singleton bean in the common single container case since the observable behaviour is identical.

Only a test specifically targeting a multi container deployment would ever need to verify the sharing behaviour that sets application scope apart from plain singleton scope.

### 12.2 Performance

Application scope carries no meaningful performance difference from singleton scope since both create exactly one instance regardless of how many times that instance is requested.

Neither scope repeats any construction cost beyond the first time a bean is requested making performance a non factor when choosing between the two.

### 12.3 Security

A truly global piece of state at application scope deserves the same scrutiny as any singleton holding sensitive data since it is reachable from absolutely everywhere in the running web application.

---

## 13. Best Practices

- Default to singleton scope unless a genuine multi container setup requires application scope
- Document clearly when a bean is intentionally application scoped rather than singleton
- Avoid relying on application scope purely out of habit from an older codebase
- Treat application scoped state with the same care as any other truly global shared state
- Understand this scope mainly to recognise it correctly when reading older Spring MVC code

Following these practices keeps a modern codebase simple by reserving application scope strictly for the rare multi container scenario it was built to solve.

### Key Takeaway

1. Application scope ties one bean instance to the entire ServletContext rather than one container
2. It behaves identically to singleton scope in the common case of one Spring container per application
3. The difference only matters in a classic multi container Spring MVC deployment
4. Most modern Spring Boot applications never need to reach for this scope explicitly

