# Certificate-based Authentication

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-certificate-based-authentication

*Certificate based authentication proves identity using cryptographic certificates since a password can be guessed or stolen while a certificate carries its own proof.*

![Secret management covered protecting passwords and tokens while certificate based authentication proves identity using cryptographic certificates since a password can be guessed or stolen while a certificate carries its own proof](../images/spring-boot-microservices-a-to-z-certificate-based-authentication/1788415951505-522848430.png)

---

## 1. What is Certificate-based Authentication?

A certificate authority issues a certificate bound to one specific identity.

The holder proves ownership by proving knowledge of the matching private key.

A verifier checks the certificate chain back to a trusted authority.

> 💡 **Definition**
> 
> Certificate based authentication is a method where a certificate authority issues a certificate bound to one specific identity the holder proves ownership by proving knowledge of the matching private key and a verifier checks the certificate chain back to a trusted authority.

---

## 2. Why Certificate-based Authentication Matters

Using a shared password for a service that calls highly sensitive endpoints leaves identity proof resting on a secret that can be copied or leaked.

Using a certificate bound to a private key that never leaves the service instead makes identity proof rest on something that cannot be copied without the key.

### What Certificate Based Identity Provides

- Identity proof that cannot be copied by simply reading a config value
- A cryptographic chain of trust back to a known authority
- Stronger protection for the most sensitive service to service calls
- Resistance to a leaked token alone being enough to impersonate a caller

---

## 3. Analogy: A Passport

Picture a passport issued by a trusted government rather than a handwritten note where anyone can write a note claiming to be someone and a passport carries a seal that only a trusted authority could have issued.

> 💡 **Analogy**
> 
> A passport issued by a trusted government rather than a handwritten note has anyone write a note claiming to be someone. A passport carries a seal that only a trusted authority could have issued and forged copies stand out under inspection. Certificate based authentication gives services that same passport level proof of identity.

![A passport issued by a trusted government rather than a handwritten note where anyone can write a note claiming to be someone and a passport carries a seal that only a trusted authority could have issued](../images/spring-boot-microservices-a-to-z-certificate-based-authentication/1788415952087-275086619.png)

---

## 4. Core Concepts

A few core ideas define exactly how certificate based authentication behaves.

### 4.1 Issuance By An Authority

A certificate authority issues a certificate bound to one specific identity.

### 4.2 Proof Of Key Ownership

The holder proves ownership by proving knowledge of the matching private key.

### 4.3 Chain Verification

A verifier checks the certificate chain back to a trusted authority.

![Core certificate ideas including a certificate authority issues a certificate bound to one specific identity the holder proves ownership by proving knowledge of the matching private key and a verifier checks the certificate chain back to a trusted authority](../images/spring-boot-microservices-a-to-z-certificate-based-authentication/1788415952673-32373404.png)

---

## 5. How It Works

A private key that never leaves the service backs a certificate that any verifier can check against a trusted authority.

1. A service generates a key pair and requests a certificate from an authority
2. The authority issues a certificate binding the public key to the services identity
3. During connection the service presents the certificate and proves key ownership
4. The other side verifies the certificate chain before trusting the identity

![Service generating a key pair and requesting a certificate from an authority the authority issuing a certificate binding the public key to the services identity during connection the service presenting the certificate and proving key ownership and the other side verifying the certificate chain before trusting the identity](../images/spring-boot-microservices-a-to-z-certificate-based-authentication/1788415953280-791806044.png)

---

## 6. Architecture & Components

Certificate based authentication needs a certificate authority key management and verification logic at every trust boundary.

- An internal certificate authority trusted across the platform
- Per service key pairs generated and rotated on a schedule
- Certificate issuance tied to verified service identity
- Verification logic that checks the chain back to the trusted authority

| Identity Proof Choice | Tradeoff |
|---|---|
| Using a shared password for a service that calls highly sensitive endpoints | Leaves identity proof resting on a secret that can be copied or leaked |
| Using a certificate bound to a private key that never leaves the service instead | Makes identity proof rest on something that cannot be copied without the key |

---

## 7. Setup & Configuration

Configuring a service to trust client certificates needs a truststore reference added to the server configuration.

**yaml**

```yaml
server:
  ssl:
    client-auth: need
    trust-store: classpath:truststore.p12
    trust-store-password: ${TRUSTSTORE_PASSWORD}
```

This exact configuration requires every connecting client to present a certificate trusted by the configured truststore.

---

## 8. Basic Implementation

Reading the verified certificate identity inside a controller confirms exactly which service authenticated the call.

**java**

```java
@GetMapping("/settle")
public String settle(X509Certificate cert) {
    String caller = cert.getSubjectX500Principal().getName();
    return "settled by " + caller;
}
```

This exact endpoint reads the subject name off the verified client certificate confirming which service made the call.

---

## 9. Advanced Concepts

Choosing a shared password versus a bound certificate changes how resistant identity proof is to a leaked credential.

### 9.1 A Shared Password

Using a shared password for a service that calls highly sensitive endpoints leaves identity proof resting on a secret that can be copied or leaked.

### 9.2 A Bound Certificate

Using a certificate bound to a private key that never leaves the service instead makes identity proof rest on something that cannot be copied without the key.

![Using a shared password for a service that calls highly sensitive endpoints leaving identity proof resting on a secret that can be copied or leaked compared to using a certificate bound to a private key that never leaves the service instead which makes identity proof rest on something that cannot be copied without the key](../images/spring-boot-microservices-a-to-z-certificate-based-authentication/1788415953922-725861607.png)

---

## 10. Practical / Real-World Usage

Protecting a payment service shows exactly how certificate based identity resists a leaked bearer token.

- A payment service requires stronger proof than a regular bearer token
- Calling services authenticate using client certificates issued by an internal authority
- A stolen bearer token alone would not be enough to impersonate a caller
- The private key backing the certificate never leaves the calling service

![Payment service requiring stronger proof than a regular bearer token calling services authenticating using client certificates issued by an internal authority and a stolen bearer token alone not being enough to impersonate a caller](../images/spring-boot-microservices-a-to-z-certificate-based-authentication/1788415954498-965041818.png)

---

## 11. Error Handling & Troubleshooting

Most certificate based authentication issues trace back to an expired certificate an untrusted authority or a missing truststore entry.

| Problem | Likely Cause | Fix |
|---|---|---|
| A certificate is rejected as untrusted | The issuing authority is missing from the truststore | Add the issuing authority to the truststore configuration |
| Connections fail after a certificate expires | The certificate rotation process did not renew it in time | Automate certificate renewal well before the expiry date |
| A service presents no certificate at all | The service was never issued a certificate by the authority | Issue a certificate for the service before it connects |
| Verification fails despite a valid certificate | The chain is missing an intermediate certificate | Include the full certificate chain during verification |

> **Note**
> 
> Certificate based authentication only stays reliable when certificate rotation happens automatically well before expiry.

---

## 12. Testing Performance & Security

### Testing

Verify a connection without a trusted certificate is rejected while one with a valid certificate succeeds.

### Performance

Certificate verification adds a small fixed cost during connection setup but not per request afterward.

### Security

Protect private keys as carefully as any other secret since a leaked private key defeats the whole certificate model.

---

## 13. Best Practices

- Automate certificate renewal well before expiry
- Protect private keys with the same rigor as other secrets
- Include the full certificate chain during verification
- Reserve certificate based authentication for the most sensitive calls
- Monitor certificate expiry across every issued service identity

### Key Takeaway

1. Certificate based authentication proves identity cryptographically
2. A private key that never leaves the service backs every certificate
3. It resists impersonation even if a bearer token were leaked separately
4. The next topic covers mutual tls as the connection level version of this

