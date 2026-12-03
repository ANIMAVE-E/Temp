# Request Context and Context Propagation

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/request-context

In **Controllers, Handlers and Services**, a request moved cleanly from controller to service to repository, like a baton in a relay. But one detail got glossed over: how does something like the current user, a trace ID, or a locale actually reach every one of those layers without turning into an extra parameter on every single method along the way? That is exactly what a **request context** solves.

---

## 1. Introduction & Why It Matters

Every incoming request carries a handful of pieces of information that almost every layer downstream ends up needing: who the request is for, a unique id to trace it through logs, maybe a locale or an auth token. The naive option is to add these as extra parameters everywhere, so placeOrder(userId, traceId, locale, order) ends up being more traceId and locale than actual business logic.

A **request context** fixes this by bundling all of that request scoped data into a single object, created once right when the request starts, and then made available to every layer that needs it, without forcing each function in the call chain to accept and forward it explicitly as its own parameter.

---

## 2. Real-Life Analogy

![A patient wristband scanned by the lab, radiology and the pharmacy without the patient re-explaining who they are](../images/request-context/1784889704371-584378445.png)

When you are admitted to a hospital, you get a wristband with your name, ID and key medical details encoded on it. From that point on, every department you visit, the lab drawing blood, radiology doing a scan, the pharmacy dispensing medication, just scans that same wristband to instantly know who you are and what they need to know. You never have to re-explain your identity or history at each new counter, the wristband already carries it.

![A passport checked at check in, security, immigration and the boarding gate throughout one international trip](../images/request-context/1784889706158-723235346.png)

An international trip works the same way. You get issued one passport at the start of your journey, and every checkpoint after that, the check in counter, security, immigration, the boarding gate, simply reads that same passport instead of asking you to fill out your identity from scratch each time. A request context is the software equivalent of that wristband or that passport: created once, then read by every layer the request touches, never re-explained.

---

## 3. Problem It Solves & Definition

As a request moves from a Controller into a Service and down into a Repository, nearly every one of those layers ends up needing the same handful of facts: who is making the request, a trace ID for logging, maybe a locale for formatting a response. Passing all of that explicitly means every method signature along the way grows an extra userId, traceId and locale parameter, even in methods that barely care about them, they are just forwarding the values further down.

A request context solves this by collecting all of that request scoped data into a single object, created exactly once when the request starts, and then made reachable by every layer downstream, either by passing that one object down the call chain or by storing it somewhere every layer handling that request can implicitly read from.

> **Definition**
> 
> A request context is a request scoped container object holding data such as the current user, a trace or correlation ID, locale, or auth token, created once at the start of a request and kept accessible to every layer or function involved in handling that request, without needing to be threaded explicitly through every parameter list.

---

## 4. Key Terminology

- **Request Context:** a container object created once per incoming request that holds request scoped data like the current user, a trace ID, locale, or an auth token.
- **Trace ID (Correlation ID):** a unique identifier generated once per request that ties together every log line and downstream call belonging to that same request.
- **Context Propagation:** the act of correctly carrying a request context along as it passes through layers, threads, or even separate service calls.
- **Request-scoped data:** data that only makes sense for the lifetime of a single request, and should never leak into or get mixed up with another request’s data.
- **ThreadLocal / contextvars:** the storage mechanisms frameworks use so lower layers can fetch the current context implicitly, without it being passed as an explicit parameter.

---

## 5. Visual Diagram

![A RequestContext created once and read by the Controller, Service and Repository layers in turn](../images/request-context/1784889708193-861067646.png)

The request context sits outside the normal parameter list of business logic. It gets created a single time, right where the request enters the system, and from there the Controller, Service and Repository all read from that exact same object. None of them creates its own copy or its own version of userId and traceId, they all point at the one context created at the very top.

---

## 6. Syntax & Code Example

A RequestContext is usually a small, plain class holding just a few fields, here just a userId and a traceId, with no behavior beyond returning those values.

- It is created exactly once, right where a request begins (a controller method, a servlet filter, or a framework’s request entry point).
- It is then handed down explicitly as a parameter to every layer that needs it, Controller to Service, Service to Repository, and so on.
- Every layer reads from that same object rather than creating a new one, so the values never drift or get re-explained along the way.

**java**

```java
public class Main {
    public static void main(String[] args) {
        // The context is created exactly once, right when the request starts.
        RequestContext context = new RequestContext("user-42", "a1b2c3d4");

        OrderController controller = new OrderController();
        controller.handleRequest(context, "order-1001");
    }
}

// Simple immutable container for request-scoped data.
class RequestContext {
    private final String userId;
    private final String traceId;

    public RequestContext(String userId, String traceId) {
        this.userId = userId;
        this.traceId = traceId;
    }

    public String getUserId() {
        return userId;
    }

    public String getTraceId() {
        return traceId;
    }
}

// Repository layer, the deepest layer in the call chain.
class OrderRepository {
    public void save(RequestContext context, String orderId) {
        // Reads from the exact same context object the controller created.
        System.out.println("[Repository] traceId=" + context.getTraceId() + " saving order " + orderId + " for user " + context.getUserId());
    }
}

// Service layer, sits between the controller and the repository.
class OrderService {
    private final OrderRepository repository = new OrderRepository();

    public void placeOrder(RequestContext context, String orderId) {
        System.out.println("[Service] traceId=" + context.getTraceId() + " processing order " + orderId);
        // Forwards the same context reference further down, never a copy.
        repository.save(context, orderId);
    }
}

// Controller layer, the entry point where the request context is born.
class OrderController {
    private final OrderService service = new OrderService();

    public void handleRequest(RequestContext context, String orderId) {
        System.out.println("[Controller] traceId=" + context.getTraceId() + " received request for order " + orderId);
        service.placeOrder(context, orderId);
    }
}

```

**python**

```python
class RequestContext:
    # Simple immutable container for request-scoped data.
    def __init__(self, user_id, trace_id):
        self.user_id = user_id
        self.trace_id = trace_id


class OrderRepository:
    # Repository layer, the deepest layer in the call chain.
    def save(self, context, order_id):
        # Reads from the exact same context object the controller created.
        print(f"[Repository] traceId={context.trace_id} saving order {order_id} for user {context.user_id}")


class OrderService:
    # Service layer, sits between the controller and the repository.
    def __init__(self):
        self.repository = OrderRepository()

    def place_order(self, context, order_id):
        print(f"[Service] traceId={context.trace_id} processing order {order_id}")
        # Forwards the same context object further down, never a copy.
        self.repository.save(context, order_id)


class OrderController:
    # Controller layer, the entry point where the request context is born.
    def __init__(self):
        self.service = OrderService()

    def handle_request(self, context, order_id):
        print(f"[Controller] traceId={context.trace_id} received request for order {order_id}")
        self.service.place_order(context, order_id)


if __name__ == "__main__":
    # The context is created exactly once, right when the request starts.
    context = RequestContext("user-42", "a1b2c3d4")

    controller = OrderController()
    controller.handle_request(context, "order-1001")

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// Simple immutable container for request-scoped data.
class RequestContext {
private:
    string userId;
    string traceId;
public:
    RequestContext(string userId, string traceId) : userId(userId), traceId(traceId) {}

    string getUserId() const { return userId; }
    string getTraceId() const { return traceId; }
};

// Repository layer, the deepest layer in the call chain.
class OrderRepository {
public:
    void save(const RequestContext& context, const string& orderId) {
        // Reads from the exact same context object the controller created.
        cout << "[Repository] traceId=" << context.getTraceId() << " saving order " << orderId << " for user " << context.getUserId() << endl;
    }
};

// Service layer, sits between the controller and the repository.
class OrderService {
private:
    OrderRepository repository;
public:
    void placeOrder(const RequestContext& context, const string& orderId) {
        cout << "[Service] traceId=" << context.getTraceId() << " processing order " << orderId << endl;
        // Forwards the same context by reference, never a copy.
        repository.save(context, orderId);
    }
};

// Controller layer, the entry point where the request context is born.
class OrderController {
private:
    OrderService service;
public:
    void handleRequest(const RequestContext& context, const string& orderId) {
        cout << "[Controller] traceId=" << context.getTraceId() << " received request for order " << orderId << endl;
        service.placeOrder(context, orderId);
    }
};

int main() {
    // The context is created exactly once, right when the request starts.
    RequestContext context("user-42", "a1b2c3d4");

    OrderController controller;
    controller.handleRequest(context, "order-1001");

    return 0;
}

```

**csharp**

```csharp
using System;

public class RequestContext
{
    private readonly string userId;
    private readonly string traceId;

    public RequestContext(string userId, string traceId)
    {
        this.userId = userId;
        this.traceId = traceId;
    }

    public string GetUserId()
    {
        return userId;
    }

    public string GetTraceId()
    {
        return traceId;
    }
}

public class OrderRepository
{
    public void Save(RequestContext context, string orderId)
    {
        Console.WriteLine("[Repository] traceId=" + context.GetTraceId() + " saving order " + orderId + " for user " + context.GetUserId());
    }
}

public class OrderService
{
    private readonly OrderRepository repository = new OrderRepository();

    public void PlaceOrder(RequestContext context, string orderId)
    {
        Console.WriteLine("[Service] traceId=" + context.GetTraceId() + " processing order " + orderId);
        repository.Save(context, orderId);
    }
}

public class OrderController
{
    private readonly OrderService service = new OrderService();

    public void HandleRequest(RequestContext context, string orderId)
    {
        Console.WriteLine("[Controller] traceId=" + context.GetTraceId() + " received request for order " + orderId);
        service.PlaceOrder(context, orderId);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        RequestContext context = new RequestContext("user-42", "a1b2c3d4");

        OrderController controller = new OrderController();
        controller.HandleRequest(context, "order-1001");
    }
}

```

**go**

```go
package main

import "fmt"

type RequestContext struct {
	userID  string
	traceID string
}

func NewRequestContext(userID, traceID string) *RequestContext {
	return &RequestContext{userID: userID, traceID: traceID}
}

func (c *RequestContext) GetUserID() string {
	return c.userID
}

func (c *RequestContext) GetTraceID() string {
	return c.traceID
}

type OrderRepository struct{}

func (r *OrderRepository) Save(context *RequestContext, orderID string) {
	fmt.Println("[Repository] traceId=" + context.GetTraceID() + " saving order " + orderID + " for user " + context.GetUserID())
}

type OrderService struct {
	repository *OrderRepository
}

func NewOrderService() *OrderService {
	return &OrderService{repository: &OrderRepository{}}
}

func (s *OrderService) PlaceOrder(context *RequestContext, orderID string) {
	fmt.Println("[Service] traceId=" + context.GetTraceID() + " processing order " + orderID)
	s.repository.Save(context, orderID)
}

type OrderController struct {
	service *OrderService
}

func NewOrderController() *OrderController {
	return &OrderController{service: NewOrderService()}
}

func (c *OrderController) HandleRequest(context *RequestContext, orderID string) {
	fmt.Println("[Controller] traceId=" + context.GetTraceID() + " received request for order " + orderID)
	c.service.PlaceOrder(context, orderID)
}

func main() {
	context := NewRequestContext("user-42", "a1b2c3d4")

	controller := NewOrderController()
	controller.HandleRequest(context, "order-1001")
}

```

---

## 7. Code Breakdown

- RequestContext holds just two fields, userId and traceId, and nothing else, it deliberately stays a small, dumb data container.
- The context is created exactly once inside main, immediately when the simulated request starts, with a fresh traceId generated per request.
- OrderController.handleRequest receives that context object as a parameter, logs the traceId, then immediately forwards the exact same object to OrderService.
- OrderService.placeOrder does not create a new context or copy any fields, it just receives the same reference and passes it straight down to OrderRepository.
- OrderRepository.save is the deepest layer, and it can still read the original userId and traceId because it received the same object, not a fresh copy or a re-explained set of parameters.
- Every layer’s log line prints the identical traceId, proving the context flowed through the whole call chain untouched.

---

## 8. Dry Run & Context Flow Across Layers

![A request creating one context object that flows unchanged through Controller, Service and Repository](../images/request-context/1784889709604-409402734.png)

Here is exactly what each layer sees as that single context object moves down the call chain:

| Step | Layer | traceId read | What happens |
|---|---|---|---|
| 1 | Controller | a1b2c3d4 | Receives the context created for this request and logs the incoming request. |
| 2 | Service | a1b2c3d4 | Receives the exact same context object from the controller and logs it before calling the repository. |
| 3 | Repository | a1b2c3d4 | Receives the exact same context object again and logs it right before saving, still the identical traceId. |

That works cleanly as long as everything runs on one thread through a direct call chain. The moment execution hops onto a new thread without deliberately carrying the context along, the picture changes:

![The same context correctly reaching a direct call versus getting lost when a new thread is started without passing it](../images/request-context/1784889710997-327026356.png)

---

## 9. Behind the Scenes (ThreadLocal and contextvars)

### 9.1 ThreadLocal in Java

The runnable example above passes the context explicitly as a parameter to every method, which is deliberately simple and easy to follow. Real frameworks usually skip the explicit parameter entirely. In Java, the classic mechanism is a static ThreadLocal field, which gives every thread its own private slot for a value. A servlet filter or interceptor sets the context into that slot the moment a request arrives, and any code running on that same thread, no matter how many layers deep, can read the current request’s context back without it ever being passed as a parameter.

![Two threads each holding their own private ThreadLocal slot for their own request context](../images/request-context/1784889712464-76385040.png)

Because web servers reuse a pool of threads across many different requests, that ThreadLocal slot must be explicitly cleared at the end of every request, usually in a finally block, otherwise a leftover context from one request can leak into the next request that happens to reuse the same thread.

### 9.2 contextvars in Python (asyncio)

Python’s equivalent for async code is the contextvars module. A ContextVar behaves similarly to ThreadLocal, except it is designed around asyncio tasks instead of OS threads, when a new task is spawned it automatically gets a copy of the current context, so concurrent requests handled by the same event loop do not bleed into each other. Frameworks like FastAPI and Starlette rely on this so request scoped values, the current user, a request ID, stay correctly isolated even though everything runs on a single thread.

---

## 10. Real-World Use Cases & Industry Examples

![An e-commerce checkout request carrying the same traceId through the order, payment and inventory services](../images/request-context/1784889713880-913584431.png)

- **E-commerce:** as an order moves through an API gateway, order service, payment service and inventory service, the same traceId shows up in every one of those services’ logs, letting an engineer reconstruct one customer’s entire checkout from several different log files.
- **Banking:** a funds transfer request carries the initiating userId through fraud check, ledger posting and notification layers, so every layer enforces the same authorization decision made once at the top, instead of re-checking who the user is at every step.
- **Social Media:** a single create post request keeps the same traceId as it fans out to a content moderation service, a feed fan out service and a notification service, so a slow or failed step traces back to the exact request that triggered it.
- **Gaming:** a multiplayer match server tags every packet from a player’s request with the same session context, so matchmaking, anti cheat and scoring services can all agree on who is who without repeatedly re-authenticating.

![A trace ID generated once and propagated through Service A, Service B and Service C via request headers](../images/request-context/1784889715297-886336338.png)

This same idea is exactly how distributed tracing systems like Jaeger and Zipkin work in production: a trace ID is generated once at the first service a request touches, then propagated across every downstream microservice call as a request header, so a single trace can be reconstructed across dozens of services. Logging frameworks lean on the same pattern through MDC (Mapped Diagnostic Context) in libraries like Logback and SLF4J, which lets every log line automatically include the current traceId without any code manually passing it into every single log statement.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Removes the need to thread userId, traceId and similar values through every method signature in a call chain. | An implicit context (ThreadLocal or contextvars) can make data flow harder to see just by reading a method signature. |
| Gives every log line and downstream call a shared traceId, making a single request easy to follow across many layers or services. | If not cleared properly between requests, a stale context can leak from one request into another, especially with reused thread pools. |
| Keeps layers decoupled, a Repository does not need to know how a userId was authenticated, only that the context carries it. | Overusing the context as a dumping ground for unrelated data turns it into a hidden global variable and hurts testability. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Stuffing unrelated business data into the request context just because it is convenient, until it turns into a disguised global variable that any layer can mutate.
- Forgetting to clear a ThreadLocal based context at the end of a request, letting it leak into the next request that reuses the same pooled thread.
- Mutating fields on a shared context object from a deep layer, causing an earlier layer to see different values than it started with.
- Relying on an implicit context across an async boundary or a new thread without explicitly propagating it, then being confused why the traceId disappears from some log lines.

### 12.2 Best Practices

- Keep the context small and mostly read only, request identity, trace id, locale, auth token, not arbitrary business data.
- Create the context in exactly one place, right at the entry point of a request, and generate the traceId there too.
- Explicitly pass the context, or propagate it for async code, whenever execution crosses a thread or a service boundary, never assume it will just show up.
- Always clear thread bound context storage in a finally block so pooled threads never carry a previous request’s data into the next one.

---

## 13. Key Takeaways & Cheat Sheet

- A request context is a container created once per request that carries data like the current user, a trace ID, locale or an auth token.
- Context propagation is specifically about that context correctly flowing across layers, threads, and even separate service calls.
- Passing the exact same context object down a call chain, Controller to Service to Repository, means every layer sees identical values without needing its own explicit parameter for each piece of data.
- Real frameworks usually avoid explicit parameters altogether, using ThreadLocal in Java or contextvars in Python so any code on the right thread or task can fetch the current context.
- Distributed tracing systems and MDC based logging both depend on the same idea, one identifier created once, propagated everywhere the request goes.

| Term | One-line meaning |
|---|---|
| Request Context | Container of request scoped data created once per request |
| Trace ID | A unique id tying every log line and call for one request together |
| Context Propagation | Correctly carrying context across layers, threads or services |
| ThreadLocal | Java mechanism giving each thread its own private context slot |
| contextvars | Python mechanism giving each async task its own isolated context |

> **Interview tip**
> 
> If asked how you would carry a userId or traceId through ten layers of code without adding it to every method signature, the fastest correct answer is: create a request context once at the entry point, then either pass it explicitly down the call chain or store it in a ThreadLocal (Java) or ContextVar (Python) so downstream code can fetch it without an explicit parameter, and remember to clear it at the end of the request.
