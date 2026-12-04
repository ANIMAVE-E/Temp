# Why Distributed Tracing

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-why-distributed-tracing

*Distributed tracing opens a module about following one request across many services since a single user action can touch dozens of services before it finishes and returns a response.*

![Resilience4j metrics closed out the resilience module while distributed tracing opens a module about following one request across many services since a single user action can touch dozens of services before it finishes](../images/spring-boot-microservices-a-to-z-why-distributed-tracing/1788280987652-875440971.png)

---

## 1. What is Distributed Tracing?

Logs alone only show what happened inside one service at a time.

A request spanning many services needs a way to be followed end to end.

Distributed tracing connects those separate log entries into one timeline.

> 💡 **Definition**
> 
> Distributed tracing is the practice of following one request as it passes through many services connecting each service's separate log entries into a single end to end timeline.

---

## 2. Why Distributed Tracing Matters

Debugging a slow request by manually searching logs across every service takes hours and relies on guessing which services were even involved.

Debugging the same request with distributed tracing instead shows the full path and timing in one view within minutes.

### What Distributed Tracing Provides

- A single view of a request's full path across every service it touched
- Dramatically faster root cause analysis during an incident
- Visibility into exactly where time was spent along the way
- No guessing about which services were even involved in a slow request

---

## 3. Analogy: A Package Tracking Number

Picture a package tracking number following one parcel across many facilities where each facility scans the same number as the parcel passes through and anyone can see the full journey from one place without calling every depot.

> 💡 **Analogy**
> 
> A package tracking number following one parcel across many facilities has each facility scan the same number as the parcel passes through. Anyone can see the full journey from one place without calling every depot along the route. Distributed tracing follows a request that same unified way.

![A package tracking number following one parcel across many facilities where each facility scans the same number as the parcel passes through and anyone can see the full journey from one place without calling every depot](../images/spring-boot-microservices-a-to-z-why-distributed-tracing/1788280988208-913075193.png)

---

## 4. Core Concepts

A few core ideas define exactly why distributed tracing exists as a discipline.

### 4.1 The Limits Of Logs Alone

Logs alone only show what happened inside one service at a time.

### 4.2 Following A Request End To End

A request spanning many services needs a way to be followed end to end.

### 4.3 Connecting Separate Logs

Distributed tracing connects those separate log entries into one timeline.

![Core distributed tracing motivation ideas including logs alone only show what happened inside one service at a time a request spanning many services needs a way to be followed end to end and distributed tracing connects those separate log entries into one timeline](../images/spring-boot-microservices-a-to-z-why-distributed-tracing/1788280988795-913015351.png)

---

## 5. How It Works

A single request touching several services shows exactly why tracing matters more than isolated logs.

1. A request enters the platform through the gateway
2. It touches several services each doing its own piece of the work
3. Without tracing each service's logs sit isolated from the others
4. With tracing every service records against the same shared request identity

![Request entering the platform through the gateway it touching several services each doing its own piece of the work without tracing each service's logs sitting isolated from the others and with tracing every service recording against the same shared request identity](../images/spring-boot-microservices-a-to-z-why-distributed-tracing/1788280989408-357500715.png)

---

## 6. Architecture & Components

Distributed tracing introduces a shared identity and timeline concept spanning every service on a platform.

- A shared request identity propagated across every service call
- Per service timing and outcome recorded against that identity
- A tracing backend assembling every piece into one visual timeline
- Integration with logs and metrics for full observability

| Debugging Approach | Tradeoff |
|---|---|
| Debugging a slow request by manually searching logs across every service | Takes hours and relies on guessing which services were even involved |
| Debugging the same request with distributed tracing instead | Shows the full path and timing in one view within minutes |

---

## 7. Setup & Configuration

Adding the tracing starter is the first step toward following requests across an entire platform.

**gradle**

```gradle
dependencies {
    implementation 'io.micrometer:micrometer-tracing-bridge-brave'
    implementation 'io.zipkin.reporter2:zipkin-reporter-brave'
}
```

This exact dependency pair introduces the tracing instrumentation explored throughout the rest of this module.

---

## 8. Basic Implementation

Enabling tracing sample probability is enough to start collecting end to end request timelines.

**yaml**

```yaml
management:
  tracing:
    sampling:
      probability: 1.0
```

This exact configuration traces every request during initial rollout so the full path becomes visible for any call made through the platform.

---

## 9. Advanced Concepts

Choosing manual log correlation versus distributed tracing dramatically affects how fast a team can diagnose a cross service issue.

### 9.1 Manual Log Correlation

Debugging a slow request by manually searching logs across every service takes hours and relies on guessing which services were even involved.

### 9.2 Distributed Tracing

Debugging the same request with distributed tracing instead shows the full path and timing in one view within minutes.

![Debugging a slow request by manually searching logs across every service taking hours and relying on guessing which services were even involved compared to debugging the same request with distributed tracing instead showing the full path and timing in one view within minutes](../images/spring-boot-microservices-a-to-z-why-distributed-tracing/1788280990080-927797243.png)

---

## 10. Practical / Real-World Usage

A slow checkout report shows exactly how distributed tracing narrows down a problem quickly.

- A customer reports a checkout that took eleven seconds to complete
- An engineer opens the trace for that exact request by its trace id
- The slow span inside one inventory call is visible immediately
- The fix is scoped precisely without guessing across the whole platform

![Customer reporting a checkout that took eleven seconds to complete with an engineer opening the trace for that exact request by its trace id so the slow span inside one inventory call is visible immediately](../images/spring-boot-microservices-a-to-z-why-distributed-tracing/1788280990643-657889142.png)

---

## 11. Error Handling & Troubleshooting

Most gaps in tracing coverage trace back to a service that was never instrumented or a broken propagation link.

| Problem | Likely Cause | Fix |
|---|---|---|
| A trace breaks partway through a request journey | One service in the chain never added tracing instrumentation | Add tracing dependencies consistently to every service |
| Two related spans appear as separate unrelated traces | The shared request identity was not propagated between calls | Verify propagation headers are forwarded on every outbound call |
| Traces are missing for most requests | Sampling probability is set too low for the current investigation | Raise sampling probability temporarily while debugging |
| Trace data adds noticeable overhead in production | Sampling was left at full capture after initial rollout | Reduce sampling probability once baseline tracing is established |

> **Note**
> 
> Distributed tracing only delivers full value once every service in a request path participates in the shared tracing identity.

---

## 12. Testing Performance & Security

### Testing

Verify a request touching multiple services produces one connected trace covering every hop.

### Performance

Sampling probability lets a platform balance tracing visibility against the overhead of capturing every single request.

### Security

Trace data should avoid capturing sensitive payload content and stay limited to metadata relevant for debugging.

---

## 13. Best Practices

- Instrument every service consistently rather than leaving gaps
- Tune sampling probability based on real traffic volume and needs
- Verify propagation headers forward correctly across every call type
- Avoid capturing sensitive data in trace metadata
- Treat tracing as a core observability tool alongside logs and metrics

### Key Takeaway

1. Distributed tracing follows one request across every service it touches
2. It connects otherwise isolated per service logs into a single timeline
3. It dramatically speeds up debugging compared to manual log correlation
4. The rest of this module covers the concrete pieces that make tracing work

