# Retry

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-retry-m27

*The Retry filter automatically resends a request after a transient failure and it lives inside the gateway's own filter chain not inside any service that would otherwise need its own retry logic.*

![Gateway timeout covered bounding how long a forwarded call waits while the retry filter automatically resends a request after a transient failure since it lives inside the gateway's own filter chain not inside any service](../images/spring-boot-microservices-a-to-z-retry-m27/1788181865298-804453125.png)

---

## 1. What is the Gateway Retry Filter?

A max attempts setting bounds how many times a request is resent.

Status codes and methods can be scoped to what is safe to retry.

Backoff spaces out attempts instead of retrying instantly.

> 💡 **Definition**
> 
> The gateway Retry filter is a built in filter that automatically resends a failed request up to a configured maximum number of attempts scoped to specific status codes and http methods with backoff spacing between tries.

---

## 2. Why the Retry Filter Matters

Retrying non idempotent requests like a payment submission blindly risks duplicate side effects such as charging a customer twice.

Scoping retry to safe idempotent methods and statuses instead avoids duplicate effects while still recovering from blips.

### What The Retry Filter Provides

- Automatic recovery from brief transient network or service blips
- Centralized retry logic instead of duplicated code in every service
- Explicit scoping to avoid retrying unsafe non idempotent operations
- Backoff spacing that avoids hammering an already struggling destination

---

## 3. Analogy: A Redial Button

Picture a redial button on an old telephone after a busy signal where the caller does not give up after one busy tone and pressing redial a second time often gets through fine.

> 💡 **Analogy**
> 
> A redial button on an old telephone after a busy signal has the caller not give up after one busy tone. Pressing redial a second time often gets through fine since the busy signal was only momentary. The gateway retry filter redials a failed call that exact same automatic way.

![A redial button on an old telephone after a busy signal where the caller does not give up after one busy tone and pressing redial a second time often gets through fine](../images/spring-boot-microservices-a-to-z-retry-m27/1788181865870-798662634.png)

---

## 4. Core Concepts

A few core ideas define exactly how the gateway retry filter behaves.

### 4.1 Max Attempts

A max attempts setting bounds how many times a request is resent.

### 4.2 Scoped Eligibility

Status codes and methods can be scoped to what is safe to retry.

### 4.3 Backoff

Backoff spaces out attempts instead of retrying instantly.

![Core gateway retry ideas including a max attempts setting bounds how many times a request is resent status codes and methods can be scoped to what is safe to retry and backoff spaces out attempts instead of retrying instantly](../images/spring-boot-microservices-a-to-z-retry-m27/1788181866440-538708393.png)

---

## 5. How It Works

Eligibility checking and backoff spacing together determine whether and when a failed call gets resent.

1. A forwarded request fails with a transient error status
2. The retry filter checks if that status and method are eligible
3. An eligible failure is resent after the configured backoff delay
4. Retries stop once max attempts is reached or the call succeeds

![Forwarded request failing with a transient error status the retry filter checking if that status and method are eligible an eligible failure being resent after the configured backoff delay and retries stopping once max attempts is reached or the call succeeds](../images/spring-boot-microservices-a-to-z-retry-m27/1788181867037-151679681.png)

---

## 6. Architecture & Components

The gateway Retry filter combines eligibility rules attempt limits and backoff timing into one route level filter.

- A max attempts limit bounding total retries per request
- A status code and http method eligibility list
- A backoff configuration controlling delay between attempts
- Integration with gateway timeout to bound total elapsed retry time

| Retry Scope | Tradeoff |
|---|---|
| Retrying non idempotent requests like a payment submission blindly | Risks duplicate side effects such as charging a customer twice |
| Scoping retry to safe idempotent methods and statuses instead | Avoids duplicate effects while still recovering from blips |

---

## 7. Setup & Configuration

The Retry filter accepts max attempts eligible statuses and backoff directly in route configuration.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: catalog-route uri: lb://catalog-service predicates: - Path=/catalog/** filters: - name: Retry args: retries: 3 statuses: BAD_GATEWAY,SERVICE_UNAVAILABLE methods: GET backoff: firstBackoff: 100ms maxBackoff: 500ms
```

This exact filter retries only GET requests that failed with a bad gateway or service unavailable status up to three times with growing backoff.

---

## 8. Basic Implementation

The programmatic RouteLocatorBuilder api expresses the identical retry behavior for teams that prefer code over yaml.

**java**

```java
@Bean
public RouteLocator routes(RouteLocatorBuilder builder) { return builder.routes().route("catalog", r -> r.path("/catalog/**").filters(f -> f.retry(retryConfig -> retryConfig.setRetries(3).setMethods(org.springframework.http.HttpMethod.GET))).uri("lb://catalog-service")).build();
}
```

This exact bean applies the same GET only retry policy using the programmatic RouteLocatorBuilder api.

---

## 9. Advanced Concepts

Choosing blind retry versus scoped retry dramatically affects whether retrying introduces new bugs of its own.

### 9.1 Blind Retry

Retrying non idempotent requests like a payment submission blindly risks duplicate side effects such as charging a customer twice.

### 9.2 Scoped Retry

Scoping retry to safe idempotent methods and statuses instead avoids duplicate effects while still recovering from blips.

![Retrying non idempotent requests like a payment submission blindly risking duplicate side effects such as charging a customer twice compared to scoping retry to safe idempotent methods and statuses instead avoiding duplicate effects while still recovering from blips](../images/spring-boot-microservices-a-to-z-retry-m27/1788181867636-576549677.png)

---

## 10. Practical / Real-World Usage

A brief network blip on a catalog lookup shows exactly how the retry filter recovers transparently.

- A brief network blip causes one call to the catalog service to fail
- The gateway's retry filter resends that GET request automatically
- The second attempt succeeds and the caller never notices anything
- No custom retry code was ever written inside the catalog service

![Brief network blip causing one call to the catalog service to fail with the gateway's retry filter resending that get request automatically so the second attempt succeeds and the caller never notices anything](../images/spring-boot-microservices-a-to-z-retry-m27/1788181868220-399393419.png)

---

## 11. Error Handling & Troubleshooting

Most gateway retry issues trace back to retrying an unsafe operation or backoff that is too aggressive.

| Problem | Likely Cause | Fix |
|---|---|---|
| A payment gets charged more than once | A non idempotent POST route had retry enabled without safeguards | Scope retry to idempotent methods or add idempotency keys before retrying |
| Retries make an already struggling service worse | Backoff is too short or max attempts is too high | Widen backoff and lower max attempts for that route |
| A retried request never succeeds | The underlying failure is not transient and retry cannot help | Investigate the root cause rather than relying on retry to mask it |
| Total request latency spikes unexpectedly | Retries combined with gateway timeout were not tuned together | Ensure total retry time stays within the configured gateway timeout |

> **Note**
> 
> The gateway retry filter only helps when it is scoped to idempotent operations and transient failure statuses rather than applied blindly to every route.

---

## 12. Testing Performance & Security

### Testing

Simulate a transient failure followed by success and verify the retry filter recovers the request as expected.

### Performance

Backoff spacing between retries prevents adding extra load onto an already struggling destination service.

### Security

Retry should never be applied to routes carrying non idempotent operations without additional safeguards like idempotency keys.

---

## 13. Best Practices

- Scope retry strictly to idempotent methods and transient status codes
- Combine backoff with a reasonable max attempts limit
- Coordinate retry timing with the route's configured gateway timeout
- Add idempotency keys before ever retrying a write operation
- Monitor retry rates as an early signal of degrading dependencies

### Key Takeaway

1. The gateway Retry filter automatically resends eligible failed requests
2. Scoping it to idempotent methods and statuses avoids dangerous duplicate effects
3. Backoff spacing protects a struggling destination from repeated hammering
4. It works alongside gateway timeout to bound total retry time predictably

