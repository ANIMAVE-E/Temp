# Refresh Token Flow

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-refresh-token-flow-jwt-m12

*The refresh token flow is the concrete request and response sequence a client follows to silently exchange an expired access token for a new one.*

![A client detecting an expired access token calling the refresh endpoint and receiving a new token pair](../images/spring-boot-microservices-a-to-z-refresh-token-flow-jwt-m12/1788001543082-753031957.png)

---

## 1. What is the Refresh Token Flow?

The refresh token flow is the specific sequence of requests and responses that turn a stored refresh token into a fresh access token.

It builds directly on the refresh token concept covered earlier by showing exactly how the client and server exchange messages.

A well built flow handles this exchange invisibly to the user without requiring a full login again.

It also has to handle several requests failing at once due to the same expired token without triggering redundant refresh calls.

> 💡 **Definition**
> 
> The refresh token flow is the concrete client server exchange that trades a stored refresh token for a new access token when the previous one has expired.

---

## 2. Why the Refresh Token Flow Matters

Getting this flow right is what delivers the convenience benefit that a refresh token is supposed to provide.

A poorly implemented flow can trigger duplicate refresh calls or leave the user stuck on a failed request instead of recovering smoothly.

### What A Well Built Flow Provides

- A seamless recovery from an expired access token with no visible interruption
- Exactly one refresh call even when several requests fail at the same moment
- A clean fallback to full login when the refresh token itself is invalid
- A predictable contract both client and server code can rely on

---

## 3. Analogy: A Valet Silently Swapping Tickets

Think of the refresh token flow like a valet desk quietly swapping an almost expired claim ticket for a fresh one without sending the guest back to the entrance.

> 💡 **Analogy**
> 
> A guest notices their ticket is about to expire and hands it to the valet desk. The valet quietly issues a fresh ticket without making the guest go back through the whole check in process. The refresh token flow gives a client that same quiet swap instead of forcing a full re login.

![A guest handing an almost expired claim ticket to a valet desk and receiving a fresh ticket silently](../images/spring-boot-microservices-a-to-z-refresh-token-flow-jwt-m12/1788001543675-36422311.png)

---

## 4. Core Concepts

A clear request and response contract anchors the whole flow.

### 4.1 The Refresh Endpoint Contract

A dedicated endpoint accepts the refresh token and returns a brand new access and refresh token pair.

### 4.2 Request Shape

The request typically carries just the refresh token either in the request body or as an HttpOnly cookie.

### 4.3 Response Shape

The response returns both a new access token and a new rotated refresh token following the rotation pattern covered earlier.

![A refresh endpoint contract where the request carries the refresh token and the response carries a new token pair](../images/spring-boot-microservices-a-to-z-refresh-token-flow-jwt-m12/1788001544241-175316321.png)

---

## 5. How It Works

A well built client coordinates concurrent failures into a single refresh call.

1. A request fails with a 401 indicating the access token expired
2. The client checks whether a refresh call is already in progress
3. An in progress refresh means this request simply waits for that result
4. No refresh in progress triggers exactly one call to the refresh endpoint
5. Once a new token pair arrives it is stored and every waiting request is retried

![A detected 401 checked against an in progress refresh either waiting or triggering exactly one refresh call before retrying](../images/spring-boot-microservices-a-to-z-refresh-token-flow-jwt-m12/1788001544890-528472857.png)

---

## 6. Architecture & Components

A few pieces cooperate on both the client and server side of this flow.

- The refresh endpoint on the server validating and rotating the refresh token
- An HTTP interceptor on the client detecting a 401 and triggering the flow
- A queue or lock preventing duplicate simultaneous refresh calls
- Secure storage holding the current access and refresh tokens

| Step | Actor | Action |
|---|---|---|
| 1 | Client | Detects a 401 response indicating an expired access token |
| 2 | Client | Calls the refresh endpoint with the stored refresh token |
| 3 | Server | Validates and rotates the refresh token and issues new tokens |
| 4 | Client | Stores the new tokens and retries the original failed request |

---

## 7. Setup & Configuration

The refresh endpoint must be permitted explicitly since it runs before a valid access token exists for this call.

**java**

```java
http.authorizeHttpRequests(auth -> auth.requestMatchers("/login", "/refresh").permitAll().anyRequest().authenticated());
```

Permitting this endpoint openly is safe since its own logic independently validates the refresh token supplied in the request.

---

## 8. Basic Implementation

A client side interceptor coordinates concurrent requests into a single refresh call.

**java**

```java
// Server side refresh endpoint
@PostMapping("/refresh")
ResponseEntity<TokenResponse> refresh(@RequestBody RefreshRequest request) { TokenPair pair = refreshTokenService.rotate(request.refreshToken()); return ResponseEntity.ok(new TokenResponse(pair.accessToken(), pair.refreshToken()));
}
```

**javascript**

```javascript
// Client side single flight refresh coordination
let refreshPromise = null; function getFreshToken() { if (!refreshPromise) { refreshPromise = callRefreshEndpoint().finally(() => { refreshPromise = null; }); } return refreshPromise;
}
```

Sharing the same in flight promise across every failed request is what avoids redundant refresh calls.

---

## 9. Advanced Concepts

Handling several requests failing at the exact same moment is the trickiest part of this flow.

### 9.1 Single Flight Coordination

Sharing one in flight promise across every concurrently failing request guarantees only one actual network call reaches the refresh endpoint.

### 9.2 Falling Back To Full Login

If the refresh endpoint itself rejects the refresh token every queued request should fail cleanly and redirect the user to login rather than looping.

![Two requests hitting 401 at the same time coordinated into a single shared refresh call](../images/spring-boot-microservices-a-to-z-refresh-token-flow-jwt-m12/1788001545530-938437862.png)

---

## 10. Practical / Real-World Usage

A single page application with several parallel API calls shows why single flight coordination matters.

- The dashboard fires three parallel API calls that all hit the same expired token
- An Axios interceptor detects the first 401 and starts the refresh call
- The other two failing requests queue behind that same in flight refresh
- All three requests retry successfully once the single refresh call completes

![A single page application queueing multiple failed requests behind one shared refresh call through an interceptor](../images/spring-boot-microservices-a-to-z-refresh-token-flow-jwt-m12/1788001546095-11387403.png)

---

## 11. Error Handling & Troubleshooting

Most refresh flow bugs come from missing coordination or an incomplete failure path.

| Problem | Likely Cause | Fix |
|---|---|---|
| Multiple refresh calls fire for one expired token | No single flight coordination exists on the client | Share one in flight refresh promise across concurrent failures |
| The app loops endlessly retrying a failed refresh | The refresh failure path never redirects to login | Redirect to login explicitly when the refresh call itself fails |
| Some requests never retry after a successful refresh | Queued requests were not resumed once the new token arrived | Resume every queued request once the shared refresh promise resolves |
| The refresh endpoint is blocked by the security filter chain | It was not permitted in the authorization rules | Explicitly permit the refresh endpoint's path |

> **Note**
> 
> Always have a clean fallback to full login when the refresh token itself is rejected. Never let the client retry indefinitely.

---

## 12. Testing Performance & Security

### Testing

Test the flow by firing several parallel requests against an expired token and confirming exactly one refresh call is made.

### Performance

Single flight coordination directly reduces unnecessary network traffic during a burst of simultaneously expiring requests.

### Security

Rotate the refresh token on every successful call as covered earlier so a stolen but already used token cannot be reused.

---

## 13. Best Practices

- Coordinate concurrent failures into exactly one refresh call
- Always provide a clean fallback to full login on refresh failure
- Permit the refresh endpoint explicitly in the security configuration
- Rotate the refresh token on every successful refresh call
- Test the flow under concurrent request conditions not just a single failing request

### Key Takeaway

1. The refresh token flow is the concrete request and response sequence for renewing an access token
2. Single flight coordination prevents redundant refresh calls during concurrent failures
3. A failed refresh must fall back cleanly to full login
4. The server rotates the refresh token on every successful call

