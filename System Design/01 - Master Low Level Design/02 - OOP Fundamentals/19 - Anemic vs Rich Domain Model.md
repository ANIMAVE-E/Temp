# Anemic vs Rich Domain Model

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/anemic-vs-rich-domain-model

One of the most important and debated questions in OOP and domain design: should your objects just hold data, or should they also know how to behave? The answer shapes everything code structure, testability, maintainability, and how clearly your code reflects the business.

---

## 1. The Core Question

In object-oriented programming, every object can have two things: **data** (fields) and **behaviour**(methods). The question is: how much should a domain object know about what it can do?

This diagram compares two ways of designing domain objects: the Anemic Domain Model and the Rich Domain Model. The Rich Domain Model is the approach encouraged by Domain-Driven Design (DDD).

### 1. Anemic Domain Model

In an **Anemic Domain Model**, objects only contain data. They have fields, getters, and setters, but very little or no business behavior.

In the diagram, the `Order` class only stores data such as `id`, `status`, and `total`. Operations like `cancelOrder()`, `shipOrder()`, and `calculateTotal()` are placed inside a separate `OrderService`.

As a result, business logic becomes scattered across multiple service classes, while domain objects become simple data containers.

The key problem is:

> **The object knows its data but doesn't know how to use it.**

---

### 2. Rich Domain Model

In a **Rich Domain Model**, objects contain both data and behavior.

In the diagram, the `Order` object not only stores `id`, `status`, and `total`, but also contains methods such as `cancel()`, `ship()`, and `calculateTotal()`.

These methods enforce business rules directly inside the object. For example, the `cancel()` method can check whether the order has already been shipped before allowing cancellation.

The key idea is:

> **The object owns both its data and the business rules related to that data.**

Services become much thinner and mainly coordinate between objects rather than containing all the business logic.

**ORIGIN OF THE TERM**

Martin Fowler coined "**Anemic Domain Model**" in 2003 and called it an anti-pattern a violation of the basic principles of OOP. The irony is that it's also the most common pattern in enterprise Java, often baked in by frameworks that encourage separating data classes from service classes.

---

## 2. What is an Anemic Domain Model?

An anemic domain model has classes that look like domain objects they have the right names (`Order`, `Customer`, `Product`) but they contain almost nothing except fields and getters/setters. Every piece of logic lives in a separate service class.

> **Note**
> 
> **ANALOGY: A PUPPET WITH NO STRINGS**
> 
> Imagine a puppet that can only be posed by an external puppeteer it has no ability to move on its own. Every action requires the puppeteer to reach in and manually manipulate it. 
> 
> The puppet has shape (data) but no agency (behaviour). An anemic model is that puppet it has structure but no intelligence. The services are the puppeteers.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Order order = new Order();
        order.setStatus("PLACED");
        List<Item> items = new ArrayList<>();
        items.add(new Item(250.0, 2));
        items.add(new Item(100.0, 1));
        order.setItems(items);

        OrderService service = new OrderService();
        order.setTotal(service.calculateTotal(order));
        System.out.println("Total: " + String.format("%.2f", order.getTotal()));

        service.shipOrder(order);
        System.out.println("After shipOrder: " + order.getStatus());

        service.cancelOrder(order);
        System.out.println("After cancelOrder: " + order.getStatus());

        order.setStatus("CANCELLED");
        System.out.println("After direct setStatus: " + order.getStatus());
    }
}

// Anemic — Order is just a data bag
class Order {
    private String      id;
    private String      status;
    private List<Item>  items;
    private double      total;
    private String      customerId;

    // Only getters and setters — nothing else
    public String getStatus()          { return status; }
    public void   setStatus(String s)   { this.status = s; }
    public double getTotal()            { return total; }
    public void   setTotal(double t)   { this.total = t; }
    public List<Item> getItems()        { return items; }
    public void   setItems(List<Item> i){ this.items = i; }
    // ... 10 more getters/setters
}

class Item {
    private final double price;
    private final int    quantity;

    Item(double price, int quantity) {
        this.price = price;
        this.quantity = quantity;
    }

    public double getPrice()  { return price; }
    public int    getQuantity() { return quantity; }
}

// ALL logic in services — Order knows nothing
class OrderService {

    public void cancelOrder(Order order) {
        if (!"SHIPPED".equals(order.getStatus())) {
            order.setStatus("CANCELLED");
        }
    }

    public void shipOrder(Order order) {
        if ("PLACED".equals(order.getStatus()) && !order.getItems().isEmpty()) {
            order.setStatus("SHIPPED");
        }
    }

    public double calculateTotal(Order order) {
        return order.getItems().stream()
                    .mapToDouble(i -> i.getPrice() * i.getQuantity())
                    .sum();
    }
}
```

**python**

```python
class Item:
    def __init__(self, price, quantity):
        self._price = price
        self._quantity = quantity

    def get_price(self):
        return self._price

    def get_quantity(self):
        return self._quantity


# Anemic: Order is just a data bag
class Order:
    def __init__(self):
        self._id = None
        self._status = None
        self._items = []
        self._total = 0.0
        self._customer_id = None

    # Only getters and setters, nothing else
    def get_status(self):
        return self._status

    def set_status(self, s):
        self._status = s

    def get_total(self):
        return self._total

    def set_total(self, t):
        self._total = t

    def get_items(self):
        return self._items

    def set_items(self, i):
        self._items = i


# ALL logic in services: Order knows nothing
class OrderService:
    def cancel_order(self, order):
        if order.get_status() != "SHIPPED":
            order.set_status("CANCELLED")

    def ship_order(self, order):
        if order.get_status() == "PLACED" and order.get_items():
            order.set_status("SHIPPED")

    def calculate_total(self, order):
        return sum(i.get_price() * i.get_quantity() for i in order.get_items())


def main():
    order = Order()
    order.set_status("PLACED")
    order.set_items([Item(250.0, 2), Item(100.0, 1)])

    service = OrderService()
    order.set_total(service.calculate_total(order))
    print(f"Total: {order.get_total():.2f}")

    service.ship_order(order)
    print("After shipOrder: " + order.get_status())

    service.cancel_order(order)
    print("After cancelOrder: " + order.get_status())

    order.set_status("CANCELLED")
    print("After direct setStatus: " + order.get_status())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

// Item has price/quantity fields
class Item {
public:
    Item(double price, int quantity) : price(price), quantity(quantity) {}
    double getPrice() const { return price; }
    int getQuantity() const { return quantity; }
private:
    double price = 0.0;
    int quantity = 0;
};

// Anemic — Order is just a data bag
class Order {
public:
    string getStatus() const              { return status; }
    void   setStatus(const string& s)     { status = s; }
    double getTotal() const               { return total; }
    void   setTotal(double t)             { total = t; }
    vector<Item> getItems() const         { return items; }
    void   setItems(const vector<Item>& i){ items = i; }
    // ... 10 more getters/setters

private:
    string id;
    string status;
    vector<Item> items;
    double total = 0.0;
    string customerId;
};

// ALL logic in services — Order knows nothing
class OrderService {
public:
    void cancelOrder(Order& order) {
        if (order.getStatus() != "SHIPPED") {
            order.setStatus("CANCELLED");
        }
    }

    void shipOrder(Order& order) {
        if (order.getStatus() == "PLACED" && !order.getItems().empty()) {
            order.setStatus("SHIPPED");
        }
    }

    double calculateTotal(const Order& order) {
        double sum = 0.0;
        for (const auto& item : order.getItems()) {
            sum += item.getPrice() * item.getQuantity();
        }
        return sum;
    }
};

int main() {
    Order order;
    order.setStatus("PLACED");
    vector<Item> items;
    items.push_back(Item(250.0, 2));
    items.push_back(Item(100.0, 1));
    order.setItems(items);

    OrderService service;
    order.setTotal(service.calculateTotal(order));
    char buf[32];
    snprintf(buf, sizeof(buf), "%.2f", order.getTotal());
    cout << "Total: " << buf << endl;

    service.shipOrder(order);
    cout << "After shipOrder: " << order.getStatus() << endl;

    service.cancelOrder(order);
    cout << "After cancelOrder: " << order.getStatus() << endl;

    order.setStatus("CANCELLED");
    cout << "After direct setStatus: " << order.getStatus() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        Order order = new Order();
        order.SetStatus("PLACED");
        List<Item> items = new List<Item>();
        items.Add(new Item(250.0, 2));
        items.Add(new Item(100.0, 1));
        order.SetItems(items);

        OrderService service = new OrderService();
        order.SetTotal(service.CalculateTotal(order));
        Console.WriteLine("Total: " + order.GetTotal().ToString("F2", CultureInfo.InvariantCulture));

        service.ShipOrder(order);
        Console.WriteLine("After shipOrder: " + order.GetStatus());

        service.CancelOrder(order);
        Console.WriteLine("After cancelOrder: " + order.GetStatus());

        order.SetStatus("CANCELLED");
        Console.WriteLine("After direct setStatus: " + order.GetStatus());
    }
}

// Anemic: Order is just a data bag
class Order
{
    private string id;
    private string status;
    private List<Item> items;
    private double total;
    private string customerId;

    // Only getters and setters, nothing else
    public string GetStatus() { return status; }
    public void SetStatus(string s) { status = s; }
    public double GetTotal() { return total; }
    public void SetTotal(double t) { total = t; }
    public List<Item> GetItems() { return items; }
    public void SetItems(List<Item> i) { items = i; }
}

class Item
{
    private readonly double price;
    private readonly int quantity;

    public Item(double price, int quantity)
    {
        this.price = price;
        this.quantity = quantity;
    }

    public double GetPrice() { return price; }
    public int GetQuantity() { return quantity; }
}

// ALL logic in services: Order knows nothing
class OrderService
{
    public void CancelOrder(Order order)
    {
        if (order.GetStatus() != "SHIPPED")
        {
            order.SetStatus("CANCELLED");
        }
    }

    public void ShipOrder(Order order)
    {
        if (order.GetStatus() == "PLACED" && order.GetItems().Count > 0)
        {
            order.SetStatus("SHIPPED");
        }
    }

    public double CalculateTotal(Order order)
    {
        return order.GetItems().Sum(i => i.GetPrice() * i.GetQuantity());
    }
}
```

**go**

```go
package main

import "fmt"

type Item struct {
	price    float64
	quantity int
}

func NewItem(price float64, quantity int) Item {
	return Item{price: price, quantity: quantity}
}

func (i Item) GetPrice() float64 { return i.price }
func (i Item) GetQuantity() int  { return i.quantity }

// Anemic: Order is just a data bag
type Order struct {
	id         string
	status     string
	items      []Item
	total      float64
	customerID string
}

// Only getters and setters, nothing else
func (o *Order) GetStatus() string     { return o.status }
func (o *Order) SetStatus(s string)    { o.status = s }
func (o *Order) GetTotal() float64     { return o.total }
func (o *Order) SetTotal(t float64)    { o.total = t }
func (o *Order) GetItems() []Item      { return o.items }
func (o *Order) SetItems(items []Item) { o.items = items }

// ALL logic in services: Order knows nothing
type OrderService struct{}

func (s OrderService) CancelOrder(order *Order) {
	if order.GetStatus() != "SHIPPED" {
		order.SetStatus("CANCELLED")
	}
}

func (s OrderService) ShipOrder(order *Order) {
	if order.GetStatus() == "PLACED" && len(order.GetItems()) > 0 {
		order.SetStatus("SHIPPED")
	}
}

func (s OrderService) CalculateTotal(order *Order) float64 {
	sum := 0.0
	for _, i := range order.GetItems() {
		sum += i.GetPrice() * float64(i.GetQuantity())
	}
	return sum
}

func main() {
	order := &Order{}
	order.SetStatus("PLACED")
	order.SetItems([]Item{NewItem(250.0, 2), NewItem(100.0, 1)})

	service := OrderService{}
	order.SetTotal(service.CalculateTotal(order))
	fmt.Printf("Total: %.2f\n", order.GetTotal())

	service.ShipOrder(order)
	fmt.Println("After shipOrder: " + order.GetStatus())

	service.CancelOrder(order)
	fmt.Println("After cancelOrder: " + order.GetStatus())

	order.SetStatus("CANCELLED")
	fmt.Println("After direct setStatus: " + order.GetStatus())
}
```

This looks organised everything in one service. But it has deep problems that only become visible as the codebase grows.

---

## 3. What is a Rich Domain Model?

A rich domain model puts behaviour where it belongs inside the objects that own the data. An `Order` object knows how to cancel itself, how to add items, how to validate its own state. Services exist only to coordinate between objects, not to make all the decisions for them.

> **Note**
> 
> **ANALOGY: A SELF-DRIVING CAR VS A REMOTE-CONTROLLED CAR**
> 
> A remote-controlled car relies entirely on an external operator to decide every move turn left, accelerate, brake. That's anemic. A self-driving car has its own intelligence: it knows the rules of the road, it detects obstacles, it makes its own decisions. The driver (service) tells it the destination the car handles how. That's a rich model.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Order draft = new Order("O-1", OrderStatus.DRAFT);
        draft.addItem(new ProductId("P-1"), 2, new Money(500.0));
        draft.addItem(new ProductId("P-2"), 1, new Money(250.0));
        System.out.println("O-1 total: " + draft.getTotal());
        System.out.println("O-1 status: " + draft.getStatus());
        System.out.println("O-1 cancellable: " + draft.isCancellable());
        tryAction("Ship O-1", () -> draft.ship());

        Order placed = new Order("O-2", OrderStatus.PLACED);
        tryAction("Add item to O-2", () -> placed.addItem(new ProductId("P-3"), 1, new Money(99.0)));
        tryAction("Ship O-2", () -> placed.ship());
        placed.cancel();
        System.out.println("O-2 status: " + placed.getStatus());

        Order shipped = new Order("O-3", OrderStatus.SHIPPED);
        System.out.println("O-3 cancellable: " + shipped.isCancellable());
        tryAction("Cancel O-3", () -> shipped.cancel());
    }

    static void tryAction(String label, Runnable action) {
        try {
            action.run();
            System.out.println(label + ": done");
        } catch (DomainException e) {
            System.out.println(label + " refused: " + e.getMessage());
        }
    }
}

enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException extends RuntimeException {
    DomainException(String message) {
        super(message);
    }
}

class ProductId {
    private final String value;

    ProductId(String value) {
        this.value = value;
    }

    public String value() { return value; }
}

class Money {
    static final Money ZERO = new Money(0.0);

    private final double amount;

    Money(double amount) {
        this.amount = amount;
    }

    public Money add(Money other) { return new Money(amount + other.amount); }
    public Money multiply(int factor) { return new Money(amount * factor); }

    @Override
    public String toString() { return String.format("%.2f", amount); }
}

class OrderItem {
    private final ProductId productId;
    private final int       quantity;
    private final Money     unitPrice;

    OrderItem(ProductId productId, int quantity, Money unitPrice) {
        this.productId = productId;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
    }

    public ProductId productId() { return productId; }
    public int       quantity()  { return quantity; }
    public Money     unitPrice() { return unitPrice; }
}

// Rich — Order has behaviour and enforces its own rules
class Order {
    private final String     id;
    private       OrderStatus status;
    private final List<OrderItem> items = new ArrayList<>();
    private       Money       total;

    Order(String id, OrderStatus status) {
        this.id = id;
        this.status = status;
        this.total = Money.ZERO;
    }

    // Cancel knows the rule — no external service needed
    public void cancel() {
        if (status == OrderStatus.SHIPPED)
            throw new DomainException("Cannot cancel a shipped order");
        if (status == OrderStatus.DELIVERED)
            throw new DomainException("Cannot cancel a delivered order");
        this.status = OrderStatus.CANCELLED;
    }

    // Ship knows what it takes to be ready to ship
    public void ship() {
        if (status != OrderStatus.PLACED)
            throw new DomainException("Only placed orders can be shipped");
        if (items.isEmpty())
            throw new DomainException("Cannot ship an empty order");
        this.status = OrderStatus.SHIPPED;
    }

    // Adding items recalculates total — invariant maintained automatically
    public void addItem(ProductId productId, int qty, Money unitPrice) {
        if (status != OrderStatus.DRAFT)
            throw new DomainException("Cannot add items to a non-draft order");
        items.add(new OrderItem(productId, qty, unitPrice));
        recalculateTotal();
    }

    private void recalculateTotal() {
        total = items.stream()
                     .map(i -> i.unitPrice().multiply(i.quantity()))
                     .reduce(Money.ZERO, Money::add);
    }

    public boolean isCancellable() {
        return status == OrderStatus.DRAFT || status == OrderStatus.PLACED;
    }

    public OrderStatus getStatus() { return status; }
    public Money       getTotal()  { return total; }
}
```

**python**

```python
from enum import Enum


class OrderStatus(Enum):
    DRAFT = "DRAFT"
    PLACED = "PLACED"
    SHIPPED = "SHIPPED"
    DELIVERED = "DELIVERED"
    CANCELLED = "CANCELLED"


class DomainException(Exception):
    pass


class ProductId:
    def __init__(self, value):
        self._value = value

    def value(self):
        return self._value


class Money:
    def __init__(self, amount):
        self._amount = amount

    def add(self, other):
        return Money(self._amount + other._amount)

    def multiply(self, factor):
        return Money(self._amount * factor)

    def __str__(self):
        return f"{self._amount:.2f}"


Money.ZERO = Money(0.0)


class OrderItem:
    def __init__(self, product_id, quantity, unit_price):
        self._product_id = product_id
        self._quantity = quantity
        self._unit_price = unit_price

    def product_id(self):
        return self._product_id

    def quantity(self):
        return self._quantity

    def unit_price(self):
        return self._unit_price


# Rich: Order has behaviour and enforces its own rules
class Order:
    def __init__(self, order_id, status):
        self._id = order_id
        self._status = status
        self._items = []
        self._total = Money.ZERO

    # Cancel knows the rule, no external service needed
    def cancel(self):
        if self._status == OrderStatus.SHIPPED:
            raise DomainException("Cannot cancel a shipped order")
        if self._status == OrderStatus.DELIVERED:
            raise DomainException("Cannot cancel a delivered order")
        self._status = OrderStatus.CANCELLED

    # Ship knows what it takes to be ready to ship
    def ship(self):
        if self._status != OrderStatus.PLACED:
            raise DomainException("Only placed orders can be shipped")
        if not self._items:
            raise DomainException("Cannot ship an empty order")
        self._status = OrderStatus.SHIPPED

    # Adding items recalculates total, invariant maintained automatically
    def add_item(self, product_id, qty, unit_price):
        if self._status != OrderStatus.DRAFT:
            raise DomainException("Cannot add items to a non-draft order")
        self._items.append(OrderItem(product_id, qty, unit_price))
        self._recalculate_total()

    def _recalculate_total(self):
        total = Money.ZERO
        for i in self._items:
            total = total.add(i.unit_price().multiply(i.quantity()))
        self._total = total

    def is_cancellable(self):
        return self._status in (OrderStatus.DRAFT, OrderStatus.PLACED)

    def get_status(self):
        return self._status

    def get_total(self):
        return self._total


def try_action(label, action):
    try:
        action()
        print(f"{label}: done")
    except DomainException as e:
        print(f"{label} refused: {e}")


def main():
    draft = Order("O-1", OrderStatus.DRAFT)
    draft.add_item(ProductId("P-1"), 2, Money(500.0))
    draft.add_item(ProductId("P-2"), 1, Money(250.0))
    print(f"O-1 total: {draft.get_total()}")
    print(f"O-1 status: {draft.get_status().name}")
    print(f"O-1 cancellable: {str(draft.is_cancellable()).lower()}")
    try_action("Ship O-1", draft.ship)

    placed = Order("O-2", OrderStatus.PLACED)
    try_action("Add item to O-2", lambda: placed.add_item(ProductId("P-3"), 1, Money(99.0)))
    try_action("Ship O-2", placed.ship)
    placed.cancel()
    print(f"O-2 status: {placed.get_status().name}")

    shipped = Order("O-3", OrderStatus.SHIPPED)
    print(f"O-3 cancellable: {str(shipped.is_cancellable()).lower()}")
    try_action("Cancel O-3", shipped.cancel)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>
#include <functional>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

enum class OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED };

string toString(OrderStatus s) {
    switch (s) {
        case OrderStatus::DRAFT: return "DRAFT";
        case OrderStatus::PLACED: return "PLACED";
        case OrderStatus::SHIPPED: return "SHIPPED";
        case OrderStatus::DELIVERED: return "DELIVERED";
        case OrderStatus::CANCELLED: return "CANCELLED";
    }
    return "";
}

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class ProductId {
public:
    explicit ProductId(const string& value) : val(value) {}
    string value() const { return val; }
private:
    string val;
};

class Money {
public:
    explicit Money(double amount) : amount(amount) {}
    Money add(const Money& other) const { return Money(amount + other.amount); }
    Money multiply(int factor) const { return Money(amount * factor); }
    string toString() const {
        char buf[32];
        snprintf(buf, sizeof(buf), "%.2f", amount);
        return buf;
    }
private:
    double amount;
};

class OrderItem {
public:
    OrderItem(const ProductId& productId, int quantity, const Money& unitPrice)
        : pid(productId), qty(quantity), price(unitPrice) {}
    ProductId productId() const { return pid; }
    int quantity() const { return qty; }
    Money unitPrice() const { return price; }
private:
    ProductId pid;
    int qty;
    Money price;
};

// Rich — Order has behaviour and enforces its own rules
class Order {
public:
    Order(const string& id, OrderStatus status) : id(id), status(status), total(Money(0.0)) {}

    // Cancel knows the rule — no external service needed
    void cancel() {
        if (status == OrderStatus::SHIPPED)
            throw DomainException("Cannot cancel a shipped order");
        if (status == OrderStatus::DELIVERED)
            throw DomainException("Cannot cancel a delivered order");
        status = OrderStatus::CANCELLED;
    }

    // Ship knows what it takes to be ready to ship
    void ship() {
        if (status != OrderStatus::PLACED)
            throw DomainException("Only placed orders can be shipped");
        if (items.empty())
            throw DomainException("Cannot ship an empty order");
        status = OrderStatus::SHIPPED;
    }

    // Adding items recalculates total — invariant maintained automatically
    void addItem(const ProductId& productId, int qty, const Money& unitPrice) {
        if (status != OrderStatus::DRAFT)
            throw DomainException("Cannot add items to a non-draft order");
        items.push_back(OrderItem(productId, qty, unitPrice));
        recalculateTotal();
    }

    bool isCancellable() const {
        return status == OrderStatus::DRAFT || status == OrderStatus::PLACED;
    }

    OrderStatus getStatus() const { return status; }
    Money getTotal() const { return total; }

private:
    string id;
    OrderStatus status;
    vector<OrderItem> items;
    Money total;

    void recalculateTotal() {
        total = Money(0.0);
        for (const auto& i : items) {
            total = total.add(i.unitPrice().multiply(i.quantity()));
        }
    }
};

void tryAction(const string& label, const function<void()>& action) {
    try {
        action();
        cout << label << ": done" << endl;
    } catch (const DomainException& e) {
        cout << label << " refused: " << e.what() << endl;
    }
}

int main() {
    cout << boolalpha;
    Order draft("O-1", OrderStatus::DRAFT);
    draft.addItem(ProductId("P-1"), 2, Money(500.0));
    draft.addItem(ProductId("P-2"), 1, Money(250.0));
    cout << "O-1 total: " << draft.getTotal().toString() << endl;
    cout << "O-1 status: " << toString(draft.getStatus()) << endl;
    cout << "O-1 cancellable: " << draft.isCancellable() << endl;
    tryAction("Ship O-1", [&]() { draft.ship(); });

    Order placed("O-2", OrderStatus::PLACED);
    tryAction("Add item to O-2", [&]() { placed.addItem(ProductId("P-3"), 1, Money(99.0)); });
    tryAction("Ship O-2", [&]() { placed.ship(); });
    placed.cancel();
    cout << "O-2 status: " << toString(placed.getStatus()) << endl;

    Order shipped("O-3", OrderStatus::SHIPPED);
    cout << "O-3 cancellable: " << shipped.isCancellable() << endl;
    tryAction("Cancel O-3", [&]() { shipped.cancel(); });
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        Order draft = new Order("O-1", OrderStatus.DRAFT);
        draft.AddItem(new ProductId("P-1"), 2, new Money(500.0));
        draft.AddItem(new ProductId("P-2"), 1, new Money(250.0));
        Console.WriteLine("O-1 total: " + draft.GetTotal());
        Console.WriteLine("O-1 status: " + draft.GetStatus());
        Console.WriteLine("O-1 cancellable: " + (draft.IsCancellable() ? "true" : "false"));
        TryAction("Ship O-1", () => draft.Ship());

        Order placed = new Order("O-2", OrderStatus.PLACED);
        TryAction("Add item to O-2", () => placed.AddItem(new ProductId("P-3"), 1, new Money(99.0)));
        TryAction("Ship O-2", () => placed.Ship());
        placed.Cancel();
        Console.WriteLine("O-2 status: " + placed.GetStatus());

        Order shipped = new Order("O-3", OrderStatus.SHIPPED);
        Console.WriteLine("O-3 cancellable: " + (shipped.IsCancellable() ? "true" : "false"));
        TryAction("Cancel O-3", () => shipped.Cancel());
    }

    static void TryAction(string label, Action action)
    {
        try
        {
            action();
            Console.WriteLine(label + ": done");
        }
        catch (DomainException e)
        {
            Console.WriteLine(label + " refused: " + e.Message);
        }
    }
}

enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

class ProductId
{
    private readonly string value;

    public ProductId(string value)
    {
        this.value = value;
    }

    public string Value() { return value; }
}

class Money
{
    public static readonly Money ZERO = new Money(0.0);

    private readonly double amount;

    public Money(double amount)
    {
        this.amount = amount;
    }

    public Money Add(Money other) { return new Money(amount + other.amount); }
    public Money Multiply(int factor) { return new Money(amount * factor); }

    public override string ToString()
    {
        return amount.ToString("F2", CultureInfo.InvariantCulture);
    }
}

class OrderItem
{
    private readonly ProductId productId;
    private readonly int quantity;
    private readonly Money unitPrice;

    public OrderItem(ProductId productId, int quantity, Money unitPrice)
    {
        this.productId = productId;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
    }

    public ProductId GetProductId() { return productId; }
    public int Quantity() { return quantity; }
    public Money UnitPrice() { return unitPrice; }
}

// Rich: Order has behaviour and enforces its own rules
class Order
{
    private readonly string id;
    private OrderStatus status;
    private readonly List<OrderItem> items = new List<OrderItem>();
    private Money total;

    public Order(string id, OrderStatus status)
    {
        this.id = id;
        this.status = status;
        this.total = Money.ZERO;
    }

    // Cancel knows the rule, no external service needed
    public void Cancel()
    {
        if (status == OrderStatus.SHIPPED)
            throw new DomainException("Cannot cancel a shipped order");
        if (status == OrderStatus.DELIVERED)
            throw new DomainException("Cannot cancel a delivered order");
        status = OrderStatus.CANCELLED;
    }

    // Ship knows what it takes to be ready to ship
    public void Ship()
    {
        if (status != OrderStatus.PLACED)
            throw new DomainException("Only placed orders can be shipped");
        if (items.Count == 0)
            throw new DomainException("Cannot ship an empty order");
        status = OrderStatus.SHIPPED;
    }

    // Adding items recalculates total, invariant maintained automatically
    public void AddItem(ProductId productId, int qty, Money unitPrice)
    {
        if (status != OrderStatus.DRAFT)
            throw new DomainException("Cannot add items to a non-draft order");
        items.Add(new OrderItem(productId, qty, unitPrice));
        RecalculateTotal();
    }

    private void RecalculateTotal()
    {
        total = items
            .Select(i => i.UnitPrice().Multiply(i.Quantity()))
            .Aggregate(Money.ZERO, (a, b) => a.Add(b));
    }

    public bool IsCancellable()
    {
        return status == OrderStatus.DRAFT || status == OrderStatus.PLACED;
    }

    public OrderStatus GetStatus() { return status; }
    public Money GetTotal() { return total; }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type OrderStatus int

const (
	DRAFT OrderStatus = iota
	PLACED
	SHIPPED
	DELIVERED
	CANCELLED
)

func (s OrderStatus) String() string {
	return [...]string{"DRAFT", "PLACED", "SHIPPED", "DELIVERED", "CANCELLED"}[s]
}

type ProductId struct {
	value string
}

func (p ProductId) Value() string { return p.value }

type Money struct {
	amount float64
}

var ZERO = Money{0.0}

func (m Money) Add(other Money) Money     { return Money{m.amount + other.amount} }
func (m Money) Multiply(factor int) Money { return Money{m.amount * float64(factor)} }
func (m Money) String() string            { return fmt.Sprintf("%.2f", m.amount) }

type OrderItem struct {
	productID ProductId
	quantity  int
	unitPrice Money
}

func (i OrderItem) ProductId() ProductId { return i.productID }
func (i OrderItem) Quantity() int        { return i.quantity }
func (i OrderItem) UnitPrice() Money     { return i.unitPrice }

// Rich: Order has behaviour and enforces its own rules
type Order struct {
	id     string
	status OrderStatus
	items  []OrderItem
	total  Money
}

func NewOrder(id string, status OrderStatus) *Order {
	return &Order{id: id, status: status, total: ZERO}
}

// Cancel knows the rule, no external service needed
func (o *Order) Cancel() error {
	if o.status == SHIPPED {
		return errors.New("Cannot cancel a shipped order")
	}
	if o.status == DELIVERED {
		return errors.New("Cannot cancel a delivered order")
	}
	o.status = CANCELLED
	return nil
}

// Ship knows what it takes to be ready to ship
func (o *Order) Ship() error {
	if o.status != PLACED {
		return errors.New("Only placed orders can be shipped")
	}
	if len(o.items) == 0 {
		return errors.New("Cannot ship an empty order")
	}
	o.status = SHIPPED
	return nil
}

// Adding items recalculates total, invariant maintained automatically
func (o *Order) AddItem(productID ProductId, qty int, unitPrice Money) error {
	if o.status != DRAFT {
		return errors.New("Cannot add items to a non-draft order")
	}
	o.items = append(o.items, OrderItem{productID, qty, unitPrice})
	o.recalculateTotal()
	return nil
}

func (o *Order) recalculateTotal() {
	total := ZERO
	for _, i := range o.items {
		total = total.Add(i.UnitPrice().Multiply(i.Quantity()))
	}
	o.total = total
}

func (o *Order) IsCancellable() bool {
	return o.status == DRAFT || o.status == PLACED
}

func (o *Order) GetStatus() OrderStatus { return o.status }
func (o *Order) GetTotal() Money        { return o.total }

func tryAction(label string, action func() error) {
	if err := action(); err != nil {
		fmt.Println(label + " refused: " + err.Error())
		return
	}
	fmt.Println(label + ": done")
}

func main() {
	draft := NewOrder("O-1", DRAFT)
	draft.AddItem(ProductId{"P-1"}, 2, Money{500.0})
	draft.AddItem(ProductId{"P-2"}, 1, Money{250.0})
	fmt.Println("O-1 total:", draft.GetTotal())
	fmt.Println("O-1 status:", draft.GetStatus())
	fmt.Println("O-1 cancellable:", draft.IsCancellable())
	tryAction("Ship O-1", draft.Ship)

	placed := NewOrder("O-2", PLACED)
	tryAction("Add item to O-2", func() error { return placed.AddItem(ProductId{"P-3"}, 1, Money{99.0}) })
	tryAction("Ship O-2", placed.Ship)
	placed.Cancel()
	fmt.Println("O-2 status:", placed.GetStatus())

	shipped := NewOrder("O-3", SHIPPED)
	fmt.Println("O-3 cancellable:", shipped.IsCancellable())
	tryAction("Cancel O-3", shipped.Cancel)
}
```

---

## 4. Side-by-Side Code Comparison

The same business requirement "**cancel an order only if it hasn't been shipped**" implemented both ways. Watch how different they feel.

- Requirement**: Cancel an order.
- Rules**: cannot cancel if shipped or delivered.

**ANEMIC: RULE BURIED INSIDE A SERVICE, OBJECT HAS NO SAY**

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

public class Main {
    public static void main(String[] args) {
        OrderRepository orderRepo = new OrderRepository();
        orderRepo.save(new Order("O-1", "PLACED"));
        orderRepo.save(new Order("O-2", "SHIPPED"));
        OrderService service = new OrderService(orderRepo);

        service.cancelOrder("O-1");
        System.out.println("O-1 status: " + orderRepo.findById("O-1").get().getStatus());

        try {
            service.cancelOrder("O-2");
        } catch (IllegalStateException e) {
            System.out.println("O-2 refused: " + e.getMessage());
        }

        Order bypass = orderRepo.findById("O-2").get();
        bypass.setStatus("CANCELLED");
        orderRepo.save(bypass);
        System.out.println("O-2 status after direct setStatus: " + orderRepo.findById("O-2").get().getStatus());
    }
}

class Order {
    private final String id;
    private       String status;

    Order(String id, String status) {
        this.id = id;
        this.status = status;
    }

    public String getId()             { return id; }
    public String getStatus()         { return status; }
    public void   setStatus(String s) { this.status = s; }
}

class OrderRepository {
    private final Map<String, Order> store = new HashMap<>();

    public Optional<Order> findById(String id) { return Optional.ofNullable(store.get(id)); }
    public void save(Order order)              { store.put(order.getId(), order); }
}

class OrderService {
    private final OrderRepository orderRepo;

    OrderService(OrderRepository orderRepo) {
        this.orderRepo = orderRepo;
    }

    // OrderService.java
    public void cancelOrder(String orderId) {
        Order order = orderRepo.findById(orderId)
                               .orElseThrow();

        // Business rule written by whoever happened to code this service
        // Nothing stops another service from calling order.setStatus("CANCELLED") directly
        if ("SHIPPED".equals(order.getStatus()) ||
            "DELIVERED".equals(order.getStatus())) {
            throw new IllegalStateException("Cannot cancel");
        }

        order.setStatus("CANCELLED");
        orderRepo.save(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, status):
        self._id = order_id
        self._status = status

    def get_id(self):
        return self._id

    def get_status(self):
        return self._status

    def set_status(self, s):
        self._status = s


class OrderRepository:
    def __init__(self):
        self._store = {}

    def find_by_id(self, order_id):
        return self._store.get(order_id)

    def save(self, order):
        self._store[order.get_id()] = order


class OrderService:
    def __init__(self, order_repo):
        self.order_repo = order_repo

    # order_service.py
    def cancel_order(self, order_id):
        order = self.order_repo.find_by_id(order_id)
        if order is None:
            raise LookupError(order_id)

        # Business rule written by whoever happened to code this service
        # Nothing stops another service from calling order.set_status("CANCELLED") directly
        if order.get_status() in ("SHIPPED", "DELIVERED"):
            raise RuntimeError("Cannot cancel")

        order.set_status("CANCELLED")
        self.order_repo.save(order)


def main():
    order_repo = OrderRepository()
    order_repo.save(Order("O-1", "PLACED"))
    order_repo.save(Order("O-2", "SHIPPED"))
    service = OrderService(order_repo)

    service.cancel_order("O-1")
    print("O-1 status: " + order_repo.find_by_id("O-1").get_status())

    try:
        service.cancel_order("O-2")
    except RuntimeError as e:
        print(f"O-2 refused: {e}")

    bypass = order_repo.find_by_id("O-2")
    bypass.set_status("CANCELLED")
    order_repo.save(bypass)
    print("O-2 status after direct setStatus: " + order_repo.find_by_id("O-2").get_status())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
using namespace std;

class Order {
public:
    Order(const string& id, const string& status) : id(id), status(status) {}
    string getId() const { return id; }
    string getStatus() const { return status; }
    void setStatus(const string& s) { status = s; }
private:
    string id;
    string status;
};

class OrderRepository {
public:
    Order findById(const string& id) const {
        auto it = store.find(id);
        if (it == store.end()) throw runtime_error("No order " + id);
        return it->second;
    }
    void save(const Order& order) {
        store.erase(order.getId());
        store.emplace(order.getId(), order);
    }
private:
    map<string, Order> store;
};

class OrderService {
public:
    explicit OrderService(OrderRepository& orderRepo) : orderRepo(orderRepo) {}
    void cancelOrder(const string& orderId);
private:
    OrderRepository& orderRepo;
};

// OrderService.cpp
void OrderService::cancelOrder(const string& orderId) {
    Order order = orderRepo.findById(orderId);

    // Business rule written by whoever happened to code this service
    // Nothing stops another service from calling order.setStatus("CANCELLED") directly
    if (order.getStatus() == "SHIPPED" || order.getStatus() == "DELIVERED") {
        throw runtime_error("Cannot cancel");
    }

    order.setStatus("CANCELLED");
    orderRepo.save(order);
}

int main() {
    OrderRepository orderRepo;
    orderRepo.save(Order("O-1", "PLACED"));
    orderRepo.save(Order("O-2", "SHIPPED"));
    OrderService service(orderRepo);

    service.cancelOrder("O-1");
    cout << "O-1 status: " << orderRepo.findById("O-1").getStatus() << endl;

    try {
        service.cancelOrder("O-2");
    } catch (const runtime_error& e) {
        cout << "O-2 refused: " << e.what() << endl;
    }

    Order bypass = orderRepo.findById("O-2");
    bypass.setStatus("CANCELLED");
    orderRepo.save(bypass);
    cout << "O-2 status after direct setStatus: " << orderRepo.findById("O-2").getStatus() << endl;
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
        OrderRepository orderRepo = new OrderRepository();
        orderRepo.Save(new Order("O-1", "PLACED"));
        orderRepo.Save(new Order("O-2", "SHIPPED"));
        OrderService service = new OrderService(orderRepo);

        service.CancelOrder("O-1");
        Console.WriteLine("O-1 status: " + orderRepo.FindById("O-1").GetStatus());

        try
        {
            service.CancelOrder("O-2");
        }
        catch (InvalidOperationException e)
        {
            Console.WriteLine("O-2 refused: " + e.Message);
        }

        Order bypass = orderRepo.FindById("O-2");
        bypass.SetStatus("CANCELLED");
        orderRepo.Save(bypass);
        Console.WriteLine("O-2 status after direct setStatus: " + orderRepo.FindById("O-2").GetStatus());
    }
}

class Order
{
    private readonly string id;
    private string status;

    public Order(string id, string status)
    {
        this.id = id;
        this.status = status;
    }

    public string GetId() { return id; }
    public string GetStatus() { return status; }
    public void SetStatus(string s) { status = s; }
}

class OrderRepository
{
    private readonly Dictionary<string, Order> store = new Dictionary<string, Order>();

    public Order FindById(string id)
    {
        Order order;
        return store.TryGetValue(id, out order) ? order : null;
    }

    public void Save(Order order) { store[order.GetId()] = order; }
}

class OrderService
{
    private readonly OrderRepository orderRepo;

    public OrderService(OrderRepository orderRepo)
    {
        this.orderRepo = orderRepo;
    }

    // OrderService.cs
    public void CancelOrder(string orderId)
    {
        Order order = orderRepo.FindById(orderId);
        if (order == null)
            throw new KeyNotFoundException(orderId);

        // Business rule written by whoever happened to code this service
        // Nothing stops another service from calling order.SetStatus("CANCELLED") directly
        if (order.GetStatus() == "SHIPPED" || order.GetStatus() == "DELIVERED")
        {
            throw new InvalidOperationException("Cannot cancel");
        }

        order.SetStatus("CANCELLED");
        orderRepo.Save(order);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Order struct {
	id     string
	status string
}

func (o *Order) GetID() string      { return o.id }
func (o *Order) GetStatus() string  { return o.status }
func (o *Order) SetStatus(s string) { o.status = s }

type OrderRepository struct {
	store map[string]*Order
}

func NewOrderRepository() *OrderRepository {
	return &OrderRepository{store: map[string]*Order{}}
}

func (r *OrderRepository) FindByID(id string) (*Order, bool) {
	order, ok := r.store[id]
	return order, ok
}

func (r *OrderRepository) Save(order *Order) { r.store[order.GetID()] = order }

type OrderService struct {
	orderRepo *OrderRepository
}

// order_service.go
func (s *OrderService) CancelOrder(orderID string) error {
	order, ok := s.orderRepo.FindByID(orderID)
	if !ok {
		return errors.New("no order " + orderID)
	}

	// Business rule written by whoever happened to code this service
	// Nothing stops another service from calling order.SetStatus("CANCELLED") directly
	if order.GetStatus() == "SHIPPED" || order.GetStatus() == "DELIVERED" {
		return errors.New("Cannot cancel")
	}

	order.SetStatus("CANCELLED")
	s.orderRepo.Save(order)
	return nil
}

func main() {
	orderRepo := NewOrderRepository()
	orderRepo.Save(&Order{"O-1", "PLACED"})
	orderRepo.Save(&Order{"O-2", "SHIPPED"})
	service := &OrderService{orderRepo}

	service.CancelOrder("O-1")
	o1, _ := orderRepo.FindByID("O-1")
	fmt.Println("O-1 status: " + o1.GetStatus())

	if err := service.CancelOrder("O-2"); err != nil {
		fmt.Println("O-2 refused: " + err.Error())
	}

	bypass, _ := orderRepo.FindByID("O-2")
	bypass.SetStatus("CANCELLED")
	orderRepo.Save(bypass)
	o2, _ := orderRepo.FindByID("O-2")
	fmt.Println("O-2 status after direct setStatus: " + o2.GetStatus())
}
```

**RICH: RULE LIVES INSIDE ORDER, ENFORCED EVERYWHERE AUTOMATICALLY**

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

public class Main {
    public static void main(String[] args) {
        OrderRepository orderRepo = new OrderRepository();
        orderRepo.save(new Order("O-1", OrderStatus.PLACED));
        orderRepo.save(new Order("O-2", OrderStatus.SHIPPED));
        orderRepo.save(new Order("O-3", OrderStatus.DELIVERED));
        OrderService service = new OrderService(orderRepo);

        String[] ids = {"O-1", "O-2", "O-3"};
        for (String id : ids) {
            try {
                service.cancelOrder(id);
                System.out.println(id + " cancelled, status " + orderRepo.findById(id).get().getStatus());
            } catch (DomainException e) {
                System.out.println(id + " refused: " + e.getMessage());
            }
        }
    }
}

enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException extends RuntimeException {
    DomainException(String message) {
        super(message);
    }
}

class Order {
    private final String      id;
    private       OrderStatus status;

    Order(String id, OrderStatus status) {
        this.id = id;
        this.status = status;
    }

    public String      getId()     { return id; }
    public OrderStatus getStatus() { return status; }

    // Order.java (domain object)
    public void cancel() {
        if (status == OrderStatus.SHIPPED || status == OrderStatus.DELIVERED)
            throw new DomainException("Cannot cancel a shipped or delivered order");
        this.status = OrderStatus.CANCELLED;
    }
}

class OrderRepository {
    private final Map<String, Order> store = new HashMap<>();

    public Optional<Order> findById(String id) { return Optional.ofNullable(store.get(id)); }
    public void save(Order order)              { store.put(order.getId(), order); }
}

class OrderService {
    private final OrderRepository orderRepo;

    OrderService(OrderRepository orderRepo) {
        this.orderRepo = orderRepo;
    }

    // OrderService.java (just orchestrates)
    public void cancelOrder(String orderId) {
        Order order = orderRepo.findById(orderId).orElseThrow();
        order.cancel();  // rule is enforced inside Order — service just calls it
        orderRepo.save(order);
    }
}
```

**python**

```python
from enum import Enum


class OrderStatus(Enum):
    DRAFT = "DRAFT"
    PLACED = "PLACED"
    SHIPPED = "SHIPPED"
    DELIVERED = "DELIVERED"
    CANCELLED = "CANCELLED"


class DomainException(Exception):
    pass


class Order:
    def __init__(self, order_id, status):
        self._id = order_id
        self._status = status

    def get_id(self):
        return self._id

    def get_status(self):
        return self._status

    # order.py (domain object)
    def cancel(self):
        if self._status in (OrderStatus.SHIPPED, OrderStatus.DELIVERED):
            raise DomainException("Cannot cancel a shipped or delivered order")
        self._status = OrderStatus.CANCELLED


class OrderRepository:
    def __init__(self):
        self._store = {}

    def find_by_id(self, order_id):
        return self._store.get(order_id)

    def save(self, order):
        self._store[order.get_id()] = order


class OrderService:
    def __init__(self, order_repo):
        self.order_repo = order_repo

    # order_service.py (just orchestrates)
    def cancel_order(self, order_id):
        order = self.order_repo.find_by_id(order_id)
        if order is None:
            raise LookupError(order_id)
        order.cancel()  # rule is enforced inside Order, service just calls it
        self.order_repo.save(order)


def main():
    order_repo = OrderRepository()
    order_repo.save(Order("O-1", OrderStatus.PLACED))
    order_repo.save(Order("O-2", OrderStatus.SHIPPED))
    order_repo.save(Order("O-3", OrderStatus.DELIVERED))
    service = OrderService(order_repo)

    for order_id in ["O-1", "O-2", "O-3"]:
        try:
            service.cancel_order(order_id)
            print(f"{order_id} cancelled, status {order_repo.find_by_id(order_id).get_status().name}")
        except DomainException as e:
            print(f"{order_id} refused: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

enum class OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED };

string toString(OrderStatus s) {
    switch (s) {
        case OrderStatus::DRAFT: return "DRAFT";
        case OrderStatus::PLACED: return "PLACED";
        case OrderStatus::SHIPPED: return "SHIPPED";
        case OrderStatus::DELIVERED: return "DELIVERED";
        case OrderStatus::CANCELLED: return "CANCELLED";
    }
    return "";
}

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class Order {
public:
    Order(const string& id, OrderStatus status) : id(id), status(status) {}
    string getId() const { return id; }
    OrderStatus getStatus() const { return status; }
    void cancel();
private:
    string id;
    OrderStatus status;
};

// Order.cpp (domain object)
void Order::cancel() {
    if (status == OrderStatus::SHIPPED || status == OrderStatus::DELIVERED)
        throw DomainException("Cannot cancel a shipped or delivered order");
    status = OrderStatus::CANCELLED;
}

class OrderRepository {
public:
    Order findById(const string& id) const {
        auto it = store.find(id);
        if (it == store.end()) throw runtime_error("No order " + id);
        return it->second;
    }
    void save(const Order& order) {
        store.erase(order.getId());
        store.emplace(order.getId(), order);
    }
private:
    map<string, Order> store;
};

class OrderService {
public:
    explicit OrderService(OrderRepository& orderRepo) : orderRepo(orderRepo) {}
    void cancelOrder(const string& orderId);
private:
    OrderRepository& orderRepo;
};

// OrderService.cpp (just orchestrates)
void OrderService::cancelOrder(const string& orderId) {
    Order order = orderRepo.findById(orderId);
    order.cancel();  // rule is enforced inside Order — service just calls it
    orderRepo.save(order);
}

int main() {
    OrderRepository orderRepo;
    orderRepo.save(Order("O-1", OrderStatus::PLACED));
    orderRepo.save(Order("O-2", OrderStatus::SHIPPED));
    orderRepo.save(Order("O-3", OrderStatus::DELIVERED));
    OrderService service(orderRepo);

    vector<string> ids = {"O-1", "O-2", "O-3"};
    for (const string& id : ids) {
        try {
            service.cancelOrder(id);
            cout << id << " cancelled, status " << toString(orderRepo.findById(id).getStatus()) << endl;
        } catch (const DomainException& e) {
            cout << id << " refused: " << e.what() << endl;
        }
    }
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
        OrderRepository orderRepo = new OrderRepository();
        orderRepo.Save(new Order("O-1", OrderStatus.PLACED));
        orderRepo.Save(new Order("O-2", OrderStatus.SHIPPED));
        orderRepo.Save(new Order("O-3", OrderStatus.DELIVERED));
        OrderService service = new OrderService(orderRepo);

        string[] ids = { "O-1", "O-2", "O-3" };
        foreach (string id in ids)
        {
            try
            {
                service.CancelOrder(id);
                Console.WriteLine(id + " cancelled, status " + orderRepo.FindById(id).GetStatus());
            }
            catch (DomainException e)
            {
                Console.WriteLine(id + " refused: " + e.Message);
            }
        }
    }
}

enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

class Order
{
    private readonly string id;
    private OrderStatus status;

    public Order(string id, OrderStatus status)
    {
        this.id = id;
        this.status = status;
    }

    public string GetId() { return id; }
    public OrderStatus GetStatus() { return status; }

    // Order.cs (domain object)
    public void Cancel()
    {
        if (status == OrderStatus.SHIPPED || status == OrderStatus.DELIVERED)
            throw new DomainException("Cannot cancel a shipped or delivered order");
        status = OrderStatus.CANCELLED;
    }
}

class OrderRepository
{
    private readonly Dictionary<string, Order> store = new Dictionary<string, Order>();

    public Order FindById(string id)
    {
        Order order;
        return store.TryGetValue(id, out order) ? order : null;
    }

    public void Save(Order order) { store[order.GetId()] = order; }
}

class OrderService
{
    private readonly OrderRepository orderRepo;

    public OrderService(OrderRepository orderRepo)
    {
        this.orderRepo = orderRepo;
    }

    // OrderService.cs (just orchestrates)
    public void CancelOrder(string orderId)
    {
        Order order = orderRepo.FindById(orderId);
        if (order == null)
            throw new KeyNotFoundException(orderId);
        order.Cancel();  // rule is enforced inside Order, service just calls it
        orderRepo.Save(order);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type OrderStatus int

const (
	DRAFT OrderStatus = iota
	PLACED
	SHIPPED
	DELIVERED
	CANCELLED
)

func (s OrderStatus) String() string {
	return [...]string{"DRAFT", "PLACED", "SHIPPED", "DELIVERED", "CANCELLED"}[s]
}

type Order struct {
	id     string
	status OrderStatus
}

func (o *Order) GetID() string          { return o.id }
func (o *Order) GetStatus() OrderStatus { return o.status }

// order.go (domain object)
func (o *Order) Cancel() error {
	if o.status == SHIPPED || o.status == DELIVERED {
		return errors.New("Cannot cancel a shipped or delivered order")
	}
	o.status = CANCELLED
	return nil
}

type OrderRepository struct {
	store map[string]*Order
}

func NewOrderRepository() *OrderRepository {
	return &OrderRepository{store: map[string]*Order{}}
}

func (r *OrderRepository) FindByID(id string) (*Order, bool) {
	order, ok := r.store[id]
	return order, ok
}

func (r *OrderRepository) Save(order *Order) { r.store[order.GetID()] = order }

type OrderService struct {
	orderRepo *OrderRepository
}

// order_service.go (just orchestrates)
func (s *OrderService) CancelOrder(orderID string) error {
	order, ok := s.orderRepo.FindByID(orderID)
	if !ok {
		return errors.New("no order " + orderID)
	}
	if err := order.Cancel(); err != nil {
		return err
	}
	s.orderRepo.Save(order)
	return nil
}

func main() {
	orderRepo := NewOrderRepository()
	orderRepo.Save(&Order{"O-1", PLACED})
	orderRepo.Save(&Order{"O-2", SHIPPED})
	orderRepo.Save(&Order{"O-3", DELIVERED})
	service := &OrderService{orderRepo}

	for _, id := range []string{"O-1", "O-2", "O-3"} {
		if err := service.CancelOrder(id); err != nil {
			fmt.Println(id + " refused: " + err.Error())
			continue
		}
		order, _ := orderRepo.FindByID(id)
		fmt.Printf("%s cancelled, status %s\n", id, order.GetStatus())
	}
}
```

In the rich model, the service becomes a thin orchestrator. It loads the object, calls its method, saves the result. The *decision* whether the cancel is valid is made by the Order, not the service.

This diagram shows that the Order object is responsible for enforcing its own business rules and controlling how its state changes over time.**

An order goes through different stages during its lifecycle. It starts in the **Draft** state, moves to **Placed** when the customer confirms it, then to **Shipped** when it leaves the warehouse, and finally to **Delivered** when it reaches the customer.

The key idea is that the Order itself knows which state transitions are valid. It understands that a Draft order can be placed, a Placed order can be shipped, and a Shipped order can be delivered.

The red dashed line represents the cancellation rule. An order can be cancelled only before it is shipped. Once the order reaches the **Shipped** or **Delivered** state, cancellation is no longer allowed. The Order object enforces this rule itself.

In a Rich Domain Model, the service layer does not decide whether an order can be cancelled. The service simply asks the Order to perform the action. The Order then checks its current state and determines whether the operation is valid.

This keeps business rules inside the domain object where they belong. As a result, the Order becomes the single source of truth for its lifecycle, making the system easier to understand, maintain, and extend.

In simple terms:

The Order does not just store its status; it understands what that status means and what actions are allowed next. That is what makes it a Rich Domain Model.

---

## 5. Where Business Logic Lives

![image.png](../images/anemic-vs-rich-domain-model/1780818471868-608562465.png)

On the left side, the **Order**, **Customer**, and **Product** objects contain mostly data, while a **Massive Service Layer**contains all the business rules. As the application grows, this service layer becomes larger and larger because every rule is added there.

The result is a service that knows everything about orders, customers, and products, making it difficult to maintain.

On the right side, the business logic is moved into a **Rich Domain Model**. Each object becomes responsible for its own rules.

The Order knows how to cancel itself, the Customer knows whether it is eligible for a feature, and the Product knows whether a discount can be applied.

Instead of one huge service making all decisions, each domain object owns the rules related to its own data. This keeps logic organized, reduces complexity, and makes the system easier to understand.

In simple terms:

> **Bad design:** Objects store data, services contain all logic.

> **Good design:** Objects store data and the business rules that operate on that data.

That's the core idea behind a **Rich Domain Model** in Domain-Driven Design

---

## 6. Problems with Anemic Models

**Problem 1: Rules can be bypassed**

If an `Order` has a public `setStatus()`, *any* code anywhere in the codebase can directly set any status.

A new developer writes `order.setStatus("CANCELLED")` without knowing the business rules. The rule "can't cancel a shipped order" is violated silently.

**NOTHING PREVENTS THIS BYPASS**

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        OrderRepository orderRepo = new OrderRepository();
        OrderService service = new OrderService(orderRepo);
        Order order = new Order("O-1", "SHIPPED");
        orderRepo.save(order);

        try {
            service.cancelOrder(order);
        } catch (IllegalStateException e) {
            System.out.println("OrderService refused: " + e.getMessage());
        }

        order.setStatus("CANCELLED"); // bypasses all rules in OrderService
        orderRepo.save(order);         // shipped order is now marked cancelled — data corrupted
    }
}

class Order {
    private final String id;
    private       String status;

    Order(String id, String status) {
        this.id = id;
        this.status = status;
    }

    public String getId()             { return id; }
    public String getStatus()         { return status; }
    public void   setStatus(String s) { this.status = s; }
}

class OrderRepository {
    private final Map<String, String> rows = new HashMap<>();

    public void save(Order order) {
        rows.put(order.getId(), order.getStatus());
        System.out.println("Saved " + order.getId() + " with status " + order.getStatus());
    }
}

class OrderService {
    private final OrderRepository orderRepo;

    OrderService(OrderRepository orderRepo) {
        this.orderRepo = orderRepo;
    }

    public void cancelOrder(Order order) {
        if ("SHIPPED".equals(order.getStatus()) || "DELIVERED".equals(order.getStatus()))
            throw new IllegalStateException("Cannot cancel a shipped order");
        order.setStatus("CANCELLED");
        orderRepo.save(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, order_id, status):
        self.id = order_id
        self.status = status


class OrderRepository:
    def __init__(self):
        self._rows = {}

    def save(self, order):
        self._rows[order.id] = order.status
        print(f"Saved {order.id} with status {order.status}")


class OrderService:
    def __init__(self, order_repo):
        self.order_repo = order_repo

    def cancel_order(self, order):
        if order.status in ("SHIPPED", "DELIVERED"):
            raise RuntimeError("Cannot cancel a shipped order")
        order.status = "CANCELLED"
        self.order_repo.save(order)


def main():
    order_repo = OrderRepository()
    service = OrderService(order_repo)
    order = Order("O-1", "SHIPPED")
    order_repo.save(order)

    try:
        service.cancel_order(order)
    except RuntimeError as e:
        print(f"OrderService refused: {e}")

    order.status = "CANCELLED"   # bypasses all rules in OrderService
    order_repo.save(order)        # shipped order is now marked cancelled, data corrupted


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
using namespace std;

class Order {
public:
    Order(const string& id, const string& status) : id(id), status(status) {}
    string getId() const { return id; }
    string getStatus() const { return status; }
    void setStatus(const string& s) { status = s; }
private:
    string id;
    string status;
};

class OrderRepository {
public:
    void save(const Order& order) {
        rows[order.getId()] = order.getStatus();
        cout << "Saved " << order.getId() << " with status " << order.getStatus() << endl;
    }
private:
    map<string, string> rows;
};

class OrderService {
public:
    explicit OrderService(OrderRepository& orderRepo) : orderRepo(orderRepo) {}

    void cancelOrder(Order& order) {
        if (order.getStatus() == "SHIPPED" || order.getStatus() == "DELIVERED")
            throw runtime_error("Cannot cancel a shipped order");
        order.setStatus("CANCELLED");
        orderRepo.save(order);
    }
private:
    OrderRepository& orderRepo;
};

int main() {
    OrderRepository orderRepo;
    OrderService service(orderRepo);
    Order order("O-1", "SHIPPED");
    orderRepo.save(order);

    try {
        service.cancelOrder(order);
    } catch (const runtime_error& e) {
        cout << "OrderService refused: " << e.what() << endl;
    }

    order.setStatus("CANCELLED"); // bypasses all rules in OrderService
    orderRepo.save(order);        // shipped order is now marked cancelled, data corrupted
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
        OrderRepository orderRepo = new OrderRepository();
        OrderService service = new OrderService(orderRepo);
        Order order = new Order("O-1", "SHIPPED");
        orderRepo.Save(order);

        try
        {
            service.CancelOrder(order);
        }
        catch (InvalidOperationException e)
        {
            Console.WriteLine("OrderService refused: " + e.Message);
        }

        order.SetStatus("CANCELLED"); // bypasses all rules in OrderService
        orderRepo.Save(order);        // shipped order is now marked cancelled, data corrupted
    }
}

class Order
{
    private readonly string id;
    private string status;

    public Order(string id, string status)
    {
        this.id = id;
        this.status = status;
    }

    public string GetId() { return id; }
    public string GetStatus() { return status; }
    public void SetStatus(string s) { status = s; }
}

class OrderRepository
{
    private readonly Dictionary<string, string> rows = new Dictionary<string, string>();

    public void Save(Order order)
    {
        rows[order.GetId()] = order.GetStatus();
        Console.WriteLine("Saved " + order.GetId() + " with status " + order.GetStatus());
    }
}

class OrderService
{
    private readonly OrderRepository orderRepo;

    public OrderService(OrderRepository orderRepo)
    {
        this.orderRepo = orderRepo;
    }

    public void CancelOrder(Order order)
    {
        if (order.GetStatus() == "SHIPPED" || order.GetStatus() == "DELIVERED")
            throw new InvalidOperationException("Cannot cancel a shipped order");
        order.SetStatus("CANCELLED");
        orderRepo.Save(order);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Order struct {
	id     string
	status string
}

func (o *Order) GetID() string      { return o.id }
func (o *Order) GetStatus() string  { return o.status }
func (o *Order) SetStatus(s string) { o.status = s }

type OrderRepository struct {
	rows map[string]string
}

func (r *OrderRepository) Save(order *Order) {
	r.rows[order.GetID()] = order.GetStatus()
	fmt.Println("Saved " + order.GetID() + " with status " + order.GetStatus())
}

type OrderService struct {
	orderRepo *OrderRepository
}

func (s *OrderService) CancelOrder(order *Order) error {
	if order.GetStatus() == "SHIPPED" || order.GetStatus() == "DELIVERED" {
		return errors.New("Cannot cancel a shipped order")
	}
	order.SetStatus("CANCELLED")
	s.orderRepo.Save(order)
	return nil
}

func main() {
	orderRepo := &OrderRepository{rows: map[string]string{}}
	service := &OrderService{orderRepo}
	order := &Order{"O-1", "SHIPPED"}
	orderRepo.Save(order)

	if err := service.CancelOrder(order); err != nil {
		fmt.Println("OrderService refused: " + err.Error())
	}

	order.SetStatus("CANCELLED") // bypasses all rules in OrderService
	orderRepo.Save(order)        // shipped order is now marked cancelled, data corrupted
}
```

---

**Problem 2: Duplicate logic across services**

The cancellation rule exists in `OrderService.cancelOrder()`. Then a refund flow is added in `RefundService` it also needs to check if the order can be cancelled. Now the rule is in two places. They drift apart. One gets updated, the other doesn't. Bugs follow.

---

**Problem 3: Services become god classes**

All logic gravitates to services. `OrderService` starts with 5 methods and ends up with 50. It handles cancellation, shipping, pricing, discounts, returns, notifications, tax, analytics. It becomes impossible to understand or safely modify. Testing requires mocking a dozen dependencies.

**HOW ORDERSERVICE GROWS IN AN ANEMIC CODEBASE**

![image.png](../images/anemic-vs-rich-domain-model/1780818472760-422735747.png)

---

**Problem 4: OOP in name only**

You're using Java classes and objects, but the design is fundamentally procedural. The classes are just structs. The services are just functions.

You get all the complexity of OOP (the object graph, the dependencies, the inheritance) with none of the benefit (encapsulation, cohesion, self-documenting behaviour).

> The anemic model is seductive because it looks clean at first. "**Separation of data and logic**" sounds like a good principle. But the real principle of OOP is **encapsulation ** data and the behaviour that operates on it belong together. Splitting them apart violates the core reason objects exist.

---

## 7. Benefits of Rich Domain Models

Rich Domain Models keep business logic inside domain objects instead of scattering it across service classes. This leads to cleaner, safer, and more maintainable code.

**Benefit 1: Rules Are Enforced Everywhere**

When business rules are implemented inside the domain object, every operation automatically follows those rules. For example, if cancellation logic lives inside the `Order` object, every cancellation request must go through the same validation process. This prevents rule bypasses and ensures there is a single place to maintain the business logic.

---

**Benefit 2: Self-Documenting Code**

Rich domain models make the code easier to understand because the available actions are exposed directly by the object. Looking at an `Order` object immediately tells you what operations can be performed on it. This makes the domain model closely reflect the business language and improves readability.

---

**Benefit 3: Easier Unit Testing**

Since business logic resides inside domain objects, those objects can be tested independently without requiring databases, frameworks, or external dependencies. Tests become simpler, faster, and more focused on validating business behavior rather than application setup.

---

**Benefit 4: Thin and Focused Services**

When domain objects handle business rules, services no longer need to contain complex logic. Their responsibility becomes coordinating the workflow, such as loading data, invoking domain methods, saving changes, and publishing events. This keeps services small, easy to understand, and easier to maintain.

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderTest orderTest = new OrderTest();
        run("cancel_blockedWhenShipped", orderTest::cancel_blockedWhenShipped);
        run("cancel_succeeds_whenPlaced", orderTest::cancel_succeeds_whenPlaced);

        OrderServiceTest serviceTest = new OrderServiceTest();
        serviceTest.cancelOrder_blocked_whenShipped();
        System.out.println("SKIP cancelOrder_blocked_whenShipped: needs OrderRepository, NotificationService and AuditService mocks");
    }

    static void run(String name, Runnable test) {
        try {
            test.run();
            System.out.println("PASS " + name);
        } catch (AssertionError e) {
            System.out.println("FAIL " + name + ": " + e.getMessage());
        }
    }
}

@interface Test {}

@interface Mock {}

interface Executable {
    void execute() throws Throwable;
}

class Assertions {
    static void assertThrows(Class<? extends Throwable> expected, Executable executable) {
        try {
            executable.execute();
        } catch (Throwable t) {
            if (expected.isInstance(t)) return;
            throw new AssertionError("Expected " + expected.getSimpleName() + " but got " + t.getClass().getSimpleName());
        }
        throw new AssertionError("Expected " + expected.getSimpleName() + " but nothing was thrown");
    }

    static void assertEquals(Object expected, Object actual) {
        if (!expected.equals(actual))
            throw new AssertionError("Expected " + expected + " but got " + actual);
    }
}

enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException extends RuntimeException {
    DomainException(String message) {
        super(message);
    }
}

class Order {
    private final String      id;
    private       OrderStatus status;

    Order(String id, OrderStatus status) {
        this.id = id;
        this.status = status;
    }

    public OrderStatus getStatus() { return status; }

    public void cancel() {
        if (status == OrderStatus.SHIPPED || status == OrderStatus.DELIVERED)
            throw new DomainException("Cannot cancel a shipped or delivered order");
        this.status = OrderStatus.CANCELLED;
    }
}

interface OrderRepository {}

interface NotificationService {}

interface AuditService {}

// Rich model — pure unit test, zero dependencies
class OrderTest extends Assertions {

    @Test
    void cancel_blockedWhenShipped() {
        Order order = new Order("O-1", OrderStatus.SHIPPED);

        assertThrows(DomainException.class, () -> order.cancel());
    }

    @Test
    void cancel_succeeds_whenPlaced() {
        Order order = new Order("O-1", OrderStatus.PLACED);
        order.cancel();

        assertEquals(OrderStatus.CANCELLED, order.getStatus());
    }
}

// Anemic model — must set up OrderService + mocks just to test
class OrderServiceTest {
    @Mock OrderRepository    orderRepo;
    @Mock NotificationService notif;
    @Mock AuditService        audit;
    // ... 5 more mocks for dependencies OrderService happens to need

    @Test
    void cancelOrder_blocked_whenShipped() {
        // ... 20 lines of setup just to test one business rule
    }
}
```

**python**

```python
from enum import Enum


class OrderStatus(Enum):
    DRAFT = "DRAFT"
    PLACED = "PLACED"
    SHIPPED = "SHIPPED"
    DELIVERED = "DELIVERED"
    CANCELLED = "CANCELLED"


class DomainException(Exception):
    pass


def assert_throws(expected, executable):
    try:
        executable()
    except expected:
        return
    except Exception as e:
        raise AssertionError(f"Expected {expected.__name__} but got {type(e).__name__}")
    raise AssertionError(f"Expected {expected.__name__} but nothing was thrown")


def assert_equals(expected, actual):
    if expected != actual:
        raise AssertionError(f"Expected {expected} but got {actual}")


class Order:
    def __init__(self, order_id, status):
        self._id = order_id
        self._status = status

    def get_status(self):
        return self._status

    def cancel(self):
        if self._status in (OrderStatus.SHIPPED, OrderStatus.DELIVERED):
            raise DomainException("Cannot cancel a shipped or delivered order")
        self._status = OrderStatus.CANCELLED


# Rich model: pure unit test, zero dependencies
class OrderTest:
    def cancel_blocked_when_shipped(self):
        order = Order("O-1", OrderStatus.SHIPPED)

        assert_throws(DomainException, order.cancel)

    def cancel_succeeds_when_placed(self):
        order = Order("O-1", OrderStatus.PLACED)
        order.cancel()

        assert_equals(OrderStatus.CANCELLED, order.get_status())


# Anemic model: must set up OrderService + mocks just to test
class OrderServiceTest:
    def __init__(self):
        self.order_repo = None
        self.notif = None
        self.audit = None
        # ... 5 more mocks for dependencies OrderService happens to need

    def cancel_order_blocked_when_shipped(self):
        # ... 20 lines of setup just to test one business rule
        pass


def run(name, test):
    try:
        test()
        print(f"PASS {name}")
    except AssertionError as e:
        print(f"FAIL {name}: {e}")


def main():
    order_test = OrderTest()
    run("cancel_blockedWhenShipped", order_test.cancel_blocked_when_shipped)
    run("cancel_succeeds_whenPlaced", order_test.cancel_succeeds_when_placed)

    service_test = OrderServiceTest()
    service_test.cancel_order_blocked_when_shipped()
    print("SKIP cancelOrder_blocked_whenShipped: needs OrderRepository, NotificationService and AuditService mocks")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <functional>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

enum class OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED };

class AssertionError : public runtime_error {
public:
    explicit AssertionError(const string& message) : runtime_error(message) {}
};

template <typename E>
void assertThrows(const function<void()>& executable) {
    try {
        executable();
    } catch (const E&) {
        return;
    } catch (...) {
        throw AssertionError("Unexpected exception type");
    }
    throw AssertionError("Expected an exception but nothing was thrown");
}

template <typename T>
void assertEquals(const T& expected, const T& actual) {
    if (!(expected == actual)) throw AssertionError("Values differ");
}

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

class Order {
public:
    Order(const string& id, OrderStatus status) : id(id), status(status) {}
    OrderStatus getStatus() const { return status; }
    void cancel() {
        if (status == OrderStatus::SHIPPED || status == OrderStatus::DELIVERED)
            throw DomainException("Cannot cancel a shipped or delivered order");
        status = OrderStatus::CANCELLED;
    }
private:
    string id;
    OrderStatus status;
};

class OrderRepository {};
class NotificationService {};
class AuditService {};

// Rich model — pure unit test, zero dependencies
class OrderTest {
public:
    void cancel_blockedWhenShipped() {
        Order order("O-1", OrderStatus::SHIPPED);

        assertThrows<DomainException>([&]() { order.cancel(); });
    }

    void cancel_succeeds_whenPlaced() {
        Order order("O-1", OrderStatus::PLACED);
        order.cancel();

        assertEquals(OrderStatus::CANCELLED, order.getStatus());
    }
};

// Anemic model — must set up OrderService + mocks just to test
class OrderServiceTest {
public:
    OrderRepository*     orderRepo = nullptr;
    NotificationService* notif = nullptr;
    AuditService*        audit = nullptr;
    // ... 5 more mocks for dependencies OrderService happens to need

    void cancelOrder_blocked_whenShipped() {
        // ... 20 lines of setup just to test one business rule
    }
};

void run(const string& name, const function<void()>& test) {
    try {
        test();
        cout << "PASS " << name << endl;
    } catch (const AssertionError& e) {
        cout << "FAIL " << name << ": " << e.what() << endl;
    }
}

int main() {
    OrderTest orderTest;
    run("cancel_blockedWhenShipped", [&]() { orderTest.cancel_blockedWhenShipped(); });
    run("cancel_succeeds_whenPlaced", [&]() { orderTest.cancel_succeeds_whenPlaced(); });

    OrderServiceTest serviceTest;
    serviceTest.cancelOrder_blocked_whenShipped();
    cout << "SKIP cancelOrder_blocked_whenShipped: needs OrderRepository, NotificationService and AuditService mocks" << endl;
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
        OrderTest orderTest = new OrderTest();
        Run("cancel_blockedWhenShipped", orderTest.Cancel_BlockedWhenShipped);
        Run("cancel_succeeds_whenPlaced", orderTest.Cancel_Succeeds_WhenPlaced);

        OrderServiceTest serviceTest = new OrderServiceTest();
        serviceTest.CancelOrder_Blocked_WhenShipped();
        Console.WriteLine("SKIP cancelOrder_blocked_whenShipped: needs OrderRepository, NotificationService and AuditService mocks");
    }

    static void Run(string name, Action test)
    {
        try
        {
            test();
            Console.WriteLine("PASS " + name);
        }
        catch (AssertionException e)
        {
            Console.WriteLine("FAIL " + name + ": " + e.Message);
        }
    }
}

[AttributeUsage(AttributeTargets.Method)]
class TestAttribute : Attribute { }

[AttributeUsage(AttributeTargets.Field)]
class MockAttribute : Attribute { }

class AssertionException : Exception
{
    public AssertionException(string message) : base(message) { }
}

class Assert
{
    public static void Throws<T>(Action executable) where T : Exception
    {
        try
        {
            executable();
        }
        catch (T)
        {
            return;
        }
        catch (Exception e)
        {
            throw new AssertionException("Expected " + typeof(T).Name + " but got " + e.GetType().Name);
        }
        throw new AssertionException("Expected " + typeof(T).Name + " but nothing was thrown");
    }

    public static void AreEqual(object expected, object actual)
    {
        if (!expected.Equals(actual))
            throw new AssertionException("Expected " + expected + " but got " + actual);
    }
}

enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

class Order
{
    private readonly string id;
    private OrderStatus status;

    public Order(string id, OrderStatus status)
    {
        this.id = id;
        this.status = status;
    }

    public OrderStatus GetStatus() { return status; }

    public void Cancel()
    {
        if (status == OrderStatus.SHIPPED || status == OrderStatus.DELIVERED)
            throw new DomainException("Cannot cancel a shipped or delivered order");
        status = OrderStatus.CANCELLED;
    }
}

interface IOrderRepository { }

interface INotificationService { }

interface IAuditService { }

// Rich model: pure unit test, zero dependencies
class OrderTest
{
    [Test]
    public void Cancel_BlockedWhenShipped()
    {
        Order order = new Order("O-1", OrderStatus.SHIPPED);

        Assert.Throws<DomainException>(() => order.Cancel());
    }

    [Test]
    public void Cancel_Succeeds_WhenPlaced()
    {
        Order order = new Order("O-1", OrderStatus.PLACED);
        order.Cancel();

        Assert.AreEqual(OrderStatus.CANCELLED, order.GetStatus());
    }
}

// Anemic model: must set up OrderService + mocks just to test
class OrderServiceTest
{
    [Mock] public IOrderRepository orderRepo;
    [Mock] public INotificationService notif;
    [Mock] public IAuditService audit;
    // ... 5 more mocks for dependencies OrderService happens to need

    [Test]
    public void CancelOrder_Blocked_WhenShipped()
    {
        // ... 20 lines of setup just to test one business rule
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type OrderStatus int

const (
	DRAFT OrderStatus = iota
	PLACED
	SHIPPED
	DELIVERED
	CANCELLED
)

func (s OrderStatus) String() string {
	return [...]string{"DRAFT", "PLACED", "SHIPPED", "DELIVERED", "CANCELLED"}[s]
}

var ErrDomain = errors.New("domain rule broken")

type AssertionError struct {
	message string
}

func assertErrorIs(err error, target error) {
	if err == nil {
		panic(AssertionError{"Expected an error but nothing was returned"})
	}
	if !errors.Is(err, target) {
		panic(AssertionError{"Expected " + target.Error() + " but got " + err.Error()})
	}
}

func assertEquals(expected, actual interface{}) {
	if expected != actual {
		panic(AssertionError{fmt.Sprintf("Expected %v but got %v", expected, actual)})
	}
}

type Order struct {
	id     string
	status OrderStatus
}

func NewOrder(id string, status OrderStatus) *Order {
	return &Order{id: id, status: status}
}

func (o *Order) GetStatus() OrderStatus { return o.status }

func (o *Order) Cancel() error {
	if o.status == SHIPPED || o.status == DELIVERED {
		return fmt.Errorf("%w: Cannot cancel a shipped or delivered order", ErrDomain)
	}
	o.status = CANCELLED
	return nil
}

type OrderRepository interface{}
type NotificationService interface{}
type AuditService interface{}

// Rich model: pure unit test, zero dependencies
type OrderTest struct{}

func (OrderTest) Cancel_BlockedWhenShipped() {
	order := NewOrder("O-1", SHIPPED)

	assertErrorIs(order.Cancel(), ErrDomain)
}

func (OrderTest) Cancel_Succeeds_WhenPlaced() {
	order := NewOrder("O-1", PLACED)
	order.Cancel()

	assertEquals(CANCELLED, order.GetStatus())
}

// Anemic model: must set up OrderService + mocks just to test
type OrderServiceTest struct {
	orderRepo OrderRepository
	notif     NotificationService
	audit     AuditService
	// ... 5 more mocks for dependencies OrderService happens to need
}

func (OrderServiceTest) CancelOrder_Blocked_WhenShipped() {
	// ... 20 lines of setup just to test one business rule
}

func run(name string, test func()) {
	defer func() {
		if r := recover(); r != nil {
			if a, ok := r.(AssertionError); ok {
				fmt.Println("FAIL " + name + ": " + a.message)
				return
			}
			panic(r)
		}
	}()
	test()
	fmt.Println("PASS " + name)
}

func main() {
	orderTest := OrderTest{}
	run("cancel_blockedWhenShipped", orderTest.Cancel_BlockedWhenShipped)
	run("cancel_succeeds_whenPlaced", orderTest.Cancel_Succeeds_WhenPlaced)

	serviceTest := OrderServiceTest{}
	serviceTest.CancelOrder_Blocked_WhenShipped()
	fmt.Println("SKIP cancelOrder_blocked_whenShipped: needs OrderRepository, NotificationService and AuditService mocks")
}
```

---

## 8. When Anemic is Actually Fine

Rich domain models are not always the right choice. There are legitimate scenarios where anemic models are appropriate and pragmatic.

THE REAL SIGNAL**

Use a rich model when your domain has **complex business rules, state transitions, or invariants** that need to be enforced consistently.

If you're writing validation logic in multiple services, if services are growing massive, or if bugs keep appearing because rules were applied inconsistently those are all signs you need a richer model.

---

## 9. Migrating from Anemic to Rich

Most real codebases start anemic and grow into problems. Here's a practical, step-by-step approach to migrating without rewriting everything at once.

**Step 1: Stop adding new setters**

For any new field, don't add a setter. Add a meaningful method instead. `setStatus("CANCELLED")` → `cancel()`. This is the smallest possible change and immediately starts moving in the right direction.

**Step 2: Move logic from services into objects, one rule at a time**

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order("PLACED");

        // Find this in OrderService:
        if (!"SHIPPED".equals(order.getStatus())) {
            order.setStatus("CANCELLED");
        }
        System.out.println("Before, rule in OrderService: " + order.getStatus());

        order = new Order("PLACED");

        // Move it to Order, then the service becomes:
        order.cancel();  // the rule now lives in Order
        System.out.println("After, rule in Order: " + order.getStatus());

        Order shipped = new Order("SHIPPED");
        shipped.cancel();
        System.out.println("Shipped order after cancel(): " + shipped.getStatus());
    }
}

class Order {
    private String status;

    Order(String status) {
        this.status = status;
    }

    public String getStatus()         { return status; }
    public void   setStatus(String s) { this.status = s; }

    public void cancel() {
        if (!"SHIPPED".equals(status)) {
            status = "CANCELLED";
        }
    }
}
```

**python**

```python
class Order:
    def __init__(self, status):
        self._status = status

    def get_status(self):
        return self._status

    def set_status(self, s):
        self._status = s

    def cancel(self):
        if self._status != "SHIPPED":
            self._status = "CANCELLED"


def main():
    order = Order("PLACED")

    # Find this in OrderService:
    if order.get_status() != "SHIPPED":
        order.set_status("CANCELLED")
    print("Before, rule in OrderService: " + order.get_status())

    order = Order("PLACED")

    # Move it to Order, then the service becomes:
    order.cancel()  # the rule now lives in Order
    print("After, rule in Order: " + order.get_status())

    shipped = Order("SHIPPED")
    shipped.cancel()
    print("Shipped order after cancel(): " + shipped.get_status())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Order {
public:
    explicit Order(const string& status) : status(status) {}
    string getStatus() const { return status; }
    void setStatus(const string& s) { status = s; }

    void cancel() {
        if (status != "SHIPPED") {
            status = "CANCELLED";
        }
    }
private:
    string status;
};

int main() {
    Order order("PLACED");

    // Find this in OrderService:
    if (order.getStatus() != "SHIPPED") {
        order.setStatus("CANCELLED");
    }
    cout << "Before, rule in OrderService: " << order.getStatus() << endl;

    order = Order("PLACED");

    // Move it to Order, then the service becomes:
    order.cancel();  // the rule now lives in Order
    cout << "After, rule in Order: " << order.getStatus() << endl;

    Order shipped("SHIPPED");
    shipped.cancel();
    cout << "Shipped order after cancel(): " << shipped.getStatus() << endl;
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
        Order order = new Order("PLACED");

        // Find this in OrderService:
        if (order.GetStatus() != "SHIPPED")
        {
            order.SetStatus("CANCELLED");
        }
        Console.WriteLine("Before, rule in OrderService: " + order.GetStatus());

        order = new Order("PLACED");

        // Move it to Order, then the service becomes:
        order.Cancel();  // the rule now lives in Order
        Console.WriteLine("After, rule in Order: " + order.GetStatus());

        Order shipped = new Order("SHIPPED");
        shipped.Cancel();
        Console.WriteLine("Shipped order after cancel(): " + shipped.GetStatus());
    }
}

class Order
{
    private string status;

    public Order(string status)
    {
        this.status = status;
    }

    public string GetStatus() { return status; }
    public void SetStatus(string s) { status = s; }

    public void Cancel()
    {
        if (status != "SHIPPED")
        {
            status = "CANCELLED";
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	status string
}

func NewOrder(status string) *Order {
	return &Order{status: status}
}

func (o *Order) GetStatus() string  { return o.status }
func (o *Order) SetStatus(s string) { o.status = s }

func (o *Order) Cancel() {
	if o.status != "SHIPPED" {
		o.status = "CANCELLED"
	}
}

func main() {
	order := NewOrder("PLACED")

	// Find this in OrderService:
	if order.GetStatus() != "SHIPPED" {
		order.SetStatus("CANCELLED")
	}
	fmt.Println("Before, rule in OrderService: " + order.GetStatus())

	order = NewOrder("PLACED")

	// Move it to Order, then the service becomes:
	order.Cancel() // the rule now lives in Order
	fmt.Println("After, rule in Order: " + order.GetStatus())

	shipped := NewOrder("SHIPPED")
	shipped.Cancel()
	fmt.Println("Shipped order after cancel(): " + shipped.GetStatus())
}
```

**Step 3: Replace string status with an enum**

**java**

```java
public class Main {
    public static void main(String[] args) {
        LegacyOrder order = new LegacyOrder();

        // From brittle strings:
        order.setStatus("CANCELLED");
        System.out.println("String status: " + order.getStatus());
        order.setStatus("CANCELED");
        System.out.println("Typo accepted silently: " + order.getStatus());

        Order typed = new Order();
        typed.setStatus(OrderStatus.CANCELLED);
        System.out.println("Enum status: " + typed.getStatus());

        StringBuilder allowed = new StringBuilder();
        for (OrderStatus s : OrderStatus.values()) {
            if (allowed.length() > 0) allowed.append(" ");
            allowed.append(s);
        }
        System.out.println("Allowed values: " + allowed);
    }
}

// To type-safe enum:
enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class LegacyOrder {
    private String status = "DRAFT";

    public String getStatus()         { return status; }
    public void   setStatus(String s) { this.status = s; }
}

class Order {
    private OrderStatus status = OrderStatus.DRAFT;

    public OrderStatus getStatus()              { return status; }
    public void        setStatus(OrderStatus s) { this.status = s; }
}
```

**python**

```python
from enum import Enum


# To type-safe enum:
class OrderStatus(Enum):
    DRAFT = "DRAFT"
    PLACED = "PLACED"
    SHIPPED = "SHIPPED"
    DELIVERED = "DELIVERED"
    CANCELLED = "CANCELLED"


class LegacyOrder:
    def __init__(self):
        self._status = "DRAFT"

    def get_status(self):
        return self._status

    def set_status(self, s):
        self._status = s


class Order:
    def __init__(self):
        self._status = OrderStatus.DRAFT

    def get_status(self):
        return self._status

    def set_status(self, s):
        self._status = s


def main():
    order = LegacyOrder()

    # From brittle strings:
    order.set_status("CANCELLED")
    print("String status: " + order.get_status())
    order.set_status("CANCELED")
    print("Typo accepted silently: " + order.get_status())

    typed = Order()
    typed.set_status(OrderStatus.CANCELLED)
    print("Enum status: " + typed.get_status().name)

    print("Allowed values: " + " ".join(s.name for s in OrderStatus))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// To type-safe enum:
enum class OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED };

const OrderStatus ALL_STATUSES[] = {
    OrderStatus::DRAFT, OrderStatus::PLACED, OrderStatus::SHIPPED,
    OrderStatus::DELIVERED, OrderStatus::CANCELLED
};

string toString(OrderStatus s) {
    switch (s) {
        case OrderStatus::DRAFT: return "DRAFT";
        case OrderStatus::PLACED: return "PLACED";
        case OrderStatus::SHIPPED: return "SHIPPED";
        case OrderStatus::DELIVERED: return "DELIVERED";
        case OrderStatus::CANCELLED: return "CANCELLED";
    }
    return "";
}

class LegacyOrder {
public:
    string getStatus() const { return status; }
    void setStatus(const string& s) { status = s; }
private:
    string status = "DRAFT";
};

class Order {
public:
    OrderStatus getStatus() const { return status; }
    void setStatus(OrderStatus s) { status = s; }
private:
    OrderStatus status = OrderStatus::DRAFT;
};

int main() {
    LegacyOrder order;

    // From brittle strings:
    order.setStatus("CANCELLED");
    cout << "String status: " << order.getStatus() << endl;
    order.setStatus("CANCELED");
    cout << "Typo accepted silently: " << order.getStatus() << endl;

    Order typed;
    typed.setStatus(OrderStatus::CANCELLED);
    cout << "Enum status: " << toString(typed.getStatus()) << endl;

    string allowed;
    for (OrderStatus s : ALL_STATUSES) {
        if (!allowed.empty()) allowed += " ";
        allowed += toString(s);
    }
    cout << "Allowed values: " << allowed << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        LegacyOrder order = new LegacyOrder();

        // From brittle strings:
        order.SetStatus("CANCELLED");
        Console.WriteLine("String status: " + order.GetStatus());
        order.SetStatus("CANCELED");
        Console.WriteLine("Typo accepted silently: " + order.GetStatus());

        Order typed = new Order();
        typed.SetStatus(OrderStatus.CANCELLED);
        Console.WriteLine("Enum status: " + typed.GetStatus());

        string allowed = string.Join(" ", Enum.GetValues(typeof(OrderStatus)).Cast<OrderStatus>().Select(s => s.ToString()).ToArray());
        Console.WriteLine("Allowed values: " + allowed);
    }
}

// To type-safe enum:
enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class LegacyOrder
{
    private string status = "DRAFT";

    public string GetStatus() { return status; }
    public void SetStatus(string s) { status = s; }
}

class Order
{
    private OrderStatus status = OrderStatus.DRAFT;

    public OrderStatus GetStatus() { return status; }
    public void SetStatus(OrderStatus s) { status = s; }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

// To type-safe enum:
type OrderStatus int

const (
	DRAFT OrderStatus = iota
	PLACED
	SHIPPED
	DELIVERED
	CANCELLED
)

var orderStatusNames = []string{"DRAFT", "PLACED", "SHIPPED", "DELIVERED", "CANCELLED"}

func (s OrderStatus) String() string { return orderStatusNames[s] }

func OrderStatusValues() []OrderStatus {
	return []OrderStatus{DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED}
}

type LegacyOrder struct {
	status string
}

func (o *LegacyOrder) GetStatus() string  { return o.status }
func (o *LegacyOrder) SetStatus(s string) { o.status = s }

type Order struct {
	status OrderStatus
}

func (o *Order) GetStatus() OrderStatus  { return o.status }
func (o *Order) SetStatus(s OrderStatus) { o.status = s }

func main() {
	order := &LegacyOrder{status: "DRAFT"}

	// From brittle strings:
	order.SetStatus("CANCELLED")
	fmt.Println("String status: " + order.GetStatus())
	order.SetStatus("CANCELED")
	fmt.Println("Typo accepted silently: " + order.GetStatus())

	typed := &Order{status: DRAFT}
	typed.SetStatus(CANCELLED)
	fmt.Println("Enum status: " + typed.GetStatus().String())

	names := []string{}
	for _, s := range OrderStatusValues() {
		names = append(names, s.String())
	}
	fmt.Println("Allowed values: " + strings.Join(names, " "))
}
```

**Step 4: Make invalid states unrepresentable**

Use the type system to prevent impossible states. If an order can't exist without items, enforce that in the constructor. If total must always equal the sum of items, make `setTotal()` private and recalculate automatically when items change.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class Main {
    public static void main(String[] args) {
        List<OrderItem> items = new ArrayList<>();
        items.add(new OrderItem("P-1", 2));
        items.add(new OrderItem("P-2", 1));

        Order order = Order.place(new CustomerId("C-7"), items);
        System.out.println("Placed order for " + order.getCustomerId().value() + " with " + order.getItems().size() + " items");
        System.out.println("Status: " + order.getStatus());
        System.out.println("Order id length: " + order.getId().toString().length());

        try {
            Order.place(new CustomerId("C-8"), new ArrayList<>());
        } catch (DomainException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}

enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException extends RuntimeException {
    DomainException(String message) {
        super(message);
    }
}

class CustomerId {
    private final String value;

    CustomerId(String value) {
        this.value = value;
    }

    public String value() { return value; }
}

class OrderItem {
    private final String productId;
    private final int    quantity;

    OrderItem(String productId, int quantity) {
        this.productId = productId;
        this.quantity = quantity;
    }

    public String productId() { return productId; }
    public int    quantity()  { return quantity; }
}

class Order {
    private final UUID            id;
    private final CustomerId      customerId;
    private final List<OrderItem> items;
    private       OrderStatus     status;

    private Order(UUID id, CustomerId customerId, List<OrderItem> items, OrderStatus status) {
        this.id = id;
        this.customerId = customerId;
        this.items = new ArrayList<>(items);
        this.status = status;
    }

    // Invalid state is impossible to construct
    public static Order place(CustomerId customerId, List<OrderItem> items) {
        if (items.isEmpty())
            throw new DomainException("Cannot place empty order");
        return new Order(UUID.randomUUID(), customerId, items, OrderStatus.PLACED);
    }

    public UUID            getId()         { return id; }
    public CustomerId      getCustomerId() { return customerId; }
    public List<OrderItem> getItems()      { return items; }
    public OrderStatus     getStatus()     { return status; }
}
```

**python**

```python
import uuid
from enum import Enum


class OrderStatus(Enum):
    DRAFT = "DRAFT"
    PLACED = "PLACED"
    SHIPPED = "SHIPPED"
    DELIVERED = "DELIVERED"
    CANCELLED = "CANCELLED"


class DomainException(Exception):
    pass


class CustomerId:
    def __init__(self, value):
        self._value = value

    def value(self):
        return self._value


class OrderItem:
    def __init__(self, product_id, quantity):
        self._product_id = product_id
        self._quantity = quantity

    def product_id(self):
        return self._product_id

    def quantity(self):
        return self._quantity


class Order:
    def __init__(self, order_id, customer_id, items, status):
        self._id = order_id
        self._customer_id = customer_id
        self._items = list(items)
        self._status = status

    # Invalid state is impossible to construct
    @staticmethod
    def place(customer_id, items):
        if not items:
            raise DomainException("Cannot place empty order")
        return Order(uuid.uuid4(), customer_id, items, OrderStatus.PLACED)

    def get_id(self):
        return self._id

    def get_customer_id(self):
        return self._customer_id

    def get_items(self):
        return self._items

    def get_status(self):
        return self._status


def main():
    items = [OrderItem("P-1", 2), OrderItem("P-2", 1)]

    order = Order.place(CustomerId("C-7"), items)
    print(f"Placed order for {order.get_customer_id().value()} with {len(order.get_items())} items")
    print(f"Status: {order.get_status().name}")
    print(f"Order id length: {len(str(order.get_id()))}")

    try:
        Order.place(CustomerId("C-8"), [])
    except DomainException as e:
        print(f"Rejected: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>
#include <iostream>
#include <random>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

enum class OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED };

string toString(OrderStatus s) {
    switch (s) {
        case OrderStatus::DRAFT: return "DRAFT";
        case OrderStatus::PLACED: return "PLACED";
        case OrderStatus::SHIPPED: return "SHIPPED";
        case OrderStatus::DELIVERED: return "DELIVERED";
        case OrderStatus::CANCELLED: return "CANCELLED";
    }
    return "";
}

class DomainException : public runtime_error {
public:
    explicit DomainException(const string& message) : runtime_error(message) {}
};

string generateUuid() {
    random_device rd;
    mt19937 gen(rd());
    uniform_int_distribution<int> dist(0, 15);
    const char* hex = "0123456789abcdef";
    string id;
    for (int i = 0; i < 36; i++) {
        if (i == 8 || i == 13 || i == 18 || i == 23) id += '-';
        else id += hex[dist(gen)];
    }
    return id;
}

class CustomerId {
public:
    explicit CustomerId(const string& value) : val(value) {}
    string value() const { return val; }
private:
    string val;
};

class OrderItem {
public:
    OrderItem(const string& productId, int quantity) : pid(productId), qty(quantity) {}
    string productId() const { return pid; }
    int quantity() const { return qty; }
private:
    string pid;
    int qty;
};

class Order {
public:
    // Invalid state is impossible to construct
    static Order place(const CustomerId& customerId, const vector<OrderItem>& items) {
        if (items.empty())
            throw DomainException("Cannot place empty order");
        return Order(generateUuid(), customerId, items, OrderStatus::PLACED);
    }

    string getId() const { return id; }
    CustomerId getCustomerId() const { return customerId; }
    const vector<OrderItem>& getItems() const { return items; }
    OrderStatus getStatus() const { return status; }

private:
    Order(const string& id, const CustomerId& customerId, const vector<OrderItem>& items, OrderStatus status)
        : id(id), customerId(customerId), items(items), status(status) {}

    string id;
    CustomerId customerId;
    vector<OrderItem> items;
    OrderStatus status;
};

int main() {
    vector<OrderItem> items;
    items.push_back(OrderItem("P-1", 2));
    items.push_back(OrderItem("P-2", 1));

    Order order = Order::place(CustomerId("C-7"), items);
    cout << "Placed order for " << order.getCustomerId().value() << " with " << order.getItems().size() << " items" << endl;
    cout << "Status: " << toString(order.getStatus()) << endl;
    cout << "Order id length: " << order.getId().length() << endl;

    try {
        Order::place(CustomerId("C-8"), vector<OrderItem>());
    } catch (const DomainException& e) {
        cout << "Rejected: " << e.what() << endl;
    }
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
        List<OrderItem> items = new List<OrderItem>();
        items.Add(new OrderItem("P-1", 2));
        items.Add(new OrderItem("P-2", 1));

        Order order = Order.Place(new CustomerId("C-7"), items);
        Console.WriteLine("Placed order for " + order.GetCustomerId().Value() + " with " + order.GetItems().Count + " items");
        Console.WriteLine("Status: " + order.GetStatus());
        Console.WriteLine("Order id length: " + order.GetId().ToString().Length);

        try
        {
            Order.Place(new CustomerId("C-8"), new List<OrderItem>());
        }
        catch (DomainException e)
        {
            Console.WriteLine("Rejected: " + e.Message);
        }
    }
}

enum OrderStatus { DRAFT, PLACED, SHIPPED, DELIVERED, CANCELLED }

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

class CustomerId
{
    private readonly string value;

    public CustomerId(string value)
    {
        this.value = value;
    }

    public string Value() { return value; }
}

class OrderItem
{
    private readonly string productId;
    private readonly int quantity;

    public OrderItem(string productId, int quantity)
    {
        this.productId = productId;
        this.quantity = quantity;
    }

    public string ProductId() { return productId; }
    public int Quantity() { return quantity; }
}

class Order
{
    private readonly Guid id;
    private readonly CustomerId customerId;
    private readonly List<OrderItem> items;
    private OrderStatus status;

    private Order(Guid id, CustomerId customerId, List<OrderItem> items, OrderStatus status)
    {
        this.id = id;
        this.customerId = customerId;
        this.items = new List<OrderItem>(items);
        this.status = status;
    }

    // Invalid state is impossible to construct
    public static Order Place(CustomerId customerId, List<OrderItem> items)
    {
        if (items.Count == 0)
            throw new DomainException("Cannot place empty order");
        return new Order(Guid.NewGuid(), customerId, items, OrderStatus.PLACED);
    }

    public Guid GetId() { return id; }
    public CustomerId GetCustomerId() { return customerId; }
    public List<OrderItem> GetItems() { return items; }
    public OrderStatus GetStatus() { return status; }
}
```

**go**

```go
package main

import (
	"crypto/rand"
	"errors"
	"fmt"
)

type OrderStatus int

const (
	DRAFT OrderStatus = iota
	PLACED
	SHIPPED
	DELIVERED
	CANCELLED
)

func (s OrderStatus) String() string {
	return [...]string{"DRAFT", "PLACED", "SHIPPED", "DELIVERED", "CANCELLED"}[s]
}

func newUUID() string {
	b := make([]byte, 16)
	rand.Read(b)
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	return fmt.Sprintf("%x-%x-%x-%x-%x", b[0:4], b[4:6], b[6:8], b[8:10], b[10:16])
}

type CustomerId struct {
	value string
}

func (c CustomerId) Value() string { return c.value }

type OrderItem struct {
	productID string
	quantity  int
}

func (i OrderItem) ProductId() string { return i.productID }
func (i OrderItem) Quantity() int     { return i.quantity }

type Order struct {
	id         string
	customerID CustomerId
	items      []OrderItem
	status     OrderStatus
}

// Invalid state is impossible to construct
func Place(customerID CustomerId, items []OrderItem) (*Order, error) {
	if len(items) == 0 {
		return nil, errors.New("Cannot place empty order")
	}
	copied := append([]OrderItem{}, items...)
	return &Order{id: newUUID(), customerID: customerID, items: copied, status: PLACED}, nil
}

func (o *Order) GetID() string             { return o.id }
func (o *Order) GetCustomerID() CustomerId { return o.customerID }
func (o *Order) GetItems() []OrderItem     { return o.items }
func (o *Order) GetStatus() OrderStatus    { return o.status }

func main() {
	items := []OrderItem{{"P-1", 2}, {"P-2", 1}}

	order, _ := Place(CustomerId{"C-7"}, items)
	fmt.Printf("Placed order for %s with %d items\n", order.GetCustomerID().Value(), len(order.GetItems()))
	fmt.Println("Status:", order.GetStatus())
	fmt.Println("Order id length:", len(order.GetID()))

	if _, err := Place(CustomerId{"C-8"}, []OrderItem{}); err != nil {
		fmt.Println("Rejected: " + err.Error())
	}
}
```

**Step 5: Replace service method logic with object method calls**

Once rules are in the objects, the service methods shrink to 3–5 lines. A service that loads, calls, saves, and emits an event is the ideal end state.

> You don't have to migrate everything at once. Start with the most bug-prone part of your system usually where rules are duplicated or where services have grown largest. Move one rule into the domain object, write a pure unit test for it, delete the corresponding service logic. Repeat.

---

## 10. Summary

- ****Anemic domain model:** objects hold only data fields and getters/setters. All business logic lives in service classes. Objects know nothing about what they can do.
- ****Rich domain model:** objects hold data AND behaviour. Business rules live inside the objects they apply to. Services only orchestrate load, call, save, emit.
- **Anemic models look clean early but become unmaintainable services grow into god classes, rules get duplicated, and state can be bypassed through setters.
- **Rich models make rules impossible to bypass the only way to cancel an order is through `order.cancel()`, which enforces the rule every time, everywhere.
- **Rich domain objects are easier to unit test a pure `new Order().cancel()` test needs no mocks, no Spring context, no database setup.
- **Use rich models when the domain has complex rules, state transitions, or invariants. Use anemic when it's genuinely just CRUD with no domain logic.
- Migrate gradually: stop adding setters, move one rule at a time into domain objects, use enums over strings, make invalid states unrepresentable.
- The goal: services become thin orchestrators (3–10 lines). Domain objects become self-documenting, self-protecting, independently testable.
