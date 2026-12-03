# Layered Architecture

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/layered-architecture

Open pretty much any real backend codebase and you will find some version of the same shape: a layer that talks to the outside world, a layer that makes business decisions, and a layer that actually touches the database. That shape has a name: **layered architecture**.

It is not a library you import or a clever trick with a diagram full of arrows pointing every direction. It is a rule about who is allowed to talk to whom, and it might be the single most common structural decision in software you will ever run into.

---

## 1. Introduction & Why It Matters

Layered architecture organizes a system into horizontal layers stacked on top of each other, typically a **presentation layer**, a **business layer** and a **data access layer**, where each layer is only allowed to depend on the layer directly below it.

Without this rule, codebases turn into a tangle where a button handler directly writes SQL, a database helper somehow contains pricing logic, and nobody can change one part without accidentally breaking three others. Layered architecture exists specifically to stop that tangle from forming in the first place, by giving every piece of logic exactly one place it is allowed to live.

---

## 2. Real-Life Analogy

![Visitors entering through ground floor reception, work happening on the middle floors, records stored in the basement archive](../images/layered-architecture/1784889684843-910044357.png)

Think of an office building with a strict front desk policy. Visitors walk in through the ground floor reception, that is the only entrance anyone uses. The receptionist does not solve your problem personally, they route you to the right department on one of the middle floors, where the actual business operations happen and decisions get made. If those middle floors need an old file, they send someone down to the basement archive, the records room where everything is actually stored. Nobody wanders straight from the lobby into the basement, and nobody working in the basement makes business decisions, each floor has exactly one job.

![A guest ordering through the front of house waiter while the kitchen cooks and the pantry supplies raw ingredients](../images/layered-architecture/1784889686546-91760594.png)

A restaurant works on the identical shape. A guest never walks into the kitchen and starts cooking, they place an order with the front of house waiter, who is the only one who talks to guests directly. The waiter hands the order to the kitchen, where the chef applies the actual recipe and business rules, salt to taste, cook time, plating. When the chef needs raw ingredients, they pull from the pantry storage, which just holds stock and does not decide what to cook. Each station only ever talks to the station next to it.

---

## 3. Problem It Solves & Definition

Without any structural rule, a growing system tends toward a tangled mess, database queries scattered inside request handling code, business rules duplicated across five different entry points, and no clear place to even look for a piece of logic. Layered architecture solves this by giving every request a fixed, predictable path: it enters through the presentation layer, gets its actual decisions made in the business layer, and only touches storage through the data access layer, never skipping a step.

This also solves a very practical problem: swapping one layer without breaking the others. Replace the database and the business layer should not notice. Replace the web framework and the data access layer should not notice. That is only possible because each layer is isolated from what the others are internally doing.

> **Definition**
> 
> Layered architecture is a way of organizing a system into stacked horizontal layers, typically a presentation layer, a business layer and a data access layer, where each layer only depends on the layer directly beneath it and never reaches past it into a lower layer’s internals.

---

## 4. Key Terminology

- **Presentation layer:** the outermost layer that receives requests, for example a controller, and never contains business rules itself.
- **Business layer:** also called the application or service layer, where the actual rules and decisions live, for example applying a discount.
- **Data access layer:** the layer that talks to storage, for example a database or an in-memory store, and knows nothing about business rules.
- **Layering:** the rule that a layer may only call the layer directly below it, never skip ahead and never reach into a lower layer’s internals.
- **Separation of concerns:** the broader principle layered architecture is one concrete application of, each part of the system owns exactly one kind of responsibility.

---

## 5. Visual Diagram

![Presentation layer depending on the business layer which depends on the data access layer, with a direct skip marked as not allowed](../images/layered-architecture/1784889687987-222953174.png)

Presentation depends on Business, and Business depends on Data Access, and that is the only direction dependencies are allowed to flow. A controller is never allowed to reach straight past the service and into the repository, even though it would technically work, since that quietly breaks the one rule the whole structure is built on.

---

## 6. Syntax & Code Example

There is no special keyword for layered architecture, it is really just plain classes with one clear rule: a controller only ever calls a service, and a service only ever calls a repository.

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderRepository repository = new OrderRepository();
        OrderService service = new OrderService(repository);
        OrderController controller = new OrderController(service);

        Order saved = controller.handleRequest(new Order("Book"));
        System.out.println("Order placed for " + saved.item);
    }
}

class Order {
    String item;

    Order(String item) {
        this.item = item;
    }
}

class OrderRepository {
    Order save(Order order) { // stores the order, nothing else
        return order;
    }
}

class OrderService {
    private final OrderRepository repository; // business layer only knows the repository

    OrderService(OrderRepository repository) {
        this.repository = repository;
    }

    Order placeOrder(Order order) {
        // business rule lives here, never in the controller
        return repository.save(order);
    }
}

class OrderController {
    private final OrderService service; // presentation layer only knows the service

    OrderController(OrderService service) {
        this.service = service;
    }

    Order handleRequest(Order order) {
        return service.placeOrder(order); // never calls repository directly
    }
}

```

**python**

```python
class Order:
    def __init__(self, item):
        self.item = item


class OrderRepository:
    def save(self, order):  # stores the order, nothing else
        return order


class OrderService:
    def __init__(self, repository):
        self.repository = repository  # business layer only knows the repository

    def place_order(self, order):
        # business rule lives here, never in the controller
        return self.repository.save(order)


class OrderController:
    def __init__(self, service):
        self.service = service  # presentation layer only knows the service

    def handle_request(self, order):
        return self.service.place_order(order)  # never calls repository directly


def main():
    repository = OrderRepository()
    service = OrderService(repository)
    controller = OrderController(service)

    saved = controller.handle_request(Order("Book"))
    print(f"Order placed for {saved.item}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Order {
    string item;
};

class OrderRepository {
public:
    Order save(Order order) { // stores the order, nothing else
        return order;
    }
};

class OrderService {
private:
    OrderRepository& repository; // business layer only knows the repository

public:
    OrderService(OrderRepository& repository) : repository(repository) {}

    Order placeOrder(Order order) {
        // business rule lives here, never in the controller
        return repository.save(order);
    }
};

class OrderController {
private:
    OrderService& service; // presentation layer only knows the service

public:
    OrderController(OrderService& service) : service(service) {}

    Order handleRequest(Order order) {
        return service.placeOrder(order); // never calls repository directly
    }
};

int main() {
    OrderRepository repository;
    OrderService service(repository);
    OrderController controller(service);

    Order saved = controller.handleRequest(Order{"Book"});
    cout << "Order placed for " << saved.item << endl;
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
        OrderRepository repository = new OrderRepository();
        OrderService service = new OrderService(repository);
        OrderController controller = new OrderController(service);

        Order saved = controller.HandleRequest(new Order("Book"));
        Console.WriteLine("Order placed for " + saved.Item);
    }
}

class Order
{
    public string Item;

    public Order(string item)
    {
        Item = item;
    }
}

class OrderRepository
{
    public Order Save(Order order)
    {
        return order;
    }
}

class OrderService
{
    private readonly OrderRepository repository;

    public OrderService(OrderRepository repository)
    {
        this.repository = repository;
    }

    public Order PlaceOrder(Order order)
    {
        return repository.Save(order);
    }
}

class OrderController
{
    private readonly OrderService service;

    public OrderController(OrderService service)
    {
        this.service = service;
    }

    public Order HandleRequest(Order order)
    {
        return service.PlaceOrder(order);
    }
}

```

**go**

```go
package main

import "fmt"

type Order struct {
	item string
}

type OrderRepository struct{}

func (r *OrderRepository) Save(order *Order) *Order {
	return order
}

type OrderService struct {
	repository *OrderRepository
}

func NewOrderService(repository *OrderRepository) *OrderService {
	return &OrderService{repository: repository}
}

func (s *OrderService) PlaceOrder(order *Order) *Order {
	return s.repository.Save(order)
}

type OrderController struct {
	service *OrderService
}

func NewOrderController(service *OrderService) *OrderController {
	return &OrderController{service: service}
}

func (c *OrderController) HandleRequest(order *Order) *Order {
	return c.service.PlaceOrder(order)
}

func main() {
	repository := &OrderRepository{}
	service := NewOrderService(repository)
	controller := NewOrderController(service)

	saved := controller.HandleRequest(&Order{item: "Book"})
	fmt.Println("Order placed for " + saved.item)
}

```

Now here is the full runnable version, with a real business rule, a bulk discount, sitting in the service layer, and an in-memory store standing in for a database in the repository layer:

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        OrderRepository repository = new OrderRepository();
        OrderService service = new OrderService(repository);
        OrderController controller = new OrderController(service);

        controller.handlePlaceOrder("Asha", 150); // above 100, discount applies
        controller.handlePlaceOrder("Raj", 40);    // below 100, no discount
    }
}

// Data model shared by all layers
class Order {
    int orderId;
    String customerName;
    double amount;

    Order(int orderId, String customerName, double amount) {
        this.orderId = orderId;
        this.customerName = customerName;
        this.amount = amount;
    }
}

// Data Access Layer
class OrderRepository {
    private final Map<Integer, Order> store = new HashMap<>(); // stands in for a real database
    private int nextId = 1;

    Order save(Order order) {
        order.orderId = nextId++;
        store.put(order.orderId, order); // pure storage, no business rules here
        return order;
    }

    Order findById(int orderId) {
        return store.get(orderId);
    }
}

// Business Layer
class OrderService {
    private final OrderRepository repository; // service only ever talks to the layer below it

    OrderService(OrderRepository repository) {
        this.repository = repository;
    }

    Order placeOrder(String customerName, double amount) {
        double finalAmount = amount;
        if (amount > 100) {
            finalAmount = amount * 0.9; // business rule: bulk discount lives here, nowhere else
        }
        Order order = new Order(0, customerName, finalAmount);
        return repository.save(order); // hands off to data access, never touches storage itself
    }
}

// Presentation Layer
class OrderController {
    private final OrderService service; // controller only ever talks to the layer below it

    OrderController(OrderService service) {
        this.service = service;
    }

    void handlePlaceOrder(String customerName, double amount) {
        Order saved = service.placeOrder(customerName, amount); // never reaches into the repository directly
        System.out.println("Order #" + saved.orderId + " for " + saved.customerName + " confirmed at " + saved.amount);
    }
}

```

**python**

```python
# Data model shared by all layers
class Order:
    def __init__(self, order_id, customer_name, amount):
        self.order_id = order_id
        self.customer_name = customer_name
        self.amount = amount


# Data Access Layer
class OrderRepository:
    def __init__(self):
        self.store = {}  # stands in for a real database
        self.next_id = 1

    def save(self, order):
        order.order_id = self.next_id
        self.next_id += 1
        self.store[order.order_id] = order  # pure storage, no business rules here
        return order

    def find_by_id(self, order_id):
        return self.store.get(order_id)


# Business Layer
class OrderService:
    def __init__(self, repository):
        self.repository = repository  # service only ever talks to the layer below it

    def place_order(self, customer_name, amount):
        final_amount = float(amount)
        if amount > 100:
            final_amount = amount * 0.9  # business rule: bulk discount lives here, nowhere else
        order = Order(0, customer_name, final_amount)
        return self.repository.save(order)  # hands off to data access, never touches storage itself


# Presentation Layer
class OrderController:
    def __init__(self, service):
        self.service = service  # controller only ever talks to the layer below it

    def handle_place_order(self, customer_name, amount):
        saved = self.service.place_order(customer_name, amount)  # never reaches into the repository directly
        print(f"Order #{saved.order_id} for {saved.customer_name} confirmed at {saved.amount}")


if __name__ == "__main__":
    repository = OrderRepository()
    service = OrderService(repository)
    controller = OrderController(service)

    controller.handle_place_order("Asha", 150)  # above 100, discount applies
    controller.handle_place_order("Raj", 40)     # below 100, no discount

```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
#include <string>
#include <unordered_map>
using namespace std;

// Data model shared by all layers
struct Order {
    int orderId;
    string customerName;
    double amount;
};

// Data Access Layer
class OrderRepository {
private:
    unordered_map<int, Order> store; // stands in for a real database
    int nextId = 1;

public:
    Order save(Order order) {
        order.orderId = nextId++;
        store[order.orderId] = order; // pure storage, no business rules here
        return order;
    }

    Order findById(int orderId) {
        return store[orderId];
    }
};

// Business Layer
class OrderService {
private:
    OrderRepository& repository; // service only ever talks to the layer below it

public:
    OrderService(OrderRepository& repository) : repository(repository) {}

    Order placeOrder(string customerName, double amount) {
        double finalAmount = amount;
        if (amount > 100) {
            finalAmount = amount * 0.9; // business rule: bulk discount lives here, nowhere else
        }
        Order order{0, customerName, finalAmount};
        return repository.save(order); // hands off to data access, never touches storage itself
    }
};

// Presentation Layer
class OrderController {
private:
    OrderService& service; // controller only ever talks to the layer below it

public:
    OrderController(OrderService& service) : service(service) {}

    void handlePlaceOrder(string customerName, double amount) {
        Order saved = service.placeOrder(customerName, amount); // never reaches into the repository directly
        cout << "Order #" << saved.orderId << " for " << saved.customerName << " confirmed at " << fixed << setprecision(1) << saved.amount << endl;
    }
};

int main() {
    OrderRepository repository;
    OrderService service(repository);
    OrderController controller(service);

    controller.handlePlaceOrder("Asha", 150); // above 100, discount applies
    controller.handlePlaceOrder("Raj", 40);    // below 100, no discount
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        OrderRepository repository = new OrderRepository();
        OrderService service = new OrderService(repository);
        OrderController controller = new OrderController(service);

        controller.HandlePlaceOrder("Asha", 150);
        controller.HandlePlaceOrder("Raj", 40);
    }
}

class Order
{
    public int OrderId;
    public string CustomerName;
    public double Amount;

    public Order(int orderId, string customerName, double amount)
    {
        OrderId = orderId;
        CustomerName = customerName;
        Amount = amount;
    }
}

class OrderRepository
{
    private readonly Dictionary<int, Order> store = new Dictionary<int, Order>();
    private int nextId = 1;

    public Order Save(Order order)
    {
        order.OrderId = nextId++;
        store[order.OrderId] = order;
        return order;
    }

    public Order FindById(int orderId)
    {
        Order order;
        return store.TryGetValue(orderId, out order) ? order : null;
    }
}

class OrderService
{
    private readonly OrderRepository repository;

    public OrderService(OrderRepository repository)
    {
        this.repository = repository;
    }

    public Order PlaceOrder(string customerName, double amount)
    {
        double finalAmount = amount;
        if (amount > 100)
        {
            finalAmount = amount * 0.9;
        }
        Order order = new Order(0, customerName, finalAmount);
        return repository.Save(order);
    }
}

class OrderController
{
    private readonly OrderService service;

    public OrderController(OrderService service)
    {
        this.service = service;
    }

    public void HandlePlaceOrder(string customerName, double amount)
    {
        Order saved = service.PlaceOrder(customerName, amount);
        Console.WriteLine("Order #" + saved.OrderId + " for " + saved.CustomerName + " confirmed at " + saved.Amount.ToString("0.0", CultureInfo.InvariantCulture));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type Order struct {
	orderID      int
	customerName string
	amount       float64
}

type OrderRepository struct {
	store  map[int]*Order
	nextID int
}

func NewOrderRepository() *OrderRepository {
	return &OrderRepository{store: make(map[int]*Order), nextID: 1}
}

func (r *OrderRepository) Save(order *Order) *Order {
	order.orderID = r.nextID
	r.nextID++
	r.store[order.orderID] = order
	return order
}

func (r *OrderRepository) FindByID(orderID int) *Order {
	return r.store[orderID]
}

type OrderService struct {
	repository *OrderRepository
}

func NewOrderService(repository *OrderRepository) *OrderService {
	return &OrderService{repository: repository}
}

func (s *OrderService) PlaceOrder(customerName string, amount float64) *Order {
	finalAmount := amount
	if amount > 100 {
		finalAmount = amount * 0.9
	}
	order := &Order{orderID: 0, customerName: customerName, amount: finalAmount}
	return s.repository.Save(order)
}

type OrderController struct {
	service *OrderService
}

func NewOrderController(service *OrderService) *OrderController {
	return &OrderController{service: service}
}

func (c *OrderController) HandlePlaceOrder(customerName string, amount float64) {
	saved := c.service.PlaceOrder(customerName, amount)
	fmt.Println("Order #" + strconv.Itoa(saved.orderID) + " for " + saved.customerName + " confirmed at " + strconv.FormatFloat(saved.amount, 'f', 1, 64))
}

func main() {
	repository := NewOrderRepository()
	service := NewOrderService(repository)
	controller := NewOrderController(service)

	controller.HandlePlaceOrder("Asha", 150)
	controller.HandlePlaceOrder("Raj", 40)
}

```

---

## 7. Code Breakdown

- **OrderRepository** is the only class that touches the store, it has zero knowledge of discounts or requests, purely persistence.
- **OrderService.placeOrder()** is where the actual business rule lives, the ten percent discount above 100, and it is the only place that rule is written.
- **OrderController.handlePlaceOrder()** receives the request and immediately hands it to the service, it never touches OrderRepository directly, even though nothing stops it syntactically.
- **The constructor chain**, controller holds a service, service holds a repository, is what enforces the one way dependency direction at the object level, not just as a convention.

---

## 8. Dry Run & Request Flow

![A request traveling down from the controller to the service to the repository in order](../images/layered-architecture/1784889689528-945076093.png)

Follow controller.handlePlaceOrder("Asha", 150) step by step, the call travels strictly downward, controller to service to repository, never sideways and never skipping a level.

![The saved order traveling back up from the repository through the service to the controller](../images/layered-architecture/1784889691040-904889844.png)

Once the repository saves the order, the result travels back up the exact same path in reverse, repository to service to controller, each layer only ever handing data to the one that called it.

| Step | Call | What Happens |
|---|---|---|
| 1 | controller.handlePlaceOrder("Asha", 150) | Controller receives the request and immediately calls service.placeOrder, it does not inspect or transform the amount itself. |
| 2 | service.placeOrder("Asha", 150) | Service sees the amount is above 100, applies the ten percent discount, the final amount becomes 135. |
| 3 | repository.save(order) | Repository assigns orderId 1 and stores the order, this is the only place anything is actually persisted. |
| 4 | result returns up through service to controller | Controller prints that order #1 for Asha is confirmed at 135, the response reaches the caller through the same chain that was called. |

---

## 9. Behind the Scenes (Interfaces Keep Layers Swappable)

### 9.1 Layers Communicate Through Contracts, Not Concrete Details

![The business layer depending on a repository interface, with two different concrete implementations swappable behind it](../images/layered-architecture/1784889692498-965908155.png)

Notice OrderService depends on OrderRepository by type, not by any specific storage technology, and in a real system OrderRepository would usually be an interface rather than a concrete in-memory map. That is what actually makes layers swappable: OrderService only ever calls save() and findById(), it has no idea whether those methods write to memory, a relational database, or a document store, and it should not need to know.

### 9.2 Data Crosses Layers As Plain Objects

The Order object that moves through all three layers is a plain, boring data holder. It has no business logic and no database logic baked into it, so a real system often uses a separate DTO to cross the presentation boundary and a slightly different persistence model to cross the data boundary, keeping each layer’s own shape free to evolve independently.

---

## 10. Real-World Use Cases & Industry Examples

![A request entering the presentation layer, flowing down to business and data access, and the result flowing back up the same path](../images/layered-architecture/1784889694200-446308301.png)

- **E-commerce:** a CheckoutController receives the request, a PricingService applies discounts and tax rules, an OrderRepository persists the final order.
- **Banking:** an AccountController exposes transfer endpoints, a TransferService enforces daily limits and fraud checks, a LedgerRepository writes the actual transaction record.
- **Social Media:** a FeedController serves a user’s feed request, a RankingService decides post order and filtering, a PostRepository fetches the raw posts from storage.
- **Gaming:** a MatchController accepts a matchmaking request, a MatchmakingService applies skill based pairing rules, a PlayerRepository looks up player ratings from storage.

This exact three layer shape is baked directly into one of the most widely used web frameworks around:

![A typical Spring Boot request flowing through a REST controller, a service and a data repository into the database](../images/layered-architecture/1784889695592-271637887.png)

A typical Spring Boot application layers itself almost identically: a class annotated @RestController receives HTTP requests, hands off to a class annotated @Service that holds the actual business logic, which in turn calls a @Repository interface that Spring Data implements for you, talking to the database, an almost exact match for presentation, business and data access.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Each layer can be understood, tested and changed in isolation, without needing to reason about the whole system at once. | Simple features can require touching all three layers just to pass one value through, which can feel like unnecessary ceremony. |
| Swapping one layer, a new database or a new UI, does not force changes in the others, as long as the contract between layers stays the same. | A strict layer to layer rule can slow teams down if applied rigidly even where a shortcut would be harmless and safe. |
| Clear ownership boundaries make it obvious where a given piece of logic belongs, and where to look for it later. | Poorly kept boundaries silently rot back into a tangle, since nothing at runtime actually stops a controller from calling a repository directly. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Letting the controller skip the service and call the repository directly, just because it is faster to wire up in the moment.
- Leaking business rules into the presentation layer, formatting a response is fine there, decisions like discounts and eligibility are not.
- Leaking business rules into the data access layer, a repository method that decides pricing has quietly become two layers at once.
- Treating layered architecture as only a folder naming exercise, controllers, services and repositories folders with no actual enforcement of who calls whom.

### 12.2 Best Practices

- Keep each layer talking only to the layer directly below it, and enforce it in code review, not just in a diagram.
- Push business rules as far down out of the presentation layer as possible, a controller should orchestrate, not decide.
- Depend on an interface for the layer below where it is likely to change, a database or an external service, so it can be swapped without touching the layer above.
- Let each layer be tested on its own, a repository backed by an in-memory fake standing in for the database, a service backed by a fake repository, and so on.

---

## 13. Key Takeaways & Cheat Sheet

- Layered architecture stacks a system into horizontal layers, commonly presentation, business and data access, each with exactly one job.
- A layer may only depend on the layer directly below it, never skip ahead and never reach sideways into another layer’s internals.
- Requests flow down through the layers in order, and results flow back up through the exact same path in reverse.
- The real benefit is isolation, you can change or replace one layer, the database, the UI, without rewriting the others, as long as the contract between them holds.

| Layer | Typical Role | Example Class |
|---|---|---|
| Presentation | Receives requests, formats responses, contains no business rules | OrderController |
| Business | Applies rules and decisions, the actual logic of the system | OrderService |
| Data Access | Reads and writes storage, knows nothing about business rules | OrderRepository |

> **Interview tip**
> 
> If asked to defend layered architecture in an interview, the strongest answer is not just naming the layers, it is explaining the rule: a layer only calls the layer directly below it, which is exactly what makes any single layer replaceable without the others even noticing.
