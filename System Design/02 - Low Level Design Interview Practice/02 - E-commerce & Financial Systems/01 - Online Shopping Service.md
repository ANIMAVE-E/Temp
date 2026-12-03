# Online Shopping Service

*Low Level Design Interview Practice › E-commerce & Financial Systems*

Difficulty: **N/A** · Asked: **High** · Companies: Amazon, Flipkart, Myntra · Full Access

Source: https://algorithmxlr8.io/lld-problems/online-shopping-service

## Content

## 1. Problem Statement

Design the core of an **online shopping service** that prevents overselling without permanently locking inventory the moment someone glances at a product. When a buyer begins checking out, the requested quantity is **tentatively reserved**, decremented from available stock immediately, but only for a **limited window of time**. If the buyer completes checkout within that window, the reservation becomes a real order. If they abandon their cart or simply take too long, the reservation **automatically expires and the stock returns to the available pool**, whether or not anyone ever notices.- **Actors:** Buyer (reserves items, checks out), ShoppingService (the core orchestrator).
- **Scope:** stock-aware reservation with expiry, checkout confirming a set of reservations into an order, coupon-based discounting, and automatic release of abandoned holds.

The distinguishing mechanic is a temporary, time-bounded inventory hold, not a permanent lock. Every prior booking-style problem in this set (hotel rooms, movie seats, concert tickets) held a resource permanently once claimed; here a hold is provisional and silently releases itself if nobody follows through.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Reserve an item:** a buyer requests a quantity of a product; if enough stock is available, it is decremented and held under a time-bounded reservation.
- **Checkout:** a buyer confirms a set of active, unexpired reservations into a finalized order, with an optional coupon applied.
- **Automatic expiry:** a reservation not confirmed before its expiry time is released, returning its held quantity to available stock.
- **Reject on insufficient stock:** a reservation attempt that exceeds available stock is rejected with a clear reason.
- **Reject on expired checkout:** attempting to check out with an already-expired reservation is rejected, and that reservation's stock is released immediately as a side effect.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/online-shopping-service/1784921658861-389213816.png)

- **Scalability:** supporting many products, reservations, and orders must not require touching existing reservation logic.
- **Extensibility:** a new discounting scheme should plug in without rewriting the service.
- **Maintainability:** discounting, notification, and id creation are isolated in their own classes.
- **Performance:** reserving stock and creating a reservation is O(1) via a direct product lookup.
- **Thread safety:** two buyers reserving the last unit of a product concurrently must not both succeed.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- How long should a reservation hold stock before expiring, and is that window configurable per product?
- Should the background expiry sweep run on a fixed schedule, or should expiry only be checked lazily when a reservation is next touched?
- Can a single checkout span reservations for multiple different products at once?
- Should a coupon code be validated against usage limits or eligibility rules, or is it purely a flat discount lookup for this design?
- What should happen to a reservation if the buyer explicitly cancels it before its natural expiry?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- A reservation holds stock for a fixed window (10 time units in this design's demo scale) from the moment it is created.
- **Expiry is checked both lazily, whenever a reservation is next touched by a checkout attempt, and eagerly, via a periodic background sweep**, so stock is never held indefinitely even if nobody ever tries to check out.
- A single checkout call can confirm reservations spanning multiple different products into one order.
- A coupon code maps to a flat discount percentage via a simple lookup; usage limits and eligibility rules are noted as a future extension.
- Explicit buyer-initiated cancellation before natural expiry is out of scope for this design, noted as a follow-up.

---

## 6. Core Entities

The design centers on **three core entities**:

![](../images/online-shopping-service/1784921660618-951752939.png)

- **Product:** a catalog item with a price and available stock count.
- **Reservation:** a time-bounded hold against a product's stock for a specific quantity.
- **Order:** the finalized result of confirming one or more reservations at checkout.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/online-shopping-service/1784921662147-538436902.png)

- **Product to Reservation** is one-to-many.
- **Reservation to Order** is zero-or-one, since a reservation only becomes part of an order once confirmed at checkout.
- **Order to Product** is many-to-many, through its set of confirmed reservations.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/online-shopping-service/1784921682031-773316819.png)

---

## 9. Design Patterns Used

Three patterns keep discounting, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Discounting)

**Why needed:** how a coupon code translates into a discount is a business rule that changes independently of how reservations and checkout work.

![](../images/online-shopping-service/1784921663749-894978240.png)

**Why it is the best fit:** a new discounting scheme (tiered discounts, buy-one-get-one) is a new strategy implementation, with zero changes to ShoppingService. **What it solves:** it isolates a frequently-changed promotional rule from stable checkout logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** reservation creation, rejection, order confirmation, and expiry are all events a real storefront would want to react to (cart abandonment emails, inventory alerts).

![](../images/online-shopping-service/1784921665383-478767048.png)

**Why it is the best fit:** ShoppingService does not need to know who is listening. **What it solves:** it decouples the core reservation workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** reservation and order id generation should not be scattered across calling code.

![](../images/online-shopping-service/1784921667106-946806363.png)

**Why it is the best fit:** every reservation and order is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Product:** attributes productId, name, price, availableStock; responsibility: track a catalog item's current sellable quantity.
- **Reservation:** attributes reservationId, productId, quantity, expiresAt, status; responsibility: represent one time-bounded hold.
- **Order:** attributes orderId, userId, totalAmount, status; responsibility: represent one finalized purchase.
- **ShoppingIdFactory:** methods nextReservationId, nextOrderId; responsibility: generate sequential, correctly-prefixed ids.
- **ShoppingService:** the orchestrator; responsibility: validate and create reservations, confirm checkouts, release expired holds, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/online-shopping-service/1784921669762-413758740.png)

- **DiscountStrategy:** discountPercent(couponCode): returns the discount fraction to apply for a given coupon.
- **ShoppingObserver:** onReservationCreated / onReservationRejected / onOrderConfirmed / onReservationExpired: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **successful reservation and checkout with a discount**, a **rejection for insufficient stock**, and a **checkout attempt on an already-expired reservation**.

### 12.1 Successful Reservation and Checkout

![](../images/online-shopping-service/1784921691954-661705440.png)

### 12.2 Reservation Rejected for Insufficient Stock

![](../images/online-shopping-service/1784921694180-295693058.png)

### 12.3 Checkout on an Expired Reservation

![](../images/online-shopping-service/1784921695753-111318588.png)

---

## 13. Important Workflows

The **reservation, checkout, and background-release workflows**, alongside their rejection branches, look like this:

![](../images/online-shopping-service/1784921675359-616010192.png)

- **Reserve path:** reserve item → enough available stock → decrement stock, create a time-bounded reservation.
- **Reserve rejection path:** reserve item → not enough available stock → rejected.
- **Checkout path:** checkout → every reservation still active and unexpired → confirm into an order, apply discount.
- **Checkout rejection path:** checkout → a reservation has expired → release its stock immediately, reject the checkout.
- **Background path:** periodic sweep → any active reservation past expiry that nobody touched → release its stock.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **reserveItem(productId, quantity, currentTime):** creates a time-bounded reservation, or throws if stock is insufficient.
- **checkout(userId, reservationIds, couponCode, currentTime):** confirms a set of reservations into an order with a discount applied, or throws if any has expired.
- **expireReservations(currentTime):** a background sweep releasing any active reservation whose expiry has passed.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/online-shopping-service/1784921677959-522666269.png)

- **OutOfStockException:** available stock is less than the requested reservation quantity.
- **ReservationExpiredException:** checkout is attempted after a reservation's expiry has already passed.
- **InvalidReservationException:** an unknown reservation id passed to checkout.

---

## 16. Concurrency Considerations

The **critical race** is two buyers reserving the last available unit of a product at nearly the same moment.

![](../images/online-shopping-service/1784921679640-905454159.png)

Synchronizing the stock-check-and-decrement step per product ensures the check and the update happen **atomically**, so available stock can never go negative even under concurrent reservation attempts.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new discounting scheme (tiered by cart total, buy-one-get-one) is a new DiscountStrategy implementation.
- A new notification channel (cart abandonment email, low-stock alert) is a new ShoppingObserver implementation.
- Explicit buyer-initiated cancellation can reuse the exact same stock-release logic already built for expiry.
- A configurable reservation window per product, rather than one fixed global window, is a small change to how expiresAt is computed at reservation time.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Product tracks stock, DiscountStrategy decides pricing, ShoppingObserver reacts to events, each for one reason to change.
- **Open/Closed:** new discounting or notification behavior extends via new classes, not edits to ShoppingService.
- **Liskov Substitution:** any DiscountStrategy or ShoppingObserver implementation can replace another without breaking the service.
- **Interface Segregation:** ShoppingObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** ShoppingService depends on the DiscountStrategy and ShoppingObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A checkout attempt exactly at the expiry timestamp is treated as expired, using a strict less-than comparison for validity.
- A checkout spanning multiple reservations where only one has expired releases just that one and rejects the whole checkout, rather than partially confirming the others.
- A reservation confirmed into an order is never touched by the background reaper again, since it is no longer active.
- Two reservations for the same product from different buyers are tracked entirely independently, each with its own expiry.

---

## 20. Complexity Analysis

- **reserveItem:** O(1) for the stock check, decrement, and reservation creation.
- **checkout:** O(k) for k reservations being confirmed in one call.
- **expireReservations:** O(active reservations) per sweep.
- **Space:** O(products + reservations + orders) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/online-shopping-service/1784921698298-43110771.png)

- An index on Reservation(status, expiresAt) speeds up the background sweep's search for expired-but-still-active reservations.
- OrderItem links confirmed reservations to the order they became part of.

---

## 22. Improvements & Follow-Up Questions

- Support explicit buyer-initiated cancellation before natural expiry, reusing the existing stock-release logic.
- Add coupon usage limits and eligibility rules rather than a flat, unconditional lookup.
- Make the reservation window configurable per product or per promotional event.
- In a distributed deployment, move stock-decrement locking to a database-level row lock or a distributed lock rather than in-process synchronization.

---

## Complete Code Implementation

ReservationStatus, Product, Reservation, Order and ShoppingIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        ShoppingIdFactory factory = new ShoppingIdFactory();
        Product product = new Product("P1", "Wireless Mouse", 25.0, 2);
        Reservation reservation = new Reservation(factory.nextReservationId(), product.getProductId(), 1, 10);
        product.decreaseStock(reservation.getQuantity());
        System.out.println("Reservation " + reservation.getReservationId() + " holds " + reservation.getQuantity() + " of " + reservation.getProductId() + " until " + reservation.getExpiresAt() + ", status " + reservation.getStatus());
        System.out.println("Stock left for " + product.getProductId() + ": " + product.getAvailableStock());
        reservation.setStatus(ReservationStatus.CONFIRMED);
        double discount = 0.10;
        Order order = new Order(factory.nextOrderId(), "Alice", product.getPrice() * reservation.getQuantity() * (1.0 - discount));
        System.out.println("Order " + order.getOrderId() + " total " + order.getTotalAmount() + ", reservation status " + reservation.getStatus());
    }
}

// Lifecycle status of a single reservation.
enum ReservationStatus {
    ACTIVE,     // holding stock, not yet confirmed or expired
    CONFIRMED,  // became part of a real order
    EXPIRED     // released back to available stock without being confirmed
}

// A catalog item with a price and a sellable quantity.
class Product {
    private final String productId; // unique id
    private final String name;       // display name
    private final double price;       // price per unit
    private int availableStock;         // units currently sellable, not held by any active reservation

    public Product(String productId, String name, double price, int availableStock) {
        this.productId = productId;     // store id
        this.name = name;                 // store name
        this.price = price;                 // store price
        this.availableStock = availableStock; // store starting stock
    }

    public String getProductId() { return productId; }     // id getter
    public double getPrice() { return price; }               // price getter
    public int getAvailableStock() { return availableStock; }  // stock getter
    public void decreaseStock(int amount) { availableStock -= amount; } // hold stock, called on reservation
    public void increaseStock(int amount) { availableStock += amount; }  // release stock, called on expiry
}

// A time-bounded hold against a product's stock for a specific quantity.
class Reservation {
    private final String reservationId; // unique id, e.g. R1
    private final String productId;      // which product this holds stock for
    private final int quantity;           // how many units are held
    private final int expiresAt;           // the virtual time this hold expires
    private ReservationStatus status;       // current lifecycle state

    public Reservation(String reservationId, String productId, int quantity, int expiresAt) {
        this.reservationId = reservationId; // store id
        this.productId = productId;          // store product
        this.quantity = quantity;             // store quantity
        this.expiresAt = expiresAt;            // store expiry time
        this.status = ReservationStatus.ACTIVE; // starts active
    }

    public String getReservationId() { return reservationId; } // id getter
    public String getProductId() { return productId; }           // product getter
    public int getQuantity() { return quantity; }                  // quantity getter
    public int getExpiresAt() { return expiresAt; }                  // expiry getter
    public ReservationStatus getStatus() { return status; }            // status getter
    public void setStatus(ReservationStatus status) { this.status = status; } // status setter
}

// The finalized result of confirming one or more reservations at checkout.
class Order {
    private final String orderId;   // unique id, e.g. O1
    private final String userId;      // who placed it
    private final double totalAmount;   // final price after discount
    private String status;               // CONFIRMED

    public Order(String orderId, String userId, double totalAmount) {
        this.orderId = orderId;         // store id
        this.userId = userId;             // store buyer
        this.totalAmount = totalAmount;     // store final total
        this.status = "CONFIRMED";           // starts confirmed
    }

    public String getOrderId() { return orderId; }         // id getter
    public double getTotalAmount() { return totalAmount; }    // total getter
}

// Creates sequential, correctly-prefixed ids for reservations and orders.
class ShoppingIdFactory {
    private int reservationCounter = 0; // running id counter for reservations
    private int orderCounter = 0;         // running id counter for orders

    public String nextReservationId() {
        reservationCounter++;                    // bump id counter
        return "R" + reservationCounter;          // e.g. R1
    }

    public String nextOrderId() {
        orderCounter++;                    // bump id counter
        return "O" + orderCounter;          // e.g. O1
    }
}
```

**python**

```python
from enum import Enum

# Lifecycle status of a single reservation.
class ReservationStatus(Enum):
    ACTIVE = "ACTIVE"        # holding stock, not yet confirmed or expired
    CONFIRMED = "CONFIRMED"  # became part of a real order
    EXPIRED = "EXPIRED"      # released back to available stock without being confirmed

# A catalog item with a price and a sellable quantity.
class Product:
    def __init__(self, product_id, name, price, available_stock):
        self.product_id = product_id      # unique id
        self.name = name                    # display name
        self.price = price                    # price per unit
        self.available_stock = available_stock # units currently sellable, not held by any active reservation

    def decrease_stock(self, amount):
        self.available_stock -= amount  # hold stock, called on reservation

    def increase_stock(self, amount):
        self.available_stock += amount  # release stock, called on expiry

# A time-bounded hold against a product's stock for a specific quantity.
class Reservation:
    def __init__(self, reservation_id, product_id, quantity, expires_at):
        self.reservation_id = reservation_id  # unique id, e.g. R1
        self.product_id = product_id            # which product this holds stock for
        self.quantity = quantity                  # how many units are held
        self.expires_at = expires_at                # the virtual time this hold expires
        self.status = ReservationStatus.ACTIVE        # starts active

# The finalized result of confirming one or more reservations at checkout.
class Order:
    def __init__(self, order_id, user_id, total_amount):
        self.order_id = order_id      # unique id, e.g. O1
        self.user_id = user_id          # who placed it
        self.total_amount = total_amount  # final price after discount
        self.status = "CONFIRMED"           # starts confirmed

# Creates sequential, correctly-prefixed ids for reservations and orders.
class ShoppingIdFactory:
    def __init__(self):
        self.reservation_counter = 0  # running id counter for reservations
        self.order_counter = 0          # running id counter for orders

    def next_reservation_id(self):
        self.reservation_counter += 1  # bump id counter
        return f"R{self.reservation_counter}"  # e.g. R1

    def next_order_id(self):
        self.order_counter += 1  # bump id counter
        return f"O{self.order_counter}"  # e.g. O1

def main():
    factory = ShoppingIdFactory()
    product = Product("P1", "Wireless Mouse", 25.0, 2)
    reservation = Reservation(factory.next_reservation_id(), product.product_id, 1, 10)
    product.decrease_stock(reservation.quantity)
    print(f"Reservation {reservation.reservation_id} holds {reservation.quantity} of {reservation.product_id} until {reservation.expires_at}, status {reservation.status.value}")
    print(f"Stock left for {product.product_id}: {product.available_stock}")
    reservation.status = ReservationStatus.CONFIRMED
    discount = 0.10
    order = Order(factory.next_order_id(), "Alice", product.price * reservation.quantity * (1.0 - discount))
    print(f"Order {order.order_id} total {order.total_amount}, reservation status {reservation.status.value}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// Lifecycle status of a single reservation.
enum class ReservationStatus { ACTIVE, CONFIRMED, EXPIRED };

// A catalog item with a price and a sellable quantity.
class Product {
public:
    string productId;   // unique id
    string name;          // display name
    double price;           // price per unit
    int availableStock;       // units currently sellable, not held by any active reservation

    Product() {}
    Product(string id, string n, double p, int stock) : productId(id), name(n), price(p), availableStock(stock) {}
    // constructor stores id, name, price, and starting stock

    void decreaseStock(int amount) { availableStock -= amount; } // hold stock, called on reservation
    void increaseStock(int amount) { availableStock += amount; }  // release stock, called on expiry
};

// A time-bounded hold against a product's stock for a specific quantity.
class Reservation {
public:
    string reservationId;   // unique id, e.g. R1
    string productId;         // which product this holds stock for
    int quantity;               // how many units are held
    int expiresAt;                // the virtual time this hold expires
    ReservationStatus status;       // current lifecycle state

    Reservation() {}
    Reservation(string id, string pId, int qty, int expiry)
        : reservationId(id), productId(pId), quantity(qty), expiresAt(expiry), status(ReservationStatus::ACTIVE) {}
    // constructor stores id, product, quantity, and expiry; starts as ACTIVE
};

// The finalized result of confirming one or more reservations at checkout.
class Order {
public:
    string orderId;    // unique id, e.g. O1
    string userId;       // who placed it
    double totalAmount;    // final price after discount
    string status;           // CONFIRMED

    Order() : totalAmount(0.0) {}
    Order(string id, string user, double total) : orderId(id), userId(user), totalAmount(total), status("CONFIRMED") {}
    // constructor stores id, buyer, and final total; starts as CONFIRMED
};

// Creates sequential, correctly-prefixed ids for reservations and orders.
class ShoppingIdFactory {
    int reservationCounter = 0; // running id counter for reservations
    int orderCounter = 0;         // running id counter for orders

public:
    string nextReservationId() {
        reservationCounter++;                        // bump id counter
        return "R" + to_string(reservationCounter);    // e.g. R1
    }

    string nextOrderId() {
        orderCounter++;                        // bump id counter
        return "O" + to_string(orderCounter);    // e.g. O1
    }
};

string statusName(ReservationStatus status) {
    if (status == ReservationStatus::ACTIVE) return "ACTIVE";
    if (status == ReservationStatus::CONFIRMED) return "CONFIRMED";
    return "EXPIRED";
}

int main() {
    ShoppingIdFactory factory;
    Product product("P1", "Wireless Mouse", 25.0, 2);
    Reservation reservation(factory.nextReservationId(), product.productId, 1, 10);
    product.decreaseStock(reservation.quantity);
    cout << "Reservation " << reservation.reservationId << " holds " << reservation.quantity << " of " << reservation.productId << " until " << reservation.expiresAt << ", status " << statusName(reservation.status) << endl;
    cout << "Stock left for " << product.productId << ": " << product.availableStock << endl;
    reservation.status = ReservationStatus::CONFIRMED;
    double discount = 0.10;
    Order order(factory.nextOrderId(), "Alice", product.price * reservation.quantity * (1.0 - discount));
    cout << "Order " << order.orderId << " total " << order.totalAmount << ", reservation status " << statusName(reservation.status) << endl;
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type ReservationStatus int

const (
	Active ReservationStatus = iota
	Confirmed
	Expired
)

func (s ReservationStatus) String() string {
	switch s {
	case Active:
		return "ACTIVE"
	case Confirmed:
		return "CONFIRMED"
	}
	return "EXPIRED"
}

type Product struct {
	productID      string
	name           string
	price          float64
	availableStock int
}

func NewProduct(productID, name string, price float64, availableStock int) *Product {
	return &Product{productID: productID, name: name, price: price, availableStock: availableStock}
}

func (p *Product) ProductID() string        { return p.productID }
func (p *Product) Price() float64           { return p.price }
func (p *Product) AvailableStock() int      { return p.availableStock }
func (p *Product) DecreaseStock(amount int) { p.availableStock -= amount }
func (p *Product) IncreaseStock(amount int) { p.availableStock += amount }

type Reservation struct {
	reservationID string
	productID     string
	quantity      int
	expiresAt     int
	status        ReservationStatus
}

func NewReservation(reservationID, productID string, quantity, expiresAt int) *Reservation {
	return &Reservation{reservationID: reservationID, productID: productID, quantity: quantity, expiresAt: expiresAt, status: Active}
}

func (r *Reservation) ReservationID() string              { return r.reservationID }
func (r *Reservation) ProductID() string                  { return r.productID }
func (r *Reservation) Quantity() int                      { return r.quantity }
func (r *Reservation) ExpiresAt() int                     { return r.expiresAt }
func (r *Reservation) Status() ReservationStatus          { return r.status }
func (r *Reservation) SetStatus(status ReservationStatus) { r.status = status }

type Order struct {
	orderID     string
	userID      string
	totalAmount float64
	status      string
}

func NewOrder(orderID, userID string, totalAmount float64) *Order {
	return &Order{orderID: orderID, userID: userID, totalAmount: totalAmount, status: "CONFIRMED"}
}

func (o *Order) OrderID() string      { return o.orderID }
func (o *Order) TotalAmount() float64 { return o.totalAmount }

type ShoppingIdFactory struct {
	reservationCounter int
	orderCounter       int
}

func (f *ShoppingIdFactory) NextReservationID() string {
	f.reservationCounter++
	return "R" + strconv.Itoa(f.reservationCounter)
}

func (f *ShoppingIdFactory) NextOrderID() string {
	f.orderCounter++
	return "O" + strconv.Itoa(f.orderCounter)
}

func main() {
	factory := &ShoppingIdFactory{}
	product := NewProduct("P1", "Wireless Mouse", 25.0, 2)
	reservation := NewReservation(factory.NextReservationID(), product.ProductID(), 1, 10)
	product.DecreaseStock(reservation.Quantity())
	fmt.Printf("Reservation %s holds %d of %s until %d, status %s\n", reservation.ReservationID(), reservation.Quantity(), reservation.ProductID(), reservation.ExpiresAt(), reservation.Status())
	fmt.Printf("Stock left for %s: %d\n", product.ProductID(), product.AvailableStock())
	reservation.SetStatus(Confirmed)
	discount := 0.10
	order := NewOrder(factory.NextOrderID(), "Alice", product.Price()*float64(reservation.Quantity())*(1.0-discount))
	fmt.Printf("Order %s total %s, reservation status %s\n", order.OrderID(), strconv.FormatFloat(order.TotalAmount(), 'f', -1, 64), reservation.Status())
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        ShoppingIdFactory factory = new ShoppingIdFactory();
        Product product = new Product("P1", "Wireless Mouse", 25.0, 2);
        Reservation reservation = new Reservation(factory.NextReservationId(), product.ProductId, 1, 10);
        product.DecreaseStock(reservation.Quantity);
        Console.WriteLine("Reservation " + reservation.ReservationId + " holds " + reservation.Quantity + " of " + reservation.ProductId + " until " + reservation.ExpiresAt + ", status " + reservation.Status);
        Console.WriteLine("Stock left for " + product.ProductId + ": " + product.AvailableStock);
        reservation.Status = ReservationStatus.CONFIRMED;
        double discount = 0.10;
        Order order = new Order(factory.NextOrderId(), "Alice", product.Price * reservation.Quantity * (1.0 - discount));
        Console.WriteLine("Order " + order.OrderId + " total " + order.TotalAmount + ", reservation status " + reservation.Status);
    }
}

enum ReservationStatus
{
    ACTIVE,
    CONFIRMED,
    EXPIRED
}

class Product
{
    private readonly string productId;
    private readonly string name;
    private readonly double price;
    private int availableStock;

    public Product(string productId, string name, double price, int availableStock)
    {
        this.productId = productId;
        this.name = name;
        this.price = price;
        this.availableStock = availableStock;
    }

    public string ProductId { get { return productId; } }
    public string Name { get { return name; } }
    public double Price { get { return price; } }
    public int AvailableStock { get { return availableStock; } }
    public void DecreaseStock(int amount) { availableStock -= amount; }
    public void IncreaseStock(int amount) { availableStock += amount; }
}

class Reservation
{
    public Reservation(string reservationId, string productId, int quantity, int expiresAt)
    {
        ReservationId = reservationId;
        ProductId = productId;
        Quantity = quantity;
        ExpiresAt = expiresAt;
        Status = ReservationStatus.ACTIVE;
    }

    public string ReservationId { get; private set; }
    public string ProductId { get; private set; }
    public int Quantity { get; private set; }
    public int ExpiresAt { get; private set; }
    public ReservationStatus Status { get; set; }
}

class Order
{
    public Order(string orderId, string userId, double totalAmount)
    {
        OrderId = orderId;
        UserId = userId;
        TotalAmount = totalAmount;
        Status = "CONFIRMED";
    }

    public string OrderId { get; private set; }
    public string UserId { get; private set; }
    public double TotalAmount { get; private set; }
    public string Status { get; private set; }
}

class ShoppingIdFactory
{
    private int reservationCounter = 0;
    private int orderCounter = 0;

    public string NextReservationId()
    {
        reservationCounter++;
        return "R" + reservationCounter;
    }

    public string NextOrderId()
    {
        orderCounter++;
        return "O" + orderCounter;
    }
}
```

DiscountStrategy, PercentageDiscountStrategy, ShoppingObserver and ConsoleShoppingObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        DiscountStrategy strategy = new PercentageDiscountStrategy();
        System.out.println("SAVE10 gives " + Math.round(strategy.discountPercent("SAVE10") * 100) + " percent off");
        System.out.println("BOGUS gives " + Math.round(strategy.discountPercent("BOGUS") * 100) + " percent off");
        System.out.println("No coupon gives " + Math.round(strategy.discountPercent(null) * 100) + " percent off");
        ShoppingObserver observer = new ConsoleShoppingObserver();
        Reservation reservation = new Reservation("R1", "P1", 1, 10);
        observer.onReservationCreated(reservation);
        observer.onReservationRejected("P1", "Out of stock");
        observer.onOrderConfirmed(new Order("O1", "Alice", 22.5));
        observer.onReservationExpired(reservation);
    }
}

// Strategy interface: how a coupon code translates into a discount.
interface DiscountStrategy {
    double discountPercent(String couponCode); // fraction to discount, e.g. 0.10 for 10 percent
}

// A simple flat lookup from coupon code to discount percentage.
class PercentageDiscountStrategy implements DiscountStrategy {
    @Override
    public double discountPercent(String couponCode) {
        if (couponCode == null) return 0.0;               // no coupon supplied, no discount
        if (couponCode.equals("SAVE10")) return 0.10;        // 10 percent off
        return 0.0;                                            // unrecognized code, no discount
    }
}

// Observer interface: reacts to shopping lifecycle events.
interface ShoppingObserver {
    void onReservationCreated(Reservation reservation);           // stock held successfully
    void onReservationRejected(String productId, String reason);    // reservation could not be created
    void onOrderConfirmed(Order order);                              // checkout succeeded
    void onReservationExpired(Reservation reservation);               // a hold was released without being confirmed
}

// Simple observer that prints events to the console.
class ConsoleShoppingObserver implements ShoppingObserver {
    @Override
    public void onReservationCreated(Reservation reservation) {
        System.out.println("Reservation " + reservation.getReservationId() + " created for " + reservation.getProductId() + ", qty " + reservation.getQuantity());
    }

    @Override
    public void onReservationRejected(String productId, String reason) {
        System.out.println("Reservation rejected for " + productId + ": " + reason);
    }

    @Override
    public void onOrderConfirmed(Order order) {
        System.out.println("Order " + order.getOrderId() + " confirmed, total " + order.getTotalAmount());
    }

    @Override
    public void onReservationExpired(Reservation reservation) {
        System.out.println("Reservation " + reservation.getReservationId() + " expired and released");
    }
}

enum ReservationStatus { ACTIVE, CONFIRMED, EXPIRED }

class Reservation {
    private final String reservationId;
    private final String productId;
    private final int quantity;
    private final int expiresAt;
    private ReservationStatus status;

    public Reservation(String reservationId, String productId, int quantity, int expiresAt) {
        this.reservationId = reservationId;
        this.productId = productId;
        this.quantity = quantity;
        this.expiresAt = expiresAt;
        this.status = ReservationStatus.ACTIVE;
    }

    public String getReservationId() { return reservationId; }
    public String getProductId() { return productId; }
    public int getQuantity() { return quantity; }
    public int getExpiresAt() { return expiresAt; }
    public ReservationStatus getStatus() { return status; }
    public void setStatus(ReservationStatus status) { this.status = status; }
}

class Order {
    private final String orderId;
    private final String userId;
    private final double totalAmount;
    private String status;

    public Order(String orderId, String userId, double totalAmount) {
        this.orderId = orderId;
        this.userId = userId;
        this.totalAmount = totalAmount;
        this.status = "CONFIRMED";
    }

    public String getOrderId() { return orderId; }
    public double getTotalAmount() { return totalAmount; }
}
```

**python**

```python
# Strategy interface: how a coupon code translates into a discount.
class DiscountStrategy:
    def discount_percent(self, coupon_code):
        raise NotImplementedError  # fraction to discount, e.g. 0.10 for 10 percent

# A simple flat lookup from coupon code to discount percentage.
class PercentageDiscountStrategy(DiscountStrategy):
    def discount_percent(self, coupon_code):
        if coupon_code is None:
            return 0.0  # no coupon supplied, no discount
        if coupon_code == "SAVE10":
            return 0.10  # 10 percent off
        return 0.0  # unrecognized code, no discount

# Observer interface: reacts to shopping lifecycle events.
class ShoppingObserver:
    def on_reservation_created(self, reservation): raise NotImplementedError
    def on_reservation_rejected(self, product_id, reason): raise NotImplementedError
    def on_order_confirmed(self, order): raise NotImplementedError
    def on_reservation_expired(self, reservation): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleShoppingObserver(ShoppingObserver):
    def on_reservation_created(self, reservation):
        print(f"Reservation {reservation.reservation_id} created for {reservation.product_id}, qty {reservation.quantity}")

    def on_reservation_rejected(self, product_id, reason):
        print(f"Reservation rejected for {product_id}: {reason}")

    def on_order_confirmed(self, order):
        print(f"Order {order.order_id} confirmed, total {order.total_amount}")

    def on_reservation_expired(self, reservation):
        print(f"Reservation {reservation.reservation_id} expired and released")

class ReservationStatus:
    ACTIVE = "ACTIVE"
    CONFIRMED = "CONFIRMED"
    EXPIRED = "EXPIRED"

class Reservation:
    def __init__(self, reservation_id, product_id, quantity, expires_at):
        self.reservation_id = reservation_id
        self.product_id = product_id
        self.quantity = quantity
        self.expires_at = expires_at
        self.status = ReservationStatus.ACTIVE

class Order:
    def __init__(self, order_id, user_id, total_amount):
        self.order_id = order_id
        self.user_id = user_id
        self.total_amount = total_amount
        self.status = "CONFIRMED"

def main():
    strategy = PercentageDiscountStrategy()
    print(f"SAVE10 gives {round(strategy.discount_percent('SAVE10') * 100)} percent off")
    print(f"BOGUS gives {round(strategy.discount_percent('BOGUS') * 100)} percent off")
    print(f"No coupon gives {round(strategy.discount_percent(None) * 100)} percent off")
    observer = ConsoleShoppingObserver()
    reservation = Reservation("R1", "P1", 1, 10)
    observer.on_reservation_created(reservation)
    observer.on_reservation_rejected("P1", "Out of stock")
    observer.on_order_confirmed(Order("O1", "Alice", 22.5))
    observer.on_reservation_expired(reservation)

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <string>
#include <iostream>
#include <cmath>
using namespace std;

enum class ReservationStatus { ACTIVE, CONFIRMED, EXPIRED };

class Reservation {
public:
    string reservationId;
    string productId;
    int quantity;
    int expiresAt;
    ReservationStatus status;

    Reservation() {}
    Reservation(string id, string pId, int qty, int expiry)
        : reservationId(id), productId(pId), quantity(qty), expiresAt(expiry), status(ReservationStatus::ACTIVE) {}
};

class Order {
public:
    string orderId;
    string userId;
    double totalAmount;
    string status;

    Order() : totalAmount(0.0) {}
    Order(string id, string user, double total) : orderId(id), userId(user), totalAmount(total), status("CONFIRMED") {}
};

// Strategy interface: how a coupon code translates into a discount.
class DiscountStrategy {
public:
    virtual double discountPercent(string couponCode) = 0; // fraction to discount, e.g. 0.10 for 10 percent
    virtual ~DiscountStrategy() {}
};

// A simple flat lookup from coupon code to discount percentage.
class PercentageDiscountStrategy : public DiscountStrategy {
public:
    double discountPercent(string couponCode) override {
        if (couponCode.empty()) return 0.0;             // no coupon supplied, no discount
        if (couponCode == "SAVE10") return 0.10;           // 10 percent off
        return 0.0;                                          // unrecognized code, no discount
    }
};

// Observer interface: reacts to shopping lifecycle events.
class ShoppingObserver {
public:
    virtual void onReservationCreated(const Reservation& reservation) = 0;
    virtual void onReservationRejected(const string& productId, const string& reason) = 0;
    virtual void onOrderConfirmed(const Order& order) = 0;
    virtual void onReservationExpired(const Reservation& reservation) = 0;
    virtual ~ShoppingObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleShoppingObserver : public ShoppingObserver {
public:
    void onReservationCreated(const Reservation& reservation) override {
        cout << "Reservation " << reservation.reservationId << " created for " << reservation.productId << ", qty " << reservation.quantity << endl;
    }
    void onReservationRejected(const string& productId, const string& reason) override {
        cout << "Reservation rejected for " << productId << ": " << reason << endl;
    }
    void onOrderConfirmed(const Order& order) override {
        cout << "Order " << order.orderId << " confirmed, total " << order.totalAmount << endl;
    }
    void onReservationExpired(const Reservation& reservation) override {
        cout << "Reservation " << reservation.reservationId << " expired and released" << endl;
    }
};

int main() {
    PercentageDiscountStrategy percentage;
    DiscountStrategy& strategy = percentage;
    cout << "SAVE10 gives " << lround(strategy.discountPercent("SAVE10") * 100) << " percent off" << endl;
    cout << "BOGUS gives " << lround(strategy.discountPercent("BOGUS") * 100) << " percent off" << endl;
    cout << "No coupon gives " << lround(strategy.discountPercent("") * 100) << " percent off" << endl;
    ConsoleShoppingObserver console;
    ShoppingObserver& observer = console;
    Reservation reservation("R1", "P1", 1, 10);
    observer.onReservationCreated(reservation);
    observer.onReservationRejected("P1", "Out of stock");
    observer.onOrderConfirmed(Order("O1", "Alice", 22.5));
    observer.onReservationExpired(reservation);
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

type DiscountStrategy interface {
	DiscountPercent(couponCode string) float64
}

type PercentageDiscountStrategy struct{}

func (PercentageDiscountStrategy) DiscountPercent(couponCode string) float64 {
	if couponCode == "" {
		return 0.0
	}
	if couponCode == "SAVE10" {
		return 0.10
	}
	return 0.0
}

type ShoppingObserver interface {
	OnReservationCreated(reservation *Reservation)
	OnReservationRejected(productID, reason string)
	OnOrderConfirmed(order *Order)
	OnReservationExpired(reservation *Reservation)
}

type ConsoleShoppingObserver struct{}

func (ConsoleShoppingObserver) OnReservationCreated(reservation *Reservation) {
	fmt.Printf("Reservation %s created for %s, qty %d\n", reservation.ReservationID(), reservation.ProductID(), reservation.Quantity())
}

func (ConsoleShoppingObserver) OnReservationRejected(productID, reason string) {
	fmt.Printf("Reservation rejected for %s: %s\n", productID, reason)
}

func (ConsoleShoppingObserver) OnOrderConfirmed(order *Order) {
	fmt.Printf("Order %s confirmed, total %s\n", order.OrderID(), strconv.FormatFloat(order.TotalAmount(), 'f', -1, 64))
}

func (ConsoleShoppingObserver) OnReservationExpired(reservation *Reservation) {
	fmt.Printf("Reservation %s expired and released\n", reservation.ReservationID())
}

type ReservationStatus int

const (
	Active ReservationStatus = iota
	Confirmed
	Expired
)

func (s ReservationStatus) String() string {
	switch s {
	case Active:
		return "ACTIVE"
	case Confirmed:
		return "CONFIRMED"
	}
	return "EXPIRED"
}

type Reservation struct {
	reservationID string
	productID     string
	quantity      int
	expiresAt     int
	status        ReservationStatus
}

func NewReservation(reservationID, productID string, quantity, expiresAt int) *Reservation {
	return &Reservation{reservationID: reservationID, productID: productID, quantity: quantity, expiresAt: expiresAt, status: Active}
}

func (r *Reservation) ReservationID() string              { return r.reservationID }
func (r *Reservation) ProductID() string                  { return r.productID }
func (r *Reservation) Quantity() int                      { return r.quantity }
func (r *Reservation) ExpiresAt() int                     { return r.expiresAt }
func (r *Reservation) Status() ReservationStatus          { return r.status }
func (r *Reservation) SetStatus(status ReservationStatus) { r.status = status }

type Order struct {
	orderID     string
	userID      string
	totalAmount float64
	status      string
}

func NewOrder(orderID, userID string, totalAmount float64) *Order {
	return &Order{orderID: orderID, userID: userID, totalAmount: totalAmount, status: "CONFIRMED"}
}

func (o *Order) OrderID() string      { return o.orderID }
func (o *Order) TotalAmount() float64 { return o.totalAmount }

func main() {
	var strategy DiscountStrategy = PercentageDiscountStrategy{}
	fmt.Printf("SAVE10 gives %d percent off\n", int(math.Round(strategy.DiscountPercent("SAVE10")*100)))
	fmt.Printf("BOGUS gives %d percent off\n", int(math.Round(strategy.DiscountPercent("BOGUS")*100)))
	fmt.Printf("No coupon gives %d percent off\n", int(math.Round(strategy.DiscountPercent("")*100)))
	var observer ShoppingObserver = ConsoleShoppingObserver{}
	reservation := NewReservation("R1", "P1", 1, 10)
	observer.OnReservationCreated(reservation)
	observer.OnReservationRejected("P1", "Out of stock")
	observer.OnOrderConfirmed(NewOrder("O1", "Alice", 22.5))
	observer.OnReservationExpired(reservation)
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        DiscountStrategy strategy = new PercentageDiscountStrategy();
        Console.WriteLine("SAVE10 gives " + (int)Math.Round(strategy.DiscountPercent("SAVE10") * 100) + " percent off");
        Console.WriteLine("BOGUS gives " + (int)Math.Round(strategy.DiscountPercent("BOGUS") * 100) + " percent off");
        Console.WriteLine("No coupon gives " + (int)Math.Round(strategy.DiscountPercent(null) * 100) + " percent off");
        ShoppingObserver observer = new ConsoleShoppingObserver();
        Reservation reservation = new Reservation("R1", "P1", 1, 10);
        observer.OnReservationCreated(reservation);
        observer.OnReservationRejected("P1", "Out of stock");
        observer.OnOrderConfirmed(new Order("O1", "Alice", 22.5));
        observer.OnReservationExpired(reservation);
    }
}

interface DiscountStrategy
{
    double DiscountPercent(string couponCode);
}

class PercentageDiscountStrategy : DiscountStrategy
{
    public double DiscountPercent(string couponCode)
    {
        if (couponCode == null) return 0.0;
        if (couponCode == "SAVE10") return 0.10;
        return 0.0;
    }
}

interface ShoppingObserver
{
    void OnReservationCreated(Reservation reservation);
    void OnReservationRejected(string productId, string reason);
    void OnOrderConfirmed(Order order);
    void OnReservationExpired(Reservation reservation);
}

class ConsoleShoppingObserver : ShoppingObserver
{
    public void OnReservationCreated(Reservation reservation)
    {
        Console.WriteLine("Reservation " + reservation.ReservationId + " created for " + reservation.ProductId + ", qty " + reservation.Quantity);
    }

    public void OnReservationRejected(string productId, string reason)
    {
        Console.WriteLine("Reservation rejected for " + productId + ": " + reason);
    }

    public void OnOrderConfirmed(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " confirmed, total " + order.TotalAmount);
    }

    public void OnReservationExpired(Reservation reservation)
    {
        Console.WriteLine("Reservation " + reservation.ReservationId + " expired and released");
    }
}

enum ReservationStatus
{
    ACTIVE,
    CONFIRMED,
    EXPIRED
}

class Reservation
{
    public Reservation(string reservationId, string productId, int quantity, int expiresAt)
    {
        ReservationId = reservationId;
        ProductId = productId;
        Quantity = quantity;
        ExpiresAt = expiresAt;
        Status = ReservationStatus.ACTIVE;
    }

    public string ReservationId { get; private set; }
    public string ProductId { get; private set; }
    public int Quantity { get; private set; }
    public int ExpiresAt { get; private set; }
    public ReservationStatus Status { get; set; }
}

class Order
{
    public Order(string orderId, string userId, double totalAmount)
    {
        OrderId = orderId;
        UserId = userId;
        TotalAmount = totalAmount;
        Status = "CONFIRMED";
    }

    public string OrderId { get; private set; }
    public string UserId { get; private set; }
    public double TotalAmount { get; private set; }
    public string Status { get; private set; }
}
```

ShoppingService, including reservation creation, checkout confirmation, and the background expiry sweep:

**java**

```java
public class Main {
    public static void main(String[] args) {
        ShoppingService service = new ShoppingService(new PercentageDiscountStrategy());
        service.addObserver(new ConsoleShoppingObserver());
        ShoppingIdFactory factory = new ShoppingIdFactory();
        service.addProduct(new Product("P1", "Wireless Mouse", 25.0, 1));

        service.reserveItem("P1", 1, 0, factory);
        try {
            service.reserveItem("P1", 1, 1, factory);
        } catch (OutOfStockException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.expireReservations(10);

        Reservation r2 = service.reserveItem("P1", 1, 11, factory);
        service.checkout("Alice", java.util.Arrays.asList(r2.getReservationId()), "SAVE10", 15, factory);

        try {
            service.checkout("Bob", java.util.Arrays.asList("R9"), null, 16, factory);
        } catch (InvalidReservationException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

// Custom exceptions for the realistic failure modes.
class OutOfStockException extends RuntimeException {
    public OutOfStockException(String msg) { super(msg); }
}
class ReservationExpiredException extends RuntimeException {
    public ReservationExpiredException(String msg) { super(msg); }
}
class InvalidReservationException extends RuntimeException {
    public InvalidReservationException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class ShoppingService {
    private final java.util.Map<String, Product> products = new java.util.HashMap<>();           // productId -> Product
    private final java.util.Map<String, Reservation> reservations = new java.util.HashMap<>();     // reservationId -> Reservation
    private final DiscountStrategy discountStrategy; // pluggable discount policy
    private final java.util.List<ShoppingObserver> observers = new java.util.ArrayList<>(); // listeners
    private static final int RESERVATION_WINDOW = 10; // how long a hold lasts, in virtual time units

    public ShoppingService(DiscountStrategy discountStrategy) {
        this.discountStrategy = discountStrategy; // store chosen policy
    }

    public void addProduct(Product product) { products.put(product.getProductId(), product); } // register a product
    public void addObserver(ShoppingObserver observer) { observers.add(observer); }               // register a listener

    // Reserves a quantity of a product if enough stock is available, holding it for a limited window.
    public synchronized Reservation reserveItem(String productId, int quantity, int currentTime, ShoppingIdFactory factory) {
        Product product = products.get(productId);                       // look up product
        if (product.getAvailableStock() < quantity) {                       // not enough stock
            for (ShoppingObserver obs : observers) obs.onReservationRejected(productId, "Out of stock"); // notify
            throw new OutOfStockException("Not enough stock for " + productId);
        }
        product.decreaseStock(quantity);                                     // hold the stock immediately
        String reservationId = factory.nextReservationId();                    // build id
        Reservation reservation = new Reservation(reservationId, productId, quantity, currentTime + RESERVATION_WINDOW); // build reservation
        reservations.put(reservationId, reservation);                           // store it
        for (ShoppingObserver obs : observers) obs.onReservationCreated(reservation); // notify
        return reservation; // hand back to caller
    }

    // Confirms a set of reservations into a finalized order, applying a discount, if none have expired.
    public synchronized Order checkout(String userId, java.util.List<String> reservationIds, String couponCode, int currentTime, ShoppingIdFactory factory) {
        double subtotal = 0.0;                                              // running subtotal across all confirmed reservations
        for (String reservationId : reservationIds) {                         // validate every reservation first
            Reservation reservation = reservations.get(reservationId);          // look up reservation
            if (reservation == null) throw new InvalidReservationException("Unknown reservation: " + reservationId);
            if (currentTime >= reservation.getExpiresAt()) {                      // this reservation has expired
                Product product = products.get(reservation.getProductId());          // its product
                product.increaseStock(reservation.getQuantity());                       // release the held stock
                reservation.setStatus(ReservationStatus.EXPIRED);                          // mark expired
                for (ShoppingObserver obs : observers) obs.onReservationExpired(reservation); // notify
                throw new ReservationExpiredException("Reservation " + reservationId + " has expired");
            }
            Product product = products.get(reservation.getProductId());          // look up its product for pricing
            subtotal += product.getPrice() * reservation.getQuantity();            // add this line's cost
        }
        double discount = discountStrategy.discountPercent(couponCode);       // discount fraction from the coupon
        double total = subtotal * (1.0-discount);                              // final total after discount
        for (String reservationId : reservationIds) {                            // now confirm every reservation
            reservations.get(reservationId).setStatus(ReservationStatus.CONFIRMED); // mark confirmed
        }
        String orderId = factory.nextOrderId();                                  // build order id
        Order order = new Order(orderId, userId, total);                           // build order
        for (ShoppingObserver obs : observers) obs.onOrderConfirmed(order);          // notify
        return order; // hand back to caller
    }

    // Releases any active reservation whose expiry has passed, without anyone attempting checkout.
    public synchronized void expireReservations(int currentTime) {
        for (Reservation reservation : reservations.values()) {                 // scan every reservation
            if (reservation.getStatus() == ReservationStatus.ACTIVE && currentTime >= reservation.getExpiresAt()) {
                Product product = products.get(reservation.getProductId());        // its product
                product.increaseStock(reservation.getQuantity());                     // release the held stock
                reservation.setStatus(ReservationStatus.EXPIRED);                        // mark expired
                for (ShoppingObserver obs : observers) obs.onReservationExpired(reservation); // notify
            }
        }
    }
}

enum ReservationStatus { ACTIVE, CONFIRMED, EXPIRED }

class Product {
    private final String productId;
    private final String name;
    private final double price;
    private int availableStock;

    public Product(String productId, String name, double price, int availableStock) {
        this.productId = productId;
        this.name = name;
        this.price = price;
        this.availableStock = availableStock;
    }

    public String getProductId() { return productId; }
    public double getPrice() { return price; }
    public int getAvailableStock() { return availableStock; }
    public void decreaseStock(int amount) { availableStock -= amount; }
    public void increaseStock(int amount) { availableStock += amount; }
}

class Reservation {
    private final String reservationId;
    private final String productId;
    private final int quantity;
    private final int expiresAt;
    private ReservationStatus status;

    public Reservation(String reservationId, String productId, int quantity, int expiresAt) {
        this.reservationId = reservationId;
        this.productId = productId;
        this.quantity = quantity;
        this.expiresAt = expiresAt;
        this.status = ReservationStatus.ACTIVE;
    }

    public String getReservationId() { return reservationId; }
    public String getProductId() { return productId; }
    public int getQuantity() { return quantity; }
    public int getExpiresAt() { return expiresAt; }
    public ReservationStatus getStatus() { return status; }
    public void setStatus(ReservationStatus status) { this.status = status; }
}

class Order {
    private final String orderId;
    private final String userId;
    private final double totalAmount;
    private String status;

    public Order(String orderId, String userId, double totalAmount) {
        this.orderId = orderId;
        this.userId = userId;
        this.totalAmount = totalAmount;
        this.status = "CONFIRMED";
    }

    public String getOrderId() { return orderId; }
    public double getTotalAmount() { return totalAmount; }
}

class ShoppingIdFactory {
    private int reservationCounter = 0;
    private int orderCounter = 0;

    public String nextReservationId() {
        reservationCounter++;
        return "R" + reservationCounter;
    }

    public String nextOrderId() {
        orderCounter++;
        return "O" + orderCounter;
    }
}

interface DiscountStrategy {
    double discountPercent(String couponCode);
}

class PercentageDiscountStrategy implements DiscountStrategy {
    @Override
    public double discountPercent(String couponCode) {
        if (couponCode == null) return 0.0;
        if (couponCode.equals("SAVE10")) return 0.10;
        return 0.0;
    }
}

interface ShoppingObserver {
    void onReservationCreated(Reservation reservation);
    void onReservationRejected(String productId, String reason);
    void onOrderConfirmed(Order order);
    void onReservationExpired(Reservation reservation);
}

class ConsoleShoppingObserver implements ShoppingObserver {
    @Override
    public void onReservationCreated(Reservation reservation) {
        System.out.println("Reservation " + reservation.getReservationId() + " created for " + reservation.getProductId() + ", qty " + reservation.getQuantity());
    }

    @Override
    public void onReservationRejected(String productId, String reason) {
        System.out.println("Reservation rejected for " + productId + ": " + reason);
    }

    @Override
    public void onOrderConfirmed(Order order) {
        System.out.println("Order " + order.getOrderId() + " confirmed, total " + order.getTotalAmount());
    }

    @Override
    public void onReservationExpired(Reservation reservation) {
        System.out.println("Reservation " + reservation.getReservationId() + " expired and released");
    }
}
```

**python**

```python
# Custom exceptions for the realistic failure modes.
class OutOfStockException(Exception): pass
class ReservationExpiredException(Exception): pass
class InvalidReservationException(Exception): pass

# The core orchestrator tying every piece together.
class ShoppingService:
    RESERVATION_WINDOW = 10  # how long a hold lasts, in virtual time units

    def __init__(self, discount_strategy):
        self.products = {}          # productId -> Product
        self.reservations = {}      # reservationId -> Reservation
        self.discount_strategy = discount_strategy  # pluggable discount policy
        self.observers = []           # listeners

    def add_product(self, product):
        self.products[product.product_id] = product  # register a product

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def reserve_item(self, product_id, quantity, current_time, factory):
        product = self.products[product_id]  # look up product
        if product.available_stock < quantity:  # not enough stock
            for obs in self.observers:
                obs.on_reservation_rejected(product_id, "Out of stock")  # notify
            raise OutOfStockException(f"Not enough stock for {product_id}")
        product.decrease_stock(quantity)  # hold the stock immediately
        reservation_id = factory.next_reservation_id()  # build id
        reservation = Reservation(reservation_id, product_id, quantity, current_time + self.RESERVATION_WINDOW)  # build reservation
        self.reservations[reservation_id] = reservation  # store it
        for obs in self.observers:
            obs.on_reservation_created(reservation)  # notify
        return reservation  # hand back to caller

    def checkout(self, user_id, reservation_ids, coupon_code, current_time, factory):
        subtotal = 0.0  # running subtotal across all confirmed reservations
        for reservation_id in reservation_ids:  # validate every reservation first
            reservation = self.reservations.get(reservation_id)  # look up reservation
            if reservation is None:
                raise InvalidReservationException(f"Unknown reservation: {reservation_id}")
            if current_time >= reservation.expires_at:  # this reservation has expired
                product = self.products[reservation.product_id]  # its product
                product.increase_stock(reservation.quantity)  # release the held stock
                reservation.status = ReservationStatus.EXPIRED  # mark expired
                for obs in self.observers:
                    obs.on_reservation_expired(reservation)  # notify
                raise ReservationExpiredException(f"Reservation {reservation_id} has expired")
            product = self.products[reservation.product_id]  # look up its product for pricing
            subtotal += product.price * reservation.quantity  # add this line's cost
        discount = self.discount_strategy.discount_percent(coupon_code)  # discount fraction from the coupon
        total = subtotal * (1.0-discount)  # final total after discount
        for reservation_id in reservation_ids:  # now confirm every reservation
            self.reservations[reservation_id].status = ReservationStatus.CONFIRMED  # mark confirmed
        order_id = factory.next_order_id()  # build order id
        order = Order(order_id, user_id, total)  # build order
        for obs in self.observers:
            obs.on_order_confirmed(order)  # notify
        return order  # hand back to caller

    def expire_reservations(self, current_time):
        for reservation in self.reservations.values():  # scan every reservation
            if reservation.status == ReservationStatus.ACTIVE and current_time >= reservation.expires_at:
                product = self.products[reservation.product_id]  # its product
                product.increase_stock(reservation.quantity)  # release the held stock
                reservation.status = ReservationStatus.EXPIRED  # mark expired
                for obs in self.observers:
                    obs.on_reservation_expired(reservation)  # notify

class ReservationStatus:
    ACTIVE = "ACTIVE"
    CONFIRMED = "CONFIRMED"
    EXPIRED = "EXPIRED"

class Product:
    def __init__(self, product_id, name, price, available_stock):
        self.product_id = product_id
        self.name = name
        self.price = price
        self.available_stock = available_stock

    def decrease_stock(self, amount):
        self.available_stock -= amount

    def increase_stock(self, amount):
        self.available_stock += amount

class Reservation:
    def __init__(self, reservation_id, product_id, quantity, expires_at):
        self.reservation_id = reservation_id
        self.product_id = product_id
        self.quantity = quantity
        self.expires_at = expires_at
        self.status = ReservationStatus.ACTIVE

class Order:
    def __init__(self, order_id, user_id, total_amount):
        self.order_id = order_id
        self.user_id = user_id
        self.total_amount = total_amount
        self.status = "CONFIRMED"

class ShoppingIdFactory:
    def __init__(self):
        self.reservation_counter = 0
        self.order_counter = 0

    def next_reservation_id(self):
        self.reservation_counter += 1
        return f"R{self.reservation_counter}"

    def next_order_id(self):
        self.order_counter += 1
        return f"O{self.order_counter}"

class DiscountStrategy:
    def discount_percent(self, coupon_code):
        raise NotImplementedError

class PercentageDiscountStrategy(DiscountStrategy):
    def discount_percent(self, coupon_code):
        if coupon_code is None:
            return 0.0
        if coupon_code == "SAVE10":
            return 0.10
        return 0.0

class ShoppingObserver:
    def on_reservation_created(self, reservation): raise NotImplementedError
    def on_reservation_rejected(self, product_id, reason): raise NotImplementedError
    def on_order_confirmed(self, order): raise NotImplementedError
    def on_reservation_expired(self, reservation): raise NotImplementedError

class ConsoleShoppingObserver(ShoppingObserver):
    def on_reservation_created(self, reservation):
        print(f"Reservation {reservation.reservation_id} created for {reservation.product_id}, qty {reservation.quantity}")

    def on_reservation_rejected(self, product_id, reason):
        print(f"Reservation rejected for {product_id}: {reason}")

    def on_order_confirmed(self, order):
        print(f"Order {order.order_id} confirmed, total {order.total_amount}")

    def on_reservation_expired(self, reservation):
        print(f"Reservation {reservation.reservation_id} expired and released")

def main():
    service = ShoppingService(PercentageDiscountStrategy())
    service.add_observer(ConsoleShoppingObserver())
    factory = ShoppingIdFactory()
    service.add_product(Product("P1", "Wireless Mouse", 25.0, 1))

    service.reserve_item("P1", 1, 0, factory)
    try:
        service.reserve_item("P1", 1, 1, factory)
    except OutOfStockException as e:
        print(f"Caught expected: {e}")

    service.expire_reservations(10)

    r2 = service.reserve_item("P1", 1, 11, factory)
    service.checkout("Alice", [r2.reservation_id], "SAVE10", 15, factory)

    try:
        service.checkout("Bob", ["R9"], None, 16, factory)
    except InvalidReservationException as e:
        print(f"Caught expected: {e}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <stdexcept>
using namespace std;

enum class ReservationStatus { ACTIVE, CONFIRMED, EXPIRED };

class Product {
public:
    string productId;
    string name;
    double price;
    int availableStock;

    Product() {}
    Product(string id, string n, double p, int stock) : productId(id), name(n), price(p), availableStock(stock) {}

    void decreaseStock(int amount) { availableStock -= amount; }
    void increaseStock(int amount) { availableStock += amount; }
};

class Reservation {
public:
    string reservationId;
    string productId;
    int quantity;
    int expiresAt;
    ReservationStatus status;

    Reservation() {}
    Reservation(string id, string pId, int qty, int expiry)
        : reservationId(id), productId(pId), quantity(qty), expiresAt(expiry), status(ReservationStatus::ACTIVE) {}
};

class Order {
public:
    string orderId;
    string userId;
    double totalAmount;
    string status;

    Order() : totalAmount(0.0) {}
    Order(string id, string user, double total) : orderId(id), userId(user), totalAmount(total), status("CONFIRMED") {}
};

class ShoppingIdFactory {
    int reservationCounter = 0;
    int orderCounter = 0;

public:
    string nextReservationId() {
        reservationCounter++;
        return "R" + to_string(reservationCounter);
    }

    string nextOrderId() {
        orderCounter++;
        return "O" + to_string(orderCounter);
    }
};

class DiscountStrategy {
public:
    virtual double discountPercent(string couponCode) = 0;
    virtual ~DiscountStrategy() {}
};

class PercentageDiscountStrategy : public DiscountStrategy {
public:
    double discountPercent(string couponCode) override {
        if (couponCode.empty()) return 0.0;
        if (couponCode == "SAVE10") return 0.10;
        return 0.0;
    }
};

class ShoppingObserver {
public:
    virtual void onReservationCreated(const Reservation& reservation) = 0;
    virtual void onReservationRejected(const string& productId, const string& reason) = 0;
    virtual void onOrderConfirmed(const Order& order) = 0;
    virtual void onReservationExpired(const Reservation& reservation) = 0;
    virtual ~ShoppingObserver() {}
};

class ConsoleShoppingObserver : public ShoppingObserver {
public:
    void onReservationCreated(const Reservation& reservation) override {
        cout << "Reservation " << reservation.reservationId << " created for " << reservation.productId << ", qty " << reservation.quantity << endl;
    }
    void onReservationRejected(const string& productId, const string& reason) override {
        cout << "Reservation rejected for " << productId << ": " << reason << endl;
    }
    void onOrderConfirmed(const Order& order) override {
        cout << "Order " << order.orderId << " confirmed, total " << order.totalAmount << endl;
    }
    void onReservationExpired(const Reservation& reservation) override {
        cout << "Reservation " << reservation.reservationId << " expired and released" << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class OutOfStockException : public runtime_error {
public: OutOfStockException(const string& msg) : runtime_error(msg) {}
};
class ReservationExpiredException : public runtime_error {
public: ReservationExpiredException(const string& msg) : runtime_error(msg) {}
};
class InvalidReservationException : public runtime_error {
public: InvalidReservationException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class ShoppingService {
    map<string, Product> products;                    // productId -> Product
    map<string, Reservation> reservations;            // reservationId -> Reservation
    shared_ptr<DiscountStrategy> discountStrategy;   // pluggable discount policy
    vector<shared_ptr<ShoppingObserver>> observers; // listeners
    static const int RESERVATION_WINDOW = 10;          // how long a hold lasts, in virtual time units

public:
    ShoppingService(shared_ptr<DiscountStrategy> strategy) : discountStrategy(strategy) {}

    void addProduct(Product product) { products.insert({product.productId, product}); } // register a product
    void addObserver(shared_ptr<ShoppingObserver> observer) { observers.push_back(observer); } // register a listener

    Reservation reserveItem(string productId, int quantity, int currentTime, ShoppingIdFactory& factory) {
        Product& product = products.at(productId);                       // look up product
        if (product.availableStock < quantity) {                            // not enough stock
            for (auto& obs : observers) obs->onReservationRejected(productId, "Out of stock"); // notify
            throw OutOfStockException("Not enough stock for " + productId);
        }
        product.decreaseStock(quantity);                                     // hold the stock immediately
        string reservationId = factory.nextReservationId();                    // build id
        Reservation reservation(reservationId, productId, quantity, currentTime + RESERVATION_WINDOW); // build reservation
        reservations.insert({reservationId, reservation});                       // store it
        for (auto& obs : observers) obs->onReservationCreated(reservation);         // notify
        return reservation; // hand back to caller
    }

    Order checkout(string userId, vector<string> reservationIds, string couponCode, int currentTime, ShoppingIdFactory& factory) {
        double subtotal = 0.0;                                              // running subtotal across all confirmed reservations
        for (auto& reservationId : reservationIds) {                          // validate every reservation first
            auto it = reservations.find(reservationId);                         // look up reservation
            if (it == reservations.end()) throw InvalidReservationException("Unknown reservation: " + reservationId);
            Reservation& reservation = it->second;
            if (currentTime >= reservation.expiresAt) {                            // this reservation has expired
                Product& product = products.at(reservation.productId);               // its product
                product.increaseStock(reservation.quantity);                           // release the held stock
                reservation.status = ReservationStatus::EXPIRED;                         // mark expired
                for (auto& obs : observers) obs->onReservationExpired(reservation);        // notify
                throw ReservationExpiredException("Reservation " + reservationId + " has expired");
            }
            Product& product = products.at(reservation.productId);               // look up its product for pricing
            subtotal += product.price * reservation.quantity;                       // add this line's cost
        }
        double discount = discountStrategy->discountPercent(couponCode);       // discount fraction from the coupon
        double total = subtotal * (1.0-discount);                               // final total after discount
        for (auto& reservationId : reservationIds) {                              // now confirm every reservation
            reservations.at(reservationId).status = ReservationStatus::CONFIRMED;  // mark confirmed
        }
        string orderId = factory.nextOrderId();                                   // build order id
        Order order(orderId, userId, total);                                        // build order
        for (auto& obs : observers) obs->onOrderConfirmed(order);                     // notify
        return order; // hand back to caller
    }

    void expireReservations(int currentTime) {
        for (auto& entry : reservations) {                                    // scan every reservation
            Reservation& reservation = entry.second;
            if (reservation.status == ReservationStatus::ACTIVE && currentTime >= reservation.expiresAt) {
                Product& product = products.at(reservation.productId);            // its product
                product.increaseStock(reservation.quantity);                         // release the held stock
                reservation.status = ReservationStatus::EXPIRED;                       // mark expired
                for (auto& obs : observers) obs->onReservationExpired(reservation);       // notify
            }
        }
    }
};

int main() {
    ShoppingService service(make_shared<PercentageDiscountStrategy>());
    service.addObserver(make_shared<ConsoleShoppingObserver>());
    ShoppingIdFactory factory;
    service.addProduct(Product("P1", "Wireless Mouse", 25.0, 1));

    service.reserveItem("P1", 1, 0, factory);
    try {
        service.reserveItem("P1", 1, 1, factory);
    } catch (OutOfStockException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.expireReservations(10);

    Reservation r2 = service.reserveItem("P1", 1, 11, factory);
    service.checkout("Alice", {r2.reservationId}, "SAVE10", 15, factory);

    try {
        service.checkout("Bob", {"R9"}, "", 16, factory);
    } catch (InvalidReservationException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strconv"
	"sync"
)

type OutOfStockException struct{ msg string }

func (e *OutOfStockException) Error() string { return e.msg }

type ReservationExpiredException struct{ msg string }

func (e *ReservationExpiredException) Error() string { return e.msg }

type InvalidReservationException struct{ msg string }

func (e *InvalidReservationException) Error() string { return e.msg }

const reservationWindow = 10

type ShoppingService struct {
	mu               sync.Mutex
	products         map[string]*Product
	reservations     map[string]*Reservation
	discountStrategy DiscountStrategy
	observers        []ShoppingObserver
}

func NewShoppingService(discountStrategy DiscountStrategy) *ShoppingService {
	return &ShoppingService{
		products:         map[string]*Product{},
		reservations:     map[string]*Reservation{},
		discountStrategy: discountStrategy,
	}
}

func (s *ShoppingService) AddProduct(product *Product) { s.products[product.ProductID()] = product }
func (s *ShoppingService) AddObserver(observer ShoppingObserver) {
	s.observers = append(s.observers, observer)
}

func (s *ShoppingService) ReserveItem(productID string, quantity, currentTime int, factory *ShoppingIdFactory) (*Reservation, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	product := s.products[productID]
	if product.AvailableStock() < quantity {
		for _, obs := range s.observers {
			obs.OnReservationRejected(productID, "Out of stock")
		}
		return nil, &OutOfStockException{"Not enough stock for " + productID}
	}
	product.DecreaseStock(quantity)
	reservationID := factory.NextReservationID()
	reservation := NewReservation(reservationID, productID, quantity, currentTime+reservationWindow)
	s.reservations[reservationID] = reservation
	for _, obs := range s.observers {
		obs.OnReservationCreated(reservation)
	}
	return reservation, nil
}

func (s *ShoppingService) Checkout(userID string, reservationIDs []string, couponCode string, currentTime int, factory *ShoppingIdFactory) (*Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	subtotal := 0.0
	for _, reservationID := range reservationIDs {
		reservation, ok := s.reservations[reservationID]
		if !ok {
			return nil, &InvalidReservationException{"Unknown reservation: " + reservationID}
		}
		if currentTime >= reservation.ExpiresAt() {
			product := s.products[reservation.ProductID()]
			product.IncreaseStock(reservation.Quantity())
			reservation.SetStatus(Expired)
			for _, obs := range s.observers {
				obs.OnReservationExpired(reservation)
			}
			return nil, &ReservationExpiredException{"Reservation " + reservationID + " has expired"}
		}
		product := s.products[reservation.ProductID()]
		subtotal += product.Price() * float64(reservation.Quantity())
	}
	discount := s.discountStrategy.DiscountPercent(couponCode)
	total := subtotal * (1.0 - discount)
	for _, reservationID := range reservationIDs {
		s.reservations[reservationID].SetStatus(Confirmed)
	}
	orderID := factory.NextOrderID()
	order := NewOrder(orderID, userID, total)
	for _, obs := range s.observers {
		obs.OnOrderConfirmed(order)
	}
	return order, nil
}

func (s *ShoppingService) ExpireReservations(currentTime int) {
	s.mu.Lock()
	defer s.mu.Unlock()
	ids := make([]string, 0, len(s.reservations))
	for id := range s.reservations {
		ids = append(ids, id)
	}
	sort.Strings(ids)
	for _, id := range ids {
		reservation := s.reservations[id]
		if reservation.Status() == Active && currentTime >= reservation.ExpiresAt() {
			product := s.products[reservation.ProductID()]
			product.IncreaseStock(reservation.Quantity())
			reservation.SetStatus(Expired)
			for _, obs := range s.observers {
				obs.OnReservationExpired(reservation)
			}
		}
	}
}

type ReservationStatus int

const (
	Active ReservationStatus = iota
	Confirmed
	Expired
)

func (s ReservationStatus) String() string {
	switch s {
	case Active:
		return "ACTIVE"
	case Confirmed:
		return "CONFIRMED"
	}
	return "EXPIRED"
}

type Product struct {
	productID      string
	name           string
	price          float64
	availableStock int
}

func NewProduct(productID, name string, price float64, availableStock int) *Product {
	return &Product{productID: productID, name: name, price: price, availableStock: availableStock}
}

func (p *Product) ProductID() string        { return p.productID }
func (p *Product) Price() float64           { return p.price }
func (p *Product) AvailableStock() int      { return p.availableStock }
func (p *Product) DecreaseStock(amount int) { p.availableStock -= amount }
func (p *Product) IncreaseStock(amount int) { p.availableStock += amount }

type Reservation struct {
	reservationID string
	productID     string
	quantity      int
	expiresAt     int
	status        ReservationStatus
}

func NewReservation(reservationID, productID string, quantity, expiresAt int) *Reservation {
	return &Reservation{reservationID: reservationID, productID: productID, quantity: quantity, expiresAt: expiresAt, status: Active}
}

func (r *Reservation) ReservationID() string              { return r.reservationID }
func (r *Reservation) ProductID() string                  { return r.productID }
func (r *Reservation) Quantity() int                      { return r.quantity }
func (r *Reservation) ExpiresAt() int                     { return r.expiresAt }
func (r *Reservation) Status() ReservationStatus          { return r.status }
func (r *Reservation) SetStatus(status ReservationStatus) { r.status = status }

type Order struct {
	orderID     string
	userID      string
	totalAmount float64
	status      string
}

func NewOrder(orderID, userID string, totalAmount float64) *Order {
	return &Order{orderID: orderID, userID: userID, totalAmount: totalAmount, status: "CONFIRMED"}
}

func (o *Order) OrderID() string      { return o.orderID }
func (o *Order) TotalAmount() float64 { return o.totalAmount }

type ShoppingIdFactory struct {
	reservationCounter int
	orderCounter       int
}

func (f *ShoppingIdFactory) NextReservationID() string {
	f.reservationCounter++
	return "R" + strconv.Itoa(f.reservationCounter)
}

func (f *ShoppingIdFactory) NextOrderID() string {
	f.orderCounter++
	return "O" + strconv.Itoa(f.orderCounter)
}

type DiscountStrategy interface {
	DiscountPercent(couponCode string) float64
}

type PercentageDiscountStrategy struct{}

func (PercentageDiscountStrategy) DiscountPercent(couponCode string) float64 {
	if couponCode == "" {
		return 0.0
	}
	if couponCode == "SAVE10" {
		return 0.10
	}
	return 0.0
}

type ShoppingObserver interface {
	OnReservationCreated(reservation *Reservation)
	OnReservationRejected(productID, reason string)
	OnOrderConfirmed(order *Order)
	OnReservationExpired(reservation *Reservation)
}

type ConsoleShoppingObserver struct{}

func (ConsoleShoppingObserver) OnReservationCreated(reservation *Reservation) {
	fmt.Printf("Reservation %s created for %s, qty %d\n", reservation.ReservationID(), reservation.ProductID(), reservation.Quantity())
}

func (ConsoleShoppingObserver) OnReservationRejected(productID, reason string) {
	fmt.Printf("Reservation rejected for %s: %s\n", productID, reason)
}

func (ConsoleShoppingObserver) OnOrderConfirmed(order *Order) {
	fmt.Printf("Order %s confirmed, total %s\n", order.OrderID(), strconv.FormatFloat(order.TotalAmount(), 'f', -1, 64))
}

func (ConsoleShoppingObserver) OnReservationExpired(reservation *Reservation) {
	fmt.Printf("Reservation %s expired and released\n", reservation.ReservationID())
}

func main() {
	service := NewShoppingService(PercentageDiscountStrategy{})
	service.AddObserver(ConsoleShoppingObserver{})
	factory := &ShoppingIdFactory{}
	service.AddProduct(NewProduct("P1", "Wireless Mouse", 25.0, 1))

	service.ReserveItem("P1", 1, 0, factory)
	if _, err := service.ReserveItem("P1", 1, 1, factory); err != nil {
		if e, ok := err.(*OutOfStockException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.ExpireReservations(10)

	r2, _ := service.ReserveItem("P1", 1, 11, factory)
	service.Checkout("Alice", []string{r2.ReservationID()}, "SAVE10", 15, factory)

	if _, err := service.Checkout("Bob", []string{"R9"}, "", 16, factory); err != nil {
		if e, ok := err.(*InvalidReservationException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        ShoppingService service = new ShoppingService(new PercentageDiscountStrategy());
        service.AddObserver(new ConsoleShoppingObserver());
        ShoppingIdFactory factory = new ShoppingIdFactory();
        service.AddProduct(new Product("P1", "Wireless Mouse", 25.0, 1));

        service.ReserveItem("P1", 1, 0, factory);
        try
        {
            service.ReserveItem("P1", 1, 1, factory);
        }
        catch (OutOfStockException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.ExpireReservations(10);

        Reservation r2 = service.ReserveItem("P1", 1, 11, factory);
        service.Checkout("Alice", new List<string> { r2.ReservationId }, "SAVE10", 15, factory);

        try
        {
            service.Checkout("Bob", new List<string> { "R9" }, null, 16, factory);
        }
        catch (InvalidReservationException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

class OutOfStockException : Exception
{
    public OutOfStockException(string msg) : base(msg) { }
}

class ReservationExpiredException : Exception
{
    public ReservationExpiredException(string msg) : base(msg) { }
}

class InvalidReservationException : Exception
{
    public InvalidReservationException(string msg) : base(msg) { }
}

class ShoppingService
{
    private const int ReservationWindow = 10;
    private readonly Dictionary<string, Product> products = new Dictionary<string, Product>();
    private readonly Dictionary<string, Reservation> reservations = new Dictionary<string, Reservation>();
    private readonly DiscountStrategy discountStrategy;
    private readonly List<ShoppingObserver> observers = new List<ShoppingObserver>();
    private readonly object sync = new object();

    public ShoppingService(DiscountStrategy discountStrategy)
    {
        this.discountStrategy = discountStrategy;
    }

    public void AddProduct(Product product) { products[product.ProductId] = product; }
    public void AddObserver(ShoppingObserver observer) { observers.Add(observer); }

    public Reservation ReserveItem(string productId, int quantity, int currentTime, ShoppingIdFactory factory)
    {
        lock (sync)
        {
            Product product = products[productId];
            if (product.AvailableStock < quantity)
            {
                foreach (ShoppingObserver obs in observers) obs.OnReservationRejected(productId, "Out of stock");
                throw new OutOfStockException("Not enough stock for " + productId);
            }
            product.DecreaseStock(quantity);
            string reservationId = factory.NextReservationId();
            Reservation reservation = new Reservation(reservationId, productId, quantity, currentTime + ReservationWindow);
            reservations[reservationId] = reservation;
            foreach (ShoppingObserver obs in observers) obs.OnReservationCreated(reservation);
            return reservation;
        }
    }

    public Order Checkout(string userId, List<string> reservationIds, string couponCode, int currentTime, ShoppingIdFactory factory)
    {
        lock (sync)
        {
            double subtotal = 0.0;
            foreach (string reservationId in reservationIds)
            {
                Reservation reservation;
                if (!reservations.TryGetValue(reservationId, out reservation))
                {
                    throw new InvalidReservationException("Unknown reservation: " + reservationId);
                }
                if (currentTime >= reservation.ExpiresAt)
                {
                    Product expiredProduct = products[reservation.ProductId];
                    expiredProduct.IncreaseStock(reservation.Quantity);
                    reservation.Status = ReservationStatus.EXPIRED;
                    foreach (ShoppingObserver obs in observers) obs.OnReservationExpired(reservation);
                    throw new ReservationExpiredException("Reservation " + reservationId + " has expired");
                }
                Product product = products[reservation.ProductId];
                subtotal += product.Price * reservation.Quantity;
            }
            double discount = discountStrategy.DiscountPercent(couponCode);
            double total = subtotal * (1.0 - discount);
            foreach (string reservationId in reservationIds)
            {
                reservations[reservationId].Status = ReservationStatus.CONFIRMED;
            }
            string orderId = factory.NextOrderId();
            Order order = new Order(orderId, userId, total);
            foreach (ShoppingObserver obs in observers) obs.OnOrderConfirmed(order);
            return order;
        }
    }

    public void ExpireReservations(int currentTime)
    {
        lock (sync)
        {
            foreach (Reservation reservation in reservations.Values)
            {
                if (reservation.Status == ReservationStatus.ACTIVE && currentTime >= reservation.ExpiresAt)
                {
                    Product product = products[reservation.ProductId];
                    product.IncreaseStock(reservation.Quantity);
                    reservation.Status = ReservationStatus.EXPIRED;
                    foreach (ShoppingObserver obs in observers) obs.OnReservationExpired(reservation);
                }
            }
        }
    }
}

enum ReservationStatus
{
    ACTIVE,
    CONFIRMED,
    EXPIRED
}

class Product
{
    private readonly string productId;
    private readonly string name;
    private readonly double price;
    private int availableStock;

    public Product(string productId, string name, double price, int availableStock)
    {
        this.productId = productId;
        this.name = name;
        this.price = price;
        this.availableStock = availableStock;
    }

    public string ProductId { get { return productId; } }
    public string Name { get { return name; } }
    public double Price { get { return price; } }
    public int AvailableStock { get { return availableStock; } }
    public void DecreaseStock(int amount) { availableStock -= amount; }
    public void IncreaseStock(int amount) { availableStock += amount; }
}

class Reservation
{
    public Reservation(string reservationId, string productId, int quantity, int expiresAt)
    {
        ReservationId = reservationId;
        ProductId = productId;
        Quantity = quantity;
        ExpiresAt = expiresAt;
        Status = ReservationStatus.ACTIVE;
    }

    public string ReservationId { get; private set; }
    public string ProductId { get; private set; }
    public int Quantity { get; private set; }
    public int ExpiresAt { get; private set; }
    public ReservationStatus Status { get; set; }
}

class Order
{
    public Order(string orderId, string userId, double totalAmount)
    {
        OrderId = orderId;
        UserId = userId;
        TotalAmount = totalAmount;
        Status = "CONFIRMED";
    }

    public string OrderId { get; private set; }
    public string UserId { get; private set; }
    public double TotalAmount { get; private set; }
    public string Status { get; private set; }
}

class ShoppingIdFactory
{
    private int reservationCounter = 0;
    private int orderCounter = 0;

    public string NextReservationId()
    {
        reservationCounter++;
        return "R" + reservationCounter;
    }

    public string NextOrderId()
    {
        orderCounter++;
        return "O" + orderCounter;
    }
}

interface DiscountStrategy
{
    double DiscountPercent(string couponCode);
}

class PercentageDiscountStrategy : DiscountStrategy
{
    public double DiscountPercent(string couponCode)
    {
        if (couponCode == null) return 0.0;
        if (couponCode == "SAVE10") return 0.10;
        return 0.0;
    }
}

interface ShoppingObserver
{
    void OnReservationCreated(Reservation reservation);
    void OnReservationRejected(string productId, string reason);
    void OnOrderConfirmed(Order order);
    void OnReservationExpired(Reservation reservation);
}

class ConsoleShoppingObserver : ShoppingObserver
{
    public void OnReservationCreated(Reservation reservation)
    {
        Console.WriteLine("Reservation " + reservation.ReservationId + " created for " + reservation.ProductId + ", qty " + reservation.Quantity);
    }

    public void OnReservationRejected(string productId, string reason)
    {
        Console.WriteLine("Reservation rejected for " + productId + ": " + reason);
    }

    public void OnOrderConfirmed(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " confirmed, total " + order.TotalAmount);
    }

    public void OnReservationExpired(Reservation reservation)
    {
        Console.WriteLine("Reservation " + reservation.ReservationId + " expired and released");
    }
}
```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a successful reservation and discounted checkout, a stock-exhaustion rejection, a lazy-expiry rejection at checkout with an immediate release, a successful re-reservation after release, and a background sweep releasing an abandoned reservation:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        ShoppingService service = new ShoppingService(new PercentageDiscountStrategy());
        service.addObserver(new ConsoleShoppingObserver());
        ShoppingIdFactory factory = new ShoppingIdFactory();

        Product p1 = new Product("P1", "Wireless Mouse", 25.0, 2);
        service.addProduct(p1);

        Reservation r1 = service.reserveItem("P1", 1, 0, factory);
        Reservation r2 = service.reserveItem("P1", 1, 1, factory);

        try {
            service.reserveItem("P1", 1, 2, factory);
        } catch (OutOfStockException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.checkout("Alice", Arrays.asList(r1.getReservationId()), "SAVE10", 5, factory);

        try {
            service.checkout("Bob", Arrays.asList(r2.getReservationId()), null, 12, factory);
        } catch (ReservationExpiredException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        Reservation r3 = service.reserveItem("P1", 1, 13, factory);

        service.expireReservations(25);
    }
}

enum ReservationStatus { ACTIVE, CONFIRMED, EXPIRED }

class Product {
    private final String productId;
    private final String name;
    private final double price;
    private int availableStock;

    public Product(String productId, String name, double price, int availableStock) {
        this.productId = productId;
        this.name = name;
        this.price = price;
        this.availableStock = availableStock;
    }

    public String getProductId() { return productId; }
    public double getPrice() { return price; }
    public int getAvailableStock() { return availableStock; }
    public void decreaseStock(int amount) { availableStock -= amount; }
    public void increaseStock(int amount) { availableStock += amount; }
}

class Reservation {
    private final String reservationId;
    private final String productId;
    private final int quantity;
    private final int expiresAt;
    private ReservationStatus status;

    public Reservation(String reservationId, String productId, int quantity, int expiresAt) {
        this.reservationId = reservationId;
        this.productId = productId;
        this.quantity = quantity;
        this.expiresAt = expiresAt;
        this.status = ReservationStatus.ACTIVE;
    }

    public String getReservationId() { return reservationId; }
    public String getProductId() { return productId; }
    public int getQuantity() { return quantity; }
    public int getExpiresAt() { return expiresAt; }
    public ReservationStatus getStatus() { return status; }
    public void setStatus(ReservationStatus status) { this.status = status; }
}

class Order {
    private final String orderId;
    private final String userId;
    private final double totalAmount;
    private String status;

    public Order(String orderId, String userId, double totalAmount) {
        this.orderId = orderId;
        this.userId = userId;
        this.totalAmount = totalAmount;
        this.status = "CONFIRMED";
    }

    public String getOrderId() { return orderId; }
    public double getTotalAmount() { return totalAmount; }
}

class ShoppingIdFactory {
    private int reservationCounter = 0;
    private int orderCounter = 0;

    public String nextReservationId() {
        reservationCounter++;
        return "R" + reservationCounter;
    }

    public String nextOrderId() {
        orderCounter++;
        return "O" + orderCounter;
    }
}

interface DiscountStrategy {
    double discountPercent(String couponCode);
}

class PercentageDiscountStrategy implements DiscountStrategy {
    @Override
    public double discountPercent(String couponCode) {
        if (couponCode == null) return 0.0;
        if (couponCode.equals("SAVE10")) return 0.10;
        return 0.0;
    }
}

interface ShoppingObserver {
    void onReservationCreated(Reservation reservation);
    void onReservationRejected(String productId, String reason);
    void onOrderConfirmed(Order order);
    void onReservationExpired(Reservation reservation);
}

class ConsoleShoppingObserver implements ShoppingObserver {
    @Override
    public void onReservationCreated(Reservation reservation) {
        System.out.println("Reservation " + reservation.getReservationId() + " created for " + reservation.getProductId() + ", qty " + reservation.getQuantity());
    }

    @Override
    public void onReservationRejected(String productId, String reason) {
        System.out.println("Reservation rejected for " + productId + ": " + reason);
    }

    @Override
    public void onOrderConfirmed(Order order) {
        System.out.println("Order " + order.getOrderId() + " confirmed, total " + order.getTotalAmount());
    }

    @Override
    public void onReservationExpired(Reservation reservation) {
        System.out.println("Reservation " + reservation.getReservationId() + " expired and released");
    }
}

class OutOfStockException extends RuntimeException {
    public OutOfStockException(String msg) { super(msg); }
}
class ReservationExpiredException extends RuntimeException {
    public ReservationExpiredException(String msg) { super(msg); }
}
class InvalidReservationException extends RuntimeException {
    public InvalidReservationException(String msg) { super(msg); }
}

class ShoppingService {
    private final Map<String, Product> products = new HashMap<>();
    private final Map<String, Reservation> reservations = new HashMap<>();
    private final DiscountStrategy discountStrategy;
    private final List<ShoppingObserver> observers = new ArrayList<>();
    private static final int RESERVATION_WINDOW = 10;

    public ShoppingService(DiscountStrategy discountStrategy) {
        this.discountStrategy = discountStrategy;
    }

    public void addProduct(Product product) { products.put(product.getProductId(), product); }
    public void addObserver(ShoppingObserver observer) { observers.add(observer); }

    public synchronized Reservation reserveItem(String productId, int quantity, int currentTime, ShoppingIdFactory factory) {
        Product product = products.get(productId);
        if (product.getAvailableStock() < quantity) {
            for (ShoppingObserver obs : observers) obs.onReservationRejected(productId, "Out of stock");
            throw new OutOfStockException("Not enough stock for " + productId);
        }
        product.decreaseStock(quantity);
        String reservationId = factory.nextReservationId();
        Reservation reservation = new Reservation(reservationId, productId, quantity, currentTime + RESERVATION_WINDOW);
        reservations.put(reservationId, reservation);
        for (ShoppingObserver obs : observers) obs.onReservationCreated(reservation);
        return reservation;
    }

    public synchronized Order checkout(String userId, List<String> reservationIds, String couponCode, int currentTime, ShoppingIdFactory factory) {
        double subtotal = 0.0;
        for (String reservationId : reservationIds) {
            Reservation reservation = reservations.get(reservationId);
            if (reservation == null) throw new InvalidReservationException("Unknown reservation: " + reservationId);
            if (currentTime >= reservation.getExpiresAt()) {
                Product product = products.get(reservation.getProductId());
                product.increaseStock(reservation.getQuantity());
                reservation.setStatus(ReservationStatus.EXPIRED);
                for (ShoppingObserver obs : observers) obs.onReservationExpired(reservation);
                throw new ReservationExpiredException("Reservation " + reservationId + " has expired");
            }
            Product product = products.get(reservation.getProductId());
            subtotal += product.getPrice() * reservation.getQuantity();
        }
        double discount = discountStrategy.discountPercent(couponCode);
        double total = subtotal * (1.0-discount);
        for (String reservationId : reservationIds) {
            reservations.get(reservationId).setStatus(ReservationStatus.CONFIRMED);
        }
        String orderId = factory.nextOrderId();
        Order order = new Order(orderId, userId, total);
        for (ShoppingObserver obs : observers) obs.onOrderConfirmed(order);
        return order;
    }

    public synchronized void expireReservations(int currentTime) {
        for (Reservation reservation : reservations.values()) {
            if (reservation.getStatus() == ReservationStatus.ACTIVE && currentTime >= reservation.getExpiresAt()) {
                Product product = products.get(reservation.getProductId());
                product.increaseStock(reservation.getQuantity());
                reservation.setStatus(ReservationStatus.EXPIRED);
                for (ShoppingObserver obs : observers) obs.onReservationExpired(reservation);
            }
        }
    }
}
```

**python**

```python
class ReservationStatus:
    ACTIVE = "ACTIVE"
    CONFIRMED = "CONFIRMED"
    EXPIRED = "EXPIRED"

class Product:
    def __init__(self, product_id, name, price, available_stock):
        self.product_id = product_id
        self.name = name
        self.price = price
        self.available_stock = available_stock

    def decrease_stock(self, amount):
        self.available_stock -= amount

    def increase_stock(self, amount):
        self.available_stock += amount

class Reservation:
    def __init__(self, reservation_id, product_id, quantity, expires_at):
        self.reservation_id = reservation_id
        self.product_id = product_id
        self.quantity = quantity
        self.expires_at = expires_at
        self.status = ReservationStatus.ACTIVE

class Order:
    def __init__(self, order_id, user_id, total_amount):
        self.order_id = order_id
        self.user_id = user_id
        self.total_amount = total_amount
        self.status = "CONFIRMED"

class ShoppingIdFactory:
    def __init__(self):
        self.reservation_counter = 0
        self.order_counter = 0

    def next_reservation_id(self):
        self.reservation_counter += 1
        return f"R{self.reservation_counter}"

    def next_order_id(self):
        self.order_counter += 1
        return f"O{self.order_counter}"

class DiscountStrategy:
    def discount_percent(self, coupon_code):
        raise NotImplementedError

class PercentageDiscountStrategy(DiscountStrategy):
    def discount_percent(self, coupon_code):
        if coupon_code is None:
            return 0.0
        if coupon_code == "SAVE10":
            return 0.10
        return 0.0

class ShoppingObserver:
    def on_reservation_created(self, reservation): raise NotImplementedError
    def on_reservation_rejected(self, product_id, reason): raise NotImplementedError
    def on_order_confirmed(self, order): raise NotImplementedError
    def on_reservation_expired(self, reservation): raise NotImplementedError

class ConsoleShoppingObserver(ShoppingObserver):
    def on_reservation_created(self, reservation):
        print(f"Reservation {reservation.reservation_id} created for {reservation.product_id}, qty {reservation.quantity}")

    def on_reservation_rejected(self, product_id, reason):
        print(f"Reservation rejected for {product_id}: {reason}")

    def on_order_confirmed(self, order):
        print(f"Order {order.order_id} confirmed, total {order.total_amount}")

    def on_reservation_expired(self, reservation):
        print(f"Reservation {reservation.reservation_id} expired and released")

class OutOfStockException(Exception): pass
class ReservationExpiredException(Exception): pass
class InvalidReservationException(Exception): pass

class ShoppingService:
    RESERVATION_WINDOW = 10

    def __init__(self, discount_strategy):
        self.products = {}
        self.reservations = {}
        self.discount_strategy = discount_strategy
        self.observers = []

    def add_product(self, product):
        self.products[product.product_id] = product

    def add_observer(self, observer):
        self.observers.append(observer)

    def reserve_item(self, product_id, quantity, current_time, factory):
        product = self.products[product_id]
        if product.available_stock < quantity:
            for obs in self.observers:
                obs.on_reservation_rejected(product_id, "Out of stock")
            raise OutOfStockException(f"Not enough stock for {product_id}")
        product.decrease_stock(quantity)
        reservation_id = factory.next_reservation_id()
        reservation = Reservation(reservation_id, product_id, quantity, current_time + self.RESERVATION_WINDOW)
        self.reservations[reservation_id] = reservation
        for obs in self.observers:
            obs.on_reservation_created(reservation)
        return reservation

    def checkout(self, user_id, reservation_ids, coupon_code, current_time, factory):
        subtotal = 0.0
        for reservation_id in reservation_ids:
            reservation = self.reservations.get(reservation_id)
            if reservation is None:
                raise InvalidReservationException(f"Unknown reservation: {reservation_id}")
            if current_time >= reservation.expires_at:
                product = self.products[reservation.product_id]
                product.increase_stock(reservation.quantity)
                reservation.status = ReservationStatus.EXPIRED
                for obs in self.observers:
                    obs.on_reservation_expired(reservation)
                raise ReservationExpiredException(f"Reservation {reservation_id} has expired")
            product = self.products[reservation.product_id]
            subtotal += product.price * reservation.quantity
        discount = self.discount_strategy.discount_percent(coupon_code)
        total = subtotal * (1.0-discount)
        for reservation_id in reservation_ids:
            self.reservations[reservation_id].status = ReservationStatus.CONFIRMED
        order_id = factory.next_order_id()
        order = Order(order_id, user_id, total)
        for obs in self.observers:
            obs.on_order_confirmed(order)
        return order

    def expire_reservations(self, current_time):
        for reservation in self.reservations.values():
            if reservation.status == ReservationStatus.ACTIVE and current_time >= reservation.expires_at:
                product = self.products[reservation.product_id]
                product.increase_stock(reservation.quantity)
                reservation.status = ReservationStatus.EXPIRED
                for obs in self.observers:
                    obs.on_reservation_expired(reservation)

def main():
    service = ShoppingService(PercentageDiscountStrategy())
    service.add_observer(ConsoleShoppingObserver())
    factory = ShoppingIdFactory()

    p1 = Product("P1", "Wireless Mouse", 25.0, 2)
    service.add_product(p1)

    r1 = service.reserve_item("P1", 1, 0, factory)
    r2 = service.reserve_item("P1", 1, 1, factory)

    try:
        service.reserve_item("P1", 1, 2, factory)
    except OutOfStockException as e:
        print(f"Caught expected: {e}")

    service.checkout("Alice", [r1.reservation_id], "SAVE10", 5, factory)

    try:
        service.checkout("Bob", [r2.reservation_id], None, 12, factory)
    except ReservationExpiredException as e:
        print(f"Caught expected: {e}")

    r3 = service.reserve_item("P1", 1, 13, factory)

    service.expire_reservations(25)

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <stdexcept>
using namespace std;

enum class ReservationStatus { ACTIVE, CONFIRMED, EXPIRED };

class Product {
public:
    string productId;
    string name;
    double price;
    int availableStock;

    Product() {}
    Product(string id, string n, double p, int stock) : productId(id), name(n), price(p), availableStock(stock) {}

    void decreaseStock(int amount) { availableStock -= amount; }
    void increaseStock(int amount) { availableStock += amount; }
};

class Reservation {
public:
    string reservationId;
    string productId;
    int quantity;
    int expiresAt;
    ReservationStatus status;

    Reservation() {}
    Reservation(string id, string pId, int qty, int expiry)
        : reservationId(id), productId(pId), quantity(qty), expiresAt(expiry), status(ReservationStatus::ACTIVE) {}
};

class Order {
public:
    string orderId;
    string userId;
    double totalAmount;
    string status;

    Order() : totalAmount(0.0) {}
    Order(string id, string user, double total) : orderId(id), userId(user), totalAmount(total), status("CONFIRMED") {}
};

class ShoppingIdFactory {
    int reservationCounter = 0;
    int orderCounter = 0;

public:
    string nextReservationId() {
        reservationCounter++;
        return "R" + to_string(reservationCounter);
    }

    string nextOrderId() {
        orderCounter++;
        return "O" + to_string(orderCounter);
    }
};

class DiscountStrategy {
public:
    virtual double discountPercent(string couponCode) = 0;
    virtual ~DiscountStrategy() {}
};

class PercentageDiscountStrategy : public DiscountStrategy {
public:
    double discountPercent(string couponCode) override {
        if (couponCode.empty()) return 0.0;
        if (couponCode == "SAVE10") return 0.10;
        return 0.0;
    }
};

class ShoppingObserver {
public:
    virtual void onReservationCreated(const Reservation& reservation) = 0;
    virtual void onReservationRejected(const string& productId, const string& reason) = 0;
    virtual void onOrderConfirmed(const Order& order) = 0;
    virtual void onReservationExpired(const Reservation& reservation) = 0;
    virtual ~ShoppingObserver() {}
};

class ConsoleShoppingObserver : public ShoppingObserver {
public:
    void onReservationCreated(const Reservation& reservation) override {
        cout << "Reservation " << reservation.reservationId << " created for " << reservation.productId << ", qty " << reservation.quantity << endl;
    }
    void onReservationRejected(const string& productId, const string& reason) override {
        cout << "Reservation rejected for " << productId << ": " << reason << endl;
    }
    void onOrderConfirmed(const Order& order) override {
        cout << "Order " << order.orderId << " confirmed, total " << order.totalAmount << endl;
    }
    void onReservationExpired(const Reservation& reservation) override {
        cout << "Reservation " << reservation.reservationId << " expired and released" << endl;
    }
};

class OutOfStockException : public runtime_error {
public: OutOfStockException(const string& msg) : runtime_error(msg) {}
};
class ReservationExpiredException : public runtime_error {
public: ReservationExpiredException(const string& msg) : runtime_error(msg) {}
};
class InvalidReservationException : public runtime_error {
public: InvalidReservationException(const string& msg) : runtime_error(msg) {}
};

class ShoppingService {
    map<string, Product> products;
    map<string, Reservation> reservations;
    shared_ptr<DiscountStrategy> discountStrategy;
    vector<shared_ptr<ShoppingObserver>> observers;
    static const int RESERVATION_WINDOW = 10;

public:
    ShoppingService(shared_ptr<DiscountStrategy> strategy) : discountStrategy(strategy) {}

    void addProduct(Product product) { products.insert({product.productId, product}); }
    void addObserver(shared_ptr<ShoppingObserver> observer) { observers.push_back(observer); }

    Reservation reserveItem(string productId, int quantity, int currentTime, ShoppingIdFactory& factory) {
        Product& product = products.at(productId);
        if (product.availableStock < quantity) {
            for (auto& obs : observers) obs->onReservationRejected(productId, "Out of stock");
            throw OutOfStockException("Not enough stock for " + productId);
        }
        product.decreaseStock(quantity);
        string reservationId = factory.nextReservationId();
        Reservation reservation(reservationId, productId, quantity, currentTime + RESERVATION_WINDOW);
        reservations.insert({reservationId, reservation});
        for (auto& obs : observers) obs->onReservationCreated(reservation);
        return reservation;
    }

    Order checkout(string userId, vector<string> reservationIds, string couponCode, int currentTime, ShoppingIdFactory& factory) {
        double subtotal = 0.0;
        for (auto& reservationId : reservationIds) {
            auto it = reservations.find(reservationId);
            if (it == reservations.end()) throw InvalidReservationException("Unknown reservation: " + reservationId);
            Reservation& reservation = it->second;
            if (currentTime >= reservation.expiresAt) {
                Product& product = products.at(reservation.productId);
                product.increaseStock(reservation.quantity);
                reservation.status = ReservationStatus::EXPIRED;
                for (auto& obs : observers) obs->onReservationExpired(reservation);
                throw ReservationExpiredException("Reservation " + reservationId + " has expired");
            }
            Product& product = products.at(reservation.productId);
            subtotal += product.price * reservation.quantity;
        }
        double discount = discountStrategy->discountPercent(couponCode);
        double total = subtotal * (1.0-discount);
        for (auto& reservationId : reservationIds) {
            reservations.at(reservationId).status = ReservationStatus::CONFIRMED;
        }
        string orderId = factory.nextOrderId();
        Order order(orderId, userId, total);
        for (auto& obs : observers) obs->onOrderConfirmed(order);
        return order;
    }

    void expireReservations(int currentTime) {
        for (auto& entry : reservations) {
            Reservation& reservation = entry.second;
            if (reservation.status == ReservationStatus::ACTIVE && currentTime >= reservation.expiresAt) {
                Product& product = products.at(reservation.productId);
                product.increaseStock(reservation.quantity);
                reservation.status = ReservationStatus::EXPIRED;
                for (auto& obs : observers) obs->onReservationExpired(reservation);
            }
        }
    }
};

int main() {
    auto service = ShoppingService(make_shared<PercentageDiscountStrategy>());
    service.addObserver(make_shared<ConsoleShoppingObserver>());
    ShoppingIdFactory factory;

    Product p1("P1", "Wireless Mouse", 25.0, 2);
    service.addProduct(p1);

    Reservation r1 = service.reserveItem("P1", 1, 0, factory);
    Reservation r2 = service.reserveItem("P1", 1, 1, factory);

    try {
        service.reserveItem("P1", 1, 2, factory);
    } catch (OutOfStockException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.checkout("Alice", {r1.reservationId}, "SAVE10", 5, factory);

    try {
        service.checkout("Bob", {r2.reservationId}, "", 12, factory);
    } catch (ReservationExpiredException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    Reservation r3 = service.reserveItem("P1", 1, 13, factory);

    service.expireReservations(25);

    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strconv"
	"sync"
)

type ReservationStatus int

const (
	Active ReservationStatus = iota
	Confirmed
	Expired
)

func (s ReservationStatus) String() string {
	switch s {
	case Active:
		return "ACTIVE"
	case Confirmed:
		return "CONFIRMED"
	}
	return "EXPIRED"
}

type Product struct {
	productID      string
	name           string
	price          float64
	availableStock int
}

func NewProduct(productID, name string, price float64, availableStock int) *Product {
	return &Product{productID: productID, name: name, price: price, availableStock: availableStock}
}

func (p *Product) ProductID() string        { return p.productID }
func (p *Product) Price() float64           { return p.price }
func (p *Product) AvailableStock() int      { return p.availableStock }
func (p *Product) DecreaseStock(amount int) { p.availableStock -= amount }
func (p *Product) IncreaseStock(amount int) { p.availableStock += amount }

type Reservation struct {
	reservationID string
	productID     string
	quantity      int
	expiresAt     int
	status        ReservationStatus
}

func NewReservation(reservationID, productID string, quantity, expiresAt int) *Reservation {
	return &Reservation{reservationID: reservationID, productID: productID, quantity: quantity, expiresAt: expiresAt, status: Active}
}

func (r *Reservation) ReservationID() string              { return r.reservationID }
func (r *Reservation) ProductID() string                  { return r.productID }
func (r *Reservation) Quantity() int                      { return r.quantity }
func (r *Reservation) ExpiresAt() int                     { return r.expiresAt }
func (r *Reservation) Status() ReservationStatus          { return r.status }
func (r *Reservation) SetStatus(status ReservationStatus) { r.status = status }

type Order struct {
	orderID     string
	userID      string
	totalAmount float64
	status      string
}

func NewOrder(orderID, userID string, totalAmount float64) *Order {
	return &Order{orderID: orderID, userID: userID, totalAmount: totalAmount, status: "CONFIRMED"}
}

func (o *Order) OrderID() string      { return o.orderID }
func (o *Order) TotalAmount() float64 { return o.totalAmount }

type ShoppingIdFactory struct {
	reservationCounter int
	orderCounter       int
}

func (f *ShoppingIdFactory) NextReservationID() string {
	f.reservationCounter++
	return "R" + strconv.Itoa(f.reservationCounter)
}

func (f *ShoppingIdFactory) NextOrderID() string {
	f.orderCounter++
	return "O" + strconv.Itoa(f.orderCounter)
}

type DiscountStrategy interface {
	DiscountPercent(couponCode string) float64
}

type PercentageDiscountStrategy struct{}

func (PercentageDiscountStrategy) DiscountPercent(couponCode string) float64 {
	if couponCode == "" {
		return 0.0
	}
	if couponCode == "SAVE10" {
		return 0.10
	}
	return 0.0
}

type ShoppingObserver interface {
	OnReservationCreated(reservation *Reservation)
	OnReservationRejected(productID, reason string)
	OnOrderConfirmed(order *Order)
	OnReservationExpired(reservation *Reservation)
}

type ConsoleShoppingObserver struct{}

func (ConsoleShoppingObserver) OnReservationCreated(reservation *Reservation) {
	fmt.Printf("Reservation %s created for %s, qty %d\n", reservation.ReservationID(), reservation.ProductID(), reservation.Quantity())
}

func (ConsoleShoppingObserver) OnReservationRejected(productID, reason string) {
	fmt.Printf("Reservation rejected for %s: %s\n", productID, reason)
}

func (ConsoleShoppingObserver) OnOrderConfirmed(order *Order) {
	fmt.Printf("Order %s confirmed, total %s\n", order.OrderID(), strconv.FormatFloat(order.TotalAmount(), 'f', -1, 64))
}

func (ConsoleShoppingObserver) OnReservationExpired(reservation *Reservation) {
	fmt.Printf("Reservation %s expired and released\n", reservation.ReservationID())
}

type OutOfStockException struct{ msg string }

func (e *OutOfStockException) Error() string { return e.msg }

type ReservationExpiredException struct{ msg string }

func (e *ReservationExpiredException) Error() string { return e.msg }

type InvalidReservationException struct{ msg string }

func (e *InvalidReservationException) Error() string { return e.msg }

const reservationWindow = 10

type ShoppingService struct {
	mu               sync.Mutex
	products         map[string]*Product
	reservations     map[string]*Reservation
	discountStrategy DiscountStrategy
	observers        []ShoppingObserver
}

func NewShoppingService(discountStrategy DiscountStrategy) *ShoppingService {
	return &ShoppingService{
		products:         map[string]*Product{},
		reservations:     map[string]*Reservation{},
		discountStrategy: discountStrategy,
	}
}

func (s *ShoppingService) AddProduct(product *Product) { s.products[product.ProductID()] = product }
func (s *ShoppingService) AddObserver(observer ShoppingObserver) {
	s.observers = append(s.observers, observer)
}

func (s *ShoppingService) ReserveItem(productID string, quantity, currentTime int, factory *ShoppingIdFactory) (*Reservation, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	product := s.products[productID]
	if product.AvailableStock() < quantity {
		for _, obs := range s.observers {
			obs.OnReservationRejected(productID, "Out of stock")
		}
		return nil, &OutOfStockException{"Not enough stock for " + productID}
	}
	product.DecreaseStock(quantity)
	reservationID := factory.NextReservationID()
	reservation := NewReservation(reservationID, productID, quantity, currentTime+reservationWindow)
	s.reservations[reservationID] = reservation
	for _, obs := range s.observers {
		obs.OnReservationCreated(reservation)
	}
	return reservation, nil
}

func (s *ShoppingService) Checkout(userID string, reservationIDs []string, couponCode string, currentTime int, factory *ShoppingIdFactory) (*Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	subtotal := 0.0
	for _, reservationID := range reservationIDs {
		reservation, ok := s.reservations[reservationID]
		if !ok {
			return nil, &InvalidReservationException{"Unknown reservation: " + reservationID}
		}
		if currentTime >= reservation.ExpiresAt() {
			product := s.products[reservation.ProductID()]
			product.IncreaseStock(reservation.Quantity())
			reservation.SetStatus(Expired)
			for _, obs := range s.observers {
				obs.OnReservationExpired(reservation)
			}
			return nil, &ReservationExpiredException{"Reservation " + reservationID + " has expired"}
		}
		product := s.products[reservation.ProductID()]
		subtotal += product.Price() * float64(reservation.Quantity())
	}
	discount := s.discountStrategy.DiscountPercent(couponCode)
	total := subtotal * (1.0 - discount)
	for _, reservationID := range reservationIDs {
		s.reservations[reservationID].SetStatus(Confirmed)
	}
	orderID := factory.NextOrderID()
	order := NewOrder(orderID, userID, total)
	for _, obs := range s.observers {
		obs.OnOrderConfirmed(order)
	}
	return order, nil
}

func (s *ShoppingService) ExpireReservations(currentTime int) {
	s.mu.Lock()
	defer s.mu.Unlock()
	ids := make([]string, 0, len(s.reservations))
	for id := range s.reservations {
		ids = append(ids, id)
	}
	sort.Strings(ids)
	for _, id := range ids {
		reservation := s.reservations[id]
		if reservation.Status() == Active && currentTime >= reservation.ExpiresAt() {
			product := s.products[reservation.ProductID()]
			product.IncreaseStock(reservation.Quantity())
			reservation.SetStatus(Expired)
			for _, obs := range s.observers {
				obs.OnReservationExpired(reservation)
			}
		}
	}
}

func main() {
	service := NewShoppingService(PercentageDiscountStrategy{})
	service.AddObserver(ConsoleShoppingObserver{})
	factory := &ShoppingIdFactory{}

	p1 := NewProduct("P1", "Wireless Mouse", 25.0, 2)
	service.AddProduct(p1)

	r1, _ := service.ReserveItem("P1", 1, 0, factory)
	r2, _ := service.ReserveItem("P1", 1, 1, factory)

	if _, err := service.ReserveItem("P1", 1, 2, factory); err != nil {
		if e, ok := err.(*OutOfStockException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.Checkout("Alice", []string{r1.ReservationID()}, "SAVE10", 5, factory)

	if _, err := service.Checkout("Bob", []string{r2.ReservationID()}, "", 12, factory); err != nil {
		if e, ok := err.(*ReservationExpiredException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.ReserveItem("P1", 1, 13, factory)

	service.ExpireReservations(25)
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        ShoppingService service = new ShoppingService(new PercentageDiscountStrategy());
        service.AddObserver(new ConsoleShoppingObserver());
        ShoppingIdFactory factory = new ShoppingIdFactory();

        Product p1 = new Product("P1", "Wireless Mouse", 25.0, 2);
        service.AddProduct(p1);

        Reservation r1 = service.ReserveItem("P1", 1, 0, factory);
        Reservation r2 = service.ReserveItem("P1", 1, 1, factory);

        try
        {
            service.ReserveItem("P1", 1, 2, factory);
        }
        catch (OutOfStockException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.Checkout("Alice", new List<string> { r1.ReservationId }, "SAVE10", 5, factory);

        try
        {
            service.Checkout("Bob", new List<string> { r2.ReservationId }, null, 12, factory);
        }
        catch (ReservationExpiredException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Reservation r3 = service.ReserveItem("P1", 1, 13, factory);

        service.ExpireReservations(25);
    }
}

enum ReservationStatus
{
    ACTIVE,
    CONFIRMED,
    EXPIRED
}

class Product
{
    private readonly string productId;
    private readonly string name;
    private readonly double price;
    private int availableStock;

    public Product(string productId, string name, double price, int availableStock)
    {
        this.productId = productId;
        this.name = name;
        this.price = price;
        this.availableStock = availableStock;
    }

    public string ProductId { get { return productId; } }
    public string Name { get { return name; } }
    public double Price { get { return price; } }
    public int AvailableStock { get { return availableStock; } }
    public void DecreaseStock(int amount) { availableStock -= amount; }
    public void IncreaseStock(int amount) { availableStock += amount; }
}

class Reservation
{
    public Reservation(string reservationId, string productId, int quantity, int expiresAt)
    {
        ReservationId = reservationId;
        ProductId = productId;
        Quantity = quantity;
        ExpiresAt = expiresAt;
        Status = ReservationStatus.ACTIVE;
    }

    public string ReservationId { get; private set; }
    public string ProductId { get; private set; }
    public int Quantity { get; private set; }
    public int ExpiresAt { get; private set; }
    public ReservationStatus Status { get; set; }
}

class Order
{
    public Order(string orderId, string userId, double totalAmount)
    {
        OrderId = orderId;
        UserId = userId;
        TotalAmount = totalAmount;
        Status = "CONFIRMED";
    }

    public string OrderId { get; private set; }
    public string UserId { get; private set; }
    public double TotalAmount { get; private set; }
    public string Status { get; private set; }
}

class ShoppingIdFactory
{
    private int reservationCounter = 0;
    private int orderCounter = 0;

    public string NextReservationId()
    {
        reservationCounter++;
        return "R" + reservationCounter;
    }

    public string NextOrderId()
    {
        orderCounter++;
        return "O" + orderCounter;
    }
}

interface DiscountStrategy
{
    double DiscountPercent(string couponCode);
}

class PercentageDiscountStrategy : DiscountStrategy
{
    public double DiscountPercent(string couponCode)
    {
        if (couponCode == null) return 0.0;
        if (couponCode == "SAVE10") return 0.10;
        return 0.0;
    }
}

interface ShoppingObserver
{
    void OnReservationCreated(Reservation reservation);
    void OnReservationRejected(string productId, string reason);
    void OnOrderConfirmed(Order order);
    void OnReservationExpired(Reservation reservation);
}

class ConsoleShoppingObserver : ShoppingObserver
{
    public void OnReservationCreated(Reservation reservation)
    {
        Console.WriteLine("Reservation " + reservation.ReservationId + " created for " + reservation.ProductId + ", qty " + reservation.Quantity);
    }

    public void OnReservationRejected(string productId, string reason)
    {
        Console.WriteLine("Reservation rejected for " + productId + ": " + reason);
    }

    public void OnOrderConfirmed(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " confirmed, total " + order.TotalAmount);
    }

    public void OnReservationExpired(Reservation reservation)
    {
        Console.WriteLine("Reservation " + reservation.ReservationId + " expired and released");
    }
}

class OutOfStockException : Exception
{
    public OutOfStockException(string msg) : base(msg) { }
}

class ReservationExpiredException : Exception
{
    public ReservationExpiredException(string msg) : base(msg) { }
}

class InvalidReservationException : Exception
{
    public InvalidReservationException(string msg) : base(msg) { }
}

class ShoppingService
{
    private const int ReservationWindow = 10;
    private readonly Dictionary<string, Product> products = new Dictionary<string, Product>();
    private readonly Dictionary<string, Reservation> reservations = new Dictionary<string, Reservation>();
    private readonly DiscountStrategy discountStrategy;
    private readonly List<ShoppingObserver> observers = new List<ShoppingObserver>();
    private readonly object sync = new object();

    public ShoppingService(DiscountStrategy discountStrategy)
    {
        this.discountStrategy = discountStrategy;
    }

    public void AddProduct(Product product) { products[product.ProductId] = product; }
    public void AddObserver(ShoppingObserver observer) { observers.Add(observer); }

    public Reservation ReserveItem(string productId, int quantity, int currentTime, ShoppingIdFactory factory)
    {
        lock (sync)
        {
            Product product = products[productId];
            if (product.AvailableStock < quantity)
            {
                foreach (ShoppingObserver obs in observers) obs.OnReservationRejected(productId, "Out of stock");
                throw new OutOfStockException("Not enough stock for " + productId);
            }
            product.DecreaseStock(quantity);
            string reservationId = factory.NextReservationId();
            Reservation reservation = new Reservation(reservationId, productId, quantity, currentTime + ReservationWindow);
            reservations[reservationId] = reservation;
            foreach (ShoppingObserver obs in observers) obs.OnReservationCreated(reservation);
            return reservation;
        }
    }

    public Order Checkout(string userId, List<string> reservationIds, string couponCode, int currentTime, ShoppingIdFactory factory)
    {
        lock (sync)
        {
            double subtotal = 0.0;
            foreach (string reservationId in reservationIds)
            {
                Reservation reservation;
                if (!reservations.TryGetValue(reservationId, out reservation))
                {
                    throw new InvalidReservationException("Unknown reservation: " + reservationId);
                }
                if (currentTime >= reservation.ExpiresAt)
                {
                    Product expiredProduct = products[reservation.ProductId];
                    expiredProduct.IncreaseStock(reservation.Quantity);
                    reservation.Status = ReservationStatus.EXPIRED;
                    foreach (ShoppingObserver obs in observers) obs.OnReservationExpired(reservation);
                    throw new ReservationExpiredException("Reservation " + reservationId + " has expired");
                }
                Product product = products[reservation.ProductId];
                subtotal += product.Price * reservation.Quantity;
            }
            double discount = discountStrategy.DiscountPercent(couponCode);
            double total = subtotal * (1.0 - discount);
            foreach (string reservationId in reservationIds)
            {
                reservations[reservationId].Status = ReservationStatus.CONFIRMED;
            }
            string orderId = factory.NextOrderId();
            Order order = new Order(orderId, userId, total);
            foreach (ShoppingObserver obs in observers) obs.OnOrderConfirmed(order);
            return order;
        }
    }

    public void ExpireReservations(int currentTime)
    {
        lock (sync)
        {
            foreach (Reservation reservation in reservations.Values)
            {
                if (reservation.Status == ReservationStatus.ACTIVE && currentTime >= reservation.ExpiresAt)
                {
                    Product product = products[reservation.ProductId];
                    product.IncreaseStock(reservation.Quantity);
                    reservation.Status = ReservationStatus.EXPIRED;
                    foreach (ShoppingObserver obs in observers) obs.OnReservationExpired(reservation);
                }
            }
        }
    }
}
```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/shopping/
  Product.java
  ReservationStatus.java
  Reservation.java
  Order.java
  ShoppingIdFactory.java
  DiscountStrategy.java
  PercentageDiscountStrategy.java
  ShoppingObserver.java
  ConsoleShoppingObserver.java
  ShoppingService.java
  exceptions/
    OutOfStockException.java
    ReservationExpiredException.java
    InvalidReservationException.java
  Main.java
```

**python**

```python
shopping/
  __init__.py
  product.py
  reservation.py
  order.py
  shopping_id_factory.py
  discount_strategy.py
  shopping_observer.py
  exceptions.py
  shopping_service.py
  main.py
```

**cpp**

```cpp
shopping/
  include/
    Product.h
    Reservation.h
    Order.h
    ShoppingIdFactory.h
    DiscountStrategy.h
    ShoppingObserver.h
    Exceptions.h
    ShoppingService.h
  src/
    ShoppingIdFactory.cpp
    PercentageDiscountStrategy.cpp
    ShoppingService.cpp
    main.cpp
```

**csharp**

```csharp
shopping/
  Product.cs
  Reservation.cs
  Order.cs
  ShoppingIdFactory.cs
  DiscountStrategy.cs
  ShoppingObserver.cs
  Exceptions.cs
  ShoppingService.cs
  Program.cs
```

**go**

```go
shopping/
  product.go
  reservation.go
  order.go
  shopping_id_factory.go
  discount_strategy.go
  shopping_observer.go
  exceptions.go
  shopping_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/main/java/shopping/
              Product.java
              ReservationStatus.java
              Reservation.java
              Order.java
              ShoppingIdFactory.java
              DiscountStrategy.java
              PercentageDiscountStrategy.java
              ShoppingObserver.java
              ConsoleShoppingObserver.java
              ShoppingService.java
              exceptions/
                OutOfStockException.java
                ReservationExpiredException.java
                InvalidReservationException.java
              Main.java
            """;
        System.out.print(tree);
    }
}
```

---

## Interview Discussion Points

- Why release stock immediately when a lazy check at checkout finds an expired reservation, rather than waiting for the next background sweep? Because the buyer is actively interacting with the system right then, and releasing eagerly means the very next buyer who checks stock sees an accurate, up-to-date number instead of a briefly stale one.
- Why check expiry with a strict less-than comparison rather than less-than-or-equal? So the exact expiry timestamp itself is treated as the first invalid moment, an explicit, defensible convention rather than an off-by-one accident.
- How would you extend this to support explicit cancellation? Add a cancelReservation method that reuses the exact same stock-release code path as expiry, just triggered by the buyer instead of a timeout.

---

## Trade-offs & Alternative Designs

- **Temporary time-bounded holds vs permanent locks:** a temporary hold protects against overselling during an active checkout without permanently tying up inventory for an abandoned cart, at the cost of needing both a lazy and an eager expiry mechanism to guarantee it is always eventually released.
- **Lazy plus eager expiry vs eager-only:** checking expiry lazily at checkout time gives an immediately accurate answer to the one buyer actively interacting with the system, while the eager background sweep guarantees release even for reservations nobody ever touches again; eager-only would leave abandoned holds stale until the next sweep runs.
- **Flat percentage coupon lookup vs a rules engine:** a flat lookup is simple to implement and test, at the cost of not supporting more sophisticated promotions (tiered discounts, minimum cart value, expiration dates on coupons themselves) that a real storefront would eventually need.

---

## Production Considerations & Best Practices

- Persist products, reservations, and orders in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit reservation/order/expiry events to a message queue so downstream systems (inventory alerts, cart abandonment emails, analytics) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to checkout so retried network requests cannot create duplicate orders.
- Expose metrics on reservation expiry rate per product, which reveals how often buyers abandon checkout and could inform UX changes to the checkout flow itself.
