# Session

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-session

*Request scope just covered a bean tied to exactly one HTTP request that disappears the moment that request finishes. Session scope stretches that same idea across an entire user session letting a bean survive across many separate requests from the same user until that user's session finally ends.*

![A user logging in creating a session scoped bean that gets reused across many requests until the session expires or the user logs out](../images/spring-boot-microservices-a-to-z-session/1787169559476-820439598.png)

---

## 1. What is Session Scope?

Session scope is a bean scope where exactly one instance is created for each individual HTTP session and that same instance is reused across every request the user makes until the session ends.

Unlike request scope where a fresh instance appears for every single request a session scoped bean persists across many requests as long as the user keeps interacting with the application.

A ShoppingCart that must remember its items across several page views before checkout is exactly the kind of object session scope was designed to hold.

Losing that cart data between page views would frustrate a user browsing a store the exact same way a hotel guest would be frustrated if their key card stopped working overnight.

> 💡 **Definition**
> 
> Session scope is a bean scope where exactly one instance is created for a user's HTTP session and reused across every request that user makes until the session expires or is invalidated.

---

## 2. Why Do We Need It?

Some data belongs to a user's entire visit rather than to just one page view such as items sitting in a shopping cart or a set of display preferences chosen earlier in that same visit.

Recognising this difference between one page view and one whole visit is the entire reason session scope exists as a distinct option alongside request scope.

### 2.1 What Session Scope Makes Possible

- Remembering data across many page views for exactly one logged in user
- Avoiding the need to reload the same user specific data on every single request
- Keeping one user's session data completely isolated from every other user's session
- Automatically discarding that data once the session finally ends

### 2.2 What Would Be Lost Without It

Without session scope a developer would need to store user specific data somewhere external such as a database on every request just to remember something from one page to the next.

| Without Session Scope | With Session Scope |
|---|---|
| User data must be reloaded or persisted on every request | User data stays in memory for the whole session automatically |
| No built in isolation between different users' data | Each session's bean is completely separate from every other session |
| Manual cleanup needed once a user's visit ends | The bean is discarded automatically when the session ends |

This automatic discarding mirrors the exact cleanup guarantee singleton and request scope already provide letting a developer trust the container rather than writing manual cleanup code.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Hotel Key Card For The Length Of Stay**
> 
> A hotel guest does not receive a brand new key card every single time they walk back to their room. At check in the front desk issues one key card valid for the entire length of their stay letting them come and go from that same room as many times as they like. Only at checkout does the hotel deactivate that card. A session scoped bean behaves exactly like that key card. It gets created once when a user's session begins and stays valid across every request that user makes for as long as their session lasts. Only when the session finally ends through logout or expiry does that bean get discarded just like a key card deactivated at checkout.

Neither the hotel nor the container needs to remember every single visit that happened during the stay. Both simply track one active card or one active bean for the whole duration.

![A hotel guest receiving a key card valid for their entire stay used for every visit to the room until checkout mirroring a session scoped bean reused across every request until the session ends](../images/spring-boot-microservices-a-to-z-session/1787169559928-690986091.png)

---

## 4. Core Concepts

A handful of rules explain exactly how session scope differs from the request scope covered in the previous topic.

### 4.1 One Instance Per HTTP Session

Every distinct user session gets its own completely separate instance of a session scoped bean regardless of how many requests that session eventually makes.

This separation holds true even when thousands of users are browsing the same application simultaneously since each one receives their own isolated session scoped bean.

### 4.2 Persists Across Many Requests

Unlike request scope a session scoped bean stays the same single instance across every request belonging to that session until the session itself ends.

A developer can rely on this persistence to accumulate state gradually across several requests without needing to reconstruct that state from scratch every single time.

### 4.3 Usually Needs A Scoped Proxy For Injection

Injecting a session scoped bean into a singleton needs the exact same scoped proxy technique for both prototype and request scope in earlier topics.

### 4.4 Discarded When The Session Expires Or Is Invalidated

A session scoped bean is automatically discarded once its underlying HTTP session times out or is explicitly invalidated such as during a logout.

### 4.5 Comparing All Three Web Aware Scopes

Prototype ignores tracking entirely after handoff while request and session both stay tracked by the container with only the length of that tracking differing between the two.

![Session scope creating one instance per HTTP session persisting across many requests usually needing a scoped proxy for injection and being discarded when the session expires or is invalidated](../images/spring-boot-microservices-a-to-z-session/1787169560011-353205826.png)

---

## 5. How It Works

The container follows a sequence tied to the broader session lifecycle rather than to a single request.

1. The first request in a new session arrives
2. The container creates the session scoped bean and stores it against that session
3. Later requests from the same user reuse that exact same instance
4. The session expires or is invalidated and the bean is discarded

![The first request in a session creating a session scoped bean stored against that session with later requests reusing it until the session expires or is invalidated and the bean is discarded](../images/spring-boot-microservices-a-to-z-session/1787169560150-649231350.png)

---

## 6. Architecture & Components

Declaring session scope uses the exact same Scope annotation covered throughout this cluster of topics with yet another value.

**java**

```java
@Component
@Scope("session")
public class ShoppingCart { private final List<String> items = new ArrayList<>();
}
```

This single value tells the container ShoppingCart should be tied to the lifetime of one user's session rather than one request or the whole application.

| Scope | Reused Across |
|---|---|
| request | Nothing beyond a single request |
| session | Every request within one user's session |

---

## 7. Setup & Configuration

Injecting a session scoped bean into a singleton needs the proxyMode attribute exactly the way request scope did in the previous topic.

**java**

```java
@Component
@Scope(value = "session", proxyMode = ScopedProxyMode.TARGET_CLASS)
public class ShoppingCart { private final List<String> items = new ArrayList<>(); public void addItem(String item) { items.add(item); }
}
```

The proxyMode attribute here guarantees a singleton Service always reaches the correct ShoppingCart instance for whichever user's session is currently active.

Without this same proxy CartService would freeze onto whichever ShoppingCart existed the moment CartService itself was first constructed rather than the correct cart for each user.

---

## 8. Basic Implementation

A slightly larger example shows a singleton Service safely accumulating items into a session scoped cart across several separate requests.

**java**

```java
@Service
public class CartService { private final ShoppingCart shoppingCart; public CartService(ShoppingCart shoppingCart) { this.shoppingCart = shoppingCart; } public void addToCart(String item) { shoppingCart.addItem(item); }
}
```

Every call to addToCart across multiple separate requests from the same user keeps appending to the exact same ShoppingCart instance until that user's session eventually ends.

A completely different user browsing the same store at the same time interacts with their own entirely separate ShoppingCart instance without either user ever noticing the other.

---

## 9. Advanced Concepts

Two situations reveal behaviour that goes beyond the simple single session case covered so far.

### 9.1 Session Scope Versus Request Scope

Request scope creates a fresh instance for every single request while session scope reuses the same instance across every request belonging to one session making the choice between them purely about how long the data needs to live.

![Request scope producing a fresh instance for every single request compared to session scope reusing the same instance across many requests alongside a large object stored per session causing memory to grow with every active user](../images/spring-boot-microservices-a-to-z-session/1787169560228-267813173.png)

### 9.2 Memory Considerations At Scale

Because a session scoped bean stays alive for the whole session storing a large object this way can noticeably increase memory usage once many users are active at the same time.

A common fix is storing only a lightweight identifier in the session scoped bean while the actual bulky data lives somewhere better suited to holding large amounts of information.

---

## 10. Practical / Real-World Usage

Real applications reach for session scope for anything that must survive across a user's multiple page views.

- ShoppingCart persisting items across every page view until checkout
- UserPreferences remembering display settings chosen earlier in the same session
- A wizard style multi step form remembering progress across several separate requests
- A recently viewed items list tied to exactly one user's ongoing session

Every one of these examples depends on the same guarantee that a session scoped bean survives long enough to be useful across several page views without ever leaking into another session.

![UserPreferences persisting across page views and ShoppingCart surviving until checkout or logout both scoped to the same user's session](../images/spring-boot-microservices-a-to-z-session/1787169560322-163392042.png)

---

## 11. Error Handling & Troubleshooting

Session scope related problems usually trace back to a missing scoped proxy or session data growing unexpectedly large.

| Symptom | What It Usually Means |
|---|---|
| Cart or preference data resets unexpectedly | The session expired sooner than the user anticipated |
| Same session data appearing across unrelated users | A scoped proxy is missing and a stale instance is being reused |
| Memory usage climbing steadily with active users | Session scoped beans are holding onto data that is too large |
| BeanCreationException mentioning no session bound | The bean was resolved outside a real active HTTP session |

> **Debugging Tip**
> 
> When session data appears to reset unexpectedly check the session timeout configuration first since an unexpectedly short timeout is the most common cause of this exact symptom.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can simulate multiple requests sharing the same MockHttpSession letting session scoped behaviour be verified across several calls exactly as it would work in production.

This kind of test catches a missing scoped proxy early since a bug there often only becomes visible once more than one request touches the same session scoped bean.

### 12.2 Performance

Session scope avoids repeatedly rebuilding user specific data on every request but that convenience trades off against holding memory for every active session simultaneously.

Measuring how much memory active sessions truly consume is worth doing periodically for any application expecting a large number of simultaneous logged in users.

### 12.3 Security

Session scoped beans are a natural home for authenticated user context though care must be taken to properly invalidate that session data during logout to avoid leaving stale sensitive information behind.

A thorough logout implementation should always invalidate the underlying session rather than merely clearing a token on the client leaving stale session data behind on the server.

---

## 13. Best Practices

- Use session scope only for data that truly needs to persist across multiple requests
- Always add a scoped proxy when injecting a session scoped bean into a singleton
- Keep session scoped data small to avoid unnecessary memory pressure at scale
- Explicitly clear sensitive session data during logout rather than relying purely on expiry
- Prefer request scope over session scope whenever data does not need to outlive one request

Following these practices keeps session scoped data useful without letting it become an unnecessary memory burden across a large number of simultaneously active users.

### Key Takeaway

1. Session scope ties one bean instance to a user's entire HTTP session
2. It persists across many requests unlike request scope which resets on every single one
3. A scoped proxy is almost always needed when injecting it into a singleton bean
4. The instance is discarded automatically once the session expires or is invalidated

