# mTLS Fundamentals

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-mtls-fundamentals

*Mutual TLS applies certificate proof to both sides of a connection since ordinary TLS only proves the servers identity to the client.*

![Certificate based authentication covered proving identity with certificates while mutual tls applies that same certificate proof to both sides of a connection since ordinary tls only proves the servers identity to the client](../images/spring-boot-microservices-a-to-z-mtls-fundamentals/1788416045236-235744951.png)

---

## 1. What is mTLS?

The client verifies the servers certificate just like ordinary TLS.

The server also requests and verifies a certificate from the client.

The connection only completes when both verifications succeed.

> 💡 **Definition**
> 
> Mutual TLS is a connection protocol where the client verifies the servers certificate just like ordinary tls the server also requests and verifies a certificate from the client and the connection only completes when both verifications succeed.

---

## 2. Why mTLS Matters

Using ordinary TLS alone for service to service calls inside a cluster leaves the server unable to cryptographically verify which service is calling.

Requiring mutual TLS for internal service to service calls instead lets both sides cryptographically confirm exactly who they are talking to.

### What Mutual TLS Provides

- Cryptographic proof of identity on both ends of a connection
- Protection against an attacker who reaches the internal network alone
- A strong foundation for zero trust internal networking
- Encryption and identity verification handled by one unified protocol

---

## 3. Analogy: Two Diplomats Presenting Credentials

Picture two diplomats each presenting credentials before any negotiation begins where one sided identification leaves the other party unverified and both sides showing credentials means neither party is taking the other on faith.

> 💡 **Analogy**
> 
> Two diplomats each presenting credentials before any negotiation begins have one sided identification leave the other party unverified. Both sides showing credentials means neither party is taking the other on faith before talks proceed. Mutual TLS gives two services that same two way proof before any data flows.

![Two diplomats each presenting credentials before any negotiation begins where one sided identification leaves the other party unverified and both sides showing credentials means neither party is taking the other on faith](../images/spring-boot-microservices-a-to-z-mtls-fundamentals/1788416046007-983600679.png)

---

## 4. Core Concepts

A few core ideas define exactly how mutual TLS behaves.

### 4.1 Client Verifies Server

The client verifies the servers certificate just like ordinary TLS.

### 4.2 Server Verifies Client

The server also requests and verifies a certificate from the client.

### 4.3 Both Sides Must Succeed

The connection only completes when both verifications succeed.

![Core mtls ideas including the client verifies the servers certificate just like ordinary tls the server also requests and verifies a certificate from the client and the connection only completes when both verifications succeed](../images/spring-boot-microservices-a-to-z-mtls-fundamentals/1788416046661-778835059.png)

---

## 5. How It Works

Verification runs in both directions during the same handshake before any application data is exchanged.

1. A client opens a connection and the server presents its certificate
2. The client verifies the server certificate against a trusted authority
3. The server then requests a certificate back from the client
4. The server verifies the client certificate before allowing the connection

![Client opening a connection and the server presenting its certificate the client verifying the server certificate against a trusted authority the server then requesting a certificate back from the client and the server verifying the client certificate before allowing the connection](../images/spring-boot-microservices-a-to-z-mtls-fundamentals/1788416047374-778728245.png)

---

## 6. Architecture & Components

Mutual TLS typically runs through a service mesh sidecar rather than being implemented separately by every service.

- A shared internal certificate authority trusted by every service
- Per service certificates issued and rotated automatically
- A service mesh sidecar that handles handshake verification transparently
- Policies defining which internal connections require mutual TLS

| Connection Trust Choice | Tradeoff |
|---|---|
| Using ordinary tls alone for service to service calls inside a cluster | Leaves the server unable to cryptographically verify which service is calling |
| Requiring mutual tls for internal service to service calls instead | Lets both sides cryptographically confirm exactly who they are talking to |

---

## 7. Setup & Configuration

Requiring mutual TLS on a Spring Boot service needs both a server keystore and a client truststore configured together.

**yaml**

```yaml
server:
  ssl:
    key-store: classpath:server-keystore.p12
    trust-store: classpath:client-truststore.p12
    client-auth: need
```

This exact configuration requires every connecting client to present a certificate the server can verify before completing the handshake.

---

## 8. Basic Implementation

Configuring an outgoing client with its own certificate is required for that client to succeed against a service enforcing mutual TLS.

**yaml**

```yaml
spring:
  cloud:
    loadbalancer:
      ssl:
        key-store: classpath:client-keystore.p12
        key-store-password: ${CLIENT_KEYSTORE_PASSWORD}
```

This exact configuration equips the calling service with a client certificate it can present during the mutual TLS handshake.

---

## 9. Advanced Concepts

Choosing ordinary TLS alone versus mutual TLS changes whether the server can cryptographically verify who is calling it.

### 9.1 Ordinary TLS Alone

Using ordinary TLS alone for service to service calls inside a cluster leaves the server unable to cryptographically verify which service is calling.

### 9.2 Mutual TLS

Requiring mutual TLS for internal service to service calls instead lets both sides cryptographically confirm exactly who they are talking to.

![Using ordinary tls alone for service to service calls inside a cluster leaving the server unable to cryptographically verify which service is calling compared to requiring mutual tls for internal service to service calls instead which lets both sides cryptographically confirm exactly who they are talking to](../images/spring-boot-microservices-a-to-z-mtls-fundamentals/1788416048062-837809066.png)

---

## 10. Practical / Real-World Usage

An attacker reaching the internal network shows exactly how mutual TLS stops lateral movement that network access alone would allow.

- A service mesh enables mutual tls across every internal connection by default
- An attacker who joins the cluster network tries to call a protected service
- The connection fails since the attacker has no valid client certificate
- Network access alone was never enough to reach the protected service

![Service mesh enabling mutual tls across every internal connection by default an attacker who joins the cluster network trying to call a protected service and the connection failing since the attacker has no valid client certificate](../images/spring-boot-microservices-a-to-z-mtls-fundamentals/1788416048726-742275677.png)

---

## 11. Error Handling & Troubleshooting

Most mutual TLS issues trace back to a missing client certificate an untrusted authority or a keystore misconfiguration.

| Problem | Likely Cause | Fix |
|---|---|---|
| A connection fails during the handshake | The client did not present a certificate the server trusts | Configure the client with a certificate issued by the trusted authority |
| mTLS works in one environment but fails in another | Truststore contents differ between environments | Align truststore contents consistently across every environment |
| Certificate rotation breaks live connections temporarily | Rotation was not coordinated between client and server | Coordinate rotation using an overlap window for old and new certificates |
| A service mesh reports mTLS as partially enabled | Some services were not enrolled into the mesh sidecar | Enroll every internal service into the mesh sidecar consistently |

> **Note**
> 
> Mutual TLS only protects internal traffic when both client and server certificates stay valid and properly rotated on schedule.

---

## 12. Testing Performance & Security

### Testing

Verify a connection without a valid client certificate is rejected while one with a valid certificate succeeds.

### Performance

Mutual TLS adds a small fixed cost during handshake setup which a service mesh sidecar typically absorbs efficiently.

### Security

Rotate both client and server certificates regularly and use a coordinated overlap window to avoid connection failures.

---

## 13. Best Practices

- Require mutual TLS for all internal service to service traffic
- Use a service mesh sidecar to keep implementation consistent
- Rotate certificates on both sides using a coordinated overlap window
- Align truststore contents identically across every environment
- Monitor mesh enrollment to catch services missing mutual TLS coverage

### Key Takeaway

1. Mutual TLS verifies identity on both sides of a connection
2. It stops an attacker with network access alone from reaching services
3. A service mesh sidecar usually handles the mechanics transparently
4. This completes Module 32 on securing microservices across the platform

