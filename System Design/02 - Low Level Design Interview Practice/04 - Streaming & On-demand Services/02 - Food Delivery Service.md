# Food Delivery Service

*Low Level Design Interview Practice › Streaming & On-demand Services*

Difficulty: **N/A** · Asked: **High** · Companies: Swiggy, Zomato, DoorDash, Uber Eats · Full Access

Source: https://algorithmxlr8.io/lld-problems/food-delivery-service

## Content

## 1. Problem Statement

Design the core dispatch engine behind a **food delivery service** (the kind that powers Swiggy or DoorDash style delivery matching). The distinguishing challenge is **capacity-aware batched dispatch**: a delivery partner is not limited to one order at a time, they can carry several orders concurrently up to a fixed capacity, and the system must always assign a new order to the **nearest partner that still has room**, not simply the nearest partner overall.- **Actors:** Customer (places orders), DeliveryDispatchService (the core orchestrator).
- **Scope:** restaurants, delivery partners with a capacity limit, nearest-available-partner dispatch, and the full order lifecycle through delivery.

The distinguishing mechanic is capacity-aware dispatch: the nearest partner is chosen only among those with spare capacity, letting one partner carry multiple orders as a batch, and completing a delivery frees that partner's capacity for the next dispatch.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Place an order:** a customer orders from a restaurant, to be delivered to their location.
- **Dispatch an order:** assign the order to the nearest delivery partner that still has spare capacity.
- **Batch orders:** a delivery partner may carry more than one order at a time, up to their capacity.
- **Track the order lifecycle:** an order moves through placed, assigned, picked up, and delivered.
- **Free capacity on delivery:** completing a delivery reduces that partner's current load, making them eligible for a new dispatch again.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/food-delivery-service/1784924894447-825749604.png)

- **Scalability:** supporting thousands of concurrent orders and partners must not require touching existing dispatch logic.
- **Extensibility:** a new dispatch algorithm (route-optimized, surge-aware) should plug in without rewriting the service.
- **Maintainability:** dispatch rules, notification, and id creation are isolated in their own classes.
- **Performance:** finding the nearest available partner is proportional to the number of partners currently tracked.
- **Thread safety:** two orders dispatched to the same partner concurrently must never both slip past that partner's capacity check.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should distance be computed as straight-line (as the crow flies) or actual road-network travel distance?
- Can a partner reject an assigned order, and if so, how should the system react?
- Should batched orders be constrained to restaurants near each other, or is any combination under capacity acceptable?
- Is there a maximum wait time before a stuck, undispatched order should be escalated or refunded?
- Should partner capacity vary by vehicle type (bicycle versus car), or is it a fixed constant for this design?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Distance is computed as straight-line Euclidean distance on a flat coordinate plane, a simplification versus real road-network routing.
- A partner cannot reject an assigned order in this design; order reassignment is noted as a follow-up.
- Any combination of orders can batch onto the same partner as long as capacity allows, with no proximity constraint between the batched restaurants themselves.
- Partner capacity is a fixed constant per partner, set at partner registration time.
- A dispatch that finds no partner with spare capacity fails immediately rather than queuing for a retry.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/food-delivery-service/1784924895883-600796775.png)

- **Restaurant:** a location that prepares orders.
- **DeliveryPartner:** a courier with a location, a capacity, and a current load.
- **Order:** one delivery request, tracking its restaurant, assigned partner, and lifecycle status.
- **Customer:** the destination of a delivery.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/food-delivery-service/1784924897295-298172358.png)

- **Restaurant to Order** is one-to-many.
- **DeliveryPartner to Order** is one-to-many, bounded by the partner's capacity at any given moment.
- **Order to Customer** is many-to-one, a customer can place many orders over time.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/food-delivery-service/1784924909413-219058101.png)

---

## 9. Design Patterns Used

Three patterns keep dispatch rules, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Dispatch Rules)

**Why needed:** how a partner is chosen for an order is exactly the kind of decision a real business would want to tune over time, starting simple and evolving toward smarter routing.

![](../images/food-delivery-service/1784924898706-453802661.png)

**Why it is the best fit:** a future route-optimized or surge-aware dispatch algorithm is a new strategy implementation, with zero changes to the core assignment logic in DeliveryDispatchService. **What it solves:** it isolates partner-selection rules from the shared, stable assignment and lifecycle-tracking algorithm.

### 9.2 Observer Pattern (Notifications)

**Why needed:** a partner being assigned, a dispatch failing, or an order being delivered are all events a real delivery app would want to react to (customer notifications, partner apps, analytics).

![](../images/food-delivery-service/1784924900196-195824628.png)

**Why it is the best fit:** DeliveryDispatchService does not need to know who is listening. **What it solves:** it decouples the core dispatch workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** order id generation should not be scattered across calling code.

![](../images/food-delivery-service/1784924901748-37289180.png)

**Why it is the best fit:** every order is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Restaurant:** attributes restaurantId, name, locationX, locationY; responsibility: represent one place orders are prepared.
- **DeliveryPartner:** attributes partnerId, name, locationX, locationY, capacity, currentLoad; responsibility: track one courier's location and current carrying load.
- **Order:** attributes orderId, restaurantId, customerName, destinationX, destinationY, assignedPartnerId, status; responsibility: represent one delivery request through its lifecycle.
- **DeliveryDispatchService:** the orchestrator; responsibility: dispatch orders, enforce capacity, and track lifecycle transitions.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/food-delivery-service/1784924903181-371137308.png)

- **DispatchStrategy:** findPartner(restaurant, partners): abstracts away exactly how a partner is selected for an order.
- **DeliveryObserver:** onPartnerAssigned / onDispatchFailed / onOrderDelivered: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **first assignment to an empty partner**, a **second order batching onto an already-loaded partner**, and **capacity being freed on delivery**.

### 12.1 First Assignment

![](../images/food-delivery-service/1784924911385-183179115.png)

### 12.2 Batching Onto a Loaded Partner

![](../images/food-delivery-service/1784924912997-517094204.png)

### 12.3 Capacity Freed On Delivery

![](../images/food-delivery-service/1784924914484-304628003.png)

---

## 13. Important Workflows

The **dispatch-then-lifecycle workflow**, alongside its failure branch, looks like this:

![](../images/food-delivery-service/1784924904656-450068372.png)

- **Happy path:** dispatch an order → a partner with spare capacity exists → the nearest such partner is chosen → assigned, load incremented → partner picks up, then delivers → load decremented.
- **Batching path:** dispatch a second order while the nearest partner still has spare capacity → it is assigned to the same partner, now carrying two orders at once.
- **Failure path:** dispatch an order → every partner is already at full capacity → dispatch fails without assigning anyone.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **dispatchOrder(orderId):** assigns the order to the nearest partner with spare capacity, or fails if none exists.
- **assignManually(orderId, partnerId):** directly assigns an order to a specific partner, still capacity-checked.
- **markPickedUp(orderId):** transitions an assigned order to picked up.
- **markDelivered(orderId):** transitions a picked-up order to delivered, freeing the partner's capacity.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/food-delivery-service/1784924906301-427089602.png)

- **NoPartnerAvailableException:** every registered partner is already at full capacity.
- **InvalidOrderStateException:** a lifecycle transition is attempted out of order, such as marking delivery before pickup.
- **PartnerCapacityExceededException:** a manual assignment targets a partner who is already full.

---

## 16. Concurrency Considerations

The **critical race** is two orders dispatched to the same partner at nearly the same moment.

![](../images/food-delivery-service/1784924907833-871255607.png)

Synchronizing the check-then-increment step per partner ensures two concurrent dispatches can never both read a load just below capacity and both proceed, which would otherwise let a partner exceed their capacity.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new dispatch algorithm (route-optimized batching, surge-aware pricing tie-in) is a new DispatchStrategy implementation.
- A new notification channel (customer push notification, partner app alert) is a new DeliveryObserver implementation.
- Partner rejection and reassignment can be added as a new lifecycle transition without touching the dispatch algorithm itself.
- Vehicle-type-based capacity can be layered on by deriving capacity from a partner attribute instead of a flat constant.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** DeliveryPartner tracks location and load, DispatchStrategy decides partner selection, DeliveryObserver reacts to events, each for one reason to change.
- **Open/Closed:** new dispatch algorithms or notification behavior extends via new classes, not edits to DeliveryDispatchService.
- **Liskov Substitution:** any DispatchStrategy or DeliveryObserver implementation can replace another without breaking the service.
- **Interface Segregation:** DeliveryObserver exposes only the three lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** DeliveryDispatchService depends on the DispatchStrategy and DeliveryObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A partner exactly at their capacity limit is correctly excluded from being chosen for a new dispatch, not just partners already over it.
- Delivering an order the moment a partner is at exactly zero remaining capacity immediately makes that partner eligible for the very next dispatch call.
- Two orders from different restaurants can legitimately batch onto the same partner, since this design places no proximity constraint on batched orders.
- A dispatch attempt when zero partners are registered at all fails the same way as when every partner is full, both reported as NoPartnerAvailableException.

---

## 20. Complexity Analysis

- **dispatchOrder:** O(p) where p is the number of registered partners, scanned to find the nearest one with spare capacity.
- **markPickedUp / markDelivered:** O(1).
- **Space:** O(restaurants + partners + orders) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/food-delivery-service/1784924915998-992146278.png)

- An index on DeliveryPartner(currentLoad, capacity) speeds up scanning for partners with spare capacity.
- Order stores both restaurantId and partnerId as foreign keys, capturing the full assignment relationship for one delivery.

---

## 22. Improvements & Follow-Up Questions

- Move from straight-line distance to real road-network travel time for partner selection.
- Support partner rejection with automatic reassignment to the next-nearest available partner.
- Add a proximity constraint between batched orders, so a partner is never asked to travel in two very different directions at once.
- In a distributed deployment, shard partner tracking by geographic region rather than scanning every partner for every dispatch.

---

## Complete Code Implementation

OrderStatus, Restaurant, DeliveryPartner, Order, and OrderIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderIdFactory factory = new OrderIdFactory();
        Restaurant restaurant = new Restaurant("R1", "Pizza Place", 0.0, 0.0);
        DeliveryPartner partner = new DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2);
        Order first = new Order(factory.nextOrderId(), restaurant.getRestaurantId(), "Alice", 3.0, 3.0);
        Order second = new Order(factory.nextOrderId(), restaurant.getRestaurantId(), "Bob", 4.0, 4.0);
        System.out.println("Order " + first.getOrderId() + " from " + first.getRestaurantId() + " is " + first.getStatus());
        System.out.println("Order " + second.getOrderId() + " from " + second.getRestaurantId() + " is " + second.getStatus());
        System.out.println("Partner " + partner.getPartnerId() + " has spare capacity: " + (partner.hasSpareCapacity() ? "yes" : "no"));
        partner.incrementLoad();
        first.setAssignedPartnerId(partner.getPartnerId());
        first.setStatus(OrderStatus.ASSIGNED);
        partner.incrementLoad();
        second.setAssignedPartnerId(partner.getPartnerId());
        second.setStatus(OrderStatus.ASSIGNED);
        System.out.println("Order " + first.getOrderId() + " assigned to " + first.getAssignedPartnerId() + " is " + first.getStatus());
        System.out.println("Partner load " + partner.getCurrentLoad() + "/" + partner.getCapacity() + ", spare capacity: " + (partner.hasSpareCapacity() ? "yes" : "no"));
        first.setStatus(OrderStatus.DELIVERED);
        partner.decrementLoad();
        System.out.println("Order " + first.getOrderId() + " is " + first.getStatus() + ", partner load " + partner.getCurrentLoad() + "/" + partner.getCapacity());
    }
}

// Lifecycle status of a single order.
enum OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED }

// A place that prepares orders, at a fixed location.
class Restaurant {
    private final String restaurantId; // unique id
    private final String name;           // display name
    private final double locationX;        // x coordinate
    private final double locationY;          // y coordinate

    public Restaurant(String restaurantId, String name, double locationX, double locationY) {
        this.restaurantId = restaurantId; // store id
        this.name = name;                   // store name
        this.locationX = locationX;           // store x
        this.locationY = locationY;             // store y
    }

    public String getRestaurantId() { return restaurantId; } // id getter
    public double getLocationX() { return locationX; }          // x getter
    public double getLocationY() { return locationY; }             // y getter
}

// A courier with a location, a capacity, and a current load.
class DeliveryPartner {
    private final String partnerId;   // unique id
    private final String name;          // display name
    private final double locationX;       // x coordinate
    private final double locationY;         // y coordinate
    private final int capacity;               // max concurrent orders this partner can carry
    private int currentLoad;                    // orders currently being carried

    public DeliveryPartner(String partnerId, String name, double locationX, double locationY, int capacity) {
        this.partnerId = partnerId; // store id
        this.name = name;             // store name
        this.locationX = locationX;    // store x
        this.locationY = locationY;      // store y
        this.capacity = capacity;          // store capacity
        this.currentLoad = 0;                // starts empty
    }

    public String getPartnerId() { return partnerId; }     // id getter
    public double getLocationX() { return locationX; }        // x getter
    public double getLocationY() { return locationY; }           // y getter
    public int getCapacity() { return capacity; }                   // capacity getter
    public int getCurrentLoad() { return currentLoad; }                // load getter
    public boolean hasSpareCapacity() { return currentLoad < capacity; } // true if room for one more
    public void incrementLoad() { currentLoad++; }                          // take on one more order
    public void decrementLoad() { currentLoad--; }                             // free up capacity after delivery
}

// One delivery request, tracking its restaurant, assigned partner, and lifecycle status.
class Order {
    private final String orderId;         // unique id, e.g. ORD1
    private final String restaurantId;       // which restaurant prepared it
    private final String customerName;         // who receives it
    private final double destinationX;            // x coordinate of the delivery address
    private final double destinationY;               // y coordinate of the delivery address
    private String assignedPartnerId;                   // which partner is carrying it, if any
    private OrderStatus status;                            // current lifecycle state

    public Order(String orderId, String restaurantId, String customerName, double destinationX, double destinationY) {
        this.orderId = orderId;             // store id
        this.restaurantId = restaurantId;     // store restaurant
        this.customerName = customerName;       // store customer
        this.destinationX = destinationX;         // store destination x
        this.destinationY = destinationY;           // store destination y
        this.status = OrderStatus.PLACED;             // starts placed, unassigned
    }

    public String getOrderId() { return orderId; }                            // id getter
    public String getRestaurantId() { return restaurantId; }                     // restaurant getter
    public String getAssignedPartnerId() { return assignedPartnerId; }             // assigned partner getter
    public void setAssignedPartnerId(String partnerId) { this.assignedPartnerId = partnerId; } // assign a partner
    public OrderStatus getStatus() { return status; }                                 // status getter
    public void setStatus(OrderStatus status) { this.status = status; }                  // status setter
}

// Creates sequential, correctly-prefixed ids for orders.
class OrderIdFactory {
    private int orderCounter = 0; // running id counter

    public String nextOrderId() {
        orderCounter++;               // bump id counter
        return "ORD" + orderCounter;    // e.g. ORD1
    }
}

```

**python**

```python
from enum import Enum

# Lifecycle status of a single order.
class OrderStatus(Enum):
    PLACED = "PLACED"
    ASSIGNED = "ASSIGNED"
    PICKED_UP = "PICKED_UP"
    DELIVERED = "DELIVERED"

# A place that prepares orders, at a fixed location.
class Restaurant:
    def __init__(self, restaurant_id, name, location_x, location_y):
        self.restaurant_id = restaurant_id  # unique id
        self.name = name                      # display name
        self.location_x = location_x            # x coordinate
        self.location_y = location_y              # y coordinate

# A courier with a location, a capacity, and a current load.
class DeliveryPartner:
    def __init__(self, partner_id, name, location_x, location_y, capacity):
        self.partner_id = partner_id  # unique id
        self.name = name                 # display name
        self.location_x = location_x       # x coordinate
        self.location_y = location_y         # y coordinate
        self.capacity = capacity               # max concurrent orders this partner can carry
        self.current_load = 0                    # starts empty

    def has_spare_capacity(self):
        return self.current_load < self.capacity  # true if room for one more

    def increment_load(self):
        self.current_load += 1  # take on one more order

    def decrement_load(self):
        self.current_load -= 1  # free up capacity after delivery

# One delivery request, tracking its restaurant, assigned partner, and lifecycle status.
class Order:
    def __init__(self, order_id, restaurant_id, customer_name, destination_x, destination_y):
        self.order_id = order_id              # unique id, e.g. ORD1
        self.restaurant_id = restaurant_id      # which restaurant prepared it
        self.customer_name = customer_name        # who receives it
        self.destination_x = destination_x          # x coordinate of the delivery address
        self.destination_y = destination_y            # y coordinate of the delivery address
        self.assigned_partner_id = None                 # which partner is carrying it, if any
        self.status = OrderStatus.PLACED                  # starts placed, unassigned

# Creates sequential, correctly-prefixed ids for orders.
class OrderIdFactory:
    def __init__(self):
        self.order_counter = 0  # running id counter

    def next_order_id(self):
        self.order_counter += 1  # bump id counter
        return f"ORD{self.order_counter}"  # e.g. ORD1


def main():
    factory = OrderIdFactory()
    restaurant = Restaurant("R1", "Pizza Place", 0.0, 0.0)
    partner = DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2)
    first = Order(factory.next_order_id(), restaurant.restaurant_id, "Alice", 3.0, 3.0)
    second = Order(factory.next_order_id(), restaurant.restaurant_id, "Bob", 4.0, 4.0)
    print(f"Order {first.order_id} from {first.restaurant_id} is {first.status.value}")
    print(f"Order {second.order_id} from {second.restaurant_id} is {second.status.value}")
    print(f"Partner {partner.partner_id} has spare capacity: {'yes' if partner.has_spare_capacity() else 'no'}")
    partner.increment_load()
    first.assigned_partner_id = partner.partner_id
    first.status = OrderStatus.ASSIGNED
    partner.increment_load()
    second.assigned_partner_id = partner.partner_id
    second.status = OrderStatus.ASSIGNED
    print(f"Order {first.order_id} assigned to {first.assigned_partner_id} is {first.status.value}")
    print(f"Partner load {partner.current_load}/{partner.capacity}, spare capacity: {'yes' if partner.has_spare_capacity() else 'no'}")
    first.status = OrderStatus.DELIVERED
    partner.decrement_load()
    print(f"Order {first.order_id} is {first.status.value}, partner load {partner.current_load}/{partner.capacity}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// Lifecycle status of a single order.
enum class OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED };

// A place that prepares orders, at a fixed location.
class Restaurant {
public:
    string restaurantId;  // unique id
    string name;             // display name
    double locationX;           // x coordinate
    double locationY;              // y coordinate

    Restaurant() : locationX(0.0), locationY(0.0) {}
    Restaurant(string id, string n, double x, double y) : restaurantId(id), name(n), locationX(x), locationY(y) {}
    // constructor stores id, name, and location
};

// A courier with a location, a capacity, and a current load.
class DeliveryPartner {
public:
    string partnerId;       // unique id
    string name;               // display name
    double locationX;             // x coordinate
    double locationY;                // y coordinate
    int capacity;                       // max concurrent orders this partner can carry
    int currentLoad;                       // orders currently being carried

    DeliveryPartner() : locationX(0.0), locationY(0.0), capacity(0), currentLoad(0) {}
    DeliveryPartner(string id, string n, double x, double y, int cap)
        : partnerId(id), name(n), locationX(x), locationY(y), capacity(cap), currentLoad(0) {}
    // constructor stores id, name, location, and capacity, starting with zero load

    bool hasSpareCapacity() { return currentLoad < capacity; } // true if room for one more
    void incrementLoad() { currentLoad++; }                       // take on one more order
    void decrementLoad() { currentLoad--; }                          // free up capacity after delivery
};

// One delivery request, tracking its restaurant, assigned partner, and lifecycle status.
class Order {
public:
    string orderId;              // unique id, e.g. ORD1
    string restaurantId;            // which restaurant prepared it
    string customerName;               // who receives it
    double destinationX;                  // x coordinate of the delivery address
    double destinationY;                     // y coordinate of the delivery address
    string assignedPartnerId;                   // which partner is carrying it, if any
    OrderStatus status;                            // current lifecycle state

    Order() : destinationX(0.0), destinationY(0.0), status(OrderStatus::PLACED) {}
    Order(string id, string restId, string customer, double destX, double destY)
        : orderId(id), restaurantId(restId), customerName(customer), destinationX(destX), destinationY(destY), status(OrderStatus::PLACED) {}
    // constructor stores every field and starts the order as PLACED
};

// Creates sequential, correctly-prefixed ids for orders.
class OrderIdFactory {
    int orderCounter = 0; // running id counter

public:
    string nextOrderId() {
        orderCounter++;                     // bump id counter
        return "ORD" + to_string(orderCounter); // e.g. ORD1
    }
};

string statusName(OrderStatus status) {
    switch (status) {
        case OrderStatus::PLACED: return "PLACED";
        case OrderStatus::ASSIGNED: return "ASSIGNED";
        case OrderStatus::PICKED_UP: return "PICKED_UP";
        default: return "DELIVERED";
    }
}

int main() {
    OrderIdFactory factory;
    Restaurant restaurant("R1", "Pizza Place", 0.0, 0.0);
    DeliveryPartner partner("P1", "Partner One", 2.0, 2.0, 2);
    Order first(factory.nextOrderId(), restaurant.restaurantId, "Alice", 3.0, 3.0);
    Order second(factory.nextOrderId(), restaurant.restaurantId, "Bob", 4.0, 4.0);
    cout << "Order " << first.orderId << " from " << first.restaurantId << " is " << statusName(first.status) << endl;
    cout << "Order " << second.orderId << " from " << second.restaurantId << " is " << statusName(second.status) << endl;
    cout << "Partner " << partner.partnerId << " has spare capacity: " << (partner.hasSpareCapacity() ? "yes" : "no") << endl;
    partner.incrementLoad();
    first.assignedPartnerId = partner.partnerId;
    first.status = OrderStatus::ASSIGNED;
    partner.incrementLoad();
    second.assignedPartnerId = partner.partnerId;
    second.status = OrderStatus::ASSIGNED;
    cout << "Order " << first.orderId << " assigned to " << first.assignedPartnerId << " is " << statusName(first.status) << endl;
    cout << "Partner load " << partner.currentLoad << "/" << partner.capacity << ", spare capacity: " << (partner.hasSpareCapacity() ? "yes" : "no") << endl;
    first.status = OrderStatus::DELIVERED;
    partner.decrementLoad();
    cout << "Order " << first.orderId << " is " << statusName(first.status) << ", partner load " << partner.currentLoad << "/" << partner.capacity << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        OrderIdFactory factory = new OrderIdFactory();
        Restaurant restaurant = new Restaurant("R1", "Pizza Place", 0.0, 0.0);
        DeliveryPartner partner = new DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2);
        Order first = new Order(factory.NextOrderId(), restaurant.RestaurantId, "Alice", 3.0, 3.0);
        Order second = new Order(factory.NextOrderId(), restaurant.RestaurantId, "Bob", 4.0, 4.0);
        Console.WriteLine("Order " + first.OrderId + " from " + first.RestaurantId + " is " + first.Status);
        Console.WriteLine("Order " + second.OrderId + " from " + second.RestaurantId + " is " + second.Status);
        Console.WriteLine("Partner " + partner.PartnerId + " has spare capacity: " + (partner.HasSpareCapacity() ? "yes" : "no"));
        partner.IncrementLoad();
        first.AssignedPartnerId = partner.PartnerId;
        first.Status = OrderStatus.ASSIGNED;
        partner.IncrementLoad();
        second.AssignedPartnerId = partner.PartnerId;
        second.Status = OrderStatus.ASSIGNED;
        Console.WriteLine("Order " + first.OrderId + " assigned to " + first.AssignedPartnerId + " is " + first.Status);
        Console.WriteLine("Partner load " + partner.CurrentLoad + "/" + partner.Capacity + ", spare capacity: " + (partner.HasSpareCapacity() ? "yes" : "no"));
        first.Status = OrderStatus.DELIVERED;
        partner.DecrementLoad();
        Console.WriteLine("Order " + first.OrderId + " is " + first.Status + ", partner load " + partner.CurrentLoad + "/" + partner.Capacity);
    }
}

enum OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED }

class Restaurant
{
    private readonly string restaurantId;
    private readonly string name;
    private readonly double locationX;
    private readonly double locationY;

    public Restaurant(string restaurantId, string name, double locationX, double locationY)
    {
        this.restaurantId = restaurantId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
    }

    public string RestaurantId { get { return restaurantId; } }
    public double LocationX { get { return locationX; } }
    public double LocationY { get { return locationY; } }
}

class DeliveryPartner
{
    private readonly string partnerId;
    private readonly string name;
    private readonly double locationX;
    private readonly double locationY;
    private readonly int capacity;
    private int currentLoad;

    public DeliveryPartner(string partnerId, string name, double locationX, double locationY, int capacity)
    {
        this.partnerId = partnerId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentLoad = 0;
    }

    public string PartnerId { get { return partnerId; } }
    public double LocationX { get { return locationX; } }
    public double LocationY { get { return locationY; } }
    public int Capacity { get { return capacity; } }
    public int CurrentLoad { get { return currentLoad; } }
    public bool HasSpareCapacity() { return currentLoad < capacity; }
    public void IncrementLoad() { currentLoad++; }
    public void DecrementLoad() { currentLoad--; }
}

class Order
{
    private readonly string orderId;
    private readonly string restaurantId;
    private readonly string customerName;
    private readonly double destinationX;
    private readonly double destinationY;

    public Order(string orderId, string restaurantId, string customerName, double destinationX, double destinationY)
    {
        this.orderId = orderId;
        this.restaurantId = restaurantId;
        this.customerName = customerName;
        this.destinationX = destinationX;
        this.destinationY = destinationY;
        Status = OrderStatus.PLACED;
    }

    public string OrderId { get { return orderId; } }
    public string RestaurantId { get { return restaurantId; } }
    public string AssignedPartnerId { get; set; }
    public OrderStatus Status { get; set; }
}

class OrderIdFactory
{
    private int orderCounter = 0;

    public string NextOrderId()
    {
        orderCounter++;
        return "ORD" + orderCounter;
    }
}

```

**go**

```go
package main

import "fmt"

type OrderStatus int

const (
	Placed OrderStatus = iota
	Assigned
	PickedUp
	Delivered
)

func (s OrderStatus) String() string {
	switch s {
	case Placed:
		return "PLACED"
	case Assigned:
		return "ASSIGNED"
	case PickedUp:
		return "PICKED_UP"
	default:
		return "DELIVERED"
	}
}

type Restaurant struct {
	restaurantID string
	name         string
	locationX    float64
	locationY    float64
}

func NewRestaurant(restaurantID, name string, locationX, locationY float64) *Restaurant {
	return &Restaurant{restaurantID: restaurantID, name: name, locationX: locationX, locationY: locationY}
}

func (r *Restaurant) RestaurantID() string { return r.restaurantID }
func (r *Restaurant) LocationX() float64   { return r.locationX }
func (r *Restaurant) LocationY() float64   { return r.locationY }

type DeliveryPartner struct {
	partnerID   string
	name        string
	locationX   float64
	locationY   float64
	capacity    int
	currentLoad int
}

func NewDeliveryPartner(partnerID, name string, locationX, locationY float64, capacity int) *DeliveryPartner {
	return &DeliveryPartner{partnerID: partnerID, name: name, locationX: locationX, locationY: locationY, capacity: capacity}
}

func (p *DeliveryPartner) PartnerID() string      { return p.partnerID }
func (p *DeliveryPartner) LocationX() float64     { return p.locationX }
func (p *DeliveryPartner) LocationY() float64     { return p.locationY }
func (p *DeliveryPartner) Capacity() int          { return p.capacity }
func (p *DeliveryPartner) CurrentLoad() int       { return p.currentLoad }
func (p *DeliveryPartner) HasSpareCapacity() bool { return p.currentLoad < p.capacity }
func (p *DeliveryPartner) IncrementLoad()         { p.currentLoad++ }
func (p *DeliveryPartner) DecrementLoad()         { p.currentLoad-- }

type Order struct {
	orderID           string
	restaurantID      string
	customerName      string
	destinationX      float64
	destinationY      float64
	assignedPartnerID string
	status            OrderStatus
}

func NewOrder(orderID, restaurantID, customerName string, destinationX, destinationY float64) *Order {
	return &Order{orderID: orderID, restaurantID: restaurantID, customerName: customerName, destinationX: destinationX, destinationY: destinationY, status: Placed}
}

func (o *Order) OrderID() string                       { return o.orderID }
func (o *Order) RestaurantID() string                  { return o.restaurantID }
func (o *Order) AssignedPartnerID() string             { return o.assignedPartnerID }
func (o *Order) SetAssignedPartnerID(partnerID string) { o.assignedPartnerID = partnerID }
func (o *Order) Status() OrderStatus                   { return o.status }
func (o *Order) SetStatus(status OrderStatus)          { o.status = status }

type OrderIDFactory struct {
	orderCounter int
}

func (f *OrderIDFactory) NextOrderID() string {
	f.orderCounter++
	return fmt.Sprintf("ORD%d", f.orderCounter)
}

func yesNo(b bool) string {
	if b {
		return "yes"
	}
	return "no"
}

func main() {
	factory := &OrderIDFactory{}
	restaurant := NewRestaurant("R1", "Pizza Place", 0.0, 0.0)
	partner := NewDeliveryPartner("P1", "Partner One", 2.0, 2.0, 2)
	first := NewOrder(factory.NextOrderID(), restaurant.RestaurantID(), "Alice", 3.0, 3.0)
	second := NewOrder(factory.NextOrderID(), restaurant.RestaurantID(), "Bob", 4.0, 4.0)
	fmt.Printf("Order %s from %s is %s\n", first.OrderID(), first.RestaurantID(), first.Status())
	fmt.Printf("Order %s from %s is %s\n", second.OrderID(), second.RestaurantID(), second.Status())
	fmt.Printf("Partner %s has spare capacity: %s\n", partner.PartnerID(), yesNo(partner.HasSpareCapacity()))
	partner.IncrementLoad()
	first.SetAssignedPartnerID(partner.PartnerID())
	first.SetStatus(Assigned)
	partner.IncrementLoad()
	second.SetAssignedPartnerID(partner.PartnerID())
	second.SetStatus(Assigned)
	fmt.Printf("Order %s assigned to %s is %s\n", first.OrderID(), first.AssignedPartnerID(), first.Status())
	fmt.Printf("Partner load %d/%d, spare capacity: %s\n", partner.CurrentLoad(), partner.Capacity(), yesNo(partner.HasSpareCapacity()))
	first.SetStatus(Delivered)
	partner.DecrementLoad()
	fmt.Printf("Order %s is %s, partner load %d/%d\n", first.OrderID(), first.Status(), partner.CurrentLoad(), partner.Capacity())
}

```

DispatchStrategy, NearestPartnerDispatchStrategy, DeliveryObserver and ConsoleDeliveryObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Restaurant restaurant = new Restaurant("R1", "Pizza Place", 0.0, 0.0);
        DeliveryPartner p1 = new DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2);
        DeliveryPartner p2 = new DeliveryPartner("P2", "Partner Two", 10.0, 10.0, 1);
        DeliveryPartner p3 = new DeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1);
        java.util.List<DeliveryPartner> partners = java.util.Arrays.asList(p1, p2, p3);
        DispatchStrategy strategy = new NearestPartnerDispatchStrategy();
        DeliveryObserver observer = new ConsoleDeliveryObserver();
        String[] orderIds = {"ORD1", "ORD2", "ORD3", "ORD4", "ORD5"};
        Order firstOrder = null;
        for (String orderId : orderIds) {
            Order order = new Order(orderId, "R1", "Customer", 3.0, 3.0);
            DeliveryPartner partner = strategy.findPartner(restaurant, partners);
            if (partner == null) {
                observer.onDispatchFailed(orderId, "No partner with spare capacity");
                continue;
            }
            partner.incrementLoad();
            order.setAssignedPartnerId(partner.getPartnerId());
            order.setStatus(OrderStatus.ASSIGNED);
            observer.onPartnerAssigned(order, partner);
            if (firstOrder == null) firstOrder = order;
        }
        firstOrder.setStatus(OrderStatus.DELIVERED);
        p3.decrementLoad();
        observer.onOrderDelivered(firstOrder);
        DeliveryPartner next = strategy.findPartner(restaurant, partners);
        System.out.println("Nearest partner with spare capacity now: " + next.getPartnerId());
    }
}

// Strategy interface: how a partner is chosen for an order.
interface DispatchStrategy {
    DeliveryPartner findPartner(Restaurant restaurant, java.util.Collection<DeliveryPartner> partners); // returns the chosen partner, or null if none qualifies
}

// Picks the closest partner to the restaurant among those with spare capacity.
class NearestPartnerDispatchStrategy implements DispatchStrategy {
    @Override
    public DeliveryPartner findPartner(Restaurant restaurant, java.util.Collection<DeliveryPartner> partners) {
        DeliveryPartner best = null;                                            // best candidate found so far
        double bestDistance = Double.MAX_VALUE;                                     // distance of the best candidate
        for (DeliveryPartner partner : partners) {                                    // scan every registered partner
            if (!partner.hasSpareCapacity()) continue;                                   // skip partners already full
            double dx = partner.getLocationX()-restaurant.getLocationX();                // x distance to the restaurant
            double dy = partner.getLocationY()-restaurant.getLocationY();                   // y distance to the restaurant
            double distance = Math.sqrt(dx * dx + dy * dy);                                     // straight line distance
            if (distance < bestDistance) {                                                        // closer than anything seen so far
                bestDistance = distance;                                                              // remember the new best distance
                best = partner;                                                                         // remember the new best partner
            }
        }
        return best; // the nearest partner with spare capacity, or null if none qualifies
    }
}

// Observer interface: reacts to dispatch lifecycle events.
interface DeliveryObserver {
    void onPartnerAssigned(Order order, DeliveryPartner partner);   // an order was successfully assigned
    void onDispatchFailed(String orderId, String reason);              // a dispatch attempt found no partner
    void onOrderDelivered(Order order);                                   // an order completed delivery
}

// Simple observer that prints events to the console.
class ConsoleDeliveryObserver implements DeliveryObserver {
    @Override
    public void onPartnerAssigned(Order order, DeliveryPartner partner) {
        System.out.println("Order " + order.getOrderId() + " assigned to " + partner.getPartnerId() + ", load now " + partner.getCurrentLoad());
    }

    @Override
    public void onDispatchFailed(String orderId, String reason) {
        System.out.println("Dispatch failed for " + orderId + ": " + reason);
    }

    @Override
    public void onOrderDelivered(Order order) {
        System.out.println("Order " + order.getOrderId() + " delivered");
    }
}

enum OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED }

class Restaurant {
    private final String restaurantId;
    private final String name;
    private final double locationX;
    private final double locationY;

    public Restaurant(String restaurantId, String name, double locationX, double locationY) {
        this.restaurantId = restaurantId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
    }

    public String getRestaurantId() { return restaurantId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
}

class DeliveryPartner {
    private final String partnerId;
    private final String name;
    private final double locationX;
    private final double locationY;
    private final int capacity;
    private int currentLoad;

    public DeliveryPartner(String partnerId, String name, double locationX, double locationY, int capacity) {
        this.partnerId = partnerId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentLoad = 0;
    }

    public String getPartnerId() { return partnerId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
    public int getCapacity() { return capacity; }
    public int getCurrentLoad() { return currentLoad; }
    public boolean hasSpareCapacity() { return currentLoad < capacity; }
    public void incrementLoad() { currentLoad++; }
    public void decrementLoad() { currentLoad--; }
}

class Order {
    private final String orderId;
    private final String restaurantId;
    private final String customerName;
    private final double destinationX;
    private final double destinationY;
    private String assignedPartnerId;
    private OrderStatus status;

    public Order(String orderId, String restaurantId, String customerName, double destinationX, double destinationY) {
        this.orderId = orderId;
        this.restaurantId = restaurantId;
        this.customerName = customerName;
        this.destinationX = destinationX;
        this.destinationY = destinationY;
        this.status = OrderStatus.PLACED;
    }

    public String getOrderId() { return orderId; }
    public String getRestaurantId() { return restaurantId; }
    public String getAssignedPartnerId() { return assignedPartnerId; }
    public void setAssignedPartnerId(String partnerId) { this.assignedPartnerId = partnerId; }
    public OrderStatus getStatus() { return status; }
    public void setStatus(OrderStatus status) { this.status = status; }
}

class OrderIdFactory {
    private int orderCounter = 0;

    public String nextOrderId() {
        orderCounter++;
        return "ORD" + orderCounter;
    }
}

```

**python**

```python
# Strategy interface: how a partner is chosen for an order.
class DispatchStrategy:
    def find_partner(self, restaurant, partners): raise NotImplementedError

# Picks the closest partner to the restaurant among those with spare capacity.
class NearestPartnerDispatchStrategy(DispatchStrategy):
    def find_partner(self, restaurant, partners):
        best = None                     # best candidate found so far
        best_distance = float("inf")      # distance of the best candidate
        for partner in partners:            # scan every registered partner
            if not partner.has_spare_capacity():
                continue  # skip partners already full
            dx = partner.location_x-restaurant.location_x  # x distance to the restaurant
            dy = partner.location_y-restaurant.location_y  # y distance to the restaurant
            distance = (dx * dx + dy * dy) ** 0.5  # straight line distance
            if distance < best_distance:  # closer than anything seen so far
                best_distance = distance  # remember the new best distance
                best = partner  # remember the new best partner
        return best  # the nearest partner with spare capacity, or None if none qualifies

# Observer interface: reacts to dispatch lifecycle events.
class DeliveryObserver:
    def on_partner_assigned(self, order, partner): raise NotImplementedError
    def on_dispatch_failed(self, order_id, reason): raise NotImplementedError
    def on_order_delivered(self, order): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleDeliveryObserver(DeliveryObserver):
    def on_partner_assigned(self, order, partner):
        print(f"Order {order.order_id} assigned to {partner.partner_id}, load now {partner.current_load}")

    def on_dispatch_failed(self, order_id, reason):
        print(f"Dispatch failed for {order_id}: {reason}")

    def on_order_delivered(self, order):
        print(f"Order {order.order_id} delivered")

class OrderStatus:
    PLACED = "PLACED"
    ASSIGNED = "ASSIGNED"
    PICKED_UP = "PICKED_UP"
    DELIVERED = "DELIVERED"

class Restaurant:
    def __init__(self, restaurant_id, name, location_x, location_y):
        self.restaurant_id = restaurant_id
        self.name = name
        self.location_x = location_x
        self.location_y = location_y

class DeliveryPartner:
    def __init__(self, partner_id, name, location_x, location_y, capacity):
        self.partner_id = partner_id
        self.name = name
        self.location_x = location_x
        self.location_y = location_y
        self.capacity = capacity
        self.current_load = 0

    def has_spare_capacity(self):
        return self.current_load < self.capacity

    def increment_load(self):
        self.current_load += 1

    def decrement_load(self):
        self.current_load -= 1

class Order:
    def __init__(self, order_id, restaurant_id, customer_name, destination_x, destination_y):
        self.order_id = order_id
        self.restaurant_id = restaurant_id
        self.customer_name = customer_name
        self.destination_x = destination_x
        self.destination_y = destination_y
        self.assigned_partner_id = None
        self.status = OrderStatus.PLACED

class OrderIdFactory:
    def __init__(self):
        self.order_counter = 0

    def next_order_id(self):
        self.order_counter += 1
        return f"ORD{self.order_counter}"

def main():
    restaurant = Restaurant("R1", "Pizza Place", 0.0, 0.0)
    p1 = DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2)
    p2 = DeliveryPartner("P2", "Partner Two", 10.0, 10.0, 1)
    p3 = DeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1)
    partners = [p1, p2, p3]
    strategy = NearestPartnerDispatchStrategy()
    observer = ConsoleDeliveryObserver()
    order_ids = ["ORD1", "ORD2", "ORD3", "ORD4", "ORD5"]
    first_order = None
    for order_id in order_ids:
        order = Order(order_id, "R1", "Customer", 3.0, 3.0)
        partner = strategy.find_partner(restaurant, partners)
        if partner is None:
            observer.on_dispatch_failed(order_id, "No partner with spare capacity")
            continue
        partner.increment_load()
        order.assigned_partner_id = partner.partner_id
        order.status = OrderStatus.ASSIGNED
        observer.on_partner_assigned(order, partner)
        if first_order is None:
            first_order = order
    first_order.status = OrderStatus.DELIVERED
    p3.decrement_load()
    observer.on_order_delivered(first_order)
    next_partner = strategy.find_partner(restaurant, partners)
    print(f"Nearest partner with spare capacity now: {next_partner.partner_id}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <cmath>
#include <iostream>
using namespace std;

enum class OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED };

class Restaurant {
public:
    string restaurantId;
    string name;
    double locationX;
    double locationY;

    Restaurant() : locationX(0.0), locationY(0.0) {}
    Restaurant(string id, string n, double x, double y) : restaurantId(id), name(n), locationX(x), locationY(y) {}
};

class DeliveryPartner {
public:
    string partnerId;
    string name;
    double locationX;
    double locationY;
    int capacity;
    int currentLoad;

    DeliveryPartner() : locationX(0.0), locationY(0.0), capacity(0), currentLoad(0) {}
    DeliveryPartner(string id, string n, double x, double y, int cap)
        : partnerId(id), name(n), locationX(x), locationY(y), capacity(cap), currentLoad(0) {}

    bool hasSpareCapacity() { return currentLoad < capacity; }
    void incrementLoad() { currentLoad++; }
    void decrementLoad() { currentLoad--; }
};

class Order {
public:
    string orderId;
    string restaurantId;
    string customerName;
    double destinationX;
    double destinationY;
    string assignedPartnerId;
    OrderStatus status;

    Order() : destinationX(0.0), destinationY(0.0), status(OrderStatus::PLACED) {}
    Order(string id, string restId, string customer, double destX, double destY)
        : orderId(id), restaurantId(restId), customerName(customer), destinationX(destX), destinationY(destY), status(OrderStatus::PLACED) {}
};

class OrderIdFactory {
    int orderCounter = 0;

public:
    string nextOrderId() {
        orderCounter++;
        return "ORD" + to_string(orderCounter);
    }
};

// Strategy interface: how a partner is chosen for an order.
class DispatchStrategy {
public:
    virtual DeliveryPartner* findPartner(Restaurant& restaurant, vector<DeliveryPartner*>& partners) = 0;
    virtual ~DispatchStrategy() {}
};

// Picks the closest partner to the restaurant among those with spare capacity.
class NearestPartnerDispatchStrategy : public DispatchStrategy {
public:
    DeliveryPartner* findPartner(Restaurant& restaurant, vector<DeliveryPartner*>& partners) override {
        DeliveryPartner* best = nullptr;                                          // best candidate found so far
        double bestDistance = 1e18;                                                  // distance of the best candidate
        for (auto* partner : partners) {                                               // scan every registered partner
            if (!partner->hasSpareCapacity()) continue;                                   // skip partners already full
            double dx = partner->locationX-restaurant.locationX;                          // x distance to the restaurant
            double dy = partner->locationY-restaurant.locationY;                             // y distance to the restaurant
            double distance = sqrt(dx * dx + dy * dy);                                           // straight line distance
            if (distance < bestDistance) {                                                          // closer than anything seen so far
                bestDistance = distance;                                                                // remember the new best distance
                best = partner;                                                                           // remember the new best partner
            }
        }
        return best; // the nearest partner with spare capacity, or nullptr if none qualifies
    }
};

// Observer interface: reacts to dispatch lifecycle events.
class DeliveryObserver {
public:
    virtual void onPartnerAssigned(const Order& order, const DeliveryPartner& partner) = 0;
    virtual void onDispatchFailed(const string& orderId, const string& reason) = 0;
    virtual void onOrderDelivered(const Order& order) = 0;
    virtual ~DeliveryObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleDeliveryObserver : public DeliveryObserver {
public:
    void onPartnerAssigned(const Order& order, const DeliveryPartner& partner) override {
        cout << "Order " << order.orderId << " assigned to " << partner.partnerId << ", load now " << partner.currentLoad << endl;
    }
    void onDispatchFailed(const string& orderId, const string& reason) override {
        cout << "Dispatch failed for " << orderId << ": " << reason << endl;
    }
    void onOrderDelivered(const Order& order) override {
        cout << "Order " << order.orderId << " delivered" << endl;
    }
};

int main() {
    Restaurant restaurant("R1", "Pizza Place", 0.0, 0.0);
    DeliveryPartner p1("P1", "Partner One", 2.0, 2.0, 2);
    DeliveryPartner p2("P2", "Partner Two", 10.0, 10.0, 1);
    DeliveryPartner p3("P3", "Partner Three", 1.0, 1.0, 1);
    vector<DeliveryPartner*> partners = {&p1, &p2, &p3};
    NearestPartnerDispatchStrategy nearest;
    ConsoleDeliveryObserver console;
    DispatchStrategy& strategy = nearest;
    DeliveryObserver& observer = console;
    vector<string> orderIds = {"ORD1", "ORD2", "ORD3", "ORD4", "ORD5"};
    vector<Order> assigned;
    for (const string& orderId : orderIds) {
        Order order(orderId, "R1", "Customer", 3.0, 3.0);
        DeliveryPartner* partner = strategy.findPartner(restaurant, partners);
        if (partner == nullptr) {
            observer.onDispatchFailed(orderId, "No partner with spare capacity");
            continue;
        }
        partner->incrementLoad();
        order.assignedPartnerId = partner->partnerId;
        order.status = OrderStatus::ASSIGNED;
        observer.onPartnerAssigned(order, *partner);
        assigned.push_back(order);
    }
    Order& firstOrder = assigned.front();
    firstOrder.status = OrderStatus::DELIVERED;
    p3.decrementLoad();
    observer.onOrderDelivered(firstOrder);
    DeliveryPartner* next = strategy.findPartner(restaurant, partners);
    cout << "Nearest partner with spare capacity now: " << next->partnerId << endl;
    return 0;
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
        Restaurant restaurant = new Restaurant("R1", "Pizza Place", 0.0, 0.0);
        DeliveryPartner p1 = new DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2);
        DeliveryPartner p2 = new DeliveryPartner("P2", "Partner Two", 10.0, 10.0, 1);
        DeliveryPartner p3 = new DeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1);
        List<DeliveryPartner> partners = new List<DeliveryPartner> { p1, p2, p3 };
        IDispatchStrategy strategy = new NearestPartnerDispatchStrategy();
        IDeliveryObserver observer = new ConsoleDeliveryObserver();
        string[] orderIds = { "ORD1", "ORD2", "ORD3", "ORD4", "ORD5" };
        Order firstOrder = null;
        foreach (string orderId in orderIds)
        {
            Order order = new Order(orderId, "R1", "Customer", 3.0, 3.0);
            DeliveryPartner partner = strategy.FindPartner(restaurant, partners);
            if (partner == null)
            {
                observer.OnDispatchFailed(orderId, "No partner with spare capacity");
                continue;
            }
            partner.IncrementLoad();
            order.AssignedPartnerId = partner.PartnerId;
            order.Status = OrderStatus.ASSIGNED;
            observer.OnPartnerAssigned(order, partner);
            if (firstOrder == null) firstOrder = order;
        }
        firstOrder.Status = OrderStatus.DELIVERED;
        p3.DecrementLoad();
        observer.OnOrderDelivered(firstOrder);
        DeliveryPartner next = strategy.FindPartner(restaurant, partners);
        Console.WriteLine("Nearest partner with spare capacity now: " + next.PartnerId);
    }
}

interface IDispatchStrategy
{
    DeliveryPartner FindPartner(Restaurant restaurant, IEnumerable<DeliveryPartner> partners);
}

class NearestPartnerDispatchStrategy : IDispatchStrategy
{
    public DeliveryPartner FindPartner(Restaurant restaurant, IEnumerable<DeliveryPartner> partners)
    {
        DeliveryPartner best = null;
        double bestDistance = double.MaxValue;
        foreach (DeliveryPartner partner in partners)
        {
            if (!partner.HasSpareCapacity()) continue;
            double dx = partner.LocationX - restaurant.LocationX;
            double dy = partner.LocationY - restaurant.LocationY;
            double distance = Math.Sqrt(dx * dx + dy * dy);
            if (distance < bestDistance)
            {
                bestDistance = distance;
                best = partner;
            }
        }
        return best;
    }
}

interface IDeliveryObserver
{
    void OnPartnerAssigned(Order order, DeliveryPartner partner);
    void OnDispatchFailed(string orderId, string reason);
    void OnOrderDelivered(Order order);
}

class ConsoleDeliveryObserver : IDeliveryObserver
{
    public void OnPartnerAssigned(Order order, DeliveryPartner partner)
    {
        Console.WriteLine("Order " + order.OrderId + " assigned to " + partner.PartnerId + ", load now " + partner.CurrentLoad);
    }

    public void OnDispatchFailed(string orderId, string reason)
    {
        Console.WriteLine("Dispatch failed for " + orderId + ": " + reason);
    }

    public void OnOrderDelivered(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " delivered");
    }
}

enum OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED }

class Restaurant
{
    private readonly string restaurantId;
    private readonly string name;
    private readonly double locationX;
    private readonly double locationY;

    public Restaurant(string restaurantId, string name, double locationX, double locationY)
    {
        this.restaurantId = restaurantId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
    }

    public string RestaurantId { get { return restaurantId; } }
    public double LocationX { get { return locationX; } }
    public double LocationY { get { return locationY; } }
}

class DeliveryPartner
{
    private readonly string partnerId;
    private readonly string name;
    private readonly double locationX;
    private readonly double locationY;
    private readonly int capacity;
    private int currentLoad;

    public DeliveryPartner(string partnerId, string name, double locationX, double locationY, int capacity)
    {
        this.partnerId = partnerId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentLoad = 0;
    }

    public string PartnerId { get { return partnerId; } }
    public double LocationX { get { return locationX; } }
    public double LocationY { get { return locationY; } }
    public int Capacity { get { return capacity; } }
    public int CurrentLoad { get { return currentLoad; } }
    public bool HasSpareCapacity() { return currentLoad < capacity; }
    public void IncrementLoad() { currentLoad++; }
    public void DecrementLoad() { currentLoad--; }
}

class Order
{
    private readonly string orderId;
    private readonly string restaurantId;
    private readonly string customerName;
    private readonly double destinationX;
    private readonly double destinationY;

    public Order(string orderId, string restaurantId, string customerName, double destinationX, double destinationY)
    {
        this.orderId = orderId;
        this.restaurantId = restaurantId;
        this.customerName = customerName;
        this.destinationX = destinationX;
        this.destinationY = destinationY;
        Status = OrderStatus.PLACED;
    }

    public string OrderId { get { return orderId; } }
    public string RestaurantId { get { return restaurantId; } }
    public string AssignedPartnerId { get; set; }
    public OrderStatus Status { get; set; }
}

class OrderIdFactory
{
    private int orderCounter = 0;

    public string NextOrderId()
    {
        orderCounter++;
        return "ORD" + orderCounter;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

type DispatchStrategy interface {
	FindPartner(restaurant *Restaurant, partners []*DeliveryPartner) *DeliveryPartner
}

type NearestPartnerDispatchStrategy struct{}

func (s *NearestPartnerDispatchStrategy) FindPartner(restaurant *Restaurant, partners []*DeliveryPartner) *DeliveryPartner {
	var best *DeliveryPartner
	bestDistance := math.MaxFloat64
	for _, partner := range partners {
		if !partner.HasSpareCapacity() {
			continue
		}
		dx := partner.LocationX() - restaurant.LocationX()
		dy := partner.LocationY() - restaurant.LocationY()
		distance := math.Sqrt(dx*dx + dy*dy)
		if distance < bestDistance {
			bestDistance = distance
			best = partner
		}
	}
	return best
}

type DeliveryObserver interface {
	OnPartnerAssigned(order *Order, partner *DeliveryPartner)
	OnDispatchFailed(orderID string, reason string)
	OnOrderDelivered(order *Order)
}

type ConsoleDeliveryObserver struct{}

func (c *ConsoleDeliveryObserver) OnPartnerAssigned(order *Order, partner *DeliveryPartner) {
	fmt.Printf("Order %s assigned to %s, load now %d\n", order.OrderID(), partner.PartnerID(), partner.CurrentLoad())
}

func (c *ConsoleDeliveryObserver) OnDispatchFailed(orderID string, reason string) {
	fmt.Printf("Dispatch failed for %s: %s\n", orderID, reason)
}

func (c *ConsoleDeliveryObserver) OnOrderDelivered(order *Order) {
	fmt.Printf("Order %s delivered\n", order.OrderID())
}

type OrderStatus int

const (
	Placed OrderStatus = iota
	Assigned
	PickedUp
	Delivered
)

func (s OrderStatus) String() string {
	switch s {
	case Placed:
		return "PLACED"
	case Assigned:
		return "ASSIGNED"
	case PickedUp:
		return "PICKED_UP"
	default:
		return "DELIVERED"
	}
}

type Restaurant struct {
	restaurantID string
	name         string
	locationX    float64
	locationY    float64
}

func NewRestaurant(restaurantID, name string, locationX, locationY float64) *Restaurant {
	return &Restaurant{restaurantID: restaurantID, name: name, locationX: locationX, locationY: locationY}
}

func (r *Restaurant) RestaurantID() string { return r.restaurantID }
func (r *Restaurant) LocationX() float64   { return r.locationX }
func (r *Restaurant) LocationY() float64   { return r.locationY }

type DeliveryPartner struct {
	partnerID   string
	name        string
	locationX   float64
	locationY   float64
	capacity    int
	currentLoad int
}

func NewDeliveryPartner(partnerID, name string, locationX, locationY float64, capacity int) *DeliveryPartner {
	return &DeliveryPartner{partnerID: partnerID, name: name, locationX: locationX, locationY: locationY, capacity: capacity}
}

func (p *DeliveryPartner) PartnerID() string      { return p.partnerID }
func (p *DeliveryPartner) LocationX() float64     { return p.locationX }
func (p *DeliveryPartner) LocationY() float64     { return p.locationY }
func (p *DeliveryPartner) Capacity() int          { return p.capacity }
func (p *DeliveryPartner) CurrentLoad() int       { return p.currentLoad }
func (p *DeliveryPartner) HasSpareCapacity() bool { return p.currentLoad < p.capacity }
func (p *DeliveryPartner) IncrementLoad()         { p.currentLoad++ }
func (p *DeliveryPartner) DecrementLoad()         { p.currentLoad-- }

type Order struct {
	orderID           string
	restaurantID      string
	customerName      string
	destinationX      float64
	destinationY      float64
	assignedPartnerID string
	status            OrderStatus
}

func NewOrder(orderID, restaurantID, customerName string, destinationX, destinationY float64) *Order {
	return &Order{orderID: orderID, restaurantID: restaurantID, customerName: customerName, destinationX: destinationX, destinationY: destinationY, status: Placed}
}

func (o *Order) OrderID() string                       { return o.orderID }
func (o *Order) RestaurantID() string                  { return o.restaurantID }
func (o *Order) AssignedPartnerID() string             { return o.assignedPartnerID }
func (o *Order) SetAssignedPartnerID(partnerID string) { o.assignedPartnerID = partnerID }
func (o *Order) Status() OrderStatus                   { return o.status }
func (o *Order) SetStatus(status OrderStatus)          { o.status = status }

type OrderIDFactory struct {
	orderCounter int
}

func (f *OrderIDFactory) NextOrderID() string {
	f.orderCounter++
	return fmt.Sprintf("ORD%d", f.orderCounter)
}

func main() {
	restaurant := NewRestaurant("R1", "Pizza Place", 0.0, 0.0)
	p1 := NewDeliveryPartner("P1", "Partner One", 2.0, 2.0, 2)
	p2 := NewDeliveryPartner("P2", "Partner Two", 10.0, 10.0, 1)
	p3 := NewDeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1)
	partners := []*DeliveryPartner{p1, p2, p3}
	var strategy DispatchStrategy = &NearestPartnerDispatchStrategy{}
	var observer DeliveryObserver = &ConsoleDeliveryObserver{}
	orderIDs := []string{"ORD1", "ORD2", "ORD3", "ORD4", "ORD5"}
	var firstOrder *Order
	for _, orderID := range orderIDs {
		order := NewOrder(orderID, "R1", "Customer", 3.0, 3.0)
		partner := strategy.FindPartner(restaurant, partners)
		if partner == nil {
			observer.OnDispatchFailed(orderID, "No partner with spare capacity")
			continue
		}
		partner.IncrementLoad()
		order.SetAssignedPartnerID(partner.PartnerID())
		order.SetStatus(Assigned)
		observer.OnPartnerAssigned(order, partner)
		if firstOrder == nil {
			firstOrder = order
		}
	}
	firstOrder.SetStatus(Delivered)
	p3.DecrementLoad()
	observer.OnOrderDelivered(firstOrder)
	next := strategy.FindPartner(restaurant, partners)
	fmt.Println("Nearest partner with spare capacity now: " + next.PartnerID())
}

```

DeliveryDispatchService, including the auto-dispatch, manual assignment, and lifecycle transition logic:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        DeliveryDispatchService service = new DeliveryDispatchService(new NearestPartnerDispatchStrategy());
        service.addObserver(new ConsoleDeliveryObserver());
        service.addRestaurant(new Restaurant("R1", "Pizza Place", 0.0, 0.0));
        service.addPartner(new DeliveryPartner("P1", "Partner One", 2.0, 2.0, 1));
        service.addPartner(new DeliveryPartner("P2", "Partner Two", 5.0, 5.0, 1));
        service.placeOrder(new Order("ORD1", "R1", "Alice", 3.0, 3.0));
        service.placeOrder(new Order("ORD2", "R1", "Bob", 4.0, 4.0));
        service.placeOrder(new Order("ORD3", "R1", "Carol", 6.0, 6.0));

        service.dispatchOrder("ORD1");
        service.assignManually("ORD2", "P2");

        try {
            service.assignManually("ORD3", "P1");
        } catch (PartnerCapacityExceededException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            service.dispatchOrder("ORD3");
        } catch (NoPartnerAvailableException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            service.markDelivered("ORD1");
        } catch (InvalidOrderStateException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.markPickedUp("ORD1");
        service.markDelivered("ORD1");

        try {
            service.markPickedUp("ORD1");
        } catch (InvalidOrderStateException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        Order third = service.dispatchOrder("ORD3");
        System.out.println("Order " + third.getOrderId() + " is " + third.getStatus() + " with " + third.getAssignedPartnerId());
    }
}

// Custom exceptions for the realistic failure modes.
class NoPartnerAvailableException extends RuntimeException {
    public NoPartnerAvailableException(String msg) { super(msg); }
}
class InvalidOrderStateException extends RuntimeException {
    public InvalidOrderStateException(String msg) { super(msg); }
}
class PartnerCapacityExceededException extends RuntimeException {
    public PartnerCapacityExceededException(String msg) { super(msg); }
}

// The core dispatch engine tying every piece together.
class DeliveryDispatchService {
    private final java.util.Map<String, Restaurant> restaurants = new java.util.HashMap<>();          // restaurantId -> Restaurant
    private final java.util.Map<String, DeliveryPartner> partners = new java.util.HashMap<>();           // partnerId -> DeliveryPartner
    private final java.util.Map<String, Order> orders = new java.util.HashMap<>();                          // orderId -> Order
    private final DispatchStrategy strategy;                                                                   // how a partner is chosen
    private final java.util.List<DeliveryObserver> observers = new java.util.ArrayList<>();                       // listeners

    public DeliveryDispatchService(DispatchStrategy strategy) {
        this.strategy = strategy; // store the chosen dispatch algorithm
    }

    public void addRestaurant(Restaurant restaurant) { restaurants.put(restaurant.getRestaurantId(), restaurant); } // register a restaurant
    public void addPartner(DeliveryPartner partner) { partners.put(partner.getPartnerId(), partner); }                 // register a partner
    public void addObserver(DeliveryObserver observer) { observers.add(observer); }                                       // register a listener
    public Order placeOrder(Order order) { orders.put(order.getOrderId(), order); return order; }                           // register a new order

    // Assigns an order to the nearest partner with spare capacity, using the configured dispatch strategy.
    public synchronized Order dispatchOrder(String orderId) {
        Order order = orders.get(orderId);                                            // the order to dispatch
        Restaurant restaurant = restaurants.get(order.getRestaurantId());                // where it is being prepared
        DeliveryPartner partner = strategy.findPartner(restaurant, partners.values());     // ask the strategy for a partner
        if (partner == null) {                                                               // nobody qualifies
            for (DeliveryObserver obs : observers) obs.onDispatchFailed(orderId, "No partner with spare capacity");
            throw new NoPartnerAvailableException("No partner available for order " + orderId);
        }
        partner.incrementLoad();                                                                // take on this order
        order.setAssignedPartnerId(partner.getPartnerId());                                        // record the assignment
        order.setStatus(OrderStatus.ASSIGNED);                                                        // advance the lifecycle
        for (DeliveryObserver obs : observers) obs.onPartnerAssigned(order, partner);                    // notify
        return order; // hand back the now-assigned order
    }

    // Directly assigns an order to a specific partner, still capacity-checked.
    public synchronized Order assignManually(String orderId, String partnerId) {
        Order order = orders.get(orderId);                                        // the order to assign
        DeliveryPartner partner = partners.get(partnerId);                           // the requested partner
        if (!partner.hasSpareCapacity()) {                                             // this partner cannot take more
            throw new PartnerCapacityExceededException("Partner " + partnerId + " is already at capacity");
        }
        partner.incrementLoad();                                                          // take on this order
        order.setAssignedPartnerId(partnerId);                                              // record the assignment
        order.setStatus(OrderStatus.ASSIGNED);                                                // advance the lifecycle
        for (DeliveryObserver obs : observers) obs.onPartnerAssigned(order, partner);            // notify
        return order; // hand back the now-assigned order
    }

    // Transitions an assigned order to picked up.
    public Order markPickedUp(String orderId) {
        Order order = orders.get(orderId);                                     // the order to advance
        if (order.getStatus() != OrderStatus.ASSIGNED) {                          // must currently be assigned
            throw new InvalidOrderStateException("Order " + orderId + " is not assigned, cannot be picked up");
        }
        order.setStatus(OrderStatus.PICKED_UP); // advance the lifecycle
        return order; // hand back the updated order
    }

    // Transitions a picked-up order to delivered, freeing the partner's capacity.
    public Order markDelivered(String orderId) {
        Order order = orders.get(orderId);                                        // the order to advance
        if (order.getStatus() != OrderStatus.PICKED_UP) {                            // must currently be picked up
            throw new InvalidOrderStateException("Order " + orderId + " is not picked up, cannot be delivered");
        }
        DeliveryPartner partner = partners.get(order.getAssignedPartnerId());           // the carrying partner
        partner.decrementLoad();                                                          // free up their capacity
        order.setStatus(OrderStatus.DELIVERED);                                             // advance the lifecycle
        for (DeliveryObserver obs : observers) obs.onOrderDelivered(order);                    // notify
        return order; // hand back the updated order
    }
}

enum OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED }

class Restaurant {
    private final String restaurantId;
    private final String name;
    private final double locationX;
    private final double locationY;

    public Restaurant(String restaurantId, String name, double locationX, double locationY) {
        this.restaurantId = restaurantId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
    }

    public String getRestaurantId() { return restaurantId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
}

class DeliveryPartner {
    private final String partnerId;
    private final String name;
    private final double locationX;
    private final double locationY;
    private final int capacity;
    private int currentLoad;

    public DeliveryPartner(String partnerId, String name, double locationX, double locationY, int capacity) {
        this.partnerId = partnerId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentLoad = 0;
    }

    public String getPartnerId() { return partnerId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
    public int getCapacity() { return capacity; }
    public int getCurrentLoad() { return currentLoad; }
    public boolean hasSpareCapacity() { return currentLoad < capacity; }
    public void incrementLoad() { currentLoad++; }
    public void decrementLoad() { currentLoad--; }
}

class Order {
    private final String orderId;
    private final String restaurantId;
    private final String customerName;
    private final double destinationX;
    private final double destinationY;
    private String assignedPartnerId;
    private OrderStatus status;

    public Order(String orderId, String restaurantId, String customerName, double destinationX, double destinationY) {
        this.orderId = orderId;
        this.restaurantId = restaurantId;
        this.customerName = customerName;
        this.destinationX = destinationX;
        this.destinationY = destinationY;
        this.status = OrderStatus.PLACED;
    }

    public String getOrderId() { return orderId; }
    public String getRestaurantId() { return restaurantId; }
    public String getAssignedPartnerId() { return assignedPartnerId; }
    public void setAssignedPartnerId(String partnerId) { this.assignedPartnerId = partnerId; }
    public OrderStatus getStatus() { return status; }
    public void setStatus(OrderStatus status) { this.status = status; }
}

class OrderIdFactory {
    private int orderCounter = 0;

    public String nextOrderId() {
        orderCounter++;
        return "ORD" + orderCounter;
    }
}

interface DispatchStrategy {
    DeliveryPartner findPartner(Restaurant restaurant, Collection<DeliveryPartner> partners);
}

class NearestPartnerDispatchStrategy implements DispatchStrategy {
    @Override
    public DeliveryPartner findPartner(Restaurant restaurant, Collection<DeliveryPartner> partners) {
        DeliveryPartner best = null;
        double bestDistance = Double.MAX_VALUE;
        for (DeliveryPartner partner : partners) {
            if (!partner.hasSpareCapacity()) continue;
            double dx = partner.getLocationX()-restaurant.getLocationX();
            double dy = partner.getLocationY()-restaurant.getLocationY();
            double distance = Math.sqrt(dx * dx + dy * dy);
            if (distance < bestDistance) {
                bestDistance = distance;
                best = partner;
            }
        }
        return best;
    }
}

interface DeliveryObserver {
    void onPartnerAssigned(Order order, DeliveryPartner partner);
    void onDispatchFailed(String orderId, String reason);
    void onOrderDelivered(Order order);
}

class ConsoleDeliveryObserver implements DeliveryObserver {
    @Override
    public void onPartnerAssigned(Order order, DeliveryPartner partner) {
        System.out.println("Order " + order.getOrderId() + " assigned to " + partner.getPartnerId() + ", load now " + partner.getCurrentLoad());
    }

    @Override
    public void onDispatchFailed(String orderId, String reason) {
        System.out.println("Dispatch failed for " + orderId + ": " + reason);
    }

    @Override
    public void onOrderDelivered(Order order) {
        System.out.println("Order " + order.getOrderId() + " delivered");
    }
}

```

**python**

```python
# Custom exceptions for the realistic failure modes.
class NoPartnerAvailableException(Exception): pass
class InvalidOrderStateException(Exception): pass
class PartnerCapacityExceededException(Exception): pass

# The core dispatch engine tying every piece together.
class DeliveryDispatchService:
    def __init__(self, strategy):
        self.restaurants = {}    # restaurantId -> Restaurant
        self.partners = {}         # partnerId -> DeliveryPartner
        self.orders = {}              # orderId -> Order
        self.strategy = strategy        # how a partner is chosen
        self.observers = []                # listeners

    def add_restaurant(self, restaurant):
        self.restaurants[restaurant.restaurant_id] = restaurant  # register a restaurant

    def add_partner(self, partner):
        self.partners[partner.partner_id] = partner  # register a partner

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def place_order(self, order):
        self.orders[order.order_id] = order  # register a new order
        return order

    def dispatch_order(self, order_id):
        order = self.orders[order_id]  # the order to dispatch
        restaurant = self.restaurants[order.restaurant_id]  # where it is being prepared
        partner = self.strategy.find_partner(restaurant, self.partners.values())  # ask the strategy for a partner
        if partner is None:  # nobody qualifies
            for obs in self.observers:
                obs.on_dispatch_failed(order_id, "No partner with spare capacity")
            raise NoPartnerAvailableException(f"No partner available for order {order_id}")
        partner.increment_load()  # take on this order
        order.assigned_partner_id = partner.partner_id  # record the assignment
        order.status = OrderStatus.ASSIGNED  # advance the lifecycle
        for obs in self.observers:
            obs.on_partner_assigned(order, partner)  # notify
        return order  # hand back the now-assigned order

    def assign_manually(self, order_id, partner_id):
        order = self.orders[order_id]  # the order to assign
        partner = self.partners[partner_id]  # the requested partner
        if not partner.has_spare_capacity():  # this partner cannot take more
            raise PartnerCapacityExceededException(f"Partner {partner_id} is already at capacity")
        partner.increment_load()  # take on this order
        order.assigned_partner_id = partner_id  # record the assignment
        order.status = OrderStatus.ASSIGNED  # advance the lifecycle
        for obs in self.observers:
            obs.on_partner_assigned(order, partner)  # notify
        return order  # hand back the now-assigned order

    def mark_picked_up(self, order_id):
        order = self.orders[order_id]  # the order to advance
        if order.status != OrderStatus.ASSIGNED:  # must currently be assigned
            raise InvalidOrderStateException(f"Order {order_id} is not assigned, cannot be picked up")
        order.status = OrderStatus.PICKED_UP  # advance the lifecycle
        return order  # hand back the updated order

    def mark_delivered(self, order_id):
        order = self.orders[order_id]  # the order to advance
        if order.status != OrderStatus.PICKED_UP:  # must currently be picked up
            raise InvalidOrderStateException(f"Order {order_id} is not picked up, cannot be delivered")
        partner = self.partners[order.assigned_partner_id]  # the carrying partner
        partner.decrement_load()  # free up their capacity
        order.status = OrderStatus.DELIVERED  # advance the lifecycle
        for obs in self.observers:
            obs.on_order_delivered(order)  # notify
        return order  # hand back the updated order

class OrderStatus:
    PLACED = "PLACED"
    ASSIGNED = "ASSIGNED"
    PICKED_UP = "PICKED_UP"
    DELIVERED = "DELIVERED"

class Restaurant:
    def __init__(self, restaurant_id, name, location_x, location_y):
        self.restaurant_id = restaurant_id
        self.name = name
        self.location_x = location_x
        self.location_y = location_y

class DeliveryPartner:
    def __init__(self, partner_id, name, location_x, location_y, capacity):
        self.partner_id = partner_id
        self.name = name
        self.location_x = location_x
        self.location_y = location_y
        self.capacity = capacity
        self.current_load = 0

    def has_spare_capacity(self):
        return self.current_load < self.capacity

    def increment_load(self):
        self.current_load += 1

    def decrement_load(self):
        self.current_load -= 1

class Order:
    def __init__(self, order_id, restaurant_id, customer_name, destination_x, destination_y):
        self.order_id = order_id
        self.restaurant_id = restaurant_id
        self.customer_name = customer_name
        self.destination_x = destination_x
        self.destination_y = destination_y
        self.assigned_partner_id = None
        self.status = OrderStatus.PLACED

class OrderIdFactory:
    def __init__(self):
        self.order_counter = 0

    def next_order_id(self):
        self.order_counter += 1
        return f"ORD{self.order_counter}"

class DispatchStrategy:
    def find_partner(self, restaurant, partners): raise NotImplementedError

class NearestPartnerDispatchStrategy(DispatchStrategy):
    def find_partner(self, restaurant, partners):
        best = None
        best_distance = float("inf")
        for partner in partners:
            if not partner.has_spare_capacity():
                continue
            dx = partner.location_x-restaurant.location_x
            dy = partner.location_y-restaurant.location_y
            distance = (dx * dx + dy * dy) ** 0.5
            if distance < best_distance:
                best_distance = distance
                best = partner
        return best

class DeliveryObserver:
    def on_partner_assigned(self, order, partner): raise NotImplementedError
    def on_dispatch_failed(self, order_id, reason): raise NotImplementedError
    def on_order_delivered(self, order): raise NotImplementedError

class ConsoleDeliveryObserver(DeliveryObserver):
    def on_partner_assigned(self, order, partner):
        print(f"Order {order.order_id} assigned to {partner.partner_id}, load now {partner.current_load}")

    def on_dispatch_failed(self, order_id, reason):
        print(f"Dispatch failed for {order_id}: {reason}")

    def on_order_delivered(self, order):
        print(f"Order {order.order_id} delivered")

def main():
    service = DeliveryDispatchService(NearestPartnerDispatchStrategy())
    service.add_observer(ConsoleDeliveryObserver())
    service.add_restaurant(Restaurant("R1", "Pizza Place", 0.0, 0.0))
    service.add_partner(DeliveryPartner("P1", "Partner One", 2.0, 2.0, 1))
    service.add_partner(DeliveryPartner("P2", "Partner Two", 5.0, 5.0, 1))
    service.place_order(Order("ORD1", "R1", "Alice", 3.0, 3.0))
    service.place_order(Order("ORD2", "R1", "Bob", 4.0, 4.0))
    service.place_order(Order("ORD3", "R1", "Carol", 6.0, 6.0))

    service.dispatch_order("ORD1")
    service.assign_manually("ORD2", "P2")

    try:
        service.assign_manually("ORD3", "P1")
    except PartnerCapacityExceededException as e:
        print(f"Caught expected: {e}")

    try:
        service.dispatch_order("ORD3")
    except NoPartnerAvailableException as e:
        print(f"Caught expected: {e}")

    try:
        service.mark_delivered("ORD1")
    except InvalidOrderStateException as e:
        print(f"Caught expected: {e}")

    service.mark_picked_up("ORD1")
    service.mark_delivered("ORD1")

    try:
        service.mark_picked_up("ORD1")
    except InvalidOrderStateException as e:
        print(f"Caught expected: {e}")

    third = service.dispatch_order("ORD3")
    print(f"Order {third.order_id} is {third.status} with {third.assigned_partner_id}")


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
#include <cmath>
#include <stdexcept>
using namespace std;

enum class OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED };

class Restaurant {
public:
    string restaurantId;
    string name;
    double locationX;
    double locationY;

    Restaurant() : locationX(0.0), locationY(0.0) {}
    Restaurant(string id, string n, double x, double y) : restaurantId(id), name(n), locationX(x), locationY(y) {}
};

class DeliveryPartner {
public:
    string partnerId;
    string name;
    double locationX;
    double locationY;
    int capacity;
    int currentLoad;

    DeliveryPartner() : locationX(0.0), locationY(0.0), capacity(0), currentLoad(0) {}
    DeliveryPartner(string id, string n, double x, double y, int cap)
        : partnerId(id), name(n), locationX(x), locationY(y), capacity(cap), currentLoad(0) {}

    bool hasSpareCapacity() { return currentLoad < capacity; }
    void incrementLoad() { currentLoad++; }
    void decrementLoad() { currentLoad--; }
};

class Order {
public:
    string orderId;
    string restaurantId;
    string customerName;
    double destinationX;
    double destinationY;
    string assignedPartnerId;
    OrderStatus status;

    Order() : destinationX(0.0), destinationY(0.0), status(OrderStatus::PLACED) {}
    Order(string id, string restId, string customer, double destX, double destY)
        : orderId(id), restaurantId(restId), customerName(customer), destinationX(destX), destinationY(destY), status(OrderStatus::PLACED) {}
};

class OrderIdFactory {
    int orderCounter = 0;

public:
    string nextOrderId() {
        orderCounter++;
        return "ORD" + to_string(orderCounter);
    }
};

class DispatchStrategy {
public:
    virtual DeliveryPartner* findPartner(Restaurant& restaurant, vector<DeliveryPartner*>& partners) = 0;
    virtual ~DispatchStrategy() {}
};

class NearestPartnerDispatchStrategy : public DispatchStrategy {
public:
    DeliveryPartner* findPartner(Restaurant& restaurant, vector<DeliveryPartner*>& partners) override {
        DeliveryPartner* best = nullptr;
        double bestDistance = 1e18;
        for (auto* partner : partners) {
            if (!partner->hasSpareCapacity()) continue;
            double dx = partner->locationX-restaurant.locationX;
            double dy = partner->locationY-restaurant.locationY;
            double distance = sqrt(dx * dx + dy * dy);
            if (distance < bestDistance) {
                bestDistance = distance;
                best = partner;
            }
        }
        return best;
    }
};

class DeliveryObserver {
public:
    virtual void onPartnerAssigned(const Order& order, const DeliveryPartner& partner) = 0;
    virtual void onDispatchFailed(const string& orderId, const string& reason) = 0;
    virtual void onOrderDelivered(const Order& order) = 0;
    virtual ~DeliveryObserver() {}
};

class ConsoleDeliveryObserver : public DeliveryObserver {
public:
    void onPartnerAssigned(const Order& order, const DeliveryPartner& partner) override {
        cout << "Order " << order.orderId << " assigned to " << partner.partnerId << ", load now " << partner.currentLoad << endl;
    }
    void onDispatchFailed(const string& orderId, const string& reason) override {
        cout << "Dispatch failed for " << orderId << ": " << reason << endl;
    }
    void onOrderDelivered(const Order& order) override {
        cout << "Order " << order.orderId << " delivered" << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class NoPartnerAvailableException : public runtime_error {
public: NoPartnerAvailableException(const string& msg) : runtime_error(msg) {}
};
class InvalidOrderStateException : public runtime_error {
public: InvalidOrderStateException(const string& msg) : runtime_error(msg) {}
};
class PartnerCapacityExceededException : public runtime_error {
public: PartnerCapacityExceededException(const string& msg) : runtime_error(msg) {}
};

// The core dispatch engine tying every piece together.
class DeliveryDispatchService {
    map<string, Restaurant> restaurants;               // restaurantId -> Restaurant
    map<string, DeliveryPartner> partners;                // partnerId -> DeliveryPartner
    map<string, Order> orders;                               // orderId -> Order
    shared_ptr<DispatchStrategy> strategy;                      // how a partner is chosen
    vector<shared_ptr<DeliveryObserver>> observers;                // listeners

public:
    DeliveryDispatchService(shared_ptr<DispatchStrategy> s) : strategy(s) {} // store the chosen dispatch algorithm

    void addRestaurant(Restaurant restaurant) { restaurants[restaurant.restaurantId] = restaurant; } // register a restaurant
    void addPartner(DeliveryPartner partner) { partners[partner.partnerId] = partner; }                 // register a partner
    void addObserver(shared_ptr<DeliveryObserver> observer) { observers.push_back(observer); }             // register a listener
    Order placeOrder(Order order) { orders[order.orderId] = order; return order; }                            // register a new order

    Order dispatchOrder(string orderId) {
        Order& order = orders.at(orderId);                                                // the order to dispatch
        Restaurant& restaurant = restaurants.at(order.restaurantId);                         // where it is being prepared
        vector<DeliveryPartner*> pointers;                                                      // strategy needs pointers so it can mutate load
        for (auto& pair : partners) pointers.push_back(&pair.second);                              // collect every registered partner
        DeliveryPartner* partner = strategy->findPartner(restaurant, pointers);                       // ask the strategy for a partner
        if (partner == nullptr) {                                                                       // nobody qualifies
            for (auto& obs : observers) obs->onDispatchFailed(orderId, "No partner with spare capacity");
            throw NoPartnerAvailableException("No partner available for order " + orderId);
        }
        partner->incrementLoad();                                                                          // take on this order
        order.assignedPartnerId = partner->partnerId;                                                         // record the assignment
        order.status = OrderStatus::ASSIGNED;                                                                    // advance the lifecycle
        for (auto& obs : observers) obs->onPartnerAssigned(order, *partner);                                        // notify
        return order; // hand back the now-assigned order
    }

    Order assignManually(string orderId, string partnerId) {
        Order& order = orders.at(orderId);                                    // the order to assign
        DeliveryPartner& partner = partners.at(partnerId);                       // the requested partner
        if (!partner.hasSpareCapacity()) {                                          // this partner cannot take more
            throw PartnerCapacityExceededException("Partner " + partnerId + " is already at capacity");
        }
        partner.incrementLoad();                                                       // take on this order
        order.assignedPartnerId = partnerId;                                             // record the assignment
        order.status = OrderStatus::ASSIGNED;                                              // advance the lifecycle
        for (auto& obs : observers) obs->onPartnerAssigned(order, partner);                   // notify
        return order; // hand back the now-assigned order
    }

    Order markPickedUp(string orderId) {
        Order& order = orders.at(orderId);                              // the order to advance
        if (order.status != OrderStatus::ASSIGNED) {                       // must currently be assigned
            throw InvalidOrderStateException("Order " + orderId + " is not assigned, cannot be picked up");
        }
        order.status = OrderStatus::PICKED_UP; // advance the lifecycle
        return order; // hand back the updated order
    }

    Order markDelivered(string orderId) {
        Order& order = orders.at(orderId);                                 // the order to advance
        if (order.status != OrderStatus::PICKED_UP) {                         // must currently be picked up
            throw InvalidOrderStateException("Order " + orderId + " is not picked up, cannot be delivered");
        }
        DeliveryPartner& partner = partners.at(order.assignedPartnerId);         // the carrying partner
        partner.decrementLoad();                                                   // free up their capacity
        order.status = OrderStatus::DELIVERED;                                        // advance the lifecycle
        for (auto& obs : observers) obs->onOrderDelivered(order);                        // notify
        return order; // hand back the updated order
    }
};

string statusName(OrderStatus status) {
    switch (status) {
        case OrderStatus::PLACED: return "PLACED";
        case OrderStatus::ASSIGNED: return "ASSIGNED";
        case OrderStatus::PICKED_UP: return "PICKED_UP";
        default: return "DELIVERED";
    }
}

int main() {
    DeliveryDispatchService service(make_shared<NearestPartnerDispatchStrategy>());
    service.addObserver(make_shared<ConsoleDeliveryObserver>());
    service.addRestaurant(Restaurant("R1", "Pizza Place", 0.0, 0.0));
    service.addPartner(DeliveryPartner("P1", "Partner One", 2.0, 2.0, 1));
    service.addPartner(DeliveryPartner("P2", "Partner Two", 5.0, 5.0, 1));
    service.placeOrder(Order("ORD1", "R1", "Alice", 3.0, 3.0));
    service.placeOrder(Order("ORD2", "R1", "Bob", 4.0, 4.0));
    service.placeOrder(Order("ORD3", "R1", "Carol", 6.0, 6.0));

    service.dispatchOrder("ORD1");
    service.assignManually("ORD2", "P2");

    try {
        service.assignManually("ORD3", "P1");
    } catch (PartnerCapacityExceededException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        service.dispatchOrder("ORD3");
    } catch (NoPartnerAvailableException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        service.markDelivered("ORD1");
    } catch (InvalidOrderStateException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.markPickedUp("ORD1");
    service.markDelivered("ORD1");

    try {
        service.markPickedUp("ORD1");
    } catch (InvalidOrderStateException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    Order third = service.dispatchOrder("ORD3");
    cout << "Order " << third.orderId << " is " << statusName(third.status) << " with " << third.assignedPartnerId << endl;
    return 0;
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
        DeliveryDispatchService service = new DeliveryDispatchService(new NearestPartnerDispatchStrategy());
        service.AddObserver(new ConsoleDeliveryObserver());
        service.AddRestaurant(new Restaurant("R1", "Pizza Place", 0.0, 0.0));
        service.AddPartner(new DeliveryPartner("P1", "Partner One", 2.0, 2.0, 1));
        service.AddPartner(new DeliveryPartner("P2", "Partner Two", 5.0, 5.0, 1));
        service.PlaceOrder(new Order("ORD1", "R1", "Alice", 3.0, 3.0));
        service.PlaceOrder(new Order("ORD2", "R1", "Bob", 4.0, 4.0));
        service.PlaceOrder(new Order("ORD3", "R1", "Carol", 6.0, 6.0));

        service.DispatchOrder("ORD1");
        service.AssignManually("ORD2", "P2");

        try
        {
            service.AssignManually("ORD3", "P1");
        }
        catch (PartnerCapacityExceededException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            service.DispatchOrder("ORD3");
        }
        catch (NoPartnerAvailableException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            service.MarkDelivered("ORD1");
        }
        catch (InvalidOrderStateException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.MarkPickedUp("ORD1");
        service.MarkDelivered("ORD1");

        try
        {
            service.MarkPickedUp("ORD1");
        }
        catch (InvalidOrderStateException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Order third = service.DispatchOrder("ORD3");
        Console.WriteLine("Order " + third.OrderId + " is " + third.Status + " with " + third.AssignedPartnerId);
    }
}

class NoPartnerAvailableException : Exception
{
    public NoPartnerAvailableException(string msg) : base(msg) { }
}

class InvalidOrderStateException : Exception
{
    public InvalidOrderStateException(string msg) : base(msg) { }
}

class PartnerCapacityExceededException : Exception
{
    public PartnerCapacityExceededException(string msg) : base(msg) { }
}

class DeliveryDispatchService
{
    private readonly Dictionary<string, Restaurant> restaurants = new Dictionary<string, Restaurant>();
    private readonly Dictionary<string, DeliveryPartner> partners = new Dictionary<string, DeliveryPartner>();
    private readonly Dictionary<string, Order> orders = new Dictionary<string, Order>();
    private readonly IDispatchStrategy strategy;
    private readonly List<IDeliveryObserver> observers = new List<IDeliveryObserver>();
    private readonly object sync = new object();

    public DeliveryDispatchService(IDispatchStrategy strategy)
    {
        this.strategy = strategy;
    }

    public void AddRestaurant(Restaurant restaurant) { restaurants[restaurant.RestaurantId] = restaurant; }
    public void AddPartner(DeliveryPartner partner) { partners[partner.PartnerId] = partner; }
    public void AddObserver(IDeliveryObserver observer) { observers.Add(observer); }
    public Order PlaceOrder(Order order) { orders[order.OrderId] = order; return order; }

    public Order DispatchOrder(string orderId)
    {
        lock (sync)
        {
            Order order = orders[orderId];
            Restaurant restaurant = restaurants[order.RestaurantId];
            DeliveryPartner partner = strategy.FindPartner(restaurant, partners.Values);
            if (partner == null)
            {
                foreach (IDeliveryObserver obs in observers) obs.OnDispatchFailed(orderId, "No partner with spare capacity");
                throw new NoPartnerAvailableException("No partner available for order " + orderId);
            }
            partner.IncrementLoad();
            order.AssignedPartnerId = partner.PartnerId;
            order.Status = OrderStatus.ASSIGNED;
            foreach (IDeliveryObserver obs in observers) obs.OnPartnerAssigned(order, partner);
            return order;
        }
    }

    public Order AssignManually(string orderId, string partnerId)
    {
        lock (sync)
        {
            Order order = orders[orderId];
            DeliveryPartner partner = partners[partnerId];
            if (!partner.HasSpareCapacity())
            {
                throw new PartnerCapacityExceededException("Partner " + partnerId + " is already at capacity");
            }
            partner.IncrementLoad();
            order.AssignedPartnerId = partnerId;
            order.Status = OrderStatus.ASSIGNED;
            foreach (IDeliveryObserver obs in observers) obs.OnPartnerAssigned(order, partner);
            return order;
        }
    }

    public Order MarkPickedUp(string orderId)
    {
        Order order = orders[orderId];
        if (order.Status != OrderStatus.ASSIGNED)
        {
            throw new InvalidOrderStateException("Order " + orderId + " is" + " not assigned, cannot be picked up");
        }
        order.Status = OrderStatus.PICKED_UP;
        return order;
    }

    public Order MarkDelivered(string orderId)
    {
        Order order = orders[orderId];
        if (order.Status != OrderStatus.PICKED_UP)
        {
            throw new InvalidOrderStateException("Order " + orderId + " is" + " not picked up, cannot be delivered");
        }
        DeliveryPartner partner = partners[order.AssignedPartnerId];
        partner.DecrementLoad();
        order.Status = OrderStatus.DELIVERED;
        foreach (IDeliveryObserver obs in observers) obs.OnOrderDelivered(order);
        return order;
    }
}

enum OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED }

class Restaurant
{
    private readonly string restaurantId;
    private readonly string name;
    private readonly double locationX;
    private readonly double locationY;

    public Restaurant(string restaurantId, string name, double locationX, double locationY)
    {
        this.restaurantId = restaurantId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
    }

    public string RestaurantId { get { return restaurantId; } }
    public double LocationX { get { return locationX; } }
    public double LocationY { get { return locationY; } }
}

class DeliveryPartner
{
    private readonly string partnerId;
    private readonly string name;
    private readonly double locationX;
    private readonly double locationY;
    private readonly int capacity;
    private int currentLoad;

    public DeliveryPartner(string partnerId, string name, double locationX, double locationY, int capacity)
    {
        this.partnerId = partnerId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentLoad = 0;
    }

    public string PartnerId { get { return partnerId; } }
    public double LocationX { get { return locationX; } }
    public double LocationY { get { return locationY; } }
    public int Capacity { get { return capacity; } }
    public int CurrentLoad { get { return currentLoad; } }
    public bool HasSpareCapacity() { return currentLoad < capacity; }
    public void IncrementLoad() { currentLoad++; }
    public void DecrementLoad() { currentLoad--; }
}

class Order
{
    private readonly string orderId;
    private readonly string restaurantId;
    private readonly string customerName;
    private readonly double destinationX;
    private readonly double destinationY;

    public Order(string orderId, string restaurantId, string customerName, double destinationX, double destinationY)
    {
        this.orderId = orderId;
        this.restaurantId = restaurantId;
        this.customerName = customerName;
        this.destinationX = destinationX;
        this.destinationY = destinationY;
        Status = OrderStatus.PLACED;
    }

    public string OrderId { get { return orderId; } }
    public string RestaurantId { get { return restaurantId; } }
    public string AssignedPartnerId { get; set; }
    public OrderStatus Status { get; set; }
}

class OrderIdFactory
{
    private int orderCounter = 0;

    public string NextOrderId()
    {
        orderCounter++;
        return "ORD" + orderCounter;
    }
}

interface IDispatchStrategy
{
    DeliveryPartner FindPartner(Restaurant restaurant, IEnumerable<DeliveryPartner> partners);
}

class NearestPartnerDispatchStrategy : IDispatchStrategy
{
    public DeliveryPartner FindPartner(Restaurant restaurant, IEnumerable<DeliveryPartner> partners)
    {
        DeliveryPartner best = null;
        double bestDistance = double.MaxValue;
        foreach (DeliveryPartner partner in partners)
        {
            if (!partner.HasSpareCapacity()) continue;
            double dx = partner.LocationX - restaurant.LocationX;
            double dy = partner.LocationY - restaurant.LocationY;
            double distance = Math.Sqrt(dx * dx + dy * dy);
            if (distance < bestDistance)
            {
                bestDistance = distance;
                best = partner;
            }
        }
        return best;
    }
}

interface IDeliveryObserver
{
    void OnPartnerAssigned(Order order, DeliveryPartner partner);
    void OnDispatchFailed(string orderId, string reason);
    void OnOrderDelivered(Order order);
}

class ConsoleDeliveryObserver : IDeliveryObserver
{
    public void OnPartnerAssigned(Order order, DeliveryPartner partner)
    {
        Console.WriteLine("Order " + order.OrderId + " assigned to " + partner.PartnerId + ", load now " + partner.CurrentLoad);
    }

    public void OnDispatchFailed(string orderId, string reason)
    {
        Console.WriteLine("Dispatch failed for " + orderId + ": " + reason);
    }

    public void OnOrderDelivered(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " delivered");
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sync"
)

type NoPartnerAvailableError struct{ msg string }

func (e *NoPartnerAvailableError) Error() string { return e.msg }

type InvalidOrderStateError struct{ msg string }

func (e *InvalidOrderStateError) Error() string { return e.msg }

type PartnerCapacityExceededError struct{ msg string }

func (e *PartnerCapacityExceededError) Error() string { return e.msg }

type DeliveryDispatchService struct {
	mu           sync.Mutex
	restaurants  map[string]*Restaurant
	partners     map[string]*DeliveryPartner
	partnerOrder []*DeliveryPartner
	orders       map[string]*Order
	strategy     DispatchStrategy
	observers    []DeliveryObserver
}

func NewDeliveryDispatchService(strategy DispatchStrategy) *DeliveryDispatchService {
	return &DeliveryDispatchService{
		restaurants: make(map[string]*Restaurant),
		partners:    make(map[string]*DeliveryPartner),
		orders:      make(map[string]*Order),
		strategy:    strategy,
	}
}

func (s *DeliveryDispatchService) AddRestaurant(restaurant *Restaurant) {
	s.restaurants[restaurant.RestaurantID()] = restaurant
}

func (s *DeliveryDispatchService) AddPartner(partner *DeliveryPartner) {
	if _, exists := s.partners[partner.PartnerID()]; !exists {
		s.partnerOrder = append(s.partnerOrder, partner)
	}
	s.partners[partner.PartnerID()] = partner
}

func (s *DeliveryDispatchService) AddObserver(observer DeliveryObserver) {
	s.observers = append(s.observers, observer)
}

func (s *DeliveryDispatchService) PlaceOrder(order *Order) *Order {
	s.orders[order.OrderID()] = order
	return order
}

func (s *DeliveryDispatchService) DispatchOrder(orderID string) (*Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	order := s.orders[orderID]
	restaurant := s.restaurants[order.RestaurantID()]
	partner := s.strategy.FindPartner(restaurant, s.partnerOrder)
	if partner == nil {
		for _, obs := range s.observers {
			obs.OnDispatchFailed(orderID, "No partner with spare capacity")
		}
		return nil, &NoPartnerAvailableError{"No partner available for order " + orderID}
	}
	partner.IncrementLoad()
	order.SetAssignedPartnerID(partner.PartnerID())
	order.SetStatus(Assigned)
	for _, obs := range s.observers {
		obs.OnPartnerAssigned(order, partner)
	}
	return order, nil
}

func (s *DeliveryDispatchService) AssignManually(orderID, partnerID string) (*Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	order := s.orders[orderID]
	partner := s.partners[partnerID]
	if !partner.HasSpareCapacity() {
		return nil, &PartnerCapacityExceededError{"Partner " + partnerID + " is already at capacity"}
	}
	partner.IncrementLoad()
	order.SetAssignedPartnerID(partnerID)
	order.SetStatus(Assigned)
	for _, obs := range s.observers {
		obs.OnPartnerAssigned(order, partner)
	}
	return order, nil
}

func (s *DeliveryDispatchService) MarkPickedUp(orderID string) (*Order, error) {
	order := s.orders[orderID]
	if order.Status() != Assigned {
		return nil, &InvalidOrderStateError{"Order " + orderID + " is not assigned, cannot be picked up"}
	}
	order.SetStatus(PickedUp)
	return order, nil
}

func (s *DeliveryDispatchService) MarkDelivered(orderID string) (*Order, error) {
	order := s.orders[orderID]
	if order.Status() != PickedUp {
		return nil, &InvalidOrderStateError{"Order " + orderID + " is not picked up, cannot be delivered"}
	}
	partner := s.partners[order.AssignedPartnerID()]
	partner.DecrementLoad()
	order.SetStatus(Delivered)
	for _, obs := range s.observers {
		obs.OnOrderDelivered(order)
	}
	return order, nil
}

type OrderStatus int

const (
	Placed OrderStatus = iota
	Assigned
	PickedUp
	Delivered
)

func (s OrderStatus) String() string {
	switch s {
	case Placed:
		return "PLACED"
	case Assigned:
		return "ASSIGNED"
	case PickedUp:
		return "PICKED_UP"
	default:
		return "DELIVERED"
	}
}

type Restaurant struct {
	restaurantID string
	name         string
	locationX    float64
	locationY    float64
}

func NewRestaurant(restaurantID, name string, locationX, locationY float64) *Restaurant {
	return &Restaurant{restaurantID: restaurantID, name: name, locationX: locationX, locationY: locationY}
}

func (r *Restaurant) RestaurantID() string { return r.restaurantID }
func (r *Restaurant) LocationX() float64   { return r.locationX }
func (r *Restaurant) LocationY() float64   { return r.locationY }

type DeliveryPartner struct {
	partnerID   string
	name        string
	locationX   float64
	locationY   float64
	capacity    int
	currentLoad int
}

func NewDeliveryPartner(partnerID, name string, locationX, locationY float64, capacity int) *DeliveryPartner {
	return &DeliveryPartner{partnerID: partnerID, name: name, locationX: locationX, locationY: locationY, capacity: capacity}
}

func (p *DeliveryPartner) PartnerID() string      { return p.partnerID }
func (p *DeliveryPartner) LocationX() float64     { return p.locationX }
func (p *DeliveryPartner) LocationY() float64     { return p.locationY }
func (p *DeliveryPartner) Capacity() int          { return p.capacity }
func (p *DeliveryPartner) CurrentLoad() int       { return p.currentLoad }
func (p *DeliveryPartner) HasSpareCapacity() bool { return p.currentLoad < p.capacity }
func (p *DeliveryPartner) IncrementLoad()         { p.currentLoad++ }
func (p *DeliveryPartner) DecrementLoad()         { p.currentLoad-- }

type Order struct {
	orderID           string
	restaurantID      string
	customerName      string
	destinationX      float64
	destinationY      float64
	assignedPartnerID string
	status            OrderStatus
}

func NewOrder(orderID, restaurantID, customerName string, destinationX, destinationY float64) *Order {
	return &Order{orderID: orderID, restaurantID: restaurantID, customerName: customerName, destinationX: destinationX, destinationY: destinationY, status: Placed}
}

func (o *Order) OrderID() string                       { return o.orderID }
func (o *Order) RestaurantID() string                  { return o.restaurantID }
func (o *Order) AssignedPartnerID() string             { return o.assignedPartnerID }
func (o *Order) SetAssignedPartnerID(partnerID string) { o.assignedPartnerID = partnerID }
func (o *Order) Status() OrderStatus                   { return o.status }
func (o *Order) SetStatus(status OrderStatus)          { o.status = status }

type OrderIDFactory struct {
	orderCounter int
}

func (f *OrderIDFactory) NextOrderID() string {
	f.orderCounter++
	return fmt.Sprintf("ORD%d", f.orderCounter)
}

type DispatchStrategy interface {
	FindPartner(restaurant *Restaurant, partners []*DeliveryPartner) *DeliveryPartner
}

type NearestPartnerDispatchStrategy struct{}

func (s *NearestPartnerDispatchStrategy) FindPartner(restaurant *Restaurant, partners []*DeliveryPartner) *DeliveryPartner {
	var best *DeliveryPartner
	bestDistance := math.MaxFloat64
	for _, partner := range partners {
		if !partner.HasSpareCapacity() {
			continue
		}
		dx := partner.LocationX() - restaurant.LocationX()
		dy := partner.LocationY() - restaurant.LocationY()
		distance := math.Sqrt(dx*dx + dy*dy)
		if distance < bestDistance {
			bestDistance = distance
			best = partner
		}
	}
	return best
}

type DeliveryObserver interface {
	OnPartnerAssigned(order *Order, partner *DeliveryPartner)
	OnDispatchFailed(orderID string, reason string)
	OnOrderDelivered(order *Order)
}

type ConsoleDeliveryObserver struct{}

func (c *ConsoleDeliveryObserver) OnPartnerAssigned(order *Order, partner *DeliveryPartner) {
	fmt.Printf("Order %s assigned to %s, load now %d\n", order.OrderID(), partner.PartnerID(), partner.CurrentLoad())
}

func (c *ConsoleDeliveryObserver) OnDispatchFailed(orderID string, reason string) {
	fmt.Printf("Dispatch failed for %s: %s\n", orderID, reason)
}

func (c *ConsoleDeliveryObserver) OnOrderDelivered(order *Order) {
	fmt.Printf("Order %s delivered\n", order.OrderID())
}

func main() {
	service := NewDeliveryDispatchService(&NearestPartnerDispatchStrategy{})
	service.AddObserver(&ConsoleDeliveryObserver{})
	service.AddRestaurant(NewRestaurant("R1", "Pizza Place", 0.0, 0.0))
	service.AddPartner(NewDeliveryPartner("P1", "Partner One", 2.0, 2.0, 1))
	service.AddPartner(NewDeliveryPartner("P2", "Partner Two", 5.0, 5.0, 1))
	service.PlaceOrder(NewOrder("ORD1", "R1", "Alice", 3.0, 3.0))
	service.PlaceOrder(NewOrder("ORD2", "R1", "Bob", 4.0, 4.0))
	service.PlaceOrder(NewOrder("ORD3", "R1", "Carol", 6.0, 6.0))

	service.DispatchOrder("ORD1")
	service.AssignManually("ORD2", "P2")

	if _, err := service.AssignManually("ORD3", "P1"); err != nil {
		if e, ok := err.(*PartnerCapacityExceededError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	if _, err := service.DispatchOrder("ORD3"); err != nil {
		if e, ok := err.(*NoPartnerAvailableError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	if _, err := service.MarkDelivered("ORD1"); err != nil {
		if e, ok := err.(*InvalidOrderStateError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.MarkPickedUp("ORD1")
	service.MarkDelivered("ORD1")

	if _, err := service.MarkPickedUp("ORD1"); err != nil {
		if e, ok := err.(*InvalidOrderStateError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	third, _ := service.DispatchOrder("ORD3")
	fmt.Printf("Order %s is %s with %s\n", third.OrderID(), third.Status(), third.AssignedPartnerID())
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating nearest-partner dispatch, batching once the nearest partner fills up, a full lifecycle to delivery that frees capacity, and both an out-of-order-transition rejection and a full-capacity dispatch failure:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        DeliveryDispatchService service = new DeliveryDispatchService(new NearestPartnerDispatchStrategy());
        service.addObserver(new ConsoleDeliveryObserver());
        OrderIdFactory factory = new OrderIdFactory();

        Restaurant r1 = new Restaurant("R1", "Pizza Place", 0.0, 0.0);
        service.addRestaurant(r1);

        service.addPartner(new DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2));
        service.addPartner(new DeliveryPartner("P2", "Partner Two", 10.0, 10.0, 2));
        service.addPartner(new DeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1));

        Order o1 = service.placeOrder(new Order(factory.nextOrderId(), "R1", "Alice", 3.0, 3.0));
        service.dispatchOrder(o1.getOrderId());

        Order o2 = service.placeOrder(new Order(factory.nextOrderId(), "R1", "Bob", 4.0, 4.0));
        service.dispatchOrder(o2.getOrderId());

        Order o3 = service.placeOrder(new Order(factory.nextOrderId(), "R1", "Carol", 5.0, 1.0));
        service.dispatchOrder(o3.getOrderId());

        Order o4 = service.placeOrder(new Order(factory.nextOrderId(), "R1", "Dave", 6.0, 6.0));
        service.dispatchOrder(o4.getOrderId());

        Order o5 = service.placeOrder(new Order(factory.nextOrderId(), "R1", "Eve", 7.0, 7.0));
        service.dispatchOrder(o5.getOrderId());

        Order o6 = service.placeOrder(new Order(factory.nextOrderId(), "R1", "Frank", 8.0, 8.0));
        try {
            service.dispatchOrder(o6.getOrderId());
        } catch (NoPartnerAvailableException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            service.markDelivered(o1.getOrderId());
        } catch (InvalidOrderStateException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.markPickedUp(o1.getOrderId());
        service.markDelivered(o1.getOrderId());

        service.dispatchOrder(o6.getOrderId());
    }
}

enum OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED }

class Restaurant {
    private final String restaurantId;
    private final String name;
    private final double locationX;
    private final double locationY;

    public Restaurant(String restaurantId, String name, double locationX, double locationY) {
        this.restaurantId = restaurantId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
    }

    public String getRestaurantId() { return restaurantId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
}

class DeliveryPartner {
    private final String partnerId;
    private final String name;
    private final double locationX;
    private final double locationY;
    private final int capacity;
    private int currentLoad;

    public DeliveryPartner(String partnerId, String name, double locationX, double locationY, int capacity) {
        this.partnerId = partnerId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentLoad = 0;
    }

    public String getPartnerId() { return partnerId; }
    public double getLocationX() { return locationX; }
    public double getLocationY() { return locationY; }
    public int getCapacity() { return capacity; }
    public int getCurrentLoad() { return currentLoad; }
    public boolean hasSpareCapacity() { return currentLoad < capacity; }
    public void incrementLoad() { currentLoad++; }
    public void decrementLoad() { currentLoad--; }
}

class Order {
    private final String orderId;
    private final String restaurantId;
    private final String customerName;
    private final double destinationX;
    private final double destinationY;
    private String assignedPartnerId;
    private OrderStatus status;

    public Order(String orderId, String restaurantId, String customerName, double destinationX, double destinationY) {
        this.orderId = orderId;
        this.restaurantId = restaurantId;
        this.customerName = customerName;
        this.destinationX = destinationX;
        this.destinationY = destinationY;
        this.status = OrderStatus.PLACED;
    }

    public String getOrderId() { return orderId; }
    public String getRestaurantId() { return restaurantId; }
    public String getAssignedPartnerId() { return assignedPartnerId; }
    public void setAssignedPartnerId(String partnerId) { this.assignedPartnerId = partnerId; }
    public OrderStatus getStatus() { return status; }
    public void setStatus(OrderStatus status) { this.status = status; }
}

class OrderIdFactory {
    private int orderCounter = 0;

    public String nextOrderId() {
        orderCounter++;
        return "ORD" + orderCounter;
    }
}

interface DispatchStrategy {
    DeliveryPartner findPartner(Restaurant restaurant, Collection<DeliveryPartner> partners);
}

class NearestPartnerDispatchStrategy implements DispatchStrategy {
    @Override
    public DeliveryPartner findPartner(Restaurant restaurant, Collection<DeliveryPartner> partners) {
        DeliveryPartner best = null;
        double bestDistance = Double.MAX_VALUE;
        for (DeliveryPartner partner : partners) {
            if (!partner.hasSpareCapacity()) continue;
            double dx = partner.getLocationX()-restaurant.getLocationX();
            double dy = partner.getLocationY()-restaurant.getLocationY();
            double distance = Math.sqrt(dx * dx + dy * dy);
            if (distance < bestDistance) {
                bestDistance = distance;
                best = partner;
            }
        }
        return best;
    }
}

interface DeliveryObserver {
    void onPartnerAssigned(Order order, DeliveryPartner partner);
    void onDispatchFailed(String orderId, String reason);
    void onOrderDelivered(Order order);
}

class ConsoleDeliveryObserver implements DeliveryObserver {
    @Override
    public void onPartnerAssigned(Order order, DeliveryPartner partner) {
        System.out.println("Order " + order.getOrderId() + " assigned to " + partner.getPartnerId() + ", load now " + partner.getCurrentLoad());
    }

    @Override
    public void onDispatchFailed(String orderId, String reason) {
        System.out.println("Dispatch failed for " + orderId + ": " + reason);
    }

    @Override
    public void onOrderDelivered(Order order) {
        System.out.println("Order " + order.getOrderId() + " delivered");
    }
}

class NoPartnerAvailableException extends RuntimeException {
    public NoPartnerAvailableException(String msg) { super(msg); }
}
class InvalidOrderStateException extends RuntimeException {
    public InvalidOrderStateException(String msg) { super(msg); }
}
class PartnerCapacityExceededException extends RuntimeException {
    public PartnerCapacityExceededException(String msg) { super(msg); }
}

class DeliveryDispatchService {
    private final Map<String, Restaurant> restaurants = new HashMap<>();
    private final Map<String, DeliveryPartner> partners = new HashMap<>();
    private final Map<String, Order> orders = new HashMap<>();
    private final DispatchStrategy strategy;
    private final List<DeliveryObserver> observers = new ArrayList<>();

    public DeliveryDispatchService(DispatchStrategy strategy) {
        this.strategy = strategy;
    }

    public void addRestaurant(Restaurant restaurant) { restaurants.put(restaurant.getRestaurantId(), restaurant); }
    public void addPartner(DeliveryPartner partner) { partners.put(partner.getPartnerId(), partner); }
    public void addObserver(DeliveryObserver observer) { observers.add(observer); }
    public Order placeOrder(Order order) { orders.put(order.getOrderId(), order); return order; }

    public synchronized Order dispatchOrder(String orderId) {
        Order order = orders.get(orderId);
        Restaurant restaurant = restaurants.get(order.getRestaurantId());
        DeliveryPartner partner = strategy.findPartner(restaurant, partners.values());
        if (partner == null) {
            for (DeliveryObserver obs : observers) obs.onDispatchFailed(orderId, "No partner with spare capacity");
            throw new NoPartnerAvailableException("No partner available for order " + orderId);
        }
        partner.incrementLoad();
        order.setAssignedPartnerId(partner.getPartnerId());
        order.setStatus(OrderStatus.ASSIGNED);
        for (DeliveryObserver obs : observers) obs.onPartnerAssigned(order, partner);
        return order;
    }

    public synchronized Order assignManually(String orderId, String partnerId) {
        Order order = orders.get(orderId);
        DeliveryPartner partner = partners.get(partnerId);
        if (!partner.hasSpareCapacity()) {
            throw new PartnerCapacityExceededException("Partner " + partnerId + " is already at capacity");
        }
        partner.incrementLoad();
        order.setAssignedPartnerId(partnerId);
        order.setStatus(OrderStatus.ASSIGNED);
        for (DeliveryObserver obs : observers) obs.onPartnerAssigned(order, partner);
        return order;
    }

    public Order markPickedUp(String orderId) {
        Order order = orders.get(orderId);
        if (order.getStatus() != OrderStatus.ASSIGNED) {
            throw new InvalidOrderStateException("Order " + orderId + " is not assigned, cannot be picked up");
        }
        order.setStatus(OrderStatus.PICKED_UP);
        return order;
    }

    public Order markDelivered(String orderId) {
        Order order = orders.get(orderId);
        if (order.getStatus() != OrderStatus.PICKED_UP) {
            throw new InvalidOrderStateException("Order " + orderId + " is not picked up, cannot be delivered");
        }
        DeliveryPartner partner = partners.get(order.getAssignedPartnerId());
        partner.decrementLoad();
        order.setStatus(OrderStatus.DELIVERED);
        for (DeliveryObserver obs : observers) obs.onOrderDelivered(order);
        return order;
    }
}
```

**python**

```python
class OrderStatus:
    PLACED = "PLACED"
    ASSIGNED = "ASSIGNED"
    PICKED_UP = "PICKED_UP"
    DELIVERED = "DELIVERED"

class Restaurant:
    def __init__(self, restaurant_id, name, location_x, location_y):
        self.restaurant_id = restaurant_id
        self.name = name
        self.location_x = location_x
        self.location_y = location_y

class DeliveryPartner:
    def __init__(self, partner_id, name, location_x, location_y, capacity):
        self.partner_id = partner_id
        self.name = name
        self.location_x = location_x
        self.location_y = location_y
        self.capacity = capacity
        self.current_load = 0

    def has_spare_capacity(self):
        return self.current_load < self.capacity

    def increment_load(self):
        self.current_load += 1

    def decrement_load(self):
        self.current_load -= 1

class Order:
    def __init__(self, order_id, restaurant_id, customer_name, destination_x, destination_y):
        self.order_id = order_id
        self.restaurant_id = restaurant_id
        self.customer_name = customer_name
        self.destination_x = destination_x
        self.destination_y = destination_y
        self.assigned_partner_id = None
        self.status = OrderStatus.PLACED

class OrderIdFactory:
    def __init__(self):
        self.order_counter = 0

    def next_order_id(self):
        self.order_counter += 1
        return f"ORD{self.order_counter}"

class DispatchStrategy:
    def find_partner(self, restaurant, partners): raise NotImplementedError

class NearestPartnerDispatchStrategy(DispatchStrategy):
    def find_partner(self, restaurant, partners):
        best = None
        best_distance = float("inf")
        for partner in partners:
            if not partner.has_spare_capacity():
                continue
            dx = partner.location_x-restaurant.location_x
            dy = partner.location_y-restaurant.location_y
            distance = (dx * dx + dy * dy) ** 0.5
            if distance < best_distance:
                best_distance = distance
                best = partner
        return best

class DeliveryObserver:
    def on_partner_assigned(self, order, partner): raise NotImplementedError
    def on_dispatch_failed(self, order_id, reason): raise NotImplementedError
    def on_order_delivered(self, order): raise NotImplementedError

class ConsoleDeliveryObserver(DeliveryObserver):
    def on_partner_assigned(self, order, partner):
        print(f"Order {order.order_id} assigned to {partner.partner_id}, load now {partner.current_load}")

    def on_dispatch_failed(self, order_id, reason):
        print(f"Dispatch failed for {order_id}: {reason}")

    def on_order_delivered(self, order):
        print(f"Order {order.order_id} delivered")

class NoPartnerAvailableException(Exception): pass
class InvalidOrderStateException(Exception): pass
class PartnerCapacityExceededException(Exception): pass

class DeliveryDispatchService:
    def __init__(self, strategy):
        self.restaurants = {}
        self.partners = {}
        self.orders = {}
        self.strategy = strategy
        self.observers = []

    def add_restaurant(self, restaurant):
        self.restaurants[restaurant.restaurant_id] = restaurant

    def add_partner(self, partner):
        self.partners[partner.partner_id] = partner

    def add_observer(self, observer):
        self.observers.append(observer)

    def place_order(self, order):
        self.orders[order.order_id] = order
        return order

    def dispatch_order(self, order_id):
        order = self.orders[order_id]
        restaurant = self.restaurants[order.restaurant_id]
        partner = self.strategy.find_partner(restaurant, self.partners.values())
        if partner is None:
            for obs in self.observers:
                obs.on_dispatch_failed(order_id, "No partner with spare capacity")
            raise NoPartnerAvailableException(f"No partner available for order {order_id}")
        partner.increment_load()
        order.assigned_partner_id = partner.partner_id
        order.status = OrderStatus.ASSIGNED
        for obs in self.observers:
            obs.on_partner_assigned(order, partner)
        return order

    def assign_manually(self, order_id, partner_id):
        order = self.orders[order_id]
        partner = self.partners[partner_id]
        if not partner.has_spare_capacity():
            raise PartnerCapacityExceededException(f"Partner {partner_id} is already at capacity")
        partner.increment_load()
        order.assigned_partner_id = partner_id
        order.status = OrderStatus.ASSIGNED
        for obs in self.observers:
            obs.on_partner_assigned(order, partner)
        return order

    def mark_picked_up(self, order_id):
        order = self.orders[order_id]
        if order.status != OrderStatus.ASSIGNED:
            raise InvalidOrderStateException(f"Order {order_id} is not assigned, cannot be picked up")
        order.status = OrderStatus.PICKED_UP
        return order

    def mark_delivered(self, order_id):
        order = self.orders[order_id]
        if order.status != OrderStatus.PICKED_UP:
            raise InvalidOrderStateException(f"Order {order_id} is not picked up, cannot be delivered")
        partner = self.partners[order.assigned_partner_id]
        partner.decrement_load()
        order.status = OrderStatus.DELIVERED
        for obs in self.observers:
            obs.on_order_delivered(order)
        return order

def main():
    service = DeliveryDispatchService(NearestPartnerDispatchStrategy())
    service.add_observer(ConsoleDeliveryObserver())
    factory = OrderIdFactory()

    r1 = Restaurant("R1", "Pizza Place", 0.0, 0.0)
    service.add_restaurant(r1)

    service.add_partner(DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2))
    service.add_partner(DeliveryPartner("P2", "Partner Two", 10.0, 10.0, 2))
    service.add_partner(DeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1))

    o1 = service.place_order(Order(factory.next_order_id(), "R1", "Alice", 3.0, 3.0))
    service.dispatch_order(o1.order_id)

    o2 = service.place_order(Order(factory.next_order_id(), "R1", "Bob", 4.0, 4.0))
    service.dispatch_order(o2.order_id)

    o3 = service.place_order(Order(factory.next_order_id(), "R1", "Carol", 5.0, 1.0))
    service.dispatch_order(o3.order_id)

    o4 = service.place_order(Order(factory.next_order_id(), "R1", "Dave", 6.0, 6.0))
    service.dispatch_order(o4.order_id)

    o5 = service.place_order(Order(factory.next_order_id(), "R1", "Eve", 7.0, 7.0))
    service.dispatch_order(o5.order_id)

    o6 = service.place_order(Order(factory.next_order_id(), "R1", "Frank", 8.0, 8.0))
    try:
        service.dispatch_order(o6.order_id)
    except NoPartnerAvailableException as e:
        print(f"Caught expected: {e}")

    try:
        service.mark_delivered(o1.order_id)
    except InvalidOrderStateException as e:
        print(f"Caught expected: {e}")

    service.mark_picked_up(o1.order_id)
    service.mark_delivered(o1.order_id)

    service.dispatch_order(o6.order_id)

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
#include <cmath>
#include <stdexcept>
using namespace std;

enum class OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED };

class Restaurant {
public:
    string restaurantId;
    string name;
    double locationX;
    double locationY;

    Restaurant() : locationX(0.0), locationY(0.0) {}
    Restaurant(string id, string n, double x, double y) : restaurantId(id), name(n), locationX(x), locationY(y) {}
};

class DeliveryPartner {
public:
    string partnerId;
    string name;
    double locationX;
    double locationY;
    int capacity;
    int currentLoad;

    DeliveryPartner() : locationX(0.0), locationY(0.0), capacity(0), currentLoad(0) {}
    DeliveryPartner(string id, string n, double x, double y, int cap)
        : partnerId(id), name(n), locationX(x), locationY(y), capacity(cap), currentLoad(0) {}

    bool hasSpareCapacity() { return currentLoad < capacity; }
    void incrementLoad() { currentLoad++; }
    void decrementLoad() { currentLoad--; }
};

class Order {
public:
    string orderId;
    string restaurantId;
    string customerName;
    double destinationX;
    double destinationY;
    string assignedPartnerId;
    OrderStatus status;

    Order() : destinationX(0.0), destinationY(0.0), status(OrderStatus::PLACED) {}
    Order(string id, string restId, string customer, double destX, double destY)
        : orderId(id), restaurantId(restId), customerName(customer), destinationX(destX), destinationY(destY), status(OrderStatus::PLACED) {}
};

class OrderIdFactory {
    int orderCounter = 0;

public:
    string nextOrderId() {
        orderCounter++;
        return "ORD" + to_string(orderCounter);
    }
};

class DispatchStrategy {
public:
    virtual DeliveryPartner* findPartner(Restaurant& restaurant, vector<DeliveryPartner*>& partners) = 0;
    virtual ~DispatchStrategy() {}
};

class NearestPartnerDispatchStrategy : public DispatchStrategy {
public:
    DeliveryPartner* findPartner(Restaurant& restaurant, vector<DeliveryPartner*>& partners) override {
        DeliveryPartner* best = nullptr;
        double bestDistance = 1e18;
        for (auto* partner : partners) {
            if (!partner->hasSpareCapacity()) continue;
            double dx = partner->locationX-restaurant.locationX;
            double dy = partner->locationY-restaurant.locationY;
            double distance = sqrt(dx * dx + dy * dy);
            if (distance < bestDistance) {
                bestDistance = distance;
                best = partner;
            }
        }
        return best;
    }
};

class DeliveryObserver {
public:
    virtual void onPartnerAssigned(const Order& order, const DeliveryPartner& partner) = 0;
    virtual void onDispatchFailed(const string& orderId, const string& reason) = 0;
    virtual void onOrderDelivered(const Order& order) = 0;
    virtual ~DeliveryObserver() {}
};

class ConsoleDeliveryObserver : public DeliveryObserver {
public:
    void onPartnerAssigned(const Order& order, const DeliveryPartner& partner) override {
        cout << "Order " << order.orderId << " assigned to " << partner.partnerId << ", load now " << partner.currentLoad << endl;
    }
    void onDispatchFailed(const string& orderId, const string& reason) override {
        cout << "Dispatch failed for " << orderId << ": " << reason << endl;
    }
    void onOrderDelivered(const Order& order) override {
        cout << "Order " << order.orderId << " delivered" << endl;
    }
};

class NoPartnerAvailableException : public runtime_error {
public: NoPartnerAvailableException(const string& msg) : runtime_error(msg) {}
};
class InvalidOrderStateException : public runtime_error {
public: InvalidOrderStateException(const string& msg) : runtime_error(msg) {}
};
class PartnerCapacityExceededException : public runtime_error {
public: PartnerCapacityExceededException(const string& msg) : runtime_error(msg) {}
};

class DeliveryDispatchService {
    map<string, Restaurant> restaurants;
    map<string, DeliveryPartner> partners;
    map<string, Order> orders;
    shared_ptr<DispatchStrategy> strategy;
    vector<shared_ptr<DeliveryObserver>> observers;

public:
    DeliveryDispatchService(shared_ptr<DispatchStrategy> s) : strategy(s) {}

    void addRestaurant(Restaurant restaurant) { restaurants[restaurant.restaurantId] = restaurant; }
    void addPartner(DeliveryPartner partner) { partners[partner.partnerId] = partner; }
    void addObserver(shared_ptr<DeliveryObserver> observer) { observers.push_back(observer); }
    Order placeOrder(Order order) { orders[order.orderId] = order; return order; }

    Order dispatchOrder(string orderId) {
        Order& order = orders.at(orderId);
        Restaurant& restaurant = restaurants.at(order.restaurantId);
        vector<DeliveryPartner*> pointers;
        for (auto& pair : partners) pointers.push_back(&pair.second);
        DeliveryPartner* partner = strategy->findPartner(restaurant, pointers);
        if (partner == nullptr) {
            for (auto& obs : observers) obs->onDispatchFailed(orderId, "No partner with spare capacity");
            throw NoPartnerAvailableException("No partner available for order " + orderId);
        }
        partner->incrementLoad();
        order.assignedPartnerId = partner->partnerId;
        order.status = OrderStatus::ASSIGNED;
        for (auto& obs : observers) obs->onPartnerAssigned(order, *partner);
        return order;
    }

    Order assignManually(string orderId, string partnerId) {
        Order& order = orders.at(orderId);
        DeliveryPartner& partner = partners.at(partnerId);
        if (!partner.hasSpareCapacity()) {
            throw PartnerCapacityExceededException("Partner " + partnerId + " is already at capacity");
        }
        partner.incrementLoad();
        order.assignedPartnerId = partnerId;
        order.status = OrderStatus::ASSIGNED;
        for (auto& obs : observers) obs->onPartnerAssigned(order, partner);
        return order;
    }

    Order markPickedUp(string orderId) {
        Order& order = orders.at(orderId);
        if (order.status != OrderStatus::ASSIGNED) {
            throw InvalidOrderStateException("Order " + orderId + " is not assigned, cannot be picked up");
        }
        order.status = OrderStatus::PICKED_UP;
        return order;
    }

    Order markDelivered(string orderId) {
        Order& order = orders.at(orderId);
        if (order.status != OrderStatus::PICKED_UP) {
            throw InvalidOrderStateException("Order " + orderId + " is not picked up, cannot be delivered");
        }
        DeliveryPartner& partner = partners.at(order.assignedPartnerId);
        partner.decrementLoad();
        order.status = OrderStatus::DELIVERED;
        for (auto& obs : observers) obs->onOrderDelivered(order);
        return order;
    }
};

int main() {
    DeliveryDispatchService service(make_shared<NearestPartnerDispatchStrategy>());
    service.addObserver(make_shared<ConsoleDeliveryObserver>());
    OrderIdFactory factory;

    Restaurant r1("R1", "Pizza Place", 0.0, 0.0);
    service.addRestaurant(r1);

    service.addPartner(DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2));
    service.addPartner(DeliveryPartner("P2", "Partner Two", 10.0, 10.0, 2));
    service.addPartner(DeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1));

    Order o1 = service.placeOrder(Order(factory.nextOrderId(), "R1", "Alice", 3.0, 3.0));
    service.dispatchOrder(o1.orderId);

    Order o2 = service.placeOrder(Order(factory.nextOrderId(), "R1", "Bob", 4.0, 4.0));
    service.dispatchOrder(o2.orderId);

    Order o3 = service.placeOrder(Order(factory.nextOrderId(), "R1", "Carol", 5.0, 1.0));
    service.dispatchOrder(o3.orderId);

    Order o4 = service.placeOrder(Order(factory.nextOrderId(), "R1", "Dave", 6.0, 6.0));
    service.dispatchOrder(o4.orderId);

    Order o5 = service.placeOrder(Order(factory.nextOrderId(), "R1", "Eve", 7.0, 7.0));
    service.dispatchOrder(o5.orderId);

    Order o6 = service.placeOrder(Order(factory.nextOrderId(), "R1", "Frank", 8.0, 8.0));
    try {
        service.dispatchOrder(o6.orderId);
    } catch (NoPartnerAvailableException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        service.markDelivered(o1.orderId);
    } catch (InvalidOrderStateException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.markPickedUp(o1.orderId);
    service.markDelivered(o1.orderId);

    service.dispatchOrder(o6.orderId);

    return 0;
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
        DeliveryDispatchService service = new DeliveryDispatchService(new NearestPartnerDispatchStrategy());
        service.AddObserver(new ConsoleDeliveryObserver());
        OrderIdFactory factory = new OrderIdFactory();

        Restaurant r1 = new Restaurant("R1", "Pizza Place", 0.0, 0.0);
        service.AddRestaurant(r1);

        service.AddPartner(new DeliveryPartner("P1", "Partner One", 2.0, 2.0, 2));
        service.AddPartner(new DeliveryPartner("P2", "Partner Two", 10.0, 10.0, 2));
        service.AddPartner(new DeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1));

        Order o1 = service.PlaceOrder(new Order(factory.NextOrderId(), "R1", "Alice", 3.0, 3.0));
        service.DispatchOrder(o1.OrderId);

        Order o2 = service.PlaceOrder(new Order(factory.NextOrderId(), "R1", "Bob", 4.0, 4.0));
        service.DispatchOrder(o2.OrderId);

        Order o3 = service.PlaceOrder(new Order(factory.NextOrderId(), "R1", "Carol", 5.0, 1.0));
        service.DispatchOrder(o3.OrderId);

        Order o4 = service.PlaceOrder(new Order(factory.NextOrderId(), "R1", "Dave", 6.0, 6.0));
        service.DispatchOrder(o4.OrderId);

        Order o5 = service.PlaceOrder(new Order(factory.NextOrderId(), "R1", "Eve", 7.0, 7.0));
        service.DispatchOrder(o5.OrderId);

        Order o6 = service.PlaceOrder(new Order(factory.NextOrderId(), "R1", "Frank", 8.0, 8.0));
        try
        {
            service.DispatchOrder(o6.OrderId);
        }
        catch (NoPartnerAvailableException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            service.MarkDelivered(o1.OrderId);
        }
        catch (InvalidOrderStateException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.MarkPickedUp(o1.OrderId);
        service.MarkDelivered(o1.OrderId);

        service.DispatchOrder(o6.OrderId);
    }
}

enum OrderStatus { PLACED, ASSIGNED, PICKED_UP, DELIVERED }

class Restaurant
{
    private readonly string restaurantId;
    private readonly string name;
    private readonly double locationX;
    private readonly double locationY;

    public Restaurant(string restaurantId, string name, double locationX, double locationY)
    {
        this.restaurantId = restaurantId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
    }

    public string RestaurantId { get { return restaurantId; } }
    public double LocationX { get { return locationX; } }
    public double LocationY { get { return locationY; } }
}

class DeliveryPartner
{
    private readonly string partnerId;
    private readonly string name;
    private readonly double locationX;
    private readonly double locationY;
    private readonly int capacity;
    private int currentLoad;

    public DeliveryPartner(string partnerId, string name, double locationX, double locationY, int capacity)
    {
        this.partnerId = partnerId;
        this.name = name;
        this.locationX = locationX;
        this.locationY = locationY;
        this.capacity = capacity;
        this.currentLoad = 0;
    }

    public string PartnerId { get { return partnerId; } }
    public double LocationX { get { return locationX; } }
    public double LocationY { get { return locationY; } }
    public int Capacity { get { return capacity; } }
    public int CurrentLoad { get { return currentLoad; } }
    public bool HasSpareCapacity() { return currentLoad < capacity; }
    public void IncrementLoad() { currentLoad++; }
    public void DecrementLoad() { currentLoad--; }
}

class Order
{
    private readonly string orderId;
    private readonly string restaurantId;
    private readonly string customerName;
    private readonly double destinationX;
    private readonly double destinationY;

    public Order(string orderId, string restaurantId, string customerName, double destinationX, double destinationY)
    {
        this.orderId = orderId;
        this.restaurantId = restaurantId;
        this.customerName = customerName;
        this.destinationX = destinationX;
        this.destinationY = destinationY;
        Status = OrderStatus.PLACED;
    }

    public string OrderId { get { return orderId; } }
    public string RestaurantId { get { return restaurantId; } }
    public string AssignedPartnerId { get; set; }
    public OrderStatus Status { get; set; }
}

class OrderIdFactory
{
    private int orderCounter = 0;

    public string NextOrderId()
    {
        orderCounter++;
        return "ORD" + orderCounter;
    }
}

interface IDispatchStrategy
{
    DeliveryPartner FindPartner(Restaurant restaurant, IEnumerable<DeliveryPartner> partners);
}

class NearestPartnerDispatchStrategy : IDispatchStrategy
{
    public DeliveryPartner FindPartner(Restaurant restaurant, IEnumerable<DeliveryPartner> partners)
    {
        DeliveryPartner best = null;
        double bestDistance = double.MaxValue;
        foreach (DeliveryPartner partner in partners)
        {
            if (!partner.HasSpareCapacity()) continue;
            double dx = partner.LocationX - restaurant.LocationX;
            double dy = partner.LocationY - restaurant.LocationY;
            double distance = Math.Sqrt(dx * dx + dy * dy);
            if (distance < bestDistance)
            {
                bestDistance = distance;
                best = partner;
            }
        }
        return best;
    }
}

interface IDeliveryObserver
{
    void OnPartnerAssigned(Order order, DeliveryPartner partner);
    void OnDispatchFailed(string orderId, string reason);
    void OnOrderDelivered(Order order);
}

class ConsoleDeliveryObserver : IDeliveryObserver
{
    public void OnPartnerAssigned(Order order, DeliveryPartner partner)
    {
        Console.WriteLine("Order " + order.OrderId + " assigned to " + partner.PartnerId + ", load now " + partner.CurrentLoad);
    }

    public void OnDispatchFailed(string orderId, string reason)
    {
        Console.WriteLine("Dispatch failed for " + orderId + ": " + reason);
    }

    public void OnOrderDelivered(Order order)
    {
        Console.WriteLine("Order " + order.OrderId + " delivered");
    }
}

class NoPartnerAvailableException : Exception
{
    public NoPartnerAvailableException(string msg) : base(msg) { }
}

class InvalidOrderStateException : Exception
{
    public InvalidOrderStateException(string msg) : base(msg) { }
}

class PartnerCapacityExceededException : Exception
{
    public PartnerCapacityExceededException(string msg) : base(msg) { }
}

class DeliveryDispatchService
{
    private readonly Dictionary<string, Restaurant> restaurants = new Dictionary<string, Restaurant>();
    private readonly Dictionary<string, DeliveryPartner> partners = new Dictionary<string, DeliveryPartner>();
    private readonly Dictionary<string, Order> orders = new Dictionary<string, Order>();
    private readonly IDispatchStrategy strategy;
    private readonly List<IDeliveryObserver> observers = new List<IDeliveryObserver>();
    private readonly object sync = new object();

    public DeliveryDispatchService(IDispatchStrategy strategy)
    {
        this.strategy = strategy;
    }

    public void AddRestaurant(Restaurant restaurant) { restaurants[restaurant.RestaurantId] = restaurant; }
    public void AddPartner(DeliveryPartner partner) { partners[partner.PartnerId] = partner; }
    public void AddObserver(IDeliveryObserver observer) { observers.Add(observer); }
    public Order PlaceOrder(Order order) { orders[order.OrderId] = order; return order; }

    public Order DispatchOrder(string orderId)
    {
        lock (sync)
        {
            Order order = orders[orderId];
            Restaurant restaurant = restaurants[order.RestaurantId];
            DeliveryPartner partner = strategy.FindPartner(restaurant, partners.Values);
            if (partner == null)
            {
                foreach (IDeliveryObserver obs in observers) obs.OnDispatchFailed(orderId, "No partner with spare capacity");
                throw new NoPartnerAvailableException("No partner available for order " + orderId);
            }
            partner.IncrementLoad();
            order.AssignedPartnerId = partner.PartnerId;
            order.Status = OrderStatus.ASSIGNED;
            foreach (IDeliveryObserver obs in observers) obs.OnPartnerAssigned(order, partner);
            return order;
        }
    }

    public Order AssignManually(string orderId, string partnerId)
    {
        lock (sync)
        {
            Order order = orders[orderId];
            DeliveryPartner partner = partners[partnerId];
            if (!partner.HasSpareCapacity())
            {
                throw new PartnerCapacityExceededException("Partner " + partnerId + " is already at capacity");
            }
            partner.IncrementLoad();
            order.AssignedPartnerId = partnerId;
            order.Status = OrderStatus.ASSIGNED;
            foreach (IDeliveryObserver obs in observers) obs.OnPartnerAssigned(order, partner);
            return order;
        }
    }

    public Order MarkPickedUp(string orderId)
    {
        Order order = orders[orderId];
        if (order.Status != OrderStatus.ASSIGNED)
        {
            throw new InvalidOrderStateException("Order " + orderId + " is" + " not assigned, cannot be picked up");
        }
        order.Status = OrderStatus.PICKED_UP;
        return order;
    }

    public Order MarkDelivered(string orderId)
    {
        Order order = orders[orderId];
        if (order.Status != OrderStatus.PICKED_UP)
        {
            throw new InvalidOrderStateException("Order " + orderId + " is" + " not picked up, cannot be delivered");
        }
        DeliveryPartner partner = partners[order.AssignedPartnerId];
        partner.DecrementLoad();
        order.Status = OrderStatus.DELIVERED;
        foreach (IDeliveryObserver obs in observers) obs.OnOrderDelivered(order);
        return order;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sync"
)

type OrderStatus int

const (
	Placed OrderStatus = iota
	Assigned
	PickedUp
	Delivered
)

func (s OrderStatus) String() string {
	switch s {
	case Placed:
		return "PLACED"
	case Assigned:
		return "ASSIGNED"
	case PickedUp:
		return "PICKED_UP"
	default:
		return "DELIVERED"
	}
}

type Restaurant struct {
	restaurantID string
	name         string
	locationX    float64
	locationY    float64
}

func NewRestaurant(restaurantID, name string, locationX, locationY float64) *Restaurant {
	return &Restaurant{restaurantID: restaurantID, name: name, locationX: locationX, locationY: locationY}
}

func (r *Restaurant) RestaurantID() string { return r.restaurantID }
func (r *Restaurant) LocationX() float64   { return r.locationX }
func (r *Restaurant) LocationY() float64   { return r.locationY }

type DeliveryPartner struct {
	partnerID   string
	name        string
	locationX   float64
	locationY   float64
	capacity    int
	currentLoad int
}

func NewDeliveryPartner(partnerID, name string, locationX, locationY float64, capacity int) *DeliveryPartner {
	return &DeliveryPartner{partnerID: partnerID, name: name, locationX: locationX, locationY: locationY, capacity: capacity}
}

func (p *DeliveryPartner) PartnerID() string      { return p.partnerID }
func (p *DeliveryPartner) LocationX() float64     { return p.locationX }
func (p *DeliveryPartner) LocationY() float64     { return p.locationY }
func (p *DeliveryPartner) Capacity() int          { return p.capacity }
func (p *DeliveryPartner) CurrentLoad() int       { return p.currentLoad }
func (p *DeliveryPartner) HasSpareCapacity() bool { return p.currentLoad < p.capacity }
func (p *DeliveryPartner) IncrementLoad()         { p.currentLoad++ }
func (p *DeliveryPartner) DecrementLoad()         { p.currentLoad-- }

type Order struct {
	orderID           string
	restaurantID      string
	customerName      string
	destinationX      float64
	destinationY      float64
	assignedPartnerID string
	status            OrderStatus
}

func NewOrder(orderID, restaurantID, customerName string, destinationX, destinationY float64) *Order {
	return &Order{orderID: orderID, restaurantID: restaurantID, customerName: customerName, destinationX: destinationX, destinationY: destinationY, status: Placed}
}

func (o *Order) OrderID() string                       { return o.orderID }
func (o *Order) RestaurantID() string                  { return o.restaurantID }
func (o *Order) AssignedPartnerID() string             { return o.assignedPartnerID }
func (o *Order) SetAssignedPartnerID(partnerID string) { o.assignedPartnerID = partnerID }
func (o *Order) Status() OrderStatus                   { return o.status }
func (o *Order) SetStatus(status OrderStatus)          { o.status = status }

type OrderIDFactory struct {
	orderCounter int
}

func (f *OrderIDFactory) NextOrderID() string {
	f.orderCounter++
	return fmt.Sprintf("ORD%d", f.orderCounter)
}

type DispatchStrategy interface {
	FindPartner(restaurant *Restaurant, partners []*DeliveryPartner) *DeliveryPartner
}

type NearestPartnerDispatchStrategy struct{}

func (s *NearestPartnerDispatchStrategy) FindPartner(restaurant *Restaurant, partners []*DeliveryPartner) *DeliveryPartner {
	var best *DeliveryPartner
	bestDistance := math.MaxFloat64
	for _, partner := range partners {
		if !partner.HasSpareCapacity() {
			continue
		}
		dx := partner.LocationX() - restaurant.LocationX()
		dy := partner.LocationY() - restaurant.LocationY()
		distance := math.Sqrt(dx*dx + dy*dy)
		if distance < bestDistance {
			bestDistance = distance
			best = partner
		}
	}
	return best
}

type DeliveryObserver interface {
	OnPartnerAssigned(order *Order, partner *DeliveryPartner)
	OnDispatchFailed(orderID string, reason string)
	OnOrderDelivered(order *Order)
}

type ConsoleDeliveryObserver struct{}

func (c *ConsoleDeliveryObserver) OnPartnerAssigned(order *Order, partner *DeliveryPartner) {
	fmt.Printf("Order %s assigned to %s, load now %d\n", order.OrderID(), partner.PartnerID(), partner.CurrentLoad())
}

func (c *ConsoleDeliveryObserver) OnDispatchFailed(orderID string, reason string) {
	fmt.Printf("Dispatch failed for %s: %s\n", orderID, reason)
}

func (c *ConsoleDeliveryObserver) OnOrderDelivered(order *Order) {
	fmt.Printf("Order %s delivered\n", order.OrderID())
}

type NoPartnerAvailableError struct{ msg string }

func (e *NoPartnerAvailableError) Error() string { return e.msg }

type InvalidOrderStateError struct{ msg string }

func (e *InvalidOrderStateError) Error() string { return e.msg }

type PartnerCapacityExceededError struct{ msg string }

func (e *PartnerCapacityExceededError) Error() string { return e.msg }

type DeliveryDispatchService struct {
	mu           sync.Mutex
	restaurants  map[string]*Restaurant
	partners     map[string]*DeliveryPartner
	partnerOrder []*DeliveryPartner
	orders       map[string]*Order
	strategy     DispatchStrategy
	observers    []DeliveryObserver
}

func NewDeliveryDispatchService(strategy DispatchStrategy) *DeliveryDispatchService {
	return &DeliveryDispatchService{
		restaurants: make(map[string]*Restaurant),
		partners:    make(map[string]*DeliveryPartner),
		orders:      make(map[string]*Order),
		strategy:    strategy,
	}
}

func (s *DeliveryDispatchService) AddRestaurant(restaurant *Restaurant) {
	s.restaurants[restaurant.RestaurantID()] = restaurant
}

func (s *DeliveryDispatchService) AddPartner(partner *DeliveryPartner) {
	if _, exists := s.partners[partner.PartnerID()]; !exists {
		s.partnerOrder = append(s.partnerOrder, partner)
	}
	s.partners[partner.PartnerID()] = partner
}

func (s *DeliveryDispatchService) AddObserver(observer DeliveryObserver) {
	s.observers = append(s.observers, observer)
}

func (s *DeliveryDispatchService) PlaceOrder(order *Order) *Order {
	s.orders[order.OrderID()] = order
	return order
}

func (s *DeliveryDispatchService) DispatchOrder(orderID string) (*Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	order := s.orders[orderID]
	restaurant := s.restaurants[order.RestaurantID()]
	partner := s.strategy.FindPartner(restaurant, s.partnerOrder)
	if partner == nil {
		for _, obs := range s.observers {
			obs.OnDispatchFailed(orderID, "No partner with spare capacity")
		}
		return nil, &NoPartnerAvailableError{"No partner available for order " + orderID}
	}
	partner.IncrementLoad()
	order.SetAssignedPartnerID(partner.PartnerID())
	order.SetStatus(Assigned)
	for _, obs := range s.observers {
		obs.OnPartnerAssigned(order, partner)
	}
	return order, nil
}

func (s *DeliveryDispatchService) AssignManually(orderID, partnerID string) (*Order, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	order := s.orders[orderID]
	partner := s.partners[partnerID]
	if !partner.HasSpareCapacity() {
		return nil, &PartnerCapacityExceededError{"Partner " + partnerID + " is already at capacity"}
	}
	partner.IncrementLoad()
	order.SetAssignedPartnerID(partnerID)
	order.SetStatus(Assigned)
	for _, obs := range s.observers {
		obs.OnPartnerAssigned(order, partner)
	}
	return order, nil
}

func (s *DeliveryDispatchService) MarkPickedUp(orderID string) (*Order, error) {
	order := s.orders[orderID]
	if order.Status() != Assigned {
		return nil, &InvalidOrderStateError{"Order " + orderID + " is not assigned, cannot be picked up"}
	}
	order.SetStatus(PickedUp)
	return order, nil
}

func (s *DeliveryDispatchService) MarkDelivered(orderID string) (*Order, error) {
	order := s.orders[orderID]
	if order.Status() != PickedUp {
		return nil, &InvalidOrderStateError{"Order " + orderID + " is not picked up, cannot be delivered"}
	}
	partner := s.partners[order.AssignedPartnerID()]
	partner.DecrementLoad()
	order.SetStatus(Delivered)
	for _, obs := range s.observers {
		obs.OnOrderDelivered(order)
	}
	return order, nil
}

func main() {
	service := NewDeliveryDispatchService(&NearestPartnerDispatchStrategy{})
	service.AddObserver(&ConsoleDeliveryObserver{})
	factory := &OrderIDFactory{}

	r1 := NewRestaurant("R1", "Pizza Place", 0.0, 0.0)
	service.AddRestaurant(r1)

	service.AddPartner(NewDeliveryPartner("P1", "Partner One", 2.0, 2.0, 2))
	service.AddPartner(NewDeliveryPartner("P2", "Partner Two", 10.0, 10.0, 2))
	service.AddPartner(NewDeliveryPartner("P3", "Partner Three", 1.0, 1.0, 1))

	o1 := service.PlaceOrder(NewOrder(factory.NextOrderID(), "R1", "Alice", 3.0, 3.0))
	service.DispatchOrder(o1.OrderID())

	o2 := service.PlaceOrder(NewOrder(factory.NextOrderID(), "R1", "Bob", 4.0, 4.0))
	service.DispatchOrder(o2.OrderID())

	o3 := service.PlaceOrder(NewOrder(factory.NextOrderID(), "R1", "Carol", 5.0, 1.0))
	service.DispatchOrder(o3.OrderID())

	o4 := service.PlaceOrder(NewOrder(factory.NextOrderID(), "R1", "Dave", 6.0, 6.0))
	service.DispatchOrder(o4.OrderID())

	o5 := service.PlaceOrder(NewOrder(factory.NextOrderID(), "R1", "Eve", 7.0, 7.0))
	service.DispatchOrder(o5.OrderID())

	o6 := service.PlaceOrder(NewOrder(factory.NextOrderID(), "R1", "Frank", 8.0, 8.0))
	if _, err := service.DispatchOrder(o6.OrderID()); err != nil {
		if e, ok := err.(*NoPartnerAvailableError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	if _, err := service.MarkDelivered(o1.OrderID()); err != nil {
		if e, ok := err.(*InvalidOrderStateError); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.MarkPickedUp(o1.OrderID())
	service.MarkDelivered(o1.OrderID())

	service.DispatchOrder(o6.OrderID())
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/fooddelivery/
  OrderStatus.java
  Restaurant.java
  DeliveryPartner.java
  Order.java
  OrderIdFactory.java
  DispatchStrategy.java
  NearestPartnerDispatchStrategy.java
  DeliveryObserver.java
  ConsoleDeliveryObserver.java
  DeliveryDispatchService.java
  exceptions/
    NoPartnerAvailableException.java
    InvalidOrderStateException.java
    PartnerCapacityExceededException.java
  Main.java
```

**python**

```python
fooddelivery/
  __init__.py
  restaurant.py
  delivery_partner.py
  order.py
  order_id_factory.py
  dispatch_strategy.py
  delivery_observer.py
  exceptions.py
  delivery_dispatch_service.py
  main.py
```

**cpp**

```cpp
fooddelivery/
  include/
    Restaurant.h
    DeliveryPartner.h
    Order.h
    OrderIdFactory.h
    DispatchStrategy.h
    DeliveryObserver.h
    Exceptions.h
    DeliveryDispatchService.h
  src/
    OrderIdFactory.cpp
    NearestPartnerDispatchStrategy.cpp
    DeliveryDispatchService.cpp
    main.cpp
```

**csharp**

```csharp
fooddelivery/
  Restaurant.cs
  DeliveryPartner.cs
  Order.cs
  OrderIdFactory.cs
  DispatchStrategy.cs
  DeliveryObserver.cs
  Exceptions.cs
  DeliveryDispatchService.cs
  Program.cs
```

**go**

```go
fooddelivery/
  restaurant.go
  delivery_partner.go
  order.go
  order_id_factory.go
  dispatch_strategy.go
  delivery_observer.go
  exceptions.go
  delivery_dispatch_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] tree = {
            "src/main/java/fooddelivery/",
            "  OrderStatus.java",
            "  Restaurant.java",
            "  DeliveryPartner.java",
            "  Order.java",
            "  OrderIdFactory.java",
            "  DispatchStrategy.java",
            "  NearestPartnerDispatchStrategy.java",
            "  DeliveryObserver.java",
            "  ConsoleDeliveryObserver.java",
            "  DeliveryDispatchService.java",
            "  exceptions/",
            "    NoPartnerAvailableException.java",
            "    InvalidOrderStateException.java",
            "    PartnerCapacityExceededException.java",
            "  Main.java"
        };
        for (String line : tree) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why check capacity before distance rather than the other way around? Because a partner who is closest but full cannot actually take the order, so filtering by capacity first keeps the distance comparison meaningful, only comparing partners who could realistically be assigned.
- Why allow batching with no proximity constraint between the batched orders? Because this design intentionally keeps the dispatch algorithm simple, real systems typically add a maximum detour constraint, explicitly called out as a follow-up rather than silently ignored.
- How would you extend this to support partner rejection? Add a new lifecycle transition that reverts an ASSIGNED order back to PLACED and decrements the rejecting partner's load, then re-run dispatchOrder to find a new partner.

---

## Trade-offs & Alternative Designs

- **Nearest-available greedy dispatch vs global route optimization:** greedy nearest-partner dispatch is simple, fast, and easy to reason about, at the cost of not finding the globally optimal assignment across all partners and orders at once; a full route-optimization solver could do better but is far more complex and slower to compute.
- **Fixed capacity per partner vs dynamic capacity based on order size:** a fixed integer capacity is simple to check and reason about, at the cost of not accounting for the fact that some orders are bulkier than others; a weight or volume based capacity would be more realistic but adds meaningfully more bookkeeping.
- **Immediate dispatch failure vs a retry queue:** failing immediately when no partner has capacity is simple and gives the caller a clear signal to act on, at the cost of not automatically retrying as partners free up; a retry queue would smooth over temporary capacity crunches at the cost of added complexity and latency.

---

## Production Considerations & Best Practices

- Persist restaurants, partners, and orders in a database using the schema in the Database Design section, with partner location and load also cached in a fast key-value store for low-latency dispatch.
- Emit dispatch and delivery events to a message queue so downstream systems (customer notifications, partner apps, analytics) can consume them asynchronously instead of via in-process observers.
- Shard partner tracking by geographic region in a large-scale deployment, so a dispatch call only scans nearby partners instead of every partner system-wide.
- Track partner location via periodic GPS updates rather than a static coordinate, and re-run the nearest-partner search against the freshest available location.
