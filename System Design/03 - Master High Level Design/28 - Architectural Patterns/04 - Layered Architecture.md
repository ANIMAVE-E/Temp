# Layered Architecture

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/layered-architecture

Think about a restaurant kitchen for a second.

The waiter takes your order and carries the food to your table. The chef cooks whatever the waiter writes down. The person in the stock room tracks ingredients and hands them to the chef when asked.

The waiter never walks into the stock room to grab flour. The chef never takes your order directly from you. Everyone only talks to the person right next to them in the chain, and nobody skips a step.

That is layered architecture. You already understand it, you just never called it that.

> Layered architecture organizes your codebase into horizontal layers, where each layer only talks to the layer directly below it.

- **Without layering**, your UI code, business rules, and database queries all live tangled together. Change one thing, three unrelated things quietly break.
- **With layering**, the UI only knows how to call the business layer. The business layer only knows how to call the data layer. Each piece can change on its own.

---

## 1. Introduction

Layered architecture is one of the oldest patterns in software design, and it is still the default shape of most backend services you will ever write.

It just means splitting your application into horizontal slices, where each slice has one job, and a request flows through them in a fixed order.

![Three stacked layers: presentation on top, business logic in the middle, data access at the bottom](../images/layered-architecture/1785396272999-32468911.png)

The three canonical layers are the presentation layer, which is whatever the user or client actually sees, the business logic layer, which holds the rules and decisions, and the data access layer, which talks to the database or whatever else stores your data.

---

### 1.1 The classic three tier example

The presentation layer is the entry point. It could be REST controllers, a rendered web page, or a mobile app screen. Its only job is to accept input and show output, it should not contain business rules.

The business, or application, layer is where the actual point of your app lives. Is this user allowed to place this order. Does this discount code still apply. This is the layer that makes decisions.

The data layer only knows how to read and write data. Repositories, an ORM, raw SQL, it does not know or care why a row is being saved, only how to save it.

![A client request flowing through presentation, business logic, and data access layers down to the database](../images/layered-architecture/1785396274877-565518707.png)

> **Naming varies**
> 
> Some diagrams add a fourth layer, like a separate service layer sitting between business logic and data access, or split presentation into a UI layer and an API layer. The names shift depending on who is drawing the diagram, but the idea stays the same: distinct responsibilities, stacked in a fixed order.

---

## 2. Why Layering Helps

Layering is not just tidiness for its own sake. It buys you three concrete things, and all three show up constantly in day to day work.

---

### 2.1 Separation of concerns

Each layer owns exactly one kind of decision. Presentation owns how things look and how input is accepted. Business logic owns whether an action is allowed and what happens next. Data access owns how something is physically stored.

- A designer can redo the whole UI without touching a single business rule
- A DBA can change an index or even swap databases without the business layer noticing
- A new hire can be handed just the business layer and understand the rules of the app without reading a line of SQL

---

### 2.2 You can test and change layers independently

You can mock the repository and test business logic without ever touching a real database. You can swap Postgres for Mongo without rewriting a single business rule, as long as the data layer's contract stays the same. You can redesign the entire UI without touching the backend at all.

> **This only holds if layers talk through contracts**
> 
> The independence you get from layering depends entirely on layers only communicating through clean interfaces. The moment a layer reaches around another and touches its internals directly, this whole benefit quietly disappears.

---

### 2.3 An easy structure to onboard into

Any developer joining your team has probably seen a controller, service, repository split before. It is close to an industry wide convention at this point, which means you spend far less time explaining your architecture and more time explaining your actual business rules.

| Pros | Cons |
|---|---|
| Clear separation of concerns, each piece is easy to reason about alone | Extra indirection, a simple change can mean touching three files instead of one |
| A pattern most developers already know on day one | Every request pays the cost of traversing every layer, even trivial ones |
| Layers can be replaced or upgraded without touching the rest | Strict layering does not stop a team from making a mess inside a single layer |

---

## 3. The Strict Layering Rule

Every benefit in the previous section only exists if you follow one rule consistently. Break it occasionally and you keep the cost of layering without keeping the benefit.

---

### 3.1 A layer calls only the layer directly below it

Presentation calls business logic. Business logic calls data access. Presentation never calls data access directly, and no layer ever reaches two levels down just because it is convenient in the moment.

![Presentation calling business logic, business logic calling data access, with no calls flowing back upward](../images/layered-architecture/1785396274878-493395436.png)

---

### 3.2 No calling upward, ever

A data layer should never know about, or call back into, business logic to trigger something. That inverts the whole dependency direction. Once a lower layer depends on a higher one, you no longer have layers, you have a cycle wearing a layered diagram as a costume.

> **Watch for sneaky upward calls**
> 
> This rule gets broken quietly more often than you would expect. An ORM lifecycle hook that fires business logic on save, or a database trigger that calls out to an application event, both technically make the data layer aware of business rules. Worth auditing for.

---

## 4. Common Violations and Their Cost

Layering violations rarely happen on purpose. They happen under deadline pressure, one line at a time, and the cost only shows up months later.

---

### 4.1 Business logic hitting the database directly

A developer under pressure writes a quick query straight inside the service layer, skipping the repository, just this once, to save time before a release.

**javascript**

```javascript
// business layer, violates the rule by reaching into the database directly
class OrderService {
  async placeOrder(request) {
    // should have called orderRepository.save(...) instead
    const client = await db.connect();
    await client.query(
      "INSERT INTO orders (user_id, item_id, quantity) VALUES ($1, $2, $3)",
      [request.userId, request.itemId, request.quantity]
    );
  }
}
```

![Presentation layer bypassing business logic and calling the data access layer directly](../images/layered-architecture/1785396274878-49835191.png)

Now two code paths know how the orders table is structured instead of one. Change the schema later and you have to hunt down every place that snuck in a direct query, instead of updating a single repository method.

---

### 4.2 The tangled dependency graph

One shortcut is forgivable. Repeated shortcuts turn a clean top to bottom flow into a graph where almost anything can call almost anything.

![Presentation and business layers both bypassing the layer below them and calling the database directly](../images/layered-architecture/1785396274879-46259341.png)

- You become afraid to change the database schema because you no longer know everything that touches it
- You cannot tell which code path is the real one anymore, the documented flow or the shortcut someone added
- Onboarding a new developer means walking them through exceptions to the rule instead of just explaining the rule

---

## 5. Layered Architecture vs a Monolith

People use these two terms interchangeably a lot, which causes real confusion, because they actually answer two completely different questions.

---

### 5.1 One is deployment, the other is code organization

A monolith describes how you ship your app: one deployable unit, one process, one thing that gets pushed to a server. Layering describes how the code inside that unit is organized, nothing about deployment at all.

![A single service split along two independent axes, its deployment model and its internal layering](../images/layered-architecture/1785396274880-3913644.png)

---

### 5.2 You can combine them any way you like

Because the two ideas sit on different axes, you can mix and match them, and in practice every combination actually shows up in the real world.

| Combination | What it looks like |
|---|---|
| Monolith, well layered | One deployable service with a clean controller, service, and repository split inside it |
| Monolith, poorly layered | One deployable service where business logic is scattered across controllers and raw queries everywhere |
| Microservices, well layered | Many small deployable services, each one internally organized into clean layers |
| Microservices, poorly layered | Many small deployable services, each one still a tangled mess on the inside |

> **The takeaway**
> 
> Splitting into microservices does not automatically fix bad code organization, and staying a monolith does not automatically mean your code is a mess. These are separate decisions.

---

## 6. The Downside at Scale

Layering is not free, and it is worth being honest about where it starts to hurt once traffic and codebase size grow.

---

### 6.1 Layers can become a bottleneck

If every single request, no matter how trivial, must fully traverse every layer, you pay that traversal cost every single time. If one layer is slow, every request behind it queues up waiting.

![Three simultaneous requests all queueing at the business logic layer before reaching the data layer](../images/layered-architecture/1785396274881-127687116.png)

> **This is usually a design gap, not layering's fault**
> 
> The real problem is often missing caching or async handling, not layering itself. But a strict always go through every layer mindset makes this worse than it needs to be, since it discourages the shortcuts that would actually help, like caching at the presentation edge.

---

### 6.2 Strict layers do not prevent a big ball of mud

Layering only gives you structure between layers, not inside them. A team can still cram years of untangled logic into one four thousand line service class and call it layered because it technically lives in the service folder.

![Four modules calling each other in every direction with no clear structure, a big ball of mud](../images/layered-architecture/1785396274882-402365956.png)

![The same system organized as clean linear layers with no crossing dependencies](../images/layered-architecture/1785396274882-470171124.png)

The diagram looks completely different, but the line count and the actual logic could be identical. Layering is a shape you impose on your code, it does not enforce discipline inside each box on its own.

---

## 7. A Worked Example: Controller, Service, Repository

This is the most common real world shape of layering, and you will find some version of it in Express, Spring, Django, and basically every backend framework people actually use.

---

### 7.1 The request flow

![An HTTP request flowing through a controller, then a service, then a repository, then the database](../images/layered-architecture/1785396274882-470787097.png)

> 🧪 **Placing an order on an e-commerce site**
> 
> A POST request hits the controller, which only reads the request body and calls the service. The service checks that the quantity is valid and builds an order, then calls the repository to save it. The repository only knows how to run the insert statement. Each layer does exactly one job and hands off to the next.

---

### 7.2 Implementation

Here is that same flow as actual code, split cleanly across the three layers.

**javascript**

```javascript
// presentation layer: only handles HTTP details
class OrderController {
  constructor(orderService) {
    this.orderService = orderService;
  }

  async placeOrder(req, res) {
    const order = await this.orderService.placeOrder(req.body);
    res.status(201).json(order);
  }
}

// business layer: holds the actual rules
class OrderService {
  constructor(orderRepository) {
    this.orderRepository = orderRepository;
  }

  async placeOrder(request) {
    if (request.quantity <= 0) {
      throw new Error("quantity must be positive");
    }
    const order = {
      userId: request.userId,
      itemId: request.itemId,
      quantity: request.quantity,
    };
    return this.orderRepository.save(order);
  }
}

// data layer: only knows how to read and write orders
class OrderRepository {
  constructor(db) {
    this.db = db;
  }

  async save(order) {
    const row = await this.db.query(
      "INSERT INTO orders (user_id, item_id, quantity) VALUES ($1, $2, $3) RETURNING *",
      [order.userId, order.itemId, order.quantity]
    );
    return row;
  }
}
```

Notice the controller never touches SQL, the service never touches the request or response object, and the repository never validates a business rule. Any one of these three files could be rewritten completely without touching the other two, and that is the entire payoff of layering.

![A single microservice with its own controller, service, and repository layers inside it](../images/layered-architecture/1785396274883-356736464.png)

This same stack lives inside every microservice too. Layering does not disappear once you go distributed, it just repeats inside every smaller unit.

---

## 8. The Interview Angle

Interviewers bring this up because candidates sometimes treat layering and microservices as if you have to pick one. You do not.

---

### 8.1 Layering is the default inside a service, not an alternative to microservices

> Layered architecture answers how the code inside one service is organized. Microservices answers how many deployable services you have and how they talk to each other. Different questions, and both answers can be yes at the same time.

When you sketch a system design and draw a box for an orders service, that box is almost always internally layered by default. You do not need to draw it out, and interviewers do not expect you to unless the question is specifically about internal structure.

---

### 8.2 What to actually say in an interview

1. Assume each service you draw is internally layered unless told otherwise, since it is the default, not something you need to justify
2. If asked why layering, lead with separation of concerns and independent testing, not buzzwords
3. If asked about downsides, mention the traversal cost under load and that layering alone does not prevent a badly designed service

![Layering helps when boundaries stay clear, and needs to bend when a hot path demands raw performance](../images/layered-architecture/1785396275559-939375499.png)

---

## 9. Summary

Layered architecture splits your code into horizontal slices, presentation, business logic, and data access, where each layer only calls the layer directly below it. It buys you separation of concerns, independent testing, and a structure most developers already know. It costs you a little indirection and, if boundaries are not enforced, it will not save you from a messy codebase on its own.

- A layer calls only the layer directly below it, never skips down, never calls up
- A monolith and layering sit on different axes, you can combine them however you like
- At scale, every layer traversal has a cost, and strict layering does not stop a team from writing a big ball of mud inside one layer
- In interviews, treat layering as the assumed default inside a service, complementary to microservices, not competing with them

> **The one line to remember**
> 
> Layers exist to control dependencies. The moment a shortcut breaks that direction, even once, you start paying the cost of layering without keeping the benefit.
