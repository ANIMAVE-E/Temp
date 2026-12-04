# Authentication Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-authentication-testing

*Authentication testing verifies that a service correctly identifies who is calling it and correctly rejects anyone who cannot prove their identity.*

![A request arriving at a check for a valid credential leading either to access being granted or access being denied](../images/spring-boot-microservices-a-to-z-authentication-testing/1788695327156-700198256.png)

---

## 1. What is Authentication Testing?

It focuses specifically on the security boundary rather than the general request and response contract covered in the API testing topic earlier in this module.

A thorough test checks both that valid credentials are accepted and that invalid or missing credentials are correctly rejected.

Spring Security integrates closely with MockMvc making authentication scenarios straightforward to test without a real identity provider running.

This is a critical layer since a single authentication gap can expose an entire service to unauthorized access.

> 💡 **Definition**
> 
> Authentication testing is an automated check that verifies a service correctly accepts valid credentials and correctly rejects invalid or missing credentials.

---

## 2. Why Authentication Testing Matters

A service that appears to work perfectly for a legitimate authenticated user can still have a serious gap that lets an anonymous caller through unnoticed.

Authentication testing exists specifically to catch that exact kind of gap before it ever reaches production.

### What Authentication Testing Provides

- Confidence that protected endpoints reject anonymous requests
- Verification that valid tokens or credentials are correctly accepted
- Coverage for expired or malformed token handling
- A dedicated check on the exact boundary that protects every other endpoint

---

## 3. Analogy: A Security Checkpoint at an Airport

Think of authentication testing like checking that a security checkpoint actually stops someone without a valid boarding pass.

> 💡 **Analogy**
> 
> An airport does not just trust that every passenger walking toward the gate genuinely belongs there. A checkpoint checks a boarding pass and an identification document against every single passenger before letting them through. Someone with a missing or fake boarding pass gets stopped immediately regardless of how confidently they walk up. Authentication testing checks that exact same checkpoint behavior for a service. It confirms a valid credential passes through and an invalid or missing one is stopped immediately.

![A passenger approaching a checkpoint that checks whether a boarding pass is valid leading to the passenger proceeding](../images/spring-boot-microservices-a-to-z-authentication-testing/1788695327741-727886253.png)

---

## 4. Core Concepts

### 4.1 Spring Security Test Support

The spring-security-test dependency adds MockMvc request post processors that simulate an authenticated user without a real login flow.

### 4.2 Testing With JWT Tokens

A test can generate a valid signed token using the same signing key the application uses and attach it to a request header.

### 4.3 Testing Authorization Roles

Beyond simple authentication a test should confirm a user with the wrong role is correctly rejected from a restricted endpoint.

### 4.4 Testing Expired or Malformed Tokens

A dedicated test sends a deliberately expired or corrupted token and confirms the service rejects it with the correct status code.

---

## 5. How It Works

A typical authentication test follows a clear pattern for each scenario covered.

1. The test builds a request targeting a protected endpoint
2. For a positive scenario a valid token or a simulated authenticated user is attached to the request
3. For a negative scenario the token is omitted or deliberately broken
4. The request is sent through MockMvc or a real HTTP client
5. The response status is checked against the expected outcome for that exact scenario

---

## 6. Architecture & Components

- Spring Security filters enforcing authentication on protected endpoints
- spring-security-test utilities for simulating authenticated requests
- A JWT library or the application's own token generation logic for realistic tokens
- MockMvc dispatching requests through the real security filter chain

| Scenario | Expected Status | What It Confirms |
|---|---|---|
| Valid token on a protected endpoint | 200 success status | Legitimate access is allowed correctly |
| No token on a protected endpoint | 401 unauthorized status | Anonymous access is correctly rejected |
| Wrong role on a restricted endpoint | 403 forbidden status | Authorization rules are correctly enforced |

---

## 7. Setup & Configuration

The spring-security-test dependency is added alongside spring-boot-starter-security for test support.

**xml**

```xml
<dependency>
    <groupId>org.springframework.security</groupId>
    <artifactId>spring-security-test</artifactId>
    <scope>test</scope>
</dependency>
```

This dependency unlocks request post processors such as those that simulate an authenticated user directly inside a MockMvc test.

---

## 8. Basic Implementation

A test confirms a protected endpoint rejects an anonymous request and accepts an authenticated one.

**java**

```java
@WebMvcTest(OrderController.class)
class OrderControllerSecurityTest {

    @Autowired
    MockMvc mockMvc;

    @Test
    void rejectsAnonymousRequest() throws Exception {
        mockMvc.perform(get("/orders/1"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void acceptsAuthenticatedRequest() throws Exception {
        mockMvc.perform(get("/orders/1").with(user("alice").roles("CUSTOMER")))
            .andExpect(status().isOk());
    }
}
```

The with user post processor simulates an authenticated principal directly without needing a real login flow or a real identity provider.

---

## 9. Advanced Concepts

### 9.1 Testing Custom Authentication Filters

A custom filter such as one validating a JWT signature should be tested directly with both a genuinely valid and a deliberately tampered token.

### 9.2 Testing Token Expiration

Generating a token with a past expiration timestamp confirms the service correctly rejects it rather than accepting a technically well formed but expired credential.

---

## 10. Practical / Real-World Usage

A payments team wants confidence that only an authenticated user can view their own order history.

1. A test confirms an anonymous request to the order history endpoint is rejected
2. A test confirms an authenticated user can see only their own orders
3. A test confirms an authenticated user cannot see another user's orders
4. A test confirms an expired token is rejected exactly like a missing one

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| A protected endpoint unexpectedly allows anonymous access | Security configuration does not actually cover that specific path | Check the security filter chain configuration for that exact path pattern |
| A valid token is still rejected in a test | The test token was signed with a different key than the application expects | Sign the test token with the exact same key the application actually uses |
| Authorization test passes with the wrong role by mistake | The role check was configured too broadly on the endpoint | Tighten the role or authority requirement on that endpoint |

> **Note**
> 
> Never assume authentication works correctly just because the happy path with a valid token succeeds in a test.

---

## 12. Testing Performance & Security

### Testing

Cover valid credentials missing credentials wrong roles and expired tokens as four distinct scenarios.

### Performance

Simulated authenticated users through spring-security-test avoid the overhead of a real login flow keeping this layer of testing fast.

### Security

Treat authentication testing as a mandatory part of every protected endpoint's test coverage rather than an optional extra.

---

## 13. Best Practices

- Test valid credentials missing credentials and wrong roles as separate scenarios
- Sign test tokens with the exact same key configuration the application uses
- Never skip authentication coverage for a protected endpoint
- Confirm expired and malformed tokens are rejected explicitly
- Keep authentication tests fast by simulating principals instead of a real login flow

### Key Takeaway

1. Authentication testing verifies that a service correctly accepts valid identity and rejects invalid identity
2. spring-security-test provides fast ways to simulate authenticated requests without a real login flow
3. Missing credentials wrong roles and expired tokens all deserve dedicated test coverage
4. The final topic in this module covers gateway testing which enforces many of these same checks at the edge of the system

