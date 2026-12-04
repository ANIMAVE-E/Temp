# Endpoint Exposure

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-endpoint-exposure

*Endpoint exposure controls exactly which Actuator endpoints are reachable over HTTP with only a small safe set exposed by default.*

![Every registered endpoint filtered through exposure configuration down to a small safe default set reachable over HTTP](../images/spring-boot-microservices-a-to-z-endpoint-exposure/1788101228176-34829656.png)

---

## 1. What is Endpoint Exposure?

Endpoint exposure is a separate concept from simply being registered inside the application.

Spring Boot exposes only a small safe default set of endpoints such as health and info over HTTP out of the box.

Every other endpoint including sensitive ones like env and heapdump earlier in this module must be explicitly included before becoming reachable.

This differs from an endpoint being enabled at all which is a separate distinct setting covered later in this topic.

> 💡 **Definition**
> 
> Endpoint exposure controls exactly which registered Actuator endpoints are reachable over HTTP with only a small safe set exposed by default.

---

## 2. Why Endpoint Exposure Matters

Many of the sensitive endpoints would pose a genuine security risk if reachable by default.

Spring Boot's conservative default exposure list is a deliberate safety choice a team should understand before changing it.

### What Endpoint Exposure Provides

- A safe conservative default set of reachable endpoints out of the box
- Explicit opt in control over which additional endpoints become reachable
- A clear separation between an endpoint simply existing and it being reachable
- A configuration surface deliberately designed to encourage safe defaults

---

## 3. Analogy: Exhibits On Public Display Versus Sitting In The Archive

Think of endpoint exposure like a museum deciding which exhibits are on public display versus which items sit in the archive even though both technically belong to the collection.

> 💡 **Analogy**
> 
> A museum owns far more items than it puts on public display at any given time. Most items sit safely in the archive unless a curator deliberately decides to exhibit them. Endpoint exposure works that exact same way keeping most Actuator endpoints safely in the archive unless a team deliberately decides to expose them.

![A museum collection split between exhibits on public display and items sitting in the archive](../images/spring-boot-microservices-a-to-z-endpoint-exposure/1788101228798-154342000.png)

---

## 4. Core Concepts

A few properties and one important distinction cover how exposure works.

### 4.1 The exposure include Property

This property explicitly lists which endpoint ids should be reachable over HTTP.

### 4.2 The exposure exclude Property

This property explicitly removes specific endpoint ids from an otherwise broader inclusion list.

### 4.3 Enabled Versus Exposed

An endpoint being enabled means it exists at all inside the application while being exposed means it is reachable over HTTP. Both conditions must be true for it to respond to a request.

![Exposure concepts including the include property the exclude property and the enabled versus exposed distinction](../images/spring-boot-microservices-a-to-z-endpoint-exposure/1788101229466-679567517.png)

---

## 5. How It Works

Both the enabled and exposed conditions must be satisfied before a request can reach an endpoint.

1. An endpoint is registered internally as part of the application
2. Spring Boot checks whether that endpoint is enabled at all
3. A disabled endpoint is never reachable regardless of exposure configuration
4. An enabled endpoint is then checked against the configured exposure list
5. Only an endpoint that is both enabled and included in the exposure list responds to HTTP requests

![An endpoint checked first for being enabled and then for being included in the exposure list before it becomes reachable](../images/spring-boot-microservices-a-to-z-endpoint-exposure/1788101230263-198781815.png)

---

## 6. Architecture & Components

A few configuration properties together control exactly what a client can reach.

- management.endpoints.web.exposure.include listing exposed endpoint ids
- management.endpoints.web.exposure.exclude removing specific ids from that list
- management.endpoint.id.enabled controlling whether one specific endpoint exists at all
- Spring Boot's conservative default exposure set covering only health by default in recent versions

| Setting | Purpose |
|---|---|
| exposure.include | Lists which endpoints are reachable over HTTP |
| exposure.exclude | Removes specific endpoints from an inclusion list |
| endpoint.id.enabled | Controls whether one specific endpoint exists at all |

---

## 7. Setup & Configuration

Explicitly listing additional endpoints to expose extends beyond the conservative default set.

**yaml**

```yaml
management: endpoints: web: exposure: include: health, info, metrics
```

This configuration exposes exactly health info and metrics over HTTP without touching any more sensitive endpoint.

---

## 8. Basic Implementation

Excluding one specific endpoint from a broader inclusion list applies finer grained control.

**yaml**

```yaml
management: endpoints: web: exposure: include: "*" exclude: env, heapdump
```

This exposes every endpoint except env and heapdump which stay explicitly excluded despite the wildcard inclusion.

---

## 9. Advanced Concepts

The wildcard inclusion pattern and the per endpoint enabled flag both deserve careful attention.

### 9.1 The Danger Of Wildcard Exposure

Setting exposure.include to a wildcard exposes every single endpoint including the most sensitive ones. This should almost never be used in production without very deliberate exclusions.

### 9.2 Disabling An Endpoint Entirely

**yaml**

```yaml
management: endpoint: shutdown: enabled: false
```

Disabling an endpoint entirely through its own enabled flag removes it completely regardless of any exposure configuration.

![A wildcard inclusion exposing every endpoint including sensitive ones which is dangerous in production](../images/spring-boot-microservices-a-to-z-endpoint-exposure/1788101231190-672495866.png)

---

## 10. Practical / Real-World Usage

Temporarily exposing the beans endpoint for debugging shows exposure configuration used deliberately and safely.

- A team needs the beans endpoint covered earlier in this module for active debugging
- beans is temporarily added to the exposure include list
- The endpoint becomes reachable for the duration of that investigation
- It is removed from the exposure list again once the debugging session finishes

![A team temporarily adding beans to the exposure include list for debugging and removing it afterward](../images/spring-boot-microservices-a-to-z-endpoint-exposure/1788101232297-453524460.png)

---

## 11. Error Handling & Troubleshooting

Most endpoint exposure problems come from confusing enabled with exposed or an overly broad wildcard.

| Problem | Likely Cause | Fix |
|---|---|---|
| An endpoint returns 404 despite being enabled | It was never added to the exposure include list | Add the specific endpoint id to management.endpoints.web.exposure.include |
| Sensitive endpoints are unexpectedly reachable | A wildcard was used for exposure.include without deliberate exclusions | Replace the wildcard with an explicit list or add careful exclusions |
| A configuration change to exposure has no effect | The application was never restarted after the configuration change | Restart the application to apply the updated exposure configuration |
| An endpoint remains reachable despite being excluded | It was included through a different overlapping configuration source | Check every configuration source contributing to the final exposure list |

> **Note**
> 
> Never use a wildcard for exposure.include in production without deliberate exclusions. This single setting is one of the most common ways Actuator gets accidentally exposed too broadly.

---

## 12. Testing Performance & Security

### Testing

Test that only the intended endpoints are reachable by checking each one against the configured exposure list directly.

### Performance

Exposure filtering itself adds no meaningful performance overhead since it is checked once during request routing.

### Security

Combine exposure configuration with the Actuator security covered in the previous topic for genuine defense in depth rather than relying on exposure alone.

---

## 13. Best Practices

- Start from Spring Boot's conservative default exposure set rather than a wildcard
- Explicitly list exactly which additional endpoints need exposure
- Combine exposure configuration with proper Actuator security for defense in depth
- Remove a temporarily exposed sensitive endpoint once its debugging purpose is done
- Review the full exposure configuration explicitly before every production deployment

### Key Takeaway

1. Endpoint exposure controls which registered endpoints are reachable over HTTP
2. Only a small safe default set is exposed automatically out of the box
3. Enabled and exposed are two distinct conditions that must both be true
4. Wildcard inclusion is dangerous without deliberate exclusions

