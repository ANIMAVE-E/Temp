# WebSocket

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-websocket

*This topic closes out the full cluster of six bean scopes that began with the Bean Scopes overview several topics ago. WebSocket scope ties a bean's lifetime to one continuous WebSocket connection rather than to a container a request or an HTTP session covering the kind of long lived real time connection none of the earlier scopes were designed to model.*

![A WebSocket handshake creating a bean tied to that specific connection which persists across every message exchanged until the connection finally closes](../images/spring-boot-microservices-a-to-z-websocket/1787169732140-555996907.png)

---

## 1. What is WebSocket Scope?

WebSocket scope is a bean scope where exactly one instance is created for each individual WebSocket session and that instance persists for the entire duration of that one live connection.

Unlike request scope which resets on every single request a WebSocket scoped bean stays alive across every message exchanged over that same open connection until the connection itself closes.

A ChatSessionState remembering which chat room and username belong to one open connection is exactly the kind of object WebSocket scope was designed to hold.

Without this scope every incoming chat message would need to carry that same room and username information again defeating much of the convenience a persistent connection offers.

> 💡 **Definition**
> 
> WebSocket scope is a bean scope where exactly one instance is created for a single WebSocket session and reused for every message exchanged on that connection until it closes.

---

## 2. Why Do We Need It?

A WebSocket connection behaves nothing like a normal HTTP request since it stays open and exchanges many messages back and forth over one continuous connection.

This fundamental difference in shape is exactly why none of the five earlier scopes fit a live connection perfectly and why WebSocket scope exists as its own dedicated option.

### 2.1 What WebSocket Scope Makes Possible

- Remembering connection specific data across every message on one open connection
- Avoiding the need to re authenticate or re identify a client on every single message
- Keeping one connection's state completely isolated from every other open connection
- Automatically discarding that state once the underlying connection finally closes

### 2.2 What Would Be Lost Without It

Without WebSocket scope a developer would need to manually track connection specific state in a separate map keyed by connection identifier losing the convenience dependency injection normally provides.

| Without WebSocket Scope | With WebSocket Scope |
|---|---|
| Connection state tracked manually in a custom map | Connection state lives in a normal injected bean |
| No automatic cleanup tied to connection closure | State is discarded automatically when the connection closes |
| Risk of mixing up state between different connections | Each connection gets its own completely isolated instance |

This isolation matters most in a busy chat server where hundreds of connections might be open at once each one needing its own untangled view of which room it belongs to.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Open Phone Line For The Whole Call**
> 
> Picking up a phone to make a call does not require repeating your name and reason for calling before every single sentence. Once the call connects both sides simply remember who they are talking to for the entire conversation. Only hanging up ends that shared context. A WebSocket scoped bean behaves exactly like that open phone line. Once a connection is established the bean created for it remembers everything relevant for as long as that call stays connected. Every message exchanged over that connection can rely on the exact same shared context right up until the moment the connection finally closes.

Neither party on a phone call repeats their introduction every sentence and neither should a WebSocket message handler repeat identification logic on every single message either.

![A phone call where conversation context is held for the entire call and only discarded when the call ends mirroring a WebSocket scoped bean persisting across every message until the connection closes](../images/spring-boot-microservices-a-to-z-websocket/1787169732584-734536888.png)

---

## 4. Core Concepts

A handful of rules explain exactly how WebSocket scope compares to the five scopes covered earlier in this cluster of topics.

### 4.1 One Instance Per WebSocket Session

Every individual WebSocket connection gets its own completely separate instance regardless of how many other connections are open to the same server at the same time.

This holds true even for two connections opened by the exact same logged in user from two different browser tabs since each tab establishes its own independent handshake.

### 4.2 Bound To The Underlying Handshake Attributes

A WebSocket scoped bean is stored against the attributes captured during the initial handshake that established that particular connection.

These handshake attributes are exactly where a developer would also read authentication details that were established before the WebSocket connection was ever upgraded.

### 4.3 Persists For The Life Of One Connection

The bean stays alive for as long as its connection remains open no matter how many separate messages pass back and forth during that time.

### 4.4 Rarely Needed Outside STOMP Messaging Apps

This scope mainly matters in applications built around STOMP messaging over WebSocket rather than in a typical request driven Spring Boot application.

### 4.5 The Final Scope In This Cluster

Having now covered singleton prototype request session application and WebSocket this topic completes the full picture of every scope Spring offers out of the box.

![WebSocket scope creating one instance per WebSocket session bound to the underlying handshake attributes persisting for the life of one connection and rarely needed outside STOMP messaging applications](../images/spring-boot-microservices-a-to-z-websocket/1787169732666-326753900.png)

---

## 5. How It Works

The container follows a sequence tied to the WebSocket handshake rather than to a normal HTTP request.

1. A WebSocket handshake begins and a connection is established
2. The container creates the WebSocket scoped bean for this specific connection
3. Every message exchanged on that connection reuses the exact same instance
4. The connection closes and the bean is discarded

![A WebSocket handshake beginning the container creating a WebSocket scoped bean stored against that session reused for every message until the connection closes and the bean is discarded](../images/spring-boot-microservices-a-to-z-websocket/1787169732817-942733779.png)

---

## 6. Architecture & Components

Declaring WebSocket scope uses the exact same Scope annotation covered throughout this entire cluster of topics with its final remaining value.

**java**

```java
@Component
@Scope("websocket")
public class ChatSessionState { private String roomId; private String username;
}
```

This single value tells the container ChatSessionState should be tied to the lifetime of one WebSocket connection rather than one request one HTTP session or the whole application.

| Scope | Reset Boundary |
|---|---|
| request | Every single HTTP request |
| session | The whole HTTP session |
| websocket | One specific live connection |

---

## 7. Setup & Configuration

Injecting a WebSocket scoped bean into a singleton needs the same proxyMode attribute for request and session scope.

**java**

```java
@Component
@Scope(value = "websocket", proxyMode = ScopedProxyMode.TARGET_CLASS)
public class ChatSessionState { private String roomId; public void setRoomId(String roomId) { this.roomId = roomId; } public String getRoomId() { return roomId; }
}
```

This proxy guarantees a singleton message handler always reaches the correct ChatSessionState instance for whichever connection is currently sending a message.

Without this same proxy ChatMessageHandler would freeze onto whichever ChatSessionState existed the moment it was first constructed rather than the correct one for each connection.

---

## 8. Basic Implementation

A slightly larger example shows a singleton message handler safely using WebSocket scoped state across several incoming messages.

**java**

```java
@Component
public class ChatMessageHandler { private final ChatSessionState sessionState; public ChatMessageHandler(ChatSessionState sessionState) { this.sessionState = sessionState; } public void handleJoin(String roomId) { sessionState.setRoomId(roomId); }
}
```

Every subsequent message on that same connection can read sessionState and reliably know which room this particular connection joined without repeating that information every time.

A completely different chat connection interacting with the same singleton handler at the same moment reads its own separate sessionState without either connection ever noticing the other.

---

## 9. Advanced Concepts

One comparison ties this final scope back to the session scope covered in the previous topic.

### 9.1 WebSocket Scope Versus Session Scope

Session scope ties a bean to the broader HTTP session which can host many separate WebSocket connections over time while WebSocket scope ties a bean to exactly one specific connection.

![Session scope tied to the broader HTTP session that may host many connections compared to WebSocket scope tied to exactly one live connection with the HTTP session sometimes outliving or ending before that connection closes](../images/spring-boot-microservices-a-to-z-websocket/1787169732904-267509806.png)

### 9.2 Connection Lifetime Can Differ From Session Lifetime

A single HTTP session might open and close several separate WebSocket connections over time meaning WebSocket scoped state resets with every new connection even while the broader session stays active.

A user refreshing a chat page or briefly losing network connectivity is a common real world example of exactly this pattern where the session outlives any one connection.

---

## 10. Practical / Real-World Usage

Real applications reach for WebSocket scope specifically for real time messaging features built on STOMP.

- ChatSessionState remembering which room and username belong to one open connection
- LiveNotificationSubscriber tracking exactly which topics one connection has subscribed to
- A live collaborative editing session tracking cursor position for one connected client
- A real time dashboard connection remembering which filters that specific client requested

Every one of these examples depends on the same guarantee that a WebSocket scoped bean stays consistent for one connection without ever leaking into an unrelated connection.

![ChatSessionState holding a room and username and LiveNotificationSubscriber tracking subscribed topics both scoped to exactly one live WebSocket connection](../images/spring-boot-microservices-a-to-z-websocket/1787169732994-27691686.png)

---

## 11. Error Handling & Troubleshooting

WebSocket scope related problems usually trace back to a missing scoped proxy or confusion between session and connection lifetimes.

| Symptom | What It Usually Means |
|---|---|
| Connection state resets unexpectedly mid conversation | A new WebSocket connection replaced the previous one silently |
| Same connection data appearing across unrelated connections | A scoped proxy is missing and a stale instance is being reused |
| BeanCreationException mentioning no WebSocket session | The bean was resolved outside a real active WebSocket connection |
| State expected from the HTTP session missing in the handler | WebSocket scope was used where session scope was truly needed |

> **Debugging Tip**
> 
> When connection state seems to reset unexpectedly check whether the client silently reconnected creating a brand new WebSocket session rather than continuing the original one.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can simulate a full WebSocket handshake and message exchange letting WebSocket scoped beans resolve normally exactly as they would during a real live connection.

This kind of integration test catches a missing scoped proxy early since the bug often only shows up once more than one message is exchanged over the same simulated connection.

### 12.2 Performance

WebSocket scope adds no meaningful overhead beyond what request and session scope already carry since a bean is still created just once per connection rather than per message.

The real performance consideration for a WebSocket based feature usually lies in how many connections stay open simultaneously rather than in the scope mechanism itself.

### 12.3 Security

WebSocket scoped state is a natural place to hold authorization details for one specific connection ensuring one client's messages never accidentally affect a completely different client.

Reviewing exactly what state each connection is allowed to see is worth doing carefully in any application where different users might share the same underlying message broker.

---

## 13. Best Practices

- Use WebSocket scope only for state that truly belongs to one specific connection
- Always add a scoped proxy when injecting a WebSocket scoped bean into a singleton
- Keep WebSocket scoped beans lightweight since many connections may be open at once
- Understand the difference between the broader session and the specific connection lifetime
- Reserve this scope for applications truly built around STOMP messaging over WebSocket

Following these practices closes out this entire cluster of scope topics with the same careful reasoning applied consistently from singleton all the way through to WebSocket.

### Key Takeaway

1. WebSocket scope ties one bean instance to exactly one live WebSocket connection
2. It persists across every message on that connection unlike request scope which resets each time
3. A scoped proxy is almost always needed when injecting it into a singleton bean
4. It is the most specialised of the six scopes covered across this entire cluster of topics

