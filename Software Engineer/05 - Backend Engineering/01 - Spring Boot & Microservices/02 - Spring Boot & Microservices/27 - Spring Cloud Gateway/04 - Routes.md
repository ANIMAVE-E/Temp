# Routes

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-routes

*Routes focuses specifically on the destination definition itself since each route bundles an id a predicate and a destination uri into one complete unit of routing configuration.*

![Gateway architecture covered routes predicates and filters together while routes focuses specifically on the destination definition itself since each route bundles an id a predicate and a destination uri](../images/spring-boot-microservices-a-to-z-routes/1788180624718-485252569.png)

---

## 1. What is a Route?

An id uniquely names each route for management and logging.

A predicate attached to the route controls when it applies.

A destination uri tells the gateway where to forward matches.

> 💡 **Definition**
> 
> A route is a named unit of gateway configuration combining a predicate that decides whether a request matches and a destination uri that says where matching requests should be forwarded.

---

## 2. Why Routes Matter

Pointing a route at a fixed host and port directly breaks the moment that instance moves or scales.

Pointing a route at a load balanced service name instead stays correct as instances scale up or down.

### What Routes Provide

- A single named unit tying matching logic to a destination
- Clean separation between what matches and where it goes
- Compatibility with discovery driven load balanced destinations
- A stable configuration surface as services evolve behind the gateway

---

## 3. Analogy: An Address Book Entry

Picture an address book entry for each contact where each entry pairs a name with an actual address and looking up the name tells you exactly where to send something.

> 💡 **Analogy**
> 
> An address book entry for each contact pairs a name with an actual address. Looking up the name tells you exactly where to send something without memorizing every address by heart. A route pairs a matching rule with a destination that exact same way.

![An address book entry for each contact where each entry pairs a name with an actual address and looking up the name tells you exactly where to send something](../images/spring-boot-microservices-a-to-z-routes/1788180625324-663970545.png)

---

## 4. Core Concepts

A few core ideas define exactly what makes up a route.

### 4.1 Route Id

An id uniquely names each route for management and logging.

### 4.2 Attached Predicate

A predicate attached to the route controls when it applies.

### 4.3 Destination Uri

A destination uri tells the gateway where to forward matches.

![Core route ideas including an id uniquely names each route for management and logging a predicate attached to the route controls when it applies and a destination uri tells the gateway where to forward matches](../images/spring-boot-microservices-a-to-z-routes/1788180625923-377273406.png)

---

## 5. How It Works

Route matching happens once per request against the full configured route table.

1. The gateway loads every configured route definition at startup
2. An incoming request is compared against each route in order
3. The first route whose predicate matches is selected
4. The request is forwarded to that route's destination uri

![Gateway loading every configured route definition at startup an incoming request being compared against each route in order the first route whose predicate matches being selected and the request being forwarded to that route's destination uri](../images/spring-boot-microservices-a-to-z-routes/1788180626543-864086161.png)

---

## 6. Architecture & Components

Every route is a small self contained configuration unit inside the larger gateway architecture.

- A unique route id used in logs and management endpoints
- One or more predicates deciding when the route applies
- A destination uri which can be static or a load balanced service name
- Optional filters scoped to that specific route

| Destination Style | Tradeoff |
|---|---|
| Pointing a route at a fixed host and port directly | Breaks the moment that instance moves or scales |
| Pointing a route at a load balanced service name instead | Stays correct as instances scale up or down |

---

## 7. Setup & Configuration

A load balanced destination uri is written with the lb scheme pointing at a discovered service name.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: order-service-route uri: lb://order-service predicates: - Path=/orders/**
```

This exact route forwards every request under /orders to whichever order-service instance discovery and load balancing select.

---

## 8. Basic Implementation

A static uri is useful for destinations that are not registered with discovery.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: legacy-reports-route uri: http://reports.internal:9090 predicates: - Path=/reports/**
```

This exact route sends report requests to a fixed legacy address that has not yet joined service discovery.

---

## 9. Advanced Concepts

Choosing a fixed destination versus a load balanced destination dramatically affects route resilience as the platform scales.

### 9.1 Fixed Host And Port

Pointing a route at a fixed host and port directly breaks the moment that instance moves or scales.

### 9.2 Load Balanced Service Name

Pointing a route at a load balanced service name instead stays correct as instances scale up or down.

![Pointing a route at a fixed host and port directly breaking the moment that instance moves or scales compared to pointing a route at a load balanced service name instead staying correct as instances scale up or down](../images/spring-boot-microservices-a-to-z-routes/1788180627140-448263146.png)

---

## 10. Practical / Real-World Usage

A platform defining separate routes per service shows exactly how load balanced destinations scale cleanly.

- A platform defines separate routes for orders payments and profiles
- Each route uses a load balanced uri pointing at its service name
- Scaling any one service never requires changing its route
- New instances of any service are picked up automatically

![Platform defining separate routes for orders payments and profiles with each route using a load balanced uri pointing at its service name so scaling any one service never requires changing its route](../images/spring-boot-microservices-a-to-z-routes/1788180627724-57089523.png)

---

## 11. Error Handling & Troubleshooting

Most route issues trace back to a destination uri that points at the wrong scheme or address.

| Problem | Likely Cause | Fix |
|---|---|---|
| A route forwards to the wrong destination | The destination uri was misconfigured for that route | Verify the uri scheme and target address for the route |
| A load balanced route fails with unknown host | The lb scheme is missing or the service name is misspelled | Use the lb scheme and match the exact registered service name |
| Two routes conflict over the same request | Overlapping predicates were not ordered deliberately | Order routes so more specific predicates are evaluated first |
| A route id appears duplicated in logs | Two separate route definitions accidentally share an id | Give every route a unique descriptive id |

> **Note**
> 
> A route only stays correct long term when its destination uri matches how that service is deployed whether that means a load balanced service name or a fixed address.

---

## 12. Testing Performance & Security

### Testing

Verify each route forwards to its intended destination for a representative sample of matching requests.

### Performance

Route matching runs on every request so keeping the route table reasonably sized avoids unnecessary evaluation overhead.

### Security

Route destinations should never accidentally expose an internal only service to a broader path than intended.

---

## 13. Best Practices

- Give every route a clear unique id for easier debugging
- Prefer load balanced service names over fixed addresses wherever possible
- Order routes deliberately when predicates could overlap
- Review route destinations whenever a service is renamed or moved
- Keep route definitions organized by domain as the platform grows

### Key Takeaway

1. A route bundles an id a predicate and a destination uri
2. Load balanced destinations keep routes correct as services scale
3. The full route table is evaluated in order for every incoming request
4. Routes are the foundation predicates and filters attach onto

