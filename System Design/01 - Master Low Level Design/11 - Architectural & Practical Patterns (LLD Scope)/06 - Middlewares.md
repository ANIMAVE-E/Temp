# Middlewares

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/middlewares

Every request that reaches your backend has to survive a gauntlet before it ever touches the code that actually fetches an order, processes a payment, or returns a profile. Something has to log it. Something has to check whether the caller is even allowed to be there. Something has to make sure it is not the six hundredth request from the same client in the last second.

None of that is the job of the handler that knows how to fetch an order. This topic is about the gauntlet itself, the ordered chain of independent checks a request walks through before it ever reaches its real destination.

---

## 1. Introduction & Why It Matters

Think about everything that has to happen before a web request actually reaches the code that fetches an order, processes a payment, or returns a user profile. The request needs to be logged. The caller needs to be authenticated. Maybe the request rate needs to be checked so one client cannot hammer your server. None of that work is the job of the handler that actually knows how to fetch an order.

A **middleware** is exactly that piece of work, pulled out of the handler and given its own small, focused unit that runs before the real handler ever sees the request. Chain enough of these together and you get a pipeline: the request walks through logging, then authentication, then rate limiting, then finally reaches the handler that was written to do one thing and one thing only.

Without middleware, every handler in your codebase ends up duplicating the same five or six cross-cutting checks, or worse, some handlers remember to check authentication and others quietly forget. Pulling that logic into an ordered chain of independent, reusable middlewares means each concern is written exactly once, and every handler automatically benefits from it.

---

## 2. Real-Life Analogy

![Airport security checkpoint sequence: bag scan, ID check, boarding pass check](../images/middlewares/1784889843045-39602955.png)

Picture an airport security checkpoint. You do not walk straight from the terminal entrance to your gate. First your bag goes through the scanner. Pass that, and an officer checks your ID against your boarding pass. Pass that, and a gate agent scans your boarding pass one final time before you are allowed down the jet bridge. Each of those checkpoints is independent, run by a different system, checking a completely different thing, and each one has the power to stop you from going any further, no matter how the earlier checkpoints went.

![Office building security doors, each requiring a different badge scan](../images/middlewares/1784889845034-601289496.png)

A large office building works the same way. Swipe your badge at the lobby turnstile to get past the front door. Swipe again to call an elevator that will actually stop on your floor. Swipe a third time at your own floor door to get past that final barrier. Every door only cares about one thing, whether your badge is authorized for that specific door, and any single door refusing your badge stops you right there, well before you reach your desk.

---

## 3. Problem It Solves & Definition

Handlers written without middleware tend to grow a familiar shape: many lines of logging, authentication, and validation boilerplate at the top, followed by the two or three lines that actually matter. Copy that handler forty more times for forty more endpoints and the same boilerplate is duplicated forty times, each copy one missed check away from a security bug. Middleware solves this by extracting each concern into its own independent unit that can be reused, reordered, and tested completely separately from the business logic it protects.

> **Definition**
> 
> A middleware is a function or object that intercepts a request on its way to a final handler, is given the chance to inspect or modify the request or the response, and then either passes control forward to the next middleware in the chain or short-circuits the chain entirely and returns early.

---

## 4. Key Terminology

- **Middleware:** a small, independent unit of code that intercepts a request before it reaches its final handler.
- **Chain:** the ordered sequence of middlewares a request passes through, one after another.
- **next:** the reference a middleware calls to hand control forward to whatever comes next in the chain.
- **Short-circuiting:** a middleware choosing not to call next, stopping the request from ever reaching the rest of the chain.
- **Handler:** the final destination at the end of the chain, the code that actually fulfills the request.

---

## 5. Visual Diagram

![Request flowing through LoggingMiddleware, AuthMiddleware, and the final handler](../images/middlewares/1784889846586-996551922.png)

A **Request** object enters on the left and is handed to **LoggingMiddleware** first. LoggingMiddleware does its job and calls next, handing the same request to **AuthMiddleware**. If AuthMiddleware is satisfied, it calls next too, and the request finally reaches the **Handler**, which builds the response. If AuthMiddleware is not satisfied, it returns its own rejection immediately, and the Handler never runs at all.

---

## 6. Syntax & Code Example

Every middleware in this pattern implements the same tiny contract: a handle method that takes a request plus a next reference. Calling next continues the chain. Not calling it stops the chain right there, and whatever that middleware returns instead becomes the final outcome.

- A **Request** object that carries whatever data flows through the chain, including anything one middleware sets for a later one to read.
- A shared **Middleware** shape, every implementation exposes a single handle method taking the request and a next reference.
- A **next** reference, a plain callback in this example, that a continuing middleware calls to hand control forward.
- A **chain runner** that walks the list of middlewares in order, feeding each one a next that simply advances to the following one.

Here is the shape in its smallest possible form, one middleware logging a request and then handing control to whatever comes after it:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Middleware logger = new LoggingMiddleware();
        Request request = new Request("/health");

        logger.handle(request, () -> System.out.println("reached the final handler"));
    }
}

class Request {
    private String path;

    public Request(String path) {
        this.path = path;
    }

    public String getPath() {
        return path;
    }
}

interface Middleware {
    void handle(Request request, Runnable next);
}

class LoggingMiddleware implements Middleware {
    @Override
    public void handle(Request request, Runnable next) {
        System.out.println("logging request for " + request.getPath());
        next.run(); // hands control to whatever comes right after this middleware
    }
}

```

**python**

```python
class Request:
    def __init__(self, path):
        self.path = path


class LoggingMiddleware:
    def handle(self, request, next_fn):
        print(f"logging request for {request.path}")
        next_fn()  # hands control to whatever comes right after this middleware


if __name__ == "__main__":
    logger = LoggingMiddleware()
    request = Request("/health")

    logger.handle(request, lambda: print("reached the final handler"))
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <functional>
using namespace std;

class Request {
public:
    string path;
    Request(string path) : path(path) {}
};

class LoggingMiddleware {
public:
    void handle(Request& request, function<void()> next) {
        cout << "logging request for " << request.path << endl;
        next(); // hands control to whatever comes right after this middleware
    }
};

int main() {
    LoggingMiddleware logger;
    Request request("/health");

    logger.handle(request, []() { cout << "reached the final handler" << endl; });

    return 0;
}
```

**csharp**

```csharp
using System;

class Request
{
    private string path;

    public Request(string path)
    {
        this.path = path;
    }

    public string GetPath()
    {
        return path;
    }
}

interface IMiddleware
{
    void Handle(Request request, Action next);
}

class LoggingMiddleware : IMiddleware
{
    public void Handle(Request request, Action next)
    {
        Console.WriteLine("logging request for " + request.GetPath());
        next();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        IMiddleware logger = new LoggingMiddleware();
        Request request = new Request("/health");

        logger.Handle(request, () => Console.WriteLine("reached the final handler"));
    }
}

```

**go**

```go
package main

import "fmt"

type Request struct {
	path string
}

func NewRequest(path string) *Request {
	return &Request{path: path}
}

func (r *Request) GetPath() string {
	return r.path
}

type Middleware interface {
	Handle(request *Request, next func())
}

type LoggingMiddleware struct{}

func (l *LoggingMiddleware) Handle(request *Request, next func()) {
	fmt.Println("logging request for " + request.GetPath())
	next()
}

func main() {
	var logger Middleware = &LoggingMiddleware{}
	request := NewRequest("/health")

	logger.Handle(request, func() { fmt.Println("reached the final handler") })
}

```

Now here is a complete, runnable chain: a request carrying an auth token, LoggingMiddleware and AuthMiddleware wired together, and a final handler, run once with a valid token and once without one:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MiddlewareChain chain = new MiddlewareChain(
            Arrays.asList(new LoggingMiddleware(), new AuthMiddleware()),
            new FinalHandler()
        );

        System.out.println("Request with a valid token:");
        chain.run(new Request("/orders", "valid-token"));

        System.out.println("Request with no token:");
        chain.run(new Request("/orders", null));
    }
}

// Carries whatever data needs to flow through the chain
class Request {
    private String path;
    private String authToken;
    private Map<String, String> attributes = new HashMap<>();

    public Request(String path, String authToken) {
        this.path = path;
        this.authToken = authToken;
    }

    public String getPath() {
        return path;
    }

    public String getAuthToken() {
        return authToken;
    }

    public void setAttribute(String key, String value) {
        attributes.put(key, value);
    }

    public String getAttribute(String key) {
        return attributes.get(key);
    }
}

// Every middleware implements this single method
interface Middleware {
    void handle(Request request, Runnable next);
}

class LoggingMiddleware implements Middleware {
    @Override
    public void handle(Request request, Runnable next) {
        System.out.println("[LOG] incoming request for " + request.getPath());
        next.run(); // hands control to whatever comes next, then waits here
        System.out.println("[LOG] finished handling " + request.getPath());
    }
}

class AuthMiddleware implements Middleware {
    @Override
    public void handle(Request request, Runnable next) {
        String token = request.getAuthToken();
        if (token == null || !token.equals("valid-token")) {
            System.out.println("[AUTH] rejected, missing or invalid token");
            return; // short circuits here, next is never called
        }
        request.setAttribute("user", "verified-user");
        System.out.println("[AUTH] token accepted, request continues");
        next.run();
    }
}

class FinalHandler {
    public void handle(Request request) {
        System.out.println("[HANDLER] serving " + request.getPath() + " for " + request.getAttribute("user"));
    }
}

// Wires an ordered list of middlewares plus a terminal handler into one callable chain
class MiddlewareChain {
    private final List<Middleware> middlewares;
    private final FinalHandler finalHandler;

    public MiddlewareChain(List<Middleware> middlewares, FinalHandler finalHandler) {
        this.middlewares = middlewares;
        this.finalHandler = finalHandler;
    }

    public void run(Request request) {
        execute(0, request);
    }

    private void execute(int index, Request request) {
        if (index == middlewares.size()) {
            finalHandler.handle(request);
            return;
        }
        Middleware current = middlewares.get(index);
        current.handle(request, () -> execute(index + 1, request));
    }
}

```

**python**

```python
class Request:
    """Carries whatever data needs to flow through the chain."""

    def __init__(self, path, auth_token):
        self.path = path
        self.auth_token = auth_token
        self.attributes = {}

    def set_attribute(self, key, value):
        self.attributes[key] = value

    def get_attribute(self, key):
        return self.attributes.get(key)


class LoggingMiddleware:
    def handle(self, request, next_fn):
        print(f"[LOG] incoming request for {request.path}")
        next_fn()  # hands control to whatever comes next, then waits here
        print(f"[LOG] finished handling {request.path}")


class AuthMiddleware:
    def handle(self, request, next_fn):
        if request.auth_token != "valid-token":
            print("[AUTH] rejected, missing or invalid token")
            return  # short circuits here, next_fn is never called
        request.set_attribute("user", "verified-user")
        print("[AUTH] token accepted, request continues")
        next_fn()


class FinalHandler:
    def handle(self, request):
        print(f"[HANDLER] serving {request.path} for {request.get_attribute('user')}")


class MiddlewareChain:
    """Wires an ordered list of middlewares plus a terminal handler into one callable chain."""

    def __init__(self, middlewares, final_handler):
        self.middlewares = middlewares
        self.final_handler = final_handler

    def run(self, request):
        self._execute(0, request)

    def _execute(self, index, request):
        if index == len(self.middlewares):
            self.final_handler.handle(request)
            return
        current = self.middlewares[index]
        current.handle(request, lambda: self._execute(index + 1, request))


if __name__ == "__main__":
    chain = MiddlewareChain([LoggingMiddleware(), AuthMiddleware()], FinalHandler())

    print("Request with a valid token:")
    chain.run(Request("/orders", "valid-token"))

    print("Request with no token:")
    chain.run(Request("/orders", None))

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <functional>
#include <map>
#include <memory>
using namespace std;

class Request {
public:
    string path;
    string authToken;
    map<string, string> attributes;

    Request(string path, string authToken) : path(path), authToken(authToken) {}

    void setAttribute(const string& key, const string& value) {
        attributes[key] = value;
    }

    string getAttribute(const string& key) {
        auto it = attributes.find(key);
        return it != attributes.end() ? it->second : "";
    }
};

// Every middleware implements this single method
class Middleware {
public:
    virtual void handle(Request& request, function<void()> next) = 0;
    virtual ~Middleware() {}
};

class LoggingMiddleware : public Middleware {
public:
    void handle(Request& request, function<void()> next) override {
        cout << "[LOG] incoming request for " << request.path << endl;
        next(); // hands control to whatever comes next, then waits here
        cout << "[LOG] finished handling " << request.path << endl;
    }
};

class AuthMiddleware : public Middleware {
public:
    void handle(Request& request, function<void()> next) override {
        if (request.authToken != "valid-token") {
            cout << "[AUTH] rejected, missing or invalid token" << endl;
            return; // short circuits here, next is never called
        }
        request.setAttribute("user", "verified-user");
        cout << "[AUTH] token accepted, request continues" << endl;
        next();
    }
};

class FinalHandler {
public:
    void handle(Request& request) {
        cout << "[HANDLER] serving " << request.path << " for " << request.getAttribute("user") << endl;
    }
};

// Wires an ordered list of middlewares plus a terminal handler into one callable chain
class MiddlewareChain {
    vector<shared_ptr<Middleware>> middlewares;
    FinalHandler finalHandler;

public:
    MiddlewareChain(vector<shared_ptr<Middleware>> middlewares, FinalHandler finalHandler)
        : middlewares(middlewares), finalHandler(finalHandler) {}

    void run(Request& request) {
        execute(0, request);
    }

private:
    void execute(int index, Request& request) {
        if (index == (int)middlewares.size()) {
            finalHandler.handle(request);
            return;
        }
        auto current = middlewares[index];
        current->handle(request, [this, index, &request]() { execute(index + 1, request); });
    }
};

int main() {
    vector<shared_ptr<Middleware>> chainMiddlewares = { make_shared<LoggingMiddleware>(), make_shared<AuthMiddleware>() };
    MiddlewareChain chain(chainMiddlewares, FinalHandler());

    cout << "Request with a valid token:" << endl;
    Request req1("/orders", "valid-token");
    chain.run(req1);

    cout << "Request with no token:" << endl;
    Request req2("/orders", "");
    chain.run(req2);

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Request
{
    private string path;
    private string authToken;
    private Dictionary<string, string> attributes = new Dictionary<string, string>();

    public Request(string path, string authToken)
    {
        this.path = path;
        this.authToken = authToken;
    }

    public string GetPath()
    {
        return path;
    }

    public string GetAuthToken()
    {
        return authToken;
    }

    public void SetAttribute(string key, string value)
    {
        attributes[key] = value;
    }

    public string GetAttribute(string key)
    {
        string value;
        if (attributes.TryGetValue(key, out value))
        {
            return value;
        }
        return null;
    }
}

interface IMiddleware
{
    void Handle(Request request, Action next);
}

class LoggingMiddleware : IMiddleware
{
    public void Handle(Request request, Action next)
    {
        Console.WriteLine("[LOG] incoming request for " + request.GetPath());
        next();
        Console.WriteLine("[LOG] finished handling " + request.GetPath());
    }
}

class AuthMiddleware : IMiddleware
{
    public void Handle(Request request, Action next)
    {
        string token = request.GetAuthToken();
        if (token == null || token != "valid-token")
        {
            Console.WriteLine("[AUTH] rejected, missing or invalid token");
            return;
        }
        request.SetAttribute("user", "verified-user");
        Console.WriteLine("[AUTH] token accepted, request continues");
        next();
    }
}

class FinalHandler
{
    public void Handle(Request request)
    {
        Console.WriteLine("[HANDLER] serving " + request.GetPath() + " for " + request.GetAttribute("user"));
    }
}

class MiddlewareChain
{
    private readonly List<IMiddleware> middlewares;
    private readonly FinalHandler finalHandler;

    public MiddlewareChain(List<IMiddleware> middlewares, FinalHandler finalHandler)
    {
        this.middlewares = middlewares;
        this.finalHandler = finalHandler;
    }

    public void Run(Request request)
    {
        Execute(0, request);
    }

    private void Execute(int index, Request request)
    {
        if (index == middlewares.Count)
        {
            finalHandler.Handle(request);
            return;
        }
        IMiddleware current = middlewares[index];
        current.Handle(request, () => Execute(index + 1, request));
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        MiddlewareChain chain = new MiddlewareChain(
            new List<IMiddleware> { new LoggingMiddleware(), new AuthMiddleware() },
            new FinalHandler()
        );

        Console.WriteLine("Request with a valid token:");
        chain.Run(new Request("/orders", "valid-token"));

        Console.WriteLine("Request with no token:");
        chain.Run(new Request("/orders", null));
    }
}

```

**go**

```go
package main

import "fmt"

type Request struct {
	path       string
	authToken  *string
	attributes map[string]string
}

func NewRequest(path string, authToken *string) *Request {
	return &Request{path: path, authToken: authToken, attributes: make(map[string]string)}
}

func (r *Request) GetPath() string {
	return r.path
}

func (r *Request) GetAuthToken() *string {
	return r.authToken
}

func (r *Request) SetAttribute(key string, value string) {
	r.attributes[key] = value
}

func (r *Request) GetAttribute(key string) string {
	value, ok := r.attributes[key]
	if !ok {
		return "null"
	}
	return value
}

type Middleware interface {
	Handle(request *Request, next func())
}

type LoggingMiddleware struct{}

func (l *LoggingMiddleware) Handle(request *Request, next func()) {
	fmt.Println("[LOG] incoming request for " + request.GetPath())
	next()
	fmt.Println("[LOG] finished handling " + request.GetPath())
}

type AuthMiddleware struct{}

func (a *AuthMiddleware) Handle(request *Request, next func()) {
	token := request.GetAuthToken()
	if token == nil || *token != "valid-token" {
		fmt.Println("[AUTH] rejected, missing or invalid token")
		return
	}
	request.SetAttribute("user", "verified-user")
	fmt.Println("[AUTH] token accepted, request continues")
	next()
}

type FinalHandler struct{}

func (f *FinalHandler) Handle(request *Request) {
	fmt.Println("[HANDLER] serving " + request.GetPath() + " for " + request.GetAttribute("user"))
}

type MiddlewareChain struct {
	middlewares  []Middleware
	finalHandler *FinalHandler
}

func NewMiddlewareChain(middlewares []Middleware, finalHandler *FinalHandler) *MiddlewareChain {
	return &MiddlewareChain{middlewares: middlewares, finalHandler: finalHandler}
}

func (c *MiddlewareChain) Run(request *Request) {
	c.execute(0, request)
}

func (c *MiddlewareChain) execute(index int, request *Request) {
	if index == len(c.middlewares) {
		c.finalHandler.Handle(request)
		return
	}
	current := c.middlewares[index]
	current.Handle(request, func() { c.execute(index+1, request) })
}

func main() {
	chain := NewMiddlewareChain(
		[]Middleware{&LoggingMiddleware{}, &AuthMiddleware{}},
		&FinalHandler{},
	)

	validToken := "valid-token"
	fmt.Println("Request with a valid token:")
	chain.Run(NewRequest("/orders", &validToken))

	fmt.Println("Request with no token:")
	chain.Run(NewRequest("/orders", nil))
}

```

---

## 7. Code Breakdown

- **Request** carries an auth token plus a generic attributes map, so AuthMiddleware can stash a verified user and FinalHandler can read it later without either one knowing about the other directly.
- The **Middleware** interface defines exactly one method, handle, that takes the request plus a next reference representing everything that comes after this middleware.
- **LoggingMiddleware** prints before calling next and again after it returns, which only works because next is a real call that blocks until everything deeper in the chain has finished.
- **AuthMiddleware** checks the token first. If it fails, it prints a rejection and returns immediately without ever calling next, which is exactly what short-circuits the chain.
- **MiddlewareChain execute** tracks a single index and recurses by calling itself with index plus one wrapped inside a small function, so each middleware only ever sees one next callback, never the whole list.
- **main** builds one chain and reuses it twice, once with a valid token and once without one, which is exactly how a real server reuses one wired chain across every incoming request.

---

## 8. Dry Run & Tracing Requests Through the Chain

![Trace of a request with a valid token flowing through the entire chain](../images/middlewares/1784889848352-851947276.png)

Trace the first call, running the chain with a valid token, step by step.

![Trace of a request with no token being stopped at AuthMiddleware](../images/middlewares/1784889849782-129839303.png)

Now trace the second call, running the chain with no token at all, and notice exactly where it diverges from the first trace.

| Step | Request | What Happens |
|---|---|---|
| 1 | Valid token | Enters LoggingMiddleware, which logs the incoming request and calls next |
| 2 | Valid token | Enters AuthMiddleware, the token matches, it sets the user attribute and calls next |
| 3 | Valid token | Reaches FinalHandler, which prints the response using the attribute AuthMiddleware set |
| 4 | Valid token | Control unwinds back through LoggingMiddleware, which prints its final log line |
| 5 | No token | Enters LoggingMiddleware, which logs the incoming request and calls next |
| 6 | No token | Enters AuthMiddleware, the token check fails, it prints a rejection and returns without calling next |
| 7 | No token | FinalHandler never runs, and LoggingMiddleware never prints its final log line either |

---

## 9. Behind the Scenes (How next Actually Works)

---

### 9.1 next Is a Closure Over the Rest of the Chain

A middleware never sees the whole list of remaining middlewares, and it never needs to. The chain runner bundles everything that comes after the current middleware, whether that is three more middlewares or the final handler, into a single callable next. Calling it once is enough to advance the entire rest of the chain.

![Call stack entering each middleware through next and unwinding back out afterward](../images/middlewares/1784889851453-534090930.png)

This is why LoggingMiddleware can print something both before and after next. Entering next pushes deeper into the chain, and only once the final handler has returned does control unwind back out, one middleware at a time, in exactly the reverse order it went in.

---

### 9.2 Building the Chain Once, Reusing It For Every Request

In a real server, the chain is normally built once, when the application starts up, by registering middlewares in the order they should run. That same wired chain, the same list of middlewares plus the same final handler, then processes every single incoming request. Only the Request object changes between calls, the chain structure itself stays exactly the same.

---

## 10. Real-World Use Cases & Industry Examples

- **E-commerce:** a checkout request passes through cart validation middleware and inventory lock middleware before ever reaching the order creation handler.
- **Banking:** a funds transfer request passes through fraud detection middleware and daily limit middleware before the transfer handler ever moves any money.
- **Social Media:** a new post request passes through content moderation middleware and spam detection middleware before the publish handler makes it visible to anyone.
- **Gaming:** a multiplayer move request passes through anti cheat middleware and lag compensation middleware before the game server handler applies it to the match.

The exact same chain shape shows up everywhere, only the specific middlewares change:

![The same middleware chain shape reused across different domains](../images/middlewares/1784889853189-68036881.png)

This exact pattern is also baked directly into some of the most widely used web frameworks in the industry:

![Express.js request passing through a chain of registered middleware functions](../images/middlewares/1784889855005-86268969.png)

Express.js, one of the most widely used Node.js web frameworks, builds this pattern directly into its core. Every Express application is, at heart, an ordered list of middleware functions registered when the app is configured, and every incoming request walks through that exact list before reaching the route handler that finally sends a response. Spring applications lean on the same idea through their Filter and Interceptor chains, run before a controller ever sees the request.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Each cross-cutting concern lives in exactly one reusable place instead of being copied into every handler. | A long chain can make it harder to trace exactly which middleware produced a given response without good logging. |
| Middlewares can be reordered, added, or removed without touching the final handler at all. | Order matters a great deal, and putting two middlewares in the wrong order can silently break behavior. |
| Any middleware can short-circuit the chain early, stopping bad requests before they waste any real work. | A slow or blocking middleware placed early in the chain slows down every single request, even the ones it approves. |
| Individual middlewares are small and easy to unit test in isolation from the rest of the chain. | Debugging shared state that one middleware sets and another reads can be confusing if that contract is not documented. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Putting authentication after a middleware that already does expensive work, wasting effort on requests that get rejected anyway.
- Forgetting that a middleware which never calls next also prevents any response from reaching the caller, unless it sends its own response first.
- Sharing mutable state between middlewares through global variables instead of passing it through the request object itself.
- Writing one giant middleware that handles logging, authentication, and validation together, instead of several small, independently testable ones.

### 12.2 Best Practices

- Order middlewares from cheapest check to most expensive, so obviously bad requests get rejected before any real work happens.
- Keep every middleware focused on exactly one concern, so it can be reused, tested, and reordered independently of the rest.
- Attach data one middleware discovers, like a verified user, directly onto the request object so later middlewares and the handler can read it safely.
- Log clearly whenever a middleware short-circuits the chain, since that is usually the most useful place to look when debugging a rejected request.

---

## 13. Key Takeaways & Cheat Sheet

- A middleware is a small, independent unit that intercepts a request before it reaches its final handler.
- Middlewares are chained together, each one calling next to pass control forward, or not calling it to short-circuit the chain.
- The same chain instance is usually built once and reused for every incoming request, only the request itself changes.
- Ordering matters, since each middleware only sees whatever request state the earlier middlewares left behind.
- This pattern is a concrete application of the Chain of Responsibility idea, used everywhere from Express.js to Spring Filter and Interceptor chains.

| Concept | What It Means |
|---|---|
| Middleware | An independent unit that intercepts a request before the final handler |
| next | Call it to continue the chain, skip it to stop the chain right there |
| Short-circuit | A middleware stopping the chain early by not calling next |
| Chain | The full ordered sequence of middlewares plus the final handler |
| Handler | The last stop in the chain, the code that actually fulfills the request |

> **Interview tip**
> 
> If asked why middleware exists instead of just calling several functions at the top of every handler, the sharpest answer is reuse and ordering: each middleware is written once, can be composed in any order across any set of routes, and can short-circuit the chain the moment it detects a problem, without the handler ever needing to know any of that happened.
