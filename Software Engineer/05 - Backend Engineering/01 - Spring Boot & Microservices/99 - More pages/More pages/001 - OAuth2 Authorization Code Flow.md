# OAuth2 Authorization Code Flow

*Spring: more pages › More pages*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z-authorization-code-flow

*The authorization code flow is the most widely used OAuth2 grant type exchanging a short lived code for tokens through a private back channel call.*

![A resource owner authorizing a client through an authorization server that issues a code later exchanged for a token](../images/spring-boot-microservices-a-to-z-authorization-code-flow/1788002294284-642349519.png)

---

## 1. What is the OAuth2 Authorization Code Flow?

The authorization code flow splits token issuance into two distinct steps rather than handing back a token directly through a browser redirect.

The first step redirects the resource owner through login and consent ending with a short lived authorization code delivered back to the client.

The second step has the client exchange that code for actual tokens through a direct server to server call.

This two step design keeps the actual access token out of browser history and redirect logs entirely.

> 💡 **Definition**
> 
> The authorization code flow is the OAuth2 grant type where a short lived code delivered through redirect is exchanged for tokens through a separate direct back channel call.

---

## 2. Why the Authorization Code Flow Matters

It is the recommended default grant type for any application that involves a user interacting through a browser.

Keeping the actual token exchange off the browser redirect path avoids exposing tokens through logs history or a referrer header.

### What This Flow Provides

- A token that never travels through a browser redirect or address bar
- A short lived code limiting the exposure window if it were somehow intercepted
- Support for PKCE protecting public clients that cannot hold a secret
- The widest industry support of any OAuth2 grant type

---

## 3. Analogy: A Two Step Coat Check With A Private Redemption Counter

Think of the authorization code flow like a coat check that hands out a visible claim stub at the front but only releases the actual coat at a private back counter.

> 💡 **Analogy**
> 
> A claim stub handed out publicly is not dangerous on its own since it only works when redeemed at the private back counter where the actual item changes hands quietly. The authorization code plays that exact same role as the public facing stub while the token exchange happens at the private counter.

![A guest receiving a claim stub publicly then redeeming it privately at a back counter to retrieve their coat](../images/spring-boot-microservices-a-to-z-authorization-code-flow/1788002294937-908371437.png)

---

## 4. Core Concepts

A handful of pieces make up the complete authorization code flow.

### 4.1 The Authorization Request

The client redirects the resource owner to the authorization endpoint with its client_id requested scope and redirect_uri.

### 4.2 The Authorization Code

A short lived single use code is delivered back to the client's redirect_uri once consent is granted.

### 4.3 The Token Exchange

The client calls the token endpoint directly presenting the code to receive an actual access token.

### 4.4 The state Parameter

This opaque value protects the flow against cross site request forgery by letting the client verify the response matches its own original request.

![The authorization code flow made up of an authorization request a code issued via redirect a code exchange and a state parameter for CSRF protection](../images/spring-boot-microservices-a-to-z-authorization-code-flow/1788002295552-768112961.png)

---

## 5. How It Works

Every step in the flow follows a strict predictable sequence.

1. The client redirects the resource owner to the authorization endpoint including a state value
2. The resource owner authenticates and reviews the consent screen
3. A granted consent redirects back to the client carrying the code and the same state value
4. The client verifies the returned state matches what it originally sent
5. The client exchanges the code at the token endpoint and receives access and refresh tokens

![A client redirecting through login and consent to a code and state that is verified then exchanged for tokens](../images/spring-boot-microservices-a-to-z-authorization-code-flow/1788002296202-286242890.png)

---

## 6. Architecture & Components

This flow ties together every role covered earlier in this module.

- The resource owner authenticating and granting consent
- The client initiating the redirect and later exchanging the code
- The authorization server issuing the code and later the tokens
- The redirect_uri acting as the trusted delivery destination for the code

| Step | Where It Happens |
|---|---|
| Authorization request | Browser redirect to the authorization server |
| Consent and login | Directly on the authorization server |
| Code delivery | Browser redirect back to the client's redirect_uri |
| Token exchange | Direct server to server call to the token endpoint |

---

## 7. Setup & Configuration

Spring Security's OAuth2 client support configures this flow declaratively.

**yaml**

```yaml
spring: security: oauth2: client: registration: keycloak: client-id: web-app client-secret: ${OAUTH_CLIENT_SECRET} authorization-grant-type: authorization_code redirect-uri: "{baseUrl}/login/oauth2/code/{registrationId}"
```

authorization-grant-type explicitly selects this exact flow for the registered client.

---

## 8. Basic Implementation

Enabling oauth2Login on HttpSecurity wires this entire flow automatically.

**java**

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.requestMatchers("/public/**").permitAll().anyRequest().authenticated()).oauth2Login(Customizer.withDefaults()); return http.build();
}
```

Spring Security handles the redirect state verification and code exchange internally once this configuration is in place.

---

## 9. Advanced Concepts

Two protections layer directly on top of the base flow described so far.

### 9.1 PKCE For Public Clients

A public client generates a random code verifier and sends its hashed code challenge with the authorization request. The token exchange must then present the original verifier which the server checks against the earlier challenge before releasing tokens.

### 9.2 state As CSRF Protection

Without checking state an attacker could trick a victim into completing an authorization flow initiated by the attacker. Verifying state on return closes that gap.

![A public client generating a PKCE code verifier and challenge that must match at token exchange time](../images/spring-boot-microservices-a-to-z-authorization-code-flow/1788002296869-153047045.png)

---

## 10. Practical / Real-World Usage

A typical web application login flow shows every piece of the authorization code flow working together.

- A user clicks login and is redirected to Keycloak
- The user authenticates and reviews the consent screen
- Keycloak redirects back to the application's callback URL with a code
- The backend exchanges that code server side and establishes an authenticated session

![A web application redirecting to Keycloak receiving a callback with a code and exchanging it server side to establish a session](../images/spring-boot-microservices-a-to-z-authorization-code-flow/1788002297503-146484172.png)

---

## 11. Error Handling & Troubleshooting

Most authorization code flow problems come from redirect or state mismatches.

| Problem | Likely Cause | Fix |
|---|---|---|
| The authorization server rejects the request with a redirect mismatch | The redirect_uri sent does not exactly match the registered value | Register the exact redirect_uri the application uses |
| A returned state value does not match what was sent | A CSRF attempt or a client bug losing track of the original state | Reject the response and investigate any unexpected state mismatch |
| The code exchange fails with an invalid grant error | The code was already used once or has expired | Codes are single use and short lived. Restart the flow from the beginning |
| PKCE verification fails during exchange | The code verifier presented does not match the earlier code challenge | Ensure the exact same verifier generated at the start is presented at exchange |

> **Note**
> 
> Always verify the state parameter on return. Skipping this check reopens exactly the cross site request forgery risk this flow is designed to prevent.

---

## 12. Testing Performance & Security

### Testing

Test the full redirect and callback sequence including a deliberately mismatched state value and an already used authorization code.

### Performance

The extra token exchange round trip adds a small one time cost during login but nothing to subsequent authenticated requests.

### Security

Always use PKCE for public clients and never skip state verification even for a confidential client.

---

## 13. Best Practices

- Register exact redirect_uri values rather than broad wildcard patterns
- Always verify the state parameter on every callback
- Use PKCE for every public client without exception
- Treat an authorization code as single use and reject any reuse attempt
- Keep the token exchange call entirely server side for confidential clients

### Key Takeaway

1. The authorization code flow splits code delivery from token exchange
2. A short lived single use code travels through the browser while tokens do not
3. state protects the flow against cross site request forgery
4. PKCE extends this protection to public clients that cannot hold a secret

