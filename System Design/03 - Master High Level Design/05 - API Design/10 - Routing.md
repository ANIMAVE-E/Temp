# Routing

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/routing

Picture a large office building with a mail room at the ground floor. An envelope arrives addressed to "Legal, 4th floor". Nobody expects it to wander the halls until it happens to land on the right desk. Someone in the mail room reads the address, checks it against a directory, and sends it up to the right department. A backend server does exactly this for every request that lands on it.

Every request that reaches your server carries two pieces of information that matter before anything else: an **HTTP method** and a **URL path**, something like `GET /users/42` or `POST /orders`. Before your application logic can run, something has to look at those two things and decide which function should actually handle the request. That something is the **router**.

Routing sounds almost too simple once you say it out loud: match a path to a function. But the details are where real backend systems live or die. How do you match a path that contains a variable, like a user id? What happens when two different routes could both plausibly match the same request? How do you keep the lookup fast when a service has hundreds or thousands of routes? And how does routing cooperate with everything else sitting around it, like middleware and gateways? This topic works through all of that.

![A router matches an incoming method and path to the one function that should handle it, like mail routed to the right office](../images/routing/1785396031250-60045823.png)

---

## 1. What a Router Actually Does

At its core, a router is a lookup structure. You register a set of rules ahead of time, each rule pairing a method and a path pattern with a handler function, and at request time the router searches that structure for the rule that fits the incoming request. If it finds one, it hands control to the matching handler. If it does not, it falls through to a default, usually a 404 response.

The key you search on has two parts, not one. `GET /users/42` and `DELETE /users/42` share the exact same path but must reach completely different handlers, one that reads a user and one that deletes it. So a router is really matching on the pair of **method and path** together, not the path alone.

> **The one line version**
> 
> A router is the part of your server that decides which function should run for a given request, based on its HTTP method and URL path.

In a toy application you could write this matching logic by hand with a chain of if statements checking the method and path one by one. That works for five routes. It falls apart at fifty, both because it is slow to scan linearly and because it is miserable to maintain. This is exactly why every serious backend framework, whether it is Express, Spring, Django, or Gin, ships with a router as a first class piece of the framework rather than something you build yourself.

**javascript**

```javascript
// A route is really just: (method, path pattern) -> handler
app.get('/users/:id', getUserHandler);
app.post('/users', createUserHandler);
app.delete('/users/:id', deleteUserHandler);
```

Notice that registering a route does not run the handler. It only records an entry in the router. The handler only executes later, when an actual request arrives and its method and path satisfy that entry. Keeping registration and execution separate is what lets a router be built once at startup and then reused, unchanged, for every request the server ever receives.

---

## 2. Matching a Request: Method and Path

When a request arrives, the router first reads the method off the request line, then splits the path into segments using the forward slash as a separator. `/users/42/orders` becomes three segments: `users`, `42`, and `orders`. Matching then proceeds segment by segment against each registered route pattern, rather than treating the whole path as one opaque string.

A segment can match in one of a few ways. It can be an exact literal, where the segment in the request must equal the segment in the pattern character for character. It can be a parameter placeholder, which matches any non empty segment and captures its value. Or, less commonly, it can be a wildcard that matches one or more remaining segments at once. We look at each of these in the next few sections.

- Method match: the request method must equal the method the route was registered under.
- Segment count: in the simplest routers, the number of path segments must line up with the pattern.
- Segment by segment comparison: each segment is checked as literal, parameter, or wildcard.
- First full match wins: the router stops at the first rule that satisfies every segment.

This segment by segment view matters later, because it is exactly the structure that lets fast routers organize their rules into a tree instead of a flat list, which we get to in the section on trees and tries.

| Segment Type | How It Matches | Example |
|---|---|---|
| Literal | Must equal the request segment exactly | users, health, new |
| Parameter | Matches any single non empty segment | :id, :orderId |
| Wildcard | Matches one or more remaining segments | *, files/* |

> 🧪 **Tracing a match**
> 
> GET /users/42/orders against the pattern /users/:id/orders. Segment one, "users", matches the literal "users". Segment two, "42", matches the parameter ":id" and is captured. Segment three, "orders", matches the literal "orders". All three segments agree, so the route matches and id is bound to "42".

---

## 3. Path Parameters vs Query Parameters

Two different mechanisms let a route accept variable data, and it is easy to blur them together if you have not seen them named side by side. A **path parameter** is a placeholder segment inside the route pattern itself, written as `:id` or `{id}` depending on the framework. A **query parameter** is a key and value pair appended after a question mark at the end of the URL, and it is not part of the route pattern at all.

**text**

```text
GET /users/42?include=orders&sort=recent

// Path parameter, captured by the route pattern /users/:id
params = { id: "42" }

// Query parameters, always available regardless of route pattern
query = { include: "orders", sort: "recent" }
```

The semantic difference is worth internalising rather than memorising. A path parameter identifies **which resource** you mean, so it participates directly in matching the route, and a request without it simply does not match that route at all. A query parameter modifies or filters a request for a resource that has already been identified, and it is essentially always optional, so the router treats it as separate from the matching process entirely.

| Aspect | Path Parameter | Query Parameter |
|---|---|---|
| Location | Inside the URL path, e.g. /users/:id | After the question mark, e.g. ?sort=recent |
| Purpose | Identifies a specific resource | Filters, sorts, or configures the response |
| Required | Always, or the route does not match | Usually optional |
| Affects routing | Yes, part of the match | No, read after the route is already matched |

A useful rule of thumb when designing an endpoint: if leaving the value out would make the URL point at a completely different thing, it belongs in the path. If leaving it out just changes how the same thing is presented, it belongs in the query string.

> **A small parsing pitfall**
> 
> Frameworks disagree on how to parse a repeated query key like ?tags=a&tags=b. Some produce an array, some keep only the last value. If your API accepts repeated keys, check your framework behavior explicitly rather than assuming.

---

## 4. Static Routes vs Dynamic Routes

A **static route** is one whose entire path is fixed text, like `/health` or `/users/new`. Nothing about it varies from request to request, so checking whether a path matches it is a plain string comparison. A **dynamic route** contains at least one parameter segment, like `/users/:id`, so matching it means checking that the fixed segments line up and then simply accepting whatever value sits in the parameter position.

The practical difference is speed and specificity. A static route can, in principle, be matched with a direct lookup, similar to looking a word up in a dictionary. A dynamic route needs a small amount of pattern matching work for every request, since the router cannot know ahead of time what value will show up in the parameter segment. Neither is slow in absolute terms on modern hardware, but the distinction becomes important once you have to decide which of two candidate routes should win, which is exactly the next section.

> **Specificity is the underlying idea**
> 
> A static route is maximally specific, it describes exactly one path. A dynamic route is deliberately less specific, trading precision for the ability to cover a whole family of paths with one rule.

---

## 5. Route Precedence and Conflicts

Here is a scenario that trips up almost everyone the first time they meet it. Suppose you register both of these routes.

**javascript**

```javascript
app.get('/users/:id', getUserHandler);
app.get('/users/new', showNewUserFormHandler);
```

A request for `GET /users/new` is genuinely ambiguous on paper. It matches `/users/:id` with `id` captured as the literal string "new", and it also matches `/users/new` exactly. Which handler actually runs depends entirely on the framework rules and, in many frameworks, on registration order. In Express, for example, routes are tried in the order they were registered, so with the code above the dynamic route wins and the form handler is never reached, because `/users/:id` was declared first and happily swallows the request.

![A request can genuinely match two different route patterns at once, and registration order decides which one wins](../images/routing/1785396031252-702727481.png)

> **The fix is ordering, not cleverness**
> 
> Register the more specific, static route before the more general, dynamic one. Some frameworks automatically prefer static matches regardless of order, but you should never rely on that without checking your framework documentation.

This class of bug is called a **route conflict**, and it gets worse as an API grows, because two routes that looked unrelated when they were written months apart can quietly start overlapping. Good API design keeps an eye out for this by grouping related routes together in the codebase and by preferring precise, static segments over parameters whenever the set of valid values is actually small and known ahead of time, such as `new`, `me`, or `search`.

Well built routers resolve this deterministically rather than leaving it to chance. Some rank routes by specificity automatically, treating a literal segment as more specific than a parameter segment at the same position. Others simply document that registration order is the tiebreaker. Either way, the lesson for you as the person writing routes is the same: assume overlap is possible, and be deliberate about which route should win.

> A router that resolves conflicts by accident today will resolve them differently, and break something, the day someone adds one more route.

---

## 6. Nested and Grouped Routes

Real APIs quickly grow into dozens of related routes, and writing every one of them out flat becomes hard to read and easy to get wrong. Most frameworks let you group routes under a shared path prefix, often called a sub router or a router group, so that related endpoints live together in the code the same way they live together in the URL space.

**javascript**

```javascript
const usersRouter = express.Router();
usersRouter.get('/', listUsers);
usersRouter.get('/:id', getUser);
usersRouter.post('/', createUser);

app.use('/users', usersRouter);
// Final routes: GET /users, GET /users/:id, POST /users/:id
```

Grouping is not just cosmetic. A router group is also a natural place to attach middleware that should apply to everything under that prefix, such as an authentication check that guards every `/admin/*` route without repeating the check on each individual handler. It keeps the relationship between a set of routes and the rules that govern them visible in one place rather than scattered across the file.

Nesting can go further than one level. An e commerce API might nest orders under users, giving routes like `/users/:userId/orders/:orderId`, which reads naturally as "the order belonging to this user". The tradeoff is that deep nesting makes URLs longer and handlers need to read more than one path parameter, so most teams cap nesting at two or three levels before flattening back out.

The same grouping idea shows up under different names across ecosystems. A Java Spring service groups routes with a class level `@RequestMapping` and per method `@GetMapping` or `@PostMapping` annotations, which plays the same role as an Express router group even though the syntax looks nothing alike.

**java**

```java
@RestController
@RequestMapping("/users")
class UserController {

  @GetMapping("/{id}")
  User getUser(@PathVariable String id) { ... }

  @PostMapping
  User createUser(@RequestBody UserDto dto) { ... }
}
```

---

## 7. Router Trees and Tries: How Fast Frameworks Match Routes

A router with ten routes can afford to check each one in turn until it finds a match, and nobody will notice the cost. A router with two thousand routes cannot, because checking every single pattern on every single request would make the router itself a bottleneck. Frameworks built for high throughput, such as Fastify, Gin, and many others, solve this by organizing routes into a **tree** rather than a flat list, often called a radix tree or a trie.

![Fast frameworks match routes with a prefix tree keyed on path segments instead of checking every route in turn](../images/routing/1785396031249-909891311.png)

The idea mirrors the segment by segment matching described earlier. Each node in the tree represents one path segment, and children of a node represent the possible next segments. Matching a request becomes walking down the tree one segment at a time, taking the literal branch if one exists for that exact segment, and falling back to a parameter branch otherwise. This turns the cost of matching into something proportional to the **length of the path**, not the **total number of registered routes**, which is a dramatic difference at scale.

> **Why this matters in an interview**
> 
> If asked how a router stays fast with a huge number of endpoints, the answer is a prefix tree keyed on path segments, giving lookup time proportional to path depth rather than route count.

> **Real world trie routers**
> 
> Fastify uses a router called find my way, Gin uses httprouter, and both are built on exactly this radix tree idea, which is a large part of why they benchmark so well under heavy route counts.

This structure also naturally resolves a good chunk of the precedence questions from the previous section, because literal children and parameter children live at distinct positions in the tree, and a well implemented trie router checks literal branches before falling back to a parameter branch at the same depth, without the two being confused for each other.

---

## 8. Wildcard and Catch All Routes

Sometimes you want a route that matches anything beyond a certain point, rather than one specific segment. This is a **wildcard** or **catch all** route, commonly written with a star, like `/files/*` to match any file path underneath `/files`, or a bare `*` to match absolutely anything that reaches the router.

**javascript**

```javascript
// Serve any file under /static, whatever the remaining path looks like
app.get('/static/*', serveStaticFile);

// Must be registered LAST: catches anything nothing else matched
app.use('*', (req, res) => res.status(404).send('Not found'));
```

Catch all routes are genuinely useful for a handful of purposes: serving static files where the remaining path is a filesystem path, building a reverse proxy that forwards whatever it receives to another service, and providing a clean custom 404 handler instead of letting the framework return a bare default. The one rule that matters is ordering. A catch all route has to be registered **after** every specific route, or it will intercept requests that a more specific handler should have received, since the router generally tries routes in the order they were added and a wildcard is happy to match almost anything.

- Serving a folder of static assets without listing every file as its own route.
- Forwarding unmatched paths to a legacy system during a gradual migration.
- Returning a single, well formatted 404 response instead of a framework default.

---

## 9. How Routing Interacts With Middleware

Routing rarely happens in isolation. Most frameworks let you attach **middleware**, functions that run before a route handler and can inspect, modify, or reject the request on the way through. A request typically passes through a chain of middleware, then reaches the router, and only then reaches the specific handler the router selected.

![A request passes through global and then route-scoped middleware before the matched handler actually runs](../images/routing/1785275759631-935118512.png)

Middleware can be global, applied to every request regardless of route, or scoped to a specific route or router group, as mentioned earlier in the section on nested routes. Authentication checks, request logging, body size limits, and CORS headers are classic examples of middleware that commonly run before routing decides exactly which business logic to invoke.

The relationship is worth stating plainly: routing decides **which function runs**, and middleware decides **what happens on the way there and back**. Both matter for a complete request path, but they are solving different problems, and conflating them tends to produce handlers that are doing too much.

> **Order of registration is order of execution**
> 
> Global middleware registered before a router runs on every request the router later matches. Middleware attached to a specific group only runs for requests inside that group. Getting this ordering backwards is a common source of subtle authentication gaps.

---

## 10. Routing and API Gateways

In a system built from many small services rather than one large one, routing happens at more than one layer. An **API gateway** sits in front of the whole system and makes a coarse routing decision first, deciding which downstream service should even receive a given request, based on things like the path prefix or the hostname. Each individual service then runs its own internal router to decide which specific handler inside that service should process the request.

It helps to think of this as two routers doing two different jobs at two different granularities. The gateway routes by **service**, sending `/orders/*` to the orders service and `/payments/*` to the payments service. The service level router then routes by **handler** inside that one service, exactly as described throughout this topic. The full mechanics of gateways, including load balancing and cross cutting concerns like rate limiting, are covered in the API Gateways topic, since that is a distinct concern from the handler level matching this topic focuses on.

A concrete example makes the split obvious. An online store might run separate services for catalogue, orders, and payments behind one gateway. A request to `/orders/981/status` is routed by the gateway to the orders service purely based on the `/orders` prefix, and only then does the orders service own router match `/:id/status` to the specific handler that reads order status.

---

## 11. Versioned Routing

APIs change over time, but clients built against an older version cannot always upgrade the moment you ship a new one. Versioned routing solves this by keeping multiple versions of a route reachable at once, most commonly using a path prefix like `/v1/orders` and `/v2/orders`, each backed by its own router and, often, its own set of handlers.

![Versioned routing keeps older clients working through a URL prefix, a header, or content negotiation](../images/routing/1785275762068-678380483.png)

- URL prefix versioning: /v1/orders and /v2/orders, simple and visible in every request.
- Header based versioning: the client sends a version in a custom header, keeping URLs stable.
- Content negotiation: the version is encoded in the Accept header alongside the media type.

URL prefix versioning is by far the most common in practice, mostly because it is the easiest to test, cache, and reason about, since two different versions are simply two different URLs rather than the same URL behaving differently depending on a header a developer might forget to send. A deeper comparison of versioning strategies and their tradeoffs lives in the API Versioning Strategies topic, since versioning touches far more than just the routing layer, including request and response shapes and deprecation policy.

**✅ Pros**

- URL prefix is visible, cacheable, and trivial to route on
- Header based keeps URLs stable across versions for clients that treat the URL as an identifier

**❌ Cons**

- URL prefix means the same resource has multiple URLs over time
- Header based hides the version from logs and browser history, making debugging harder

> **Version at the router, not inside the handler**
> 
> Keeping v1 and v2 as genuinely separate routes, even if they share most of their internal logic through shared functions, is much easier to reason about than a single handler branching internally on a version flag.

> 🧪 **Deprecating a version**
> 
> A team ships /v2/orders with a changed response shape while keeping /v1/orders alive and routed to the old handler. Clients migrate on their own schedule, and the v1 router entry is only deleted once monitoring shows real traffic has dropped to zero.

---

## 12. Common Pitfalls

A handful of routing mistakes show up again and again across real codebases, and most of them are easy to avoid once you know to look for them.

- Trailing slashes: whether /users and /users/ are treated as the same route differs by framework and by configuration, and inconsistency here causes confusing 404s for clients.
- Case sensitivity: /Users and /users may or may not match the same route depending on framework settings, and URLs are conventionally treated as case sensitive by the HTTP specification itself.
- Ambiguous overlapping routes: as covered earlier, a general dynamic route can silently swallow requests meant for a more specific static route.
- Parameter name collisions: reusing a parameter name like :id across nested routes for different resources makes handler code harder to read correctly.
- Forgetting to scope a catch all: a wildcard registered too early intercepts routes that were defined after it.

| Pitfall | Typical Fix |
|---|---|
| Trailing slash mismatch | Configure the router to normalize trailing slashes, or redirect one form to the other |
| Unexpected case sensitivity | Lowercase incoming paths consistently, or enable case insensitive matching |
| Static route shadowed by dynamic | Register static routes before dynamic ones covering the same prefix |
| Catch all firing too early | Register wildcard and 404 handlers last, after every specific route |

> **A cheap habit that prevents most of these**
> 
> Write a small test that hits every route with a sample request and asserts which handler responded. It catches precedence and ordering mistakes immediately, long before a client discovers them.

---

## 13. Where Routing Sits in the Request Lifecycle

Routing is deliberately one of the very first things that happens to an incoming request, and it is worth being precise about what comes before it and what comes after. Low level concerns like TLS termination and, in a distributed system, the API gateway hop described earlier, happen before a request even reaches your service router. Once the router has matched a request to a handler, the request body still has to be turned from raw bytes into a usable object, and that data still has to be checked before any business logic touches it.

![Routing sits early in the request lifecycle, right after TLS termination and before serialization and validation](../images/routing/1785275763722-734538793.png)

That next stage, turning a raw request body into an in memory object your code can work with, is **Serialization and Deserialization**, and the stage after that, checking the shape and rules of that object before trusting it, is **Request Validation and Transformation**. Routing only answers the question of which code should run. It deliberately does not look inside the request body at all, and that separation of concerns is exactly why these are three distinct topics rather than one blurred together.

---

## 14. Common Questions

**Does the order routes are registered in actually matter?** In most frameworks, yes, especially for resolving overlaps between static and dynamic routes, so register more specific routes first and catch all routes last.

**Is routing the same thing as an API gateway?** No. A gateway makes a coarse decision about which service should receive a request, while a router inside a service decides which specific handler should run. They are related but operate at different levels.

**Why do trie based routers matter for performance?** Because they make lookup time depend on the length of the path being matched rather than on the total number of registered routes, which stays fast even with thousands of endpoints.

**Should query parameters ever change which handler runs?** Generally no. Query parameters are meant to modify a request to an already identified resource, and using them to select entirely different behavior makes an API harder to predict and to cache.

**What is the safest way to avoid route conflicts?** Keep routes organized by resource using groups, prefer literal segments over parameters where the set of values is small and known, and write a test that exercises every route to confirm the intended handler responds.

**Does routing ever look inside the request body?** No. Routing decides on method and path alone. Anything about the body, including its shape and validity, is handled by the deserialization and validation stages that run after a handler has already been selected.

**Is a trailing slash difference worth worrying about?** Yes for public APIs. Pick one convention, configure the router to enforce it consistently, and either redirect or reject the other form rather than silently supporting both as separate routes.

---

## 15. Key Takeaways

- A router matches an incoming HTTP method and path to a specific handler function.
- Path parameters identify which resource a request refers to; query parameters filter or configure the response for an already identified resource.
- Static routes are fixed text; dynamic routes contain parameter segments and need pattern matching.
- Overlapping routes, like /users/:id versus /users/new, are resolved by specificity or registration order, and this is a common source of bugs.
- Grouping and nesting routes keeps related endpoints and their shared middleware organized together.
- Fast frameworks match routes using a tree keyed on path segments, keeping lookup speed independent of the total route count.
- Wildcard and catch all routes must be registered last so they do not swallow more specific routes.
- Routing is the first stage of the request pipeline; deserialization and validation always come after it, never before.

Once routing has selected a handler, the request is still just a bag of raw bytes and headers. Turning that into something your code can actually trust and use is the job of the next two stages in this series, starting with how a body gets deserialized back into an object.
