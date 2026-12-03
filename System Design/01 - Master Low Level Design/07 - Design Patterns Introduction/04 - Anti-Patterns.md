# Anti-Patterns

*Master Low Level Design › Design Patterns Introduction*

Source: https://algorithmxlr8.io/lld/anti-patterns

## 1. What Is an Anti-Pattern

Every codebase accumulates habits. Some of those habits solve a problem cleanly and become patterns worth reusing. Others solve the immediate problem while quietly making the next ten problems harder.

That second kind is an anti-pattern. It is not bad code by accident, it is a common, well intentioned response to a recurring situation that looks reasonable in the moment but turns out to be counterproductive once the codebase grows.

> An anti-pattern is a common response to a recurring problem that appears reasonable at first but is ultimately counterproductive.

Anti-patterns are useful to learn precisely because they look like good decisions. A single class that "just handles orders" feels tidy on day one. A quick copy of a function feels faster than extracting a shared one. The trouble shows up later, when the shortcut has been repeated fifty times.

This lesson walks through five anti-patterns you will meet in almost every real project: the God Object, Spaghetti Code, the Golden Hammer, Copy Paste Programming, and Magic Numbers and Strings. For each one we look at what it looks like, why teams fall into it, and a concrete refactor that pulls the code back toward something maintainable.

- God Object, one class or module that knows and does too much
- Spaghetti Code, control flow so tangled that no one can trace it confidently
- Golden Hammer, forcing a single familiar tool onto every problem
- Copy Paste Programming, duplicating code instead of extracting shared logic
- Magic Numbers and Strings, unexplained literal values scattered through the code

> **Why bother naming these**
> 
> Naming an anti-pattern gives a team a shared vocabulary. Instead of a vague code review comment, you can say "this is turning into a God Object" and everyone knows roughly what is wrong and what to do about it.

---

## 2. God Object

A God Object is a single class or module that has grown to know about, and do, far more than its name suggests. It ends up touching the database, sending emails, calculating prices, and logging everything, all in one place.

#### What It Looks Like

The telltale sign is a class whose name is generic, like Manager, Handler, or Controller, and whose method list scrolls past several screens.

Below, an OrderManager class owns persistence, notifications, payments, and inventory. Any change to how email is sent means editing the same file that also calculates totals.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        OrderManager manager = new OrderManager(new Database(), new Mailer(), new PaymentGateway(), new Inventory());
        Order order = new Order("A1", "C7", "asha@example.com", Arrays.asList("pen", "notebook"), 250.0);
        manager.placeOrder(order);
        manager.cancelOrder("A1");
    }
}

class OrderManager {
    private final Database db;
    private final Mailer mailer;
    private final PaymentGateway paymentGateway;
    private final Inventory inventory;

    OrderManager(Database db, Mailer mailer, PaymentGateway paymentGateway, Inventory inventory) {
        this.db = db;
        this.mailer = mailer;
        this.paymentGateway = paymentGateway;
        this.inventory = inventory;
    }

    void placeOrder(Order order) {
        db.save("orders", order);
        inventory.reduce(order.getItems());
        paymentGateway.charge(order.getCustomerId(), order.getTotal());
        mailer.send(order.getCustomerEmail(), "Order confirmed", order.summary());
        System.out.println("order placed: " + order.getId());
    }

    void cancelOrder(String orderId) {
        Order order = db.find("orders", orderId);
        inventory.restore(order.getItems());
        paymentGateway.refund(order.getCustomerId(), order.getTotal());
        mailer.send(order.getCustomerEmail(), "Order cancelled", "Your order was cancelled.");
        System.out.println("order cancelled: " + orderId);
    }
}

class Order {
    private final String id;
    private final String customerId;
    private final String customerEmail;
    private final List<String> items;
    private final double total;

    Order(String id, String customerId, String customerEmail, List<String> items, double total) {
        this.id = id;
        this.customerId = customerId;
        this.customerEmail = customerEmail;
        this.items = items;
        this.total = total;
    }

    String getId() { return id; }
    String getCustomerId() { return customerId; }
    String getCustomerEmail() { return customerEmail; }
    List<String> getItems() { return items; }
    double getTotal() { return total; }

    String summary() {
        return "order " + id + " with " + items.size() + " items, total " + String.format("%.2f", total);
    }
}

class Database {
    private final Map<String, Order> rows = new HashMap<>();

    void save(String table, Order order) {
        rows.put(table + "/" + order.getId(), order);
        System.out.println("db: saved " + order.getId() + " in " + table);
    }

    Order find(String table, String id) {
        System.out.println("db: loaded " + id + " from " + table);
        return rows.get(table + "/" + id);
    }
}

class Mailer {
    void send(String to, String subject, String body) {
        System.out.println("mail to " + to + ": " + subject + " | " + body);
    }
}

class PaymentGateway {
    void charge(String customerId, double amount) {
        System.out.println("payment: charged " + customerId + " " + String.format("%.2f", amount));
    }

    void refund(String customerId, double amount) {
        System.out.println("payment: refunded " + customerId + " " + String.format("%.2f", amount));
    }
}

class Inventory {
    void reduce(List<String> items) {
        System.out.println("inventory: reduced " + String.join(", ", items));
    }

    void restore(List<String> items) {
        System.out.println("inventory: restored " + String.join(", ", items));
    }
}
```

**python**

```python
class OrderManager:
    def __init__(self, db, mailer, payment_gateway, inventory):
        self.db = db
        self.mailer = mailer
        self.payment_gateway = payment_gateway
        self.inventory = inventory

    def place_order(self, order):
        self.db.save("orders", order)
        self.inventory.reduce(order.items)
        self.payment_gateway.charge(order.customer_id, order.total)
        self.mailer.send(order.customer_email, "Order confirmed", order.summary())
        print("order placed:", order.id)

    def cancel_order(self, order_id):
        order = self.db.find("orders", order_id)
        self.inventory.restore(order.items)
        self.payment_gateway.refund(order.customer_id, order.total)
        self.mailer.send(order.customer_email, "Order cancelled", "Your order was cancelled.")
        print("order cancelled:", order_id)


class Order:
    def __init__(self, id, customer_id, customer_email, items, total):
        self.id = id
        self.customer_id = customer_id
        self.customer_email = customer_email
        self.items = items
        self.total = total

    def summary(self):
        return f"order {self.id} with {len(self.items)} items, total {self.total:.2f}"


class Database:
    def __init__(self):
        self.rows = {}

    def save(self, table, order):
        self.rows[table + "/" + order.id] = order
        print(f"db: saved {order.id} in {table}")

    def find(self, table, id):
        print(f"db: loaded {id} from {table}")
        return self.rows.get(table + "/" + id)


class Mailer:
    def send(self, to, subject, body):
        print(f"mail to {to}: {subject} | {body}")


class PaymentGateway:
    def charge(self, customer_id, amount):
        print(f"payment: charged {customer_id} {amount:.2f}")

    def refund(self, customer_id, amount):
        print(f"payment: refunded {customer_id} {amount:.2f}")


class Inventory:
    def reduce(self, items):
        print("inventory: reduced " + ", ".join(items))

    def restore(self, items):
        print("inventory: restored " + ", ".join(items))


def main():
    manager = OrderManager(Database(), Mailer(), PaymentGateway(), Inventory())
    order = Order("A1", "C7", "asha@example.com", ["pen", "notebook"], 250.0)
    manager.place_order(order)
    manager.cancel_order("A1")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <cstdio>
using namespace std;

string money(double amount) {
    char buf[32];
    snprintf(buf, sizeof(buf), "%.2f", amount);
    return buf;
}

string joinItems(const vector<string>& items) {
    string out;
    for (size_t i = 0; i < items.size(); i++) {
        if (i > 0) out += ", ";
        out += items[i];
    }
    return out;
}

class Order {
public:
    Order(string id, string customerId, string customerEmail, vector<string> items, double total)
        : id(id), customerId(customerId), customerEmail(customerEmail), items(items), total(total) {}

    string getId() { return id; }
    string getCustomerId() { return customerId; }
    string getCustomerEmail() { return customerEmail; }
    vector<string> getItems() { return items; }
    double getTotal() { return total; }

    string summary() {
        return "order " + id + " with " + to_string(items.size()) + " items, total " + money(total);
    }

private:
    string id;
    string customerId;
    string customerEmail;
    vector<string> items;
    double total;
};

class Database {
public:
    void save(string table, Order* order) {
        rows[table + "/" + order->getId()] = order;
        cout << "db: saved " << order->getId() << " in " << table << endl;
    }

    Order* find(string table, string id) {
        cout << "db: loaded " << id << " from " << table << endl;
        return rows[table + "/" + id];
    }

private:
    map<string, Order*> rows;
};

class Mailer {
public:
    void send(string to, string subject, string body) {
        cout << "mail to " << to << ": " << subject << " | " << body << endl;
    }
};

class PaymentGateway {
public:
    void charge(string customerId, double amount) {
        cout << "payment: charged " << customerId << " " << money(amount) << endl;
    }

    void refund(string customerId, double amount) {
        cout << "payment: refunded " << customerId << " " << money(amount) << endl;
    }
};

class Inventory {
public:
    void reduce(vector<string> items) {
        cout << "inventory: reduced " << joinItems(items) << endl;
    }

    void restore(vector<string> items) {
        cout << "inventory: restored " << joinItems(items) << endl;
    }
};

class OrderManager {
public:
    OrderManager(Database* db, Mailer* mailer, PaymentGateway* paymentGateway, Inventory* inventory)
        : db(db), mailer(mailer), paymentGateway(paymentGateway), inventory(inventory) {}

    void placeOrder(Order* order) {
        db->save("orders", order);
        inventory->reduce(order->getItems());
        paymentGateway->charge(order->getCustomerId(), order->getTotal());
        mailer->send(order->getCustomerEmail(), "Order confirmed", order->summary());
        cout << "order placed: " << order->getId() << endl;
    }

    void cancelOrder(string orderId) {
        Order* order = db->find("orders", orderId);
        inventory->restore(order->getItems());
        paymentGateway->refund(order->getCustomerId(), order->getTotal());
        mailer->send(order->getCustomerEmail(), "Order cancelled", "Your order was cancelled.");
        cout << "order cancelled: " << orderId << endl;
    }

private:
    Database* db;
    Mailer* mailer;
    PaymentGateway* paymentGateway;
    Inventory* inventory;
};

int main() {
    Database db;
    Mailer mailer;
    PaymentGateway paymentGateway;
    Inventory inventory;
    OrderManager manager(&db, &mailer, &paymentGateway, &inventory);
    Order order("A1", "C7", "asha@example.com", {"pen", "notebook"}, 250.0);
    manager.placeOrder(&order);
    manager.cancelOrder("A1");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        OrderManager manager = new OrderManager(new Database(), new Mailer(), new PaymentGateway(), new Inventory());
        Order order = new Order("A1", "C7", "asha@example.com", new List<string> { "pen", "notebook" }, 250.0);
        manager.PlaceOrder(order);
        manager.CancelOrder("A1");
    }
}

class OrderManager
{
    private readonly Database db;
    private readonly Mailer mailer;
    private readonly PaymentGateway paymentGateway;
    private readonly Inventory inventory;

    public OrderManager(Database db, Mailer mailer, PaymentGateway paymentGateway, Inventory inventory)
    {
        this.db = db;
        this.mailer = mailer;
        this.paymentGateway = paymentGateway;
        this.inventory = inventory;
    }

    public void PlaceOrder(Order order)
    {
        db.Save("orders", order);
        inventory.Reduce(order.Items);
        paymentGateway.Charge(order.CustomerId, order.Total);
        mailer.Send(order.CustomerEmail, "Order confirmed", order.Summary());
        Console.WriteLine("order placed: " + order.Id);
    }

    public void CancelOrder(string orderId)
    {
        Order order = db.Find("orders", orderId);
        inventory.Restore(order.Items);
        paymentGateway.Refund(order.CustomerId, order.Total);
        mailer.Send(order.CustomerEmail, "Order cancelled", "Your order was cancelled.");
        Console.WriteLine("order cancelled: " + orderId);
    }
}

class Order
{
    public string Id { get; private set; }
    public string CustomerId { get; private set; }
    public string CustomerEmail { get; private set; }
    public List<string> Items { get; private set; }
    public double Total { get; private set; }

    public Order(string id, string customerId, string customerEmail, List<string> items, double total)
    {
        Id = id;
        CustomerId = customerId;
        CustomerEmail = customerEmail;
        Items = items;
        Total = total;
    }

    public string Summary()
    {
        return "order " + Id + " with " + Items.Count + " items, total " + Total.ToString("F2", CultureInfo.InvariantCulture);
    }
}

class Database
{
    private readonly Dictionary<string, Order> rows = new Dictionary<string, Order>();

    public void Save(string table, Order order)
    {
        rows[table + "/" + order.Id] = order;
        Console.WriteLine("db: saved " + order.Id + " in " + table);
    }

    public Order Find(string table, string id)
    {
        Console.WriteLine("db: loaded " + id + " from " + table);
        return rows[table + "/" + id];
    }
}

class Mailer
{
    public void Send(string to, string subject, string body)
    {
        Console.WriteLine("mail to " + to + ": " + subject + " | " + body);
    }
}

class PaymentGateway
{
    public void Charge(string customerId, double amount)
    {
        Console.WriteLine("payment: charged " + customerId + " " + amount.ToString("F2", CultureInfo.InvariantCulture));
    }

    public void Refund(string customerId, double amount)
    {
        Console.WriteLine("payment: refunded " + customerId + " " + amount.ToString("F2", CultureInfo.InvariantCulture));
    }
}

class Inventory
{
    public void Reduce(List<string> items)
    {
        Console.WriteLine("inventory: reduced " + string.Join(", ", items));
    }

    public void Restore(List<string> items)
    {
        Console.WriteLine("inventory: restored " + string.Join(", ", items));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Order struct {
	ID            string
	CustomerID    string
	CustomerEmail string
	Items         []string
	Total         float64
}

func (o *Order) Summary() string {
	return fmt.Sprintf("order %s with %d items, total %.2f", o.ID, len(o.Items), o.Total)
}

type Database struct {
	rows map[string]*Order
}

func NewDatabase() *Database {
	return &Database{rows: map[string]*Order{}}
}

func (d *Database) Save(table string, order *Order) {
	d.rows[table+"/"+order.ID] = order
	fmt.Printf("db: saved %s in %s\n", order.ID, table)
}

func (d *Database) Find(table string, id string) *Order {
	fmt.Printf("db: loaded %s from %s\n", id, table)
	return d.rows[table+"/"+id]
}

type Mailer struct{}

func (m *Mailer) Send(to, subject, body string) {
	fmt.Printf("mail to %s: %s | %s\n", to, subject, body)
}

type PaymentGateway struct{}

func (p *PaymentGateway) Charge(customerID string, amount float64) {
	fmt.Printf("payment: charged %s %.2f\n", customerID, amount)
}

func (p *PaymentGateway) Refund(customerID string, amount float64) {
	fmt.Printf("payment: refunded %s %.2f\n", customerID, amount)
}

type Inventory struct{}

func (i *Inventory) Reduce(items []string) {
	fmt.Println("inventory: reduced " + strings.Join(items, ", "))
}

func (i *Inventory) Restore(items []string) {
	fmt.Println("inventory: restored " + strings.Join(items, ", "))
}

type OrderManager struct {
	db             *Database
	mailer         *Mailer
	paymentGateway *PaymentGateway
	inventory      *Inventory
}

func NewOrderManager(db *Database, mailer *Mailer, paymentGateway *PaymentGateway, inventory *Inventory) *OrderManager {
	return &OrderManager{db: db, mailer: mailer, paymentGateway: paymentGateway, inventory: inventory}
}

func (m *OrderManager) PlaceOrder(order *Order) {
	m.db.Save("orders", order)
	m.inventory.Reduce(order.Items)
	m.paymentGateway.Charge(order.CustomerID, order.Total)
	m.mailer.Send(order.CustomerEmail, "Order confirmed", order.Summary())
	fmt.Println("order placed: " + order.ID)
}

func (m *OrderManager) CancelOrder(orderID string) {
	order := m.db.Find("orders", orderID)
	m.inventory.Restore(order.Items)
	m.paymentGateway.Refund(order.CustomerID, order.Total)
	m.mailer.Send(order.CustomerEmail, "Order cancelled", "Your order was cancelled.")
	fmt.Println("order cancelled: " + orderID)
}

func main() {
	manager := NewOrderManager(NewDatabase(), &Mailer{}, &PaymentGateway{}, &Inventory{})
	order := &Order{ID: "A1", CustomerID: "C7", CustomerEmail: "asha@example.com", Items: []string{"pen", "notebook"}, Total: 250.0}
	manager.PlaceOrder(order)
	manager.CancelOrder("A1")
}
```

#### Why It Happens

God Objects rarely start big. A class begins with one job, and every new feature request gets added to the class that already exists rather than a new one.

It feels efficient in the short term. There is no need to design a new abstraction, wire it up, or decide where it belongs. The cost is deferred until the class becomes too tangled to change safely.

#### How to Refactor Away From It

The fix is to split responsibilities along the lines of what actually changes together. Persistence, notification, payment, and inventory each become their own focused class, and the original object becomes a thin coordinator.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(new OrderRepository(new Database()), new NotificationService(new Mailer()),
                new PaymentProcessor(), new InventoryService());
        Order order = new Order("A1", "C7", "asha@example.com", Arrays.asList("pen", "notebook"), 250.0);
        service.placeOrder(order);
        service.cancelOrder("A1");
    }
}

class OrderRepository {
    private final Database db;
    OrderRepository(Database db) { this.db = db; }
    void save(Order order) { db.save("orders", order); }
    Order find(String orderId) { return db.find("orders", orderId); }
}

class NotificationService {
    private final Mailer mailer;
    NotificationService(Mailer mailer) { this.mailer = mailer; }
    void orderConfirmed(Order order) { mailer.send(order.getCustomerEmail(), "Order confirmed", order.summary()); }
    void orderCancelled(Order order) { mailer.send(order.getCustomerEmail(), "Order cancelled", "Your order was cancelled."); }
}

class OrderService {
    private final OrderRepository repository;
    private final NotificationService notifications;
    private final PaymentProcessor paymentProcessor;
    private final InventoryService inventoryService;

    OrderService(OrderRepository repository, NotificationService notifications,
                 PaymentProcessor paymentProcessor, InventoryService inventoryService) {
        this.repository = repository;
        this.notifications = notifications;
        this.paymentProcessor = paymentProcessor;
        this.inventoryService = inventoryService;
    }

    void placeOrder(Order order) {
        repository.save(order);
        inventoryService.reduce(order.getItems());
        paymentProcessor.charge(order.getCustomerId(), order.getTotal());
        notifications.orderConfirmed(order);
    }

    void cancelOrder(String orderId) {
        Order order = repository.find(orderId);
        inventoryService.restore(order.getItems());
        paymentProcessor.refund(order.getCustomerId(), order.getTotal());
        notifications.orderCancelled(order);
    }
}

class Order {
    private final String id;
    private final String customerId;
    private final String customerEmail;
    private final List<String> items;
    private final double total;

    Order(String id, String customerId, String customerEmail, List<String> items, double total) {
        this.id = id;
        this.customerId = customerId;
        this.customerEmail = customerEmail;
        this.items = items;
        this.total = total;
    }

    String getId() { return id; }
    String getCustomerId() { return customerId; }
    String getCustomerEmail() { return customerEmail; }
    List<String> getItems() { return items; }
    double getTotal() { return total; }

    String summary() {
        return "order " + id + " with " + items.size() + " items, total " + String.format("%.2f", total);
    }
}

class Database {
    private final Map<String, Order> rows = new HashMap<>();

    void save(String table, Order order) {
        rows.put(table + "/" + order.getId(), order);
        System.out.println("db: saved " + order.getId() + " in " + table);
    }

    Order find(String table, String id) {
        System.out.println("db: loaded " + id + " from " + table);
        return rows.get(table + "/" + id);
    }
}

class Mailer {
    void send(String to, String subject, String body) {
        System.out.println("mail to " + to + ": " + subject + " | " + body);
    }
}

class PaymentProcessor {
    void charge(String customerId, double amount) {
        System.out.println("payment: charged " + customerId + " " + String.format("%.2f", amount));
    }

    void refund(String customerId, double amount) {
        System.out.println("payment: refunded " + customerId + " " + String.format("%.2f", amount));
    }
}

class InventoryService {
    void reduce(List<String> items) {
        System.out.println("inventory: reduced " + String.join(", ", items));
    }

    void restore(List<String> items) {
        System.out.println("inventory: restored " + String.join(", ", items));
    }
}
```

**python**

```python
class OrderRepository:
    def __init__(self, db):
        self.db = db

    def save(self, order):
        self.db.save("orders", order)

    def find(self, order_id):
        return self.db.find("orders", order_id)


class NotificationService:
    def __init__(self, mailer):
        self.mailer = mailer

    def order_confirmed(self, order):
        self.mailer.send(order.customer_email, "Order confirmed", order.summary())

    def order_cancelled(self, order):
        self.mailer.send(order.customer_email, "Order cancelled", "Your order was cancelled.")


class OrderService:
    def __init__(self, repository, notifications, payment_processor, inventory_service):
        self.repository = repository
        self.notifications = notifications
        self.payment_processor = payment_processor
        self.inventory_service = inventory_service

    def place_order(self, order):
        self.repository.save(order)
        self.inventory_service.reduce(order.items)
        self.payment_processor.charge(order.customer_id, order.total)
        self.notifications.order_confirmed(order)

    def cancel_order(self, order_id):
        order = self.repository.find(order_id)
        self.inventory_service.restore(order.items)
        self.payment_processor.refund(order.customer_id, order.total)
        self.notifications.order_cancelled(order)


class Order:
    def __init__(self, id, customer_id, customer_email, items, total):
        self.id = id
        self.customer_id = customer_id
        self.customer_email = customer_email
        self.items = items
        self.total = total

    def summary(self):
        return f"order {self.id} with {len(self.items)} items, total {self.total:.2f}"


class Database:
    def __init__(self):
        self.rows = {}

    def save(self, table, order):
        self.rows[table + "/" + order.id] = order
        print(f"db: saved {order.id} in {table}")

    def find(self, table, id):
        print(f"db: loaded {id} from {table}")
        return self.rows.get(table + "/" + id)


class Mailer:
    def send(self, to, subject, body):
        print(f"mail to {to}: {subject} | {body}")


class PaymentProcessor:
    def charge(self, customer_id, amount):
        print(f"payment: charged {customer_id} {amount:.2f}")

    def refund(self, customer_id, amount):
        print(f"payment: refunded {customer_id} {amount:.2f}")


class InventoryService:
    def reduce(self, items):
        print("inventory: reduced " + ", ".join(items))

    def restore(self, items):
        print("inventory: restored " + ", ".join(items))


def main():
    service = OrderService(OrderRepository(Database()), NotificationService(Mailer()),
                           PaymentProcessor(), InventoryService())
    order = Order("A1", "C7", "asha@example.com", ["pen", "notebook"], 250.0)
    service.place_order(order)
    service.cancel_order("A1")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <cstdio>
using namespace std;

string money(double amount) {
    char buf[32];
    snprintf(buf, sizeof(buf), "%.2f", amount);
    return buf;
}

string joinItems(const vector<string>& items) {
    string out;
    for (size_t i = 0; i < items.size(); i++) {
        if (i > 0) out += ", ";
        out += items[i];
    }
    return out;
}

class Order {
public:
    Order(string id, string customerId, string customerEmail, vector<string> items, double total)
        : id(id), customerId(customerId), customerEmail(customerEmail), items(items), total(total) {}

    string getId() { return id; }
    string getCustomerId() { return customerId; }
    string getCustomerEmail() { return customerEmail; }
    vector<string> getItems() { return items; }
    double getTotal() { return total; }

    string summary() {
        return "order " + id + " with " + to_string(items.size()) + " items, total " + money(total);
    }

private:
    string id;
    string customerId;
    string customerEmail;
    vector<string> items;
    double total;
};

class Database {
public:
    void save(string table, Order* order) {
        rows[table + "/" + order->getId()] = order;
        cout << "db: saved " << order->getId() << " in " << table << endl;
    }

    Order* find(string table, string id) {
        cout << "db: loaded " << id << " from " << table << endl;
        return rows[table + "/" + id];
    }

private:
    map<string, Order*> rows;
};

class Mailer {
public:
    void send(string to, string subject, string body) {
        cout << "mail to " << to << ": " << subject << " | " << body << endl;
    }
};

class PaymentProcessor {
public:
    void charge(string customerId, double amount) {
        cout << "payment: charged " << customerId << " " << money(amount) << endl;
    }

    void refund(string customerId, double amount) {
        cout << "payment: refunded " << customerId << " " << money(amount) << endl;
    }
};

class InventoryService {
public:
    void reduce(vector<string> items) {
        cout << "inventory: reduced " << joinItems(items) << endl;
    }

    void restore(vector<string> items) {
        cout << "inventory: restored " << joinItems(items) << endl;
    }
};

class OrderRepository {
public:
    OrderRepository(Database* db) : db(db) {}
    void save(Order* order) { db->save("orders", order); }
    Order* find(string orderId) { return db->find("orders", orderId); }
private:
    Database* db;
};

class NotificationService {
public:
    NotificationService(Mailer* mailer) : mailer(mailer) {}
    void orderConfirmed(Order* order) { mailer->send(order->getCustomerEmail(), "Order confirmed", order->summary()); }
    void orderCancelled(Order* order) { mailer->send(order->getCustomerEmail(), "Order cancelled", "Your order was cancelled."); }
private:
    Mailer* mailer;
};

class OrderService {
public:
    OrderService(OrderRepository* repository, NotificationService* notifications,
                 PaymentProcessor* paymentProcessor, InventoryService* inventoryService)
        : repository(repository), notifications(notifications),
          paymentProcessor(paymentProcessor), inventoryService(inventoryService) {}

    void placeOrder(Order* order) {
        repository->save(order);
        inventoryService->reduce(order->getItems());
        paymentProcessor->charge(order->getCustomerId(), order->getTotal());
        notifications->orderConfirmed(order);
    }

    void cancelOrder(string orderId) {
        Order* order = repository->find(orderId);
        inventoryService->restore(order->getItems());
        paymentProcessor->refund(order->getCustomerId(), order->getTotal());
        notifications->orderCancelled(order);
    }

private:
    OrderRepository* repository;
    NotificationService* notifications;
    PaymentProcessor* paymentProcessor;
    InventoryService* inventoryService;
};

int main() {
    Database db;
    Mailer mailer;
    OrderRepository repository(&db);
    NotificationService notifications(&mailer);
    PaymentProcessor paymentProcessor;
    InventoryService inventoryService;
    OrderService service(&repository, &notifications, &paymentProcessor, &inventoryService);
    Order order("A1", "C7", "asha@example.com", {"pen", "notebook"}, 250.0);
    service.placeOrder(&order);
    service.cancelOrder("A1");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService(new OrderRepository(new Database()), new NotificationService(new Mailer()),
            new PaymentProcessor(), new InventoryService());
        Order order = new Order("A1", "C7", "asha@example.com", new List<string> { "pen", "notebook" }, 250.0);
        service.PlaceOrder(order);
        service.CancelOrder("A1");
    }
}

class OrderRepository
{
    private readonly Database db;
    public OrderRepository(Database db) { this.db = db; }
    public void Save(Order order) { db.Save("orders", order); }
    public Order Find(string orderId) { return db.Find("orders", orderId); }
}

class NotificationService
{
    private readonly Mailer mailer;
    public NotificationService(Mailer mailer) { this.mailer = mailer; }
    public void OrderConfirmed(Order order) { mailer.Send(order.CustomerEmail, "Order confirmed", order.Summary()); }
    public void OrderCancelled(Order order) { mailer.Send(order.CustomerEmail, "Order cancelled", "Your order was cancelled."); }
}

class OrderService
{
    private readonly OrderRepository repository;
    private readonly NotificationService notifications;
    private readonly PaymentProcessor paymentProcessor;
    private readonly InventoryService inventoryService;

    public OrderService(OrderRepository repository, NotificationService notifications,
                        PaymentProcessor paymentProcessor, InventoryService inventoryService)
    {
        this.repository = repository;
        this.notifications = notifications;
        this.paymentProcessor = paymentProcessor;
        this.inventoryService = inventoryService;
    }

    public void PlaceOrder(Order order)
    {
        repository.Save(order);
        inventoryService.Reduce(order.Items);
        paymentProcessor.Charge(order.CustomerId, order.Total);
        notifications.OrderConfirmed(order);
    }

    public void CancelOrder(string orderId)
    {
        Order order = repository.Find(orderId);
        inventoryService.Restore(order.Items);
        paymentProcessor.Refund(order.CustomerId, order.Total);
        notifications.OrderCancelled(order);
    }
}

class Order
{
    public string Id { get; private set; }
    public string CustomerId { get; private set; }
    public string CustomerEmail { get; private set; }
    public List<string> Items { get; private set; }
    public double Total { get; private set; }

    public Order(string id, string customerId, string customerEmail, List<string> items, double total)
    {
        Id = id;
        CustomerId = customerId;
        CustomerEmail = customerEmail;
        Items = items;
        Total = total;
    }

    public string Summary()
    {
        return "order " + Id + " with " + Items.Count + " items, total " + Total.ToString("F2", CultureInfo.InvariantCulture);
    }
}

class Database
{
    private readonly Dictionary<string, Order> rows = new Dictionary<string, Order>();

    public void Save(string table, Order order)
    {
        rows[table + "/" + order.Id] = order;
        Console.WriteLine("db: saved " + order.Id + " in " + table);
    }

    public Order Find(string table, string id)
    {
        Console.WriteLine("db: loaded " + id + " from " + table);
        return rows[table + "/" + id];
    }
}

class Mailer
{
    public void Send(string to, string subject, string body)
    {
        Console.WriteLine("mail to " + to + ": " + subject + " | " + body);
    }
}

class PaymentProcessor
{
    public void Charge(string customerId, double amount)
    {
        Console.WriteLine("payment: charged " + customerId + " " + amount.ToString("F2", CultureInfo.InvariantCulture));
    }

    public void Refund(string customerId, double amount)
    {
        Console.WriteLine("payment: refunded " + customerId + " " + amount.ToString("F2", CultureInfo.InvariantCulture));
    }
}

class InventoryService
{
    public void Reduce(List<string> items)
    {
        Console.WriteLine("inventory: reduced " + string.Join(", ", items));
    }

    public void Restore(List<string> items)
    {
        Console.WriteLine("inventory: restored " + string.Join(", ", items));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Order struct {
	ID            string
	CustomerID    string
	CustomerEmail string
	Items         []string
	Total         float64
}

func (o *Order) Summary() string {
	return fmt.Sprintf("order %s with %d items, total %.2f", o.ID, len(o.Items), o.Total)
}

type Database struct {
	rows map[string]*Order
}

func NewDatabase() *Database {
	return &Database{rows: map[string]*Order{}}
}

func (d *Database) Save(table string, order *Order) {
	d.rows[table+"/"+order.ID] = order
	fmt.Printf("db: saved %s in %s\n", order.ID, table)
}

func (d *Database) Find(table string, id string) *Order {
	fmt.Printf("db: loaded %s from %s\n", id, table)
	return d.rows[table+"/"+id]
}

type Mailer struct{}

func (m *Mailer) Send(to, subject, body string) {
	fmt.Printf("mail to %s: %s | %s\n", to, subject, body)
}

type PaymentProcessor struct{}

func (p *PaymentProcessor) Charge(customerID string, amount float64) {
	fmt.Printf("payment: charged %s %.2f\n", customerID, amount)
}

func (p *PaymentProcessor) Refund(customerID string, amount float64) {
	fmt.Printf("payment: refunded %s %.2f\n", customerID, amount)
}

type InventoryService struct{}

func (i *InventoryService) Reduce(items []string) {
	fmt.Println("inventory: reduced " + strings.Join(items, ", "))
}

func (i *InventoryService) Restore(items []string) {
	fmt.Println("inventory: restored " + strings.Join(items, ", "))
}

type OrderRepository struct {
	db *Database
}

func (r *OrderRepository) Save(order *Order) {
	r.db.Save("orders", order)
}

func (r *OrderRepository) Find(orderID string) *Order {
	return r.db.Find("orders", orderID)
}

type NotificationService struct {
	mailer *Mailer
}

func (n *NotificationService) OrderConfirmed(order *Order) {
	n.mailer.Send(order.CustomerEmail, "Order confirmed", order.Summary())
}

func (n *NotificationService) OrderCancelled(order *Order) {
	n.mailer.Send(order.CustomerEmail, "Order cancelled", "Your order was cancelled.")
}

type OrderService struct {
	repository       *OrderRepository
	notifications    *NotificationService
	paymentProcessor *PaymentProcessor
	inventoryService *InventoryService
}

func NewOrderService(repository *OrderRepository, notifications *NotificationService,
	paymentProcessor *PaymentProcessor, inventoryService *InventoryService) *OrderService {
	return &OrderService{repository: repository, notifications: notifications,
		paymentProcessor: paymentProcessor, inventoryService: inventoryService}
}

func (s *OrderService) PlaceOrder(order *Order) {
	s.repository.Save(order)
	s.inventoryService.Reduce(order.Items)
	s.paymentProcessor.Charge(order.CustomerID, order.Total)
	s.notifications.OrderConfirmed(order)
}

func (s *OrderService) CancelOrder(orderID string) {
	order := s.repository.Find(orderID)
	s.inventoryService.Restore(order.Items)
	s.paymentProcessor.Refund(order.CustomerID, order.Total)
	s.notifications.OrderCancelled(order)
}

func main() {
	service := NewOrderService(&OrderRepository{db: NewDatabase()}, &NotificationService{mailer: &Mailer{}},
		&PaymentProcessor{}, &InventoryService{})
	order := &Order{ID: "A1", CustomerID: "C7", CustomerEmail: "asha@example.com", Items: []string{"pen", "notebook"}, Total: 250.0}
	service.PlaceOrder(order)
	service.CancelOrder("A1")
}
```

Each class now has one reason to change. The payment logic can be tested and modified without touching notification code, and a new team member can understand OrderRepository in isolation instead of reading the whole system at once.

![A single God Object connected to six unrelated responsibilities, compared with a coordinator delegating to several focused classes](../images/anti-patterns/1783494266236-505555894.png)

> 🧪 **A quick smell test**
> 
> If you cannot describe a class in one short sentence without using the word "and", it is probably drifting toward a God Object.

---

## 3. Spaghetti Code

Spaghetti Code describes control flow that has no clear structure. Conditions nest inside loops inside conditions, functions jump into each other unpredictably, and state changes happen in places far from where they are read.

#### What It Looks Like

The classic shape is a long function with deeply nested if statements, shared mutable flags, and logic for several unrelated concerns interleaved line by line.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Cart bigCart = new Cart(Arrays.asList(
                new Item("laptop", "electronics", 900, true),
                new Item("mouse", "electronics", 150, true),
                new Item("cable", "accessories", 20, false)));
        Cart bookCart = new Cart(Arrays.asList(new Item("book", "books", 40, true)));
        System.out.println("gold member pays " + String.format("%.2f", processCheckout(bigCart, new User(true, "gold"), new Flags(false))));
        System.out.println("guest pays " + String.format("%.2f", processCheckout(bigCart, new User(false, "none"), new Flags(false))));
        System.out.println("coupon user pays " + String.format("%.2f", processCheckout(bookCart, new User(true, "basic"), new Flags(true))));
    }

    static double processCheckout(Cart cart, User user, Flags flags) {
        double total = 0;
        double discount = 0;
        if (user.isLoggedIn()) {
            if (user.getMembership().equals("gold")) {
                discount = 0.2;
            } else {
                if (user.getMembership().equals("silver")) {
                    discount = 0.1;
                } else {
                    if (flags.hasCoupon()) {
                        discount = 0.05;
                    }
                }
            }
            for (Item item : cart.getItems()) {
                if (item.isInStock()) {
                    total += item.getPrice();
                    if (item.getCategory().equals("electronics")) {
                        if (total > 1000) {
                            discount += 0.02;
                        }
                    }
                } else {
                    System.out.println("skipping out of stock item");
                }
            }
            total = total - total * discount;
        } else {
            for (Item item : cart.getItems()) {
                total += item.getPrice();
            }
        }
        return total;
    }
}

class Item {
    private final String name;
    private final String category;
    private final double price;
    private final boolean inStock;

    Item(String name, String category, double price, boolean inStock) {
        this.name = name;
        this.category = category;
        this.price = price;
        this.inStock = inStock;
    }

    String getName() { return name; }
    String getCategory() { return category; }
    double getPrice() { return price; }
    boolean isInStock() { return inStock; }
}

class Cart {
    private final List<Item> items;
    Cart(List<Item> items) { this.items = items; }
    List<Item> getItems() { return items; }
}

class User {
    private final boolean loggedIn;
    private final String membership;
    User(boolean loggedIn, String membership) { this.loggedIn = loggedIn; this.membership = membership; }
    boolean isLoggedIn() { return loggedIn; }
    String getMembership() { return membership; }
}

class Flags {
    private final boolean coupon;
    Flags(boolean coupon) { this.coupon = coupon; }
    boolean hasCoupon() { return coupon; }
}
```

**python**

```python
class Item:
    def __init__(self, name, category, price, in_stock):
        self.name = name
        self.category = category
        self.price = price
        self.in_stock = in_stock


class Cart:
    def __init__(self, items):
        self.items = items


class User:
    def __init__(self, is_logged_in, membership):
        self.is_logged_in = is_logged_in
        self.membership = membership


class Flags:
    def __init__(self, has_coupon):
        self.has_coupon = has_coupon


def process_checkout(cart, user, flags):
    total = 0
    discount = 0
    if user.is_logged_in:
        if user.membership == "gold":
            discount = 0.2
        else:
            if user.membership == "silver":
                discount = 0.1
            else:
                if flags.has_coupon:
                    discount = 0.05
        for item in cart.items:
            if item.in_stock:
                total += item.price
                if item.category == "electronics":
                    if total > 1000:
                        discount += 0.02
            else:
                print("skipping out of stock item")
        total = total - total * discount
    else:
        total = sum(i.price for i in cart.items)
    return total


def main():
    big_cart = Cart([
        Item("laptop", "electronics", 900, True),
        Item("mouse", "electronics", 150, True),
        Item("cable", "accessories", 20, False),
    ])
    book_cart = Cart([Item("book", "books", 40, True)])
    print(f"gold member pays {process_checkout(big_cart, User(True, 'gold'), Flags(False)):.2f}")
    print(f"guest pays {process_checkout(big_cart, User(False, 'none'), Flags(False)):.2f}")
    print(f"coupon user pays {process_checkout(book_cart, User(True, 'basic'), Flags(True)):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <cstdio>
#include <string>
#include <vector>
using namespace std;

class Item {
public:
    Item(string name, string category, double price, bool inStock)
        : name(name), category(category), price(price), inStock(inStock) {}
    string getName() { return name; }
    string getCategory() { return category; }
    double getPrice() { return price; }
    bool isInStock() { return inStock; }
private:
    string name;
    string category;
    double price;
    bool inStock;
};

class Cart {
public:
    Cart(vector<Item*> items) : items(items) {}
    vector<Item*> getItems() { return items; }
private:
    vector<Item*> items;
};

class User {
public:
    User(bool loggedIn, string membership) : loggedIn(loggedIn), membership(membership) {}
    bool isLoggedIn() { return loggedIn; }
    string getMembership() { return membership; }
private:
    bool loggedIn;
    string membership;
};

class Flags {
public:
    Flags(bool coupon) : coupon(coupon) {}
    bool hasCoupon() { return coupon; }
private:
    bool coupon;
};

double processCheckout(Cart* cart, User* user, Flags* flags) {
    double total = 0;
    double discount = 0;
    if (user->isLoggedIn()) {
        if (user->getMembership() == "gold") {
            discount = 0.2;
        } else {
            if (user->getMembership() == "silver") {
                discount = 0.1;
            } else {
                if (flags->hasCoupon()) {
                    discount = 0.05;
                }
            }
        }
        for (Item* item : cart->getItems()) {
            if (item->isInStock()) {
                total += item->getPrice();
                if (item->getCategory() == "electronics") {
                    if (total > 1000) {
                        discount += 0.02;
                    }
                }
            } else {
                cout << "skipping out of stock item" << endl;
            }
        }
        total = total - total * discount;
    } else {
        for (Item* item : cart->getItems()) {
            total += item->getPrice();
        }
    }
    return total;
}

int main() {
    Item laptop("laptop", "electronics", 900, true);
    Item mouse("mouse", "electronics", 150, true);
    Item cable("cable", "accessories", 20, false);
    Item book("book", "books", 40, true);
    Cart bigCart({&laptop, &mouse, &cable});
    Cart bookCart({&book});
    User gold(true, "gold");
    User guest(false, "none");
    User basic(true, "basic");
    Flags noCoupon(false);
    Flags coupon(true);
    printf("gold member pays %.2f\n", processCheckout(&bigCart, &gold, &noCoupon));
    printf("guest pays %.2f\n", processCheckout(&bigCart, &guest, &noCoupon));
    printf("coupon user pays %.2f\n", processCheckout(&bookCart, &basic, &coupon));
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        Cart bigCart = new Cart(new List<Item>
        {
            new Item("laptop", "electronics", 900, true),
            new Item("mouse", "electronics", 150, true),
            new Item("cable", "accessories", 20, false)
        });
        Cart bookCart = new Cart(new List<Item> { new Item("book", "books", 40, true) });
        Console.WriteLine("gold member pays " + Money(ProcessCheckout(bigCart, new User(true, "gold"), new Flags(false))));
        Console.WriteLine("guest pays " + Money(ProcessCheckout(bigCart, new User(false, "none"), new Flags(false))));
        Console.WriteLine("coupon user pays " + Money(ProcessCheckout(bookCart, new User(true, "basic"), new Flags(true))));
    }

    static string Money(double amount)
    {
        return amount.ToString("F2", CultureInfo.InvariantCulture);
    }

    static double ProcessCheckout(Cart cart, User user, Flags flags)
    {
        double total = 0;
        double discount = 0;
        if (user.IsLoggedIn)
        {
            if (user.Membership == "gold")
            {
                discount = 0.2;
            }
            else
            {
                if (user.Membership == "silver")
                {
                    discount = 0.1;
                }
                else
                {
                    if (flags.HasCoupon)
                    {
                        discount = 0.05;
                    }
                }
            }
            foreach (Item item in cart.Items)
            {
                if (item.IsInStock)
                {
                    total += item.Price;
                    if (item.Category == "electronics")
                    {
                        if (total > 1000)
                        {
                            discount += 0.02;
                        }
                    }
                }
                else
                {
                    Console.WriteLine("skipping out of stock item");
                }
            }
            total = total - total * discount;
        }
        else
        {
            foreach (Item item in cart.Items)
            {
                total += item.Price;
            }
        }
        return total;
    }
}

class Item
{
    public string Name { get; private set; }
    public string Category { get; private set; }
    public double Price { get; private set; }
    public bool IsInStock { get; private set; }

    public Item(string name, string category, double price, bool isInStock)
    {
        Name = name;
        Category = category;
        Price = price;
        IsInStock = isInStock;
    }
}

class Cart
{
    public List<Item> Items { get; private set; }
    public Cart(List<Item> items) { Items = items; }
}

class User
{
    public bool IsLoggedIn { get; private set; }
    public string Membership { get; private set; }
    public User(bool isLoggedIn, string membership) { IsLoggedIn = isLoggedIn; Membership = membership; }
}

class Flags
{
    public bool HasCoupon { get; private set; }
    public Flags(bool hasCoupon) { HasCoupon = hasCoupon; }
}
```

**go**

```go
package main

import "fmt"

type Item struct {
	Name     string
	Category string
	Price    float64
	InStock  bool
}

type Cart struct {
	Items []*Item
}

type User struct {
	LoggedIn   bool
	Membership string
}

type Flags struct {
	HasCoupon bool
}

func processCheckout(cart *Cart, user *User, flags *Flags) float64 {
	total := 0.0
	discount := 0.0
	if user.LoggedIn {
		if user.Membership == "gold" {
			discount = 0.2
		} else {
			if user.Membership == "silver" {
				discount = 0.1
			} else {
				if flags.HasCoupon {
					discount = 0.05
				}
			}
		}
		for _, item := range cart.Items {
			if item.InStock {
				total += item.Price
				if item.Category == "electronics" {
					if total > 1000 {
						discount += 0.02
					}
				}
			} else {
				fmt.Println("skipping out of stock item")
			}
		}
		total = total - total*discount
	} else {
		for _, item := range cart.Items {
			total += item.Price
		}
	}
	return total
}

func main() {
	bigCart := &Cart{Items: []*Item{
		{Name: "laptop", Category: "electronics", Price: 900, InStock: true},
		{Name: "mouse", Category: "electronics", Price: 150, InStock: true},
		{Name: "cable", Category: "accessories", Price: 20, InStock: false},
	}}
	bookCart := &Cart{Items: []*Item{{Name: "book", Category: "books", Price: 40, InStock: true}}}
	fmt.Printf("gold member pays %.2f\n", processCheckout(bigCart, &User{LoggedIn: true, Membership: "gold"}, &Flags{HasCoupon: false}))
	fmt.Printf("guest pays %.2f\n", processCheckout(bigCart, &User{LoggedIn: false, Membership: "none"}, &Flags{HasCoupon: false}))
	fmt.Printf("coupon user pays %.2f\n", processCheckout(bookCart, &User{LoggedIn: true, Membership: "basic"}, &Flags{HasCoupon: true}))
}
```

#### Why It Happens

Spaghetti Code usually grows one small addition at a time. Each new rule gets bolted onto the existing function because that is where the related logic already lives, and nobody wants to be the one who stops to restructure it.

Under deadline pressure, adding one more if statement always looks cheaper than pulling the function apart. Repeated many times, that cheap choice compounds into something nobody wants to touch.

#### How to Refactor Away From It

The remedy is to separate concerns into small, named functions, each doing one job, and to replace nested conditionals with early returns or lookup tables.

**java**

```java
import java.util.*;

public class Main {
    static final Map<String, Double> MEMBERSHIP_DISCOUNTS = Map.of("gold", 0.2, "silver", 0.1);

    public static void main(String[] args) {
        Cart bigCart = new Cart(Arrays.asList(
                new Item("laptop", "electronics", 900, true),
                new Item("mouse", "electronics", 150, true),
                new Item("cable", "accessories", 20, false)));
        Cart bookCart = new Cart(Arrays.asList(new Item("book", "books", 40, true)));
        System.out.println("gold member pays " + String.format("%.2f", processCheckout(bigCart, new User(true, "gold"), new Flags(false))));
        System.out.println("guest pays " + String.format("%.2f", processCheckout(bigCart, new User(false, "none"), new Flags(false))));
        System.out.println("coupon user pays " + String.format("%.2f", processCheckout(bookCart, new User(true, "basic"), new Flags(true))));
    }

    static double membershipDiscount(User user, boolean hasCoupon) {
        if (MEMBERSHIP_DISCOUNTS.containsKey(user.getMembership())) {
            return MEMBERSHIP_DISCOUNTS.get(user.getMembership());
        }
        return hasCoupon ? 0.05 : 0;
    }

    static double inStockTotal(List<Item> items) {
        return items.stream().filter(Item::isInStock).mapToDouble(Item::getPrice).sum();
    }

    static double electronicsBonusDiscount(List<Item> items, double runningTotal) {
        boolean hasBigElectronicsOrder = items.stream().anyMatch(i -> i.getCategory().equals("electronics")) && runningTotal > 1000;
        return hasBigElectronicsOrder ? 0.02 : 0;
    }

    static double processCheckout(Cart cart, User user, Flags flags) {
        if (!user.isLoggedIn()) {
            return inStockTotal(cart.getItems());
        }
        double subtotal = inStockTotal(cart.getItems());
        double discount = membershipDiscount(user, flags.hasCoupon()) + electronicsBonusDiscount(cart.getItems(), subtotal);
        return subtotal - subtotal * discount;
    }
}

class Item {
    private final String name;
    private final String category;
    private final double price;
    private final boolean inStock;

    Item(String name, String category, double price, boolean inStock) {
        this.name = name;
        this.category = category;
        this.price = price;
        this.inStock = inStock;
    }

    String getName() { return name; }
    String getCategory() { return category; }
    double getPrice() { return price; }
    boolean isInStock() { return inStock; }
}

class Cart {
    private final List<Item> items;
    Cart(List<Item> items) { this.items = items; }
    List<Item> getItems() { return items; }
}

class User {
    private final boolean loggedIn;
    private final String membership;
    User(boolean loggedIn, String membership) { this.loggedIn = loggedIn; this.membership = membership; }
    boolean isLoggedIn() { return loggedIn; }
    String getMembership() { return membership; }
}

class Flags {
    private final boolean coupon;
    Flags(boolean coupon) { this.coupon = coupon; }
    boolean hasCoupon() { return coupon; }
}
```

**python**

```python
class Item:
    def __init__(self, name, category, price, in_stock):
        self.name = name
        self.category = category
        self.price = price
        self.in_stock = in_stock


class Cart:
    def __init__(self, items):
        self.items = items


class User:
    def __init__(self, is_logged_in, membership):
        self.is_logged_in = is_logged_in
        self.membership = membership


class Flags:
    def __init__(self, has_coupon):
        self.has_coupon = has_coupon


MEMBERSHIP_DISCOUNTS = {"gold": 0.2, "silver": 0.1}


def membership_discount(user, has_coupon):
    if user.membership in MEMBERSHIP_DISCOUNTS:
        return MEMBERSHIP_DISCOUNTS[user.membership]
    return 0.05 if has_coupon else 0


def in_stock_total(items):
    return sum(item.price for item in items if item.in_stock)


def electronics_bonus_discount(items, running_total):
    has_big_electronics_order = any(i.category == "electronics" for i in items) and running_total > 1000
    return 0.02 if has_big_electronics_order else 0


def process_checkout(cart, user, flags):
    if not user.is_logged_in:
        return in_stock_total(cart.items)
    subtotal = in_stock_total(cart.items)
    discount = membership_discount(user, flags.has_coupon) + electronics_bonus_discount(cart.items, subtotal)
    return subtotal - subtotal * discount


def main():
    big_cart = Cart([
        Item("laptop", "electronics", 900, True),
        Item("mouse", "electronics", 150, True),
        Item("cable", "accessories", 20, False),
    ])
    book_cart = Cart([Item("book", "books", 40, True)])
    print(f"gold member pays {process_checkout(big_cart, User(True, 'gold'), Flags(False)):.2f}")
    print(f"guest pays {process_checkout(big_cart, User(False, 'none'), Flags(False)):.2f}")
    print(f"coupon user pays {process_checkout(book_cart, User(True, 'basic'), Flags(True)):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <cstdio>
#include <string>
#include <map>
#include <vector>
using namespace std;

class Item {
public:
    Item(string name, string category, double price, bool inStock)
        : name(name), category(category), price(price), inStock(inStock) {}
    string getName() { return name; }
    string getCategory() { return category; }
    double getPrice() { return price; }
    bool isInStock() { return inStock; }
private:
    string name;
    string category;
    double price;
    bool inStock;
};

class Cart {
public:
    Cart(vector<Item*> items) : items(items) {}
    vector<Item*> getItems() { return items; }
private:
    vector<Item*> items;
};

class User {
public:
    User(bool loggedIn, string membership) : loggedIn(loggedIn), membership(membership) {}
    bool isLoggedIn() { return loggedIn; }
    string getMembership() { return membership; }
private:
    bool loggedIn;
    string membership;
};

class Flags {
public:
    Flags(bool coupon) : coupon(coupon) {}
    bool hasCoupon() { return coupon; }
private:
    bool coupon;
};

static const map<string, double> MEMBERSHIP_DISCOUNTS = { {"gold", 0.2}, {"silver", 0.1} };

double membershipDiscount(User* user, bool hasCoupon) {
    auto it = MEMBERSHIP_DISCOUNTS.find(user->getMembership());
    if (it != MEMBERSHIP_DISCOUNTS.end()) {
        return it->second;
    }
    return hasCoupon ? 0.05 : 0;
}

double inStockTotal(vector<Item*> items) {
    double total = 0;
    for (Item* item : items) {
        if (item->isInStock()) total += item->getPrice();
    }
    return total;
}

double electronicsBonusDiscount(vector<Item*> items, double runningTotal) {
    bool hasElectronics = false;
    for (Item* item : items) {
        if (item->getCategory() == "electronics") { hasElectronics = true; break; }
    }
    bool hasBigElectronicsOrder = hasElectronics && runningTotal > 1000;
    return hasBigElectronicsOrder ? 0.02 : 0;
}

double processCheckout(Cart* cart, User* user, Flags* flags) {
    if (!user->isLoggedIn()) {
        return inStockTotal(cart->getItems());
    }
    double subtotal = inStockTotal(cart->getItems());
    double discount = membershipDiscount(user, flags->hasCoupon()) + electronicsBonusDiscount(cart->getItems(), subtotal);
    return subtotal - subtotal * discount;
}

int main() {
    Item laptop("laptop", "electronics", 900, true);
    Item mouse("mouse", "electronics", 150, true);
    Item cable("cable", "accessories", 20, false);
    Item book("book", "books", 40, true);
    Cart bigCart({&laptop, &mouse, &cable});
    Cart bookCart({&book});
    User gold(true, "gold");
    User guest(false, "none");
    User basic(true, "basic");
    Flags noCoupon(false);
    Flags coupon(true);
    printf("gold member pays %.2f\n", processCheckout(&bigCart, &gold, &noCoupon));
    printf("guest pays %.2f\n", processCheckout(&bigCart, &guest, &noCoupon));
    printf("coupon user pays %.2f\n", processCheckout(&bookCart, &basic, &coupon));
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

class Program
{
    static readonly Dictionary<string, double> MembershipDiscounts = new Dictionary<string, double>
    {
        { "gold", 0.2 },
        { "silver", 0.1 }
    };

    static void Main(string[] args)
    {
        Cart bigCart = new Cart(new List<Item>
        {
            new Item("laptop", "electronics", 900, true),
            new Item("mouse", "electronics", 150, true),
            new Item("cable", "accessories", 20, false)
        });
        Cart bookCart = new Cart(new List<Item> { new Item("book", "books", 40, true) });
        Console.WriteLine("gold member pays " + Money(ProcessCheckout(bigCart, new User(true, "gold"), new Flags(false))));
        Console.WriteLine("guest pays " + Money(ProcessCheckout(bigCart, new User(false, "none"), new Flags(false))));
        Console.WriteLine("coupon user pays " + Money(ProcessCheckout(bookCart, new User(true, "basic"), new Flags(true))));
    }

    static string Money(double amount)
    {
        return amount.ToString("F2", CultureInfo.InvariantCulture);
    }

    static double MembershipDiscount(User user, bool hasCoupon)
    {
        if (MembershipDiscounts.ContainsKey(user.Membership))
        {
            return MembershipDiscounts[user.Membership];
        }
        return hasCoupon ? 0.05 : 0;
    }

    static double InStockTotal(List<Item> items)
    {
        return items.Where(i => i.IsInStock).Sum(i => i.Price);
    }

    static double ElectronicsBonusDiscount(List<Item> items, double runningTotal)
    {
        bool hasBigElectronicsOrder = items.Any(i => i.Category == "electronics") && runningTotal > 1000;
        return hasBigElectronicsOrder ? 0.02 : 0;
    }

    static double ProcessCheckout(Cart cart, User user, Flags flags)
    {
        if (!user.IsLoggedIn)
        {
            return InStockTotal(cart.Items);
        }
        double subtotal = InStockTotal(cart.Items);
        double discount = MembershipDiscount(user, flags.HasCoupon) + ElectronicsBonusDiscount(cart.Items, subtotal);
        return subtotal - subtotal * discount;
    }
}

class Item
{
    public string Name { get; private set; }
    public string Category { get; private set; }
    public double Price { get; private set; }
    public bool IsInStock { get; private set; }

    public Item(string name, string category, double price, bool isInStock)
    {
        Name = name;
        Category = category;
        Price = price;
        IsInStock = isInStock;
    }
}

class Cart
{
    public List<Item> Items { get; private set; }
    public Cart(List<Item> items) { Items = items; }
}

class User
{
    public bool IsLoggedIn { get; private set; }
    public string Membership { get; private set; }
    public User(bool isLoggedIn, string membership) { IsLoggedIn = isLoggedIn; Membership = membership; }
}

class Flags
{
    public bool HasCoupon { get; private set; }
    public Flags(bool hasCoupon) { HasCoupon = hasCoupon; }
}
```

**go**

```go
package main

import "fmt"

type Item struct {
	Name     string
	Category string
	Price    float64
	InStock  bool
}

type Cart struct {
	Items []*Item
}

type User struct {
	LoggedIn   bool
	Membership string
}

type Flags struct {
	HasCoupon bool
}

var membershipDiscounts = map[string]float64{"gold": 0.2, "silver": 0.1}

func membershipDiscount(user *User, hasCoupon bool) float64 {
	if rate, ok := membershipDiscounts[user.Membership]; ok {
		return rate
	}
	if hasCoupon {
		return 0.05
	}
	return 0
}

func inStockTotal(items []*Item) float64 {
	total := 0.0
	for _, item := range items {
		if item.InStock {
			total += item.Price
		}
	}
	return total
}

func electronicsBonusDiscount(items []*Item, runningTotal float64) float64 {
	hasElectronics := false
	for _, item := range items {
		if item.Category == "electronics" {
			hasElectronics = true
			break
		}
	}
	hasBigElectronicsOrder := hasElectronics && runningTotal > 1000
	if hasBigElectronicsOrder {
		return 0.02
	}
	return 0
}

func processCheckout(cart *Cart, user *User, flags *Flags) float64 {
	if !user.LoggedIn {
		return inStockTotal(cart.Items)
	}
	subtotal := inStockTotal(cart.Items)
	discount := membershipDiscount(user, flags.HasCoupon) + electronicsBonusDiscount(cart.Items, subtotal)
	return subtotal - subtotal*discount
}

func main() {
	bigCart := &Cart{Items: []*Item{
		{Name: "laptop", Category: "electronics", Price: 900, InStock: true},
		{Name: "mouse", Category: "electronics", Price: 150, InStock: true},
		{Name: "cable", Category: "accessories", Price: 20, InStock: false},
	}}
	bookCart := &Cart{Items: []*Item{{Name: "book", Category: "books", Price: 40, InStock: true}}}
	fmt.Printf("gold member pays %.2f\n", processCheckout(bigCart, &User{LoggedIn: true, Membership: "gold"}, &Flags{HasCoupon: false}))
	fmt.Printf("guest pays %.2f\n", processCheckout(bigCart, &User{LoggedIn: false, Membership: "none"}, &Flags{HasCoupon: false}))
	fmt.Printf("coupon user pays %.2f\n", processCheckout(bookCart, &User{LoggedIn: true, Membership: "basic"}, &Flags{HasCoupon: true}))
}
```

Each function now answers one question and can be tested on its own. The top level processCheckout reads almost like a sentence describing the business rule, instead of a maze you have to step through mentally.

![Comparison of tangled nested conditional flow against a clean sequence of small named functions for checkout logic](../images/anti-patterns/1783499336728-130888744.png)

> **A useful heuristic**
> 
> If you cannot point to where a piece of logic lives without scrolling through a large function, that is a sign the function is doing the job of several smaller ones.

---

## 4. Golden Hammer

The Golden Hammer anti-pattern is naming a favorite tool, pattern, or technology and then reaching for it on every problem, whether it fits or not. The phrase comes from the old line that if all you have is a hammer, everything looks like a nail.

#### What It Looks Like

A team that loves the Observer pattern might wire up event listeners for things that are really just a direct function call. A team that loves inheritance might build a five level class hierarchy to express what a single conditional would have handled.

Below, a simple discount calculation is forced through an elaborate Strategy and Factory setup even though there are only two discount types and they never change independently.

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("gold discount on 200: " + String.format("%.2f", discountFor("gold", 200)));
        System.out.println("silver discount on 200: " + String.format("%.2f", discountFor("silver", 200)));
        try {
            discountFor("bronze", 200);
        } catch (IllegalArgumentException e) {
            System.out.println("error: " + e.getMessage());
        }
    }

    static double discountFor(String tier, double amount) {
        DiscountStrategy strategy = DiscountStrategyFactory.create(tier);
        return strategy.calculate(amount);
    }
}

interface DiscountStrategy { double calculate(double amount); }
class GoldDiscountStrategy implements DiscountStrategy { public double calculate(double amount) { return amount * 0.2; } }
class SilverDiscountStrategy implements DiscountStrategy { public double calculate(double amount) { return amount * 0.1; } }

class DiscountStrategyFactory {
    static DiscountStrategy create(String tier) {
        if (tier.equals("gold")) return new GoldDiscountStrategy();
        if (tier.equals("silver")) return new SilverDiscountStrategy();
        throw new IllegalArgumentException("unknown tier");
    }
}
```

**python**

```python
class DiscountStrategy:
    def calculate(self, amount):
        raise NotImplementedError


class GoldDiscountStrategy(DiscountStrategy):
    def calculate(self, amount):
        return amount * 0.2


class SilverDiscountStrategy(DiscountStrategy):
    def calculate(self, amount):
        return amount * 0.1


class DiscountStrategyFactory:
    @staticmethod
    def create(tier):
        if tier == "gold":
            return GoldDiscountStrategy()
        if tier == "silver":
            return SilverDiscountStrategy()
        raise ValueError("unknown tier")


def discount_for(tier, amount):
    strategy = DiscountStrategyFactory.create(tier)
    return strategy.calculate(amount)


def main():
    print(f"gold discount on 200: {discount_for('gold', 200):.2f}")
    print(f"silver discount on 200: {discount_for('silver', 200):.2f}")
    try:
        discount_for("bronze", 200)
    except ValueError as e:
        print(f"error: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <cstdio>
#include <string>
#include <stdexcept>
using namespace std;

class DiscountStrategy {
public:
    virtual double calculate(double amount) = 0;
    virtual ~DiscountStrategy() {}
};

class GoldDiscountStrategy : public DiscountStrategy {
public:
    double calculate(double amount) override { return amount * 0.2; }
};

class SilverDiscountStrategy : public DiscountStrategy {
public:
    double calculate(double amount) override { return amount * 0.1; }
};

class DiscountStrategyFactory {
public:
    static DiscountStrategy* create(string tier) {
        if (tier == "gold") return new GoldDiscountStrategy();
        if (tier == "silver") return new SilverDiscountStrategy();
        throw invalid_argument("unknown tier");
    }
};

double discountFor(string tier, double amount) {
    DiscountStrategy* strategy = DiscountStrategyFactory::create(tier);
    return strategy->calculate(amount);
}

int main() {
    printf("gold discount on 200: %.2f\n", discountFor("gold", 200));
    printf("silver discount on 200: %.2f\n", discountFor("silver", 200));
    try {
        discountFor("bronze", 200);
    } catch (const invalid_argument& e) {
        cout << "error: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("gold discount on 200: " + DiscountFor("gold", 200).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("silver discount on 200: " + DiscountFor("silver", 200).ToString("F2", CultureInfo.InvariantCulture));
        try
        {
            DiscountFor("bronze", 200);
        }
        catch (ArgumentException e)
        {
            Console.WriteLine("error: " + e.Message);
        }
    }

    static double DiscountFor(string tier, double amount)
    {
        DiscountStrategy strategy = DiscountStrategyFactory.Create(tier);
        return strategy.Calculate(amount);
    }
}

interface DiscountStrategy
{
    double Calculate(double amount);
}

class GoldDiscountStrategy : DiscountStrategy
{
    public double Calculate(double amount) { return amount * 0.2; }
}

class SilverDiscountStrategy : DiscountStrategy
{
    public double Calculate(double amount) { return amount * 0.1; }
}

static class DiscountStrategyFactory
{
    public static DiscountStrategy Create(string tier)
    {
        if (tier == "gold") return new GoldDiscountStrategy();
        if (tier == "silver") return new SilverDiscountStrategy();
        throw new ArgumentException("unknown tier");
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

type DiscountStrategy interface {
	Calculate(amount float64) float64
}

type GoldDiscountStrategy struct{}

func (GoldDiscountStrategy) Calculate(amount float64) float64 { return amount * 0.2 }

type SilverDiscountStrategy struct{}

func (SilverDiscountStrategy) Calculate(amount float64) float64 { return amount * 0.1 }

type DiscountStrategyFactory struct{}

func (DiscountStrategyFactory) Create(tier string) (DiscountStrategy, error) {
	if tier == "gold" {
		return GoldDiscountStrategy{}, nil
	}
	if tier == "silver" {
		return SilverDiscountStrategy{}, nil
	}
	return nil, errors.New("unknown tier")
}

func discountFor(tier string, amount float64) (float64, error) {
	strategy, err := DiscountStrategyFactory{}.Create(tier)
	if err != nil {
		return 0, err
	}
	return strategy.Calculate(amount), nil
}

func main() {
	gold, _ := discountFor("gold", 200)
	fmt.Printf("gold discount on 200: %.2f\n", gold)
	silver, _ := discountFor("silver", 200)
	fmt.Printf("silver discount on 200: %.2f\n", silver)
	if _, err := discountFor("bronze", 200); err != nil {
		fmt.Println("error: " + err.Error())
	}
}
```

#### Why It Happens

Familiarity is comfortable. A pattern that worked well on a previous project builds confidence, and reaching for it again feels safe even when the new problem has different shape.

It is also reinforced by habit, not malice. A developer who just learned about the Strategy pattern is naturally eager to apply it, and the codebase ends up with more ceremony than the problem needs.

#### How to Refactor Away From It

The fix is to match the tool to the actual shape of the problem. Two fixed discount tiers that never change independently do not need a Strategy hierarchy or a Factory, a plain lookup does the same job with less code to read.

**java**

```java
import java.util.*;

public class Main {
    static final Map<String, Double> DISCOUNT_RATES = Map.of("gold", 0.2, "silver", 0.1);

    public static void main(String[] args) {
        System.out.println("gold discount on 200: " + String.format("%.2f", discountFor("gold", 200)));
        System.out.println("silver discount on 200: " + String.format("%.2f", discountFor("silver", 200)));
        try {
            discountFor("bronze", 200);
        } catch (IllegalArgumentException e) {
            System.out.println("error: " + e.getMessage());
        }
    }

    static double discountFor(String tier, double amount) {
        Double rate = DISCOUNT_RATES.get(tier);
        if (rate == null) throw new IllegalArgumentException("unknown tier: " + tier);
        return amount * rate;
    }
}
```

**python**

```python
DISCOUNT_RATES = {"gold": 0.2, "silver": 0.1}


def discount_for(tier, amount):
    if tier not in DISCOUNT_RATES:
        raise ValueError(f"unknown tier: {tier}")
    return amount * DISCOUNT_RATES[tier]


def main():
    print(f"gold discount on 200: {discount_for('gold', 200):.2f}")
    print(f"silver discount on 200: {discount_for('silver', 200):.2f}")
    try:
        discount_for("bronze", 200)
    except ValueError as e:
        print(f"error: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <cstdio>
#include <string>
#include <map>
#include <stdexcept>
using namespace std;

static const map<string, double> DISCOUNT_RATES = { {"gold", 0.2}, {"silver", 0.1} };

double discountFor(string tier, double amount) {
    auto it = DISCOUNT_RATES.find(tier);
    if (it == DISCOUNT_RATES.end()) throw invalid_argument("unknown tier: " + tier);
    return amount * it->second;
}

int main() {
    printf("gold discount on 200: %.2f\n", discountFor("gold", 200));
    printf("silver discount on 200: %.2f\n", discountFor("silver", 200));
    try {
        discountFor("bronze", 200);
    } catch (const invalid_argument& e) {
        cout << "error: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static readonly Dictionary<string, double> DiscountRates = new Dictionary<string, double>
    {
        { "gold", 0.2 },
        { "silver", 0.1 }
    };

    static void Main(string[] args)
    {
        Console.WriteLine("gold discount on 200: " + DiscountFor("gold", 200).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("silver discount on 200: " + DiscountFor("silver", 200).ToString("F2", CultureInfo.InvariantCulture));
        try
        {
            DiscountFor("bronze", 200);
        }
        catch (ArgumentException e)
        {
            Console.WriteLine("error: " + e.Message);
        }
    }

    static double DiscountFor(string tier, double amount)
    {
        double rate;
        if (!DiscountRates.TryGetValue(tier, out rate)) throw new ArgumentException("unknown tier: " + tier);
        return amount * rate;
    }
}
```

**go**

```go
package main

import "fmt"

var discountRates = map[string]float64{"gold": 0.2, "silver": 0.1}

func discountFor(tier string, amount float64) (float64, error) {
	rate, ok := discountRates[tier]
	if !ok {
		return 0, fmt.Errorf("unknown tier: %s", tier)
	}
	return amount * rate, nil
}

func main() {
	gold, _ := discountFor("gold", 200)
	fmt.Printf("gold discount on 200: %.2f\n", gold)
	silver, _ := discountFor("silver", 200)
	fmt.Printf("silver discount on 200: %.2f\n", silver)
	if _, err := discountFor("bronze", 200); err != nil {
		fmt.Println("error: " + err.Error())
	}
}
```

If a sixth discount tier appears with genuinely different behavior, for example one that depends on time of day and another that depends on order history, that is when a Strategy interface earns its keep. Reach for the pattern when the variation demands it, not by default.

![The same favorite pattern forced onto three unrelated problems versus matching a plain lookup table to the actual need](../images/anti-patterns/1783499338398-874555920.png)

> 🧪 **A question worth asking**
> 
> Before reaching for your favorite pattern, ask what would happen if you solved this with the simplest possible code first, and only add structure when a second real requirement shows up.

---

## 5. Copy Paste Programming

Copy Paste Programming is duplicating a block of code to reuse its behavior instead of extracting it into a shared function. It is quick in the moment, and it quietly multiplies the cost of every future bug fix.

#### What It Looks Like

Two functions validating a signup form and a profile update form look nearly identical, because one was copied from the other and tweaked slightly.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Map<String, String> signup = new HashMap<>();
        signup.put("email", "asha@example.com");
        signup.put("password", "short");
        signup.put("name", "Asha");
        Map<String, String> profile = new HashMap<>();
        profile.put("email", "asha.example.com");
        profile.put("name", "  ");
        profile.put("bio", "Loves clean code");
        System.out.println("signup errors: " + String.join(", ", validateSignup(signup)));
        System.out.println("profile errors: " + String.join(", ", validateProfileUpdate(profile)));
    }

    static List<String> validateSignup(Map<String, String> data) {
        List<String> errors = new ArrayList<>();
        if (data.get("email") == null || !data.get("email").contains("@")) errors.add("invalid email");
        if (data.get("password") == null || data.get("password").length() < 8) errors.add("password too short");
        if (data.get("name") == null || data.get("name").trim().isEmpty()) errors.add("name required");
        return errors;
    }

    static List<String> validateProfileUpdate(Map<String, String> data) {
        List<String> errors = new ArrayList<>();
        if (data.get("email") == null || !data.get("email").contains("@")) errors.add("invalid email");
        if (data.get("name") == null || data.get("name").trim().isEmpty()) errors.add("name required");
        if (data.get("bio") == null || data.get("bio").length() > 500) errors.add("bio too long");
        return errors;
    }
}
```

**python**

```python
def validate_signup(data):
    errors = []
    if not data.get("email") or "@" not in data["email"]:
        errors.append("invalid email")
    if not data.get("password") or len(data["password"]) < 8:
        errors.append("password too short")
    if not data.get("name") or not data["name"].strip():
        errors.append("name required")
    return errors


def validate_profile_update(data):
    errors = []
    if not data.get("email") or "@" not in data["email"]:
        errors.append("invalid email")
    if not data.get("name") or not data["name"].strip():
        errors.append("name required")
    if not data.get("bio") or len(data["bio"]) > 500:
        errors.append("bio too long")
    return errors


def main():
    signup = {"email": "asha@example.com", "password": "short", "name": "Asha"}
    profile = {"email": "asha.example.com", "name": "  ", "bio": "Loves clean code"}
    print("signup errors: " + ", ".join(validate_signup(signup)))
    print("profile errors: " + ", ".join(validate_profile_update(profile)))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <map>
#include <vector>
using namespace std;

string trim(const string& s) {
    size_t start = s.find_first_not_of(" \t\n\r");
    if (start == string::npos) return "";
    size_t end = s.find_last_not_of(" \t\n\r");
    return s.substr(start, end - start + 1);
}

vector<string> validateSignup(map<string, string> data) {
    vector<string> errors;
    if (data.find("email") == data.end() || data["email"].find("@") == string::npos) errors.push_back("invalid email");
    if (data.find("password") == data.end() || data["password"].length() < 8) errors.push_back("password too short");
    if (data.find("name") == data.end() || trim(data["name"]).empty()) errors.push_back("name required");
    return errors;
}

vector<string> validateProfileUpdate(map<string, string> data) {
    vector<string> errors;
    if (data.find("email") == data.end() || data["email"].find("@") == string::npos) errors.push_back("invalid email");
    if (data.find("name") == data.end() || trim(data["name"]).empty()) errors.push_back("name required");
    if (data.find("bio") == data.end() || data["bio"].length() > 500) errors.push_back("bio too long");
    return errors;
}

string joinErrors(const vector<string>& errors) {
    string out;
    for (size_t i = 0; i < errors.size(); i++) {
        if (i > 0) out += ", ";
        out += errors[i];
    }
    return out;
}

int main() {
    map<string, string> signup = { {"email", "asha@example.com"}, {"password", "short"}, {"name", "Asha"} };
    map<string, string> profile = { {"email", "asha.example.com"}, {"name", "  "}, {"bio", "Loves clean code"} };
    cout << "signup errors: " << joinErrors(validateSignup(signup)) << endl;
    cout << "profile errors: " << joinErrors(validateProfileUpdate(profile)) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main(string[] args)
    {
        Dictionary<string, string> signup = new Dictionary<string, string>
        {
            { "email", "asha@example.com" },
            { "password", "short" },
            { "name", "Asha" }
        };
        Dictionary<string, string> profile = new Dictionary<string, string>
        {
            { "email", "asha.example.com" },
            { "name", "  " },
            { "bio", "Loves clean code" }
        };
        Console.WriteLine("signup errors: " + string.Join(", ", ValidateSignup(signup)));
        Console.WriteLine("profile errors: " + string.Join(", ", ValidateProfileUpdate(profile)));
    }

    static string Get(Dictionary<string, string> data, string key)
    {
        string value;
        return data.TryGetValue(key, out value) ? value : null;
    }

    static List<string> ValidateSignup(Dictionary<string, string> data)
    {
        List<string> errors = new List<string>();
        if (Get(data, "email") == null || !Get(data, "email").Contains("@")) errors.Add("invalid email");
        if (Get(data, "password") == null || Get(data, "password").Length < 8) errors.Add("password too short");
        if (Get(data, "name") == null || Get(data, "name").Trim().Length == 0) errors.Add("name required");
        return errors;
    }

    static List<string> ValidateProfileUpdate(Dictionary<string, string> data)
    {
        List<string> errors = new List<string>();
        if (Get(data, "email") == null || !Get(data, "email").Contains("@")) errors.Add("invalid email");
        if (Get(data, "name") == null || Get(data, "name").Trim().Length == 0) errors.Add("name required");
        if (Get(data, "bio") == null || Get(data, "bio").Length > 500) errors.Add("bio too long");
        return errors;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func validateSignup(data map[string]string) []string {
	errors := []string{}
	if email, ok := data["email"]; !ok || !strings.Contains(email, "@") {
		errors = append(errors, "invalid email")
	}
	if password, ok := data["password"]; !ok || len(password) < 8 {
		errors = append(errors, "password too short")
	}
	if name, ok := data["name"]; !ok || strings.TrimSpace(name) == "" {
		errors = append(errors, "name required")
	}
	return errors
}

func validateProfileUpdate(data map[string]string) []string {
	errors := []string{}
	if email, ok := data["email"]; !ok || !strings.Contains(email, "@") {
		errors = append(errors, "invalid email")
	}
	if name, ok := data["name"]; !ok || strings.TrimSpace(name) == "" {
		errors = append(errors, "name required")
	}
	if bio, ok := data["bio"]; !ok || len(bio) > 500 {
		errors = append(errors, "bio too long")
	}
	return errors
}

func main() {
	signup := map[string]string{"email": "asha@example.com", "password": "short", "name": "Asha"}
	profile := map[string]string{"email": "asha.example.com", "name": "  ", "bio": "Loves clean code"}
	fmt.Println("signup errors: " + strings.Join(validateSignup(signup), ", "))
	fmt.Println("profile errors: " + strings.Join(validateProfileUpdate(profile), ", "))
}
```

When the email validation rule needs to change, someone has to remember to update it in both places. In a codebase with ten copies instead of two, that memory always fails eventually.

#### Why It Happens

Copying an existing function is the fastest way to get something working right now, especially under deadline pressure. Extracting a shared helper takes a few extra minutes of thought about naming and parameters.

It is also encouraged by unclear ownership. If nobody is responsible for the shape of the validation layer as a whole, each new form just gets its own copy rather than reusing what exists.

#### How to Refactor Away From It

Extract the shared rules into small, named validator functions, and compose them per form. Each rule is written once and tested once.

**java**

```java
import java.util.*;

public class Main {
    static final Map<String, Rule> RULES = Map.of(
        "email", d -> (d.get("email") == null || !d.get("email").contains("@")) ? "invalid email" : null,
        "password", d -> (d.get("password") == null || d.get("password").length() < 8) ? "password too short" : null,
        "name", d -> (d.get("name") == null || d.get("name").trim().isEmpty()) ? "name required" : null,
        "bio", d -> (d.get("bio") == null || d.get("bio").length() > 500) ? "bio too long" : null
    );

    public static void main(String[] args) {
        Map<String, String> signup = new HashMap<>();
        signup.put("email", "asha@example.com");
        signup.put("password", "short");
        signup.put("name", "Asha");
        Map<String, String> profile = new HashMap<>();
        profile.put("email", "asha.example.com");
        profile.put("name", "  ");
        profile.put("bio", "Loves clean code");
        System.out.println("signup errors: " + String.join(", ", validateSignup(signup)));
        System.out.println("profile errors: " + String.join(", ", validateProfileUpdate(profile)));
    }

    static List<String> runRules(Map<String, String> data, List<String> ruleNames) {
        List<String> errors = new ArrayList<>();
        for (String name : ruleNames) {
            String msg = RULES.get(name).check(data);
            if (msg != null) errors.add(msg);
        }
        return errors;
    }

    static List<String> validateSignup(Map<String, String> data) {
        return runRules(data, List.of("email", "password", "name"));
    }

    static List<String> validateProfileUpdate(Map<String, String> data) {
        return runRules(data, List.of("email", "name", "bio"));
    }
}

interface Rule { String check(Map<String, String> data); }
```

**python**

```python
RULES = {
    "email": lambda data: "invalid email" if not data.get("email") or "@" not in data["email"] else None,
    "password": lambda data: "password too short" if not data.get("password") or len(data["password"]) < 8 else None,
    "name": lambda data: "name required" if not data.get("name") or not data["name"].strip() else None,
    "bio": lambda data: "bio too long" if not data.get("bio") or len(data["bio"]) > 500 else None,
}


def run_rules(data, rule_names):
    return [msg for name in rule_names if (msg := RULES[name](data)) is not None]


def validate_signup(data):
    return run_rules(data, ["email", "password", "name"])


def validate_profile_update(data):
    return run_rules(data, ["email", "name", "bio"])


def main():
    signup = {"email": "asha@example.com", "password": "short", "name": "Asha"}
    profile = {"email": "asha.example.com", "name": "  ", "bio": "Loves clean code"}
    print("signup errors: " + ", ".join(validate_signup(signup)))
    print("profile errors: " + ", ".join(validate_profile_update(profile)))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <map>
#include <vector>
#include <functional>
using namespace std;

string trim(const string& s) {
    size_t start = s.find_first_not_of(" \t\n\r");
    if (start == string::npos) return "";
    size_t end = s.find_last_not_of(" \t\n\r");
    return s.substr(start, end - start + 1);
}

using Rule = function<string(map<string, string>)>;

string checkEmail(map<string, string> d) {
    return (d.find("email") == d.end() || d["email"].find("@") == string::npos) ? "invalid email" : "";
}
string checkPassword(map<string, string> d) {
    return (d.find("password") == d.end() || d["password"].length() < 8) ? "password too short" : "";
}
string checkName(map<string, string> d) {
    return (d.find("name") == d.end() || trim(d["name"]).empty()) ? "name required" : "";
}
string checkBio(map<string, string> d) {
    return (d.find("bio") == d.end() || d["bio"].length() > 500) ? "bio too long" : "";
}

static const map<string, Rule> RULES = {
    {"email", checkEmail},
    {"password", checkPassword},
    {"name", checkName},
    {"bio", checkBio}
};

vector<string> runRules(map<string, string> data, vector<string> ruleNames) {
    vector<string> errors;
    for (const string& name : ruleNames) {
        string msg = RULES.at(name)(data);
        if (!msg.empty()) errors.push_back(msg);
    }
    return errors;
}

vector<string> validateSignup(map<string, string> data) {
    return runRules(data, {"email", "password", "name"});
}

vector<string> validateProfileUpdate(map<string, string> data) {
    return runRules(data, {"email", "name", "bio"});
}

string joinErrors(const vector<string>& errors) {
    string out;
    for (size_t i = 0; i < errors.size(); i++) {
        if (i > 0) out += ", ";
        out += errors[i];
    }
    return out;
}

int main() {
    map<string, string> signup = { {"email", "asha@example.com"}, {"password", "short"}, {"name", "Asha"} };
    map<string, string> profile = { {"email", "asha.example.com"}, {"name", "  "}, {"bio", "Loves clean code"} };
    cout << "signup errors: " << joinErrors(validateSignup(signup)) << endl;
    cout << "profile errors: " << joinErrors(validateProfileUpdate(profile)) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

delegate string Rule(Dictionary<string, string> data);

class Program
{
    static readonly Dictionary<string, Rule> Rules = new Dictionary<string, Rule>
    {
        { "email", d => (Get(d, "email") == null || !Get(d, "email").Contains("@")) ? "invalid email" : null },
        { "password", d => (Get(d, "password") == null || Get(d, "password").Length < 8) ? "password too short" : null },
        { "name", d => (Get(d, "name") == null || Get(d, "name").Trim().Length == 0) ? "name required" : null },
        { "bio", d => (Get(d, "bio") == null || Get(d, "bio").Length > 500) ? "bio too long" : null }
    };

    static void Main(string[] args)
    {
        Dictionary<string, string> signup = new Dictionary<string, string>
        {
            { "email", "asha@example.com" },
            { "password", "short" },
            { "name", "Asha" }
        };
        Dictionary<string, string> profile = new Dictionary<string, string>
        {
            { "email", "asha.example.com" },
            { "name", "  " },
            { "bio", "Loves clean code" }
        };
        Console.WriteLine("signup errors: " + string.Join(", ", ValidateSignup(signup)));
        Console.WriteLine("profile errors: " + string.Join(", ", ValidateProfileUpdate(profile)));
    }

    static string Get(Dictionary<string, string> data, string key)
    {
        string value;
        return data.TryGetValue(key, out value) ? value : null;
    }

    static List<string> RunRules(Dictionary<string, string> data, List<string> ruleNames)
    {
        List<string> errors = new List<string>();
        foreach (string name in ruleNames)
        {
            string msg = Rules[name](data);
            if (msg != null) errors.Add(msg);
        }
        return errors;
    }

    static List<string> ValidateSignup(Dictionary<string, string> data)
    {
        return RunRules(data, new List<string> { "email", "password", "name" });
    }

    static List<string> ValidateProfileUpdate(Dictionary<string, string> data)
    {
        return RunRules(data, new List<string> { "email", "name", "bio" });
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Rule func(data map[string]string) string

var rules = map[string]Rule{
	"email": func(d map[string]string) string {
		if email, ok := d["email"]; !ok || !strings.Contains(email, "@") {
			return "invalid email"
		}
		return ""
	},
	"password": func(d map[string]string) string {
		if password, ok := d["password"]; !ok || len(password) < 8 {
			return "password too short"
		}
		return ""
	},
	"name": func(d map[string]string) string {
		if name, ok := d["name"]; !ok || strings.TrimSpace(name) == "" {
			return "name required"
		}
		return ""
	},
	"bio": func(d map[string]string) string {
		if bio, ok := d["bio"]; !ok || len(bio) > 500 {
			return "bio too long"
		}
		return ""
	},
}

func runRules(data map[string]string, ruleNames []string) []string {
	errors := []string{}
	for _, name := range ruleNames {
		if msg := rules[name](data); msg != "" {
			errors = append(errors, msg)
		}
	}
	return errors
}

func validateSignup(data map[string]string) []string {
	return runRules(data, []string{"email", "password", "name"})
}

func validateProfileUpdate(data map[string]string) []string {
	return runRules(data, []string{"email", "name", "bio"})
}

func main() {
	signup := map[string]string{"email": "asha@example.com", "password": "short", "name": "Asha"}
	profile := map[string]string{"email": "asha.example.com", "name": "  ", "bio": "Loves clean code"}
	fmt.Println("signup errors: " + strings.Join(validateSignup(signup), ", "))
	fmt.Println("profile errors: " + strings.Join(validateProfileUpdate(profile), ", "))
}
```

Now the email rule exists in one place. Fixing it once fixes it everywhere it is used, and adding a new form is just a matter of listing which rules apply.

![Two validation functions each duplicating the same email rule versus both calling one shared rules object](../images/anti-patterns/1783499340102-914772401.png)

> **Rule of thumb**
> 
> The first duplication is often fine to leave alone. The moment you are about to paste a third copy of the same logic, that is the signal to extract a shared function.

---

## 6. Magic Numbers and Strings

Magic numbers and magic strings are unexplained literal values sitting directly in the middle of logic. The number 0.07 might be a tax rate, a discount, or a rounding threshold, and the code gives no clue which.

#### What It Looks Like

Literals like 3, 86400, and "PENDING" are scattered through the code with no name attached, so their meaning has to be guessed from context or from asking whoever wrote them.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        for (String status : Arrays.asList("PENDING", "PROCESSING", "SHIPPED")) {
            long before = System.currentTimeMillis();
            Long eta = calculateShippingEta(new Order(status));
            if (eta == null) {
                System.out.println(status + ": no shipping eta");
            } else {
                System.out.println(status + ": eta in " + (eta - before) / (86400 * 1000L) + " days");
            }
        }
        System.out.println("CA total for 200: " + String.format("%.2f", applyTax(200, "CA")));
        System.out.println("NY total for 200: " + String.format("%.2f", applyTax(200, "NY")));
        System.out.println("TX total for 200: " + String.format("%.2f", applyTax(200, "TX")));
    }

    static Long calculateShippingEta(Order order) {
        if (order.getStatus().equals("PENDING")) {
            return System.currentTimeMillis() + 3 * 86400 * 1000L;
        }
        if (order.getStatus().equals("PROCESSING")) {
            return System.currentTimeMillis() + 1 * 86400 * 1000L;
        }
        return null;
    }

    static double applyTax(double amount, String region) {
        if (region.equals("CA")) return amount * 1.0725;
        if (region.equals("NY")) return amount * 1.08875;
        return amount * 1.05;
    }
}

class Order {
    private final String status;
    Order(String status) { this.status = status; }
    String getStatus() { return status; }
}
```

**python**

```python
import time


class Order:
    def __init__(self, status):
        self.status = status


def calculate_shipping_eta(order):
    if order.status == "PENDING":
        return time.time() + 3 * 86400
    if order.status == "PROCESSING":
        return time.time() + 1 * 86400
    return None


def apply_tax(amount, region):
    if region == "CA":
        return amount * 1.0725
    if region == "NY":
        return amount * 1.08875
    return amount * 1.05


def main():
    for status in ["PENDING", "PROCESSING", "SHIPPED"]:
        before = time.time()
        eta = calculate_shipping_eta(Order(status))
        if eta is None:
            print(f"{status}: no shipping eta")
        else:
            print(f"{status}: eta in {round((eta - before) / 86400)} days")
    print(f"CA total for 200: {apply_tax(200, 'CA'):.2f}")
    print(f"NY total for 200: {apply_tax(200, 'NY'):.2f}")
    print(f"TX total for 200: {apply_tax(200, 'TX'):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <chrono>
#include <optional>
#include <cstdio>
using namespace std;

class Order {
public:
    Order(string status) : status(status) {}
    string getStatus() { return status; }
private:
    string status;
};

optional<long long> calculateShippingEta(Order* order) {
    long long now = chrono::duration_cast<chrono::milliseconds>(chrono::system_clock::now().time_since_epoch()).count();
    if (order->getStatus() == "PENDING") {
        return now + 3 * 86400 * 1000LL;
    }
    if (order->getStatus() == "PROCESSING") {
        return now + 1 * 86400 * 1000LL;
    }
    return nullopt;
}

double applyTax(double amount, string region) {
    if (region == "CA") return amount * 1.0725;
    if (region == "NY") return amount * 1.08875;
    return amount * 1.05;
}

int main() {
    vector<string> statuses = {"PENDING", "PROCESSING", "SHIPPED"};
    for (const string& status : statuses) {
        long long before = chrono::duration_cast<chrono::milliseconds>(chrono::system_clock::now().time_since_epoch()).count();
        Order order(status);
        optional<long long> eta = calculateShippingEta(&order);
        if (!eta) {
            cout << status << ": no shipping eta" << endl;
        } else {
            cout << status << ": eta in " << (*eta - before) / (86400 * 1000LL) << " days" << endl;
        }
    }
    printf("CA total for 200: %.2f\n", applyTax(200, "CA"));
    printf("NY total for 200: %.2f\n", applyTax(200, "NY"));
    printf("TX total for 200: %.2f\n", applyTax(200, "TX"));
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    static void Main(string[] args)
    {
        foreach (string status in new List<string> { "PENDING", "PROCESSING", "SHIPPED" })
        {
            long before = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
            long? eta = CalculateShippingEta(new Order(status));
            if (eta == null)
            {
                Console.WriteLine(status + ": no shipping eta");
            }
            else
            {
                Console.WriteLine(status + ": eta in " + (eta.Value - before) / (86400 * 1000L) + " days");
            }
        }
        Console.WriteLine("CA total for 200: " + ApplyTax(200, "CA").ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("NY total for 200: " + ApplyTax(200, "NY").ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("TX total for 200: " + ApplyTax(200, "TX").ToString("F2", CultureInfo.InvariantCulture));
    }

    static long? CalculateShippingEta(Order order)
    {
        if (order.Status == "PENDING")
        {
            return DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() + 3 * 86400 * 1000L;
        }
        if (order.Status == "PROCESSING")
        {
            return DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() + 1 * 86400 * 1000L;
        }
        return null;
    }

    static double ApplyTax(double amount, string region)
    {
        if (region == "CA") return amount * 1.0725;
        if (region == "NY") return amount * 1.08875;
        return amount * 1.05;
    }
}

class Order
{
    public string Status { get; private set; }
    public Order(string status) { Status = status; }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type Order struct {
	Status string
}

func nowMillis() int64 {
	return time.Now().UnixNano() / int64(time.Millisecond)
}

func calculateShippingEta(order *Order) (int64, bool) {
	if order.Status == "PENDING" {
		return nowMillis() + 3*86400*1000, true
	}
	if order.Status == "PROCESSING" {
		return nowMillis() + 1*86400*1000, true
	}
	return 0, false
}

func applyTax(amount float64, region string) float64 {
	if region == "CA" {
		return amount * 1.0725
	}
	if region == "NY" {
		return amount * 1.08875
	}
	return amount * 1.05
}

func main() {
	for _, status := range []string{"PENDING", "PROCESSING", "SHIPPED"} {
		before := nowMillis()
		eta, ok := calculateShippingEta(&Order{Status: status})
		if !ok {
			fmt.Println(status + ": no shipping eta")
		} else {
			fmt.Printf("%s: eta in %d days\n", status, (eta-before)/(86400*1000))
		}
	}
	fmt.Printf("CA total for 200: %.2f\n", applyTax(200, "CA"))
	fmt.Printf("NY total for 200: %.2f\n", applyTax(200, "NY"))
	fmt.Printf("TX total for 200: %.2f\n", applyTax(200, "TX"))
}
```

A reader has to reverse engineer that 86400 is seconds in a day, that 1.0725 is a tax multiplier for California, and that "PENDING" is one of some fixed set of statuses that exists nowhere as a single list.

#### Why It Happens

Typing a literal value is the path of least resistance while you are focused on getting a calculation right. Naming it as a constant feels like a side task that can happen later, and later often does not come.

String literals for statuses are especially easy to let slip in, since there is no compiler error for typing "Pending" in one place and "PENDING" in another, the mismatch just silently fails at runtime.

#### How to Refactor Away From It

Give every meaningful literal a name. Group related constants together, use an enum-like structure for fixed sets of strings, and let the code read close to the business rule it represents.

**java**

```java
import java.util.*;

public class Main {
    static final long MILLISECONDS_PER_DAY = 86400 * 1000L;
    static final Map<OrderStatus, Integer> SHIPPING_DAYS = Map.of(OrderStatus.PENDING, 3, OrderStatus.PROCESSING, 1);
    static final Map<String, Double> TAX_RATE_BY_REGION = Map.of("CA", 1.0725, "NY", 1.08875);
    static final double DEFAULT_TAX_RATE = 1.05;

    public static void main(String[] args) {
        for (OrderStatus status : OrderStatus.values()) {
            long before = System.currentTimeMillis();
            Long eta = calculateShippingEta(new Order(status));
            if (eta == null) {
                System.out.println(status + ": no shipping eta");
            } else {
                System.out.println(status + ": eta in " + (eta - before) / MILLISECONDS_PER_DAY + " days");
            }
        }
        System.out.println("CA total for 200: " + String.format("%.2f", applyTax(200, "CA")));
        System.out.println("NY total for 200: " + String.format("%.2f", applyTax(200, "NY")));
        System.out.println("TX total for 200: " + String.format("%.2f", applyTax(200, "TX")));
    }

    static Long calculateShippingEta(Order order) {
        Integer days = SHIPPING_DAYS.get(order.getStatus());
        return days == null ? null : System.currentTimeMillis() + days * MILLISECONDS_PER_DAY;
    }

    static double applyTax(double amount, String region) {
        return amount * TAX_RATE_BY_REGION.getOrDefault(region, DEFAULT_TAX_RATE);
    }
}

enum OrderStatus { PENDING, PROCESSING, SHIPPED }

class Order {
    private final OrderStatus status;
    Order(OrderStatus status) { this.status = status; }
    OrderStatus getStatus() { return status; }
}
```

**python**

```python
import time


class OrderStatus:
    PENDING = "PENDING"
    PROCESSING = "PROCESSING"
    SHIPPED = "SHIPPED"


class Order:
    def __init__(self, status):
        self.status = status


SECONDS_PER_DAY = 86400
SHIPPING_DAYS = {OrderStatus.PENDING: 3, OrderStatus.PROCESSING: 1}
TAX_RATE_BY_REGION = {"CA": 1.0725, "NY": 1.08875}
DEFAULT_TAX_RATE = 1.05


def calculate_shipping_eta(order):
    days = SHIPPING_DAYS.get(order.status)
    return None if days is None else time.time() + days * SECONDS_PER_DAY


def apply_tax(amount, region):
    return amount * TAX_RATE_BY_REGION.get(region, DEFAULT_TAX_RATE)


def main():
    for status in [OrderStatus.PENDING, OrderStatus.PROCESSING, OrderStatus.SHIPPED]:
        before = time.time()
        eta = calculate_shipping_eta(Order(status))
        if eta is None:
            print(f"{status}: no shipping eta")
        else:
            print(f"{status}: eta in {round((eta - before) / SECONDS_PER_DAY)} days")
    print(f"CA total for 200: {apply_tax(200, 'CA'):.2f}")
    print(f"NY total for 200: {apply_tax(200, 'NY'):.2f}")
    print(f"TX total for 200: {apply_tax(200, 'TX'):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <chrono>
#include <optional>
#include <cstdio>
using namespace std;

enum class OrderStatus { PENDING, PROCESSING, SHIPPED };

string statusName(OrderStatus status) {
    switch (status) {
        case OrderStatus::PENDING: return "PENDING";
        case OrderStatus::PROCESSING: return "PROCESSING";
        case OrderStatus::SHIPPED: return "SHIPPED";
    }
    return "";
}

class Order {
public:
    Order(OrderStatus status) : status(status) {}
    OrderStatus getStatus() { return status; }
private:
    OrderStatus status;
};

static const long long MILLISECONDS_PER_DAY = 86400 * 1000LL;
static const map<OrderStatus, int> SHIPPING_DAYS = { {OrderStatus::PENDING, 3}, {OrderStatus::PROCESSING, 1} };
static const map<string, double> TAX_RATE_BY_REGION = { {"CA", 1.0725}, {"NY", 1.08875} };
static const double DEFAULT_TAX_RATE = 1.05;

optional<long long> calculateShippingEta(Order* order) {
    auto it = SHIPPING_DAYS.find(order->getStatus());
    if (it == SHIPPING_DAYS.end()) return nullopt;
    long long now = chrono::duration_cast<chrono::milliseconds>(chrono::system_clock::now().time_since_epoch()).count();
    return now + it->second * MILLISECONDS_PER_DAY;
}

double applyTax(double amount, string region) {
    auto it = TAX_RATE_BY_REGION.find(region);
    return amount * (it != TAX_RATE_BY_REGION.end() ? it->second : DEFAULT_TAX_RATE);
}

int main() {
    vector<OrderStatus> statuses = {OrderStatus::PENDING, OrderStatus::PROCESSING, OrderStatus::SHIPPED};
    for (OrderStatus status : statuses) {
        long long before = chrono::duration_cast<chrono::milliseconds>(chrono::system_clock::now().time_since_epoch()).count();
        Order order(status);
        optional<long long> eta = calculateShippingEta(&order);
        if (!eta) {
            cout << statusName(status) << ": no shipping eta" << endl;
        } else {
            cout << statusName(status) << ": eta in " << (*eta - before) / MILLISECONDS_PER_DAY << " days" << endl;
        }
    }
    printf("CA total for 200: %.2f\n", applyTax(200, "CA"));
    printf("NY total for 200: %.2f\n", applyTax(200, "NY"));
    printf("TX total for 200: %.2f\n", applyTax(200, "TX"));
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

enum OrderStatus { PENDING, PROCESSING, SHIPPED }

class Order
{
    public OrderStatus Status { get; private set; }
    public Order(OrderStatus status) { Status = status; }
}

class Program
{
    const long MillisecondsPerDay = 86400 * 1000L;
    const double DefaultTaxRate = 1.05;

    static readonly Dictionary<OrderStatus, int> ShippingDays = new Dictionary<OrderStatus, int>
    {
        { OrderStatus.PENDING, 3 },
        { OrderStatus.PROCESSING, 1 }
    };

    static readonly Dictionary<string, double> TaxRateByRegion = new Dictionary<string, double>
    {
        { "CA", 1.0725 },
        { "NY", 1.08875 }
    };

    static void Main(string[] args)
    {
        OrderStatus[] statuses = { OrderStatus.PENDING, OrderStatus.PROCESSING, OrderStatus.SHIPPED };
        foreach (OrderStatus status in statuses)
        {
            long before = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
            long? eta = CalculateShippingEta(new Order(status));
            if (eta == null)
            {
                Console.WriteLine(status + ": no shipping eta");
            }
            else
            {
                Console.WriteLine(status + ": eta in " + (eta.Value - before) / MillisecondsPerDay + " days");
            }
        }
        Console.WriteLine("CA total for 200: " + ApplyTax(200, "CA").ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("NY total for 200: " + ApplyTax(200, "NY").ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("TX total for 200: " + ApplyTax(200, "TX").ToString("F2", CultureInfo.InvariantCulture));
    }

    static long? CalculateShippingEta(Order order)
    {
        int days;
        if (!ShippingDays.TryGetValue(order.Status, out days)) return null;
        return DateTimeOffset.UtcNow.ToUnixTimeMilliseconds() + days * MillisecondsPerDay;
    }

    static double ApplyTax(double amount, string region)
    {
        double rate;
        return amount * (TaxRateByRegion.TryGetValue(region, out rate) ? rate : DefaultTaxRate);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type OrderStatus string

const (
	Pending    OrderStatus = "PENDING"
	Processing OrderStatus = "PROCESSING"
	Shipped    OrderStatus = "SHIPPED"
)

type Order struct {
	Status OrderStatus
}

const millisecondsPerDay int64 = 86400 * 1000
const defaultTaxRate = 1.05

var shippingDays = map[OrderStatus]int64{Pending: 3, Processing: 1}
var taxRateByRegion = map[string]float64{"CA": 1.0725, "NY": 1.08875}

func nowMillis() int64 {
	return time.Now().UnixNano() / int64(time.Millisecond)
}

func calculateShippingEta(order *Order) (int64, bool) {
	days, ok := shippingDays[order.Status]
	if !ok {
		return 0, false
	}
	return nowMillis() + days*millisecondsPerDay, true
}

func applyTax(amount float64, region string) float64 {
	rate, ok := taxRateByRegion[region]
	if !ok {
		rate = defaultTaxRate
	}
	return amount * rate
}

func main() {
	for _, status := range []OrderStatus{Pending, Processing, Shipped} {
		before := nowMillis()
		eta, ok := calculateShippingEta(&Order{Status: status})
		if !ok {
			fmt.Printf("%s: no shipping eta\n", status)
		} else {
			fmt.Printf("%s: eta in %d days\n", status, (eta-before)/millisecondsPerDay)
		}
	}
	fmt.Printf("CA total for 200: %.2f\n", applyTax(200, "CA"))
	fmt.Printf("NY total for 200: %.2f\n", applyTax(200, "NY"))
	fmt.Printf("TX total for 200: %.2f\n", applyTax(200, "TX"))
}
```

The logic functions are now short and readable, and every rate or duration lives in one clearly named place. Changing the New York tax rate means editing one line, not searching the codebase for 1.08875.

![Scattered unnamed literals feeding two functions versus a single named constants module supplying both](../images/anti-patterns/1783499343194-378975431.png)

| Literal in code | What it actually means | Named replacement |
|---|---|---|
| 86400 | Seconds in one day | SECONDS_PER_DAY |
| 1.0725 | California tax multiplier | TAX_RATE_BY_REGION.CA |
| "PENDING" | One of a fixed set of order statuses | OrderStatus.PENDING |
| 3 | Shipping days while pending | SHIPPING_DAYS.PENDING |

---

## 7. Weighing the Tradeoffs of Fixing Anti-Patterns

Refactoring away from an anti-pattern is not free. It takes time, it touches working code, and it can introduce new bugs if done carelessly. It helps to be honest about both sides before starting a cleanup.

**✅ Pros**

- Smaller, focused units are easier to test and reason about
- Shared logic lives in one place, so fixes and rule changes apply everywhere at once
- New team members ramp up faster when code maps clearly to the concepts it represents
- Bugs become easier to isolate because responsibilities are separated

**❌ Cons**

- Refactoring takes real time away from shipping new features
- Over-correcting can add unnecessary abstraction where simple code would have been fine
- Extracting shared code too early can create the wrong abstraction that is hard to undo
- Large refactors carry a risk of regressions if not covered by tests

That last row on the pros side matters more than it looks. The goal of fixing an anti-pattern is never structure for its own sake, it is making the next change cheaper and safer than it would have been.

---

## 8. Recognizing Anti-Patterns Early

Every anti-pattern in this lesson starts from a reasonable decision made under real constraints. Nobody sets out to build a God Object, it accumulates one convenient addition at a time.

That is why catching them early matters more than fixing them late. A class with six responsibilities is a quick split today, and a genuinely painful untangling in a year.

#### Signals Worth Watching For

- A class name that needs the word "and" to describe what it does
- A function whose behavior you cannot summarize in one sentence
- The same block of logic appearing in more than one file
- A pattern applied because it was used last time, not because this problem needs it
- A literal value whose meaning requires asking someone else or reading old commits

#### A Practical Habit

Code review is the natural place to catch these. When a diff adds a fourth responsibility to an existing class, pastes a block that already exists elsewhere, or drops in an unexplained number, that is worth a comment before it merges.

> **None of this is about perfection**
> 
> A small amount of duplication or a slightly oversized class is not an emergency. The goal is to notice the pattern before it compounds across the whole codebase, not to chase an idealized structure from day one.

---

## 9. Bringing It Together

God Objects, Spaghetti Code, the Golden Hammer, Copy Paste Programming, and Magic Numbers all share the same origin story. Each one is a shortcut that solved today's problem while making tomorrow's problem larger.

The refactors are not complicated on their own. Split responsibilities, flatten control flow into small named functions, choose tools that match the actual problem, extract shared logic, and name your constants.

What is hard is noticing the anti-pattern while it is still small, before the class has forty methods or the literal 0.07 has been copied into twelve files. That noticing is a habit worth building, and it pays for itself the first time a bug fix takes one line instead of ten.

> Clean code is rarely written that way from the first draft, it gets there by someone noticing the anti-pattern and refactoring before it spreads.

Keep this lesson as a checklist during code review. If a change smells like one of these five patterns, it is far cheaper to name it and adjust course now than to untangle it after it has spread through the rest of the system.
