# gRPC Deep Dive

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/grpc-deep-dive

The story starts with a REST API that worked perfectly until it didn't.

![A REST API built on JSON works fine until serialization overhead and lack of streaming catch up with it at scale](../images/grpc-deep-dive/1785275457528-27282475.png)

You're building a microservices platform. Fifty services. Each one talks to several others. You're using REST with JSON. It works. Until you look at the numbers:** your JSON serialisation is consuming 15% of CPU across the fleet. Your largest payload a user profile with nested objects is 4.2 KB of JSON. You're making 200,000 service-to-service calls per second.

Each call has HTTP/1.1 overhead. Each response gets parsed twice once by the network layer, once into your language's objects. Then a new requirement: **a service needs to stream real-time location updates to 10,000 clients simultaneously.

With **REST**, you'd either poll (expensive) or use WebSockets (stateful, complex). You need bidirectional streaming. You need it to be fast. You need it to be typed so that when Service

A sends a `LocationUpdate` to Service B, both sides agree on exactly what fields exist and what types they are at compile time, not runtime.

**This is exactly the problem gRPC was built to solve.**

---

## 1. What gRPC actually is ?

gRPC is a high-performance, open-source RPC (Remote Procedure Call) framework developed by Google. It lets you call functions on remote services as if they were local with strong typing, code generation, and efficient binary serialisation baked in.

The name: **gRPC Remote Procedure Calls** (recursive acronym, like GNU). Originally stood for "Google RPC."

Three things define gRPC:

1. Protocol Buffers:** the interface definition language and binary serialisation format. You define your messages and services in a `.proto` file. The compiler generates client and server code in your language of choice.
2. HTTP/2:** the transport layer. Unlike HTTP/1.1 (one request per connection, text headers), HTTP/2 multiplexes multiple requests over a single connection, compresses headers, and supports server push.
3. Code generation:** you never write serialisation logic. You write a `.proto` file. `protoc` generates everything else.

![gRPC is defined by Protocol Buffers, HTTP/2, and generated code that lets you call a remote service like a local function](../images/grpc-deep-dive/1785275459659-946594719.png)

---

## 2. Protocol Buffers ( Heart of gRPC )

Before understanding gRPC, you first need to understand**Protocol Buffers (Protobuf)**. Protobuf is the data format that gRPC uses to send messages between the client and server. It is compact, fast, and much smaller than JSON.

**javascript**

```javascript
syntax = "proto3";

service UserService {

  rpc GetUser (GetUserRequest) returns (User);
  rpc StreamUsers (StreamRequest) returns (stream User);
}

message GetUserRequest {

  int64 user_id = 1;
}

message User {

  int64  user_id   = 1;
  string name      = 2;
  string email     = 3;
  int32  age       = 4;
  bool   is_active = 5;

}
```

First, you define your API in a **`.proto`** file. In this file, you describe:

- **Services:** the operations the server provides.
- **RPC methods: **the functions clients can call.
- **Messages: **the request and response data structures.

In this **example**:

`UserService` is the service. `GetUser()` returns details of a single user. `StreamUsers()` continuously sends multiple users using streaming. `GetUserRequest` is the request message containing `user_id`. `User` is the response message containing fields like `user_id`, `name`, `email`, `age`, and `is_active`.

Notice each field has a number (`1`, `2`, `3`, ...). These are **field IDs** used during binary serialization. They make the data compact and also allow new fields to be added later without breaking older clients.

After writing the `.proto` file, you run the **`protoc` compiler**. The compiler automatically generates:

- **Server stub:** where you write your business logic.
- **Client stub:** which lets the client call the server like a normal function.
- **Serialization and deserialization code:** to convert objects into binary data and back.
- **Language-specific classes:** for Java, Go, C++, Python, etc.

As a developer, you only write the server logic and call the generated client methods. gRPC automatically handles networking, serialization, deserialization, and communication between the client and server.

---

## 3. Why binary serialisation is so much faster

Binary serialization reduces payload size, CPU usage, and network overhead, making gRPC much faster than JSON-based APIs.

### 1. JSON

![JSON repeats field names in every message, growing the payload to 167 bytes for this example](../images/grpc-deep-dive/1785275461420-445114794.png)

JSON stores **field names **(`user_id`,`name`,`email`) in every message, making the payload larger.

**javascript**

```javascript
{

"user_id": 12345,
"name": "Alice Smith",
"email": "alice@ex.com",
"age": 29,
"is_active": true

}
```

It also requires text parsing and type conversion before the application can use the data.

---

### 2. Protocol Buffers

![Protobuf sends only field numbers, no names at all, shrinking the same message to 42 bytes](../images/grpc-deep-dive/1785275462977-884331987.png)

Protocol Buffers use **field numbers **instead of field names, so the payload is much smaller (42 bytes vs 167 bytes).

**javascript**

```javascript
field 1 (int64): 0x08 0xB9 0x60
field 2 (string): 0x12 0x0B "Alice Smith"
field 3 (string): 0x1A 0x0C "alice@ex.com"
field 4 (int32): 0x20 0x1D
field 5 (bool): 0x28 0x01
```

Since the data is already in binary format with known types, it is decoded much faster with less CPU usage.

**The key insight:** protobuf doesn't send field names. It sends field *numbers* (the `= 1`, `= 2` in the `.proto` definition). Both sides already know what field 1 means it's in the compiled schema. This eliminates the single biggest source of JSON bloat: the repetition of field names in every message.

The performance benchmarks are consistent across languages and workloads:

- **3–10× smaller** payload than JSON
- **5–10× faster** serialisation/deserialisation
- Significantly lower CPU usage per byte processed

At 200,000 requests per second, this difference is not academic.

---

## 4. HTTP/2: Why the transport matters

REST over HTTP/1.1 has a fundamental bottleneck: one request per connection at a time. If you want to make 10 concurrent requests, you open 10 connections. **Each connection has its own TCP handshake**, TLS negotiation, and connection state. Connection pools help but don't eliminate the overhead.

HTTP/2 changes the model completely:

### 1. HTTP/1.1: One Request Per Connection

In HTTP/1.1, each request typically needs its own connection. If a client sends multiple requests at the same time, it opens multiple TCP connections, and each connection requires its own handshake and resources.

![HTTP/1.1 needs a separate connection for each concurrent request, each with its own setup cost](../images/grpc-deep-dive/1785275464674-709281820.png)

This increases latency, CPU usage, and network overhead.

---

### 2. HTTP/2: Multiple Streams, One Connection

HTTP/2 keeps a single connection open and sends multiple requests as independent **streams** over that connection.

![HTTP/2 sends all concurrent requests as independent streams over one single connection](../images/grpc-deep-dive/1785275466306-495132823.png)

All requests and responses travel together without opening new connections, making communication much faster and more efficient.

### Why HTTP/2 is Faster

- **Only one TCP connection** is needed for many requests.
- **No repeated TCP/TLS handshakes**, reducing latency.
- **Multiplexing** allows multiple requests and responses to run simultaneously.
- **Header compression (HPACK)** reduces repeated HTTP header size.

### How gRPC Uses HTTP/2

gRPC uses HTTP/2 by default. Services keep one long-lived connection between them, and all RPC calls are sent over that connection.

This reduces connection overhead, lowers latency, and improves throughput, making it ideal for high-frequency microservice communication.

---

## 5. The 4 communication patterns

This is one of gRPC's most significant advantages over REST. REST has one pattern: request-response. gRPC has four.

### 1. Unary RPC (One Request → One Response)

![Unary RPC is the simplest pattern, one request in, one response back, just like a typical REST call](../images/grpc-deep-dive/1785275467840-874129782.png)

**Unary RPC** is the simplest gRPC communication pattern. The client sends **one request**, and the server returns **one response**. It works just like a REST API and is the default communication pattern.

**Example:** Get user details, login, create an order.

---

### 2. Server Streaming RPC (One Request → Many Responses)

![Server streaming RPC answers one request with many responses delivered over time](../images/grpc-deep-dive/1785275469321-926721608.png)

In **Server Streaming RPC**, the client sends **one request**, but the server returns **multiple responses** as a continuous stream. This is useful when data is generated over time.

**Example:** Live location updates, stock prices, notifications.

---

### 3. Client Streaming RPC (Many Requests → One Response)

![Client streaming RPC sends many requests before the server replies with one final response](../images/grpc-deep-dive/1785275470869-865602724.png)

In **Client Streaming RPC**, the client sends **multiple requests** as a stream, and the server processes them all before returning **one final response**.

**Example:** Uploading a large file, sending sensor readings, batch data processing.

---

### 4. Bidirectional Streaming RPC (Many Requests ↔ Many Responses)

![Bidirectional streaming lets both sides send messages continuously over the same connection, neither waiting on the other](../images/grpc-deep-dive/1785275472557-753349059.png)

In **Bidirectional Streaming RPC**, both the client and server send **multiple messages simultaneously** over the same connection. Neither side has to wait for the other, making it ideal for real-time communication.

**Example:** Chat applications, multiplayer games, live collaboration tools.

---

In`.proto`

**javascript**

```javascript
service ChatService {

  // Bidirectional streaming
  rpc Chat (stream ChatMessage) returns (stream ChatMessage);
  
  // Server streaming
  rpc Subscribe (SubscribeRequest) returns (stream Event);
  
  // Client streaming
  rpc Upload (stream Chunk) returns (UploadResult);
}
```

---

## 6. Metadata, Deadlines, and Cancellation

gRPC provides built-in features like metadata, deadlines, and cancellation to make communication between services faster and more reliable.

**Metadata: **Metadata is similar to HTTP headers. It carries extra information such as authentication tokens, trace IDs, user details, or request context along with every gRPC request. The framework automatically passes this information between services, so developers don't need to send it manually every time.

**Deadlines: **A deadline defines the maximum time a request is allowed to run. If a client sends a request with a 500ms deadline, every downstream service must finish its work within that time.

If any service becomes slow, gRPC automatically cancels the remaining calls and returns a `DEADLINE_EXCEEDED`** error instead of waiting indefinitely. This prevents slow services from consuming unnecessary CPU, memory, and threads.

**javascript**

```javascript
Client: GetOrder(id, deadline=500ms)

  → OrderService: GetOrder handler

    → InventoryService: CheckStock(derived deadline=350ms)

      → DB: query (deadline exceeded → cancel)

    ← InventoryService: DEADLINE_EXCEEDED

  ← OrderService: DEADLINE_EXCEEDED

← Client: error (didn't waste 500ms waiting)
```

**Cancellation: **If the client no longer needs the response, it can cancel the request at any time. For example, if a user closes the application while a request is still running, gRPC immediately stops the request and also cancels all downstream service calls.

This frees server resources quickly and avoids doing work that is no longer needed. Unlike REST, where the server may continue processing even after the client disconnects, gRPC stops the entire request chain automatically.

---

## 7. Error handling

REST errors are HTTP status codes: 200, 400, 404, 500. These are lossy. A 500 could mean hundreds of different things. gRPC has a richer status model with 16 well-defined codes:

![gRPC replaces the ambiguity of a REST 500 error with 16 specific, well-defined status codes](../images/grpc-deep-dive/1785275474143-457127620.png)

The key distinction from REST:** `UNAVAILABLE` explicitly signals "retry me." `FAILED_PRECONDITION` explicitly signals "don't retry fix your state first." REST's 503 is ambiguous about whether retry is appropriate. gRPC's codes tell the client exactly what to do.

---

## 8. Interceptors ( gRPC's middleware )

gRPC has an interceptor pattern equivalent to middleware in HTTP frameworks. Interceptors run before and after every call, on both client and server sides.

![Interceptors run on both the client and server side, wrapping every call the same way middleware wraps an HTTP request](../images/grpc-deep-dive/1785396027810-68311003.png)

- Authentication:** validate the JWT or API key on every incoming call. Attach the authenticated principal to the call context. The handler code never touches auth tokens directly.
- Distributed tracing:** extract trace IDs from incoming metadata, start a span, propagate the trace ID to all downstream calls. Every gRPC call appears in your distributed trace automatically.
- Retry:** automatically retry calls that return `UNAVAILABLE` with exponential backoff. The handler never knows a retry happened.
- Logging:** log every call's method, duration, status code, and error. Gives you observability on every RPC with zero code in handlers.
- Circuit breaking:** if a downstream is returning errors above a threshold, open the circuit and return errors locally rather than calling the downstream.

---

## 9. gRPC Web

**gRPC-Web allows browser applications to communicate** with gRPC services, even though browsers do not natively support the gRPC protocol.

![A browser cannot speak HTTP/2 directly, so gRPC-Web routes through a proxy that translates to a real gRPC call](../images/grpc-deep-dive/1785396027810-618315155.png)

A normal gRPC client uses HTTP/2**, but web browsers do not expose the low-level HTTP/2 features required by gRPC. Because of this limitation, a browser cannot directly call a gRPC server.

To solve this, **gRPC-Web** is used.

When the browser sends a request, it first goes to a **gRPC-Web proxy** (commonly **Envoy**). The proxy converts the **gRPC-Web request** into a normal **gRPC (HTTP/2)** request and forwards it to the backend server.

The server processes the request and sends the response back through the proxy, which converts it into a format the browser understands.

This allows web applications to use gRPC services without changing the backend.

### Streaming Support

gRPC-web supports unary and server streaming only no client streaming or bidirectional streaming (because HTTP/1.1 doesn't support arbitrary streaming from client to server).

For browser applications that need bidirectional streaming, you still need WebSockets.

---

## 10. When to use gRPC

![The common production pattern is REST for the public-facing edge and gRPC for internal service-to-service calls](../images/grpc-deep-dive/1785275481843-717233933.png)

The pattern that almost every large system uses: **REST at the edge, gRPC internally**.

The public API that developers integrate with is REST over HTTP/1.1 developer-friendly, cacheable, curl-able. The service-to-service communication behind the API gateway is gRPC efficient, typed, streaming-capable.

Google, Netflix, Uber, Lyft, and Dropbox all follow this pattern. The edge is REST (or GraphQL). The interior is gRPC.

---

## 11. Schema evolution: how to change protos without breaking clients

One of protobuf's most important properties: **backward and forward compatibility**. You can add new fields to messages without breaking existing clients.

**Rules for safe evolution:**

- **Never reuse field numbers:** field 3 always means the same thing
- **Add new fields as optional:** old clients ignore unknown fields
- **Never remove fields:** mark them as deprecated and stop populating them
- **Never change field types:** especially not `int32` to `string`

**javascript**

```javascript
message User {
  int64  user_id    = 1;
  string name       = 2;
  string email      = 3;
  // Added in v2 — old clients ignore this
  string phone      = 4;
  // Added in v3
  repeated string tags = 5;
}
```

Old clients compiled against v1 receive a v3 message. They see fields 1, 2, 3. Fields 4 and 5 are unknown protobuf silently skips them.

The old client works correctly. New clients compiled against v3 receive a v1 message. Fields 4 and 5 are absent they get zero values. This is safe if you design your service logic to handle absent optional fields.

> This is far superior to REST versioning, where you typically need parallel `/v1/` and `/v2/` API paths, duplicated handlers, and explicit migration windows.

---

## 12. gRPC in HLD

gRPC is mainly used for fast and efficient communication between internal services in large distributed systems.

1. Service Mesh: **In a service mesh like Istio** or Envoy**, microservices communicate with each other using gRPC. The service mesh automatically handles security, load balancing, retries, and circuit breaking.
2. API Gateway: **External clients usually send REST/JSON** requests. The API Gateway converts these requests into gRPC** calls for internal services, giving clients a simple API while keeping internal communication fast.
3. Streaming Pipelines: **For real-time applications like live tracking, notifications, or stock prices, gRPC streaming sends updates continuously over a single connection instead of creating a new request each time.
4. Mobile Backends: **Mobile apps use gRPC because it sends smaller binary messages and reuses the same connection, reducing network usage, improving speed, and saving battery.

---

## 13. HLD Interview ( How to Talk About gRPC )

- Protocol Choice: **For communication between microservices, I would use gRPC** because it is faster and more efficient than REST. It uses Protocol Buffers**, which produce smaller payloads and lower CPU usage, while HTTP/2** allows multiple requests over a single connection. It also provides compile-time contract validation through `.proto` files.
- Real-Time Streaming: **For real-time features like live location tracking, notifications, or chat, I would use gRPC streaming**. The client opens one connection and continuously receives updates, avoiding frequent polling and reducing network overhead.
- API Boundary: **I would expose REST APIs** to external clients because they are simple, widely supported, and easy to use. Inside the system, the API Gateway converts REST requests into gRPC** calls so internal services can communicate efficiently.
- Deadlines: **Every gRPC request should have a deadline**. If a downstream service becomes slow, the request is automatically cancelled and the client receives a timeout error. This prevents resources from being blocked by long-running requests.
- Schema Evolution: **gRPC uses Protocol Buffers**, which support backward-compatible changes. We only add new fields and never reuse old field numbers, allowing new and old service versions to work together during deployments.

---

### Final Design Choice

For most production systems, I would use **REST for external APIs** and **gRPC for internal microservice communication**. This provides a developer-friendly public API while keeping internal communication fast, efficient, and scalable.
