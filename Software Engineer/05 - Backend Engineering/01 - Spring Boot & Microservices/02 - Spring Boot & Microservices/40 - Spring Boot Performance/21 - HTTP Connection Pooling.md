# HTTP Connection Pooling

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-http-connection-pooling

*HTTP connection pooling reuses outbound connections to other services instead of opening a fresh one for every call.*

![An outbound call needing a connection that is reused from the HTTP connection pool before a response is received](../images/spring-boot-microservices-a-to-z-http-connection-pooling/1788694689281-389898629.png)

---

## 1. What is HTTP Connection Pooling?

HTTP connection pooling keeps a set of open connections to external services ready for reuse across many calls.

This is the exact same idea as the database connection pooling covered earlier in this module applied to outbound HTTP calls instead.

Every microservice architecture involves services calling other services over HTTP constantly.

Opening a brand new TCP connection and negotiating TLS for every single outbound call is expensive and unnecessary.

The next topic in this module covers the WebClient specific version of this exact same idea.

> 💡 **Definition**
> 
> HTTP connection pooling is a technique that reuses open connections to an external service across many outbound calls instead of opening a new connection for each one.

---

## 2. Why HTTP Connection Pooling Matters

A microservice that calls several downstream services on every request pays connection setup cost repeatedly without pooling.

That cost compounds quickly under real traffic and directly adds to overall response latency.

### What HTTP Connection Pooling Provides

- Lower latency for outbound calls by skipping repeated connection setup
- Reduced load on downstream services from constant new connection churn
- Better throughput for services that make many outbound calls per request
- A bounded and predictable number of open connections per target host

---

## 3. Analogy: A Taxi Stand With Waiting Cars

A taxi stand with cars already waiting gets passengers moving far faster than calling for a brand new cab every single time.

> 💡 **Analogy**
> 
> A busy taxi stand keeps a small fleet of cars waiting right outside a building entrance. A passenger walks up and leaves within moments in an already waiting car. Calling a dispatch center and waiting for a brand new car to arrive from across town for every single passenger would be painfully slow by comparison. An HTTP connection pool keeps a similar fleet of already established connections ready for outbound calls. A request borrows an open connection instead of paying the full cost of establishing a brand new one from scratch.

![A passenger arriving and taking an already waiting taxi from the fleet for a fast departure](../images/spring-boot-microservices-a-to-z-http-connection-pooling/1788694689912-601089006.png)

---

## 4. Core Concepts

A pooled HTTP client shares the same core ideas as a database connection pool.

### 4.1 Connection Manager

Apache HttpClient's PoolingHttpClientConnectionManager maintains a pool of reusable connections organized per target host.

### 4.2 Max Total And Max Per Route

These settings bound the total number of pooled connections and how many of them can point at any single target host.

### 4.3 Keep Alive

HTTP keep alive allows a single TCP connection to serve multiple sequential requests instead of closing after each one.

### 4.4 Connection Time To Live

A time to live setting recycles connections periodically to avoid serving stale or broken connections indefinitely.

---

## 5. How It Works

A pooled RestTemplate call moves through a familiar borrow and return cycle.

1. Application code makes an outbound call through a RestTemplate backed by a pooled connection manager
2. The connection manager checks whether an idle connection to that target host already exists
3. If one exists it gets reused immediately without a new handshake
4. If none exists and the pool has room a new connection is established for that host
5. The response is received over that connection
6. The connection returns to the pool ready for the next call to the same host

---

## 6. Architecture & Components

A pooled HTTP client setup shares several architectural parallels with the database pooling covered earlier in this module.

- PoolingHttpClientConnectionManager tracking pooled connections per route
- RestTemplate or a similar HTTP client using that connection manager
- Keep alive strategy governing how long an idle connection stays usable
- Timeout settings covering connection establishment and socket read time

| Without Pooling | With Pooling |
|---|---|
| New TCP handshake per outbound call | Handshake reused across many calls |
| TLS negotiation repeated constantly | TLS negotiation paid once per connection |
| Downstream service sees constant new connections | Downstream service sees a stable connection count |

---

## 7. Setup & Configuration

A pooled RestTemplate is configured by building a connection manager and wiring it into the HTTP client.

**java**

```java
@Configuration
public class RestTemplateConfig {

    @Bean
    public RestTemplate restTemplate() {
        PoolingHttpClientConnectionManager connectionManager = new PoolingHttpClientConnectionManager();
        connectionManager.setMaxTotal(100);
        connectionManager.setDefaultMaxPerRoute(20);

        CloseableHttpClient httpClient = HttpClients.custom()
                .setConnectionManager(connectionManager)
                .evictIdleConnections(TimeValue.ofSeconds(30))
                .build();

        return new RestTemplate(new HttpComponentsClientHttpRequestFactory(httpClient));
    }
}
```

evictIdleConnections periodically clears out connections that have sat unused long enough to risk being closed by the remote server anyway.

---

## 8. Basic Implementation

Once configured the pooled RestTemplate is used exactly like any other RestTemplate bean.

**java**

```java
@Service
public class InventoryClient {

    private final RestTemplate restTemplate;

    public InventoryClient(RestTemplate restTemplate) {
        this.restTemplate = restTemplate;
    }

    public InventoryStatus checkStock(String sku) {
        return restTemplate.getForObject("/inventory/{sku}", InventoryStatus.class, sku);
    }
}
```

Every call through this client automatically benefits from connection reuse without any change to the calling code itself.

---

## 9. Advanced Concepts

Two refinements matter once a basic pooled client is already in place.

### 9.1 Sizing Per Route Correctly

A service calling many different downstream hosts needs its per route limit sized so no single host can monopolize the entire pool.

### 9.2 Combining With Circuit Breaking

Connection pooling handles efficiency while a circuit breaker handles resilience. The two work well together but solve different problems.

---

## 10. Practical / Real-World Usage

Picture a checkout service that calls an inventory service and a pricing service on nearly every single request.

- The team notices high latency from repeated TLS handshakes on both outbound calls
- A pooled RestTemplate is introduced with reasonable max total and per route limits
- Both outbound calls start reusing already established connections
- Overall checkout latency drops measurably under the same real traffic

---

## 11. Error Handling & Troubleshooting

Pooled HTTP client problems tend to mirror the same patterns seen with database connection pools.

| Problem | Likely Cause | Fix |
|---|---|---|
| Outbound calls to one host are slow under load | Max per route limit is too small for that host's real traffic | Raise the per route limit for that specific target |
| Occasional connection reset errors | A stale pooled connection was reused after the server closed it | Configure connection time to live and idle eviction |
| Overall pool exhausted under load | Max total connections is too small for combined outbound traffic | Raise max total based on measured concurrent outbound demand |

> **Note**
> 
> A stale connection error after a period of low traffic is a classic sign that idle eviction was never configured.

---

## 12. Testing Performance & Security

### Testing

Load test outbound call heavy endpoints to confirm pooled connections behave correctly under real concurrency.

### Performance

Connection pooling for outbound calls is just as impactful as database connection pooling for services with heavy service to service traffic.

### Security

Ensure pooled connections still validate TLS certificates correctly rather than reusing a connection that skipped proper verification.

---

## 13. Best Practices

- Size max total and max per route based on real measured outbound traffic
- Configure idle eviction and connection time to live to avoid stale connections
- Give each downstream host its own reasonable per route limit
- Pair connection pooling with proper timeouts rather than relying on defaults
- Monitor pool usage for outbound clients just as closely as database pools

### Key Takeaway

1. HTTP connection pooling reuses outbound connections instead of paying handshake cost repeatedly
2. It mirrors the same core ideas as the database connection pooling covered earlier in this module
3. Max total and max per route settings control both efficiency and fairness across hosts
4. The next topic in this module covers the same idea for reactive WebClient calls

