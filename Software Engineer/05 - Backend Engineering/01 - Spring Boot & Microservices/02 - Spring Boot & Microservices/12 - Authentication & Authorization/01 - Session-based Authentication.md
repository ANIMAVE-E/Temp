# Session-based Authentication

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-session-based-authentication

*Session-based authentication stores the authenticated SecurityContext server side and identifies the client on later requests through a session cookie.*

![A login request creating a server side session and sending a JSESSIONID cookie back to the client](../images/spring-boot-microservices-a-to-z-session-based-authentication/1788000524135-708306381.png)

---

## 1. What is Session-based Authentication?

Session-based authentication authenticates a user once and then stores that authenticated state in a server side HttpSession.

The server sends a session identifier back to the client as a cookie typically named JSESSIONID.

Every later request automatically carries that cookie and the server uses it to look up the stored SecurityContext.

This is the traditional default behavior Spring Security has used since long before token based schemes became common.

> 💡 **Definition**
> 
> Session-based authentication stores the SecurityContext in a server side HttpSession identified by a cookie the client automatically sends on every later request.

---

## 2. Why Session-based Authentication Matters

It remains the simplest and most battle tested way to keep a user signed in across multiple requests in a traditional web application.

Browsers handle session cookies automatically so no extra client side code is needed to carry credentials on each request.

### What Session-based Authentication Provides

- Automatic credential carrying handled entirely by the browser's cookie support
- A single well understood place to store the authenticated state server side
- Straightforward session invalidation for an immediate logout
- A long track record inside traditional server rendered web applications

---

## 3. Analogy: A Cloakroom Claim Ticket

Think of session-based authentication like checking a coat at a cloakroom and receiving a numbered claim ticket.

> 💡 **Analogy**
> 
> A cloakroom clerk stores your coat and gives you a numbered ticket. You do not carry your coat around all night. You just show the ticket whenever you want it back. Session-based authentication works the exact same way storing the authenticated state on the server and handing the client only a small ticket to reference it.

![A cloakroom clerk storing a coat and handing over a numbered claim ticket to the owner](../images/spring-boot-microservices-a-to-z-session-based-authentication/1788000524721-71641160.png)

---

## 4. Core Concepts

A handful of pieces cooperate to make session-based authentication work.

### 4.1 HttpSession

HttpSession is the servlet container's built in mechanism for associating server side state with a specific client.

### 4.2 The JSESSIONID Cookie

This cookie carries the session identifier and browsers send it automatically on every request to the same origin.

### 4.3 SecurityContextRepository

This Spring Security component reads and writes the SecurityContext to and from the HttpSession on every request.

![An HttpSession holding a session id and a stored SecurityContext managed through a SecurityContextRepository](../images/spring-boot-microservices-a-to-z-session-based-authentication/1788000525281-458161333.png)

---

## 5. How It Works

A session gets created once during login and reused across every subsequent request.

1. A user submits valid login credentials
2. Authentication succeeds and a new HttpSession is created
3. The resulting SecurityContext is stored inside that session
4. A JSESSIONID cookie referencing the session is sent back to the client
5. Every later request automatically carries that cookie and the server restores the SecurityContext from it

![A login creating a new session storing the SecurityContext and a later request reading the cookie to restore it](../images/spring-boot-microservices-a-to-z-session-based-authentication/1788000525880-738387925.png)

---

## 6. Architecture & Components

Several pieces work together to keep session-based authentication consistent across requests.

- The servlet container's HttpSession implementation
- SecurityContextRepository responsible for reading and writing the context
- SecurityContextHolderFilter running early in the filter chain
- A session store which may be in memory or a shared external store in a cluster

| Piece | Role |
|---|---|
| HttpSession | Servlet container mechanism tying state to a client |
| JSESSIONID cookie | Carries the session identifier on every request |
| SecurityContextRepository | Reads and writes the SecurityContext into the session |
| Session store | Where session data physically lives whether local or shared |

---

## 7. Setup & Configuration

Session-based authentication is Spring Security's default behavior and needs no special opt in.

**java**

```java
http.sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.IF_REQUIRED));
```

IF_REQUIRED is the default policy meaning a session is created only when the application needs one.

---

## 8. Basic Implementation

A standard form login configuration relies on session-based authentication automatically.

**java**

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.requestMatchers("/login").permitAll().anyRequest().authenticated()).formLogin(Customizer.withDefaults()); return http.build();
}
```

No extra code is needed to create the session or the cookie since both happen automatically once login succeeds.

---

## 9. Advanced Concepts

Session fixation protection and clustering are the two topics that come up most once an application matures.

### 9.1 Session Fixation Protection

Spring Security issues a brand new session identifier at login by default so an attacker who fixed a session id beforehand cannot hijack the now authenticated session.

### 9.2 Clustered Session Storage

A multi server deployment typically needs a shared session store such as Redis or sticky load balancing so every request from the same client reaches consistent session data.

![A login triggering session fixation protection that issues a fresh session identifier rather than reusing the pre login one](../images/spring-boot-microservices-a-to-z-session-based-authentication/1788000526463-412533001.png)

---

## 10. Practical / Real-World Usage

A traditional server rendered application deployed behind a load balancer shows session-based authentication end to end.

- A browser automatically attaches its JSESSIONID cookie to every request
- A load balancer routes each request to one of several backend servers
- Each server needs access to the same session data to authenticate the request correctly
- A shared session store or sticky sessions keeps this consistent across the cluster

![A browser's session cookie routed through a load balancer to one of two servers each needing access to consistent session data](../images/spring-boot-microservices-a-to-z-session-based-authentication/1788000527035-173748251.png)

---

## 11. Error Handling & Troubleshooting

Most session-based authentication problems trace back to clustering or cookie configuration mistakes.

| Problem | Likely Cause | Fix |
|---|---|---|
| A user gets logged out randomly in a clustered deployment | Sessions are stored locally on each server without sharing | Configure a shared session store or enable sticky load balancing |
| The session cookie never gets sent back by the browser | The cookie's domain or path does not match the request | Verify cookie domain and path settings align with the application |
| A user stays logged in after what should be a fresh login | Session fixation protection was disabled unintentionally | Keep the default session fixation protection enabled |
| Sessions grow unexpectedly large in memory | Too much data is being stored directly inside the HttpSession | Store only the SecurityContext and small session scoped data |

> **Note**
> 
> Never disable session fixation protection unless there is a very specific and well understood reason to do so.

---

## 12. Testing Performance & Security

### Testing

Test login logout and session expiry behavior using MockMvc with session support enabled.

### Performance

A shared external session store adds network latency compared to purely in memory sessions so measure this cost in a clustered deployment.

### Security

Mark the session cookie as HttpOnly and Secure so it cannot be read by client side script and only travels over HTTPS.

---

## 13. Best Practices

- Keep session fixation protection enabled at all times
- Mark the session cookie as HttpOnly and Secure in production
- Store only what is needed inside the HttpSession
- Use a shared session store or sticky sessions for any clustered deployment
- Invalidate the session explicitly on logout rather than only clearing the SecurityContext

### Key Takeaway

1. Session-based authentication stores the SecurityContext server side in an HttpSession
2. A JSESSIONID cookie lets the browser reference that session automatically
3. Session fixation protection issues a fresh session identifier at login
4. Clustered deployments need a shared session store or sticky sessions

