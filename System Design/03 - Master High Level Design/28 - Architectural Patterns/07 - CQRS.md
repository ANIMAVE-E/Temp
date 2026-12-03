# CQRS

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/cqrs

Open your banking app and do two very different things. Transfer money to a friend, then go check your last ten transactions.

Both actions involve the word money. Both touch the same account. But past that, they barely have anything in common.

**The transfer has to be exact.** It validates your balance, checks limits, and updates a number that has real consequences if it's wrong. **The transaction list just has to be fast.** Dates, amounts, a merchant name, nothing that needs a lock or a careful recheck.

Most apps don't split these two jobs apart. One model handles the transfer logic and also shapes the data for that list screen, dragging both very different jobs through the same code and often the same database tables. CQRS is what you get when you stop forcing that.

![A single shared model forced to handle both writes and reads against one database](../images/cqrs/1785396275561-336055874.png)

---

## 1. The Problem With One Model For Everything

In a typical CRUD setup, you've got one model, usually one class or one set of database tables, and it does everything. It validates and saves new data. It also gets queried, filtered, sorted, and joined to build whatever screen the user is looking at.

That works fine for a while. Then your product grows a dashboard, a search page, a report, an activity feed, and suddenly that one model is being asked to serve ten different read shapes on top of the write logic it was actually designed for.

You end up bolting on extra fields nobody writes to, adding indexes that only exist for one screen, and writing query methods that return half the object just to avoid a slow join. The model gets messy because it's serving two masters.

> **The symptom is usually query sprawl**
> 
> If you keep adding one-off query methods, extra joins, and denormalized fields to a model that's supposed to represent your business entity, that's usually a sign the read side and the write side have started pulling in different directions.

---

### 1.1 Why Reads And Writes Want Different Things

Writes care about correctness. When you place an order, the system needs to check stock, apply pricing rules, and save a consistent record. That naturally pushes you toward a normalized shape, one clear source of truth per fact, so nothing gets duplicated or contradicted.

Reads care about speed and shape. A dashboard showing order summaries doesn't want to join five tables every time someone loads the page. It wants one flat row per order, already computed, ready to hand to the screen.

Normalized and fast are often opposites. Normalization avoids duplication by spreading data across tables. Fast reads usually want the opposite, data pre-joined and duplicated in exactly the shape you'll display. That tension is the entire reason CQRS exists.

---

## 2. What CQRS Actually Means

CQRS stands for **Command Query Responsibility Segregation**. Strip away the jargon and it says one thing: stop using the same model for writing data and reading data. Give each job its own path.

A **command** is any operation that changes state, placing an order, updating a profile, cancelling a booking. A **query** is any operation that reads state without changing anything, fetching a list, loading a dashboard, checking a balance.

Instead of one model trying to be good at both, you build a command model shaped around correctly applying changes, and a query model shaped around returning data as fast and as ready to use as possible.

![Client sending writes to a command model and reads to a separate query model](../images/cqrs/1785396275562-459310273.png)

---

### 2.1 Commands Vs Queries

> A command changes something and tells you whether it worked. A query tells you something and changes nothing.

| Commands | Queries |
|---|---|
| Change state | Read state only |
| Named as actions: PlaceOrder, CancelBooking | Named as questions: GetOrderSummary, ListOrders |
| Validated against business rules | Optimized for the exact screen or report |
| Usually return little, success or an id | Return exactly the shape the caller needs |

This split isn't new, it's the same idea as the older Command Query Separation principle applied at the level of a whole system instead of a single method. CQRS just takes it and lets each side have its own model, and sometimes its own storage.

![A command changing state versus a query returning data with no side effects](../images/cqrs/1785396275562-629414262.png)

---

## 3. The Simple Form Of CQRS

You don't need two databases to do CQRS. The lightest version keeps a single database and just splits the code into two model classes, one built for writing, one built for reading.

The command model looks like a normal domain object. It has validation, business rules, and methods that change its own state before saving. The query model looks nothing like that, it's often just a flat class or a projection built straight from a SQL query, with no behavior at all, just data.

![Same shared database with a command model for writes and a query model for reads](../images/cqrs/1785396275563-227749340.png)

**java**

```java
// Command side: enforces rules, owns the write path
public class OrderCommandModel {
    private String orderId;
    private String customerId;
    private List<OrderLine> lines;
    private OrderStatus status;

    public void place(List<OrderLine> lines, InventoryClient inventory) {
        if (lines.isEmpty()) {
            throw new IllegalArgumentException("Order needs at least one item");
        }
        for (OrderLine line : lines) {
            inventory.reserve(line.getSku(), line.getQuantity());
        }
        this.lines = lines;
        this.status = OrderStatus.PLACED;
    }
}

// Query side: no behavior, just the shape a screen needs
public class OrderSummaryModel {
    public String orderId;
    public String customerName;
    public int itemCount;
    public BigDecimal totalAmount;
    public String status;

    // built directly from a read-optimized query, never saved back
}
```

> **Same tables, different classes is still CQRS**
> 
> People assume CQRS means two databases. It doesn't. Splitting the model class is enough to count, as long as writes go through the command model's rules and reads never go through it at all.

---

## 4. The Advanced Form Of CQRS

The simple form fixes messy models but keeps both sides fighting over the same tables and the same indexes. The advanced form goes further: separate the write database from the read database entirely.

Commands go to a write store shaped for correctness, normalized, transactional, boring in the best way. Something then copies the results into a read store shaped purely for speed, denormalized, pre-joined, indexed for exactly the queries your screens run.

![Write database and read database kept in sync through emitted events](../images/cqrs/1785396275563-603914023.png)

That copying step usually runs off events. Every time a command changes something, it emits an event describing what happened. A separate process listens for that event and updates the read store to match.

---

### 4.1 Pairing CQRS With Event Sourcing

CQRS is often mentioned in the same breath as event sourcing, but they're two different decisions. Event sourcing means you store a log of every change as the source of truth, instead of storing just the current state.

They pair naturally because the same event that gets appended to the log for event sourcing can also be the thing that updates your read models. One stream of events, two consumers, your durable history and your fast read projections.

![Command model appending to an event store that projects into a read model](../images/cqrs/1785396275564-944271841.png)

> **You can use CQRS without event sourcing**
> 
> Plenty of systems split command and query models and even use separate databases without ever adopting event sourcing. A simple change data capture pipeline or a scheduled sync job can update the read store just as well. Don't reach for event sourcing just because you read the two terms together.

---

## 5. The Trade-Off You're Signing Up For

None of this is free. The moment you split reads and writes into separate models, you've got two things to build, test, and reason about instead of one. Split them into separate databases and you've added an entire sync pipeline that can break, lag, or drop events.

![A write flowing through validation into the normalized command side](../images/cqrs/1785396275564-733993866.png)

![A read hitting the denormalized query side for a fast response](../images/cqrs/1785396275565-641485921.png)

If your read store is physically separate, it will lag behind the write store by some amount, milliseconds usually, sometimes longer under load. That gap is **eventual consistency**, and it means a user can occasionally see stale data right after making a change.

![A short delay between a write being committed and the read store catching up](../images/cqrs/1785396275565-723455745.png)

| Pros | Cons |
|---|---|
| Read queries can be extremely fast and simple | Two models to build, test, and maintain instead of one |
| Write side stays clean, normalized, and focused on correctness | Separate stores add a sync pipeline that can fail or lag |
| Read and write sides can scale independently | Eventual consistency means brief staleness after a write |
| Read models can be reshaped per screen without touching writes | More moving parts to monitor, debug, and deploy |

> **Watch for the read-your-own-write bug**
> 
> A classic CQRS mistake: a user places an order, the app immediately redirects them to a summary page, and the summary hasn't synced yet. It looks like the order vanished. If you need the caller to instantly see their own write, either read from the command side for that one case or block briefly until the projection catches up.

---

## 6. When CQRS Is Worth It

CQRS earns its complexity when the read shape and the write shape genuinely don't match, and when reads dominate. Think analytics dashboards, activity feeds, search results, anything read constantly but built from writes that look nothing like the display.

![Simple CRUD apps skipping CQRS while read heavy complex query systems adopt it](../images/cqrs/1785396278353-920528527.png)

---

### 6.1 Good Fits

- **Read heavy systems**, reads outnumber writes by a large margin, so it's worth investing in the read path specifically.
- **Very different shapes**, the query needs joins, aggregation, or filtering that would be slow or awkward against the normalized write model.
- **Independent scaling**, you need to scale reads and writes separately, for example a write path that stays small while reads spike with traffic.
- **Reporting and dashboards**, screens that summarize a lot of underlying data and would otherwise run expensive aggregate queries on every load.

---

### 6.2 When It's Overkill

Most CRUD apps don't need any of this. If your reads are simple lookups by id or a basic filter, and your write shape already matches what the UI wants to show, one model does the job fine. Adding a second model and a sync pipeline just gives you more to maintain for no real gain.

> **Default to one model**
> 
> Start with a single model for both reads and writes. Only split into CQRS when you can point at a specific query that's slow, awkward, or fighting your write model, don't add it because it sounds like good architecture.

---

## 7. A Worked Example: The Order System

Say you're building an order system for an online store. Customers place orders, and a business dashboard shows order summaries, total spent, item counts, current status, refreshed constantly by the ops team.

![Order command model writing to the order database and syncing into a summary dashboard view](../images/cqrs/1785396278355-255234012.png)

---

### 7.1 The Command Side: Placing An Order

The write path stays normalized. An orders table, an order_items table, a customers table, all joined properly, all validated before anything is saved.

**java**

```java
public class PlaceOrderCommandHandler {
    private final OrderRepository orderRepository;
    private final InventoryClient inventory;
    private final EventPublisher events;

    public String handle(PlaceOrderCommand cmd) {
        for (OrderLine line : cmd.getLines()) {
            inventory.reserve(line.getSku(), line.getQuantity());
        }

        Order order = new Order(cmd.getCustomerId(), cmd.getLines());
        orderRepository.save(order); // normalized orders + order_items tables

        events.publish(new OrderPlacedEvent(order.getId(), order.getCustomerId(),
                order.getTotalAmount(), order.getLines().size()));

        return order.getId();
    }
}
```

---

### 7.2 The Query Side: The Order Summary

The dashboard doesn't touch the orders table at all. It reads from a separate, deliberately denormalized order_summary table, one row per order, already flattened, no joins needed.

**java**

```java
public class OrderSummaryQueryService {
    private final OrderSummaryReadStore readStore;

    public List<OrderSummaryModel> getDashboardFeed(String region) {
        // single flat table, indexed for this exact query, no joins
        return readStore.findByRegionOrderByPlacedAtDesc(region);
    }
}

public class OrderSummaryModel {
    public String orderId;
    public String customerName;
    public int itemCount;
    public BigDecimal totalAmount;
    public String status;
    public Instant placedAt;
}
```

---

### 7.3 Keeping Them In Sync

An event handler listens for OrderPlacedEvent and writes the matching row into order_summary. It doesn't touch the command side's tables, it only builds the read shape.

**java**

```java
@EventListener
public class OrderSummaryProjector {
    private final OrderSummaryReadStore readStore;
    private final CustomerLookup customers;

    public void on(OrderPlacedEvent event) {
        String customerName = customers.getName(event.getCustomerId());

        readStore.upsert(new OrderSummaryModel(
                event.getOrderId(),
                customerName,
                event.getItemCount(),
                event.getTotalAmount(),
                "PLACED",
                Instant.now()
        ));
    }
}
```

The order goes through the normalized command side and comes out correct. The dashboard reads from a purpose built table that never runs a join. The two sides only ever talk through the event, nothing else couples them.

> **This is exactly where eventual consistency shows up**
> 
> Between the order being saved and the projector finishing its update, the dashboard shows the old numbers. For a business dashboard refreshed every few seconds, that's completely fine. For a page telling the customer their own order just succeeded, you'd read straight from the command side instead.

---

## 8. The Interview Angle

In a system design interview, CQRS is not something you reach for by default, and saying its name without justifying it usually reads as a red flag rather than a strength.

What actually lands well is naming the specific mismatch. Something like: writes here are simple and low volume, but this dashboard needs aggregated numbers across millions of orders on every page load, so I'd keep a normalized write model and maintain a separate denormalized read table updated by an event, rather than running that aggregation live on every request.

- State the read pattern that's actually painful, don't just say the system is read heavy in general.
- Say what shape the write side needs to stay correct, and why that shape is a bad fit for the read.
- Be upfront about the cost, eventual consistency and a sync pipeline that can fail, and say how you'd detect or bound the lag.
- Mention the simple form first, same database, different model classes, before jumping straight to separate databases and event sourcing.

> CQRS is a targeted fix for a named pain point, not a default architecture. If you can't say exactly which read is the problem, you probably don't need it yet.
