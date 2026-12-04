# Service-to-Service Authentication

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-service-to-service-authentication-m32

*Service to service authentication is the broader pattern outbound calls follow since no human user is present so the calling service must prove its own identity.*

![The oauth2 client role covered how a service obtains a token alone while service to service authentication is the broader pattern those calls follow since no human user is present so the calling service must prove its own identity](../images/spring-boot-microservices-a-to-z-service-to-service-authentication-m32/1788327455756-183081685.png)

---

## 1. What is Service-to-Service Authentication?

Each service is registered as its own distinct identity with the auth server.

The client credentials grant lets a service authenticate without a user.

The resulting token identifies which calling service made the request.

> 💡 **Definition**
> 
> Service to service authentication is the pattern where each service is registered as its own distinct identity with the auth server the client credentials grant lets a service authenticate without a user and the resulting token identifies which calling service made the request.

---

## 2. Why Service-to-Service Authentication Matters

Sharing one client id and secret across all internal services makes it impossible to tell which service made a given call.

Giving each service its own registered client identity instead keeps every call attributable to the exact service that made it.

### What Per Service Identity Provides

- Clear attribution of every internal call to a specific service
- Faster incident investigation when unexpected traffic appears
- The ability to revoke one service's credentials without affecting others
- A foundation for fine grained authorization decisions per caller

---

## 3. Analogy: Sealed Courier Packets With Badge Ids

Picture two company offices exchanging sealed courier packets with badge ids where neither office sends a human employee along with every packet and the receiving office checks the badge id stamped on the seal before accepting.

> 💡 **Analogy**
> 
> Two company offices exchanging sealed courier packets with badge ids have neither office send a human employee along with every packet. The receiving office checks the badge id stamped on the seal before accepting the packet as legitimate. Service to service authentication gives each service that same stamped identity on every call it makes.

![Two company offices exchanging sealed courier packets with badge ids where neither office sends a human employee along with every packet and the receiving office checks the badge id stamped on the seal before accepting](../images/spring-boot-microservices-a-to-z-service-to-service-authentication-m32/1788327456340-939121561.png)

---

## 4. Core Concepts

A few core ideas define exactly how service to service authentication behaves.

### 4.1 Distinct Registered Identities

Each service is registered as its own distinct identity with the auth server.

### 4.2 The Client Credentials Grant

The client credentials grant lets a service authenticate without a user.

### 4.3 Attributable Tokens

The resulting token identifies which calling service made the request.

![Core service identity ideas including each service is registered as its own distinct identity with the auth server the client credentials grant lets a service authenticate without a user and the resulting token identifies which calling service made the request](../images/spring-boot-microservices-a-to-z-service-to-service-authentication-m32/1788327456912-119816989.png)

---

## 5. How It Works

A registered identity for the calling service travels through the token into every downstream verification check.

1. Service A registers its own client id and secret with the auth server
2. Service A requests a token using its registered credentials
3. The token carries a claim identifying Service A as the caller
4. Service B verifies the token and reads that caller identity claim

![Service a registering its own client id and secret with the auth server service a requesting a token using its registered credentials the token carrying a claim identifying service a as the caller and service b verifying the token and reading that caller identity claim](../images/spring-boot-microservices-a-to-z-service-to-service-authentication-m32/1788327457506-436025203.png)

---

## 6. Architecture & Components

Distinct per service identities require a registration entry and credential storage for every service in the platform.

- A unique client registration per service on the auth server
- Securely stored per service client secrets
- A caller identity claim embedded in every issued token
- Authorization rules that can key off the caller identity claim

| Identity Model Choice | Tradeoff |
|---|---|
| Sharing one client id and secret across all internal services | Makes it impossible to tell which service made a given call |
| Giving each service its own registered client identity instead | Keeps every call attributable to the exact service that made it |

---

## 7. Setup & Configuration

Registering a distinct client per service needs only a unique client id under each service's own configuration block.

**yaml**

```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          inventory-client:
            provider: platform
            client-id: billing-service
            client-secret: ${CLIENT_SECRET}
            authorization-grant-type: client_credentials
```

This exact configuration gives the billing service its own distinct client id separate from every other calling service.

---

## 8. Basic Implementation

Reading the caller identity claim inside a downstream service confirms exactly which service made the request.

**java**

```java
@GetMapping("/stock")
public Stock stock(@AuthenticationPrincipal Jwt jwt) {
    String caller = jwt.getClaimAsString("client_id");
    log.info("stock request from caller");
    return stockService.getStock();
}
```

This exact endpoint reads the client id claim confirming which registered service identity made the incoming call.

---

## 9. Advanced Concepts

Choosing a shared credential versus per service identities changes whether calls stay attributable during an investigation.

### 9.1 Shared Credentials

Sharing one client id and secret across all internal services makes it impossible to tell which service made a given call.

### 9.2 Per Service Identities

Giving each service its own registered client identity instead keeps every call attributable to the exact service that made it.

![Sharing one client id and secret across all internal services making it impossible to tell which service made a given call compared to giving each service its own registered client identity instead which keeps every call attributable to the exact service that made it](../images/spring-boot-microservices-a-to-z-service-to-service-authentication-m32/1788327458092-15280300.png)

---

## 10. Practical / Real-World Usage

Investigating a suspicious burst of traffic shows exactly how per service identity turns a scary alert into a routine fix.

- A suspicious burst of write calls hits an inventory service overnight
- An engineer checks the token claims on those requests for caller identity
- The claims point directly to one misconfigured batch job service not an attacker
- The batch job configuration is fixed without a wider security response

![Suspicious burst of write calls hitting an inventory service overnight an engineer checking the token claims on those requests for caller identity and the claims pointing directly to one misconfigured batch job service not an attacker](../images/spring-boot-microservices-a-to-z-service-to-service-authentication-m32/1788327458659-694896682.png)

---

## 11. Error Handling & Troubleshooting

Most service to service authentication issues trace back to a shared credential a misregistered client or missing claim mapping.

| Problem | Likely Cause | Fix |
|---|---|---|
| Calls cannot be attributed to a specific service | Multiple services share the same client credentials | Register a distinct client identity for each service |
| A service cannot authenticate at all | Its client registration was never added to the auth server | Register the missing service as its own client |
| Downstream authorization ignores caller identity | The client id claim is not mapped into authorization rules | Map the client id claim into a usable authority for rules |
| Investigations cannot trace a call back to its source | Logs never capture the caller identity claim from tokens | Log the client id claim on every authenticated request |

> **Note**
> 
> Service to service authentication only delivers accountability when every service is registered as its own distinct identity rather than sharing credentials.

---

## 12. Testing Performance & Security

### Testing

Verify a call from one service carries a token whose client id claim correctly identifies that service.

### Performance

Per service client credentials add no meaningful overhead compared to a shared credential model.

### Security

Store each service's client secret separately so revoking one compromised credential never affects other services.

---

## 13. Best Practices

- Register a distinct client identity for every service
- Store client secrets separately per service
- Log the caller identity claim on every authenticated request
- Use caller identity in authorization decisions where relevant
- Rotate credentials independently per service when compromised

### Key Takeaway

1. Service to service authentication proves identity without a user
2. Per service client identities keep every call attributable
3. Shared credentials remove accountability across the platform
4. The next topic covers authentication enforced at the gateway

